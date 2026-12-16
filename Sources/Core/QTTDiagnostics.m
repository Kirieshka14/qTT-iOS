#import "QTTDiagnostics.h"
#import "QTTPrefs.h"
#import <objc/runtime.h>
#import <mach/mach.h>

@interface QTTDiagnostics ()
@property (nonatomic, strong) NSMutableArray<NSString *> *logs;
@property (nonatomic, strong) dispatch_queue_t lockQueue;
@end

@implementation QTTDiagnostics

+ (instancetype)shared {
    static QTTDiagnostics *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[QTTDiagnostics alloc] init];
    });
    return inst;
}

- (instancetype)init {
    if (self = [super init]) {
        _logs = [NSMutableArray array];
        _lockQueue = dispatch_queue_create("ru.kiripilot.qtt.diag", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

- (void)log:(NSString *)format, ... {
    va_list args;
    va_start(args, format);
    NSString *msg = [[NSString alloc] initWithFormat:format arguments:args];
    va_end(args);

    static NSDateFormatter *fmt = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [[NSDateFormatter alloc] init];
        fmt.dateFormat = @"HH:mm:ss";
    });
    NSString *entry = [NSString stringWithFormat:@"[%@] %@", [fmt stringFromDate:[NSDate date]], msg];
    dispatch_async(self.lockQueue, ^{
        [self.logs addObject:entry];
        if (self.logs.count > 400) {
            [self.logs removeObjectAtIndex:0];
        }
    });
}

- (NSArray<NSString *> *)recentLogs {
    __block NSArray<NSString *> *copy = nil;
    dispatch_sync(self.lockQueue, ^{
        copy = [self.logs copy];
    });
    return copy;
}

- (void)clearLogs {
    dispatch_async(self.lockQueue, ^{
        [self.logs removeAllObjects];
    });
}

- (BOOL)probeClass:(NSString *)className selector:(NSString *)selectorName {
    Class cls = NSClassFromString(className);
    if (!cls) return NO;
    SEL sel = NSSelectorFromString(selectorName);
    return [cls instancesRespondToSelector:sel] || [cls respondsToSelector:sel];
}

- (NSString *)hookHealthReport {
    NSBundle *main = [NSBundle mainBundle];
    NSString *ttVer = [main objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"?";
    NSString *ttBuild = [main objectForInfoDictionaryKey:@"CFBundleVersion"] ?: @"?";
    NSString *bundleId = main.bundleIdentifier ?: @"?";

    NSMutableString *out = [NSMutableString string];
    [out appendFormat:@"qTT iOS v%@\nTikTok: %@ (%@) [%@]\n\n=== Hook Targets ===\n",
     QTTVersionString, ttVer, ttBuild, bundleId];

    NSArray<NSArray<NSString *> *> *targets = @[
        @[@"AWEAwemeModel", @"isAds"],
        @[@"AWEAwemeModel", @"video"],
        @[@"AWEAwemeModel", @"music"],
        @[@"AWEVideoModel", @"downloadURL"],
        @[@"AWEVideoModel", @"playURL"],
        @[@"AWEMusicModel", @"isMuteShare"],
        @[@"AWEUserModel", @"nickname"],
        @[@"AWEUserModel", @"followerCount"],
        @[@"AWEFeedTableViewController", @"viewDidLoad"],
        @[@"AWEPlayInteractionViewController", @"viewDidLoad"],
        @[@"AWESettingBaseViewController", @"viewDidLoad"],
        @[@"TTInstallIDManager", @"currentAppRegion"],
        @[@"CTCarrier", @"isoCountryCode"]
    ];

    int ok = 0;
    for (NSArray<NSString *> *pair in targets) {
        BOOL found = [self probeClass:pair[0] selector:pair[1]];
        if (found) ok++;
        [out appendFormat:@"%@ %@ -[%@]\n", found ? @"[OK]" : @"[--]", pair[0], pair[1]];
    }
    [out appendFormat:@"\nMatched: %d / %lu\n", ok, (unsigned long)targets.count];
    return out;
}

- (NSString *)dumpRuntimeClasses {
    NSMutableString *report = [NSMutableString stringWithString:[self hookHealthReport]];
    [report appendString:@"\n=== Matching AWE/TT/TikTok Classes ===\n"];

    unsigned int count = 0;
    Class *classes = objc_copyClassList(&count);
    if (!classes) return report;

    NSArray<NSString *> *keywords = @[
        @"AwemeModel", @"VideoModel", @"MusicModel", @"UserModel",
        @"FeedTableView", @"PlayInteraction", @"SettingBase", @"Settings",
        @"InstallID", @"Region", @"Download", @"SeekBar", @"Progress",
        @"Streak", @"Comment", @"Recall", @"Message", @"ReadReceipt"
    ];

    NSMutableArray<NSString *> *matched = [NSMutableArray array];
    for (unsigned int i = 0; i < count; i++) {
        const char *cname = class_getName(classes[i]);
        if (!cname) continue;
        NSString *name = [NSString stringWithUTF8String:cname];
        if (!([name hasPrefix:@"AWE"] || [name hasPrefix:@"TT"] || [name hasPrefix:@"TikTok"] || [name hasPrefix:@"IES"])) {
            continue;
        }
        BOOL interesting = NO;
        for (NSString *kw in keywords) {
            if ([name rangeOfString:kw options:NSCaseInsensitiveSearch].location != NSNotFound) {
                interesting = YES;
                break;
            }
        }
        if (interesting) {
            [matched addObject:name];
        }
    }
    free(classes);

    [matched sortUsingSelector:@selector(compare:)];
    NSUInteger limit = MIN(matched.count, (NSUInteger)350);
    for (NSUInteger i = 0; i < limit; i++) {
        NSString *clsName = matched[i];
        Class cls = NSClassFromString(clsName);
        unsigned int mCount = 0;
        Method *methods = class_copyMethodList(cls, &mCount);
        [report appendFormat:@"\n@interface %@ (%u methods)\n", clsName, mCount];
        unsigned int mLimit = MIN(mCount, 25u);
        for (unsigned int j = 0; j < mLimit; j++) {
            SEL s = method_getName(methods[j]);
            [report appendFormat:@"  - %s\n", sel_getName(s)];
        }
        if (methods) free(methods);
    }

    return report;
}

- (double)residentMemoryMB {
    struct task_basic_info info;
    mach_msg_type_number_t size = TASK_BASIC_INFO_COUNT;
    kern_return_t kerr = task_info(mach_task_self(), TASK_BASIC_INFO, (task_info_t)&info, &size);
    if (kerr == KERN_SUCCESS) {
        return (double)info.resident_size / (1024.0 * 1024.0);
    }
    return 0.0;
}

- (NSString *)clearCaches {
    [[NSURLCache sharedURLCache] removeAllCachedResponses];
    NSString *tmp = NSTemporaryDirectory();
    NSFileManager *fm = [NSFileManager defaultManager];
    NSArray<NSString *> *items = [fm contentsOfDirectoryAtPath:tmp error:nil];
    unsigned long long freed = 0;
    for (NSString *item in items) {
        NSString *full = [tmp stringByAppendingPathComponent:item];
        NSDictionary *attrs = [fm attributesOfItemAtPath:full error:nil];
        freed += [attrs fileSize];
        [fm removeItemAtPath:full error:nil];
    }
    double mb = (double)freed / (1024.0 * 1024.0);
    [self log:@"Caches cleared (%.2f MB)", mb];
    return [NSString stringWithFormat:@"Очищено %.2f МБ кэша", mb];
}

@end
