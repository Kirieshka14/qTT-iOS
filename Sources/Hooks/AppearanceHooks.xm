#import <UIKit/UIKit.h>
#import "QTTPrefs.h"
#import "QTTBadges.h"

@interface AWEUserModel : NSObject
- (NSString *)nickname;
- (NSString *)uniqueID;
- (NSString *)uid;
- (BOOL)isCurrentUser;
- (NSNumber *)followerCount;
- (NSNumber *)followingCount;
- (NSNumber *)totalFavorited;
@end

static BOOL QTTIsSelfUser(id user) {
    if ([user respondsToSelector:@selector(isCurrentUser)]) {
        return [(AWEUserModel *)user isCurrentUser];
    }
    return NO;
}

%hook AWEUserModel

- (NSString *)nickname {
    NSString *orig = %orig;
    if (!orig) return orig;

    QTTPrefs *p = [QTTPrefs shared];
    if (QTTIsSelfUser(self)) {
        NSString *customNick = [p stringForKey:@"profile_custom_nick" defaultValue:@""];
        if (customNick.length > 0) {
            orig = customNick;
        }
    }

    if ([p boolForKey:@"badges_enabled" defaultValue:YES]) {
        NSString *uname = [self respondsToSelector:@selector(uniqueID)] ? [self uniqueID] : nil;
        NSString *uid = [self respondsToSelector:@selector(uid)] ? [self uid] : nil;
        NSString *badge = [[QTTBadges shared] badgeSymbolForUsername:uname uid:uid];
        if (badge.length > 0 && ![orig containsString:badge]) {
            return [NSString stringWithFormat:@"%@ %@", orig, badge];
        }
    }
    return orig;
}

- (NSNumber *)followerCount {
    if (QTTIsSelfUser(self) && [[QTTPrefs shared] boolForKey:@"fake_followers_on" defaultValue:NO]) {
        NSString *s = [[QTTPrefs shared] stringForKey:@"fake_followers_count" defaultValue:@"1000000"];
        return @(s.longLongValue);
    }
    return %orig;
}

- (NSNumber *)followingCount {
    if (QTTIsSelfUser(self) && [[QTTPrefs shared] boolForKey:@"fake_following_on" defaultValue:NO]) {
        NSString *s = [[QTTPrefs shared] stringForKey:@"fake_following_count" defaultValue:@"42"];
        return @(s.longLongValue);
    }
    return %orig;
}

- (NSNumber *)totalFavorited {
    if (QTTIsSelfUser(self) && [[QTTPrefs shared] boolForKey:@"fake_likes_on" defaultValue:NO]) {
        NSString *s = [[QTTPrefs shared] stringForKey:@"fake_likes_count" defaultValue:@"5000000"];
        return @(s.longLongValue);
    }
    return %orig;
}

- (NSInteger)verificationType {
    if (QTTIsSelfUser(self) && [[QTTPrefs shared] boolForKey:@"fake_verify" defaultValue:NO]) {
        return 2;
    }
    return %orig;
}

- (NSString *)customVerify {
    if (QTTIsSelfUser(self) && [[QTTPrefs shared] boolForKey:@"fake_verify" defaultValue:NO]) {
        return @"qTT Verified";
    }
    return %orig;
}

%end

%hook AWEAwemeStatisticsModel

- (NSNumber *)playCount {
    if ([[QTTPrefs shared] boolForKey:@"fake_views_on" defaultValue:NO]) {
        long long lo = [[[QTTPrefs shared] stringForKey:@"fake_views_min" defaultValue:@"10000"] longLongValue];
        long long hi = [[[QTTPrefs shared] stringForKey:@"fake_views_max" defaultValue:@"500000"] longLongValue];
        if (hi < lo) hi = lo;
        uint32_t span = (uint32_t)MIN((long long)UINT32_MAX - 1, MAX(1LL, hi - lo));
        long long val = lo + (long long)arc4random_uniform(span);
        return @(val);
    }
    return %orig;
}

%end
