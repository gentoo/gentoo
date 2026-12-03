# Copyright 2021-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit toolchain-funcs

DESCRIPTION="Bitshuffle C library"
HOMEPAGE="https://github.com/kiyo-masui/bitshuffle"
SRC_URI="https://github.com/kiyo-masui/bitshuffle/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~ppc64 ~x86"

DEPEND="
	app-arch/lz4
"

RDEPEND="
	app-arch/lz4
"

PATCHES=( "${FILESDIR}"/bitshuffle-0.5.2-better-translation-for-move_mask.patch )

src_prepare() {
	cp "${FILESDIR}"/bitshuffle-0.3.5-Makefile "Makefile" || die "Failed to copy Makefile"
	default
}

src_configure() {
	tc-export CC
	export PACKAGE_VERSION="${PV}"
}

src_install() {
	local prefix="${EPREFIX}/usr"
	emake \
		DESTDIR="${D}" \
		PREFIX="${prefix}" \
		LIBDIR="${prefix}/$(get_libdir)" \
		install
}
