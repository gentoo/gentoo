# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )
PYTHON_REQ_USE="ncurses(+)"

inherit distutils-r1 optfeature xdg

DESCRIPTION="Console XMPP client that looks like most famous IRC clients"
HOMEPAGE="https://poez.io/ https://codeberg.org/poezio/poezio"
LICENSE="GPL-3+"
SLOT="0"

if [[ "${PV}" == "9999" ]]; then
	EGIT_REPO_URI="https://codeberg.org/poezio/poezio.git"
	inherit git-r3
else
	inherit pypi
	KEYWORDS="~amd64"
fi

RDEPEND="
	dev-python/pyasn1-modules[${PYTHON_USEDEP}]
	dev-python/pyasn1[${PYTHON_USEDEP}]
	>=dev-python/slixmpp-1.14.0[${PYTHON_USEDEP}]
"
# setup.py uses pkg-config to locate Python.h
BDEPEND="
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/poezio-0.17-Do-not-install-man-pages-and-files-in-usr-share.patch"
)

EPYTEST_PLUGINS=()
distutils_enable_tests pytest
distutils_enable_sphinx doc/source dev-python/slixmpp

python_prepare_all() {
	distutils-r1_python_prepare_all

	# Delete unmaintained plugin which requires an excessive external dep
	rm plugins/mpd_client.py || die

	# autodoc imports poezio and its plugins from ${S}, where the C extension
	# is not available. Also avoid depending on optional plugin dependencies.
	cat >> doc/source/conf.py <<-EOF || die

		autodoc_mock_imports = ['poezio.poopt', 'pyinotify', 'qrcode']
	EOF
}

# Poezio provides its own Python C extension 'poopt', which needs to be
# correctly discovered to run the tests. See
# https://projects.gentoo.org/python/guide/test.html#importerrors-for-c-extensions
python_test() {
	cd "${T}" || die
	epytest "${S}"/test
}

python_install_all() {
	distutils-r1_python_install_all

	doman data/poezio.1 data/poezio_logs.1
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "avatar support" dev-python/pillow
	optfeature "QR code plugin" dev-python/qrcode
	optfeature "screen autoaway support" dev-python/pyinotify
	optfeature "syntax highlighting" dev-python/pygments
}
