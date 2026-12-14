// MyWeBypass (rebuilt) — neutralizes My WE (com.te.wemobile) jailbreak detection.
// Detection lives in the React Native native module: -[SecurityModule isRoot:rejecter:]
// which resolves a JS Promise<bool>. We replace it to always resolve FALSE (not jailbroken),
// without invoking the original detection (which otherwise shows "Device is jailbroken").
#import <Foundation/Foundation.h>
#import <objc/runtime.h>

typedef void (^RCTPromiseResolveBlock)(id result);
typedef void (^RCTPromiseRejectBlock)(NSString *code, NSString *message, NSError *error);

static void swizzleIsRoot(void) {
    Class cls = objc_getClass("SecurityModule");
    if (!cls) return;
    SEL sel = NSSelectorFromString(@"isRoot:rejecter:");
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) return;
    IMP newImp = imp_implementationWithBlock(^(id self, RCTPromiseResolveBlock resolve, RCTPromiseRejectBlock reject) {
        if (resolve) resolve(@NO);   // report: not jailbroken
    });
    method_setImplementation(m, newImp);
}

__attribute__((constructor))
static void init_bypass(void) {
    @autoreleasepool {
        swizzleIsRoot();
        // Safety net: if the RN module class is realized slightly later, retry briefly.
        if (!objc_getClass("SecurityModule")) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5*NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{ swizzleIsRoot(); });
        }
    }
}
