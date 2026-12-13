TARGET := iphone:clang:latest:14.0
ARCHS  := arm64
DEBUG  := 0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = vipunlock
vipunlock_FILES = Tweak.x
vipunlock_CFLAGS = -fobjc-arc
vipunlock_FRAMEWORKS = Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
