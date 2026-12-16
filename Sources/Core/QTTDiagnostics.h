#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QTTDiagnostics : NSObject

+ (instancetype)shared;

- (void)log:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);
- (NSArray<NSString *> *)recentLogs;
- (void)clearLogs;

/// Dumps loaded TikTok ObjC classes (AWE*, TT*, TikTok*, IES*) and key selectors for runtime verification.
- (NSString *)dumpRuntimeClasses;

/// Returns current process resident memory in MB.
- (double)residentMemoryMB;

/// Clears URLCache and temporary media caches.
- (NSString *)clearCaches;

/// Checks if a class + selector exists in the running TikTok binary.
- (BOOL)probeClass:(NSString *)className selector:(NSString *)selectorName;

/// Runs a probe report for all known qTT hook targets.
- (NSString *)hookHealthReport;

@end

NS_ASSUME_NONNULL_END
