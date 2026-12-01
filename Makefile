# Top-level commands (contracts/test-harness.md §1). Every output goes under build/.
#   make bootstrap       check prerequisites, create build/, compile shaders
#   make / make build    build/bin/cobolcraft and build/bin/cobolcraft-server (-debug; the shim's C at -O2)
#   make build RELEASE=1 the same non-debug with -O2, under build/release/bin (gates and coverage stay -debug)
#   make test            build and run every package's test programs, then the Convergence tests
#                        (tests/convergence: cross-package acceptance tests)
#   make lint            lint every package
#   make coverage        instrumented test run, then fail on any never-executed production line
#   make gate            lint + build + coverage (with the Convergence tests), plus the tools package's tests
#   make gate-<pkg>      the same scoped to shim, formats, proto, content, extract, core, server, client or tools
#   make cover-changed SINCE=<ref> [ONLY="<test name or pattern> ..."]
#                        a branch's check of its own work (intermediate, never a gate): an instrumented run of
#                        the ONLY test programs (default: every test of the packages with changed production
#                        sources), then fail on any production line changed since the tree left <ref> that the
#                        run never executed
#   make gate-tables     generated registry copybooks match the generator (tools/gen/gen_tables.py --check)
#   make contract-wire   generated contract tests of the wire seams only (intermediate: no coverage, never a gate)
#   make contract-play   generated contract tests of the play to core hooks (intermediate, as contract-wire)
#   make contract-content   generated contract tests of the content to core recipes seam (intermediate)
#   make contract-affected   the seams whose paths changed against BASE (default HEAD) and untracked files
#   make gate-contract   wire fixtures parse, contract probes, lint of contract/
#   make clean           remove build/
#
# JOBS (default: the number of processors) is how many compiles and test programs run at a time; builds are
# incremental (tools/package.mk), so no command needs a clean build/ first.
# CC_CCACHE (default auto: used when ccache is on PATH; 1 forces it, 0 turns it off) compiles every C file, the C that cobc
# generates included, through ccache, shared across worktrees (tools/package.mk; tools/ccache-check.sh shows its hits).

PYTHON   := python3
BUILD    := $(CURDIR)/build
RELEASE  ?= 0
# Non-debug build: -O2 instead of -debug, kept under build/release so objects of the two never mix.
ifeq ($(RELEASE),1)
BUILD    := $(CURDIR)/build/release
endif
COVBUILD := $(BUILD)/coverage
PKGS     := shim formats proto content extract core server client
JOBS     ?= $(shell sysctl -n hw.ncpu)
export JOBS

# Packages each package links against, and each package's build targets.
DEPS_shim   :=
DEPS_formats := shim
DEPS_proto  := shim
DEPS_content := shim proto formats
DEPS_extract := shim proto formats content
DEPS_core   := shim proto formats content
DEPS_server := shim formats proto content core
DEPS_client := shim formats proto content core
TARGETS_shim   := lib
TARGETS_formats := lib
TARGETS_proto  := lib
TARGETS_content := lib
TARGETS_extract := lib bin
TARGETS_core   := lib
TARGETS_server := lib bin
TARGETS_client := lib bin

.PHONY: build bootstrap test lint coverage gate gate-tools gate-contract gate-tables clean contract-wire contract-play contract-content contract-affected cover-changed $(addprefix gate-,$(PKGS))
.DEFAULT_GOAL := build

build:
	$(foreach p,$(PKGS),$(MAKE) -j $(JOBS) -C $(p) $(TARGETS_$(p)) BUILD=$(BUILD) &&) true

bootstrap:
	sh tools/bootstrap.sh

test:
	$(PYTHON) tools/runtests.py --build $(BUILD) $(PKGS) convergence

lint:
	status=0; $(foreach p,$(PKGS) tools tests/convergence,$(MAKE) -C $(p) lint || status=1;) exit $$status

# The Convergence tests run with the packages' instrumented libraries, so their lines count too;
# they also run the instrumented programs (whose src/main.cob objects live under
# $(COVBUILD)/convergence/obj).
# An instrumented test program also writes its own .gcda into the package folder it ran from; a stale
# one makes the forked children of a changed test print gcov merge errors, so both are cleared.
# A gate run starts with no world templates (tools/testlib/worldtpl.sh): the first test program per key generates
# its world in this instrumented run, so world generation stays covered and no template carries a stale world in.
coverage:
	if [ -d $(COVBUILD) ]; then find $(COVBUILD) -name '*.gcda' -delete; fi
	rm -rf $(COVBUILD)/world-templates
	find $(PKGS) tests/convergence -maxdepth 1 -name '*.gcda' -delete
	$(PYTHON) tools/runtests.py --coverage --build $(COVBUILD) $(PKGS) convergence
	$(PYTHON) tools/coverage.py --build $(COVBUILD) $(PKGS)

