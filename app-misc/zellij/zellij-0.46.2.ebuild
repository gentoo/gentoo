# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.95.0"

CRATES="
"

inherit cargo desktop shell-completion toolchain-funcs xdg

DESCRIPTION="A terminal workspace with batteries included"
HOMEPAGE="
	https://zellij.dev/
	https://github.com/zellij-org/zellij
"
SRC_URI="
	https://github.com/zellij-org/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz
	https://github.com/gentoo-crate-dist/zellij/releases/download/v${PV}/${P}-crates.tar.xz
	${CARGO_CRATE_URIS}
"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
	0BSD Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD Boost-1.0
	CC0-1.0 ISC MIT MPL-2.0 Unicode-3.0 ZLIB
"

SLOT="0"
KEYWORDS="~amd64 ~arm64 ~riscv"
IUSE="+server system-sqlite test +terminal"
RESTRICT="!test? ( test )"

# libnghttp2 still bundled
# https://github.com/alexcrichton/nghttp2-rs/pull/5
DEPEND="
	terminal? (
		dev-libs/wayland
		media-libs/fontconfig
		x11-libs/libxkbcommon
	)
	test? ( net-libs/libssh2:= )
"
RDEPEND="
	${DEPEND}
	system-sqlite? ( >=dev-db/sqlite-3.45.3:3 )
	net-misc/curl
"
BDEPEND="
	virtual/pkgconfig
"

# rust does not use *FLAGS from make.conf, silence portage warning
# update with proper path to binaries this crate installs, omit leading /
QA_FLAGS_IGNORED="
	usr/bin/${PN}
	usr/bin/${PN}-terminal
"
QA_PRESTRIPPED="
	usr/bin/${PN}
	usr/bin/${PN}-terminal
"

DOCS=(
	CHANGELOG.md
	CODE_OF_CONDUCT.md
	CONTRIBUTING.md
	GOVERNANCE.md
	README.md
	docs/
)

pkg_setup() {
	# unbundle libsqlite3-sys and libssh2-sys
	# https://wiki.gentoo.org/wiki/Project:Rust/sys_crates
	use system-sqlite && export LIBSQLITE3_SYS_USE_PKG_CONFIG=1
	use test && export LIBSSH2_SYS_USE_PKG_CONFIG=1
	rust_pkg_setup
}

src_configure() {
	local myfeatures=(
		plugins_from_target
		$(usev terminal)
		$(usev server web_server_capability)
	)

	# disable vendored_curl
	cargo_src_configure --no-default-features
}

src_compile() {
	cargo_src_compile --package ${PN} --package ${PN}-utils

	if tc-is-cross-compiler; then
		ewarn "Generation of shell completion files disabled when cross-compiling."
		ewarn "Generate them on the target with \"zellij setup --help\"."
	else
		for sh in bash fish zsh; do
			"$(cargo_target_dir)"/zellij setup --generate-completion ${sh} > \
								zellij.${sh} || die
		done
	fi
}

src_test() {
	local CARGO_SKIP_TESTS=(
		# bug 986200
		tests::cli::the_window_is_described_by_what_it_is_for
	)

	cargo_src_test
}

src_install() {
	cargo_src_install

	dodoc example/*.*

	insinto /usr/share/zellij
	doins -r example/{themes,layouts}
	doins -r ${PN}-utils/assets/{layouts,plugins,config,shell} \
		${PN}-utils/assets/README.md

	domenu assets/dev.zellij.Zellij.desktop
	newicon assets/logo.png dev.zellij.Zellij.png
	newicon assets/logo.svg dev.zellij.Zellij.svg

	for i in 128 256 512; do
		newicon -s ${i} ${PN}-utils/assets/icons/logo${i}.png \
				dev.zellij.Zellij.png
	done

	insinto /usr/share/metainfo
	doins assets/dev.zellij.Zellij.metainfo.xml

	if ! tc-is-cross-compiler; then
		newbashcomp zellij.bash zellij
		newfishcomp zellij.fish zellij.fish
		newzshcomp zellij.zsh _zellij
	fi
}

pkg_postinst() {
	xdg_pkg_postinst
}

pkg_postrm() {
	xdg_pkg_postrm
}
