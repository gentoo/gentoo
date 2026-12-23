# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature xdg

DESCRIPTION="Official desktop client for Telegram (binary package)"
HOMEPAGE="https://desktop.telegram.org"
SRC_URI="
	https://github.com/telegramdesktop/tdesktop/archive/v${PV}.tar.gz -> tdesktop-${PV}.tar.gz
	amd64? ( https://github.com/telegramdesktop/tdesktop/releases/download/v${PV}/td-setup-linux-x64-${PV}.tar.xz )
"

S="${WORKDIR}/Telegram"

LICENSE="GPL-3-with-openssl-exception"
SLOT="0"
KEYWORDS="-* ~amd64"

QA_PREBUILT="opt/telegram-desktop/*"

RDEPEND="
	!net-im/telegram-desktop
	sys-libs/glibc
	dev-libs/glib:2
	>=media-libs/fontconfig-2.13
	media-libs/freetype:2
	virtual/opengl
	x11-libs/cairo
	x11-libs/gtk+:3[X,wayland]
	x11-libs/libX11
	x11-libs/pango
	>=x11-libs/libxcb-1.10
"

src_prepare() {
	default

	sed -i -e \
		's/^Exec=@CMAKE_INSTALL_FULL_BINDIR@\/Telegram/Exec=\/usr\/bin\/telegram-desktop/' \
		"${WORKDIR}/tdesktop-${PV}"/lib/xdg/org.telegram.desktop.service || die
	sed -i -e \
		's/Exec=Telegram/Exec=\/usr\/bin\/telegram-desktop/' \
		"${WORKDIR}/tdesktop-${PV}"/lib/xdg/org.telegram.desktop.desktop || die
}

src_install() {
	exeinto /opt/telegram-desktop
	newexe Telegram telegram-desktop
	dosym -r /opt/telegram-desktop/telegram-desktop /usr/bin/telegram-desktop

	exeinto /opt/telegram-desktop/TelegramHelpers
	doexe TelegramHelpers/TelegramWidgetHelper
	dostrip -x /opt/telegram-desktop/TelegramHelpers

	insinto /usr/share/TelegramDesktop/externalupdater.d/
	newins - externalupdater <<<"${EPREFIX}/opt/telegram-desktop/telegram-desktop"

	local icon_size
	for icon_size in 16 32 48 64 128 256 512; do
		newicon -s "${icon_size}" \
			"${WORKDIR}/tdesktop-${PV}/Telegram/Resources/art/icon${icon_size}.png" \
			org.telegram.desktop.png
	done

	local i
	for i in "" "_attention" "_mute"; do
		newicon -s symbolic \
			"${WORKDIR}/tdesktop-${PV}/Telegram/Resources/icons/tray_monochrome${i}.svg" \
			org.telegram.desktop${i/_/-}-symbolic.svg
	done

	domenu "${WORKDIR}/tdesktop-${PV}"/lib/xdg/org.telegram.desktop.desktop
	insinto /usr/share/dbus-1/services
	doins "${WORKDIR}/tdesktop-${PV}"/lib/xdg/org.telegram.desktop.service
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "spell checker support" app-text/enchant
	optfeature "mini apps support" net-libs/webkit-gtk
}
