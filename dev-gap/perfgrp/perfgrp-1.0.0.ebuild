# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit gap-pkg

MY_P="PerfGrp-${PV}"
DESCRIPTION="The GAP Perfect Groups Library"
HOMEPAGE="https://gap-packages.github.io/perfgrp/"
SRC_URI="https://github.com/gap-packages/perfgrp/releases/download/v${PV}/${MY_P}.tar.gz"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64 ~riscv"

# dev-gap/smallgrp is not implicitly present, since dev-gap/perfgrp is
# also a "required" GAP package.
BDEPEND="test? ( dev-gap/atlasrep dev-gap/smallgrp )"

PATCHES=( "${FILESDIR}/perfgrp-1.0.0-load-smallgrp-in-test.patch" )

GAP_PKG_EXTRA_INSTALL=( data )
gap-pkg_enable_tests
