# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

MY_P="buildsystem-${PV}"
DESCRIPTION="Build system used for netsurf and its libraries"
HOMEPAGE="https://www.netsurf-browser.org/"
SRC_URI="https://download.netsurf-browser.org/libs/releases/${MY_P}.tar.gz"
S="${WORKDIR}/${MY_P}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~mips ~ppc ~ppc64 ~riscv ~sparc ~x86"

src_install() {
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" install

	# We don't need upstream's CI scripts.
	find "${D}" -type f -path '*/citools/*' -delete || die
	find "${D}" -type d -name 'citools' -delete || die
}
