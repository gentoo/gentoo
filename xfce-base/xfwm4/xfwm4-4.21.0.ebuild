# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit flag-o-matic meson xdg-utils

DESCRIPTION="Window manager for the Xfce desktop environment"
HOMEPAGE="
	https://docs.xfce.org/xfce/xfwm4/start
	https://gitlab.xfce.org/xfce/xfwm4
"
SRC_URI="https://archive.xfce.org/src/xfce/${PN}/${PV%.*}/${P}.tar.xz"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~hppa ~loong ~mips ~ppc ~ppc64 ~riscv ~sparc ~x86"
IUSE="opengl startup-notification +xcomposite +xpresent"

RDEPEND="
	>=dev-libs/glib-2.80.0
	>=x11-libs/gtk+-3.24.41:3
	>=x11-libs/libX11-1.8.7
	>=x11-libs/libXext-1.3.4
	>=x11-libs/libXi-1.8.1
	>=x11-libs/libXinerama-1.1.4
	>=x11-libs/libXrandr-1.5.2
	>=x11-libs/libXrender-0.9.10
	>=x11-libs/libXres-1.2.1
	>=x11-libs/libwnck-3.14:3
	>=xfce-base/libxfce4util-4.20.0:=
	>=xfce-base/libxfce4ui-4.20.0:=
	>=xfce-base/libxfce4windowing-4.20.6:=
	>=xfce-base/xfconf-4.20.0:=
	opengl? ( >=media-libs/libepoxy-1.5.10:=[X(+)] )
	startup-notification? ( >=x11-libs/startup-notification-0.12 )
	xcomposite? (
		>=x11-libs/libXcomposite-0.4.5
		>=x11-libs/libXdamage-1.1.0
		>=x11-libs/libXfixes-6.0.0
	)
	xpresent? ( >=x11-libs/libXpresent-1.0.0 )
"
DEPEND="
	${RDEPEND}
	xpresent? ( x11-base/xorg-proto )
"
BDEPEND="
	dev-libs/glib
	sys-devel/gettext
	virtual/pkgconfig
"

src_configure() {
	local emesonargs=(
		# without it, no wm is built
		-Dx11=enabled
		# sensible defaults (I guess?)
		-Dxi2=enabled
		-Dxres=enabled
		-Dxsync=enabled
		-Drender=enabled
		-Drandr=enabled
		# optional features
		$(meson_feature opengl epoxy)
		$(meson_feature startup-notification)
		$(meson_feature xpresent)
		$(meson_feature xcomposite compositor)
	)
	meson_src_configure
}

pkg_postinst() {
	xdg_icon_cache_update
}

pkg_postrm() {
	xdg_icon_cache_update
}
