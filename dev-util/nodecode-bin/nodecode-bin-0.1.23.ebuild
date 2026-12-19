# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..15} )

inherit python-single-r1

# The release tarball name carries the abbreviated commit the image was built from.
NODECODE_BUILD="4512b74b2"
MY_P="nodecode-${NODECODE_BUILD}-x86_64-linux"

DESCRIPTION="Open-source AI coding agent that runs as a living Common Lisp image"
HOMEPAGE="https://nodecode.ai"
SRC_URI="
	https://github.com/nodecode-ai/nodecode/releases/download/v${PV}/${MY_P}.tar.gz -> ${P}.tar.gz
	https://github.com/nodecode-ai/nodecode/raw/v${PV}/LICENSE -> ${P}-LICENSE
"
S="${WORKDIR}/${MY_P}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# The executable is an SBCL runtime with its core image appended; stripping
# removes the image.
RESTRICT="strip"
QA_PREBUILT="opt/nodecode/nodecode"

REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="
	${PYTHON_DEPS}
	app-misc/ca-certificates
	dev-db/sqlite:3
	dev-libs/openssl:0/3
	dev-vcs/git
"

pkg_setup() {
	python-single-r1_pkg_setup
}

src_compile() {
	:;
}

src_install() {
	exeinto /opt/nodecode
	doexe nodecode

	insinto /opt/nodecode
	doins -r src

	dosym -r /opt/nodecode/nodecode /usr/bin/nodecode

	newdoc README.txt README.txt

	insinto "/usr/share/licenses/${P}"
	newins "${DISTDIR}/${P}-LICENSE" LICENSE
}
