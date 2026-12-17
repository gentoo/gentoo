# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

DESCRIPTION="Pi-hole Dashboard for stats and more"
HOMEPAGE="https://pi-hole.net/"
SRC_URI="https://github.com/pi-hole/web/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/web-${PV}"

LICENSE="EUPL-1.2 MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~x86"

RDEPEND="acct-group/pihole
	acct-user/pihole
	>=net-dns/pihole-ftl-6.9"

src_install() {
	insinto /var/www/html/admin
	doins *.lp LICENSE
	doins -r img scripts style vendor
	insinto /usr/share/pihole
	newins - .web_version <<< "WEB_VERSION=v${PV}"
	dodoc README.md CONTRIBUTING.md
}

pkg_postinst() {
	cat "${EROOT}"/usr/share/pihole/.*_version >"${T}/versions" \
		&& chown pihole:pihole "${T}/versions" \
		&& mv "${T}/versions" "${EROOT}/var/lib/pihole/" \
		|| ewarn "Failed to update versions file"
}
