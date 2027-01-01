# Copyright 1999-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit edo flag-o-matic toolchain-funcs

DESCRIPTION="Nigel's performance MONitor for CPU, memory, network, disks, etc"
HOMEPAGE="https://nmon.sourceforge.io/"
SRC_URI="https://downloads.sourceforge.net/nmon/nmon${PV}_code_binaries.tar.gz"
S="${WORKDIR}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~ppc64 ~x86"

RDEPEND="sys-libs/ncurses:="
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

PATCHES=(
	"${FILESDIR}"/${PN}-16n-musl.patch
)

src_prepare() {
	# copy source to canonical name so that patches apply
	cp -a ${PN}${PV}.c ${PN}.c || die

	default
}

src_configure() {
	local cflags=(
		# Recommended by upstream to be always on
		-DGETUSER
		-DJFS
		-DLARGEMEM
		-DKERNEL_2_6_18

		# Arches
		$(usex amd64 -DX86 '')
		$(usex x86 -DX86 '')
		$(usex arm -DARM '')
		$(usex arm64 -DARM '')
		$(usex ppc64 -DPOWER '')
	)

	append-cflags "${cflags[@]}"
	append-libs "$($(tc-getPKG_CONFIG) --libs ncurses) -lm"
}

src_compile() {
	edo $(tc-getCC) ${CFLAGS} ${PN}.c -o ${PN} ${LDFLAGS} ${LIBS}
}

src_install() {
	dobin ${PN}
}
