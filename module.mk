MODULE := $(notdir $(CURDIR))
ROOT := $(abspath ..)
OUT := $(ROOT)/build
FLAGS = -D_GNU_SOURCE -std=gnu11 -Wall -Wextra -O2 -I../libmysyslog
.PHONY: all clean deb
ifneq ($(filter libmysyslog-client libmysyslog-daemon,$(MODULE)),)
TARGET := $(OUT)/$(patsubst lib%,%,$(MODULE))
FLAGS += -L$(OUT) -lmysyslog
$(OUT)/libmysyslog.so: FORCE
	$(MAKE) -C ../libmysyslog all
.PHONY: FORCE
$(TARGET): $(OUT)/libmysyslog.so
else
TARGET := $(OUT)/$(MODULE).so
FLAGS += -shared -fPIC -ldl
endif
.DEFAULT_GOAL := all
all: $(TARGET)
$(TARGET): main.c ../libmysyslog/*.h ../module.mk
	mkdir -p $(OUT)
	$(CC) $(CFLAGS) main.c $(FLAGS) $(LDFLAGS) -o $@
clean:
	rm -f $(TARGET) $(ROOT)/packages/$(MODULE)_*.deb
deb: all
	cd .. && bash package.sh $(MODULE)
