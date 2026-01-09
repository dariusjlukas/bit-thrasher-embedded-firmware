# BitThrasher - Makefile

# Project definitions
PROJECT		:= bitthrasher-firmware
BUILD_DIR	:= build
TARGET		:= $(BUILD_DIR)/$(PROJECT).elf
HEXFILE		:= $(BUILD_DIR)/$(PROJECT).hex

# Toolchain configuration
MCU			:= avr64du28
F_CPU		:= 24000000
AVRDUDE_MCU	:= 64du28

CC			:= avr-gcc
LD			:= avr-ld
OBJCOPY		:= avr-objcopy
SIZE		:= avr-size
AVRDUDE		:= avrdude

CLANG_FORMAT	?= clang-format
FMT_DIRS	:= src include hal tests
FMT_FILES	:= $(shell find $(FMT_DIRS) -type f \( -name '*.c' -o -name '*.h' \) )

UNITY_DIR	:= third_party/unity
UNITY_SRCS	:= $(wildcard $(UNITY_DIR)/src/*.c)
UNITY_OBJS	:= $(patsubst %.c,$(BUILD_DIR)/%.o,$(UNITY_SRCS))

SIMAVR_DIR	:= third_party/simavr
SIMAVR_BIN	:= $(SIMAVR_DIR)/simavr

# Compiler flags (shared between micro and tests)
CFLAGS_BASE		:= 	-mmcu=$(MCU) -DF_CPU=$(F_CPU)UL -Wall -Wextra \
				-ffunction-sections -fdata-sections -fno-common \
				-I./src -I./include -I./hal -I./third_party/tinyusb/src \
			 	-I./third_party/nanopb -I./generated-src/proto

# Compiler and linker flags for micro
MICRO_CFLAGS		:= $(CFLAGS_BASE)
MICRO_LDFLAGS		:= -mmcu=$(MCU) -Wl,--gc-sections

# Source files
SRC_C		= $(wildcard src/*.c)
SRC_C		+= $(wildcard hal/*.c)
SRC_C		+= $(shell find third_party/tinyusb/src -type f -name '*.c')
SRC_C		+= $(wildcard third_party/nanopb/*.c)
SRC_C		+= $(wildcard generated-src/*.c)
OBJ			= $(patsubst %.c,$(BUILD_DIR)/%.o,$(filter %.c,$(SRC_C)))

# Sources excluding application entry point (main.c)
FIRMWARE_SRCS	:= $(filter-out src/main.c,$(SRC_C))
FIRMWARE_OBJS	:= $(patsubst %.c,$(BUILD_DIR)/%.o,$(filter %.c,$(FIRMWARE_SRCS)))

# Test setup
TEST_SRCS	:= $(wildcard tests/*.c)
TEST_OBJS	:= $(patsubst %.c,$(BUILD_DIR)/%.o,$(TEST_SRCS))

# Test compiler and linker flags
TEST_CFLAGS	:= $(CFLAGS_BASE) -I$(UNITY_DIR)/src -Werror -O0 -g

GENERIC_LDSCRIPT	:= /usr/avr/lib/ldscripts/avrxmega2.x
TEST_LDSCRIPT	:= $(BUILD_DIR)/avr64du28_test.ld

# Default target
.PHONY: all clean flash format test

# Stamp file that indicates the submodules have been fetched
THIRD_PARTY_STAMP := .third_party

all: third_party proto $(TARGET) $(HEXFILE) size

# Generate the test ldscript wrapper
$(TEST_LDSCRIPT):
	@mkdir -p $(dir $@)
	@printf 'INCLUDE "%s"\n\nMEMORY {\n    flash (rx) : ORIGIN = 0x0000, LENGTH = 128K\n}\n' \
	"$(GENERIC_LDSCRIPT)" > $@

TEST_LDFLAGS	:= -Wl,-T$(TEST_LDSCRIPT)

.SECONDEXPANSION:
# Build ELF and HEX
$(TARGET): MICRO_CFLAGS += -O3
$(TARGET): $$(OBJ) | third_party
	@mkdir -p $(BUILD_DIR)
	$(CC) $(MICRO_LDFLAGS) -o $@ $^

$(HEXFILE): $(TARGET)
	$(OBJCOPY) -O ihex -R .eeprom $< $@

size: $(TARGET)
	@$(SIZE) -C --mcu=$(MCU) $<

# Object compilation
$(BUILD_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(MICRO_CFLAGS) -c $< -o $@

# Protobuf generation
PROTO_FILES		:= $(wildcard proto/*.proto)
PROTO_GEN_DIR	:= generated-src
PROTO_GENERATED := $(PROTO_FILES:proto/%.proto=$(PROTO_GEN_DIR)/proto/%.pb.c)
NANOPB_GEN	:= third_party/nanopb/generator/nanopb_generator.py

proto: $(PROTO_GEN_DIR) $(PROTO_GENERATED)

$(PROTO_GEN_DIR):
	mkdir -p $(PROTO_GEN_DIR)

$(PROTO_GEN_DIR)/proto/%.pb.c $(PROTO_GEN_DIR)/proto/%.pb.h: proto/%.proto
	python $(NANOPB_GEN) -D $(PROTO_GEN_DIR) $<

# Pull third-party libraries
third_party: $(THIRD_PARTY_STAMP)

$(THIRD_PARTY_STAMP):
	@echo "Fetching third-party submodules..."
	@git submodule update --init --recursive
	@touch $@

# Build simavr
$(SIMAVR_BIN): $(THIRD_PARTY_STAMP)
	@echo "Building simavr..."
	$(MAKE) -C $(SIMAVR_DIR) simavr
	@echo "simavr build at $(SIMAVR_BIN)"

# Run unit tests
test: $(TEST_OBJS) $(FIRMWARE_OBJS) $(UNITY_OBJS) $(SIMAVR_BIN) third_party proto $(TEST_LDSCRIPT)
	$(LD) -m avrxmega2 -T $(BUILD_DIR)/avr64du28_test.ld -o $@.elf $(TEST_OBJS) $(FIRMWARE_OBJS) $(UNITY_OBJS) -lgcc -lc -lm
	@echo "Running AVR unit tests in simavr..."
	@$(SIMAVR_BIN) -m $(MCU) -f $(F_CPU) $@.elf

# Test object compilation
$(BUILD_DIR)/tests/%.o: tests/%.c
	@mkdir -p $(dir $@)
	$(CC) $(TEST_CFLAGS) -c $< -o $@

# Flash via avrdude
flash: $(HEXFILE)
	$(AVRDUDE) -c atmelice_updi -p $(AVRDUDE_MCU) -U flash:w:$<:i

# Format
format:
	@echo "Running $(CLANG_FORMAT) on $(words $(FMT_FILES)) files..."
	@$(CLANG_FORMAT) -style=file -i $(FMT_FILES)

# Clean
clean:
	rm -rf $(BUILD_DIR) $(PROTO_GEN_DIR)
