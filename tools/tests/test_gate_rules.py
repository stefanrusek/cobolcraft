"""Implementation tests of the root Makefile's gate and cover-changed rules (dry runs)."""
import os
import subprocess
import tempfile
import time
import unittest

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


def make(*arguments):
    return subprocess.run(["make", *arguments], cwd=REPO, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)


def top_level_makes(output):
    """The package builds a dry run of a gate starts itself (not the lines of the sub-makes)."""
    return [line for line in output.splitlines() if " -C " in line and "BUILD=" in line and "make" in line.split(" -C ")[0]]


class GateRules(unittest.TestCase):
    def test_a_package_gate_builds_in_parallel(self):
        # without the dependencies: their dry run stops where a library a package links is not built yet
        result = make("-n", "gate-server", "JOBS=3", "DEPS_server=")
        builds = top_level_makes(result.stdout)
        self.assertEqual(len(builds), 1, result.stdout)
        self.assertIn("-j 3 -C server lib bin BUILD=" + os.path.join(REPO, "build"), builds[0])

    def test_build_runs_the_packages_in_parallel(self):
        result = make("-n", "build", "JOBS=3")
        self.assertIn("-j 3 -C core lib", result.stdout)


class ShimOptimisation(unittest.TestCase):
    """The level the C of the shim is compiled at (tools/package.mk COPT), read from a dry run in an empty build root."""

    def compile_line(self, *settings):
        with tempfile.TemporaryDirectory() as build:
            result = make("-n", "-C", "shim", os.path.join(build, "shim", "obj", "cc_u64.o"), "BUILD=" + build, *settings)
        lines = [line for line in result.stdout.splitlines() if line.startswith("clang -c ")]
        self.assertEqual(len(lines), 1, result.stdout)
        return lines[0].split()

    def test_the_debug_build_compiles_the_c_at_o2(self):
        words = self.compile_line()
        self.assertIn("-O2", words)
        self.assertNotIn("--coverage", words)

    def test_the_release_build_compiles_the_c_at_o2(self):
        self.assertIn("-O2", self.compile_line("RELEASE=1"))

    def test_the_coverage_build_compiles_the_c_at_o0(self):
        words = self.compile_line("COVERAGE=1")
        self.assertIn("-O0", words)
        self.assertNotIn("-O2", words)
        self.assertIn("--coverage", words)

    def test_a_change_of_level_recompiles_the_c(self):
        with tempfile.TemporaryDirectory() as build:
            target = os.path.join(build, "shim", "obj", "cc_u64.o")
            first = make("-C", "shim", target, "BUILD=" + build, "COVERAGE=1")
            self.assertEqual(first.returncode, 0, first.stdout)
            # make compares whole seconds: the first build is made older than the stamp the change of level writes
            earlier = time.time() - 10
            for folder, _, names in os.walk(build):
                for name in names:
                    os.utime(os.path.join(folder, name), (earlier, earlier))
            again = make("-C", "shim", target, "BUILD=" + build, "COVERAGE=1")
            self.assertNotIn("clang -c ", again.stdout)
            other = make("-C", "shim", target, "BUILD=" + build)
            self.assertIn(" -O2 ", other.stdout)
            self.assertEqual(sorted(name for name in os.listdir(os.path.join(build, "shim")) if name.startswith("copt")), ["copt-O2.stamp"])


class CoverChanged(unittest.TestCase):
    def test_a_reference_is_required(self):
        result = make("cover-changed")
        self.assertEqual(result.returncode, 2, result.stdout)
        self.assertIn("cover-changed: set SINCE=<ref>", result.stdout)

    def test_no_changed_production_source_is_reported(self):
        # HEAD against itself, in a tree whose only differences are not production sources, or none
        listed = subprocess.run(
            ["python3", "tools/coverage.py", "--changed-since", "HEAD", "--list-packages"],
            cwd=REPO, stdout=subprocess.PIPE, text=True,
        ).stdout.strip()
        result = make("-n", "cover-changed", "SINCE=HEAD")
        if listed:
            self.assertIn("--changed-since HEAD " + listed, result.stdout)
        else:
            self.assertIn("no production source changed since HEAD", result.stdout)


if __name__ == "__main__":
    unittest.main()
