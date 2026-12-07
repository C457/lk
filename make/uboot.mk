ifeq ($(origin UBOOT_ROM),undefined)

ifeq ($(INCLUDE_LCD_HDMI_1920x720_12_3),true)
UBOOT_LCD := 1920x720
else
UBOOT_LCD := 1280x720
endif

UBOOT_BUILD_DIR := $(BUILDDIR)/u-boot-$(UBOOT_LCD)
UBOOT_ROM := $(UBOOT_BUILD_DIR)/u-boot_$(UBOOT_LCD).rom
UBOOT_DEFCONFIG := tcc897x-lcn_defconfig

# Relative LK toolchain paths must still resolve inside the U-Boot submake.
UBOOT_CROSS_COMPILE = $(if $(findstring /,$(TOOLCHAIN_PREFIX)),$(abspath $(TOOLCHAIN_PREFIX)),$(TOOLCHAIN_PREFIX))
# U-Boot regenerates its timestamp header on every invocation.
UBOOT_SOURCE_DATE_EPOCH = $(or $(SOURCE_DATE_EPOCH),$(shell git -C u-boot log -1 --format=%ct -- . 2>/dev/null || stat -c %Y u-boot/Makefile))
UBOOT_MAKE = $(MAKE) -C u-boot O="$(abspath $(UBOOT_BUILD_DIR))" ARCH=arm \
	CROSS_COMPILE="$(UBOOT_CROSS_COMPILE)" INCLUDE_LCD_HDMI_1920x720_12_3="$(INCLUDE_LCD_HDMI_1920x720_12_3)" \
	SOURCE_DATE_EPOCH="$(UBOOT_SOURCE_DATE_EPOCH)"

$(UBOOT_BUILD_DIR)/.config: u-boot/configs/$(UBOOT_DEFCONFIG) make/uboot.mk
	+$(UBOOT_MAKE) $(UBOOT_DEFCONFIG)
ifneq ($(UBOOT_LCD),1920x720)
	sed -i 's/^CONFIG_USE_LCD_1920x720=y$$/# CONFIG_USE_LCD_1920x720 is not set/' "$@"
	+$(UBOOT_MAKE) olddefconfig
endif

# Let U-Boot track its own source dependencies.
.PHONY: uboot-force
$(UBOOT_BUILD_DIR)/u-boot.bin: $(UBOOT_BUILD_DIR)/.config uboot-force
	+$(UBOOT_MAKE) u-boot.bin

$(UBOOT_ROM): $(UBOOT_BUILD_DIR)/u-boot.bin $(BUILDDIR)/tcc_crc
	@echo generating $@
	$(NOECHO)set -e; \
	trap 'rm -f "$@.padded" "$@.tmp"' EXIT; \
	cat "$<" > "$@.padded"; \
	dd if=/dev/zero bs=128k count=1 status=none >> "$@.padded"; \
	"$(BUILDDIR)/tcc_crc" -v __BL -o "$@.tmp" "$@.padded"; \
	cmp -s "$@.tmp" "$@" || mv -f "$@.tmp" "$@"

endif
