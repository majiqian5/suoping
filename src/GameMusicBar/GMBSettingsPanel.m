//
//  GMBSettingsPanel.m
//  GameMusicBar
//

#import "GMBSettingsPanel.h"
#import "GMBConfig.h"

@interface GMBSettingsPanel ()
@property (nonatomic, strong) UIView *panelView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *closeButton;
@property (nonatomic, strong) NSMutableArray<UISlider *> *sliders;
@property (nonatomic, strong) NSMutableArray<UILabel *> *valueLabels;
@property (nonatomic, assign) BOOL showing;
- (void)sliderChanged:(UISlider *)slider;
- (void)reloadValues;
- (NSString *)formatNumber:(CGFloat)v;
@end

@implementation GMBSettingsPanel

- (instancetype)init {
    self = [super init];
    if (self) {
        _sliders = [NSMutableArray array];
        _valueLabels = [NSMutableArray array];
        [self build];
        self.hidden = YES;
    }
    return self;
}

- (void)build {
    _panelView = [UIView new];
    _panelView.backgroundColor = [UIColor colorWithRed:0.12 green:0.12 blue:0.13 alpha:0.92];
    _panelView.layer.cornerRadius = 18;
    _panelView.clipsToBounds = YES;
    _panelView.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_panelView];

    _titleLabel = [UILabel new];
    _titleLabel.text = @"快速调节";
    _titleLabel.textColor = [UIColor whiteColor];
    _titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_panelView addSubview:_titleLabel];

    _closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [_closeButton setTitle:@"✕" forState:UIControlStateNormal];
    [_closeButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _closeButton.titleLabel.font = [UIFont systemFontOfSize:15];
    [_closeButton addTarget:self action:@selector(hide) forControlEvents:UIControlEventTouchUpInside];
    _closeButton.translatesAutoresizingMaskIntoConstraints = NO;
    [_panelView addSubview:_closeButton];

    NSArray *items = [GMBConfig shared].sliderItems;
    CGFloat rowH = 30;
    CGFloat top = 44;
    for (NSUInteger i = 0; i < items.count; i++) {
        NSDictionary *item = items[i];

        UILabel *name = [UILabel new];
        name.text = item[@"title"];
        name.textColor = [UIColor colorWithWhite:0.85 alpha:1];
        name.font = [UIFont systemFontOfSize:12];
        name.translatesAutoresizingMaskIntoConstraints = NO;
        [_panelView addSubview:name];

        UISlider *slider = [UISlider new];
        slider.minimumValue = [item[@"min"] floatValue];
        slider.maximumValue = [item[@"max"] floatValue];
        slider.tag = i;
        [slider addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged];
        slider.translatesAutoresizingMaskIntoConstraints = NO;
        [_panelView addSubview:slider];
        [_sliders addObject:slider];

        UILabel *value = [UILabel new];
        value.textColor = [UIColor whiteColor];
        value.font = [UIFont systemFontOfSize:12];
        value.textAlignment = NSTextAlignmentRight;
        value.translatesAutoresizingMaskIntoConstraints = NO;
        [_panelView addSubview:value];
        [_valueLabels addObject:value];

        CGFloat y = top + i * rowH;
        name.frame = CGRectMake(16, y, 72, 20);
        slider.frame = CGRectMake(96, y, self.bounds.size.width - 160, 20);
        value.frame = CGRectMake(self.bounds.size.width - 64, y, 48, 20);
    }

    [self reloadValues];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _panelView.frame = self.bounds;
    NSArray *items = [GMBConfig shared].sliderItems;
    for (NSUInteger i = 0; i < items.count; i++) {
        UISlider *slider = _sliders[i];
        UILabel *value = _valueLabels[i];
        CGFloat y = 44 + i * 30;
        slider.frame = CGRectMake(96, y, self.bounds.size.width - 160, 20);
        value.frame = CGRectMake(self.bounds.size.width - 64, y, 48, 20);
    }
}

- (void)sliderChanged:(UISlider *)slider {
    NSArray *items = [GMBConfig shared].sliderItems;
    NSDictionary *item = items[slider.tag];
    NSString *key = item[@"key"];
    GMBConfig *cfg = [GMBConfig shared];

    [cfg setValue:@(slider.value) forKey:key];
    [cfg save];
    [self reloadValues];

    [[NSNotificationCenter defaultCenter] postNotificationName:@"GMBThemeColorDidChange" object:nil];
}

- (void)reloadValues {
    GMBConfig *cfg = [GMBConfig shared];
    NSArray *items = [GMBConfig shared].sliderItems;
    for (NSUInteger i = 0; i < items.count; i++) {
        NSDictionary *item = items[i];
        NSString *key = item[@"key"];
        CGFloat v = [[cfg valueForKey:key] doubleValue];
        _sliders[i].value = v;
        NSString *unit = item[@"unit"];
        _valueLabels[i].text = [NSString stringWithFormat:@"%@%@",
                               [self formatNumber:v], unit];
    }
}

- (NSString *)formatNumber:(CGFloat)v {
    if (fmod(v, 1.0) == 0) {
        return [NSString stringWithFormat:@"%ld", (long)round(v)];
    }
    return [NSString stringWithFormat:@"%.0f", v];
}

#pragma mark - 显隐

- (BOOL)isShowing { return _showing; }

- (void)toggle { _showing ? [self hide] : [self show]; }

- (void)show {
    _showing = YES;
    self.hidden = NO;
    [self reloadValues];
}

- (void)hide {
    _showing = NO;
    self.hidden = YES;
}

@end
