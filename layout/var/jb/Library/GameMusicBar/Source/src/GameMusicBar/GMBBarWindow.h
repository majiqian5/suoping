//
//  GMBBarWindow.h
//  GameMusicBar — 顶部全局悬浮主卡片窗口
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class GMBSettingsPanel;

@interface GMBBarWindow : UIWindow

/// 重新按配置刷新卡片外观与布局（参数变更后调用）
- (void)refreshLayout;
/// 切换设置面板显隐
- (void)toggleSettings;
/// 关闭整个悬浮卡片
- (void)dismiss;

@end

NS_ASSUME_NONNULL_END
