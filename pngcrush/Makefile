VERSION=1.8.13
ARCHIVE=build/pngcrush-$(VERSION).tar.xz
URL=https://deb.debian.org/debian/pool/main/p/pngcrush/pngcrush_$(VERSION).orig.tar.xz
SHA256=3b4eac8c5c69fe0894ad63534acedf6375b420f7038f7fc003346dd352618350

build: all

all: pngcrush.c

pngcrush.c: Makefile pngcrush.patch ../scripts/download-archive
	sh ../scripts/download-archive $(URL) $(SHA256) $(ARCHIVE)
	tar xf $(ARCHIVE) -C build
	patch -d build/pngcrush-$(VERSION)-nolib -p1 < pngcrush.patch
	cp build/pngcrush-$(VERSION)-nolib/cexcept.h build/pngcrush-$(VERSION)-nolib/LICENSE .
	cp build/pngcrush-$(VERSION)-nolib/pngcrush.c $@
	touch $@

clean:
	rm -f pngcrush.c

install:

.PHONY: all build clean
