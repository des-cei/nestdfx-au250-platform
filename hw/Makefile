include ../config.mk

# A hardware accelerator is any folder with a project-generation Tcl script.
ACCELS := $(patsubst accelerators/%/project_gen_reconfig.tcl,%,$(wildcard accelerators/*/project_gen_reconfig.tcl))
ifneq ($(MAKECMDGOALS),list_accelerators)
ifneq ($(words $(ACCEL)),1)
$(error Select one ACCEL. Available hardware accelerators: $(ACCELS))
endif
ifeq ($(filter $(ACCELS),$(ACCEL)),)
$(error Unknown hardware accelerator '$(ACCEL)'. Available: $(ACCELS))
endif
endif

# Vivado stages keep their relative paths inside a build directory per RM and clock.
BUILD_ROOT ?= ../build
OUT := $(abspath $(BUILD_ROOT))/$(FREQ)mhz/$(ACCEL)
VIVADO_BATCH = $(VIVADO) -mode batch -nojournal -source
SCRIPTS := $(CURDIR)/scripts
ACCEL_DIR := $(CURDIR)/accelerators/$(ACCEL)
GEN_TCL := $(ACCEL_DIR)/project_gen_reconfig.tcl
# Reuse the locked parent configuration for the selected clock.
SHELL_ROOT ?= implementation_A0/top_static
SEED := $(abspath $(SHELL_ROOT))/$(FREQ)mhz/top_A0_locked.dcp

PROJECT := $(OUT)/dfx_prj/reconfig_prj/reconfig.xpr
RM := $(OUT)/synthesis/reconfig.dcp
A1 := $(OUT)/implementation_A1/A1/top_A1_locked.dcp
BIT := $(OUT)/bitstreams/A1_level1/top_A1_reconfig.bit
BIN := $(OUT)/bin/top_A1_reconfig.bin
SEED_ID := $(OUT)/implementation_A1/static_seed.txt

# Track local source files and packaged IP, including the set of input files.
# Keep generated Vivado/HLS build trees outside the accelerator source directory.
RM_INPUTS := $(sort $(shell find "$(ACCEL_DIR)" -type f ! -name '*.jou' ! -name '*.log' 2>/dev/null) $(RM_EXTRA_DEPS))
RM_INPUT_LIST := $(OUT)/dfx_prj/inputs.txt

.PHONY: all generate_bit implementation_A1 out_of_context_syn vivado_dfx_proj verify clean list_accelerators FORCE
.DELETE_ON_ERROR:
all: generate_bit
generate_bit: $(BIT) $(BIN)
implementation_A1: $(A1)
out_of_context_syn: $(RM)
vivado_dfx_proj: $(PROJECT)
list_accelerators:
	@printf '%s\n' $(ACCELS)

# Update the list only on a change, so adding/removing an input invalidates the XPR.
FORCE:
$(RM_INPUT_LIST): FORCE
	@mkdir -p "$(@D)"
	@printf '%s\n' $(RM_INPUTS) > "$@.tmp"
	@cmp -s "$@.tmp" "$@" && rm -f "$@.tmp" || mv -f "$@.tmp" "$@"

$(PROJECT): Makefile $(GEN_TCL) source/hdl/reconfig_base_inst.vhd $(RM_INPUT_LIST) $(RM_INPUTS)
	mkdir -p "$(OUT)/dfx_prj"
	cd "$(OUT)/dfx_prj" && $(VIVADO_BATCH) "$(GEN_TCL)" -tclargs $(FREQ)
	test -f "$@"

$(RM): $(PROJECT) $(SCRIPTS)/syn_reconfig.tcl
	mkdir -p "$(OUT)/synthesis"
	cd "$(OUT)/synthesis" && $(VIVADO_BATCH) "$(SCRIPTS)/syn_reconfig.tcl" -tclargs $(JOBS)
	test -f "$@"

# Make timestamps alone miss a switch to an older DCP at the same frequency.
# Record both the installed path and the actual checkpoint contents.
$(SEED_ID): FORCE
	@test -r "$(SEED)" || { echo "Missing locked shell: $(SEED)" >&2; echo "Check the shell files under hw/implementation_A0/top_static or set SHELL_ROOT." >&2; exit 1; }
	@mkdir -p "$(@D)"
	@sha256sum -- "$(SEED)" > "$@.tmp"
	@cmp -s "$@.tmp" "$@" && rm -f "$@.tmp" || mv -f "$@.tmp" "$@"

$(A1): $(RM) $(SEED_ID) $(SCRIPTS)/implement_A1_level1.tcl
	mkdir -p "$(OUT)/implementation_A1"
	cd "$(OUT)/implementation_A1" && $(VIVADO_BATCH) "$(SCRIPTS)/implement_A1_level1.tcl" -tclargs "$(SEED)"
	test -f "$@"

# One invocation writes both the partial BIT and the HBICAP loader BIN.
$(BIT) $(BIN) &: $(A1) $(SCRIPTS)/generate_all_bitstreams.tcl
	mkdir -p "$(OUT)/bitstreams"
	cd "$(OUT)/bitstreams" && $(VIVADO_BATCH) "$(SCRIPTS)/generate_all_bitstreams.tcl"
	test -s "$(BIT)" && test -s "$(BIN)"

verify:
	test -f "$(A1)"
	mkdir -p "$(OUT)/reports"
	cd "$(OUT)/reports" && $(VIVADO_BATCH) "$(CURDIR)/../tools/verify.tcl" -tclargs $(FREQ) "$(A1)" "$(A0_REFERENCE)"

clean:
	rm -rf "$(OUT)"
