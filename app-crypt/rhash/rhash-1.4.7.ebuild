# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit edo flag-o-matic toolchain-funcs

DESCRIPTION="Console utility and library for computing and verifying file hash sums"
HOMEPAGE="https://rhash.sourceforge.net/"
SRC_URI="https://downloads.sourceforge.net/${PN}/${P}-src.tar.gz"
S="${WORKDIR}/RHash-${PV}"

LICENSE="0BSD"
SLOT="0/1"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~m68k ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86 ~arm64-macos ~x64-macos ~x64-solaris"
IUSE="cpu_flags_x86_sha debug nls ssl static-libs"

RDEPEND="
	ssl? ( dev-libs/openssl:0= )
"
DEPEND="
	${RDEPEND}
"
BDEPEND="
	nls? ( sys-devel/gettext )
"

src_prepare() {
	default

	if [[ ${CHOST} == *-darwin* ]] ; then
		# fix install_name (soname-ish), this seems some weird mistake
		# or maybe intended behaviour from upstream
		sed -i -e '/,-install_name,/s/LIBRHASH_SO_MAJ/LIBDIR/' configure || die
	fi

	if [[ ${CHOST} == *-solaris* ]] ; then
		# in Prefix we use A GNU userland for Solaris
		sed -i -e '/^elif linux || bsd || gnu;/s/gnu/sunos/' configure || die
	fi
}

src_configure() {
	append-ldflags $(test-flags-CCLD -Wl,--undefined-version)

	edo ./configure \
		--target="${CHOST}" \
		--cc="$(tc-getCC)" \
		--ar="$(tc-getAR)" \
		--extra-cflags="${CFLAGS}" \
		--extra-ldflags="${LDFLAGS}" \
		--prefix="${EPREFIX}"/usr \
		--libdir="${EPREFIX}"/usr/$(get_libdir) \
		--sysconfdir="${EPREFIX}"/etc \
		--disable-static \
		--enable-lib-shared \
		$(usev !cpu_flags_x86_sha '--disable-shani') \
		$(use_enable debug) \
		$(use_enable nls gettext) \
		$(use_enable ssl openssl) \
		$(use_enable static-libs lib-static)
}

src_compile() {
	emake all \
		$(use nls && echo compile-gmo)
}

src_install() {
	# -j1 needed due to race condition.
	emake DESTDIR="${D}" -j1 \
		install{,-lib-headers,-pkg-config} \
		$(use nls && echo install-gmo) \
		install-lib-so-link

	einstalldocs
}

src_test() {
	emake test
}
