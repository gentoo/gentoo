# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit gnome.org gnome2-utils meson vala virtualx xdg

DESCRIPTION="A calculator application for GNOME"
HOMEPAGE="https://apps.gnome.org/Calculator/"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="amd64 ~arm arm64 ~loong ~ppc ~ppc64 ~riscv ~x86"
IUSE="+introspection test"

# gtksourceview vapi definitions in dev-lang/vala itself are too old, and newer vala removes them
# altogether, thus we need them installed by gtksourceview[vala]
RDEPEND="
	>=dev-libs/glib-2.72.0:2
	dev-libs/libxml2:2=
	>=net-libs/libsoup-3.4.0:3.0
	>=dev-libs/libgee-0.20.0:0.8=
	dev-libs/mpc:=
	dev-libs/mpfr:0=
	>=gui-libs/gtk-4.17.0:4
	>=gui-libs/libadwaita-1.8_alpha:1
	>=gui-libs/gtksourceview-5.3.0:5
	introspection? ( >=dev-libs/gobject-introspection-1.82.0-r2:= )
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-libs/appstream-glib
	dev-util/blueprint-compiler
	dev-util/itstool
	>=sys-devel/gettext-0.19.8
	virtual/pkgconfig
	$(vala_depend)
	net-libs/libsoup:3.0[vala]
	gui-libs/gtksourceview:5[vala]
	gui-libs/libadwaita:1[vala]
"

src_prepare() {
	default
	vala_setup
}

PATCHES=(
	"${FILESDIR}"/${PN}-49.2-mpc-1.4.patch
	"${FILESDIR}"/${PN}-50.0-strict-aliasing.patch
)

src_configure() {
	local emesonargs=(
		-Ddisable-ui=false
		#-Dvala-version # doesn't do anything in 3.34
		$(meson_use !introspection disable-introspection)
		$(meson_use test ui-tests)
		-Dgcalc=true
		-Dgci=true
		-Dapp=true
		-Ddoc=false
	)
	meson_src_configure
}

src_test() {
	# gci-entry-controller test tries to access it
	addwrite /dev/dri
	# workaround vulkan issues inside container/chroot #987840
	GDK_DISABLE=vulkan virtx \
		meson test -C "${BUILD_DIR}" --print-errorlogs || die 'tests failed'
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
