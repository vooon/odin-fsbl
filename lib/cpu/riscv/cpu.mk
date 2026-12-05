# The vendor compiler takes "xthead" for all T-Head extensions and "v" for
# its 0.7 vector; a mainline compiler names the extensions one by one.
ifeq ($(shell $(CC) -march=rv64imafdcvxthead -E -x c /dev/null > /dev/null 2>&1 && echo y),y)
RISCV_MARCH := rv64imafdcvxthead
else
RISCV_MARCH := rv64imafdc_zicsr_zifencei_xtheadcmo_xtheadsync
endif

#include lib/cpu/${BOOT_CPU}/cpu-ops.mk

ASFLAGS +=\
	$(CPPFLAGS) \
	-DRISCV \
	-D__ASSEMBLY__ \
	-march=$(RISCV_MARCH) -mstrict-align \
	-mcmodel=medany \
	-mabi=lp64d \
	-ffreestanding  \
	-Wa,--fatal-warnings

TF_CFLAGS += \
	$(CPPFLAGS) \
	-DRISCV \
	-march=$(RISCV_MARCH) \
	-mcmodel=medany \
	-mabi=lp64d \
	-ffreestanding -fno-builtin -Wall -std=gnu99 \
	-Os -ffunction-sections -fdata-sections \
	-fno-delete-null-pointer-checks

TF_LDFLAGS += \
	--fatal-warnings -Os \
	--gc-sections \
	${TF_LDFLAGS_aarch64}

CPU_INCLUDES := \
	-Iinclude/cpu/${BOOT_CPU} \

CPU_SOURCES := \
	lib/cpu/${BOOT_CPU}/cpu_helper.c \
	lib/cpu/${BOOT_CPU}/misc_helpers.c \
	lib/cpu/${BOOT_CPU}/cache.c \
	lib/cpu/${BOOT_CPU}/delay_timer.c \
	lib/cpu/${BOOT_CPU}/bl2_helper.c \
	plat/${CHIP_ARCH}/uart/uart_dw.c


BL1_CPU_SOURCES := \
	lib/cpu/${BOOT_CPU}/bl1_entrypoint.S \
#	lib/cpu/${BOOT_CPU}/bl1_exceptions.S

BL2_CPU_SOURCES := \
	lib/cpu/${BOOT_CPU}/bl2_entrypoint.S \
#	lib/cpu/${BOOT_CPU}/bl2_exceptions.S

# binutils 2.39 and later warn about a load segment that is writable and
# executable, which this loader's single-segment layout always is.
ifeq ($(shell $(LD) --help 2>/dev/null | grep -q -- --no-warn-rwx-segments && echo y),y)
TF_LDFLAGS += --no-warn-rwx-segments
endif
