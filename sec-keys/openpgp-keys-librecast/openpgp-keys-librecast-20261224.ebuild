# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

SEC_KEYS_VALIDPGPKEYS=(
	"39F7F562C8AB9ABC8673E50AA9E4D2BEA06DF589:librecast:openpgp"
)

inherit sec-keys

DESCRIPTION="Librecast releases signing key"
HOMEPAGE="https://librecast.net/"

KEYWORDS="~alpha amd64 arm arm64 ~hppa ~loong ~m68k ~mips ppc ppc64 ~riscv ~s390 ~sparc x86"
