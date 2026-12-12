# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

SEC_KEYS_VALIDPGPKEYS=(
	'6BFAB2E3C6490B421B25C76C9C8C892F91F8E6D1:apache-creadur:manual'
	'2CE6302B944F8492CA763FF3843DDB767188601C:apache-creadur:manual'
	'597C729B02371932E77CB9D5EDB8C082A6EE6908:apache-creadur:manual'
	'B920D295BF0E61CB4CF0896C33CD6733AF5EC452:apache-creadur:manual'
	'D2B925088C499FFB0B6919561E174A7D532C950E:apache-creadur:manual'
	'EA6141E8E49E560C224B2F74D5334E75B1313DE2:apache-creadur01:manual,ubuntu'
)

inherit sec-keys

DESCRIPTION="OpenPGP keys used by creadur.apache.org"
HOMEPAGE="https://creadur.apache.org"
SRC_URI+=" https://downloads.apache.org/creadur/KEYS -> ${P}-KEYS.asc"
KEYWORDS="amd64 arm64 ppc64"
