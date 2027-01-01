# Copyright 1999-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

inherit eapi9-ver python-single-r1 systemd

DESCRIPTION="A server software for hosting quality voice communication via the internet"
HOMEPAGE="https://www.teamspeak.com/"
SRC_URI="https://files.teamspeak-services.com/releases/server/${PV}/teamspeak3-server_linux_amd64-${PV}.tar.gz"
S="${WORKDIR}/${PN}-ts3-${PV}-linux-x86_64"

LICENSE="Apache-2.0 Boost-1.0 BSD LGPL-2.1 LGPL-3 MIT teamspeak3"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="doc mysql postgres"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RESTRICT="bindist mirror"

RDEPEND="
	acct-group/teamspeak
	acct-user/teamspeak
	postgres? ( dev-db/postgresql )
	${PYTHON_DEPS}
"
IDEPEND="${PYTHON_DEPS}"

QA_PREBUILT="
	opt/teamspeak3-server/libmariadb.so.3
	opt/teamspeak3-server/libssh.so.4
	opt/teamspeak3-server/libtsdb_mariadb.so
	opt/teamspeak3-server/libtsdb_postgresql.so
	opt/teamspeak3-server/libtsdb_sqlite3.so
	opt/teamspeak3-server/ts3server
"

src_install() {
	diropts -o teamspeak -g teamspeak
	keepdir /opt/teamspeak3-server /var/log/teamspeak3-server

	diropts
	keepdir /etc/teamspeak3-server

	touch "${ED}"/opt/teamspeak3-server/.ts3server_license_accepted || die

	exeinto /opt/teamspeak3-server
	doexe ts3server

	dodir /opt/bin
	dosym ../teamspeak3-server/ts3server /opt/bin/ts3server

	exeinto /opt/teamspeak3-server
	doexe libtsdb_sqlite3.so libssh.so.4

	insinto /opt/teamspeak3-server/serverquerydocs
	doins -r serverquerydocs/.

	insinto /opt/teamspeak3-server/sql
	doins sql/*.sql
	doins -r sql/create_sqlite

	insinto /etc/teamspeak3-server
	newins "${FILESDIR}"/ts3server.yaml tsserver.yaml

	dodoc CHANGELOG
	docinto ts3server
	dodoc doc/*.{md,txt}

	newinitd "${FILESDIR}"/teamspeak.initd-r3 teamspeak3-server
	systemd_newunit "${FILESDIR}"/teamspeak.service-r1 teamspeak3-server.service

	newenvd - 99teamspeak3-server <<- EOF
		CONFIG_PROTECT="/etc/teamspeak3-server/tsserver.yaml"
	EOF

	python_newscript ts3server_migrate.py ts3server-migrate

	if use doc; then
		docinto html
		dodoc -r doc/serverquery/.
	fi

	if use mysql; then
		insinto /etc/teamspeak3-server
		newins "${FILESDIR}"/ts3server_mariadb.yaml.sample tsserver_mariadb.yaml.sample

		exeinto /opt/teamspeak3-server
		doexe libmariadb.so.3
		doexe libtsdb_mariadb.so

		insinto /opt/teamspeak3-server/sql
		doins -r sql/create_mariadb
		doins -r sql/updates_and_fixes
	fi

	if use postgres; then
		insinto /etc/teamspeak3-server
		newins "${FILESDIR}"/ts3server_postgresql.yaml.sample tsserver_postgresql.yaml.sample

		exeinto /opt/teamspeak3-server
		doexe libtsdb_postgresql.so

		insinto /opt/teamspeak3-server/sql
		doins -r sql/create_postgresql
		doins -r sql/updates_and_fixes
	fi
}

pkg_postinst() {
	# Teamspeak Server uses now yaml instead of ini configuration.
	# It provides a script to convert the current configuration.
	if ver_replacing -lt 3.15.0; then
		local mymigargs=(
			"inifile=/etc/teamspeak3-server/ts3server.ini"
			"-o /etc/teamspeak3-server/tsserver-converted.yaml"
		)

		if [[ ! -f "/etc/teamspeak3-server/tsserver-converted.yaml" ]]; then
			ts3server-migrate ${mymigargs[*]} 1>/dev/null || die

			if ! use prefix; then
				chown --recursive teamspeak:teamspeak "${EROOT}/etc/teamspeak3-server" || die
			fi

			ewarn "Teamspeak Server uses now a YAML based configuration file"
			ewarn "instead of older provided INI configuration files."
			ewarn "Your old configuration ${EROOT}/etc/teamspeak3-server/ts3server.ini"
			ewarn "has been copy-converted to ${EROOT}/etc/teamspeak3-server/ts3server-converted.yaml."
			ewarn "Please review your new converted configuration and move it as tsserver.yaml,"
			ewarn "before your start the server."
			ewarn "You can always re-run 'ts3server-migrate' by yourself."
		fi
	fi

	elog "If you have a license,"
	elog "put it in ${EROOT}/opt/teamspeak3-server named as licensekey.dat."
	elog "Please note, that the license must be writeable by the teamspeak user,"
	elog "as it will be automatically updated every six months by the server itself."
}
