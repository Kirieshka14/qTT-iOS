#import <Foundation/Foundation.h>
#import "QTTPrefs.h"

%hook AWECommentInputViewController

- (NSInteger)maxCommentLength {
    if ([[QTTPrefs shared] boolForKey:@"comments_long" defaultValue:YES]) {
        return 1000;
    }
    return %orig;
}

%end

%hook AWECommentModel

- (BOOL)canCopy {
    if ([[QTTPrefs shared] boolForKey:@"comments_copy" defaultValue:YES]) {
        return YES;
    }
    return %orig;
}

%end
