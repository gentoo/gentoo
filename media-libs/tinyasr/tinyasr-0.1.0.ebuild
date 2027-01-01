# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="tinyasr@0.1.0"

RUST_MIN_VER="1.96.1"
inherit cargo flag-o-matic

DESCRIPTION="Lightweight speech recognition library and collection of quantized INT4 models"
HOMEPAGE="https://github.com/dkaraush/tinyasr"

SRC_URI="${CARGO_CRATE_URIS}"

SV="${PV}"
SLOT="0/${SV}"

LICENSE="GPL-3"
KEYWORDS="~amd64"

src_prepare() {
	mv -r "${ECARGO_HOME}/${P}" "${WORKDIR}/"
	default
}

src_configure() {
	sed -i "s/staticlib/cdylib/g" Cargo.toml
	local myfeatures=(
		c-api
	)
	cargo_src_configure --lib
}

src_compile() {
	local -Ix LDFLAGS
	append-ldflags "-Wl,-soname,lib${PN}.so.${SV}"
	cargo_src_compile
}

src_install() {
	newlib.so "$(cargo_target_dir)/lib${PN}.so" "lib${PN}.so.${SV}"
	dosym "lib${PN}.so.${SV}" /usr/$(get_libdir)/lib${PN}.so

	insinto "/usr/include/${PN}"
	doins "${S}/include/${PN}.h"
	doins "${S}/include/tinylid.h"
}
