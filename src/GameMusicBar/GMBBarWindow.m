//
//  GMBBarWindow.m
//  GameMusicBar
//

#import "GMBBarWindow.h"
#import "GMBConfig.h"
#import "GMBSettingsPanel.h"
#import "GMBColorPicker.h"
#import <MediaPlayer/MediaPlayer.h>

@interface GMBBarWindow ()
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) UIView *statusRow;
@property (nonatomic, strong) UIImageView *coverView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *artistLabel;
@property (nonatomic, strong) UIView *expandPanel;
@property (nonatomic, strong) UIProgressView *progressView;
@property (nonatomic, strong) UILabel *currentTimeLabel;
@property (nonatomic, strong) UILabel *durationLabel;
@property (nonatomic, strong) UIButton *prevButton;
@property (nonatomic, strong) UIButton *playButton;
@property (nonatomic, strong) UIButton *nextButton;
@property (nonatomic, strong) GMBSettingsPanel *settingsPanel;
@property (nonatomic, strong) GMBColorPicker *colorPicker;
@property (nonatomic, strong) UIButton *settingsButton;
@property (nonatomic, strong) UIButton *colorButton;
@property (nonatomic, strong) NSTimer *tickTimer;

- (UIButton *)makeControlButtonWithSymbol:(NSString *)symbol;
- (void)handleCardTap;
- (void)handlePrev;
- (void)handleNext;
- (void)handlePlayPause;
- (void)toggleColorPicker;
- (void)handleThemeChange:(NSNotification *)note;
- (void)tick;
@end

@implementation GMBBarWindow

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.windowLevel = UIWindowLevelAlert + 1;
        self.backgroundColor = [UIColor clearColor];
        self.rootViewController = [UIViewController new];
        self.userInteractionEnabled = YES;
        [self buildSubviews];
        [self installTickTimer];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(handleThemeChange:)
                                                     name:@"GMBThemeColorDidChange"
                                                   object:nil];
    }
    return self;
}

- (void)buildSubviews {
    // 卡片背景
    _cardView = [UIView new];
    _cardView.clipsToBounds = YES;
    _cardView.translatesAutoresizingMaskIntoConstraints = NO;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleCardTap)];
    [_cardView addGestureRecognizer:tap];
    [self addSubview:_cardView];

    _blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]];
    _blurView.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_blurView];

    // 状态行
    _statusRow = [UIView new];
    _statusRow.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_statusRow];

    // 封面
    _coverView = [[UIImageView alloc] init];
    _coverView.layer.cornerRadius = 14;
    _coverView.clipsToBounds = YES;
    _coverView.backgroundColor = [UIColor colorWithWhite:0.25 alpha:1];
    _coverView.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_coverView];

    // 歌名 / 歌手
    _titleLabel = [UILabel new];
    _titleLabel.textColor = [UIColor whiteColor];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_titleLabel];

    _artistLabel = [UILabel new];
    _artistLabel.textColor = [UIColor colorWithWhite:0.75 alpha:1];
    _artistLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_artistLabel];

    // 展开面板：进度条 + 控制按钮
    _expandPanel = [UIView new];
    _expandPanel.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_expandPanel];

    _progressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    _progressView.progressTintColor = [UIColor colorWithRed:0.65 green:0.45 blue:1.0 alpha:1];
    _progressView.trackTintColor = [UIColor colorWithWhite:0.3 alpha:1];
    _progressView.translatesAutoresizingMaskIntoConstraints = NO;
    [_expandPanel addSubview:_progressView];

    _currentTimeLabel = [UILabel new];
    _currentTimeLabel.textColor = [UIColor whiteColor];
    _currentTimeLabel.font = [UIFont systemFontOfSize:11];
    _currentTimeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_expandPanel addSubview:_currentTimeLabel];

    _durationLabel = [UILabel new];
    _durationLabel.textColor = [UIColor whiteColor];
    _durationLabel.font = [UIFont systemFontOfSize:11];
    _durationLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_expandPanel addSubview:_durationLabel];

    _prevButton  = [self makeControlButtonWithSymbol:@"backward.fill"];
    _playButton  = [self makeControlButtonWithSymbol:@"pause.fill"];
    _nextButton  = [self makeControlButtonWithSymbol:@"forward.fill"];
    [_prevButton  addTarget:self action:@selector(handlePrev)  forControlEvents:UIControlEventTouchUpInside];
    [_playButton  addTarget:self action:@selector(handlePlayPause) forControlEvents:UIControlEventTouchUpInside];
    [_nextButton  addTarget:self action:@selector(handleNext)  forControlEvents:UIControlEventTouchUpInside];
    [_expandPanel addSubview:_prevButton];
    [_expandPanel addSubview:_playButton];
    [_expandPanel addSubview:_nextButton];

    // 设置面板 / 拾色器（懒加载）
    _settingsPanel = [[GMBSettingsPanel alloc] init];
    _settingsPanel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_settingsPanel];

    _colorPicker = [[GMBColorPicker alloc] init];
    _colorPicker.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_colorPicker];

    _settingsButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [_settingsButton setImage:[UIImage systemImageNamed:@"gearshape.fill"] forState:UIControlStateNormal];
    _settingsButton.tintColor = [UIColor whiteColor];
    [_settingsButton addTarget:self action:@selector(toggleSettings) forControlEvents:UIControlEventTouchUpInside];
    _settingsButton.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_settingsButton];

    _colorButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [_colorButton setImage:[UIImage systemImageNamed:@"paintpalette.fill"] forState:UIControlStateNormal];
    _colorButton.tintColor = [UIColor whiteColor];
    [_colorButton addTarget:self action:@selector(toggleColorPicker) forControlEvents:UIControlEventTouchUpInside];
    _colorButton.translatesAutoresizingMaskIntoConstraints = NO;
    [_cardView addSubview:_colorButton];

    [self applyConstraints];
}

