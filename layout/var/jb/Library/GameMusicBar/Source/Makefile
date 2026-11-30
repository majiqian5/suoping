# GameMusicBar — 游戏场景顶部悬浮音乐/状态卡片（rootless 无根越狱插件）
# 编译环境：Theos（手机端或 macOS/Linux 交叉编译均可）
# 打包命令：make package  （产物在 ./packages/ 目录）

ARCHS = arm64 arm64e
TARGET = iphone:clang:16.5:15.0
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = GameMusicBar

GameMusicBar_FILES = \
	src/Tweak.x \
	src/GameMusicBar/GMBConfig.m \
	src/GameMusicBar/GMBBarWindow.m \
	src/GameMusicBar/GMBSettingsPanel.m \
	src/GameMusicBar/GMBColorPicker.m

GameMusicBar_CFLAGS = -fobjc-arc -Isrc/GameMusicBar -Wno-unused-const-variable
GameMusicBar_FRAMEWORKS = UIKit MediaPlayer QuartzCore CoreGraphics

include $(THEOS_MAKE_PATH)/tweak.mk
