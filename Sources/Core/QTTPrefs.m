#import "QTTPrefs.h"

NSString *const QTTVersionString = @"0.6.0";
NSString *const QTTTelegramURL = @"https://t.me/velarte1";
NSString *const QTTBadgesURL = @"https://raw.githubusercontent.com/Kirieshka14/qTT/main/badges.json";
NSString *const QTTUpdateURL = @"https://raw.githubusercontent.com/Kirieshka14/qTT-iOS/main/version-ios.json";
NSString *const QTTPrefsDidChangeNotification = @"QTTPrefsDidChangeNotification";

static NSString *const kQTTPrefix = @"qtt_";

@implementation QTTCountry
+ (instancetype)iso:(NSString *)iso mccMnc:(NSString *)mccMnc carrier:(NSString *)carrier name:(NSString *)name flag:(NSString *)flag {
    QTTCountry *c = [[QTTCountry alloc] init];
    c->_iso = [iso copy];
    c->_mccMnc = [mccMnc copy];
    c->_mcc = mccMnc.length >= 3 ? [mccMnc substringToIndex:3] : @"204";
    c->_mnc = mccMnc.length > 3 ? [mccMnc substringFromIndex:3] : @"08";
    c->_carrier = [carrier copy];
    c->_displayName = [name copy];
    c->_flag = [flag copy];
    return c;
}
@end

@implementation QTTPrefs

+ (instancetype)shared {
    static QTTPrefs *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[QTTPrefs alloc] init];
    });
    return inst;
}

- (NSString *)prefKey:(NSString *)key {
    if ([key hasPrefix:kQTTPrefix]) return key;
    return [kQTTPrefix stringByAppendingString:key];
}

- (BOOL)boolForKey:(NSString *)key defaultValue:(BOOL)def {
    id obj = [[NSUserDefaults standardUserDefaults] objectForKey:[self prefKey:key]];
    if (obj == nil) return def;
    return [obj boolValue];
}

- (void)setBool:(BOOL)value forKey:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] setBool:value forKey:[self prefKey:key]];
    [[NSNotificationCenter defaultCenter] postNotificationName:QTTPrefsDidChangeNotification object:key];
}

- (NSInteger)integerForKey:(NSString *)key defaultValue:(NSInteger)def {
    id obj = [[NSUserDefaults standardUserDefaults] objectForKey:[self prefKey:key]];
    if (obj == nil) return def;
    return [obj integerValue];
}

- (void)setInteger:(NSInteger)value forKey:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] setInteger:value forKey:[self prefKey:key]];
    [[NSNotificationCenter defaultCenter] postNotificationName:QTTPrefsDidChangeNotification object:key];
}

- (double)doubleForKey:(NSString *)key defaultValue:(double)def {
    id obj = [[NSUserDefaults standardUserDefaults] objectForKey:[self prefKey:key]];
    if (obj == nil) return def;
    return [obj doubleValue];
}

- (void)setDouble:(double)value forKey:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] setDouble:value forKey:[self prefKey:key]];
    [[NSNotificationCenter defaultCenter] postNotificationName:QTTPrefsDidChangeNotification object:key];
}

- (NSString *)stringForKey:(NSString *)key defaultValue:(NSString *)def {
    NSString *val = [[NSUserDefaults standardUserDefaults] stringForKey:[self prefKey:key]];
    return val ?: def;
}

- (void)setString:(NSString *)value forKey:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] setObject:value forKey:[self prefKey:key]];
    [[NSNotificationCenter defaultCenter] postNotificationName:QTTPrefsDidChangeNotification object:key];
}

- (NSArray<NSString *> *)stringArrayForKey:(NSString *)key {
    NSArray *arr = [[NSUserDefaults standardUserDefaults] stringArrayForKey:[self prefKey:key]];
    return arr ?: @[];
}

- (void)setStringArray:(NSArray<NSString *> *)array forKey:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] setObject:array forKey:[self prefKey:key]];
    [[NSNotificationCenter defaultCenter] postNotificationName:QTTPrefsDidChangeNotification object:key];
}

