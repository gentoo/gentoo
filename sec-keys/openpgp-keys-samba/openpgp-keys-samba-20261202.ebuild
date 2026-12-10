# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

SEC_KEYS_VALIDPGPKEYS=(
	'81F5E2832BD2545A1897B713AA99442FB680B620:samba:manual'
	'9147A339719518EE9011BCB54793916113084025:samba-library:manual'
)

inherit sec-keys

DESCRIPTION="OpenPGP keys used by the Samba project"
HOMEPAGE="https://www.samba.org/samba/download/"
SRC_URI="
	https://download.samba.org/pub/samba/samba-pubkey.asc -> ${P}.asc
"

KEYWORDS="~alpha amd64 arm arm64 ~hppa ~loong ~m68k ~mips ppc ppc64 ~riscv ~s390 ~sparc x86"
