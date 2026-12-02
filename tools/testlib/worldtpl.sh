#!/bin/sh
# World template store of the test helpers (CC-0080, specs/007-test-world-templates). Test infrastructure.
# POSIX sh; runs the same on macOS (BSD userland) and Linux (GNU userland).
#
#   worldtpl.sh fetch <keyfile> <folder> <generated dir> <pid>
#   worldtpl.sh store <keyfile> <folder>
#   worldtpl.sh show <keyfile> <outcome> <seconds>
#
# The store is $COBOLCRAFT_BUILD/world-templates/. An entry <key>/ is a complete saved world folder; it appears
# in one step (copied to <key>.tmp.<pid>, then renamed). <key> is the SHA-256 of the key file's bytes (the
# settings record and the generation globals, written by the test helper), the identity (size, modification
# time) of the package libraries of the build, and the digest of <generated dir>/manifest.txt.
# A generating program holds <key>.lock, a symbolic link whose target is its pid (created atomically).
#
# Exit status of fetch:
#   0   hit: <folder> now holds a copy of the template (open it as an existing world)
#   10  miss: the caller holds the key's lock; it must create the world, save it and run `store`
#   2   a template exists but could not be copied (the folder was removed): create the world, do not store
#   3   waited more than CC_WORLD_TEMPLATE_WAIT seconds (default 900) for another generator: create, do not store
#   4   unusable (bad arguments, no COBOLCRAFT_BUILD, store not writable, no digest tool): create, do not store
# Exit status of store: 0 the template was published; 1 it was not (the lock is released either way).
# Every other status the caller treats like 4. The key file is removed by the command that ends the use of the key
# (fetch on a hit or a failure, store); its .digest companion (the key) stays until `show`.
# `store` also copies the key file to <key>.tplkey beside the entry, so the settings (seed text...) can be read with
# `strings`. `show` prints the helper's line `WORLD-TEMPLATE <outcome> <seconds>s <key>` (key `-` when none was computed)
# and removes the .digest companion; tools/runtests.py collects these lines into <build>/world-template-log.txt.

mode=$1
keyfile=$2
folder=$3

hash_stdin() {
    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 | cut -d ' ' -f 1
    elif command -v sha256sum >/dev/null 2>&1; then
        sha256sum | cut -d ' ' -f 1
    else
        cksum | tr ' ' '-'
    fi
}

# size and modification time (nanoseconds where python3 is there, else ls's minute) of a file
file_identity() {
    python3 -c 'import os,sys;s=os.stat(sys.argv[1]);print(s.st_size,s.st_mtime_ns)' "$1" 2>/dev/null ||
        { wc -c <"$1" | tr -d ' '; LC_ALL=C ls -ln "$1" | awk '{print $6, $7, $8}'; }
}

pid_alive() {
    [ -n "$1" ] && kill -0 "$1" 2>/dev/null
}

compute_key() {
    gen=$1
    [ -n "$gen" ] || gen=${CC_GENERATED_DIR:-/tmp/cc-test/generated}
    gen=$(printf '%s' "$gen" | sed 's/[[:space:]]*$//')
    if [ -f "$gen/manifest.txt" ]; then
        manifest=$(hash_stdin <"$gen/manifest.txt")
    else
        manifest=nomanifest
    fi
    {
        cat "$keyfile"
        for pkg in core content formats proto shim; do
            for lib in "$COBOLCRAFT_BUILD/$pkg/lib$pkg.dylib" "$COBOLCRAFT_BUILD/$pkg/lib$pkg.a"; do
                if [ -f "$lib" ]; then
                    printf 'lib %s %s\n' "$pkg" "$(file_identity "$lib")"
                    break
                fi
            done
        done
        printf 'gen %s\n' "$manifest"
    } | hash_stdin
}

cleanup_key() {
    rm -f "$keyfile"
}

case "$mode" in
fetch)
    gendir=$4
    pid=$5
    if [ -z "$keyfile" ] || [ -z "$folder" ] || [ -z "$COBOLCRAFT_BUILD" ] || [ ! -f "$keyfile" ] || [ -z "$pid" ]; then
        cleanup_key
        exit 4
    fi
    store=$COBOLCRAFT_BUILD/world-templates
    mkdir -p "$store" 2>/dev/null || { cleanup_key; exit 4; }
    key=$(compute_key "$gendir")
    case "$key" in "" | *[!0-9a-zA-Z-]*) cleanup_key; exit 4 ;; esac
    printf '%s\n' "$key" >"$keyfile.digest" || { cleanup_key; exit 4; }
    limit=${CC_WORLD_TEMPLATE_WAIT:-900}
    waited=0
    while :; do
        if [ -d "$store/$key" ]; then
            rm -rf "$folder"
            mkdir -p "$(dirname "$folder")" 2>/dev/null
            if cp -R "$store/$key" "$folder" 2>/dev/null; then
                cleanup_key
                exit 0
            fi
            rm -rf "$folder"
            cleanup_key
            exit 2
        fi
        if ln -s "$pid" "$store/$key.lock" 2>/dev/null; then
            # A template that appeared between the check and the lock is used instead of generated again.
            if [ -d "$store/$key" ]; then
                rm -f "$store/$key.lock"
                continue
            fi
            exit 10
        fi
        holder=$(readlink "$store/$key.lock" 2>/dev/null)
        if [ -z "$holder" ] && [ ! -L "$store/$key.lock" ]; then
            continue    # released in the meantime
        fi
        if ! pid_alive "$holder"; then
            # The generator died: take the lock over. mv is atomic, so only one waiter removes this lock.
            if mv "$store/$key.lock" "$store/$key.dead.$$" 2>/dev/null; then
                moved=$(readlink "$store/$key.dead.$$" 2>/dev/null)
                if [ "$moved" != "$holder" ] && pid_alive "$moved"; then
                    mv "$store/$key.dead.$$" "$store/$key.lock" 2>/dev/null    # took a live lock: put it back
                else
                    rm -f "$store/$key.dead.$$"
                fi
            fi
            continue
        fi
        if [ "$waited" -ge "$limit" ]; then
            cleanup_key
            exit 3
        fi
        sleep 1
        waited=$((waited + 1))
    done
    ;;
store)
    if [ -z "$keyfile" ] || [ -z "$folder" ] || [ -z "$COBOLCRAFT_BUILD" ] || [ ! -f "$keyfile.digest" ]; then
        cleanup_key
        exit 1
    fi
    store=$COBOLCRAFT_BUILD/world-templates
    key=$(cat "$keyfile.digest")
    status=1
    if [ -n "$key" ] && [ ! -d "$store/$key" ] && [ -d "$folder" ] &&
        cp -R "$folder" "$store/$key.tmp.$$" 2>/dev/null &&
        mv "$store/$key.tmp.$$" "$store/$key" 2>/dev/null; then
        status=0
        cp "$keyfile" "$store/$key.tplkey" 2>/dev/null
    fi
    rm -rf "$store/$key.tmp.$$"
    [ -n "$key" ] && rm -f "$store/$key.lock"
    cleanup_key
    exit $status
    ;;
show)
    key=-
    [ -f "$keyfile.digest" ] && key=$(cat "$keyfile.digest")
    [ -n "$key" ] || key=-
    printf 'WORLD-TEMPLATE %s %ss %s\n' "$folder" "$4" "$key"
    rm -f "$keyfile.digest"
    ;;
*)
    exit 4
    ;;
esac
