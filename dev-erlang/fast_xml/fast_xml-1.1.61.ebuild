# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit rebar

DESCRIPTION="Fast Expat based Erlang XML parsing library"
HOMEPAGE="https://github.com/processone/fast_xml"
SRC_URI="https://github.com/processone/${PN}/archive/${PV}.tar.gz
	-> ${P}.tar.gz"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm ~sparc ~x86"

DEPEND="
	>=dev-erlang/p1_utils-1.0.29
	dev-libs/expat
"
RDEPEND="${DEPEND}"

DOCS=( CHANGELOG.md README.md )

src_test() {
	# rebar2 runs eunit from within .eunit/, but the spec compilation tests
	# use paths relative to the project root (bug #977744).
	mkdir -p .eunit/{include,src} || die
	ln -s ../spec .eunit/spec || die
	ln -s ../test .eunit/test || die

	rebar_src_test
}
