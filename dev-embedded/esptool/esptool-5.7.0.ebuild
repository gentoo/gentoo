# Copyright 2021-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# original project states python3_15 compatibility but gentoo RDEPENDS are not ready yet
PYTHON_COMPAT=( python3_{12..14} )
DISTUTILS_USE_PEP517=setuptools
DISTUTILS_SINGLE_IMPL=1

inherit distutils-r1 eapi9-ver

DESCRIPTION="Serial utility for flashing and interacting with Espressif ESP8266 and ESP32"
HOMEPAGE="https://github.com/espressif/esptool"
SRC_URI="https://github.com/espressif/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~riscv ~x86"

RDEPEND="
	$(python_gen_cond_dep '
		dev-python/bitstring[${PYTHON_USEDEP}]
		dev-python/cryptography[${PYTHON_USEDEP}]
		dev-python/esp-pylib[${PYTHON_USEDEP}]
		dev-python/intelhex[${PYTHON_USEDEP}]
		dev-python/pyserial[${PYTHON_USEDEP}]
		dev-python/pyyaml[${PYTHON_USEDEP}]
		dev-python/reedsolo[${PYTHON_USEDEP}]
		dev-python/rich-click[${PYTHON_USEDEP}]
	')
"
BDEPEND="
	$(python_gen_cond_dep '
		dev-python/wheel[${PYTHON_USEDEP}]
		test? (
			dev-python/pyelftools[${PYTHON_USEDEP}]
		)
	')
"
PATCHES=( "${FILESDIR}/pytest-option-remove.patch" )

EPYTEST_PLUGINS=( )
EPYTEST_DESELECT=(
	# need real hardware connected
	test/test_esptool.py
	# need network
	test/test_uf2_ids.py
)
distutils_enable_tests pytest

src_prepare() {
	default

	# test_espsecure_hsm.py needs setup of a "Soft HSM" or real hardware. remove.
	rm test/test_espsecure_hsm.py || die
}

pkg_postinst() {
	if ver_replacing -lt 4; then
		ewarn "${P} - new 4.x release with breaking changes:"
		ewarn "  - Public API has been defined by limiting access to internals that have been refactored into multiple source files"
		ewarn "  - If active security features are detected, the default behavior changes to prevent unintentional bricking"
		ewarn "  - Flash parameters in an image header can now be changed only when no SHA256 digest is appended"
		ewarn "  - The ESP8684 alias has been removed, ESP32-C2 has to be used"
		ewarn "  - Megabit flash sizes have been deprecated, use megabyte units from now on"
	fi
	if ver_replacing -lt 5; then
		ewarn "${P} - new 5.x release with breaking changes:"
		ewarn "  - The .py suffix is deprecated for the following scripts:"
		ewarn "  - esptool"
		ewarn "  - espefuse"
		ewarn "  - espsecure"
		ewarn "  - esp_rfc2217_server"
		ewarn "  - execute-scripts command is removed"
		ewarn ""
		ewarn "The official announcement of the changes can be found here: https://developer.espressif.com/blog/2025/04/esptool-v5/"
	fi
}
