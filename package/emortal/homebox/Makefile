
# SPDX-License-Identifier: GPL-2.0-only
#
# Copyright (C) 2026 Li-tian-suo
#
# homebox: family network & LLM speedtest toolbox (XGHeaven/homebox)
# Ships a prebuilt aarch64 static (GNU static-pie) release binary + web UI,
# a procd init script and uci defaults. No compile needed at firmware build.
#
# Binary build (done once, on WSL):
#   rustup target add aarch64-unknown-linux-gnu
#   CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc \
#   RUSTFLAGS="-C target-feature=+crt-static" \
#   HOMEBOX_ENV=production cargo build --locked --release --target aarch64-unknown-linux-gnu
# Source: XGHeaven/homebox @ b7bdbde80fad91521eee6afba4c5531df83525ba (master)

include $(TOPDIR)/rules.mk

PKG_NAME:=homebox
PKG_VERSION:=0.2.0
PKG_RELEASE:=1
PKG_MAINTAINER:=Li-tian-suo
PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE

# Prebuilt aarch64-musl binary, no source download / no compile.
PKG_BUILD_DEPENDS:=

include $(INCLUDE_DIR)/package.mk

define Package/homebox
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Homebox network & LLM speedtest server
  URL:=https://github.com/XGHeaven/homebox
  DEPENDS:=@(aarch64) +ca-bundle
endef

define Package/homebox/description
  Homebox is a self-hosted network speedtest and LLM streaming
  benchmark toolbox with a web UI (port 3300). The aarch64 (musl)
  release binary is prebuilt from source commit b7bdbde of
  XGHeaven/homebox and embedded with the frontend assets.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	$(CP) ./files-binary/homebox-aarch64 $(PKG_BUILD_DIR)/homebox
	chmod 0755 $(PKG_BUILD_DIR)/homebox
endef

define Build/Compile
	# nothing to compile: prebuilt binary
endef

define Package/homebox/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/homebox $(1)/usr/bin/homebox
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/homebox.init $(1)/etc/init.d/homebox
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_DATA) ./files/homebox.config $(1)/etc/config/homebox
	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_DATA) ./files/uci-defaults-homebox $(1)/etc/uci-defaults/99-homebox
endef

define Package/homebox/postinst
#!/bin/sh
[ -n "$$IPKG_INSTROOT" ] || {
	/etc/init.d/homebox enable
	/etc/init.d/homebox start
}
endef

$(eval $(call BuildPackage,homebox))
