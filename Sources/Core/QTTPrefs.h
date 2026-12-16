#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

extern NSString *const QTTVersionString;
extern NSString *const QTTTelegramURL;
extern NSString *const QTTBadgesURL;
extern NSString *const QTTUpdateURL;
extern NSString *const QTTPrefsDidChangeNotification;

@interface QTTCountry : NSObject
@property (nonatomic, copy, readonly) NSString *iso;
@property (nonatomic, copy, readonly) NSString *mccMnc;
@property (nonatomic, copy, readonly) NSString *mcc;
@property (nonatomic, copy, readonly) NSString *mnc;
@property (nonatomic, copy, readonly) NSString *carrier;
@property (nonatomic, copy, readonly) NSString *displayName;
@property (nonatomic, copy, readonly) NSString *flag;
+ (instancetype)iso:(NSString *)iso mccMnc:(NSString *)mccMnc carrier:(NSString *)carrier name:(NSString *)name flag:(NSString *)flag;
@end

@interface QTTPrefs : NSObject

+ (instancetype)shared;

// Generic accessors
- (BOOL)boolForKey:(NSString *)key defaultValue:(BOOL)def;
- (void)setBool:(BOOL)value forKey:(NSString *)key;
- (NSInteger)integerForKey:(NSString *)key defaultValue:(NSInteger)def;
- (void)setInteger:(NSInteger)value forKey:(NSString *)key;
- (double)doubleForKey:(NSString *)key defaultValue:(double)def;
- (void)setDouble:(double)value forKey:(NSString *)key;
- (NSString *)stringForKey:(NSString *)key defaultValue:(NSString *)def;
- (void)setString:(NSString *)value forKey:(NSString *)key;
- (NSArray<NSString *> *)stringArrayForKey:(NSString *)key;
- (void)setStringArray:(NSArray<NSString *> *)array forKey:(NSString *)key;

// Countries (1-to-1 from Android Margy.java)
+ (NSArray<QTTCountry *> *)allCountries;
- (QTTCountry *)currentCountry;
- (BOOL)regionEnabled;
- (NSString *)regionISO;

// Backup / Restore JSON
- (nullable NSString *)exportBackupJSON;
- (BOOL)importBackupJSON:(NSString *)jsonString;
- (void)resetAll;

@end

NS_ASSUME_NONNULL_END
