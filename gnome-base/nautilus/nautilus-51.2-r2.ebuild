# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit flag-o-matic gnome.org gnome2-utils greadme meson virtualx xdg

DESCRIPTION="Default file manager for the GNOME desktop"
HOMEPAGE="https://apps.gnome.org/Nautilus/"

LICENSE="GPL-3+ LGPL-2.1+"
SLOT="0"

KEYWORDS="~amd64 ~arm ~arm64 ~ppc ~riscv ~x86"

IUSE="+cloudproviders gtk-doc gnome +gstreamer +introspection +previewer selinux X"
REQUIRED_USE="gtk-doc? ( introspection )"

# x11-libs/libX11 needed by libgxdp subproject
DEPEND="
	>=dev-libs/glib-2.89.0:2
	dev-libs/wayland
	media-libs/glycin:2[gtk]
	media-libs/gexiv2:0.16/4
	gstreamer? ( media-libs/gstreamer:1.0
		media-libs/gst-plugins-base:1.0 )
	>=app-arch/gnome-autoar-0.4.4
	>=gnome-base/gnome-desktop-43:4=
	>=gnome-base/gsettings-desktop-schemas-42
	>=gui-libs/gtk-4.24.0:4[introspection?,wayland,X?]
	>=gui-libs/libadwaita-1.8_alpha:1
	>=dev-libs/libportal-0.7:=[gtk]
	>=dev-libs/icu-56:=
	x11-libs/gdk-pixbuf
	>=x11-libs/pango-1.28.3
	selinux? ( >=sys-libs/libselinux-2.0 )
	>=app-misc/tinysparql-3.8:3
	cloudproviders? ( >=net-libs/libcloudproviders-0.3.1 )
	introspection? ( >=dev-libs/gobject-introspection-1.82.0-r2:= )

	X? ( x11-libs/libX11 )
"
# Uses org.freedesktop.Tracker.Miner.Files gsettings schema from localsearch
RDEPEND="${DEPEND}
	>=app-misc/localsearch-3.0:3=
"
BDEPEND="
	>=dev-util/blueprint-compiler-0.19.0
	>=dev-util/gdbus-codegen-2.80.5-r1
	dev-util/glib-utils
	dev-util/wayland-scanner
	gtk-doc? (
		app-text/docbook-xml-dtd:4.1.2
		dev-util/gi-docgen
	)
	>=sys-devel/gettext-0.19.8
	virtual/pkgconfig
	test? ( sys-apps/dbus )
"
PDEPEND="
	gnome? ( x11-themes/adwaita-icon-theme )
	previewer? ( >=gnome-extra/sushi-0.1.9 )
	>=gnome-base/gvfs-1.14[gtk(+)]
" # Need gvfs[gtk] for recent:/// support; always built (without USE=gtk) since gvfs-1.34

PATCHES=(
	"${FILESDIR}"/43.0-optional-gstreamer.patch # Allow controlling audio-video-properties build
)

src_prepare() {
	default
	xdg_environment_reset

	# Disable -Werror
	sed -e '/-Werror=/d' -i meson.build || die

	if ! use X; then
		# Prevent libgxdp from picking up gtk4-x11"
		sed -i -e "s/dependency('gtk4-x11', required: false)/disabler()/" \
			subprojects/libgxdp/src/meson.build || die
	fi
}

src_configure() {
	use X || append-cppflags -DGENTOO_GTK_HIDE_X11

	local emesonargs=(
		$(meson_use gtk-doc docs)
		-Dextensions=true # image file properties, also required for -Dgstreamer=true
		$(meson_use introspection)
		$(meson_feature selinux)
		$(meson_feature cloudproviders)
		-Dtests=$(usex test headless none)

		$(meson_use gstreamer) # gstreamer audio-video-properties extension
	)
	meson_src_configure
}

src_install() {
	meson_src_install

	if use previewer; then
		greadme_stdin <<-'EOF'
			nautilus uses gnome-extra/sushi to preview media files.
			To activate the previewer, select a file and press space; to
			close the previewer, press space again.
		EOF
	fi

	if use gtk-doc; then
		mkdir -p "${ED}"/usr/share/gtk-doc/html/ || die
		mv "${ED}"/usr/share/doc/${PN} "${ED}"/usr/share/gtk-doc/html/ || die
	fi
}

src_test() {
	# GIO_USE_VOLUME_MONITOR=unix due to https://gitlab.gnome.org/GNOME/gvfs/-/issues/629#note_1467280
	GIO_USE_VOLUME_MONITOR=unix XDG_SESSION_TYPE=x11 virtx \
		dbus-run-session meson test -C "${BUILD_DIR}" --print-errorlogs || die
}

pkg_preinst() {
	xdg_pkg_preinst
	use previewer && greadme_pkg_preinst
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update

	if use previewer; then
		greadme_pkg_postinst
	else
		elog "To preview media files, emerge nautilus with USE=previewer"
	fi
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
