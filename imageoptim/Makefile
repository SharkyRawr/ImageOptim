HELPINDEXES=$(addsuffix Help.helpindex, $(wildcard *.lproj/Help/))
SUBMODULES=../Sparkle/Sparkle ../svgcleaner/src

build: all

all: $(SUBMODULES) pngout helpindexes

$(SUBMODULES): ../.gitmodules
	../scripts/fetch-submodule $(shell dirname $@) && touch $@

pngout: Makefile ../scripts/download-archive
	sh ../scripts/download-archive https://www.jonof.id.au/files/kenutils/pngout-20230322-mac.zip 2e3eb79345206040ae3a0d0d0ecfe9ad01d92fe5002b8a1676a65632a56840e1 build/pngout-20230322-mac.zip
	unzip -p build/pngout-20230322-mac.zip pngout-20230322-mac/pngout > build/pngout
	chmod a+rx build/pngout
	codesign -s - build/pngout --force
	mv -f build/pngout pngout

clean:
	-rm -rf pngout pngout-20230322-mac.zip

install:

helpindexes:: $(HELPINDEXES)

%/Help.helpindex: %/index.html %/prefs.html
	./makehelp.sh $(patsubst %.lproj/Help/Help.helpindex,%,$@)

.PHONY: build all install clean
