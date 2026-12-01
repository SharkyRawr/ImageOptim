LIBPNG_SYS_VERSION=1.1.11
LIBPNG_SYS_SHA256=2e8d56e0541e2b1d73868e7b877624e1f9ce8787a91acdb867c30c579349d38b
LIBPNG_SYS_WORKDIR?=build
empty:=
space:=$(empty) $(empty)
LIBPNG_SYS_MANIFEST=$(subst $(space),\ ,$(LIBPNG_SYS_WORKDIR)/libpng-sys/Cargo.toml)

build: all

all: src/Cargo.toml

src/Cargo.toml: ../.gitmodules
	../scripts/fetch-submodule src && touch src/Cargo.toml

src/lib/Cargo.toml: ../.gitmodules src/Cargo.toml
	cd src && ../../scripts/fetch-submodule lib && touch lib/Cargo.toml

libpng-sys: $(LIBPNG_SYS_MANIFEST)

# Keep the crate's bindings and compile the same libpng release as the other PNG tools.
$(LIBPNG_SYS_MANIFEST): Makefile ../libpng/Makefile ../scripts/download-archive
	sh ../scripts/download-archive https://static.crates.io/crates/libpng-sys/libpng-sys-$(LIBPNG_SYS_VERSION).crate $(LIBPNG_SYS_SHA256) "$(LIBPNG_SYS_WORKDIR)/libpng-sys.crate"
	$(MAKE) -C ../libpng archive ARCHIVE="$$(cd "$(LIBPNG_SYS_WORKDIR)" && pwd -P)/libpng.tar.gz"
	mkdir -p "$(LIBPNG_SYS_WORKDIR)/libpng-sys/vendor"
	tar xf "$(LIBPNG_SYS_WORKDIR)/libpng-sys.crate" --strip-components=1 --exclude '*/vendor' -C "$(LIBPNG_SYS_WORKDIR)/libpng-sys"
	tar xf "$(LIBPNG_SYS_WORKDIR)/libpng.tar.gz" --strip-components=1 -C "$(LIBPNG_SYS_WORKDIR)/libpng-sys/vendor"
	touch "$@"

.PHONY: build all libpng-sys install clean
