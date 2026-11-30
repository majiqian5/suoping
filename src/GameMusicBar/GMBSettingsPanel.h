//
//  GMBSettingsPanel.h
//  GameMusicBar — 外观参数调节面板
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GMBSettingsPanel : UIView

@property (nonatomic, assign, readonly) BOOL isShowing;

- (void)toggle;
- (void)show;
- (void)hide;
/// 参数变更后刷新面板上的数值显示
- (void)reloadValues;

@end

NS_ASSUME_NONNULL_END
