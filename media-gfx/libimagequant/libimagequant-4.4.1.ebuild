# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	arrayvec@0.7.9
	bitflags@2.13.2
	bytemuck@1.25.2
	cc@1.14.0
	cfg-if@1.0.5
	crc32fast@1.5.6
	crossbeam-deque@0.8.8
	crossbeam-epoch@0.9.21
	crossbeam-utils@0.8.23
	either@1.19.0
	find-msvc-tools@0.1.18
	flate2@1.1.11
	libc@0.2.191
	lodepng@3.12.2
	once_cell@1.21.4
	rayon-core@1.13.0
	rayon@1.12.0
	rgb@0.8.53
	shlex@2.0.1
	thread_local@1.1.10
	zlib-rs@0.6.10
"

inherit cargo rust-toolchain

DESCRIPTION="Palette quantization library that powers pngquant and other PNG optimizers"
HOMEPAGE="https://pngquant.org/lib/"
SRC_URI="https://github.com/ImageOptim/${PN}/archive/${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}"
S="${WORKDIR}"/${P}/imagequant-sys

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+=" MIT ZLIB"
SLOT="0/0"
KEYWORDS="~amd64 ~arm ~arm64 ~loong ~ppc ~ppc64 ~s390 ~sparc"

BDEPEND="
	>=dev-util/cargo-c-0.9.14
"

QA_FLAGS_IGNORED="usr/lib.*/libimagequant.so.*"

src_compile() {
	local cargoargs=(
		--library-type=cdylib
		--prefix=/usr
		--libdir="/usr/$(get_libdir)"
		--target="$(rust_abi)"
		$(usev !debug '--release')
	)

	cargo_env cargo cbuild "${cargoargs[@]}" || die "cargo cbuild failed"
}

src_install() {
	local cargoargs=(
		--library-type=cdylib
		--prefix=/usr
		--libdir="/usr/$(get_libdir)"
		--destdir="${ED}"
		--target="$(rust_abi)"
		$(usex debug '--debug' '--release')
	)

	cargo_env cargo cinstall "${cargoargs[@]}" || die "cargo cinstall failed"
}
