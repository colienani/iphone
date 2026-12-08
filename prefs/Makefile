TARGET = iphone:clang:16.5:15.0
ARCHS = arm64 arm64e

GO_EASY_ON_ME = 1

BUNDLE_NAME = CornerRoundPrefs
CornerRoundPrefs_FILES = CornerRoundPrefs.m
CornerRoundPrefs_INSTALL_PATH = /Library/PreferenceBundles
CornerRoundPrefs_FRAMEWORKS = UIKit
CornerRoundPrefs_PRIVATE_FRAMEWORKS = Preferences
CornerRoundPrefs_CFLAGS = -fobjc-arc

THEOS_PACKAGE_SCHEME = rootless

include $(THEOS_MAKE_PATH)/bundle.mk
