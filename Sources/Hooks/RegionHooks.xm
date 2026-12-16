#import <Foundation/Foundation.h>
#import <CoreTelephony/CTCarrier.h>
#import "QTTPrefs.h"
#import "QTTDiagnostics.h"

// Forward declarations for TikTok iOS region/install classes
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

// Rewrite carrier_region / sys_region query parameters on outgoing TikTok API requests
%hook NSMutableURLRequest

- (void)setURL:(NSURL *)URL {
    if (!URL || ![[QTTPrefs shared] regionEnabled]) {
        %orig;
        return;
    }
    NSString *host = URL.host.lowercaseString;
    if ([host containsString:@"tiktok"] || [host containsString:@"musical.ly"] || [host containsString:@"byteoversea"]) {
        NSString *abs = URL.absoluteString;
        if ([abs containsString:@"carrier_region="] || [abs containsString:@"sys_region="] || [abs containsString:@"app_region="]) {
            NSURLComponents *comps = [NSURLComponents componentsWithURL:URL resolvingAgainstBaseURL:NO];
            if (comps && comps.queryItems.count > 0) {
                NSString *isoUpper = [[[QTTPrefs shared] currentCountry].iso uppercaseString];
                NSString *mccMnc = [[QTTPrefs shared] currentCountry].mccMnc;
                NSMutableArray<NSURLQueryItem *> *updated = [NSMutableArray arrayWithCapacity:comps.queryItems.count];
                for (NSURLQueryItem *item in comps.queryItems) {
                    if ([item.name isEqualToString:@"carrier_region"] ||
                        [item.name isEqualToString:@"sys_region"] ||
                        [item.name isEqualToString:@"app_region"] ||
                        [item.name isEqualToString:@"region"]) {
                        [updated addObject:[NSURLQueryItem queryItemWithName:item.name value:isoUpper]];
                    } else if ([item.name isEqualToString:@"mcc_mnc"]) {
                        [updated addObject:[NSURLQueryItem queryItemWithName:item.name value:mccMnc]];
                    } else {
                        [updated addObject:item];
                    }
                }
                comps.queryItems = updated;
                if (comps.URL) {
                    %orig(comps.URL);
                    return;
                }
            }
        }
    }
    %orig;
}

%end
