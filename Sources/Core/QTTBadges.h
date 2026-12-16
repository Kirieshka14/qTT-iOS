#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QTTBadges : NSObject

+ (instancetype)shared;

- (void)startPeriodicRefresh;
- (void)refreshNowWithCompletion:(nullable void (^)(BOOL ok, NSInteger count))completion;
- (nullable NSString *)badgeSymbolForUsername:(nullable NSString *)username uid:(nullable NSString *)uid;
- (NSInteger)loadedCount;
- (BOOL)activatePromoCode:(NSString *)code;

@end

NS_ASSUME_NONNULL_END
