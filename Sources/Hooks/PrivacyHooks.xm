#import <Foundation/Foundation.h>
#import "QTTPrefs.h"
#import "QTTDiagnostics.h"

static BOOL QTTGhostFlag(NSString *subKey) {
    QTTPrefs *p = [QTTPrefs shared];
    return [p boolForKey:@"ghost" defaultValue:NO] && [p boolForKey:subKey defaultValue:YES];
}

// Intercept outgoing network requests for Ghost Mode (read receipts, typing, online, story/profile views)
%hook NSURLSession

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    NSString *url = request.URL.absoluteString.lowercaseString;
    if (url.length > 0 && [[QTTPrefs shared] boolForKey:@"ghost" defaultValue:NO]) {
        BOOL block = NO;
        if (QTTGhostFlag(@"ghost_read") && ([url containsString:@"mark_read"] || [url containsString:@"read_receipt"] || [url containsString:@"im/read"])) {
            block = YES;
        } else if (QTTGhostFlag(@"ghost_typing") && ([url containsString:@"typing"] || [url containsString:@"input_status"])) {
            block = YES;
        } else if (QTTGhostFlag(@"ghost_online") && ([url containsString:@"online_status"] || [url containsString:@"presence/report"] || [url containsString:@"heartbeat/active"])) {
            block = YES;
        } else if (QTTGhostFlag(@"ghost_stories") && ([url containsString:@"story/view"] || [url containsString:@"story_viewer"])) {
            block = YES;
        } else if (QTTGhostFlag(@"ghost_profiles") && ([url containsString:@"profile/view"] || [url containsString:@"profile_viewer"])) {
            block = YES;
        }

        if (block) {
            [[QTTDiagnostics shared] log:@"GhostMode blocked: %@", request.URL.path];
            if (completionHandler) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completionHandler([NSData data], nil, nil);
                });
            }
            NSURLRequest *noop = [NSURLRequest requestWithURL:[NSURL URLWithString:@"about:blank"]];
            return %orig(noop, nil);
        }
    }
    return %orig;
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
        // If message has been flagged as recalled in backing storage, annotate safely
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
