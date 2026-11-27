# A1 clock in MHz, accelerator directory, IP synthesis jobs and Vivado executable.
FREQ ?= 200
ACCEL ?= timer_bram
JOBS ?= 2
VIVADO ?= vivado

ifeq ($(filter 100 200 250,$(FREQ)),)
$(error FREQ must be 100, 200 or 250)
endif
ifneq ($(words $(FREQ)),1)
$(error Select one FREQ)
endif
