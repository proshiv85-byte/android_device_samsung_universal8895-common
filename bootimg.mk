#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# S-Boot needs a Samsung DTBH dt.img appended to the v0 boot image, with its
# size in header offset 40. Build the plain boot.img with mkbootimg, then
# inject BOARD_PREBUILT_DTBH_IMAGE with tools/mkbootimg_dtbh.py.
#
# BOARD_COPY_BOOT_IMAGE_TO_TARGET_FILES puts this boot.img into the target
# files, so the OTA package (m bacon) carries it as-is instead of repacking.

MKBOOTIMG_DTBH := device/samsung/universal8895-common/tools/mkbootimg_dtbh.py

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(MKBOOTIMG_DTBH) $(INTERNAL_BOOTIMAGE_FILES) \
        $(INSTALLED_KERNEL_TARGET) $(BOARD_PREBUILT_DTBH_IMAGE)
	$(call pretty,"Target boot image: $@")
	$(hide) $(MKBOOTIMG) --kernel $(INSTALLED_KERNEL_TARGET) $(INTERNAL_BOOTIMAGE_ARGS) \
		$(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@.nodt
	$(hide) python3 $(MKBOOTIMG_DTBH) --boot $@.nodt --dt $(BOARD_PREBUILT_DTBH_IMAGE) \
		--max-size $(BOARD_BOOTIMAGE_PARTITION_SIZE) -o $@
	$(hide) rm -f $@.nodt

.PHONY: bootimage-nodeps
bootimage-nodeps: $(MKBOOTIMG) $(MKBOOTIMG_DTBH)
	@echo "make $@: ignoring dependencies"
	$(hide) $(MKBOOTIMG) --kernel $(INSTALLED_KERNEL_TARGET) $(INTERNAL_BOOTIMAGE_ARGS) \
		$(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $(INSTALLED_BOOTIMAGE_TARGET).nodt
	$(hide) python3 $(MKBOOTIMG_DTBH) --boot $(INSTALLED_BOOTIMAGE_TARGET).nodt --dt $(BOARD_PREBUILT_DTBH_IMAGE) \
		--max-size $(BOARD_BOOTIMAGE_PARTITION_SIZE) -o $(INSTALLED_BOOTIMAGE_TARGET)
	$(hide) rm -f $(INSTALLED_BOOTIMAGE_TARGET).nodt
