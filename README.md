<div align="center">

# MyWeBypass

**Jailbreak-detection bypass for the My WE app** — run Telecom Egypt's *My WE* on a jailbroken device without the “Device is jailbroken” wall.

[![Platform](https://img.shields.io/badge/platform-iOS-black.svg?logo=apple)](https://www.apple.com/ios/)
[![iOS](https://img.shields.io/badge/iOS-15.0%2B-blue.svg)]()
[![Jailbreak](https://img.shields.io/badge/jailbreak-rootless%20(Dopamine%2FElleKit)-9cf.svg)]()
[![Tweak](https://img.shields.io/badge/type-MobileSubstrate%20tweak-orange.svg)]()
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

</div>

---

## Overview

**My WE** (`com.te.wemobile`) is a React Native app that refuses to run on jailbroken
devices, showing a **“Device is jailbroken”** dialog. `MyWeBypass` is a lightweight
MobileSubstrate / ElleKit tweak that neutralizes that check so the app launches normally.

## How it works

The jailbreak check lives in a React Native native module, `-[SecurityModule isRoot:rejecter:]`,
which resolves a JavaScript `Promise<bool>`. The tweak swizzles that method — using pure
Objective-C runtime (`imp_implementationWithBlock` + `method_setImplementation`, **no Substrate
link dependency**) — so it always resolves `false` and the real detection never runs.

```objc
Class  cls = objc_getClass("SecurityModule");
Method m   = class_getInstanceMethod(cls, NSSelectorFromString(@"isRoot:rejecter:"));
IMP    imp = imp_implementationWithBlock(^(id self, void(^resolve)(id), void(^reject)(id,id,id)){
    if (resolve) resolve(@NO);          // report: not jailbroken
});
method_setImplementation(m, imp);
```

## ⚠️ Required: Choicy configuration

On a heavily tweaked device, unrelated tweaks injected into the app break React Native’s
TurboModule registration and crash it on launch:

```
Invariant Violation: TurboModuleRegistry.getEnforcing(...): 'ImageLoader' could not be found.
```

Isolate the app with **[Choicy](https://github.com/opa334/Choicy)** → open **My WE** and set:

| Setting | Value |
| --- | --- |
| Custom Tweak Configuration | **On** |
| Mode | **Allow** |
| Allowed Tweaks | **`MyWeBypass`** only |

This injects only this tweak into the app and blocks everything else.

## Compatibility

| Component | Tested |
| --- | --- |
| **My WE app** | 9.2 (build 116) |
| **iOS** | 16.5 (20F66) |
| **Device** | iPhone 14 Pro (`iPhone15,3`) |
| **Jailbreak** | Dopamine (rootless, `/var/jb`) · ElleKit |

> Other iOS versions and devices are likely fine as long as the app keeps the same
> `SecurityModule.isRoot` check; the hook is version-agnostic.

## Installation

### Option A — prebuilt dylib

```bash
# copy MyWeBypass.dylib + MyWeBypass.plist to the device, then on-device:
ldid -S MyWeBypass.dylib
cp MyWeBypass.dylib MyWeBypass.plist /var/jb/Library/MobileSubstrate/DynamicLibraries/
```

Re-launch My WE, then configure Choicy as above.

### Option B — build from source (macOS, clang)

```bash
./build.sh
```

### Option C — build a .deb (Theos)

```bash
export THEOS=~/theos
make package      # produces a versioned .deb under ./packages
make install      # build, copy to device, and respring (set THEOS_DEVICE_IP)
```

## Repository layout

| File | Purpose |
| --- | --- |
| `MyWeBypass.m` | Tweak source |
| `MyWeBypass.plist` | Injection filter (`com.te.wemobile` only) |
| `MyWeBypass.dylib` | Prebuilt arm64 binary (iOS 15+) |
| `build.sh` | Quick clang build (macOS) |
| `Makefile` · `control` | Theos packaging (`.deb`) |

## Disclaimer

Provided for educational and interoperability purposes on devices you own. Not affiliated
with or endorsed by Telecom Egypt / WE. Use at your own risk.

## License

[MIT](LICENSE) © Ahmed Hesham
