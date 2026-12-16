#import "QTTBadges.h"
#import "QTTPrefs.h"
#import "QTTDiagnostics.h"

@interface QTTBadges ()
@property (nonatomic, strong) NSDictionary<NSString *, NSString *> *userBadges;
@property (nonatomic, strong) NSTimer *refreshTimer;
@end

@implementation QTTBadges

+ (instancetype)shared {
    static QTTBadges *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[QTTBadges alloc] init];
    });
    return inst;
}

- (instancetype)init {
    if (self = [super init]) {
        _userBadges = @{};
        [self loadCached];
    }
    return self;
}

- (NSString *)cachePath {
    NSArray<NSString *> *dirs = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES);
    return [dirs.firstObject stringByAppendingPathComponent:@"qtt_badges.json"];
}

- (void)loadCached {
    NSData *data = [NSData dataWithContentsOfFile:[self cachePath]];
    if (data) {
        [self parseBadgesData:data];
    }
}

- (void)parseBadgesData:(NSData *)data {
    NSError *err = nil;
    id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&err];
    if (err || !json) return;

    NSMutableDictionary<NSString *, NSString *> *parsed = [NSMutableDictionary dictionary];
    if ([json isKindOfClass:[NSDictionary class]]) {
        NSDictionary *dict = (NSDictionary *)json;
        id users = dict[@"users"] ?: dict[@"badges"] ?: dict;
        if ([users isKindOfClass:[NSDictionary class]]) {
            for (id key in (NSDictionary *)users) {
                if (![key isKindOfClass:[NSString class]]) continue;
                id val = ((NSDictionary *)users)[key];
                NSString *symbol = @"✦";
                if ([val isKindOfClass:[NSString class]]) {
                    symbol = (NSString *)val;
                } else if ([val isKindOfClass:[NSDictionary class]]) {
                    symbol = val[@"emoji"] ?: val[@"icon"] ?: val[@"badge"] ?: @"✦";
                }
                parsed[[(NSString *)key lowercaseString]] = symbol;
            }
        }
    }
    self.userBadges = [parsed copy];
}

- (void)startPeriodicRefresh {
    [self refreshNowWithCompletion:nil];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.refreshTimer invalidate];
        self.refreshTimer = [NSTimer scheduledTimerWithTimeInterval:300.0 repeats:YES block:^(NSTimer * _Nonnull timer) {
            [self refreshNowWithCompletion:nil];
        }];
    });
}

- (void)refreshNowWithCompletion:(nullable void (^)(BOOL ok, NSInteger count))completion {
    NSURL *url = [NSURL URLWithString:QTTBadgesURL];
    if (!url) {
        if (completion) completion(NO, self.userBadges.count);
        return;
    }
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *resp, NSError *error) {
        if (!error && data.length > 2) {
            [data writeToFile:[self cachePath] atomically:YES];
            [self parseBadgesData:data];
            [[QTTDiagnostics shared] log:@"Loaded %lu badges from badges.json", (unsigned long)self.userBadges.count];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(YES, self.userBadges.count);
            });
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(NO, self.userBadges.count);
            });
        }
    }];
    [task resume];
}

- (nullable NSString *)badgeSymbolForUsername:(nullable NSString *)username uid:(nullable NSString *)uid {
    if (![[QTTPrefs shared] boolForKey:@"badges_enabled" defaultValue:YES]) return nil;
    if (username.length > 0) {
        NSString *s = self.userBadges[username.lowercaseString];
        if (s) return s;
    }
    if (uid.length > 0) {
        NSString *s = self.userBadges[uid.lowercaseString];
        if (s) return s;
    }
    return nil;
}

- (NSInteger)loadedCount {
    return (NSInteger)self.userBadges.count;
}

- (BOOL)activatePromoCode:(NSString *)code {
    NSString *trimmed = [[code stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] uppercaseString];
    if (trimmed.length < 3) return NO;
    NSMutableArray<NSString *> *codes = [[[QTTPrefs shared] stringArrayForKey:@"badges_promo_codes"] mutableCopy];
    if (![codes containsObject:trimmed]) {
        [codes addObject:trimmed];
        [[QTTPrefs shared] setStringArray:codes forKey:@"badges_promo_codes"];
    }
    [[QTTDiagnostics shared] log:@"Promo code saved: %@", trimmed];
    return YES;
}

@end
