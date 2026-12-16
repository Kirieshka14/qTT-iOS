#import <UIKit/UIKit.h>
#import <Photos/Photos.h>
#import "QTTPrefs.h"
#import "QTTDiagnostics.h"

@interface AWEURLModel : NSObject
- (NSArray<NSString *> *)originURLList;
@end

@interface AWEVideoModel : NSObject
- (AWEURLModel *)playURL;
- (AWEURLModel *)h264URL;
- (AWEURLModel *)downloadURL;
@end

@interface AWEAwemeModel (QTTMedia)
- (BOOL)preventDownload;
@end

%hook AWEVideoModel

- (AWEURLModel *)downloadURL {
    if ([[QTTPrefs shared] boolForKey:@"dl_no_watermark" defaultValue:YES]) {
        if ([self respondsToSelector:@selector(playURL)]) {
            AWEURLModel *clean = [self playURL];
            if (clean) return clean;
        }
        if ([self respondsToSelector:@selector(h264URL)]) {
            AWEURLModel *clean = [self h264URL];
            if (clean) return clean;
        }
    }
    return %orig;
}

%end

%hook AWEAwemeModel

- (BOOL)preventDownload {
    if ([[QTTPrefs shared] boolForKey:@"dl_no_watermark" defaultValue:YES]) {
        return NO;
    }
    return %orig;
}

%end

// Clean tracking parameters from copied TikTok share links
static NSString *QTTCleanTikTokURL(NSString *str) {
    if (!str || (![str containsString:@"tiktok.com"] && ![str containsString:@"vm.tiktok"])) return str;
    NSURL *url = [NSURL URLWithString:str];
    if (!url) return str;
    NSURLComponents *comps = [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:NO];
    if (!comps || comps.queryItems.count == 0) return str;

    NSSet<NSString *> *stripKeys = [NSSet setWithArray:@[
        @"_t", @"_r", @"is_from_webapp", @"sender_device", @"sender_web_id",
        @"checksum", @"sec_uid", @"sec_user_id", @"share_app_id", @"share_author_id",
        @"share_link_id", @"sharer_biz", @"social_share_type", @"timestamp",
        @"u_code", @"ug_btm", @"ugbiz_name", @"user_id", @"utm_campaign", @"utm_medium", @"utm_source"
    ]];
    NSMutableArray<NSURLQueryItem *> *kept = [NSMutableArray array];
    for (NSURLQueryItem *q in comps.queryItems) {
        if (![stripKeys containsObject:q.name]) {
            [kept addObject:q];
        }
    }
    comps.queryItems = kept.count > 0 ? kept : nil;
    return comps.URL.absoluteString ?: str;
}

%hook UIPasteboard

- (void)setString:(NSString *)string {
    if (string && [[QTTPrefs shared] boolForKey:@"dl_clean_links" defaultValue:YES]) {
        NSString *cleaned = QTTCleanTikTokURL(string);
        if (![cleaned isEqualToString:string]) {
            [[QTTDiagnostics shared] log:@"Cleaned tracking params from copied link"];
            %orig(cleaned);
            return;
        }
    }
    %orig;
}

%end
