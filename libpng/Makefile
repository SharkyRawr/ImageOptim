VERSION=1.6.59
ARCHIVE=build/libpng-$(VERSION).tar.gz
URL=https://codeload.github.com/pnggroup/libpng/tar.gz/refs/tags/v$(VERSION)
SHA256=2540302a1844ad2b2b501977abecfa850f265f97b78f065a712ab4074a89f5b5

build: all

all: png.h

png.h: Makefile ../scripts/download-archive
	$(MAKE) archive
	tar xf $(ARCHIVE) -C build
	cp build/libpng-$(VERSION)/png*.[ch] build/libpng-$(VERSION)/LICENSE .
	cp build/libpng-$(VERSION)/scripts/pnglibconf.h.prebuilt pnglibconf.h
	mkdir -p arm
	cp build/libpng-$(VERSION)/arm/*.c arm/
	touch $@

archive:
	sh ../scripts/download-archive $(URL) $(SHA256) "$(ARCHIVE)"

clean:
	rm -f png.h

install:

.PHONY: build all archive install clean
