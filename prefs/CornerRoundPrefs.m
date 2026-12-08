//
//  CornerRoundPrefs - 设置面板
//
//  这里不直接 import <Preferences/...> 的私有头文件，避免不同 Theos/SDK
//  版本缺少头文件导致编译失败；运行时由 Preferences.framework 提供真正的
//  PSListController 实现。
//

#import <UIKit/UIKit.h>
#import <CoreFoundation/CoreFoundation.h>
#import <notify.h>

#define CR_DOMAIN_C        "com.xos.cornerround"
#define CR_NOTIFY_CHANGED  "com.xos.cornerround/changed"
#define CR_NOTIFY_RESPRING "com.xos.cornerround/respring"

@interface PSListController : UIViewController
- (NSArray *)loadSpecifiersFromPlistName:(NSString *)name target:(id)target;
- (void)setPreferenceValue:(id)value specifier:(id)specifier;
@end

@interface CornerRoundPrefsListController : PSListController
@end

@implementation CornerRoundPrefsListController {
    NSArray *_crSpecifiers;
}

- (NSArray *)specifiers {
    if (!_crSpecifiers) {
        _crSpecifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _crSpecifiers;
}

- (void)setPreferenceValue:(id)value specifier:(id)specifier {
    [super setPreferenceValue:value specifier:specifier];

    // 立即写盘，并通知 SpringBoard 重新读取半径
    CFPreferencesAppSynchronize(CFSTR(CR_DOMAIN_C));
    notify_post(CR_NOTIFY_CHANGED);
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];

    // 离开设置页时再兜底同步一次
    CFPreferencesAppSynchronize(CFSTR(CR_DOMAIN_C));
    notify_post(CR_NOTIFY_CHANGED);
}

- (void)respring:(id)specifier {
    notify_post(CR_NOTIFY_RESPRING);
}

// 兼容 action 字符串不带冒号的情况
- (void)respring {
    [self respring:nil];
}

@end
