# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.92.0"

inherit cargo gnome2-utils meson xdg

DESCRIPTION="Elegant screen recorder for Wayland"
HOMEPAGE="https://github.com/SeaDve/Kooha"
SRC_URI="https://github.com/SeaDve/Kooha/releases/download/v${PV}/${P}.tar.xz"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions MIT MPL-2.0 Unicode-3.0
"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	>=dev-libs/glib-2.88:2
	>=gui-libs/gtk-4.22:4[wayland,X]
	>=gui-libs/libadwaita-1.9:1
	>=media-libs/gstreamer-1.24:1.0
	>=media-libs/gst-plugins-base-1.24:1.0[egl,opengl,wayland,X]

	media-libs/graphene
"
RDEPEND="${DEPEND}
	media-libs/libpulse[glib]
	media-video/pipewire[gstreamer]
	sys-apps/xdg-desktop-portal

	media-libs/gst-plugins-ugly:1.0
	media-libs/x264:0
"
BDEPEND="
	dev-libs/appstream
"

QA_FLAGS_IGNORED="usr/bin/kooha"

BUILD_DIR="${S}/build"
ECARGO_VENDOR="${S}/vendor"

PATCHES=(
	# From Debian:
	"${FILESDIR}/disable-clippy.diff"
	"${FILESDIR}/skip-broken-tests.diff"
)

src_prepare() {
	default
	# Drop upstream's .cargo/config.toml so cargo.eclass settings take effect
	rm .cargo/config.toml || die
}

src_configure() {
	meson_src_configure
	ln -s "${ECARGO_HOME}" "${BUILD_DIR}/cargo-home" || die
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
