# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson vala xdg-utils

DESCRIPTION="A session manager for the Xfce desktop environment"
HOMEPAGE="
	https://docs.xfce.org/xfce/xfce4-session/start
	https://gitlab.xfce.org/xfce/xfce4-session
"
SRC_URI="https://archive.xfce.org/src/xfce/${PN}/${PV%.*}/${P}.tar.xz"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~hppa ~loong ~mips ~ppc ~ppc64 ~riscv ~sparc ~x86"
IUSE="X gtk-doc +introspection nls policykit vala wayland +xscreensaver"
REQUIRED_USE="
	|| ( wayland X )
	vala? ( introspection )
"

DEPEND="
	>=dev-libs/glib-2.80.0
	>=x11-libs/gdk-pixbuf-2.42.10
	>=x11-libs/gtk+-3.24.41:3[X?,introspection?,wayland?]
	>=xfce-base/libxfce4util-4.21.0:=[introspection?,vala?]
	>=xfce-base/libxfce4ui-4.21.0:=
	>=xfce-base/libxfce4windowing-4.20.0:=
	>=xfce-base/xfconf-4.20.0:=
	introspection? ( >=dev-libs/gobject-introspection-1.80.1:= )
	policykit? (
		>=sys-auth/polkit-124
		xfce-base/xfce4-polkit
	)
	wayland? (
		>=dev-libs/wayland-1.22
		>=gui-libs/gtk-layer-shell-0.8.2
	)
	X? (
		x11-apps/iceauth
		>=x11-libs/libICE-1.0.10
		>=x11-libs/libSM-1.2.3
		>=x11-libs/libX11-1.8.7
		>=x11-libs/libwnck-43.0:3
	)
"
RDEPEND="
	${DEPEND}
	x11-apps/xrdb
	nls? ( x11-misc/xdg-user-dirs )
	xscreensaver? (
		|| (
			xfce-extra/xfce4-screensaver
			>=x11-misc/xscreensaver-5.26
			x11-misc/light-locker
		)
	)
"
DEPEND+="
	wayland? (
		>=dev-libs/wayland-protocols-1.23
	)
"
BDEPEND="
	dev-build/xfce4-dev-tools
	>=sys-devel/gettext-0.19.8
	virtual/pkgconfig
	gtk-doc? ( dev-util/gtk-doc )
	vala? ( $(vala_depend) )
	wayland? (
		>=dev-util/wayland-scanner-1.23
	)
"

src_configure() {
	local emesonargs=(
		$(meson_feature X x11)
		$(meson_use gtk-doc)
		$(meson_use introspection)
		$(meson_feature vala)
		$(meson_feature wayland)
		$(meson_feature wayland gtk-layer-shell)
		$(meson_feature policykit polkit)
		-Dxsession-prefix="${EPREFIX}"/usr
	)

	use vala && vala_setup
	meson_src_configure
}

src_install() {
	meson_src_install

	exeinto /etc/X11/Sessions
	newexe - Xfce4 <<-EOF
		startxfce4
	EOF
	dosym Xfce4 /etc/X11/Sessions/Xfce
}

pkg_postinst() {
	xdg_icon_cache_update
}

pkg_postrm() {
	xdg_icon_cache_update
}
