#!/bin/bash
set -e
cd "$(dirname "$0")"
export PATH="$PWD/tools/jdk-21.0.13.1+2/bin:$PATH"
rm -rf build && mkdir build
javac -encoding UTF-8 -d build $(find src -name '*.java')
cp -r data assets build/
echo "Main-Class: game.PrehistoricTribesWindows" > build/manifest.mf
jar cfm PrehistoricTribes.jar build/manifest.mf -C build game -C build data -C build assets
echo "Built PrehistoricTribes.jar"
