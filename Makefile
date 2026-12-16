TARGET := iphone:clang:latest:16.0
ARCHS := arm64
INSTALL_TARGET_PROCESSES := TikTok Aweme

# Self-contained pure ObjC runtime swizzling (zero CydiaSubstrate/ElleKit dependency!)
LOGOS_DEFAULT_GENERATOR = internal

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = qTT

qTT_FILES = \
	vendor/fishhook/fishhook.c \
	Sources/Core/QTTPrefs.m \
	Sources/Core/QTTAssets.m \
	Sources/Core/QTTDiagnostics.m \
	Sources/Core/QTTBadges.m \
	Sources/Hooks/Tweak.xm \
	Sources/Hooks/RegionHooks.xm \
	Sources/Hooks/FeedHooks.xm \
	Sources/Hooks/MediaHooks.xm \
	Sources/Hooks/PlayerHooks.xm \
	Sources/Hooks/AppearanceHooks.xm \
	Sources/Hooks/PrivacyHooks.xm \
	Sources/Hooks/StreaksHooks.xm \
	Sources/Hooks/CommentsHooks.xm \
	Sources/Hooks/SettingsEntryHooks.xm \
	Sources/UI/QTTSettingsHost.swift \
	Sources/UI/Theme/QTTTheme.swift \
	Sources/UI/Theme/LavaHeaderView.swift \
	Sources/UI/Components/QTTComponents.swift \
	Sources/UI/Components/JumpingMascotOverlay.swift \
	Sources/UI/Pages/HomePage.swift \
	Sources/UI/Pages/RegionPage.swift \
	Sources/UI/Pages/FeedPage.swift \
	Sources/UI/Pages/AppearancePage.swift \
	Sources/UI/Pages/ProfileAndFakePages.swift \
	Sources/UI/Pages/StreaksPage.swift \
	Sources/UI/Pages/PrivacyPages.swift \
	Sources/UI/Pages/ExtraAndFaqPages.swift

qTT_CFLAGS = -fobjc-arc -ISources/Core -Ivendor/fishhook -Wno-deprecated-declarations -Wno-unused-function
qTT_SWIFTFLAGS = -import-objc-header Sources/Core/QTTBridge.h -parse-as-library
qTT_FRAMEWORKS = UIKit Foundation SwiftUI CoreTelephony Photos AVFoundation QuartzCore CoreGraphics

include $(THEOS_MAKE_PATH)/tweak.mk

