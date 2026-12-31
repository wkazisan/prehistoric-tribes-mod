#!/bin/bash
# Prehistoric Tribes J2ME (MIDP-2.0/CLDC-1.0) build pipeline.
# Compiles src/game/*.java + src/javax/microedition stubs with JDK 8
# (-source 1.4 -target 1.4 => class major 48), stages resources + original
# data files, jars PrehistoricTribes-J2ME.jar, verifies major 48 on every
# class, and runs a d8 dex-conversion test (what J2ME Loader does on-device).
# Private personal use only.
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$PWD"

# ---------- locate JDK 8 (only JDK <=8 still accepts -source/-target 1.4) ----------
find_jdk8() {
  local c
  for c in "${JAVA8_HOME:-}" "$ROOT/tools/jdk8" "$ROOT/../tools/jdk8" \
           "$HOME/workspace/tools/jdk8" /tmp/jdk8 /usr/lib/jvm/*8*/; do
    [ -n "$c" ] && [ -x "$c/bin/javac" ] || continue
    if "$c/bin/javac" -version 2>&1 | grep -q 'javac 1\.8'; then
      (cd "$c" && pwd); return 0
    fi
  done
  return 1
}
JDK8="$(find_jdk8 || true)"
if [ -z "$JDK8" ]; then
  echo "JDK 8 not found - downloading Temurin 8 to ../tools/jdk8 ..."
  mkdir -p ../tools
  curl -fL --retry 3 -o ../tools/jdk8.tar.gz \
    'https://api.adoptium.net/v3/binary/latest/8/ga/linux/x64/jdk/hotspot/normal/eclipse'
  mkdir -p ../tools/jdk8
  tar -xzf ../tools/jdk8.tar.gz -C ../tools/jdk8 --strip-components=1
  JDK8="$(cd ../tools/jdk8 && pwd)"
fi
echo "JDK8:  $JDK8 ($("$JDK8/bin/javac" -version 2>&1))"

# ---------- locate d8 + a modern java to run it (d8 34 needs java >= 11 on PATH) ----------
D8="${D8:-}"
if [ -z "$D8" ]; then
  for c in "$(command -v d8 || true)" \
           "$HOME"/workspace/tools/android-sdk/build-tools/*/d8 \
           "${ANDROID_HOME:-/nonexistent}"/build-tools/*/d8 \
           "${ANDROID_SDK_ROOT:-/nonexistent}"/build-tools/*/d8; do
    [ -n "$c" ] && [ -x "$c" ] && D8="$c"   # last match = newest build-tools
  done
fi
MODERN_JAVA_BIN=""
for c in "$ROOT"/../tools/jdk-*/bin "$HOME/workspace/tools/jdk/bin" "$(dirname "$(command -v java || echo /nonexistent/java)")"; do
  [ -x "$c/java" ] && MODERN_JAVA_BIN="$c" && break
done
echo "d8:    ${D8:-NOT FOUND (dex test will be skipped)}"
echo "java for d8: ${MODERN_JAVA_BIN:-none}"

# ---------- resources: res2/ wins over res/ ----------
RES=""
for c in res2 res; do
  if [ -d "$c" ] && [ -n "$(ls -A "$c" 2>/dev/null)" ]; then RES="$c"; break; fi
done
[ -n "$RES" ] || { echo "ERROR: neither res2/ nor res/ has files"; exit 1; }
echo "res:   $RES/"
[ -f manifest.mf ] || { echo "ERROR: manifest.mf missing"; exit 1; }

# ---------- compile: game + stubs, Java 1.4 bytecode ----------
rm -rf build48 stage dex-test
mkdir -p build48 stage
# shellcheck disable=SC2046
"$JDK8/bin/javac" -source 1.4 -target 1.4 -encoding UTF-8 -Xlint:-options \
  -d build48 $(find src -name '*.java' | sort)
echo "compiled: $(find build48 -name '*.class' | wc -l) classes -> build48/"

# ---------- stage jar contents ----------
# javax.microedition stubs are compile-time only: the MIDP runtime
# (phone / J2ME Loader) provides them, so they stay out of the jar
# (same as the previous build48/stage). INCLUDE_STUBS=1 overrides.
cp -r build48/game stage/
[ "${INCLUDE_STUBS:-0}" = "1" ] && cp -r build48/javax stage/
cp -r "$RES"/. stage/
# Original data files the game reads from the jar root. Prefer the copy in
# $RES/; fall back to ../data/ (extracted from the original v0.0.20 jar).
# a + ma are required; pd0 and 0/s, 0/t are staged when available.
for f in a ma pd0 0/s 0/t; do
  if [ ! -f "stage/$f" ] && [ -f "../data/$f" ]; then
    mkdir -p "stage/$(dirname "$f")"
    cp "../data/$f" "stage/$f"
    echo "data:  $f <- ../data/$f"
  fi
done
for f in a ma; do
  [ -f "stage/$f" ] || { echo "ERROR: required data file '$f' not in $RES/ or ../data/"; exit 1; }
done
for f in pd0 0/s 0/t; do
  [ -f "stage/$f" ] || echo "WARN: optional data file '$f' not staged (not in $RES/ or ../data/)"
done

# ---------- jar ----------
"$JDK8/bin/jar" cfm PrehistoricTribes-J2ME.jar manifest.mf -C stage .
echo "jar:   PrehistoricTribes-J2ME.jar ($("$JDK8/bin/jar" tf PrehistoricTribes-J2ME.jar | grep -vc '/$') files)"
"$JDK8/bin/jar" tf PrehistoricTribes-J2ME.jar | grep -E '\.class$|^(a|ma|pd0|0/[st])$|^META-INF/MANIFEST.MF$' | sort | sed 's/^/  /'

# ---------- verify every class is major 48 (Java 1.4) ----------
python3 - <<'PY'
import os, struct, sys, zipfile
bad = []
def check(name, data):
    major = struct.unpack('>H', data[6:8])[0]
    print("  major %d  %s" % (major, name))
    if major != 48:
        bad.append(name)
for dp, _, fs in os.walk('build48'):
    for f in sorted(fs):
        if f.endswith('.class'):
            p = os.path.join(dp, f)
            check(p, open(p, 'rb').read(8))
with zipfile.ZipFile('PrehistoricTribes-J2ME.jar') as z:
    for n in sorted(z.namelist()):
        if n.endswith('.class'):
            check('jar:' + n, z.read(n)[:8])
if bad:
    print('ERROR: non-48 classes:', bad); sys.exit(1)
print('major-48 check: OK')
PY

# ---------- d8 dex test (J2ME Loader converts the jar to dex on-device) ----------
if [ -n "$D8" ] && [ -n "$MODERN_JAVA_BIN" ]; then
  mkdir -p dex-test
  PATH="$MODERN_JAVA_BIN:$PATH" "$D8" --min-api 21 \
    --output dex-test PrehistoricTribes-J2ME.jar
  [ -f dex-test/classes.dex ] || { echo "ERROR: d8 produced no classes.dex"; exit 1; }
  echo "d8 dex test: OK -> dex-test/classes.dex"
else
  echo "WARN: d8 or modern java missing - dex test skipped"
fi

# ---------- sizes ----------
echo "sizes:"
ls -lh PrehistoricTribes-J2ME.jar manifest.mf | awk '{print "  " $5 "  " $9}'
[ -f dex-test/classes.dex ] && ls -lh dex-test/classes.dex | awk '{print "  " $5 "  " $9}'
du -sh stage build48 "$RES" | sed 's/^/  /'
echo "BUILD OK"
