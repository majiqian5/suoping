//
//  GMBConfig.h
//  GameMusicBar — 外观参数与状态数据模型（持久化到 NSUserDefaults）
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GMBConfig : NSObject

/// 卡片宽度（pt）
@property (nonatomic, assign) CGFloat cardWidth;
/// 卡片高度占屏比例（%）
@property (nonatomic, assign) CGFloat cardHeightRatio;
/// 文字大小（pt）
@property (nonatomic, assign) CGFloat fontSize;
/// 文字粗细（%，0~100 映射到 UIFontWeight）
@property (nonatomic, assign) CGFloat fontWeight;
/// 卡片不透明度（%）
@property (nonatomic, assign) CGFloat opacity;
/// 背景模糊强度（%）
@property (nonatomic, assign) CGFloat blur;
/// 卡片圆角（pt）
@property (nonatomic, assign) CGFloat cornerRadius;
/// 主题色（卡片背景基色）
@property (nonatomic, strong) UIColor *themeColor;
/// 音乐面板是否展开
@property (nonatomic, assign) BOOL expanded;
/// 拾色器是否显示
@property (nonatomic, assign) BOOL colorPickerVisible;

+ (instancetype)shared;

/// 从持久化存储加载全部参数
- (void)load;
/// 保存全部参数
- (void)save;

/// 滑块参数定义（顺序与视频设置面板一致）
- (NSArray<NSDictionary *> *)sliderItems;

@end

NS_ASSUME_NONNULL_END
