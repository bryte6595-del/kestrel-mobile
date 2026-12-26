#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${1:-$PWD}"
failures=0
warnings=0

fail() {
    printf 'FAIL   %s\n' "$1"
    failures=$((failures + 1))
}
pass() {
    printf 'PASS   %s\n' "$1"
}
warn() {
    printf 'WARN   %s\n' "$1"
    warnings=$((warnings + 1))
}

if [[ ! -d "$WORKSPACE" ]]; then
    echo "ERROR: workspace directory does not exist: $WORKSPACE" >&2
    exit 2
fi
WORKSPACE="$(cd "$WORKSPACE" && pwd)"

echo "Kestrel Mobile Gingerbread build-host preflight"
echo "Target: Samsung Galaxy Ace GT-S5830 (cooper)"
echo "Workspace: $WORKSPACE"
echo "This check is read-only. It does not install packages, sync sources, build images or touch a phone."
echo

# The historical Gingerbread build requires a 64-bit Linux host.
if [[ "$(uname -s)" == "Linux" && "$(getconf LONG_BIT 2>/dev/null || true)" == "64" ]]; then
    pass "64-bit Linux host"
else
    fail "64-bit Linux is required (detected $(uname -s)/$(getconf LONG_BIT 2>/dev/null || echo unknown)-bit)"
fi

# Full legacy platform builds need substantial memory and workspace capacity.
read -r mem_kb swap_kb < <(awk '
    /^MemTotal:/  { mem=$2 }
    /^SwapTotal:/ { swap=$2 }
    END { print mem+0, swap+0 }
' /proc/meminfo 2>/dev/null || echo "0 0")
total_mem_kb=$((mem_kb + swap_kb))
if (( total_mem_kb >= 16 * 1024 * 1024 )); then
    pass "at least 16 GiB combined RAM and swap"
else
    fail "at least 16 GiB combined RAM and swap required; detected $((total_mem_kb / 1024 / 1024)) GiB"
fi
if (( swap_kb > 0 )); then
    pass "swap is available ($((swap_kb / 1024 / 1024)) GiB)"
else
    warn "no swap detected; swap is recommended even with sufficient RAM"
fi

available_kb="$(df -Pk "$WORKSPACE" | awk 'END {print $4+0}')"
if (( available_kb >= 30 * 1024 * 1024 )); then
    pass "at least 30 GiB free for one Gingerbread build"
else
    fail "30 GiB free required for one Gingerbread build; detected $((available_kb / 1024 / 1024)) GiB"
fi

# Check the exact historical tools instead of accepting modern substitutes.
for tool in repo git java javac python2 make; do
    if command -v "$tool" >/dev/null 2>&1; then
        pass "$tool found at $(command -v "$tool")"
    else
        fail "$tool is missing"
    fi
done

if command -v git >/dev/null 2>&1; then
    git_version="$(git --version | awk '{print $3}')"
    if [[ "$(printf '%s\n' "1.7" "$git_version" | sort -V | head -n1)" == "1.7" ]]; then
        pass "Git $git_version (minimum 1.7)"
    else
        fail "Git 1.7 or newer required; detected $git_version"
    fi
fi

if command -v java >/dev/null 2>&1; then
    java_version="$(java -version 2>&1 | head -n1 || true)"
    if [[ "$java_version" == *'1.6.'* ]]; then
        pass "JDK 6 runtime ($java_version)"
    else
        fail "JDK 6 required for this Gingerbread tree; detected $java_version"
    fi
fi
if command -v javac >/dev/null 2>&1; then
    javac_version="$(javac -version 2>&1 | head -n1 || true)"
    if [[ "$javac_version" == *'1.6.'* ]]; then
        pass "JDK 6 compiler ($javac_version)"
    else
        fail "JDK 6 compiler required; detected $javac_version"
    fi
fi

if command -v python2 >/dev/null 2>&1; then
    python2_version="$(python2 --version 2>&1 || true)"
    if [[ "$python2_version" =~ Python\ 2\.(6|7)(\.|$) ]]; then
        pass "Python 2.6/2.7 ($python2_version)"
    else
        fail "Python 2.6 or 2.7 required; detected $python2_version"
    fi
fi

if command -v make >/dev/null 2>&1; then
    make_version="$(make --version | head -n1)"
    if [[ "$make_version" =~ GNU\ Make\ 3\.(81|82)([^0-9]|$) ]]; then
        pass "GNU Make 3.81/3.82 ($make_version)"
    else
        fail "GNU Make 3.81 or 3.82 required; detected $make_version"
    fi
fi

echo
echo "Summary: $failures blocking issue(s), $warnings warning(s)."
if (( failures > 0 )); then
    echo "RESULT: NOT READY. Provision a compatible isolated legacy build host before syncing Android sources."
    exit 1
fi

echo "RESULT: HOST PREREQUISITES PASS. This does not prove source sync, APK compilation, ROM build or device compatibility."
