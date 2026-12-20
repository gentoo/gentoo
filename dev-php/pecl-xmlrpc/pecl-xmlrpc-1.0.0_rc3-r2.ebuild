# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI="8"

PHP_EXT_NAME="xmlrpc"
PHP_EXT_INI="yes"
PHP_EXT_ZENDEXT="no"

USE_PHP="php8-2 php8-3 php8-4 php8-5"
PHP_EXT_PECL_FILENAME="${PN/pecl-/}-${PV/_rc/RC}.tgz"
PHP_EXT_S="${WORKDIR}/${PHP_EXT_PECL_FILENAME%.tgz}"

inherit php-ext-pecl-r3

DESCRIPTION="Functions to write XML-RPC servers and clients"
S="${PHP_EXT_S}"
LICENSE="PHP-3.01"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="examples test"
RESTRICT="!test? ( test )"

src_prepare() {
	rm tests/bug74975.phpt || die # Test relies on deprecated PHP functionality.
	rm tests/bug45556.phpt || die # Error message changed, breaking the test.

	php-ext-source-r3_src_prepare
}
