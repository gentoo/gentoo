# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MY_PV=${PV:0:4}.${PV:4:2}.${PV:6:2}
MY_P=${PN}-${MY_PV}

DESCRIPTION="Set of 'Rubber Stamp' images which can be used within Tux Paint"
HOMEPAGE="https://tuxpaint.org/stamps/"
SRC_URI="https://downloads.sourceforge.net/project/tuxpaint/tuxpaint-stamps/${MY_PV//./-}/${MY_P}.tar.gz"
S="${WORKDIR}"/${MY_P}

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64 ~ppc ~x86"

RDEPEND="media-gfx/tuxpaint"
DEPEND="${RDEPEND}"

PATCHES=(
	"${FILESDIR}"/${PN}-20211125-make-382.patch
	"${FILESDIR}"/${PN}-20250526-rm_which.patch
)

src_install() {
	emake PREFIX="${ED}/usr" install-all

	rm docs/COPYING.txt || die "Failed to rm docs/COPYING.txt"
	dodoc docs/*.txt
}
