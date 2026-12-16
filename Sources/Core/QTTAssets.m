#import "QTTAssets.h"

@implementation QTTAssets

+ (nullable NSBundle *)resourceBundle {
    static NSBundle *bundle = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray<NSString *> *candidates = @[
            [[[NSBundle mainBundle] bundlePath] stringByAppendingPathComponent:@"qTTResources.bundle"],
            [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:@"qTTResources.bundle"],
            @"/var/jb/Library/Application Support/qTT/qTTResources.bundle",
            @"/Library/Application Support/qTT/qTTResources.bundle"
        ];
        for (NSString *path in candidates) {
            if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
                bundle = [NSBundle bundleWithPath:path];
                if (bundle) break;
            }
        }
    });
    return bundle;
}

+ (nullable UIImage *)imageNamed:(NSString *)name {
    NSBundle *b = [self resourceBundle];
    if (b) {
        NSString *path = [b pathForResource:name ofType:@"png"];
        if (path) {
            UIImage *img = [UIImage imageWithContentsOfFile:path];
            if (img) return img;
        }
        UIImage *img = [UIImage imageNamed:name inBundle:b compatibleWithTraitCollection:nil];
        if (img) return img;
    }
    return nil;
}

@end
