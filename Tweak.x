// Tweak.x — 时尚社 / TopFashionMagazine VIP 解锁
// 目标：让全 App 的 getAdMark 永远返回 YES（= 永久 VIP），并兜底改写本地键。
#import <Foundation/Foundation.h>

#define VIP_KEY @"IAPPurchaseUserDefault"

%hook GDTAdManger
- (BOOL)getAdMark { return YES; }
- (void)saveAdMark:(BOOL)v { %orig(YES); }
%end

%hook GoogleMobileAdsView
- (BOOL)getAdMark { return YES; }
- (void)saveAdMark:(BOOL)v { %orig(YES); }
%end

%hook TouTiaoAdManager
- (BOOL)getAdMark { return YES; }
%end

%hook NSUserDefaults
- (BOOL)boolForKey:(NSString *)key {
    if ([key isEqualToString:VIP_KEY]) return YES;
    return %orig;
}
- (void)setBool:(BOOL)value forKey:(NSString *)key {
    if ([key isEqualToString:VIP_KEY]) { %orig(YES, key); return; }
    %orig;
}
%end

%ctor {
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:VIP_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
}
