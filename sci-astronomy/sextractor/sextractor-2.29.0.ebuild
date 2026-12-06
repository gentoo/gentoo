# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools

DESCRIPTION="Extract catalogs of sources from astronomical FITS images"
HOMEPAGE="http://www.astromatic.net/software/sextractor"
SRC_URI="https://github.com/astromatic/sextractor/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="doc modelfit test threads"
REQUIRED_USE="test? ( modelfit )"
RESTRICT="!test? ( test )"

RDEPEND="
	!games-misc/sex
	modelfit? (
		sci-libs/openblas:=[relapack]
		sci-libs/fftw:3.0=
	)"
DEPEND="${RDEPEND}"

src_prepare() {
	default
	eautoreconf
}

src_configure() {
	econf \
		--enable-openblas \
		$(use_enable modelfit model-fitting) \
		$(use_enable threads)
}

src_install() {
	default

	insinto /usr/share/sextractor
	doins -r config/.
	use doc && dodoc -r doc/.
}

pkg_postinst() {
	elog "SExtractor examples configuration files are located in"
	elog "${EROOT}/usr/share/sextractor and are not loaded anymore by default."
}
