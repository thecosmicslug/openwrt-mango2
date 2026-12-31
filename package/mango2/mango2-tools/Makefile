include $(TOPDIR)/rules.mk

PKG_NAME:=mango2-tools
PKG_RELEASE:=8
PKG_LICENSE:=GPL-2.0-only
# in the target packages of this build: the openwrt-mango2 feed and the ImageBuilder carry them
PKG_FLAGS:=nonshared

include $(INCLUDE_DIR)/package.mk

define Package/mango2-tools
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=GL.iNet GL-MG1300 self-test, switch controls and USB power
  DEPENDS:=@TARGET_ramips_mt7621_DEVICE_glinet_gl-mg1300
  PKGARCH:=all
endef

define Package/mango2-tools/description
  mango2-selftest checks a freshly flashed router (read-only), mango2-hwtest
  checks the slide switch, LEDs and GPIOs, and mango2-usb-power switches the
  USB port power. BTN_0 controls a VPN-only lock or the 2.4 GHz AP; a short
  reset-button press selects the mode, and a 5-second hold still factory-resets.
  Images built on openwrt-mango2 add checks to the self-test in
  /usr/share/mg1300/selftest.d or /usr/share/travelwrt/selftest.d. The tools
  were called mg1300-* in earlier images; those names still work.
endef

define Package/mango2-tools/conffiles
/etc/switch_mode
endef

define Build/Compile
endef

define Package/mango2-tools/install
	$(INSTALL_DIR) $(1)/etc/rc.button $(1)/etc/init.d $(1)/etc/uci-defaults \
		$(1)/usr/lib/mango2 $(1)/usr/sbin $(1)/usr/share/mg1300/selftest.d
	$(INSTALL_BIN) ./files/usr/sbin/mango2-selftest ./files/usr/sbin/mango2-hwtest \
		./files/usr/sbin/mango2-usb-power $(1)/usr/sbin/
	$(INSTALL_BIN) ./files/etc/rc.button/BTN_0 $(1)/etc/rc.button/BTN_0
	$(INSTALL_BIN) ./files/etc/init.d/mango2-switch $(1)/etc/init.d/mango2-switch
	$(INSTALL_BIN) ./files/etc/uci-defaults/97_mango2-vpn $(1)/etc/uci-defaults/97_mango2-vpn
	$(INSTALL_BIN) ./files/etc/uci-defaults/98_mango2-lan-ipv6 $(1)/etc/uci-defaults/98_mango2-lan-ipv6
	$(INSTALL_CONF) ./files/etc/switch_mode $(1)/etc/switch_mode
	$(INSTALL_BIN) ./files/usr/lib/mango2/reset-button.sh $(1)/usr/lib/mango2/
	$(INSTALL_DATA) ./files/usr/lib/mango2/switch-leds.sh ./files/usr/lib/mango2/switch-state.sh $(1)/usr/lib/mango2/
	# the names of earlier images, for one more series
	$(LN) mango2-selftest $(1)/usr/sbin/mg1300-selftest
	$(LN) mango2-hwtest $(1)/usr/sbin/mg1300-hwtest
	$(LN) mango2-usb-power $(1)/usr/sbin/mg1300-usb-power
endef

$(eval $(call BuildPackage,mango2-tools))
