# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module systemd

DESCRIPTION="Send Prometheus Alerts to IRC using Webhooks"
HOMEPAGE="https://github.com/google/alertmanager-irc-relay"
SRC_URI="https://github.com/google/alertmanager-irc-relay/archive/v${PV}.tar.gz -> ${P}.tar.gz"
SRC_URI+=" https://github.com/gentoo-golang-dist/${PN}/releases/download/v${PV}/${P}-vendor.tar.xz"

LICENSE="Apache-2.0"
# Dependent licenses
LICENSE+=" Apache-2.0 BSD MIT"
SLOT="0"
KEYWORDS="~amd64"

src_compile() {
	ego build -mod=vendor -o bin/${PN}
}

src_test() {
	ego test -mod=vendor ./...
}

src_install() {
	dobin bin/${PN}
	einstalldocs

	newinitd "${FILESDIR}/${PN}.initd" "${PN}"
	systemd_dounit "${FILESDIR}/${PN}.service"
}
