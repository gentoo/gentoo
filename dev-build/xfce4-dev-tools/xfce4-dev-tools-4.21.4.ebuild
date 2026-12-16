# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson

DESCRIPTION="A set of scripts and m4/autoconf macros that ease build system maintenance"
HOMEPAGE="
	https://docs.xfce.org/xfce/xfce4-dev-tools/start
	https://gitlab.xfce.org/xfce/xfce4-dev-tools/
"
SRC_URI="https://archive.xfce.org/src/xfce/${PN}/${PV%.*}/${P}.tar.xz"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~mips ~ppc ~ppc64 ~riscv ~sparc ~x86 ~x64-solaris"

DEPEND="
	>=dev-libs/glib-2.80.0
"
RDEPEND="
	${DEPEND}
	dev-build/meson
	dev-util/cppcheck:=
"
# libxslt for xsltproc
BDEPEND="
	dev-libs/libxslt
	virtual/pkgconfig
"

src_configure() {
	local cppcheck_cpf=$(best_version dev-util/cppcheck)
	local cppcheck_pf=${cppcheck_cpf#*/}
	local emesonargs=(
		-Dcppcheck-cfg-path="${EPREFIX}/usr/share/${cppcheck_pf}/cfg"
	)
	meson_src_configure
}
