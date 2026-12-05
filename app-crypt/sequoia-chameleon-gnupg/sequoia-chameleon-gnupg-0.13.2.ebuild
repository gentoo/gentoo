# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {20..23} )
RUST_MIN_VER="1.80.0"

inherit cargo llvm-r2 shell-completion xdg-utils

DESCRIPTION="Sequoia's reimplementation of the GnuPG interface"
HOMEPAGE="https://sequoia-pgp.org/ https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg/"
SRC_URI="
	https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg/-/archive/v${PV}/${P}-v${PV}.tar.bz2
	https://github.com/gentoo-crate-dist/sequoia-chameleon-gnupg/releases/download/v${PV}/${P}-crates.tar.xz
"
S="${WORKDIR}"/${PN}-v${PV}-d276dc52b9ce56a886f2757e6f92ea344441be43

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+="
	0BSD Apache-2.0 BSD Boost-1.0 CC0-1.0 ISC LGPL-2+ MIT MPL-2.0
	Unicode-3.0
	|| ( GPL-2 GPL-3 LGPL-3 )
"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~ppc64"
IUSE="botan test"
RESTRICT="!test? ( test )"

DEPEND="
	app-arch/bzip2
	dev-db/sqlite:3
	dev-libs/openssl:=
	botan? ( dev-libs/botan:3= )
"
# gpg-agent needed for secret key operations
# https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg#gpg-sq
RDEPEND="
	${DEPEND}
	|| (
		app-crypt/gnupg
		app-crypt/freepg
	)
"
# Clang needed for bindgen
BDEPEND="
	dev-libs/capnproto
	virtual/pkgconfig
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}
	')
	test? (
		app-crypt/sequoia-sq
	)
"

QA_FLAGS_IGNORED="usr/bin/gpg-sq usr/bin/gpgv-sq"

PATCHES=(
	"${FILESDIR}"/${PN}-0.13.1-no-cargo-profile.patch
)

pkg_setup() {
	llvm-r2_pkg_setup
	rust_pkg_setup
}

src_configure() {
	# https://wiki.gentoo.org/wiki/Project:Rust/sys_crates#bzip2-sys
	mkdir "${T}/pkg-config" || die
	export PKG_CONFIG_PATH=${T}/pkg-config${PKG_CONFIG_PATH+:${PKG_CONFIG_PATH}}
	cat >> "${T}/pkg-config/bzip2.pc" <<-EOF || die
		Name: bzip2
		Version: 9999
		Description:
		Libs: -lbz2
	EOF

	local myfeatures=(
		$(usex botan crypto-{botan,openssl})
	)

	cargo_src_configure --no-default-features

	export ASSET_OUT_DIR=${T}/assets
}

src_test() {
	# long temporary file paths change output wrapping which leads
	# to completely confusing test failures
	local -x TMPDIR=/tmp
	local CARGO_SKIP_TESTS=(
	# https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg/-/work_items/164
		gpg::generate_key::dsa_rsa2k_by_id
		gpg::quick::add_key_dsa
		gpg::quick::generate_key_dsa
	)

	xdg_environment_reset
	RUST_BACKTRACE=full cargo_src_test -vv --no-fail-fast
}

src_install() {
	cargo_src_install

	doman "${T}"/assets/man-pages/*
	newbashcomp "${T}"/assets/shell-completions/gpg-sq.bash gpg-sq
	newbashcomp "${T}"/assets/shell-completions/gpgv-sq.bash gpgv-sq
	dofishcomp "${T}"/assets/shell-completions/*.fish
	dozshcomp "${T}"/assets/shell-completions/_gpg{,v}-sq
}
