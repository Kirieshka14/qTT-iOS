#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "QTTPrefs.h"
#import "QTTBadges.h"
#import "QTTDiagnostics.h"

// Forward declaration of Swift @objc(QTTSettingsHost) class
@interface QTTSettingsHost : NSObject
+ (void)presentSettingsFrom:(nullable UIViewController *)presenter;
+ (void)attachMascotOverlayIfNeededTo:(nullable UIWindow *)window;
+ (void)showToast:(NSString *)message;
@end

static NSString *const kQTTShortcutType = @"ru.kiripilot.qtt.open_settings";
static char kQTTGestureInstalledKey;

@interface QTTGestureHandler : NSObject
+ (instancetype)shared;
- (void)handleThreeFingerTap:(UITapGestureRecognizer *)gr;
@end

@implementation QTTGestureHandler
+ (instancetype)shared {
    static QTTGestureHandler *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[QTTGestureHandler alloc] init];
    });
    return inst;
}
- (void)handleThreeFingerTap:(UITapGestureRecognizer *)gr {
    if (gr.state == UIGestureRecognizerStateEnded) {
        [[QTTDiagnostics shared] log:@"Opened qTT settings via 3-finger tap"];
        [QTTSettingsHost presentSettingsFrom:nil];
    }
}
@end

%hook UIWindow

- (void)makeKeyAndVisible {
    %orig;
    if (!objc_getAssociatedObject(self, &kQTTGestureInstalledKey)) {
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
            initWithTarget:[QTTGestureHandler shared]
            action:@selector(handleThreeFingerTap:)];
        tap.numberOfTouchesRequired = 3;
        tap.numberOfTapsRequired = 1;
        tap.cancelsTouchesInView = NO;
        [self addGestureRecognizer:tap];
        objc_setAssociatedObject(self, &kQTTGestureInstalledKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    [QTTSettingsHost attachMascotOverlayIfNeededTo:self];
}

%end

static void QTTRegisterQuickAction(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIApplicationShortcutIcon *icon = [UIApplicationShortcutIcon iconWithSystemImageName:@"music.note"];
        UIApplicationShortcutItem *item = [[UIApplicationShortcutItem alloc]
            initWithType:kQTTShortcutType
            localizedTitle:@"Настройки мода"
            localizedSubtitle:@"qTT v0.6.0"
            icon:icon
            userInfo:nil];
        NSMutableArray *existing = [([UIApplication sharedApplication].shortcutItems ?: @[]) mutableCopy];
        BOOL found = NO;
        for (UIApplicationShortcutItem *it in existing) {
            if ([it.type isEqualToString:kQTTShortcutType]) {
                found = YES;
                break;
            }
        }
        if (!found) {
            [existing insertObject:item atIndex:0];
            [UIApplication sharedApplication].shortcutItems = existing;
        }
    });
}

%ctor {
    @autoreleasepool {
        [[QTTDiagnostics shared] log:@"qTT iOS v%@ initialized (self-contained internal Logos)", QTTVersionString];
        [[QTTBadges shared] startPeriodicRefresh];

        [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidFinishLaunchingNotification
                                                          object:nil
                                                           queue:[NSOperationQueue mainQueue]
                                                      usingBlock:^(NSNotification * _Nonnull note) {
            QTTRegisterQuickAction();
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [QTTSettingsHost attachMascotOverlayIfNeededTo:nil];
            });
        }];
    }
}
