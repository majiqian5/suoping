//
//  Tweak.x
//  GameMusicBar — 注入入口：进程启动后创建顶部悬浮主卡片
//

#import <UIKit/UIKit.h>
#import "GMBBarWindow.h"

static GMBBarWindow *gBarWindow = nil;

static void GMBSetupBarWindow(void) {
    // 仅在前台 App（游戏等）中显示，不在 SpringBoard 桌面悬挂
    NSString *bundleId = [[NSBundle mainBundle] bundleIdentifier] ?: @"";
    if ([bundleId isEqualToString:@"com.apple.springboard"]) { return; }

    if (gBarWindow) { return; }
    gBarWindow = [[GMBBarWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    [gBarWindow makeKeyAndVisible];
    [gBarWindow refreshLayout];
}

%ctor {
    // 注入完成后延迟到主循环，等待 keyWindow 就绪
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        GMBSetupBarWindow();
    });
}
