# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )
DISTUTILS_USE_PEP517=setuptools

inherit distutils-r1 xdg

DESCRIPTION="Modernize the DisplayCAL code including Python 3 support"
HOMEPAGE="https://github.com/eoyilmaz/displaycal-py3"

MY_PN="DisplayCAL"
MY_P="${MY_PN}-${PV}"
MY_COMMIT="4898080f1e349ce60da37c6f9b83b3910960eb6a"
SRC_URI="https://github.com/eoyilmaz/displaycal-py3/archive/${MY_COMMIT}.tar.gz -> ${MY_P}.tar.gz"

LICENSE="GPL-3"

SLOT="0"
KEYWORDS="~amd64"

RESTRICT="test"

PATCHES=(
	# https://github.com/eoyilmaz/displaycal-py3/pull/918
	"${FILESDIR}"/${P}-spdx-license.patch
	# https://github.com/eoyilmaz/displaycal-py3/pull/919
	"${FILESDIR}"/${P}-pep517-setup-py.patch
	# https://github.com/eoyilmaz/displaycal-py3/pull/921
	"${FILESDIR}"/${P}-drop-duplicated-metadata.patch
	# https://github.com/eoyilmaz/displaycal-py3/pull/1026
	"${FILESDIR}"/${P}-pyglet-no-gstreamer.patch
	# https://github.com/eoyilmaz/displaycal-py3/pull/1101
	"${FILESDIR}"/${P}-xrandr-edid-output-name.patch
	# https://github.com/eoyilmaz/displaycal-py3/pull/1102
	"${FILESDIR}"/${P}-nonblocking-xdg-open.patch
	# https://github.com/eoyilmaz/displaycal-py3/pull/1124
	"${FILESDIR}"/${P}-colord-gio-not-found-exception.patch
	# https://github.com/eoyilmaz/displaycal-py3/pull/1125
	"${FILESDIR}"/${P}-wheel-duplicate-scripts.patch
)

RDEPEND="
	dev-python/certifi[${PYTHON_USEDEP}]
	dev-python/dbus-python[${PYTHON_USEDEP}]
	dev-python/defusedxml[${PYTHON_USEDEP}]
	dev-python/distro[${PYTHON_USEDEP}]
	dev-python/numpy[${PYTHON_USEDEP}]
	dev-python/pillow[${PYTHON_USEDEP}]
	dev-python/protobuf[${PYTHON_USEDEP}]
	dev-python/psutil[${PYTHON_USEDEP}]
	dev-python/pychromecast[${PYTHON_USEDEP}]
	>=dev-python/pyglet-2.1.6[${PYTHON_USEDEP}]
	dev-python/pyyaml[${PYTHON_USEDEP}]
	dev-python/requests[${PYTHON_USEDEP}]
	dev-python/send2trash[${PYTHON_USEDEP}]
	>=dev-python/wxpython-4.2.2[${PYTHON_USEDEP}]
	dev-python/zeroconf[${PYTHON_USEDEP}]
	>=media-gfx/argyllcms-3.3.0
	x11-apps/xrandr
	x11-libs/libX11
	x11-libs/libXrandr
"

src_unpack() {
	default
	# Upstream build system is very sensitive to the build folder name
	mv "${WORKDIR}/${PN}-${MY_COMMIT}" "${S}" || die
}

src_prepare() {
	# Remove x-world MIME
	sed -i 's|x-world/x-vrml;||g' \
		misc/displaycal-vrml-to-x3d-converter.desktop || die

	distutils-r1_src_prepare
}

src_install() {
	distutils-r1_src_install

	# Use Gentoo package name for doc folder
	mv "${ED}/usr/share/doc/${MY_P}" "${ED}/usr/share/doc/${PF}" || die
}