+ (NSArray<QTTCountry *> *)allCountries {
    static NSArray<QTTCountry *> *list = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        list = @[
            [QTTCountry iso:@"nl" mccMnc:@"20408"  carrier:@"KPN"        name:@"Нидерланды (Netherlands)" flag:@"🇳🇱"],
            [QTTCountry iso:@"us" mccMnc:@"310410" carrier:@"AT&T"       name:@"США (United States)" flag:@"🇺🇸"],
            [QTTCountry iso:@"gb" mccMnc:@"23430"  carrier:@"EE"         name:@"Великобритания (UK)" flag:@"🇬🇧"],
            [QTTCountry iso:@"de" mccMnc:@"26201"  carrier:@"Telekom"    name:@"Германия (Germany)" flag:@"🇩🇪"],
            [QTTCountry iso:@"fr" mccMnc:@"20801"  carrier:@"Orange"     name:@"Франция (France)" flag:@"🇫🇷"],
            [QTTCountry iso:@"es" mccMnc:@"21401"  carrier:@"Movistar"   name:@"Испания (Spain)" flag:@"🇪🇸"],
            [QTTCountry iso:@"it" mccMnc:@"22201"  carrier:@"TIM"        name:@"Италия (Italy)" flag:@"🇮🇹"],
            [QTTCountry iso:@"se" mccMnc:@"24001"  carrier:@"Telia"      name:@"Швеция (Sweden)" flag:@"🇸🇪"],
            [QTTCountry iso:@"pl" mccMnc:@"26003"  carrier:@"Orange"     name:@"Польша (Poland)" flag:@"🇵🇱"],
            [QTTCountry iso:@"ua" mccMnc:@"25503"  carrier:@"Kyivstar"   name:@"Украина (Ukraine)" flag:@"🇺🇦"],
            [QTTCountry iso:@"kz" mccMnc:@"40101"  carrier:@"Beeline"    name:@"Казахстан (Kazakhstan)" flag:@"🇰🇿"],
            [QTTCountry iso:@"by" mccMnc:@"25701"  carrier:@"A1"         name:@"Беларусь (Belarus)" flag:@"🇧🇾"],
            [QTTCountry iso:@"ru" mccMnc:@"25001"  carrier:@"MTS"        name:@"Россия (Russia)" flag:@"🇷🇺"],
            [QTTCountry iso:@"tr" mccMnc:@"28601"  carrier:@"Turkcell"   name:@"Турция (Turkey)" flag:@"🇹🇷"],
            [QTTCountry iso:@"jp" mccMnc:@"44010"  carrier:@"NTT Docomo" name:@"Япония (Japan)" flag:@"🇯🇵"],
            [QTTCountry iso:@"kr" mccMnc:@"45005"  carrier:@"SK Telecom" name:@"Южная Корея (South Korea)" flag:@"🇰🇷"],
            [QTTCountry iso:@"ca" mccMnc:@"302220" carrier:@"Telus"      name:@"Канада (Canada)" flag:@"🇨🇦"],
            [QTTCountry iso:@"au" mccMnc:@"50501"  carrier:@"Telstra"    name:@"Австралия (Australia)" flag:@"🇦🇺"],
            [QTTCountry iso:@"br" mccMnc:@"72406"  carrier:@"Vivo"       name:@"Бразилия (Brazil)" flag:@"🇧🇷"],
            [QTTCountry iso:@"mx" mccMnc:@"33403"  carrier:@"Telcel"     name:@"Мексика (Mexico)" flag:@"🇲🇽"],
            [QTTCountry iso:@"fi" mccMnc:@"24491"  carrier:@"Elisa"      name:@"Финляндия (Finland)" flag:@"🇫🇮"],
            [QTTCountry iso:@"no" mccMnc:@"24201"  carrier:@"Telenor"    name:@"Норвегия (Norway)" flag:@"🇳🇴"],
            [QTTCountry iso:@"ch" mccMnc:@"22801"  carrier:@"Swisscom"   name:@"Швейцария (Switzerland)" flag:@"🇨🇭"],
            [QTTCountry iso:@"at" mccMnc:@"23201"  carrier:@"A1"         name:@"Австрия (Austria)" flag:@"🇦🇹"],
            [QTTCountry iso:@"cz" mccMnc:@"23001"  carrier:@"T-Mobile"   name:@"Чехия (Czechia)" flag:@"🇨🇿"],
            [QTTCountry iso:@"ge" mccMnc:@"28201"  carrier:@"Geocell"    name:@"Грузия (Georgia)" flag:@"🇬🇪"],
            [QTTCountry iso:@"am" mccMnc:@"28301"  carrier:@"Beeline"    name:@"Армения (Armenia)" flag:@"🇦🇲"],
            [QTTCountry iso:@"az" mccMnc:@"40001"  carrier:@"Azercell"   name:@"Азербайджан (Azerbaijan)" flag:@"🇦🇿"],
            [QTTCountry iso:@"uz" mccMnc:@"43404"  carrier:@"Beeline"    name:@"Узбекистан (Uzbekistan)" flag:@"🇺🇿"],
            [QTTCountry iso:@"ae" mccMnc:@"42402"  carrier:@"Etisalat"   name:@"ОАЭ (UAE)" flag:@"🇦🇪"],
            [QTTCountry iso:@"il" mccMnc:@"42501"  carrier:@"Partner"    name:@"Израиль (Israel)" flag:@"🇮🇱"],
            [QTTCountry iso:@"in" mccMnc:@"40410"  carrier:@"Airtel"     name:@"Индия (India)" flag:@"🇮🇳"],
            [QTTCountry iso:@"id" mccMnc:@"51010"  carrier:@"Telkomsel"  name:@"Индонезия (Indonesia)" flag:@"🇮🇩"],
            [QTTCountry iso:@"th" mccMnc:@"52001"  carrier:@"AIS"        name:@"Таиланд (Thailand)" flag:@"🇹🇭"],
            [QTTCountry iso:@"vn" mccMnc:@"45201"  carrier:@"Viettel"    name:@"Вьетнам (Vietnam)" flag:@"🇻🇳"],
            [QTTCountry iso:@"ph" mccMnc:@"51502"  carrier:@"Globe"      name:@"Филиппины (Philippines)" flag:@"🇵🇭"]
        ];
    });
    return list;
}

