#
# Copyright (C) 2024 OpenWrt.org
#
# This is free software, licensed under the GNU General Public License v2.
# See /LICENSE for more information.
#

include $(TOPDIR)/rules.mk

PKG_NAME:=aic8800
PKG_VERSION:=6.4.3.0
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com/radxa-pkg/aic8800.git
PKG_SOURCE_VERSION:=main
PKG_MIRROR_HASH:=skip

PKG_LICENSE:=GPL-3.0
PKG_LICENSE_FILES:=LICENSE

PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)
PKG_BUILD_PARALLEL:=1

# Use mac80211 backports for kernel 6.6+ compatibility
STAMP_CONFIGURED_DEPENDS := $(STAGING_DIR)/usr/include/mac80211-backport/backport/autoconf.h

include $(INCLUDE_DIR)/kernel.mk
include $(INCLUDE_DIR)/package.mk

define KernelPackage/aic8800
  SUBMENU:=Wireless Drivers
  TITLE:=AIC8800 Wi-Fi/Bluetooth USB driver
  DEPENDS:=+kmod-cfg80211 +kmod-mac80211 +kmod-mac80211-backports +kmod-usb-core @USB_SUPPORT @!LINUX_5_15
  FILES:=$(PKG_BUILD_DIR)/src/USB/driver_fw/drivers/aic8800/aic8800_fdrv/aic8800_fdrv.ko \
         $(PKG_BUILD_DIR)/src/USB/driver_fw/drivers/aic8800/aic_load_fw/aic_load_fw.ko
  AUTOLOAD:=$(call AutoProbe,aic8800_fdrv aic_load_fw)
  PROVIDES:=kmod-aic8800-fdrv kmod-aic8800-load-fw
  KERNEL_DEPENDS:=+kmod-cfg80211 +kmod-mac80211 +kmod-mac80211-backports
endef

define KernelPackage/aic8800/description
  Kernel driver for AIC8800 Wi-Fi/Bluetooth USB combo chips
  (Radxa Rock Pi, etc.). Supports fullmac 802.11ac/ax with USB interface.
endef

# Use mac80211 backports headers for compatibility with kernel 6.6+
BACKPORT_DIR:=$(STAGING_DIR)/usr/include/mac80211-backport

MAKE_OPTS:= \
	ARCH="$(LINUX_KARCH)" \
	CROSS_COMPILE="$(TARGET_CROSS)" \
	KDIR="$(LINUX_DIR)" \
	CONFIG_USB_SUPPORT=y \
	CONFIG_RWNX_FULLMAC=y \
	CONFIG_PLATFORM_UBUNTU=y \
	CONFIG_AIC8800_WLAN_SUPPORT=m \
	CONFIG_AIC_LOADFW_SUPPORT=m \
	CONFIG_USB_BT=y \
	CONFIG_RFTEST=y \
	EXTRA_CFLAGS="-Wno-error=unused-label -Wno-error=unused-variable -Wno-error=unused-function -Wno-error=implicit-fallthrough -I$(BACKPORT_DIR)/backport -I$(BACKPORT_DIR)"

define Build/Compile
	# Ensure backports are built first
	+$(MAKE) -C "$(LINUX_DIR)" \
		$(MAKE_OPTS) \
		M="$(PKG_BUILD_DIR)/src/USB/driver_fw/drivers/aic8800" \
		modules
endef

define Build/InstallDev
	$(INSTALL_DIR) $(1)/usr/include/aic8800
	$(CP) $(PKG_BUILD_DIR)/src/USB/driver_fw/drivers/aic8800/aic8800_fdrv/*.h $(1)/usr/include/aic8800/ 2>/dev/null || true
endef

define KernelPackage/aic8800/install
	$(INSTALL_DIR) $(1)/lib/firmware/aic8800
	$(CP) $(PKG_BUILD_DIR)/src/USB/driver_fw/fw/aic8800DC/* $(1)/lib/firmware/aic8800/ 2>/dev/null || true
endef

$(eval $(call KernelPackage,aic8800))