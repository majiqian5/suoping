//
//  GMBConfig.m
//  GameMusicBar
//

#import "GMBConfig.h"

static NSString *const kGMBDefaultsDomain = @"com.gamemusicbar.settings";

@interface GMBConfig ()
@property (nonatomic, strong) NSUserDefaults *defaults;
+ (UIColor *)colorFromHex:(NSString *)hex;
+ (NSString *)hexFromColor:(UIColor *)color;
@end

@implementation GMBConfig

+ (instancetype)shared {
    static GMBConfig *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _defaults = [[NSUserDefaults alloc] initWithSuiteName:kGMBDefaultsDomain];
        [self load];
    }
    return self;
}

- (void)load {
    NSDictionary *defs = @{
        @"cardWidth":       @386.0,
        @"cardHeightRatio": @84.0,
        @"fontSize":        @20.0,
        @"fontWeight":      @66.0,
        @"opacity":         @75.0,
        @"blur":            @0.0,
        @"cornerRadius":    @160.0,
        @"themeHex":        @"#1C1C1E",
        @"expanded":        @(NO),
        @"colorPickerVisible": @(NO),
    };
    [_defaults registerDefaults:defs];

    _cardWidth       = [_defaults doubleForKey:@"cardWidth"];
    _cardHeightRatio = [_defaults doubleForKey:@"cardHeightRatio"];
    _fontSize        = [_defaults doubleForKey:@"fontSize"];
    _fontWeight      = [_defaults doubleForKey:@"fontWeight"];
    _opacity         = [_defaults doubleForKey:@"opacity"];
    _blur            = [_defaults doubleForKey:@"blur"];
    _cornerRadius    = [_defaults doubleForKey:@"cornerRadius"];
    _expanded        = [_defaults boolForKey:@"expanded"];
    _colorPickerVisible = [_defaults boolForKey:@"colorPickerVisible"];

    NSString *hex = [_defaults stringForKey:@"themeHex"] ?: @"#1C1C1E";
    _themeColor = [GMBConfig colorFromHex:hex];
}

- (void)save {
    [_defaults setDouble:_cardWidth forKey:@"cardWidth"];
    [_defaults setDouble:_cardHeightRatio forKey:@"cardHeightRatio"];
    [_defaults setDouble:_fontSize forKey:@"fontSize"];
    [_defaults setDouble:_fontWeight forKey:@"fontWeight"];
    [_defaults setDouble:_opacity forKey:@"opacity"];
    [_defaults setDouble:_blur forKey:@"blur"];
    [_defaults setDouble:_cornerRadius forKey:@"cornerRadius"];
    [_defaults setBool:_expanded forKey:@"expanded"];
    [_defaults setBool:_colorPickerVisible forKey:@"colorPickerVisible"];
    [_defaults setObject:[GMBConfig hexFromColor:_themeColor] forKey:@"themeHex"];
}

- (NSArray<NSDictionary *> *)sliderItems {
    return @[
        @{ @"title": @"卡片宽度", @"key": @"cardWidth",       @"min": @80.0,  @"max": @600.0, @"unit": @"" },
        @{ @"title": @"卡片高度", @"key": @"cardHeightRatio", @"min": @30.0,  @"max": @150.0, @"unit": @"%" },
        @{ @"title": @"文字大小", @"key": @"fontSize",        @"min": @10.0,  @"max": @40.0,  @"unit": @"" },
        @{ @"title": @"文字粗细", @"key": @"fontWeight",      @"min": @0.0,   @"max": @100.0, @"unit": @"%" },
        @{ @"title": @"透明度",   @"key": @"opacity",         @"min": @20.0,  @"max": @100.0, @"unit": @"%" },
        @{ @"title": @"模糊度",   @"key": @"blur",            @"min": @0.0,   @"max": @100.0, @"unit": @"%" },
        @{ @"title": @"卡片圆角", @"key": @"cornerRadius",    @"min": @0.0,   @"max": @200.0, @"unit": @"" },
    ];
}

#pragma mark - 颜色工具

+ (UIColor *)colorFromHex:(NSString *)hex {
    NSString *c = [hex stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"#"]];
    if (c.length == 3) {
        NSMutableString *s = [NSMutableString string];
        for (NSUInteger i = 0; i < 3; i++) { [s appendFormat:@"%C%C", [c characterAtIndex:i], [c characterAtIndex:i]]; }
        c = s;
    }
    if (c.length != 6) return [UIColor darkGrayColor];
    unsigned int rgb = 0;
    [[NSScanner scannerWithString:c] scanHexInt:&rgb];
    return [UIColor colorWithRed:((rgb >> 16) & 0xFF) / 255.0
                           green:((rgb >> 8) & 0xFF) / 255.0
                            blue:(rgb & 0xFF) / 255.0 alpha:1.0];
}

+ (NSString *)hexFromColor:(UIColor *)color {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [color getRed:&r green:&g blue:&b alpha:&a];
    return [NSString stringWithFormat:@"#%02X%02X%02X",
            (int)(round(r * 255)), (int)(round(g * 255)), (int)(round(b * 255))];
}

@end
