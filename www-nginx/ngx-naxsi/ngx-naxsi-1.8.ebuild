# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

MY_PN="naxsi"
NGINX_MOD_CONFIG_DIR="naxsi_src"
inherit nginx-module

DESCRIPTION="NAXSI is an open-source, high performance, low rules maintenance WAF for NGINX"
HOMEPAGE="https://github.com/wargio/naxsi"
SRC_URI="https://github.com/wargio/${MY_PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"
S=${WORKDIR}/${MY_PN}-${PV}

LICENSE="BSD-2"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

DEPEND="dev-libs/libinjection:="
RDEPEND="${DEPEND}"

src_install() {
	nginx-module_src_install
	insinto /etc/nginx/naxsi
	doins -r naxsi_rules/*
	docompress -x "/usr/share/doc/${PF}"
	dodoc -r docs/*
}
