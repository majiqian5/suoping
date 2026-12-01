//
//  GMBColorPicker.m
//  GameMusicBar
//

#import "GMBColorPicker.h"
#import "GMBConfig.h"

@interface GMBColorPicker ()
@property (nonatomic, strong) UIView *panelView;
@property (nonatomic, strong) UIView *hueStrip;
@property (nonatomic, strong) NSMutableArray<UIButton *> *presetButtons;
- (void)applyHueGradient;
- (void)stripTapped:(UITapGestureRecognizer *)tap;
- (void)presetTapped:(UIButton *)b;
- (void)applyColor:(UIColor *)color;
@end

@implementation GMBColorPicker

- (instancetype)init {
    self = [super init];
    if (self) {
        _presetButtons = [NSMutableArray array];
        [self build];
        self.hidden = YES;
    }
    return self;
}

- (void)build {
    _panelView = [UIView new];
    _panelView.backgroundColor = [UIColor whiteColor];
    _panelView.layer.cornerRadius = 16;
    _panelView.clipsToBounds = YES;
    _panelView.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_panelView];

    UILabel *title = [UILabel new];
    title.text = @"颜色";
    title.textColor = [UIColor blackColor];
    title.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    [_panelView addSubview:title];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    [close setTitle:@"✕" forState:UIControlStateNormal];
    [close setTitleColor:[UIColor darkGrayColor] forState:UIControlStateNormal];
    close.translatesAutoresizingMaskIntoConstraints = NO;
    [_panelView addSubview:close];

    // 色相渐变条
    _hueStrip = [UIView new];
    _hueStrip.translatesAutoresizingMaskIntoConstraints = NO;
    [_panelView addSubview:_hueStrip];
    [self applyHueGradient];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(stripTapped:)];
    [_hueStrip addGestureRecognizer:tap];

    // 预设色块
    NSArray<UIColor *> *presets = @[
        [UIColor colorWithRed:0.85 green:0.10 blue:0.10 alpha:1],
        [UIColor blackColor],
        [UIColor colorWithRed:0.10 green:0.35 blue:0.90 alpha:1],
        [UIColor colorWithRed:0.10 green:0.70 blue:0.30 alpha:1],
        [UIColor colorWithRed:0.95 green:0.80 blue:0.10 alpha:1],
        [UIColor colorWithRed:0.95 green:0.55 blue:0.10 alpha:1],
        [UIColor colorWithRed:0.55 green:0.25 blue:0.85 alpha:1],
        [UIColor whiteColor],
        [UIColor colorWithRed:0.45 green:0.45 blue:0.45 alpha:1],
        [UIColor colorWithRed:0.90 green:0.35 blue:0.55 alpha:1],
    ];

    CGFloat swatch = 22;
    NSUInteger perRow = 5;
    for (NSUInteger i = 0; i < presets.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
        b.backgroundColor = presets[i];
        b.layer.cornerRadius = swatch / 2;
        b.layer.borderWidth = 1;
        b.layer.borderColor = [UIColor colorWithWhite:0.85 alpha:1].CGColor;
        [b addTarget:self action:@selector(presetTapped:) forControlEvents:UIControlEventTouchUpInside];
        b.translatesAutoresizingMaskIntoConstraints = NO;
        [_panelView addSubview:b];
        [_presetButtons addObject:b];

        NSUInteger row = i / perRow;
        NSUInteger col = i % perRow;
        b.frame = CGRectMake(16 + col * (swatch + 10), 110 + row * (swatch + 10), swatch, swatch);
    }

    title.frame = CGRectMake(16, 10, 80, 20);
    close.frame = CGRectMake(self.bounds.size.width - 36, 10, 24, 20);
    _hueStrip.frame = CGRectMake(16, 40, self.bounds.size.width - 32, 56);
}

- (void)applyHueGradient {
    CAGradientLayer *g = [CAGradientLayer layer];
    g.colors = @[
        (id)[UIColor redColor].CGColor,
        (id)[UIColor yellowColor].CGColor,
        (id)[UIColor greenColor].CGColor,
        (id)[UIColor cyanColor].CGColor,
        (id)[UIColor blueColor].CGColor,
        (id)[UIColor magentaColor].CGColor,
        (id)[UIColor redColor].CGColor,
    ];
    g.startPoint = CGPointMake(0, 0.5);
    g.endPoint = CGPointMake(1, 0.5);
    g.frame = _hueStrip.bounds;
    [_hueStrip.layer addSublayer:g];
}

- (void)stripTapped:(UITapGestureRecognizer *)tap {
    CGPoint p = [tap locationInView:_hueStrip];
    CGFloat ratio = MAX(0, MIN(1, p.x / _hueStrip.bounds.size.width));
    UIColor *color = [UIColor colorWithHue:ratio saturation:0.75 brightness:0.9 alpha:1];
    [self applyColor:color];
}

- (void)presetTapped:(UIButton *)b {
    [self applyColor:b.backgroundColor];
}

- (void)applyColor:(UIColor *)color {
    GMBConfig *cfg = [GMBConfig shared];
    cfg.themeColor = color;
    [cfg save];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"GMBThemeColorDidChange" object:nil];
}

- (void)show {
    self.hidden = NO;
    [GMBConfig shared].colorPickerVisible = YES;
}

- (void)hide {
    self.hidden = YES;
    [GMBConfig shared].colorPickerVisible = NO;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _panelView.frame = self.bounds;
    CALayer *gradient = _hueStrip.layer.sublayers.firstObject;
    if (gradient) {
        gradient.frame = _hueStrip.bounds;
    }
}

@end
