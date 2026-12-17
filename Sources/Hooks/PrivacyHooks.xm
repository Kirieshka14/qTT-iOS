#import <Foundation/Foundation.h>
#import "QTTPrefs.h"
#import "QTTDiagnostics.h"

static BOOL QTTGhostFlag(NSString *subKey) {
    QTTPrefs *p = [QTTPrefs shared];
    return [p boolForKey:@"ghost" defaultValue:NO] && [p boolForKey:subKey defaultValue:YES];
}

// Safe Ghost Mode hooks on TikTok IM/Story/Profile managers (no NSURLSession class-cluster crashes!)
%hook AWEIMConversation

- (void)markAllMessagesAsReadWithCompletion:(id)completion {
    if (QTTGhostFlag(@"ghost_read")) {
        [[QTTDiagnostics shared] log:@"GhostMode blocked markAllMessagesAsRead"];
        return;
    }
    %orig;
}

- (void)sendTypingStatus:(BOOL)typing {
    if (QTTGhostFlag(@"ghost_typing")) {
        return;
    }
    %orig;
}

%end

%hook AWEIMActiveStatusManager

- (void)reportActiveStatus {
    if (QTTGhostFlag(@"ghost_online")) return;
    %orig;
}

%end

%hook AWEStoryViewReportManager

- (void)reportStoryView:(id)story {
    if (QTTGhostFlag(@"ghost_stories")) return;
    %orig;
}

%end

%hook AWEProfileViewHistoryManager

- (void)reportProfileVisit:(id)user {
    if (QTTGhostFlag(@"ghost_profiles")) return;
    %orig;
}

%end

// Keep recalled / deleted DM messages visible
@interface AWEIMMessage : NSObject
@end

%hook AWEIMMessage

- (BOOL)isRecalled {
    if ([[QTTPrefs shared] boolForKey:@"recalled_enabled" defaultValue:YES]) {
        return NO;
    }
    return %orig;
}

- (NSString *)contentText {
    NSString *orig = %orig;
    if ([[QTTPrefs shared] boolForKey:@"recalled_enabled" defaultValue:YES] &&
        [[QTTPrefs shared] boolForKey:@"recalled_show_tag" defaultValue:YES]) {
        if ([self respondsToSelector:@selector(valueForKey:)]) {
            @try {
                id recalledFlag = [self valueForKey:@"_recalled"];
                if ([recalledFlag respondsToSelector:@selector(boolValue)] && [recalledFlag boolValue]) {
                    if (orig && ![orig hasPrefix:@"[Удалено] "]) {
                        return [@"[Удалено] " stringByAppendingString:orig];
                    }
                }
            } @catch (NSException *ignored) {}
        }
    }
    return orig;
}

%end
