# Prebuilt Rust host toolchain for ZWRT G7615AV5 builds.
#
# This file replaces feeds/packages/lang/rust/Makefile at build time.
#
# Reason: the pinned immortalwrt/packages snapshot (3f37537) ships rust 1.96.0
# with --set=llvm.download-ci-llvm=true. Rust-lang has removed the 1.96.0 CI
# LLVM artifacts, so the source build of rust/host dies with HTTP 404 from
# ci-artifacts.rust-lang.org. Upstream's workaround is to build LLVM from
# source (-ci-llvm=false), which takes hours on a 4-core runner.
#
# Instead install the official prebuilt rust 1.96.1 host toolchain plus the
# aarch64-unknown-linux-musl std (used by smartdns-ui / rust-bindgen) straight
# into $(STAGING_DIR)/host, with the same layout as the source-built package.

include $(TOPDIR)/rules.mk

PKG_NAME:=rust
PKG_VERSION:=1.96.1
PKG_RELEASE:=1
PKG_HOST_ONLY:=1

include $(INCLUDE_DIR)/host-build.mk
include $(INCLUDE_DIR)/package.mk

RUST_VER:=1.96.1
RUST_DIST_URL:=https://static.rust-lang.org/dist
RUST_HOST_TAR:=rust-$(RUST_VER)-x86_64-unknown-linux-gnu.tar.xz
RUST_STD_TAR:=rust-std-$(RUST_VER)-aarch64-unknown-linux-musl.tar.xz
RUST_SRC_TAR:=rust-src-$(RUST_VER).tar.xz

define Download/rust-host
  URL:=$(RUST_DIST_URL)/
  FILE:=$(RUST_HOST_TAR)
  HASH:=d29ccb1559a177c4e72291f6e5f629de7fe8885e7521ca47802627544b121e95
endef

define Download/rust-std
  URL:=$(RUST_DIST_URL)/
  FILE:=$(RUST_STD_TAR)
  HASH:=47de864655e5c7b0843787828b52d24fa0aedf253cfa7ce9b02e7c812b53bf83
endef

define Download/rust-src
  URL:=$(RUST_DIST_URL)/
  FILE:=$(RUST_SRC_TAR)
  HASH:=b343b6553bc772225f6a2b5be5055017f29794dcf4e08020366b27a0a40fc1c2
endef

define Package/rust
  SECTION:=lang
  CATEGORY:=Languages
  SUBMENU:=Rust
  TITLE:=Rust Programming Language Compiler
  URL:=https://www.rust-lang.org/
  DEPENDS:=@(aarch64||arm||i386||riscv64||x86_64)
endef

define Package/rust/description
Prebuilt Rust toolchain used only as a build-host dependency for ZWRT.
endef

define Host/Prepare
	$(eval $(call Download,rust-host))
	$(eval $(call Download,rust-std))
	$(eval $(call Download,rust-src))
endef

define Host/Compile
endef

define Host/Install
	rm -rf $(HOST_BUILD_DIR)/unpack
	mkdir -p $(HOST_BUILD_DIR)/unpack
	tar -C $(HOST_BUILD_DIR)/unpack -xf $(DL_DIR)/$(RUST_HOST_TAR)
	tar -C $(HOST_BUILD_DIR)/unpack -xf $(DL_DIR)/$(RUST_STD_TAR)
	tar -C $(HOST_BUILD_DIR)/unpack -xf $(DL_DIR)/$(RUST_SRC_TAR)
	bash $(HOST_BUILD_DIR)/unpack/rust-$(RUST_VER)-x86_64-unknown-linux-gnu/install.sh --prefix=$(STAGING_DIR)/host --disable-ldconfig
	bash $(HOST_BUILD_DIR)/unpack/rust-std-$(RUST_VER)-aarch64-unknown-linux-musl/install.sh --prefix=$(STAGING_DIR)/host --disable-ldconfig
	bash $(HOST_BUILD_DIR)/unpack/rust-src-$(RUST_VER)/install.sh --prefix=$(STAGING_DIR)/host --disable-ldconfig
endef

define Host/Uninstall
endef

$(eval $(call HostBuild))
$(eval $(call BuildPackage,rust))
