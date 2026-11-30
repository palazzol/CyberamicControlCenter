#!/bin/bash
cd "$(dirname "$0")"
for dir in Cyberstar*/ ; do
    (cd "$dir" && ./build.sh) || { echo "Build failed for ${dir%/}"; exit 1; }
done
