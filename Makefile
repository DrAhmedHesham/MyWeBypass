export ARCHS = arm64 arm64e
export TARGET = iphone:clang:latest:15.0
export THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MyWeBypass
MyWeBypass_FILES = MyWeBypass.m
MyWeBypass_CFLAGS = -fobjc-arc

include $(THEOS)/makefiles/tweak.mk
