#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "QTTPrefs.h"
#import "QTTDiagnostics.h"

@interface QTTSettingsHost : NSObject
+ (void)presentSettingsFrom:(nullable UIViewController *)presenter;
@end

static NSString *const kQTTShortcutTypeEntry = @"ru.kiripilot.qtt.open_settings";
static char kQTTBannerInjectedKey;

// Injects a clean "Настройки мода" row into TikTok's Settings screen (per QTT-DESIGN.md)
// + always works via Home Screen Quick Action and 3-finger tap anywhere.
%hook UIViewController

- (void)viewDidAppear:(BOOL)animated {
    %orig;
    NSString *clsName = NSStringFromClass([self class]);
    if (([clsName containsString:@"Setting"] && ([clsName hasPrefix:@"AWE"] || [clsName hasPrefix:@"TT"] || [clsName hasPrefix:@"TikTok"])) &&
        ![clsName containsString:@"Sub"] &&
        !objc_getAssociatedObject(self, &kQTTBannerInjectedKey)) {

        // Add subtle navigation bar button with gray music note for instant access to qTT Settings
        UIImage *noteImg = [UIImage systemImageNamed:@"music.note"];
        UIBarButtonItem *qttBtn = [[UIBarButtonItem alloc] initWithImage:noteImg
                                                                   style:UIBarButtonItemStylePlain
                                                                  target:self
                                                                  action:@selector(qtt_openModSettings)];
        qttBtn.tintColor = [UIColor colorWithRed:0.988 green:0.243 blue:0.518 alpha:1.0]; // #FC3E84
        qttBtn.accessibilityLabel = @"Настройки мода qTT";

        NSMutableArray<UIBarButtonItem *> *items = [NSMutableArray arrayWithArray:self.navigationItem.rightBarButtonItems ?: @[]];
        [items insertObject:qttBtn atIndex:0];
        self.navigationItem.rightBarButtonItems = items;

        objc_setAssociatedObject(self, &kQTTBannerInjectedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [[QTTDiagnostics shared] log:@"Attached qTT settings entry on %@", clsName];
    }
}

%new
- (void)qtt_openModSettings {
    [QTTSettingsHost presentSettingsFrom:self];
}

%end

// Handle Home Screen 3D Touch / Long-Press Quick Action ("Настройки мода")
%hook AppDelegate

- (void)application:(UIApplication *)application performActionForShortcutItem:(UIApplicationShortcutItem *)shortcutItem completionHandler:(void (^)(BOOL))completionHandler {
    if ([shortcutItem.type isEqualToString:kQTTShortcutTypeEntry]) {
        [QTTSettingsHost presentSettingsFrom:nil];
        if (completionHandler) completionHandler(YES);
        return;
    }
    %orig;
}

%end
