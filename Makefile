TARGET := iphone:clang:latest:15.0
ARCHS := arm64 arm64e
INSTALL_TARGET_PROCESSES = FortniteClient-IOS-Shipping

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FNRAMBypass
FNRAMBypass_FILES = Tweak.x
FNRAMBypass_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
