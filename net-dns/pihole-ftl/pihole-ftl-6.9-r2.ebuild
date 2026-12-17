# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake fcaps toolchain-funcs

DESCRIPTION="The Pi-hole FTL engine"
HOMEPAGE="https://pi-hole.net/"
SRC_URI="https://github.com/pi-hole/FTL/archive/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/FTL-${PV}"

LICENSE="EUPL-1.2"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~x86"
IUSE="conntrack dbus nftables +readline"

DEPEND="dev-libs/nettle:=[gmp]
	net-dns/libidn2:=
	conntrack? ( net-libs/libnetfilter_conntrack )
	dbus? ( sys-apps/dbus )
	nftables? ( net-firewall/nftables:= )
	readline? ( sys-libs/ncurses:= sys-libs/readline:= )"

RDEPEND="${DEPEND}
	acct-group/pihole
	acct-user/pihole"

BDEPEND="dev-util/xxd
	dbus? ( virtual/pkgconfig )
	readline? ( virtual/pkgconfig )"

PATCHES=(
	"${FILESDIR}/${PN}-6.9-skip-setcap.patch"
	"${FILESDIR}/${PN}-6.9-sanitize-paths.patch"
	"${FILESDIR}/${PN}-6.9-dbus.patch"
)

FILECAPS=(
	"cap_net_bind_service,cap_net_admin,cap_net_raw,cap_sys_nice,cap_chown,cap_sys_time"
	usr/bin/pihole-FTL
)

src_prepare() {
	sed -i "s/-Werror//g" src/CMakeLists.txt || die
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DUSE_CONNTRACK=$(usex conntrack)
		-DUSE_NFTSET=$(usex nftables)
		-DUSE_DBUS=$(usex dbus)
		-DUSE_READLINE=$(usex readline)
		# The embedded webserver requires Mbed TLS 4.0 but only 3.x
		# is packaged in Gentoo. Disable TLS for now (the checks for
		# the libraries fail anyway, but make the disabling explicit).
		-DUSE_MBED_TLS=OFF
		# Skip setcap during install; delegate to fcaps.eclass instead
		-DSKIP_INSTALL_PRIVILEGED_STEPS=ON
	)
	if use readline; then
		local curseslibs
		curseslibs=$("$(tc-getPKG_CONFIG)" --libs ncurses) || die
		mycmakeargs+=( -DLIBTERMCAP="${curseslibs// /;}" )
	fi
	cmake_src_configure
}

src_compile() {
	export GIT_BRANCH=master GIT_TAG=v${PV} GIT_VERSION=v${PV}
	cmake_src_compile
}

src_install() {
	cmake_src_install
	insinto /usr/share/pihole
	newins - .ftl_version <<< "FTL_VERSION=v${PV}"
	newinitd "${FILESDIR}/pihole-FTL.initd" pihole-FTL
}

pkg_postinst() {
	fcaps_pkg_postinst
	cat "${EROOT}"/usr/share/pihole/.*_version >"${T}/versions" \
		&& chown pihole:pihole "${T}/versions" \
		&& mv "${T}/versions" "${EROOT}/var/lib/pihole/" \
		|| ewarn "Failed to update versions file"
}
