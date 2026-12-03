# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit toolchain-funcs xdg

DESCRIPTION="Tool for adjusting EXIF tags of your photos with a recorded GPS trace"
HOMEPAGE="https://dfandrich.github.io/gpscorrelate/"
SRC_URI="https://github.com/dfandrich/${PN}/releases/download/${PV}/${P}.tar.xz"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64 ~hppa ~x86"
IUSE="gtk"

RDEPEND="
	dev-libs/libxml2:=
	media-gfx/exiv2:=
	virtual/libintl
	gtk? (
		app-accessibility/at-spi2-core:2
		dev-libs/glib:2
		media-libs/harfbuzz:=
		x11-libs/cairo
		x11-libs/gdk-pixbuf:2
		x11-libs/gtk+:3
		x11-libs/pango
	)
"
DEPEND="${RDEPEND}"
BDEPEND="
	sys-devel/gettext
	virtual/pkgconfig
"

src_compile() {
	MYEMAKEARGS=(
		CC="$(tc-getCC)"
		CXX="$(tc-getCXX)"
		CFLAGS="-DENABLE_NLS=1 ${CFLAGS}"
		CXXFLAGS="${CXXFLAGS}"
		LDFLAGS="${LDFLAGS}"
		PKG_CONFIG="$(tc-getPKG_CONFIG)"
		$(usev !gtk GTKFLAGS=) # avoid warnings for gtk+-3.0.pc not found
		prefix="${EPREFIX}/usr"
		docdir="${EPREFIX}/usr/share/doc/${PF}/html"
	)
	emake "${MYEMAKEARGS[@]}" gpscorrelate $(usev gtk gpscorrelate-gui)
}

src_install() {
	emake "${MYEMAKEARGS[@]}" DESTDIR="${D}" install-gpscorrelate $(usev gtk install-gpscorrelate-gui) install-po
	einstalldocs
}
