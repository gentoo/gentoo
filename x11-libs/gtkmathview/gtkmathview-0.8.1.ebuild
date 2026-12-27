# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit libtool

DESCRIPTION="Rendering engine for MathML documents"
HOMEPAGE="http://helm.cs.unibo.it/mml-widget/ https://github.com/AbiWord/gtkmathview/"
SRC_URI="https://github.com/AbiWord/gtkmathview/releases/download/${PV}/${P}.tar.xz"

LICENSE="LGPL-3"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~mips ~ppc ~ppc64 ~riscv ~sparc ~x86"
IUSE="mathml svg t1lib"

RDEPEND="
	>=dev-libs/glib-2.2.1:2
	>=dev-libs/popt-1.7
	>=dev-libs/libxml2-2.6.7:2=
	mathml? ( media-fonts/texcm-ttf )
	t1lib? ( >=media-libs/t1lib-5:5 )
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-libs/libxslt
	virtual/pkgconfig
"

PATCHES=(
	# https://github.com/AbiWord/gtkmathview/issues/1
	"${FILESDIR}"/${PN}-0.8.0-cond-t1.patch
	# https://github.com/AbiWord/gtkmathview/issues/2
	"${FILESDIR}"/${PN}-0.8.0-gcc7.patch #639448
	# https://github.com/AbiWord/gtkmathview/issues/3
	"${FILESDIR}"/${PN}-0.8.1-sms-return.patch
	# https://github.com/AbiWord/gtkmathview/issues/4
	"${FILESDIR}"/${PN}-0.8.1-clang-literal.patch #885553
	# https://github.com/AbiWord/gtkmathview/issues/5
	"${FILESDIR}"/${PN}-0.8.1-libxml2.patch #917548
	# https://github.com/AbiWord/gtkmathview/issues/7
	"${FILESDIR}"/${PN}-0.8.1-cxx17.patch #919469
)

src_prepare() {
	default

	rm README.MacOSX || die
	elibtoolize
}

src_configure() {
	# --disable-popt will build only the library and not the frontend
	# TFM is needed for SVG, default value is 2
	econf \
		--disable-gmetadom \
		--disable-gtk \
		$(use_enable svg) \
		$(use_with t1lib) \
		--with-popt \
		--enable-libxml2 \
		--enable-libxml2-reader \
		--enable-ps \
		--enable-tfm=2 \
		--enable-builder-cache \
		--enable-breaks \
		--enable-boxml
}

src_install() {
	default
	dodoc ANNOUNCEMENT CONTRIBUTORS HISTORY

	find "${ED}" -name '*.la' -delete || die
}
