# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit optfeature toolchain-funcs

DESCRIPTION="Generates an init binary for s6-based init systems"
HOMEPAGE="https://www.skarnet.org/software/s6-linux-init/"
SRC_URI="https://www.skarnet.org/software/${PN}/${P}.tar.gz"

LICENSE="ISC"
SLOT="0/$(ver_cut 1-2)"
KEYWORDS="~alpha ~amd64 ~arm ~mips ~x86"
IUSE="+sysv-utils"

RDEPEND="
	>=dev-lang/execline-2.9.9.2:=
	>=dev-libs/skalibs-2.15.1.0:=
	>=sys-apps/s6-2.15.1.0:=[execline]
	sysv-utils? (
		!sys-apps/openrc[sysv-utils(-)]
		!sys-apps/systemd[sysv-utils(+)]
		!sys-apps/sysvinit
	)
"
DEPEND="${RDEPEND}"

HTML_DOCS=( doc/. )

src_prepare() {
	default

	# Avoid QA warning for LDFLAGS addition
	sed -i -e 's/.*-Wl,--hash-style=both$/:/' configure || die

	sed -i -e '/AR := /d' -e '/RANLIB := /d' Makefile || die
}

src_configure() {
	tc-export AR CC RANLIB

	local myconf=(
		--bindir="${EPREFIX}/bin"
		--dynlibdir="${EPREFIX}/$(get_libdir)"
		--skeldir="${EPREFIX}/etc/s6-linux-init/skel"
		--libdir="${EPREFIX}/usr/$(get_libdir)/${PN}"
		--libexecdir="${EPREFIX}/lib/s6"
		--with-dynlib="${EPREFIX}/$(get_libdir)"
		--with-lib="${EPREFIX}/usr/$(get_libdir)/s6"
		--with-lib="${EPREFIX}/usr/$(get_libdir)/skalibs"
		--with-sysdeps="${EPREFIX}/usr/$(get_libdir)/skalibs"

		--enable-pkgconfig
		--pkgconfdir="${EPREFIX}/usr/$(get_libdir)/pkgconfig"

		--enable-shared
		--disable-allstatic
		--disable-static
		--disable-static-libc
	)

	econf "${myconf[@]}"
}

src_install() {
	default

	if use sysv-utils ; then
		"${ED}/bin/s6-linux-init-maker" -f "${ED}/etc/s6-linux-init/skel" "${T}/dir" || die
		into /
		dosbin "${T}/dir/bin"/{halt,poweroff,reboot,shutdown,telinit}
	fi
}

pkg_postinst() {
	if [[ -z "${REPLACING_VERSIONS}" ]]; then
		elog "Read ${EROOT}/usr/share/doc/${PF}/html/quickstart.html"
		elog "for usage instructions."
	fi

	optfeature "man pages" app-doc/s6-linux-init-man-pages
}
