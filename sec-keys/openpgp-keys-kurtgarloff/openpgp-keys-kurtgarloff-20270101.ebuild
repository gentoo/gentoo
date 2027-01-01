# Copyright 2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

SEC_KEYS_VALIDPGPKEYS=(
	94DD1125CDFBAB48657328EFC662E1EA1C98774E:old:manual
	6669F7340D31E95EC5565490DE4F1B3A2BFFC5BF:garloff:manual,openpgp
)

inherit sec-keys

DESCRIPTION="OpenPGP key used by Kurt Garloff"
HOMEPAGE="https://www.garloff.de/"
SRC_URI+=" https://www.garloff.de/kurt/garloff.pub.asc -> ${P}.garloff.pub.asc"

SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~m68k ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"
