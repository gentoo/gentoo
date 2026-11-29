# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit gnome.org pkagent-autostart

DESCRIPTION="D-Bus session bus service that is used to bring up authentication dialogs"
HOMEPAGE="https://gitlab.freedesktop.org/polkit/polkit/"

LICENSE="LGPL-2"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~mips ~ppc ~ppc64 ~riscv ~sparc ~x86"
IUSE=""

DEPEND=">=dev-libs/glib-2.30
	>=sys-auth/polkit-0.102
	x11-libs/gtk+:3"
RDEPEND="${DEPEND}"
BDEPEND="dev-util/intltool
	virtual/pkgconfig
	sys-devel/gettext"

DOCS=( AUTHORS HACKING NEWS README TODO )

src_install() {
	default
	make_pkagent_autostart_entry "" ${PN}
}

pkg_postinst() {
	elog "${PN} no longer autostarts in random sessions and now requires manual setup."
	elog "Pick your environment (must match DesktopNames value from XDG session file),"
	elog "and set it via \"OnlyShowIn=<environment>;\" in place of \"Hidden=true\""
	elog "inside /etc/xdg/autostart/polkit-gnome-authentication-agent-1.desktop"
}
