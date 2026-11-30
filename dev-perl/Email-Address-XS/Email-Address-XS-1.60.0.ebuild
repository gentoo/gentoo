# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DIST_AUTHOR=PALI
DIST_VERSION=1.06
inherit perl-module

DESCRIPTION="Parse and format RFC 2822 email addresses and groups"

LICENSE="|| ( Artistic GPL-1+ ) MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~hppa ~loong ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86 ~x64-macos ~x64-solaris"

BDEPEND="${RDEPEND}
	>=virtual/perl-ExtUtils-MakeMaker-6.680.0
"
