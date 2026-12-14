#!/bin/bash
# Quick clang build of MyWeBypass.dylib (macOS, no Theos required).
set -e
cd "$(dirname "$0")"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
clang -arch arm64 -dynamiclib -isysroot "$SDK" -mios-version-min=15.0 \
  -framework Foundation -lobjc -o MyWeBypass.dylib MyWeBypass.m
echo "Built MyWeBypass.dylib"
echo "On device: ldid -S MyWeBypass.dylib && copy MyWeBypass.{dylib,plist} to"
echo "  /var/jb/Library/MobileSubstrate/DynamicLibraries/"
