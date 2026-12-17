#import <Foundation/Foundation.h>
#import "QTTPrefs.h"
#import "QTTDiagnostics.h"

@interface AWEAwemeModel : NSObject
- (BOOL)isAds;
- (BOOL)isLive;
- (BOOL)isPhotoMode;
- (BOOL)isStory;
- (NSString *)descriptionString;
@end

static BOOL QTTShouldDropAweme(id item) {
    if (!item) return NO;
    @try {
        QTTPrefs *p = [QTTPrefs shared];

        if ([p boolForKey:@"feed_hide_ads" defaultValue:YES]) {
            if ([item respondsToSelector:@selector(isAds)] && [(AWEAwemeModel *)item isAds]) {
                return YES;
            }
        }
        if ([p boolForKey:@"feed_hide_live" defaultValue:NO]) {
            if ([item respondsToSelector:@selector(isLive)] && [(AWEAwemeModel *)item isLive]) {
                return YES;
            }
        }
        if ([p boolForKey:@"feed_hide_photos" defaultValue:NO]) {
            if ([item respondsToSelector:@selector(isPhotoMode)] && [(AWEAwemeModel *)item isPhotoMode]) {
                return YES;
            }
        }
        if ([p boolForKey:@"feed_hide_stories" defaultValue:NO]) {
            if ([item respondsToSelector:@selector(isStory)] && [(AWEAwemeModel *)item isStory]) {
                return YES;
            }
        }

        NSString *desc = @"";
        if ([item respondsToSelector:@selector(descriptionString)]) {
            desc = [(AWEAwemeModel *)item descriptionString] ?: @"";
        }
        NSString *lowerDesc = desc.lowercaseString;

        if ([p boolForKey:@"feed_casino_skip" defaultValue:NO] && lowerDesc.length > 0) {
            NSArray<NSString *> *casinoWords = @[@"1win", @"1xbet", @"melbet", @"pin-up", @"pinup", @"казино", @"слоты", @"фриспин", @"промокод на деп", @"бонус на депозит", @"букмекер"];
            for (NSString *kw in casinoWords) {
                if ([lowerDesc containsString:kw]) return YES;
            }
        }

        NSArray<NSString *> *blacklist = [p stringArrayForKey:@"feed_blacklist"];
        if (blacklist.count > 0 && lowerDesc.length > 0) {
            for (NSString *word in blacklist) {
                if (word.length > 0 && [lowerDesc containsString:word.lowercaseString]) {
                    return YES;
                }
            }
        }
    } @catch (NSException *ignored) {}
    return NO;
}

%hook AWEListDataController

- (void)setDataSource:(NSMutableArray *)dataSource {
    if (![dataSource isKindOfClass:[NSArray class]] || dataSource.count == 0) {
        %orig;
        return;
    }
    // Only filter lists that actually contain Aweme feed items
    id first = dataSource.firstObject;
    if (![first respondsToSelector:@selector(isAds)]) {
        %orig;
        return;
    }
    NSMutableArray *filtered = [NSMutableArray arrayWithCapacity:dataSource.count];
    NSUInteger dropped = 0;
    for (id item in dataSource) {
        if (QTTShouldDropAweme(item)) {
            dropped++;
        } else {
            [filtered addObject:item];
        }
    }
    if (dropped > 0) {
        [[QTTDiagnostics shared] log:@"Feed filter dropped %lu items", (unsigned long)dropped];
    }
    %orig(filtered);
}

%end

// Bypass mandatory login / registration wall on fresh installs
%hook AWEFeedForceLoginManager
- (BOOL)shouldShowForceLogin { return NO; }
- (BOOL)needForceLogin { return NO; }
- (BOOL)isForceLoginEnabled { return NO; }
%end

%hook TTKForceLoginManager
- (BOOL)shouldShowForceLogin { return NO; }
- (BOOL)needForceLogin { return NO; }
- (BOOL)canSkipLogin { return YES; }
%end

%hook AWEAccountManager
- (BOOL)isForceLoginRequired { return NO; }
- (BOOL)enableGuestMode { return YES; }
%end

%hook AWEGuestModeManager
- (BOOL)isGuestModeEnabled { return YES; }
- (BOOL)canEnterGuestMode { return YES; }
%end

// Offline videos limit -> 1,000,000
%hook AWEOfflineVideoManager

- (NSInteger)maxOfflineVideoCount {
    if ([[QTTPrefs shared] boolForKey:@"feed_offline_limit" defaultValue:YES]) {
        return 1000000;
    }
    return %orig;
}

%end
