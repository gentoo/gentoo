# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop flag-o-matic optfeature shell-completion toolchain-funcs xdg

DESCRIPTION="Drawing program designed for young children"
HOMEPAGE="https://tuxpaint.org/"
SRC_URI="https://downloads.sourceforge.net/project/tuxpaint/${PN}/${PV}/${P}.tar.gz"
S="${WORKDIR}"/${P}

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64 ~ppc ~x86"

RDEPEND="
	app-text/libpaper:=
	dev-libs/fribidi
	dev-libs/glib:2
	dev-libs/libxml2:=
	gnome-base/librsvg:2
	media-gfx/libimagequant
	media-libs/fontconfig
	>=media-libs/freetype-2:2
	>=media-libs/libpng-1.2:0=
	media-libs/libsdl2[joystick]
	media-libs/sdl2-gfx
	media-libs/sdl2-image[png]
	media-libs/sdl2-mixer
	media-libs/sdl2-pango
	media-libs/sdl2-ttf
	virtual/zlib:=
	x11-libs/cairo
	x11-libs/pango
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-util/gperf
	media-gfx/graphicsmagick[jpeg,png]
	sys-devel/gettext
"

PATCHES=(
	"${FILESDIR}"/${P}-Makefile.patch
	"${FILESDIR}"/${P}-r2-Makefile.patch
	"${FILESDIR}"/${P}-glibc-2.43.patch
	"${FILESDIR}"/${P}-rgblinear.patch
	"${FILESDIR}"/${PN}-0.9.35-musl.patch
)

src_prepare() {
	default

	sed -e 's:sdl-config:sdl2-config:' -i src/tp-magic-config.sh.in || die
}

src_compile() {
	append-cppflags -D_GNU_SOURCE # strcasestr() for musl
	MYEMAKEARGS=(
		CC="$(tc-getCC)"
		PKG_CONFIG="$(tc-getPKG_CONFIG)"
		COMPLETIONDIR="\${DESTDIR}$(get_bashcompdir)"
		CONFDIR="\${DESTDIR}${EPREFIX}/etc/tuxpaint"
		DOC_PREFIX="\${DESTDIR}${EPREFIX}/usr/share/doc/${PF}"
		GENTOO_LIBDIR="$(get_libdir)"
	)
	emake "${MYEMAKEARGS[@]}"
}

src_install() {
	emake "${MYEMAKEARGS[@]}" DESTDIR="${D}" install

	local file size
	for file in data/images/icon[0-9]*x[0-9]*.png; do
		size=${file##*/icon}
		size=${size%%x*}
		newicon -s "${size}" "${file}" tux4kids-tuxpaint.png
	done

	newmenu src/tuxpaint.desktop tux4kids-tuxpaint.desktop
	dodoc docs/*.txt docs/en/*.txt
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "additional graphic stamps" media-gfx/tuxpaint-stamps
}
