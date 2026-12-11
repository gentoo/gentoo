# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit toolchain-funcs

DESCRIPTION="Arbitrary precision C-like arithmetic system"
HOMEPAGE="https://www.isthe.com/chongo/tech/comp/calc/"
SRC_URI="https://www.isthe.com/chongo/src/calc/${P}.tar.bz2"

LICENSE="LGPL-2"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm64 ~ppc ~ppc64 ~x86"

RDEPEND="
	sys-libs/ncurses:0=
	sys-libs/readline:0="
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

PATCHES=(
	"${FILESDIR}"/${PN}-2.17.0.2-RPATH.patch
	"${FILESDIR}"/${PN}-2.17.0.2-respect-LDFLAGS.patch
)

src_prepare() {
	default

	ln -sf libcustcalc.so.${PV} custom/libcustcalc.so || die
}

src_compile() {
	emake \
		CC="$(tc-getCC)" \
		LCC="$(tc-getCC)" \
		DEBUG="${CFLAGS}" \
		LDFLAGS="${LDFLAGS}" \
		EXTRA_LDFLAGS="${LDFLAGS}" \
		CALCPAGER="${PAGER}" \
		USE_READLINE="-DUSE_READLINE" \
		READLINE_LIB="-lreadline -lhistory $($(tc-getPKG_CONFIG) --libs ncurses) -L\"${S}\"/custom -lcustcalc" \
		all
}

src_test() {
	emake chk
}

src_install() {
	# For some mysterious reason, install checks that compiler is ok
	# without LCC assignment it fails on USE=-native-symlinks systems
	emake \
		LCC="$(tc-getCC)" \
		T="${D}" \
		LIBDIR="${EPREFIX}/usr/$(get_libdir)" \
		install

	mkdir -p "${ED}"/usr/share/"${PN}" || die
	mv "${ED}"/usr/bin/cscript "${ED}"/usr/share/"${PN}"

	dodoc BUGS CHANGES LIBRARY
}
