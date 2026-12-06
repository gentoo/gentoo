# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit acct-user

DESCRIPTION="User for net-misc/taskchampion-sync-server"
ACCT_USER_ID=567
ACCT_USER_GROUPS=( taskchampion )
ACCT_USER_HOME=/var/lib/taskchampion-sync-server
ACCT_USER_HOME_PERMS=0700

acct-user_add_deps