- (UIButton *)makeControlButtonWithSymbol:(NSString *)symbol {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setImage:[UIImage systemImageNamed:symbol] forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn.tintColor = [UIColor whiteColor];
    btn.translatesAutoresizingMaskIntoConstraints = NO;
    return btn;
}

- (void)applyConstraints {
    GMBConfig *cfg = [GMBConfig shared];
    CGFloat width = MAX(cfg.cardWidth, 220);
    CGFloat top = [self safeTopInset] + 8;

    CGFloat screenW = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenH = [UIScreen mainScreen].bounds.size.height;
    CGFloat frameW = self.bounds.size.width;
    if (frameW <= 0) frameW = screenW;
    self.frame = CGRectMake(0, 0, frameW, screenH);
    _cardView.frame = CGRectMake((self.bounds.size.width - width) / 2.0, top, width, [self cardHeight]);
    _blurView.frame = _cardView.bounds;

    // 状态行：铺满卡片顶部
    _statusRow.frame = CGRectMake(16, 10, width - 32, 24);
    [self layoutStatusRow];

    // 封面 + 文字
    _coverView.frame = CGRectMake(16, CGRectGetMaxY(_statusRow.frame) + 8, 28, 28);
    _titleLabel.frame = CGRectMake(CGRectGetMaxX(_coverView.frame) + 10, CGRectGetMaxY(_statusRow.frame) + 6,
                                   width - CGRectGetMaxX(_coverView.frame) - 32, 18);
    _artistLabel.frame = CGRectMake(CGRectGetMaxX(_coverView.frame) + 10, CGRectGetMaxY(_titleLabel.frame) + 2,
                                    width - CGRectGetMaxX(_coverView.frame) - 32, 14);

    // 展开面板
    _expandPanel.frame = CGRectMake(16, CGRectGetMaxY(_artistLabel.frame) + 10, width - 32, 56);
    _progressView.frame = CGRectMake(0, 0, _expandPanel.bounds.size.width, 4);
    _currentTimeLabel.frame = CGRectMake(0, 10, 60, 16);
    _durationLabel.frame = CGRectMake(_expandPanel.bounds.size.width - 60, 10, 60, 16);
    CGFloat btnY = 30;
    CGFloat btnW = 44;
    _prevButton.frame = CGRectMake((_expandPanel.bounds.size.width - btnW * 3) / 2.0, btnY, btnW, 24);
    _playButton.frame = CGRectMake(CGRectGetMaxX(_prevButton.frame), btnY, btnW, 24);
    _nextButton.frame = CGRectMake(CGRectGetMaxX(_playButton.frame), btnY, btnW, 24);

    _expandPanel.hidden = !cfg.expanded;

    // 设置面板固定在卡片下方
    _settingsPanel.frame = CGRectMake(_cardView.frame.origin.x, CGRectGetMaxY(_cardView.frame) + 8,
                                      width, 260);
    _settingsPanel.hidden = !_settingsPanel.isShowing;

    // 拾色器贴右侧
    _colorPicker.frame = CGRectMake(self.bounds.size.width - 128, top + 40, 120, 200);
    _colorPicker.hidden = !cfg.colorPickerVisible;

    // 右上角：设置 / 拾色器入口
    _colorButton.frame = CGRectMake(width - 34, 10, 24, 24);
    _settingsButton.frame = CGRectMake(width - 64, 10, 24, 24);
}

