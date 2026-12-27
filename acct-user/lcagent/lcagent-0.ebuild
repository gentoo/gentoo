# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-user

DESCRIPTION="User for lcagent"
ACCT_USER_ID=569
ACCT_USER_GROUPS=( lcagent )
ACCT_USER_HOME="/var/lib/lcagent"
ACCT_USER_HOME_PERMS=0700

acct-user_add_deps
