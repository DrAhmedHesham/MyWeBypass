<div align="center">

# MyWeBypass

**Run My WE on a jailbroken phone.**

![version](https://img.shields.io/badge/version-0.0.2-orange?style=flat-square)
![iOS](https://img.shields.io/badge/iOS-15%2B-black?style=flat-square&logo=apple)
![jailbreak](https://img.shields.io/badge/jailbreak-rootless-blue?style=flat-square)
![needs](https://img.shields.io/badge/needs-Choicy-brightgreen?style=flat-square)
![built with](https://img.shields.io/badge/built%20with-Theos-peru?style=flat-square)

</div>

My WE (`com.te.wemobile`) checks for a jailbreak when it starts and throws up a
**"Device is jailbroken"** screen. This little tweak hooks that check so the app just
opens like it should.

## How it works

The check sits in a React Native module — `-[SecurityModule isRoot:rejecter:]` — which
resolves a JS promise with `true`/`false`. The tweak swizzles that method so it always
resolves `false` and the real detection never runs. It's done with plain Objective-C
runtime calls (`imp_implementationWithBlock` + `method_setImplementation`), so there's no
Substrate link dependency to drag around.

```objc
Class  cls = objc_getClass("SecurityModule");
Method m   = class_getInstanceMethod(cls, NSSelectorFromString(@"isRoot:rejecter:"));
IMP    imp = imp_implementationWithBlock(^(id self, void(^resolve)(id), void(^reject)(id,id,id)){
    if (resolve) resolve(@NO);
});
method_setImplementation(m, imp);
```

## Heads up — you need Choicy

If you run a lot of tweaks, some unrelated one injected into the app will break React
Native's module registration and crash it on launch with:

```
Invariant Violation: TurboModuleRegistry.getEnforcing(...): 'ImageLoader' could not be found.
```

The fix is to only let this tweak into the app. In [Choicy](https://github.com/opa334/Choicy),
open **My WE** and set:

- Custom Tweak Configuration → **On**
- Mode → **Allow**
- Allowed Tweaks → **MyWeBypass** only

## Building

Grab [Theos](https://theos.dev) first, then:

```bash
export THEOS=~/theos
make package        # builds a .deb in ./packages
make do             # build + install to THEOS_DEVICE_IP, then respring
```

Just want the dylib without Theos? There's a one-liner clang build:

```bash
./build.sh          # spits out MyWeBypass.dylib (needs Xcode CLT)
```

## Installing by hand

Copy the two files onto the device and sign the dylib:

```bash
ldid -S MyWeBypass.dylib
cp MyWeBypass.dylib MyWeBypass.plist /var/jb/Library/MobileSubstrate/DynamicLibraries/
```

Relaunch My WE and set up Choicy as above.

## Tested on

My WE **9.2 (116)** · iOS **16.5** · iPhone 14 Pro · Dopamine (rootless). Should be fine on
other setups as long as the app keeps the same `SecurityModule.isRoot` check.

## Notes

Not affiliated with WE / Telecom Egypt — just a tweak for your own device. Use at your own risk.

## License

MIT
