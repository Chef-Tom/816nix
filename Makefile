# 816NIX Makefile
# Build system for the 816NIX operating system

# Toolchain
AS = ca65
LD = ld65
OBJCOPY = objcopy

# Directories
SRC_DIR = software/boot-rom
INC_DIR = include
BUILD_DIR = build
DIST_DIR = dist

# Target CPU
CPU = 65816

# Flags
ASFLAGS = --cpu $(CPU) -I $(INC_DIR) -g -l $(BUILD_DIR)/$*.lst
LDFLAGS = -C boot-rom.cfg -m $(BUILD_DIR)/boot-rom.map

# Source files
PRIM_SOURCES = $(SRC_DIR)/primitives/console.s \
               $(SRC_DIR)/primitives/lcd.s \
               $(SRC_DIR)/primitives/ide.s \
               $(SRC_DIR)/primitives/memory.s \
               $(SRC_DIR)/primitives/utils.s

MON_SOURCES = $(SRC_DIR)/monitor/monitor.s

BOOT_SOURCES = $(SRC_DIR)/boot.s \
               $(SRC_DIR)/post.s \
               $(SRC_DIR)/init.s

VECT_SOURCES = $(SRC_DIR)/vectors.s

ALL_SOURCES = $(PRIM_SOURCES) $(MON_SOURCES) $(BOOT_SOURCES) $(VECT_SOURCES)

# Object files
OBJECTS = $(patsubst $(SRC_DIR)/%.s,$(BUILD_DIR)/%.o,$(ALL_SOURCES))

# Output files
ROM_FILE = $(DIST_DIR)/boot-rom.bin
ROM_HEX = $(DIST_DIR)/boot-rom.hex

# Phony targets
.PHONY: all clean dirs help

# Default target
all: dirs $(ROM_FILE) $(ROM_HEX)
	@echo "Build complete!"
	@echo "ROM binary: $(ROM_FILE)"
	@echo "ROM hex: $(ROM_HEX)"
	@ls -lh $(ROM_FILE)

# Create directories
dirs:
	@mkdir -p $(BUILD_DIR)/primitives
	@mkdir -p $(BUILD_DIR)/monitor
	@mkdir -p $(DIST_DIR)

# Link all objects into ROM image
$(ROM_FILE): $(OBJECTS) boot-rom.cfg
	@echo "Linking $@..."
	$(LD) $(LDFLAGS) -o $@ $(OBJECTS)
	@echo "ROM size: $$(stat -f%z $@ 2>/dev/null || stat -c%s $@) bytes (should be 32768)"

# Generate Intel HEX format (for EEPROM programmers)
$(ROM_HEX): $(ROM_FILE)
	@echo "Generating HEX file..."
	@if command -v srec_cat >/dev/null 2>&1; then \
		srec_cat $< -binary -offset 0xC000 -o $@ -intel; \
	else \
		echo "Warning: srec_cat not found, skipping HEX generation"; \
		echo "Install srecord package to generate HEX files"; \
	fi

# Assemble source files
$(BUILD_DIR)/%.o: $(SRC_DIR)/%.s
	@echo "Assembling $<..."
	@mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) -o $@ $<

# Dependencies on include files
$(OBJECTS): $(INC_DIR)/hardware.inc $(INC_DIR)/macros.inc

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	rm -rf $(BUILD_DIR) $(DIST_DIR)
	@echo "Clean complete!"

# Display ROM information
info: $(ROM_FILE)
	@echo "=== ROM Information ==="
	@echo "File: $(ROM_FILE)"
	@echo "Size: $$(stat -f%z $(ROM_FILE) 2>/dev/null || stat -c%s $(ROM_FILE)) bytes"
	@echo ""
	@echo "=== Memory Map ==="
	@cat $(BUILD_DIR)/boot-rom.map
	@echo ""
	@echo "=== Symbol Table ==="
	@grep -A 1000 "^Exports list:" $(BUILD_DIR)/boot-rom.map || true

# Disassemble ROM
disasm: $(ROM_FILE)
	@echo "Disassembling ROM..."
	@if command -v da65 >/dev/null 2>&1; then \
		da65 --cpu 65816 --start-addr 0xC000 $(ROM_FILE) > $(DIST_DIR)/boot-rom.dis; \
		echo "Disassembly saved to $(DIST_DIR)/boot-rom.dis"; \
	else \
		echo "Error: da65 not found. Install cc65 package."; \
	fi

# Create EEPROM programmer script (for minipro)
program: $(ROM_FILE)
	@echo "Programming EEPROM with minipro..."
	@if command -v minipro >/dev/null 2>&1; then \
		minipro -p "AT28C256" -w $(ROM_FILE); \
	else \
		echo "Error: minipro not found. Install minipro package."; \
		echo "Or use: minipro -p AT28C256 -w $(ROM_FILE)"; \
	fi

# Verify EEPROM
verify: $(ROM_FILE)
	@echo "Verifying EEPROM..."
	@if command -v minipro >/dev/null 2>&1; then \
		minipro -p "AT28C256" -y $(ROM_FILE); \
	else \
		echo "Error: minipro not found."; \
	fi

# Help
help:
	@echo "816NIX Build System"
	@echo ""
	@echo "Targets:"
	@echo "  all      - Build the boot ROM (default)"
	@echo "  clean    - Remove build artifacts"
	@echo "  info     - Display ROM information and memory map"
	@echo "  disasm   - Disassemble the ROM"
	@echo "  program  - Program ROM to EEPROM (requires minipro)"
	@echo "  verify   - Verify EEPROM contents"
	@echo "  help     - Display this help message"
	@echo ""
	@echo "Files:"
	@echo "  Source:  $(SRC_DIR)/"
	@echo "  Include: $(INC_DIR)/"
	@echo "  Build:   $(BUILD_DIR)/"
	@echo "  Output:  $(DIST_DIR)/"
