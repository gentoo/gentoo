# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 optfeature pypi

DESCRIPTION="GUI test tool and automation framework using accessibility framework"
HOMEPAGE="https://gitlab.com/dogtail/dogtail https://pypi.org/project/dogtail/"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~loong ~ppc64 ~riscv ~x86"

RDEPEND="
	app-accessibility/at-spi2-core[introspection]
	>=dev-libs/gobject-introspection-1.82.0-r2:=
	dev-python/packaging[${PYTHON_USEDEP}]
	dev-python/pygobject:3[${PYTHON_USEDEP}]
	x11-libs/gtk+:3[introspection]
"
BDEPEND="
	>=dev-python/setuptools-scm-8[${PYTHON_USEDEP}]
"

DOCS=( CHANGES FAQ.md HERMETIC.md MAINTAINERS NEWS README.md )

# Tests require a live accessibility session/private compositor
RESTRICT="test"

src_prepare() {
	# Avoid installing a top-level 'tests' package into site-packages
	sed -i '/"tests",/d' pyproject.toml || die

	distutils-r1_src_prepare
}

pkg_postinst() {
	optfeature "DBus screenshot capture" dev-python/dasbus
	optfeature "screen resolution detection via Mutter" dev-python/dbus-python
	optfeature "cleaning up orphaned dogtail-headless processes" dev-python/psutil
	optfeature "active window geometry detection under X11" dev-python/python-xlib
	optfeature "hermetic headless Wayland test sessions" x11-wm/mutter
}
