# Copyright 1999-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="86Box roms for various systems"
HOMEPAGE="https://github.com/86Box/roms"
SRC_URI="https://github.com/86Box/roms/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/roms-${PV}"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="bindist mirror"

PDEPEND="app-emulation/86Box"

src_prepare() {
	default
	rm -r LICENSE .github || die
}

src_install() {
	dodoc README.md
	rm README.md || die

	insinto /usr/share/86Box/roms/
	doins -r .
}
