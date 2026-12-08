TARGET = iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

# 屏蔽警告即错误，避免不同 Theos/SDK 版本的细微警告导致打包失败
GO_EASY_ON_ME = 1

# Dopamine 是无根越狱，必须使用 rootless 打包（安装到 /var/jb）
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = CornerRound
CornerRound_FILES = Tweak.m
CornerRound_CFLAGS = -fobjc-arc
CornerRound_FRAMEWORKS = UIKit QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
