#!/bin/bash
# Rebuild MyWeBypass.dylib for My WE (com.te.wemobile) jailbreak-detection bypass.
set -e
cd "$(dirname "$0")"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
clang -arch arm64 -dynamiclib -isysroot "$SDK" -mios-version-min=15.0 \
  -framework Foundation -lobjc -o MyWeBypass.dylib MyWeBypass.m
echo "Built MyWeBypass.dylib"
echo "Deploy: scp to device, then on device: ldid -S MyWeBypass.dylib &&"
echo "  cp MyWeBypass.dylib MyWeBypass.plist /var/jb/Library/MobileSubstrate/DynamicLibraries/"
