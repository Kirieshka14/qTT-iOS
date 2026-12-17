#import <Foundation/Foundation.h>
#import <CoreTelephony/CTCarrier.h>
#import "QTTPrefs.h"

@interface TTInstallIDManager : NSObject
- (NSString *)currentAppRegion;
@end

@interface AWERegionService : NSObject
- (NSString *)getCurrentRegion;
- (NSString *)carrierRegion;
@end

%hook CTCarrier

- (NSString *)isoCountryCode {
    if (![[QTTPrefs shared] regionEnabled]) return %orig;
    return [[QTTPrefs shared] currentCountry].iso;
}

- (NSString *)mobileCountryCode {
    if (![[QTTPrefs shared] regionEnabled]) return %orig;
    return [[QTTPrefs shared] currentCountry].mcc;
}

- (NSString *)mobileNetworkCode {
    if (![[QTTPrefs shared] regionEnabled]) return %orig;
    return [[QTTPrefs shared] currentCountry].mnc;
}

- (NSString *)carrierName {
    if (![[QTTPrefs shared] regionEnabled]) return %orig;
    return [[QTTPrefs shared] currentCountry].carrier;
}

%end

%hook TTInstallIDManager

- (NSString *)currentAppRegion {
    if (![[QTTPrefs shared] regionEnabled]) return %orig;
    return [[[QTTPrefs shared] currentCountry].iso uppercaseString];
}

%end

%hook AWERegionService

- (NSString *)getCurrentRegion {
    if (![[QTTPrefs shared] regionEnabled]) return %orig;
    return [[[QTTPrefs shared] currentCountry].iso uppercaseString];
}

- (NSString *)carrierRegion {
    if (![[QTTPrefs shared] regionEnabled]) return %orig;
    return [[[QTTPrefs shared] currentCountry].iso uppercaseString];
}

%end
