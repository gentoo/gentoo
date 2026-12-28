# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit optfeature perl-module systemd toolchain-funcs

DESCRIPTION="Hardware and software inventory tool (client)"
HOMEPAGE="http://www.ocsinventory-ng.org https://github.com/OCSInventory-NG/UnixAgent"
SRC_URI="https://github.com/OCSInventory-NG/UnixAgent/releases/download/v${PV}/Ocsinventory-Unix-Agent-${PV}.tar.gz"
S="${WORKDIR}/Ocsinventory-Unix-Agent-${PV}"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-perl/IO-Socket-SSL
	dev-perl/LWP-Protocol-https
	dev-perl/Net-IP
	dev-perl/Net-SNMP
	dev-perl/Proc-Daemon
	dev-perl/XML-NamespaceSupport
	dev-perl/XML-SAX
	dev-perl/XML-Simple
	dev-perl/libwww-perl
	sys-apps/dmidecode
	sys-apps/pciutils
	sys-apps/which
"

src_compile() {
	# Makefile.PL compiles ipdiscover directly without respecting CFLAGS/LDFLAGS
	$(tc-getCC) ${CFLAGS} ${CPPFLAGS} ${LDFLAGS} \
		resources/ipdiscover/ipdiscover.c -o ipdiscover || die

	perl-module_src_compile
	rm run-postinst || die
}

src_install() {
	perl-module_src_install

	keepdir "/var/lib/${PN}"
	keepdir "/var/log/${PN}"

	insinto /etc/ocsinventory
	doins "${FILESDIR}/${PN}.cfg"
	doins "${FILESDIR}/modules.conf"

	insinto /etc/cron.d
	newins "${FILESDIR}/${PN}.crond" ${PN}
	systemd_dounit "${FILESDIR}/${PN}".{service,timer}

	insinto /etc/logrotate.d
	doins "contrib/cron/${PN}.logrotate"
}

pkg_postinst() {
	optfeature "installed package inventory on Gentoo" app-portage/gentoolkit
	optfeature "USB device inventory" sys-apps/usbutils
	optfeature "disk model, firmware and serial number inventory" sys-apps/smartmontools
	optfeature "battery inventory" sys-power/upower
	optfeature "BMC/IPMI network interface inventory" sys-apps/ipmitool
	optfeature "CUPS printer inventory" dev-perl/Net-CUPS
	optfeature "SNMP network scanning" dev-perl/Net-Netmask
	optfeature "ICMP host discovery for SNMP scanning" net-analyzer/fping
	optfeature "ARP network discovery" net-analyzer/arp-scan
	optfeature "Nmap network discovery" "dev-perl/Nmap-Parser net-analyzer/nmap"
}
