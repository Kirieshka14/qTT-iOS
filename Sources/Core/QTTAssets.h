#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QTTAssets : NSObject
+ (nullable NSBundle *)resourceBundle;
+ (nullable UIImage *)imageNamed:(NSString *)name;
@end

NS_ASSUME_NONNULL_END