gate:
	$(MAKE) lint
	$(MAKE) build
	$(MAKE) coverage
	$(MAKE) -C tools tests

# gate-<pkg>: lint, build (the dependencies' libraries, then the package), instrumented tests,
# coverage of the package's production sources.
define GATE_RULE
gate-$(1):
	$$(MAKE) -C $(1) lint
	$$(foreach d,$$(DEPS_$(1)),$$(MAKE) -j $$(JOBS) -C $$(d) lib BUILD=$$(BUILD) &&) true
	$$(MAKE) -j $$(JOBS) -C $(1) $$(TARGETS_$(1)) BUILD=$$(BUILD)
	if [ -d $$(COVBUILD)/$(1) ]; then find $$(COVBUILD)/$(1) -name '*.gcda' -delete; fi
	rm -rf $$(COVBUILD)/world-templates
	find $(1) -maxdepth 1 -name '*.gcda' -delete
	$$(PYTHON) tools/runtests.py --coverage --build $$(COVBUILD) $(1)
	$$(PYTHON) tools/coverage.py --build $$(COVBUILD) $(1)
endef
$(foreach p,$(PKGS),$(eval $(call GATE_RULE,$(p))))

# The tools package is excluded from coverage and compiles nothing: its gate is lint and tests.
gate-tools: gate-tables
	$(MAKE) -C tools lint
	$(MAKE) -C tools tests

# The generated registry copybooks under content/copy/gen/ equal a fresh regeneration (drift gate).
gate-tables:
	$(PYTHON) tools/gen/gen_tables.py --check
	$(PYTHON) tools/gen/gen_contract.py --check

# Scoped contract runs (contract/cases/README.md). They run the generated contract programs of a seam
# group through runtests.py --only, so they build only those programs and their libraries, and they skip
# tools/coverage.py: a subset run would report false gaps. The full gates stay the terminal check.
# A new seam group is one more target like contract-wire (its table name prefix after --only-args).
contract-wire:
	$(PYTHON) tools/gen/gen_contract.py --check
	$(PYTHON) tools/runtests.py --build $(BUILD) $(shell $(PYTHON) tools/gen/gen_contract.py --only-args wire)

contract-play:
	$(PYTHON) tools/gen/gen_contract.py --check
	$(PYTHON) tools/runtests.py --build $(BUILD) $(shell $(PYTHON) tools/gen/gen_contract.py --only-args play)

contract-content:
	$(PYTHON) tools/gen/gen_contract.py --check
	$(PYTHON) tools/runtests.py --build $(BUILD) $(shell $(PYTHON) tools/gen/gen_contract.py --only-args content)

BASE ?= HEAD
AFFECTED_ARGS = $(shell $(PYTHON) tools/gen/gen_contract.py --affected-args --base $(BASE))
contract-affected:
	$(PYTHON) tools/gen/gen_contract.py --check
	$(if $(AFFECTED_ARGS),$(PYTHON) tools/runtests.py --build $(BUILD) $(AFFECTED_ARGS),@echo "contract-affected: no seam affected by the changes against $(BASE)")

# cover-changed: see the head of this file. The instrumented build is the gates' (build/coverage), kept
# between runs; the counts of earlier runs are cleared first, as the gates do. Both steps always run; the
# target fails when either does.
CHANGED_PKGS = $(shell $(PYTHON) tools/coverage.py --changed-since $(SINCE) --list-packages)
cover-changed:
	@test -n "$(SINCE)" || { echo "cover-changed: set SINCE=<ref>, the branch this work started from"; exit 2; }
	@test -n "$(CHANGED_PKGS)" || { echo "cover-changed: no production source changed since $(SINCE)"; exit 2; }
	if [ -d $(COVBUILD) ]; then find $(COVBUILD) -name '*.gcda' -delete; fi
	find $(PKGS) -maxdepth 1 -name '*.gcda' -delete
	status=0; \
	$(PYTHON) tools/runtests.py --coverage --build $(COVBUILD) $(if $(ONLY),$(addprefix --only ,$(ONLY)),$(CHANGED_PKGS)) || status=1; \
	$(PYTHON) tools/coverage.py --build $(COVBUILD) --changed-since $(SINCE) $(CHANGED_PKGS) || status=1; \
	exit $$status

# Foundational gate: every wire fixture parses, every contract header and copybook compiles in a
# probe program (tools/probe, once it exists), and the contract headers lint.
gate-contract: gate-tables
	$(PYTHON) tools/contract_check.py
	$(if $(wildcard tools/probe/Makefile),$(MAKE) -C tools/probe run BUILD=$(BUILD))
	$(PYTHON) tools/lint.py $(wildcard contract/include/*.h)

clean:
	rm -rf $(CURDIR)/build
