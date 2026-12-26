# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.96.1"
inherit cargo flag-o-matic

DESCRIPTION="LaTeX math layout for Telegram Desktop in safe Rust"
HOMEPAGE="https://github.com/desktop-app/tmath"

TMATH_COMMIT="1c7ec8b30ab24338a54c33b2f4209bdc4760e578"
MY_P="${PN}-${TMATH_COMMIT}"

SRC_URI="https://github.com/desktop-app/${PN}/archive/${TMATH_COMMIT}.tar.gz -> ${PN}-${TMATH_COMMIT}.tar.gz"

# Make sure this number changes when any function signature changes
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
	doins -r "${S}/include/${PN}.h" "${S}/replay/"*
}
