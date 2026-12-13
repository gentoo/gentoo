# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit dot-a toolchain-funcs

DESCRIPTION="Simplified Satisfiability Solver"
HOMEPAGE="https://fmv.jku.at/cadical/
	https://github.com/arminbiere/cadical/"
SRC_URI="https://github.com/arminbiere/${PN}/archive/rel-${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-rel-${PV}"

LICENSE="MIT"
SLOT="0/${PV}"
KEYWORDS="~amd64"

PATCHES=( "${FILESDIR}/${PN}-2.2.1-toolchain.patch" )

DOCS=( CONTRIBUTING.md NEWS.md README.md )

src_configure() {
	tc-export AR CC CXX
	lto-guarantee-fat

	# Lean need libcadical.a
	./configure -fPIC || die
}

src_test() {
	printf '#define VERSION "bundled with CaDiCaL %s"\n#define COMPILE "%s"\n' \
		"${PV}" "${CC}" > test/cnf/config.h || die
	local checker
	for checker in dimocheck drat-trim lrat-trim ; do
		${CC} ${CFLAGS} ${LDFLAGS} -o "build/${checker}" "test/cnf/${checker}.c" || die
	done
	default
}

src_install() {
	dobin build/{cadical,mobical}
	dolib.a build/libcadical.a
	doheader src/cadical.hpp
	doheader src/ccadical.h
	strip-lto-bytecode
	einstalldocs
}
