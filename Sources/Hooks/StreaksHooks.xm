#import <Foundation/Foundation.h>
#import "QTTPrefs.h"
#import "QTTDiagnostics.h"

%hook AWEIMStreakInfo

- (BOOL)isActive {
    if ([[QTTPrefs shared] boolForKey:@"streaks_fake" defaultValue:NO]) {
        return YES;
    }
    return %orig;
}

- (NSInteger)streakLevel {
    if ([[QTTPrefs shared] boolForKey:@"streaks_fake" defaultValue:NO]) {
        NSInteger orig = %orig;
        return MAX(orig, (NSInteger)100);
    }
    return %orig;
}

%end

%hook AWEIMStreakManager

- (void)didUpdateStreakInfo:(id)info {
    %orig;
    if ([[QTTPrefs shared] boolForKey:@"streaks_enabled" defaultValue:NO]) {
        [[QTTDiagnostics shared] log:@"Streaks observer saw update: %@", NSStringFromClass([info class])];
    }
}

%end
