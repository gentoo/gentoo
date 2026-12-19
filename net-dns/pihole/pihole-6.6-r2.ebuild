# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit optfeature readme.gentoo-r1 shell-completion systemd

DESCRIPTION="A black hole for Internet advertisements"
HOMEPAGE="https://pi-hole.net/"
SRC_URI="https://github.com/pi-hole/pi-hole/archive/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/pi-hole-${PV}"

LICENSE="EUPL-1.2"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~x86"
IUSE="cron"

DEPEND="acct-group/pihole
	acct-user/pihole"

# bind for dig
# iproute2 for ip and ss
# util-linux[caps] for setpriv
RDEPEND="${DEPEND}
	>=net-dns/pihole-ftl-6.9
	>=net-dns/pihole-web-6.6
	app-misc/jq
	net-dns/bind
	net-misc/curl
	sys-apps/iproute2
	sys-apps/util-linux[caps]"

PATCHES=( "${FILESDIR}/${PN}-6.6-cron.patch" )

src_prepare() {
	# Adjust paths throughout to be more in line with the FHS
	find -type f -exec sed -E -i \
		-e "s:/usr/local:${EPREFIX}/usr:g" \
		-e "s:/opt/pihole:${EPREFIX}/usr/share/${PN}:g" \
		-e "s:/etc/\\.pihole/advanced/Scripts:${EPREFIX}/usr/share/${PN}:g" \
		-e "s:/etc/pihole/(.*\\.db|versions):${EPREFIX}/var/lib/${PN}/\\1:g" \
		-e "/piholeGitDir=/s:/etc/\\.pihole:${EPREFIX}/usr/share/${PN}:" \
		-e 's:(\$\{piholeGitDir\})/advanced/Templates:\1/Templates:g' \
		'{}' + || die

	default
}

src_install() {
	dobin pihole
	exeinto /usr/share/${PN}
	doexe gravity.sh

	pushd advanced >/dev/null || die

	insinto /usr/share/${PN}
	doins Scripts/COL_TABLE
	doins -r Templates
	rm "${ED}"/usr/share/${PN}/Templates/*.sh || die
	doexe Scripts/*.sh Templates/*.sh
	newins - .core_version <<< "CORE_VERSION=v${PV}"

	# Replace unsupported scripts with a stub
	newexe - unsupported.sh <<-'EOF'
		#!/bin/bash
		echo "${BASH_SOURCE[0]##*/}: not supported"
		exit 1
		EOF
	local f
	for f in piholeCheckout uninstall update updatecheck; do
		rm -f "${ED}"/usr/share/${PN}/${f}.sh || die
		dosym unsupported.sh /usr/share/${PN}/${f}.sh
	done

	insinto /usr/share/${PN}/database_migration
	doins -r Scripts/database_migration/gravity
	exeinto /usr/share/${PN}/database_migration
	doexe Scripts/database_migration/*.sh

	systemd_newunit Templates/pihole-FTL.systemd pihole-FTL.service
	systemd_dounit \
		"${FILESDIR}"/pihole-update-gravity-db.{service,timer} \
		"${FILESDIR}"/pihole-update-macvendor-db.{service,timer}

	if use cron; then
		insinto /etc/cron.d
		newins Templates/pihole.cron pihole
	fi

	insinto /etc/logrotate.d
	newins Templates/logrotate pihole

	newbashcomp bash-completion/pihole.bash pihole

	popd >/dev/null || die

	diropts -o pihole -g pihole -m0755
	keepdir /etc/${PN} /var/lib/${PN} /var/log/${PN}

	doman manpages/pihole.8
	dodoc README.md

	local DOC_CONTENTS="\
		Pi-hole v6 ships an embedded webserver (CivetWeb) inside pihole-FTL.
		\n\nThe default admin UI listens on http://<host>:80/admin/.
		Override the listen port in /etc/pihole/pihole.toml under [webserver].
		\n\nConfiguration is in /etc/pihole/pihole.toml which is created
		by pihole-FTL on first run."
	readme.gentoo_create_doc
}

pkg_postinst() {
	cat "${EROOT}"/usr/share/pihole/.*_version >"${T}/versions" \
		&& chown pihole:pihole "${T}/versions" \
		&& mv "${T}/versions" "${EROOT}/var/lib/pihole/" \
		|| ewarn "Failed to update versions file"

	readme.gentoo_print_elog

	optfeature "hardware check (used for debugging)" sys-apps/lshw
}
