include config.mk

# Resolve paths at the repository root before entering hw/.
BUILD_ROOT ?= $(CURDIR)/build
BUILD := $(abspath $(BUILD_ROOT))
SHELL_ROOT ?= $(CURDIR)/hw/implementation_A0/top_static

.PHONY: all hw sw verify clean list_accelerators
all: hw sw
hw:
	$(MAKE) -C hw FREQ="$(FREQ)" ACCEL="$(ACCEL)" JOBS="$(JOBS)" VIVADO="$(VIVADO)" BUILD_ROOT="$(BUILD)" SHELL_ROOT="$(abspath $(SHELL_ROOT))" RM_EXTRA_DEPS="$(abspath $(RM_EXTRA_DEPS))"
list_accelerators:
	@$(MAKE) --no-print-directory -C hw list_accelerators
sw:
	$(MAKE) -C sw ACCEL="$(ACCEL)"
verify:
	$(MAKE) -C hw verify FREQ="$(FREQ)" ACCEL="$(ACCEL)" VIVADO="$(VIVADO)" BUILD_ROOT="$(BUILD)" A0_REFERENCE="$(if $(A0_REFERENCE),$(abspath $(A0_REFERENCE)))"
clean:
	$(MAKE) -C hw clean FREQ="$(FREQ)" ACCEL="$(ACCEL)" BUILD_ROOT="$(BUILD)"
	$(MAKE) -C sw clean_app ACCEL="$(ACCEL)"
