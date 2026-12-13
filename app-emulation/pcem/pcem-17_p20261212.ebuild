# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

EGIT_COMMIT="c4c6c9cf84f3460ccaefa60433d175ce2eb82036"
WX_GTK_VER="3.2-gtk3"

inherit cmake desktop flag-o-matic wxwidgets

DESCRIPTION="A PC emulator that specializes in running old operating systems and software"
HOMEPAGE="https://github.com/sarah-walker-pcem/pcem/"
SRC_URI="https://github.com/sarah-walker-pcem/${PN}/archive/${EGIT_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${EGIT_COMMIT}"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="experimental networking plugins wayland"

RDEPEND="
	media-libs/alsa-lib
	media-libs/libsdl2
	media-libs/libglvnd
	media-libs/openal
	x11-libs/gtk+:3
	x11-libs/wxGTK:${WX_GTK_VER}=[tiff,X]
	experimental? ( media-libs/freetype )
	networking? (
		net-libs/libpcap
		net-libs/libslirp
	)
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

DOCS=( "README.md" "TESTED.md" )

src_prepare() {
	default
	cmake_src_prepare
}

src_configure() {
	setup-wxwidgets

	# Using RelWithDebInfo bypasses upstream's default for bug #948388
	append-flags -fno-strict-aliasing

	# Workaround for bug #953466
	append-cflags -std=gnu17

	local mycmakeargs=(
		-DFORCE_X11=$(usex !wayland)
		-DPCEM_LIB_DIR="$(get_libdir)"
		-DPLUGIN_ENGINE=$(usex plugins)
		-DUSE_EXPERIMENTAL=$(usex experimental)
		$(usex experimental '-DUSE_EXPERIMENTAL_PGC=ON' '')
		$(usex experimental '-DUSE_EXPERIMENTAL_PRINTER=ON' '')
		-DUSE_NETWORKING=$(usex networking)
		$(usex networking '-DUSE_PCAP_NETWORKING=ON' '')
	)

	cmake_src_configure
}

src_install() {
	default
	cmake_src_install

	insinto /usr/share/pcem
	doins -r nvr

	newicon src/wx-ui/icons/16x16/motherboard.png pcem.png
	make_desktop_entry "pcem" "PCem" pcem "Development;Utility"

	einstalldocs
}

pkg_postinst() {
	elog "In order to use PCem, you will need some roms for various emulated systems."
	elog "You can either install globally for all users or locally for yourself."
	elog ""
	elog "To install globally, put your ROM files into '${ROOT}/usr/share/pcem/roms/<system>'."
	elog "To install locally, put your ROM files into '~/.pcem/roms/<system>'."
}
