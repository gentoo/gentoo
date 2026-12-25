# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit toolchain-funcs

DESCRIPTION="MPRIS interface plugin for mpv"
HOMEPAGE="https://github.com/hoyon/mpv-mpris/"
SRC_URI="
	https://github.com/hoyon/mpv-mpris/archive/refs/tags/${PV}.tar.gz
		-> ${P}.gh.tar.gz
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

DEPEND="
	dev-libs/glib:2
	media-video/ffmpeg:=
	media-video/mpv:=
"
RDEPEND="
	${DEPEND}
"
BDEPEND="
	virtual/pkgconfig
	test? (
		app-misc/jq
		media-sound/playerctl
		media-video/ffmpeg[vorbis]
		net-misc/socat
		sys-apps/dbus
		x11-apps/xauth
		x11-base/xorg-server[xvfb]
		x11-themes/sound-theme-freedesktop
	)
"

src_prepare() {
	default
	sed -i -e '/BASE_CFLAGS/s:-O2::' Makefile || die
}

src_compile() {
	emake "PKG_CONFIG=$(tc-getPKG_CONFIG)" mpris.so
}

src_install() {
	exeinto /etc/mpv/scripts
	doexe mpris.so
	einstalldocs
}
