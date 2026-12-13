// vipunlock — 时尚社 / TopFashionMagazine VIP 解锁
// Target: iphone:clang:latest:14.0   ARCHS: arm64
//
// 原理
//   全 App 判断"是否已购买"最终都落到 -getAdMark（底层读 NSUserDefaults 键
//   IAPPurchaseUserDefault）。启动流程里 StoreKit 的 checkPermanentVIP 回调会调
//   -saveAdMark: 把结果写回去，所以只改 plist 没用。
//
// 做法
//   不写死类名。运行时枚举 objc_getClassList，凡自己实现了 -getAdMark 的类，
//   实现一律替换为恒返回 YES；凡自己实现了 -saveAdMark: 的类，实现一律替换为
//   空操作，防止被覆盖。另加 NSUserDefaults 兜底。
//   这样实现类有几个都不影响，App 将来新增实现也自动覆盖。

#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <stdlib.h>

static NSString *const kVIPKey = @"IAPPurchaseUserDefault";

// -getAdMark -> YES
static BOOL vanta_getAdMark(id self, SEL _cmd) {
    return YES;
}

// -saveAdMark: -> 什么都不做
static void vanta_saveAdMark(id self, SEL _cmd, BOOL value) {
    (void)self; (void)_cmd; (void)value;
}

static void vanta_swizzle_all(void) {
    int count = objc_getClassList(NULL, 0);
    if (count <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (size_t)count);
    if (!classes) return;
    count = objc_getClassList(classes, count);

    SEL selGet  = sel_registerName("getAdMark");
    SEL selSave = sel_registerName("saveAdMark:");

    int hits = 0;
    for (int i = 0; i < count; i++) {
        Class cls = classes[i];
        if (cls == Nil) continue;

        unsigned int n = 0;
        Method *list = class_copyMethodList(cls, &n);   // 只取本类自己的方法
        if (!list) continue;

        for (unsigned int j = 0; j < n; j++) {
            SEL s = method_getName(list[j]);
            if (s == selGet) {
                if (method_getImplementation(list[j]) != (IMP)vanta_getAdMark) {
                    class_replaceMethod(cls, selGet, (IMP)vanta_getAdMark,
                                        method_getTypeEncoding(list[j]));
                    hits++;
                }
            } else if (s == selSave) {
                if (method_getImplementation(list[j]) != (IMP)vanta_saveAdMark) {
                    class_replaceMethod(cls, selSave, (IMP)vanta_saveAdMark,
                                        method_getTypeEncoding(list[j]));
                    hits++;
                }
            }
        }
        free(list);
    }
    free(classes);

    NSLog(@"[vipunlock] swizzle pass done, %d replacement(s)", hits);
}

// 兜底：任何直接读这个键的路径
%hook NSUserDefaults
- (BOOL)boolForKey:(NSString *)key {
    if ([key isEqualToString:kVIPKey]) return YES;
    return %orig;
}
- (id)objectForKey:(NSString *)key {
    if ([key isEqualToString:kVIPKey]) return @YES;
    return %orig;
}
%end

%ctor {
    vanta_swizzle_all();
    // 有些类在别的 framework 里，加载晚一拍，落地后再扫一遍
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        vanta_swizzle_all();
    });
}
