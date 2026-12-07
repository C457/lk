ifneq ($(strip $(TARGET_LK_PROJECT)),)
ifneq ($(strip $(TARGET_NO_BOOTLOADER)),true)

lk_android_project := $(strip $(TARGET_LK_PROJECT))
lk_android_source := $(call my-dir)
lk_android_out := $(abspath $(PRODUCT_OUT)/obj/LK)
lk_android_rom := $(lk_android_out)/build-$(lk_android_project)/lk.rom

.PHONY: lk aboot lk-android-build
lk: $(PRODUCT_OUT)/lk.rom
aboot: $(PRODUCT_OUT)/bootloader
droidcore: $(PRODUCT_OUT)/lk.rom

$(PRODUCT_OUT)/lk.rom: lk-android-build
	$(hide) $(MAKE) -C "$(lk_android_source)" "$(lk_android_project)" BOOTLOADER_OUT="$(lk_android_out)"
	$(hide) mkdir -p "$(dir $@)"
	$(hide) cmp -s "$(lk_android_rom)" "$@" || cp -f "$(lk_android_rom)" "$@"

$(PRODUCT_OUT)/bootloader: $(PRODUCT_OUT)/lk.rom
	$(hide) cp -f "$<" "$@"

endif
endif
