# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

#RUST_MIN_VER="1.96.1"
inherit cargo flag-o-matic

DESCRIPTION="Spoken language identification from audio speech, as small 4MB model"
HOMEPAGE="https://github.com/dkaraush/tinylid"

TINYLID_COMMIT="64739ceb84a49d2b57bf2b017ac5a70cb6659a4f"
SRC_URI="https://github.com/dkaraush/tinylid/archive/${TINYLID_COMMIT}.tar.gz -> tinylid-${TINYLID_COMMIT}.tar.gz"

MY_P="${PN}-${TINYLID_COMMIT}"

SV="${PV//_p/.}"
SLOT="0/${SV}"

S="${WORKDIR}/${MY_P}"

LICENSE="GPL-3"
KEYWORDS="~amd64"

src_configure() {
	sed -i s/rlib/cdylib/g Cargo.toml
	local myfeatures=(
		c-api
	)
	cargo_src_configure --lib
}

src_compile() {
	local -Ix LDFLAGS
	append-ldflags -Wl,-soname,lib${PN}.so.${SV}
	cargo_src_compile
}

src_install() {
	newlib.so "$(cargo_target_dir)/lib${PN}.so" "lib${PN}.so.${SV}"
	dosym lib${PN}.so.${SV} /usr/$(get_libdir)/lib${PN}.so

	insinto /usr/include/${PN}
	doins "${S}/include/${PN}.h"
}
