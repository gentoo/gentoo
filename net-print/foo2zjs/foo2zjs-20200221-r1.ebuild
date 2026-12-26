# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit toolchain-funcs udev

DESCRIPTION="Support for printing to ZjStream-based printers"
HOMEPAGE="http://foo2zjs.rkkda.com/"

SRC_URI="https://dev.gentoo.org/~zerochaos/distfiles/${P}.tar.xz"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"

RESTRICT="bindist !test? ( test )"

RDEPEND="net-print/cups
	net-print/foomatic-db-engine
	>=net-print/cups-filters-1.0.43-r1[foomatic]
	virtual/udev"
DEPEND="${RDEPEND}
	app-arch/unzip
	app-editors/vim
	net-misc/wget
	sys-apps/ed
	app-alternatives/bc
	test? ( sys-process/time )"

PATCHES=(
	"${FILESDIR}/${PN}-udev-rules.patch"
	"${FILESDIR}/${PN}-usbbackend-detect.patch"
	"${FILESDIR}/${PN}-no-usr-writable.patch"
)

src_prepare() {
	# Prevent access violations caused by missing DESTDIR paths
	sed -e "s~/etc~\$\(DESTDIR\)/etc~g" \
		-e "s~/var/cache~\$\(DESTDIR\)/var/cache~g" \
		-e 's~^LIBUDEVDIR=~&$(DESTDIR)~g'\
		-e 's~^VARPPD=~&$(DESTDIR)~g' \
		-i Makefile || die

	default
}

src_compile() {
	MAKEOPTS=-j1 CC="$(tc-getCC)" default
}

src_install() {
	# Prevent access violations during hotplug installation
	cp hplj1000 hplj1000.original || die
	sed -e "s~/etc~${D}&~g" -i hplj1000 || die
	sed -e "s~/lib/udev~${D}&~g" -i hplj1000 || die

	# PPD and udev rules are installed automagically if these directorys exist
	dodir /usr/share/ppd
	dodir /lib/udev/rules.d

	# Install
	emake DESTDIR="${D}" -j1 install install-hotplug

	# Restore hplj1000, removing references to $D added above
	mv hplj1000.original hplj1000 || die
	cp hplj1000 "${D}/etc/hotplug/usb/hplj1000" || die

	# Fix symlinks
	local link
	for link in $(find "${D}" -type l)
	do
		local target=$(readlink $link)
		dosym -r ${target#${D}} ${link#${D}}
	done

	# Move docs installed to wrong location
	local doc
	for doc in $(find "${D}/usr/share/doc/foo2zjs" -type f)
	do
		dodoc $doc
	done
	rm -r "${D}/usr/share/doc/foo2zjs"

}

src_test() {
	# see bug 419787
	: ;
}

pkg_postinst() {
	udev_reload
}

pkg_postrm() {
	udev_reload
}
