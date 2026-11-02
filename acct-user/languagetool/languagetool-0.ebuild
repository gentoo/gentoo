# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-user

DESCRIPTION="User for Languagetool server"
ACCT_USER_ID=568
ACCT_USER_GROUPS=( "${PN}" )

acct-user_add_deps
