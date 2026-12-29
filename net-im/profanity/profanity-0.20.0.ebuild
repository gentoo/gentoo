# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LUA_COMPAT=( lua5-{3,4} )
inherit lua-single meson xdg

DESCRIPTION="A console based XMPP client inspired by Irssi"
HOMEPAGE="https://profanity-im.github.io"
SRC_URI="https://github.com/profanity-im/profanity/releases/download/${PV}/${P}.tar.xz"

LICENSE="GPL-3+-with-openssl-exception"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="gpg lua omemo omemo-qrcode otr spell test"
RESTRICT="!test? ( test )"
REQUIRED_USE="
	lua? ( ${LUA_REQUIRED_USE} )
	omemo-qrcode? ( omemo )
"

RDEPEND="
	dev-db/sqlite:3
	>=dev-libs/glib-2.80.0:2
	>=dev-libs/libstrophe-0.12.3:=
	net-misc/curl
	sys-libs/ncurses:=[unicode(+)]
	sys-libs/readline:=
	x11-libs/gdk-pixbuf:2
	x11-misc/shared-mime-info
	gpg? ( app-crypt/gpgme:= )
	lua? ( ${LUA_DEPS} )
	omemo? (
		dev-libs/libgcrypt:=
		>=net-libs/libomemo-c-0.5.1
	)
	omemo-qrcode? ( media-gfx/qrencode:= )
	otr? ( net-libs/libotr )
	spell? ( app-text/enchant:2 )
"
DEPEND="
	${RDEPEND}
	test? ( dev-util/cmocka )
"
BDEPEND="virtual/pkgconfig"

pkg_setup() {
	use lua && lua-single_pkg_setup
}

src_configure() {
	local emesonargs=(
		-Ddocdir="${EPREFIX}/usr/share/doc/${PF}"
		-Dgdk-pixbuf=enabled
		-Dinstall_desktop=true
		# Notifications and the tray icon are implemented via D-Bus using
		# GIO, hence there are no additional dependencies.
		-Dnotifications=enabled
		-Dtray=enabled
		$(meson_feature omemo)
		-Domemo-backend=libomemo-c
		$(meson_feature omemo-qrcode)
		$(meson_feature otr)
		$(meson_feature lua plugins)
		$(meson_feature gpg pgp)
		$(meson_feature spell spellcheck)
		$(meson_use test tests)
	)
	use lua && emesonargs+=( -Dlua-version="${ELUA}" )

	meson_src_configure
}
