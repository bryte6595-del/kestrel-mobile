#!/usr/bin/env bash
set -euo pipefail

TOOLS="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/kestrel-legacy-tools"
BIN="$TOOLS/bin"
mkdir -p "$BIN"

if [[ "$(uname -s)" != "Linux" || "$(getconf LONG_BIT)" != "64" ]]; then
    echo "ERROR: Gingerbread source build requires 64-bit Linux." >&2
    exit 1
fi

sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    build-essential gcc-multilib g++-multilib \
    git gnupg flex bison gperf zip unzip curl wget \
    zlib1g-dev libc6-dev-i386 libncurses-dev libncurses5-dev \
    lib32z1 lib32stdc++6 lib32gcc-s1 lib32ncurses6 \
    libgl1-mesa-dev libx11-dev libreadline-dev libxml2-utils xsltproc \
    bc tofrodos python2.7

[[ -x /usr/bin/python2.7 ]] || {
    echo "ERROR: Ubuntu Python 2.7 package was not installed." >&2
    exit 1
}
ln -sf /usr/bin/python2.7 "$BIN/python2"
ln -sf /usr/bin/python2.7 "$BIN/python"

# Install the official Google repo launcher with its published checksum.
repo_tmp="$TOOLS/repo.download"
curl --fail --location --retry 3 https://storage.googleapis.com/git-repo-downloads/repo --output "$repo_tmp"
curl --fail --location --retry 3 https://storage.googleapis.com/git-repo-downloads/repo.asc --output "$repo_tmp.asc"
gpg --keyserver hkps://keyserver.ubuntu.com --recv-keys 8BB9AD793E8E6153AF0F9A4416530D5E920F5C65
gpg --verify "$repo_tmp.asc" "$repo_tmp"
install -m 0755 "$repo_tmp" "$BIN/repo"
rm -f "$repo_tmp" "$repo_tmp.asc"

# Obtain a free Azul Zulu JDK 6 package and its SHA-256 from Azul's metadata API.
metadata="$TOOLS/zulu6-metadata.json"
api='https://api.azul.com/metadata/v1/zulu/packages/?java_version=6.0.119&os=linux&arch=x64&archive_type=tar.gz&java_package_type=jdk&release_status=ga&availability_types=CA&certifications=tck&latest=true&page=1&page_size=100&include_fields=sha256_hash'
curl --fail --location --retry 3 "$api" --output "$metadata"
read -r jdk_url jdk_sha < <(python3 - "$metadata" <<'PY'
import json, sys
items = json.load(open(sys.argv[1]))
matches = [p for p in items if p.get("name", "").endswith("jdk6.0.119-linux_x64.tar.gz") and p.get("sha256_hash")]
if not matches:
    raise SystemExit("Azul metadata did not return the pinned JDK 6.0.119 Linux x64 archive and SHA-256")
p = matches[0]
print(p["download_url"], p["sha256_hash"])
PY
)
[[ -n "$jdk_url" && -n "$jdk_sha" ]] || {
    echo "ERROR: failed to resolve verified Azul JDK 6 package." >&2
    exit 1
}
jdk_archive="$TOOLS/zulu6.tar.gz"
curl --fail --location --retry 3 "$jdk_url" --output "$jdk_archive"
echo "$jdk_sha  $jdk_archive" | sha256sum -c -
mkdir -p "$TOOLS/jdk6"
tar -xzf "$jdk_archive" -C "$TOOLS/jdk6"
JAVA_HOME="$(find "$TOOLS/jdk6" -mindepth 1 -maxdepth 1 -type d -print -quit)"
[[ -x "$JAVA_HOME/bin/java" && -x "$JAVA_HOME/bin/javac" ]] || {
    echo "ERROR: extracted Azul archive does not contain a JDK." >&2
    exit 1
}

# Build GNU Make 3.81 with the known glibc glob compatibility fix.
make_src="$TOOLS/make-3.81"
make_archive="$TOOLS/make-3.81.tar.gz"
curl --fail --location --retry 3 https://ftp.gnu.org/gnu/make/make-3.81.tar.gz --output "$make_archive"
rm -rf "$make_src"
mkdir -p "$make_src"
tar -xzf "$make_archive" --strip-components=1 -C "$make_src"
python3 - "$make_src/glob/glob.c" <<'PY'
import pathlib, sys
p = pathlib.Path(sys.argv[1])
s = p.read_text()
old1 = "#ifdef __GNU_LIBRARY__\n# ifdef __GNUC__\n__inline"
new1 = "#ifndef __GNU_LIBRARY__\n# ifdef __GNUC__\n__inline"
old2 = "#ifndef __GNU_LIBRARY__\n# undef GLOB_ERR"
new2 = "#ifdef __GNU_LIBRARY__\n# undef GLOB_ERR"
if old1 not in s or old2 not in s:
    raise SystemExit("GNU Make 3.81 glibc compatibility patch context did not match")
s = s.replace(old1, new1, 1).replace(old2, new2, 1)
p.write_text(s)
PY
(
    cd "$make_src"
    ./configure --prefix="$TOOLS/make381"
    make -j2
    make install
)
"$TOOLS/make381/bin/make" --version | grep -q 'GNU Make 3.81'

export JAVA_HOME
export PATH="$JAVA_HOME/bin:$TOOLS/make381/bin:$BIN:$PATH"
java -version
javac -version
python2 --version
make --version
repo version

if [[ -n "${GITHUB_ENV:-}" ]]; then
    echo "JAVA_HOME=$JAVA_HOME" >> "$GITHUB_ENV"
fi
if [[ -n "${GITHUB_PATH:-}" ]]; then
    echo "$JAVA_HOME/bin" >> "$GITHUB_PATH"
    echo "$TOOLS/make381/bin" >> "$GITHUB_PATH"
    echo "$BIN" >> "$GITHUB_PATH"
fi

echo "PASS: verified JDK 6, Python 2.7, GNU Make 3.81 and repo tool installed."
