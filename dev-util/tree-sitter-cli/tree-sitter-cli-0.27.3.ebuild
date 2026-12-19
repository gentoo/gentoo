# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
"

RUST_MIN_VER="1.95.0"

inherit cargo

MY_PN="${PN/-cli}"
MY_P=${MY_PN}-${PV}

declare -A LANGS_AND_VERSIONS=(
	[bash]=v0.25.0
	[c]=v0.24.2
	[cpp]=v0.23.4
	[embedded-template]=v0.25.0
	[go]=v0.25.0
	[html]=v0.23.2
	[java]=v0.23.5
	[javascript]=v0.25.0
	[jsdoc]=v0.23.2
	[json]=v0.24.8
	[php]=v0.24.2
	[python]=v0.23.6
	[ruby]=v0.23.1
	[rust]=v0.24.0
	[typescript]=v0.23.2
)

# to get the properly versioned array for the grammer files
# jq -r '.[] | "[\(.[0])]=\(.[1])"' < test/fixtures/fixtures.json

DESCRIPTION="Command-line tool for creating and testing tree-sitter grammars"
HOMEPAGE="https://tree-sitter.github.io/"
SRC_URI="
	https://github.com/${MY_PN}/${MY_PN}/archive/refs/tags/v${PV}.tar.gz -> ${MY_P}.tar.gz
	https://github.com/gentoo-crate-dist/${MY_PN}/releases/download/v${PV}/${MY_P}-crates.tar.xz -> ${P}-crates.tar.xz
"

for grammar in "${!LANGS_AND_VERSIONS[@]}"; do
	SRC_URI+="
	https://github.com/${MY_PN}/${MY_PN}-${grammar}/archive/refs/tags/${LANGS_AND_VERSIONS[${grammar}]}.tar.gz
	-> ${MY_PN}-${grammar}-${LANGS_AND_VERSIONS[${grammar}]##v}.tar.gz"
done
unset grammar

S="${WORKDIR}/${MY_P}/crates/cli"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD CC0-1.0 ISC LGPL-3+
	MIT Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~loong ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"

# apply-crates-fixes start
BDEPEND="
	virtual/pkgconfig
"
# apply-crates-fixes end

QA_FLAGS_IGNORED="usr/bin/${MY_PN}"

src_unpack() {
	cargo_src_unpack
	for grammar in "${!LANGS_AND_VERSIONS[@]}"; do
		mv "${WORKDIR}/${MY_PN}-${grammar}-${LANGS_AND_VERSIONS[${grammar}]##v}" \
			"${WORKDIR}/${MY_P}/test/fixtures/grammars/${grammar}" || die
	done
	unset grammar
}

src_prepare() {
	default
	pushd "${WORKDIR}/${MY_P}" || die
	eapply "${FILESDIR}/0.27.2-no-git-extra-logic.patch"
	popd || die
}

src_configure() {
	cargo_src_configure --no-default-features
}
