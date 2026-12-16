#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import "QTTPrefs.h"

// Unlock muted / copyright-restricted audio tracks (1-to-1 with Sound.java)
%hook AWEMusicModel

- (BOOL)isMuteShare {
    if ([[QTTPrefs shared] boolForKey:@"player_unlock_sound" defaultValue:YES]) return NO;
    return %orig;
}

- (BOOL)muteShare {
    if ([[QTTPrefs shared] boolForKey:@"player_unlock_sound" defaultValue:YES]) return NO;
    return %orig;
}

- (NSInteger)status {
    if ([[QTTPrefs shared] boolForKey:@"player_unlock_sound" defaultValue:YES]) return 1;
    return %orig;
}

- (BOOL)isAudioURLWithCookie {
    if ([[QTTPrefs shared] boolForKey:@"player_unlock_sound" defaultValue:YES]) return NO;
    return %orig;
}

%end

// Force scrubbing seekbar on every video (1-to-1 with Seekbar.java)
%hook AWEPlayInteractionProgressController

- (BOOL)shouldShowProgressBar {
    if ([[QTTPrefs shared] boolForKey:@"player_seekbar" defaultValue:YES]) return YES;
    return %orig;
}

- (void)setProgressSliderHidden:(BOOL)hidden {
    if ([[QTTPrefs shared] boolForKey:@"player_seekbar" defaultValue:YES]) {
        %orig(NO);
        return;
    }
    %orig;
}

%end

// Allow background playback when app enters background
%hook AWEPlayVideoViewController

- (void)applicationWillResignActive:(id)notification {
    if ([[QTTPrefs shared] boolForKey:@"player_background_play" defaultValue:YES]) {
        AVAudioSession *session = [AVAudioSession sharedInstance];
        [session setCategory:AVAudioSessionCategoryPlayback error:nil];
        [session setActive:YES error:nil];
        return;
    }
    %orig;
}

%end
