# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DIST_AUTHOR=BBB
DIST_VERSION=2.018
# Parallel testing causes tests to randomly fail
DIST_TEST="do"
inherit perl-module

DESCRIPTION="Extensible, general Perl server engine"

SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"
IUSE="ipv6"

RDEPEND="
	dev-perl/IO-Multiplex
	ipv6? ( dev-perl/IO-Socket-INET6 )
"

PATCHES=(
	"${FILESDIR}/CVE-2026-124290-r1.patch"
)
