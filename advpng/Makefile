VERSION=2.6
ARCHIVE=build/advancecomp-$(VERSION).tar.gz
URL=https://codeload.github.com/amadvance/advancecomp/tar.gz/refs/tags/v$(VERSION)
SHA256=799397b10d087d0147d6af117a5a473120f1369f0a3a3d68bf953abc0b749b75
LIBDEFLATE_VERSION=1.27
LIBDEFLATE_ARCHIVE=build/libdeflate-$(LIBDEFLATE_VERSION).tar.gz
LIBDEFLATE_URL=https://codeload.github.com/ebiggers/libdeflate/tar.gz/refs/tags/v$(LIBDEFLATE_VERSION)
LIBDEFLATE_SHA256=ba2050017be82bac2b18b0bb0e27f1991fc2365cbe5ad5582e05371c617ab1cb

build: all

all: repng.cc

repng.cc: Makefile ../scripts/download-archive
	sh ../scripts/download-archive $(URL) $(SHA256) $(ARCHIVE)
	sh ../scripts/download-archive $(LIBDEFLATE_URL) $(LIBDEFLATE_SHA256) $(LIBDEFLATE_ARCHIVE)
	tar xf $(ARCHIVE) -C build
	cp -R build/advancecomp-$(VERSION)/7z build/advancecomp-$(VERSION)/lib build/advancecomp-$(VERSION)/zopfli .
	mkdir -p libdeflate
	tar xf $(LIBDEFLATE_ARCHIVE) --strip-components=1 -C libdeflate
	cp build/advancecomp-$(VERSION)/*.[ch] build/advancecomp-$(VERSION)/*.cc build/advancecomp-$(VERSION)/COPYING .
	touch $@

clean:
	rm -f repng.cc

install:

.PHONY: build all install clean
