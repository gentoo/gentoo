# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit acct-user

DESCRIPTION="User for net-dns/pihole"
ACCT_USER_ID=566
ACCT_USER_GROUPS=( pihole )

acct-user_add_deps
