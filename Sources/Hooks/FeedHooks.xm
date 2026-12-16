#import <Foundation/Foundation.h>
#import "QTTPrefs.h"
#import "QTTDiagnostics.h"

@interface AWEAwemeModel : NSObject
- (BOOL)isAds;
- (BOOL)isLive;
- (BOOL)isPhotoMode;
- (BOOL)isStory;
- (NSString *)descriptionString;
- (id)author;
@end

@interface AWEListDataController : NSObject
@property (nonatomic, strong) NSMutableArray *dataSource;
@end

static BOOL QTTShouldDropAweme(id item) {
    if (!item) return NO;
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

    // CasinoSkip
    if ([p boolForKey:@"feed_casino_skip" defaultValue:NO] && lowerDesc.length > 0) {
        NSArray<NSString *> *casinoWords = @[@"1win", @"1xbet", @"melbet", @"pin-up", @"pinup", @"казино", @"слоты", @"фриспин", @"промокод на деп", @"бонус на депозит", @"букмекер"];
        for (NSString *kw in casinoWords) {
            if ([lowerDesc containsString:kw]) return YES;
        }
    }

    // Blacklist words / hashtags
    NSArray<NSString *> *blacklist = [p stringArrayForKey:@"feed_blacklist"];
    if (blacklist.count > 0 && lowerDesc.length > 0) {
        for (NSString *word in blacklist) {
            if (word.length > 0 && [lowerDesc containsString:word.lowercaseString]) {
                return YES;
            }
        }
    }

    return NO;
}

%hook AWEListDataController

- (void)setDataSource:(NSMutableArray *)dataSource {
    if (![dataSource isKindOfClass:[NSArray class]] || dataSource.count == 0) {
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

// Offline videos limit -> 1,000,000 (matching qTT 0.5.3+)
%hook AWEOfflineVideoManager

- (NSInteger)maxOfflineVideoCount {
    if ([[QTTPrefs shared] boolForKey:@"feed_offline_limit" defaultValue:YES]) {
        return 1000000;
    }
    return %orig;
}

%end
