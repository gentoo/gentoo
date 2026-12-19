# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

MY_PV="${PV/_p/-}"
MY_P="${PN}-${MY_PV}"
DESCRIPTION="Library for manipulating FlashPIX images"
HOMEPAGE="https://github.com/ImageMagick/libfpx"
SRC_URI="https://github.com/ImageMagick/${PN}/releases/download/${MY_PV}/${MY_P}.tar.xz"
S="${WORKDIR}/${MY_P}"

LICENSE="Flashpix"
SLOT="0/1"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~m68k ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"
IUSE="doc"

src_install() {
	default

	find "${ED}" -type f -name '*.la' -delete || die

	dodoc doc/*.txt
	use doc && dodoc doc/*.pdf
}