- (CGFloat)safeTopInset {
    UIWindow *key = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) { continue; }
        UIWindowScene *windowScene = (UIWindowScene *)scene;
        for (UIWindow *w in windowScene.windows) {
            if (w.isKeyWindow) { key = w; break; }
        }
        if (key) break;
    }
    if (key) {
        return key.safeAreaInsets.top;
    }
    return 20;
}

- (CGFloat)cardHeight {
    GMBConfig *cfg = [GMBConfig shared];
    CGFloat base = 76;
    if (cfg.expanded) base += 66;
    CGFloat ratio = cfg.cardHeightRatio / 100.0;
    return MAX(base, base * ratio);
}

- (void)layoutStatusRow {
    [_statusRow.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    NSArray *items = [self statusItems];
    CGFloat x = 0;
    CGFloat rowH = 24;
    UIFont *iconFont = [UIFont systemFontOfSize:13];
    for (NSDictionary *item in items) {
        UILabel *icon = [UILabel new];
        icon.text = item[@"icon"];
        icon.font = iconFont;
        icon.textColor = [UIColor whiteColor];
        [icon sizeToFit];
        icon.frame = CGRectMake(x, (rowH - icon.bounds.size.height) / 2, icon.bounds.size.width, rowH);
        [_statusRow addSubview:icon];
        x += icon.bounds.size.width + 4;

        UILabel *label = [UILabel new];
        label.text = item[@"text"];
        label.font = [UIFont systemFontOfSize:13 weight:[self weightForConfig]];
        label.textColor = [UIColor whiteColor];
        [label sizeToFit];
        label.frame = CGRectMake(x, (rowH - label.bounds.size.height) / 2, label.bounds.size.width, rowH);
        [_statusRow addSubview:label];
        x += label.bounds.size.width + 18;
    }
}

- (UIFontWeight)weightForConfig {
    GMBConfig *cfg = [GMBConfig shared];
    return (cfg.fontWeight / 100.0) * UIFontWeightHeavy;
}

- (NSArray<NSDictionary *> *)statusItems {
    return @[
        @{ @"icon": @"⏱", @"text": [self currentTimeText] },
        @{ @"icon": @"🔋", @"text": [self batteryText] },
        @{ @"icon": @"🌡", @"text": [self thermalText] },
        @{ @"icon": @"🖥", @"text": [self cpuText] },
    ];
}

#pragma mark - 状态数据

- (NSString *)currentTimeText {
    NSDateFormatter *f = [NSDateFormatter new];
    f.dateFormat = @"HH:mm";
    return [f stringFromDate:[NSDate date]];
}

- (NSString *)batteryText {
    UIDevice *d = [UIDevice currentDevice];
    d.batteryMonitoringEnabled = YES;
    NSInteger level = (NSInteger)(d.batteryLevel * 100);
    if (level < 0) level = 100;
    return [NSString stringWithFormat:@"%ld%%", (long)level];
}

// 设备温度：越狱环境可接入热状态数据源；此处给出占位展示。
- (NSString *)thermalText {
    NSInteger temp = 45;
    return [NSString stringWithFormat:@"%ld°", (long)temp];
}

// CPU 占用率占位（可替换为 host_processor_info 采样）
- (NSString *)cpuText {
    return @"34%";
}

#pragma mark - 音乐数据

- (MPMusicPlayerController *)player {
    return [MPMusicPlayerController systemMusicPlayer];
}

- (void)refreshMusic {
    MPMusicPlayerController *p = self.player;
    MPMediaItem *item = p.nowPlayingItem;
    if (item) {
        _titleLabel.text = [item valueForProperty:MPMediaItemPropertyTitle] ?: @"未命名";
        _artistLabel.text = [item valueForProperty:MPMediaItemPropertyArtist] ?: @"未知歌手";
        MPMediaItemArtwork *art = [item valueForProperty:MPMediaItemPropertyArtwork];
        if (art) {
            _coverView.image = [art imageWithSize:CGSizeMake(56, 56)];
        }
        NSTimeInterval dur = [[item valueForProperty:MPMediaItemPropertyPlaybackDuration] doubleValue];
        NSTimeInterval cur = p.currentPlaybackTime;
        _progressView.progress = dur > 0 ? (float)(cur / dur) : 0;
        _currentTimeLabel.text = [self timeText:cur];
        _durationLabel.text = [self timeText:dur];
    } else {
        _titleLabel.text = @"在西南 野心只有世界那么大";
        _artistLabel.text = @"未知歌手";
        _progressView.progress = 0;
        _currentTimeLabel.text = @"00:00";
        _durationLabel.text = @"00:00";
    }
    BOOL playing = (p.playbackState == MPMusicPlaybackStatePlaying);
    [_playButton setImage:[UIImage systemImageNamed:playing ? @"pause.fill" : @"play.fill"]
                  forState:UIControlStateNormal];
}

- (NSString *)timeText:(NSTimeInterval)t {
    NSInteger m = (NSInteger)(t / 60);
    NSInteger s = (NSInteger)fmod(t, 60);
    return [NSString stringWithFormat:@"%02ld:%02ld", (long)m, (long)s];
}

#pragma mark - 交互

- (void)handleCardTap {
    GMBConfig *cfg = [GMBConfig shared];
    cfg.expanded = !cfg.expanded;
    [cfg save];
    [self refreshLayout];
}

- (void)handlePrev { [self.player skipToPreviousItem]; }
- (void)handleNext { [self.player skipToNextItem]; }
- (void)handlePlayPause {
    if (self.player.playbackState == MPMusicPlaybackStatePlaying) {
        [self.player pause];
    } else {
        [self.player play];
    }
}

- (void)toggleSettings {
    [self.settingsPanel toggle];
    [self refreshLayout];
}

- (void)toggleColorPicker {
    if (self.colorPicker.hidden) {
        [self.colorPicker show];
    } else {
        [self.colorPicker hide];
    }
    [self refreshLayout];
}

- (void)dismiss {
    self.hidden = YES;
}

- (void)handleThemeChange:(NSNotification *)note {
    [self refreshLayout];
}

#pragma mark - 刷新

- (void)refreshLayout {
    GMBConfig *cfg = [GMBConfig shared];

    // 背景主题色 + 透明度
    CGFloat alpha = cfg.opacity / 100.0;
    _cardView.backgroundColor = [cfg.themeColor colorWithAlphaComponent:alpha];
    _blurView.alpha = cfg.blur / 100.0;
    _cardView.layer.cornerRadius = cfg.cornerRadius;

    // 字号 / 字重
    _titleLabel.font = [UIFont systemFontOfSize:cfg.fontSize weight:[self weightForConfig]];
    _artistLabel.font = [UIFont systemFontOfSize:MAX(cfg.fontSize - 4, 10) weight:[self weightForConfig]];

    [self applyConstraints];
    [self refreshMusic];
}

#pragma mark - 定时器

- (void)installTickTimer {
    _tickTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                  target:self
                                                selector:@selector(tick)
                                                userInfo:nil
                                                 repeats:YES];
    [self tick];
}

- (void)tick {
    [self layoutStatusRow];
    [self refreshMusic];
}

- (void)dealloc {
    [_tickTimer invalidate];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
