# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools

DESCRIPTION="Long Range ZIP or Lzma RZIP optimized for compressing large files"
HOMEPAGE="https://github.com/ckolivas/lrzip"
SRC_URI="https://github.com/ckolivas/lrzip/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86 ~x64-macos ~x64-solaris"
IUSE="+jit"

RDEPEND="app-arch/bzip2
	app-arch/lz4:=
	dev-libs/lzo:2
	virtual/zlib:="
DEPEND="${RDEPEND}"
BDEPEND="dev-lang/perl"

src_prepare() {
	default

	eautoreconf
}

src_configure() {
	# JIT only exists on x86/amd64; configure forces it off elsewhere
	econf $(use_enable jit zpaq-jit)
}

src_install() {
	default
	# Don't collide with net-dialup/lrzsz and /usr/bin/lrz, bug #588206
	rm "${ED}"/usr/bin/lrz || die
	rm "${ED}"/usr/share/man/man1/lrz.* || die
}
