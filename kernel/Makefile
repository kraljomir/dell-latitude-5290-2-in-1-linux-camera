obj-m += intel_skl_int3472_tps68470.o
intel_skl_int3472_tps68470-y := tps68470.o tps68470_board_data.o

KDIR ?= /lib/modules/$(shell uname -r)/build
PWD  := $(shell pwd)

MODULE := intel_skl_int3472_tps68470.ko
INSTDIR := /lib/modules/$(shell uname -r)/updates

all:
	$(MAKE) -C $(KDIR) M=$(PWD) modules

clean:
	$(MAKE) -C $(KDIR) M=$(PWD) clean

install: all
	install -d $(INSTDIR)
	install -m 644 $(MODULE) $(INSTDIR)/$(MODULE)
	@echo "installed $(MODULE) -> $(INSTDIR)/$(MODULE)"
	@echo "run 'sudo depmod -a' and reboot (or modprobe -r && modprobe)"

.PHONY: all clean install