- (BOOL)regionEnabled {
    return [self boolForKey:@"region_enabled" defaultValue:YES];
}

- (NSString *)regionISO {
    return [[self stringForKey:@"region_country" defaultValue:@"nl"] lowercaseString];
}

- (QTTCountry *)currentCountry {
    NSString *iso = [self regionISO];
    for (QTTCountry *c in [QTTPrefs allCountries]) {
        if ([c.iso isEqualToString:iso]) return c;
    }
    return [QTTPrefs allCountries].firstObject;
}

- (nullable NSString *)exportBackupJSON {
    NSDictionary *all = [[NSUserDefaults standardUserDefaults] dictionaryRepresentation];
    NSMutableDictionary *filtered = [NSMutableDictionary dictionary];
    for (NSString *k in all) {
        if ([k hasPrefix:kQTTPrefix]) {
            id v = all[k];
            if ([NSJSONSerialization isValidJSONObject:@{k: v}]) {
                filtered[k] = v;
            }
        }
    }
    NSError *err = nil;
    NSData *data = [NSJSONSerialization dataWithJSONObject:filtered options:NSJSONWritingPrettyPrinted error:&err];
    if (!data || err) return nil;
    return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
}

- (BOOL)importBackupJSON:(NSString *)jsonString {
    NSData *data = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    if (!data) return NO;
    NSError *err = nil;
    id obj = [NSJSONSerialization JSONObjectWithData:data options:0 error:&err];
    if (err || ![obj isKindOfClass:[NSDictionary class]]) return NO;
    NSDictionary *dict = (NSDictionary *)obj;
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    for (NSString *k in dict) {
        if ([k hasPrefix:kQTTPrefix]) {
            [ud setObject:dict[k] forKey:k];
        }
    }
    [[NSNotificationCenter defaultCenter] postNotificationName:QTTPrefsDidChangeNotification object:@"backup_import"];
    return YES;
}

- (void)resetAll {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSDictionary *all = [ud dictionaryRepresentation];
    for (NSString *k in all) {
        if ([k hasPrefix:kQTTPrefix]) {
            [ud removeObjectForKey:k];
        }
    }
    [[NSNotificationCenter defaultCenter] postNotificationName:QTTPrefsDidChangeNotification object:@"reset"];
}

@end
