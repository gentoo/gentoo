# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.96.1"
inherit cargo flag-o-matic #edo

DESCRIPTION="The Markdown parser of cmark-gfm in safe Rust, for Telegram Desktop"
HOMEPAGE="https://github.com/desktop-app/tmarkdown"

MD_COMMIT="dd7cf4866be733acc1e22becc257143f4720c198"
MY_P="${PN}-${MD_COMMIT}"

SRC_URI="https://github.com/desktop-app/tmarkdown/archive/${MD_COMMIT}.tar.gz -> ${MY_P}.tar.gz"

SV="${PV//_p/.}"
SLOT="0/${SV}"

S="${WORKDIR}/${MY_P}"

LICENSE="MIT"
KEYWORDS="~amd64"

src_configure() {
	sed -i s/staticlib/cdylib/g ffi/Cargo.toml
	cargo_src_configure --no-default-features --lib
}

src_compile() {
	local -Ix LDFLAGS
	append-ldflags -Wl,-soname,lib${PN}_c.so.${SV}
	cargo_src_compile
}

src_install() {
	newlib.so "$(cargo_target_dir)/lib${PN}_c.so" "lib${PN}_c.so.${SV}"
	dosym lib${PN}_c.so.${SV} /usr/$(get_libdir)/lib${PN}_c.so

	insinto /usr/include/${PN}
	doins "${S}/include/${PN}.h"
}
