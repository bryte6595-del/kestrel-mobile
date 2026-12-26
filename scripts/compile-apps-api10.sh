#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CACHE_DIR="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/kestrel-api10"
ANDROID_API_JAR="${ANDROID_API_JAR:-$CACHE_DIR/android-2.3.3.jar}"
ANDROID_API_URL="https://repo.maven.apache.org/maven2/com/google/android/android/2.3.3/android-2.3.3.jar"

valid_android_jar() {
    local jar_file="$1"
    local listing="$jar_file.list"
    jar tf "$jar_file" > "$listing" 2>/dev/null || return 1
    grep -q '^android/app/Activity.class$' "$listing" &&
        grep -q '^android/os/Bundle.class$' "$listing"
}

mkdir -p "$CACHE_DIR"
if [[ ! -s "$ANDROID_API_JAR" ]]; then
    temporary_jar="$ANDROID_API_JAR.download"
    trap 'rm -f "$temporary_jar" "$temporary_jar.list"' EXIT
    mirrors=(
        "$ANDROID_API_URL"
        "https://repo1.maven.org/maven2/com/google/android/android/2.3.3/android-2.3.3.jar"
        "https://maven.aliyun.com/repository/central/com/google/android/android/2.3.3/android-2.3.3.jar"
        "https://repo.huaweicloud.com/repository/maven/com/google/android/android/2.3.3/android-2.3.3.jar"
        "https://maven-central.storage-download.googleapis.com/maven2/com/google/android/android/2.3.3/android-2.3.3.jar"
    )
    downloaded=0
    for mirror in "${mirrors[@]}"; do
        echo "Fetching Android API 10 stubs from $mirror"
        if curl --fail --location --silent --show-error --retry 2 --retry-all-errors --retry-delay 2 "$mirror" --output "$temporary_jar" &&
           valid_android_jar "$temporary_jar"; then
            downloaded=1
            break
        fi
        rm -f "$temporary_jar" "$temporary_jar.list"
    done
    [[ "$downloaded" == "1" ]] || {
        echo "ERROR: could not fetch a valid Android 2.3.3/API 10 android.jar from any configured mirror" >&2
        exit 1
    }
    mv "$temporary_jar" "$ANDROID_API_JAR"
    rm -f "$temporary_jar.list"
    trap - EXIT
fi

valid_android_jar "$ANDROID_API_JAR" || {
    echo "ERROR: Android API 10 android.jar is invalid" >&2
    exit 1
}
rm -f "$ANDROID_API_JAR.list"

for app in KestrelHome KestrelNotes KestrelTorch; do
    source_dir="$ROOT/apps/$app/src"
    output_dir="$CACHE_DIR/classes/$app"
    mapfile -t sources < <(find "$source_dir" -type f -name '*.java' -print | sort)
    [[ "${#sources[@]}" -gt 0 ]] || {
        echo "ERROR: no Java sources found for $app" >&2
        exit 1
    }
    mkdir -p "$output_dir"
    echo "Compiling $app against Android 2.3.3 / API 10..."
    # Retain Java SE classes from JDK 8 while adding Android API 10 stubs.
    javac -Xlint:-options -source 7 -target 7 \
        -bootclasspath "$JAVA_HOME/jre/lib/rt.jar:$ANDROID_API_JAR" \
        -d "$output_dir" "${sources[@]}"
    echo "PASS: $app Java sources compile against API 10"
done

echo "API 10 Java compilation complete. This is not APK packaging or a full ROM build."
