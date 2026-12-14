# MyWeBypass

Jailbreak-detection bypass for the **My WE** app (Telecom Egypt — bundle id `com.te.wemobile`),
a React Native application. Lets the app run on a jailbroken device without showing the
**"Device is jailbroken"** screen.

## How it works

The app's jailbreak check lives in a React Native native module:
`-[SecurityModule isRoot:rejecter:]`, which resolves a JS `Promise<bool>`.

This tweak swizzles that method (using `imp_implementationWithBlock` + `method_setImplementation`
— pure Objective-C runtime, no Substrate link dependency) so it always resolves `false`
("not jailbroken") and never runs the real detection.

```objc
Class  cls = objc_getClass("SecurityModule");
Method m   = class_getInstanceMethod(cls, NSSelectorFromString(@"isRoot:rejecter:"));
IMP    imp = imp_implementationWithBlock(^(id self, void(^resolve)(id), void(^reject)(id,id,id)){
    if (resolve) resolve(@NO);
});
method_setImplementation(m, imp);
```

## Important: Choicy configuration (required)

On a heavily tweaked device, unrelated tweaks injected into the app break React Native's
TurboModule registration and crash it on launch with:

```
Invariant Violation: TurboModuleRegistry.getEnforcing(...): 'ImageLoader' could not be found.
```

Fix with **Choicy** → open **My WE** → set:

- **Custom Tweak Configuration:** ON
- **Mode:** Allow
- **Allowed Tweaks:** `MyWeBypass` only

This injects only this tweak into the app and blocks all others.

## Tested on

| Component | Version |
|-----------|---------|
| My WE app | **9.2 (build 116)** |
| iOS       | **16.5 (20F66)** |
| Device    | **iPhone 14 Pro (iPhone15,3)** |
| Jailbreak | **Dopamine (rootless, `/var/jb`)** / ElleKit |

## Files

| File | Purpose |
|------|---------|
| `MyWeBypass.m`     | Source |
| `MyWeBypass.dylib` | Prebuilt arm64 binary (iOS 15+) — sign with `ldid -S` before use |
| `MyWeBypass.plist` | MobileSubstrate / ElleKit filter (targets `com.te.wemobile`) |
| `build.sh`         | Recompile on macOS (needs Xcode command-line tools) |

## Build

```bash
./build.sh
```

## Install (rootless jailbreak)

```bash
# copy the dylib + plist to the device, then on-device:
ldid -S MyWeBypass.dylib
cp MyWeBypass.dylib MyWeBypass.plist /var/jb/Library/MobileSubstrate/DynamicLibraries/
```

Re-launch My WE. Configure Choicy as described above.

## License

MIT — see [LICENSE](LICENSE).
