
# zlib is not built here! It's included as part of libpng instead.

VERSION=1.4
ARCHIVE=build/zlib-$(VERSION).tar.gz
URL=https://github.com/madler/zlib/releases/download/v$(VERSION)/zlib-$(VERSION).tar.gz
SHA256=02dd159783677a749c04adbdd02b55b8a2bcc7e054f51b76b549199a916ad584

build: all

all: zlib.h

zlib.h: Makefile ../scripts/download-archive
	sh ../scripts/download-archive $(URL) $(SHA256) $(ARCHIVE)
	tar xf $(ARCHIVE) -C build
	cp build/zlib-$(VERSION)/*.[ch] .
	touch $@

clean:

install:

.PHONY: build all install clean
