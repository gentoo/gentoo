# Copyright 2022-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson

DESCRIPTION="C-language implementation of Javascript Object Signing and Encryption"
HOMEPAGE="https://github.com/latchset/jose"
SRC_URI="https://github.com/latchset/jose/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~ppc ~ppc64 ~riscv ~sparc ~x86"

DEPEND="
	dev-libs/jansson:=
	>=dev-libs/openssl-3.5:=
	virtual/zlib:=
"

BDEPEND="
	app-text/asciidoc
	virtual/pkgconfig
"

RDEPEND="${DEPEND}"

src_configure() {
	local emesonargs=(
		"-Dmlkem=enabled"
	)
	meson_src_configure
}
