# Copyright 2021-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit gnome2-utils greadme optfeature

# Make sure to check upstream README.md for recommendations on which branch
# to use for which Gnome shell version.
EGIT_COMMIT="7898b65c20735057faf0797f8ed056704ca55f0d"

DESCRIPTION="Keyboard-driven layer for GNOME Shell with tiling support"
HOMEPAGE="https://github.com/pop-os/shell"
SRC_URI="https://github.com/pop-os/shell/archive/${EGIT_COMMIT}.tar.gz -> ${P}.tar.gz
	https://patch-diff.githubusercontent.com/raw/pop-os/shell/pull/1830.patch -> ${P}-gnome51.patch"
S="${WORKDIR}/shell-${EGIT_COMMIT}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~ppc64"

RDEPEND="
	app-eselect/eselect-gnome-shell-extensions
	>=gnome-base/gnome-shell-46
	sys-apps/fd
"
BDEPEND="dev-lang/typescript"

PATCHES=( "${DISTDIR}/${P}-gnome51.patch" )

src_install() {
	default

	insinto /usr/share/glib-2.0/schemas
	doins schemas/org.gnome.shell.extensions.pop-shell.gschema.xml

	exeinto /usr/lib/pop-shell/scripts
	doexe scripts/configure.sh

	insinto /usr/share/gnome-control-center/keybindings
	doins keybindings/*.xml

	greadme_stdin <<-'EOF'
		To configure keybindings run /usr/lib/pop-shell/scripts/configure.sh as user
	EOF
}

pkg_postinst() {
	ebegin "Updating list of installed extensions"
	eselect gnome-shell-extensions update
	eend $?

	gnome2_schemas_update

	greadme_pkg_postinst
	optfeature "better tiling via native-window-placement" gnome-extra/gnome-shell-extensions
}

pkg_postrm() {
	ebegin "Updating list of installed extensions"
	eselect gnome-shell-extensions update
	eend $?

	gnome2_schemas_update
}
