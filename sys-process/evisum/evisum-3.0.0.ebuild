# Copyright 1999-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson xdg

DESCRIPTION="System and process monitor written with EFL"
HOMEPAGE="https://www.enlightenment.org/ https://git.enlightenment.org/enlightenment/evisum"
SRC_URI="https://download.enlightenment.org/rel/apps/${PN}/${P}.tar.xz"

LICENSE="GPL-2 ISC"
SLOT="0"
KEYWORDS="~amd64 ~riscv ~x86"

DEPEND="app-arch/lz4:=
	>=dev-libs/efl-1.27.0"
RDEPEND="${DEPEND}
	|| ( dev-libs/efl[X] dev-libs/efl[wayland] )"
BDEPEND="virtual/pkgconfig"

DOCS=( NEWS README.md )

PATCHES=( "${FILESDIR}"/evisum-3.0.0-use-system-lz4.patch
	"${FILESDIR}"/evisum-3.0.0-fix-experience-doc-install-location.patch )

src_configure() {
	local emesonargs=( -Dsystem-lz4=true )
	meson_src_configure
}
