SDK := macosx
BUILD_DIR := build
METAL := xcrun -sdk $(SDK) metal
METALLIB := xcrun -sdk $(SDK) metallib
RIBBONS_AIR_FILE := $(BUILD_DIR)/FlowingRibbons.air
RIBBONS_METALLIB_FILE := $(BUILD_DIR)/FlowingRibbons.metallib

.PHONY: all ribbons run-ribbons clean

all: $(METALLIB_FILE)

$(BUILD_DIR):
	mkdir -p "$@"

$(METALLIB_FILE): $(AIR_FILE)
	$(METALLIB) --cikernel "$<" -o "$@"

ribbons: $(RIBBONS_METALLIB_FILE)

$(RIBBONS_AIR_FILE): FlowingRibbons.metal | $(BUILD_DIR)
	$(METAL) -fcikernel -c "$<" -o "$@"

$(RIBBONS_METALLIB_FILE): $(RIBBONS_AIR_FILE)
	$(METALLIB) --cikernel "$<" -o "$@"

run-ribbons: $(RIBBONS_METALLIB_FILE)
	cp "$(RIBBONS_METALLIB_FILE)" "$(HOME)/Desktop/FlowingRibbons.metallib"
	osascript coreimage_flowing_ribbons.applescript

clean:
	rm -f "$(RIBBONS_AIR_FILE)" "$(RIBBONS_METALLIB_FILE)"
	rm -f "$(HOME)/Desktop/FlowingRibbons.metallib"
