# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# To create the go modules tarball:
#   cd src/go
#   GOMODCACHE="${PWD}"/go-mod go mod download -modcacherw
#   tar -acf $(pwd | grep -Eo 'zabbix-[0-9.]+')-go-deps.tar.xz go-mod

EAPI=8

GO_OPTIONAL="yes"
# needed to make webapp-config dep optional
WEBAPP_OPTIONAL="yes"
inherit autotools webapp java-pkg-opt-2 systemd tmpfiles toolchain-funcs eapi9-ver go-env go-module greadme user-info

DESCRIPTION="ZABBIX is software for monitoring of your applications, network and servers"
HOMEPAGE="https://www.zabbix.com/"
SRC_URI="https://cdn.zabbix.com/${PN}/sources/stable/$(ver_cut 1-2)/${P}.tar.gz
	agent2? ( https://dev.gentoo.org/~fordfrog/distfiles/${PN}/${P}-go-deps.tar.xz )
"

LICENSE="AGPL-3"
SLOT="0/$(ver_cut 1-2)"
WEBAPP_MANUAL_SLOT="yes"
KEYWORDS="~amd64 ~arm64 ~x86"
IUSE="agent +agent2 curl frontend gnutls ipv6 java ldap libxml2 mysql odbc openipmi +openssl +postgres proxy selinux server snmp sqlite ssh static"
REQUIRED_USE="|| ( agent agent2 frontend proxy server )
	?? ( gnutls openssl )
	agent2? ( !gnutls )
	proxy? ( ^^ ( mysql postgres sqlite ) )
	server? ( ^^ ( mysql postgres ) !sqlite )
	static? ( !snmp !ssh )"

COMMON_DEPEND="
	agent? ( dev-libs/libpcre2:= )
	agent2? ( dev-libs/libpcre2:= )
	curl? ( net-misc/curl )
	gnutls? ( net-libs/gnutls:0= )
	ldap? ( net-nds/openldap:= )
	libxml2? ( dev-libs/libxml2:= )
	mysql? ( dev-db/mysql-connector-c:= )
	odbc? ( dev-db/unixODBC )
	openipmi? ( sys-libs/openipmi )
	openssl? ( dev-libs/openssl:= )
	postgres? ( dev-db/postgresql:* )
	proxy?  (
		dev-libs/libevent:=
		dev-libs/libpcre2:=
		virtual/zlib:=
	)
	server? (
		dev-libs/libevent:=
		dev-libs/libpcre2:=
		virtual/zlib:=
	)
	snmp? ( net-analyzer/net-snmp:= )
	sqlite? ( dev-db/sqlite )
	ssh? ( net-libs/libssh2 )
"

RDEPEND="${COMMON_DEPEND}
	acct-group/zabbix
	acct-user/zabbix
	java? ( >=virtual/jre-11:* )
	mysql? ( virtual/mysql )
	proxy? ( net-analyzer/fping[suid] )
	selinux? ( sec-policy/selinux-zabbix )
	server? ( net-analyzer/fping[suid] )
	frontend? (
		${WEBAPP_DEPEND}
		>=dev-lang/php-8.2:*[bcmath,ctype,gd,jpeg(+),nls,png(+),session,sockets,ssl,sysvipc,truetype,unicode,xml,xmlreader,xmlwriter]
		media-libs/gd[png]
		virtual/httpd-php:*
		mysql? ( dev-lang/php[mysqli] )
		odbc? ( dev-lang/php[odbc] )
		postgres? ( dev-lang/php[postgres] )
		sqlite? ( dev-lang/php[sqlite] )
	)
"
DEPEND="${COMMON_DEPEND}
	frontend? ( ${WEBAPP_DEPEND} )
	java? ( >=virtual/jdk-11:* )
	static? (
		dev-libs/libpcre2[static-libs]
		curl? ( net-misc/curl[static-libs] )
		gnutls? ( net-libs/gnutls[static-libs] )
		ldap? (
			=dev-libs/cyrus-sasl-2*[static-libs]
			net-libs/gnutls[static-libs]
			net-nds/openldap[static-libs]
		)
		libxml2? ( dev-libs/libxml2[static-libs] )
		mysql? ( dev-db/mysql-connector-c[static-libs] )
		odbc? ( dev-db/unixODBC[static-libs] )
		openssl? ( dev-libs/openssl[static-libs] )
		postgres? ( dev-db/postgresql:*[static-libs] )
		proxy? (
			dev-libs/libevent[static-libs]
			virtual/zlib[static-libs]
		)
		server? (
			dev-libs/libevent[static-libs]
			virtual/zlib[static-libs]
		)
		sqlite? ( dev-db/sqlite[static-libs] )
	)
"
BDEPEND="
	virtual/pkgconfig
	agent2? (
		>=dev-lang/go-1.25.12:=
		app-arch/unzip
	)
"

# go-module.eclass sets QA_FLAGS_IGNORED='.*', restrict it to the Go binary.
QA_FLAGS_IGNORED="usr/sbin/zabbix_agent2"

# upstream tests fail for agent2
RESTRICT="test"

PATCHES=(
	"${FILESDIR}/${PN}-4.0.18-modulepathfix.patch"
	"${FILESDIR}/${PN}-3.0.30-security-disable-PidFile.patch"
	"${FILESDIR}/${PN}-6.4.0-configure-sscanf.patch"
)

ZABBIXJAVA_BASE="opt/zabbix_java"

pkg_setup() {
	if use frontend; then
		webapp_pkg_setup
	fi

	java-pkg-opt-2_pkg_setup
}

src_prepare() {
	default

	# Since we patch configure.ac with e.g., ${PN}-6.4.0-configure-sscanf.patch".
	eautoreconf
}

src_configure() {
	local econf_args=(
		--with-libpcre2
		"$(use_enable agent)"
		"$(use_enable agent2)"
		"$(use_enable ipv6)"
		"$(use_enable java)"
		"$(use_enable proxy)"
		"$(use_enable server)"
		"$(use_enable static)"
		"$(use_with curl libcurl)"
		"$(use_with gnutls)"
		"$(use_with ldap)"
		"$(use_with libxml2)"
		"$(use_with mysql)"
		"$(use_with odbc unixodbc)"
		"$(use_with openipmi openipmi)"
		"$(use_with openssl)"
		"$(use_with postgres postgresql)"
		"$(use_with snmp net-snmp)"
		"$(use_with sqlite sqlite3)"
		"$(use_with ssh ssh2)"
	)

	econf "${econf_args[@]}"
}

src_compile() {
	local emake_args=(
		AR="$(tc-getAR)"
		RANLIB="$(tc-getRANLIB)"
	)

	if use agent2; then
		# Not in src_configure: tc-export PKG_CONFIG breaks m4/libxml2.m4,
		# which expects an absolute path in PKG_CONFIG.
		go-env_set_compile_environment
		# src/go/Makefile.am assigns GOOS/GOARCH from `go env`, which
		# would be exported verbatim (unexpanded) to go build.
		emake_args+=( GOOS="${GOOS}" GOARCH="${GOARCH}" )
	fi

	emake "${emake_args[@]}"
}

src_install() {
	# Must come first: webapp_src_install recursively chowns ${D}, which
	# would reset the ownership of the files installed below.
	if use frontend; then
		webapp_src_preinst
		cp -R ui/* "${D}/${MY_HTDOCSDIR}" || die
		webapp_configfile \
			"${MY_HTDOCSDIR}"/include/db.inc.php \
			"${MY_HTDOCSDIR}"/include/config.inc.php
		webapp_src_install
	fi

	local dirs=(
		/etc/zabbix
		/var/lib/zabbix
		/var/lib/zabbix/home
		/var/lib/zabbix/scripts
		/var/lib/zabbix/alertscripts
		/var/lib/zabbix/externalscripts
		/var/log/zabbix
	)

	keepdir "${dirs[@]}"

	if use server || use proxy; then
		insinto /usr/share/zabbix
		doins -r database/
		# The ClickHouse helper scripts call each other directly.
		find "${ED}"/usr/share/zabbix/database/clickhouse -name '*.sh' \
			! -name clickhouse.sh -exec chmod 0755 {} + || die
	fi

	if use server; then
		insinto /etc/zabbix
		doins conf/zabbix_server.conf
		fperms 0640 /etc/zabbix/zabbix_server.conf
		fowners root:zabbix /etc/zabbix/zabbix_server.conf

		newinitd "${FILESDIR}"/zabbix-server-r1.init zabbix-server

		dosbin src/zabbix_server/zabbix_server

		systemd_dounit "${FILESDIR}"/zabbix-server.service
		newtmpfiles "${FILESDIR}"/zabbix-server.tmpfiles zabbix-server.conf
	fi

	if use proxy; then
		insinto /etc/zabbix
		doins conf/zabbix_proxy.conf
		fperms 0640 /etc/zabbix/zabbix_proxy.conf
		fowners root:zabbix /etc/zabbix/zabbix_proxy.conf

		newinitd "${FILESDIR}"/zabbix-proxy.init zabbix-proxy

		dosbin src/zabbix_proxy/zabbix_proxy

		systemd_dounit "${FILESDIR}"/zabbix-proxy.service
		newtmpfiles "${FILESDIR}"/zabbix-proxy.tmpfiles zabbix-proxy.conf
	fi

	if use agent; then
		insinto /etc/zabbix
		doins conf/zabbix_agentd.conf
		fperms 0640 /etc/zabbix/zabbix_agentd.conf
		fowners root:zabbix /etc/zabbix/zabbix_agentd.conf

		newinitd "${FILESDIR}"/zabbix-agentd.init zabbix-agentd

		dosbin src/zabbix_agent/zabbix_agentd
		dobin \
			src/zabbix_sender/zabbix_sender \
			src/zabbix_get/zabbix_get

		systemd_dounit "${FILESDIR}"/zabbix-agentd.service
		newtmpfiles "${FILESDIR}"/zabbix-agentd.tmpfiles zabbix-agentd.conf
	fi

	if use agent2; then
		insinto /etc/zabbix
		doins src/go/conf/zabbix_agent2.conf
		fperms 0640 /etc/zabbix/zabbix_agent2.conf
		fowners root:zabbix /etc/zabbix/zabbix_agent2.conf
		keepdir /etc/zabbix/zabbix_agent2.d/plugins.d

		newinitd "${FILESDIR}"/zabbix-agent2.init zabbix-agent2

		dosbin src/go/bin/zabbix_agent2

		systemd_dounit "${FILESDIR}"/zabbix-agent2.service
		newtmpfiles "${FILESDIR}"/zabbix-agent2.tmpfiles zabbix-agent2.conf
	fi

	fowners root:zabbix /etc/zabbix
	fowners zabbix:zabbix \
		/var/lib/zabbix \
		/var/lib/zabbix/home \
		/var/lib/zabbix/scripts \
		/var/lib/zabbix/alertscripts \
		/var/lib/zabbix/externalscripts \
		/var/log/zabbix
	fperms 0750 \
		/etc/zabbix \
		/var/lib/zabbix \
		/var/lib/zabbix/home \
		/var/lib/zabbix/scripts \
		/var/lib/zabbix/alertscripts \
		/var/lib/zabbix/externalscripts \
		/var/log/zabbix

	dodoc README INSTALL NEWS ChangeLog \
		conf/zabbix_agentd.conf \
		conf/zabbix_proxy.conf \
		conf/zabbix_agentd/userparameter_examples.conf \
		conf/zabbix_agentd/userparameter_mysql.conf \
		conf/zabbix_server.conf

	if use java; then
		insinto /${ZABBIXJAVA_BASE}/bin
		doins src/zabbix_java/bin/zabbix-java-gateway-"${PV}".jar
		insinto /${ZABBIXJAVA_BASE}/lib
		doins \
			src/zabbix_java/lib/*.jar \
			src/zabbix_java/lib/logback.xml \
			src/zabbix_java/lib/logback-console.xml
		newinitd "${FILESDIR}"/zabbix-jmx-proxy-r1.init zabbix-jmx-proxy
		newconfd "${FILESDIR}"/zabbix-jmx-proxy-r1.conf zabbix-jmx-proxy
	fi

	if use server || use proxy; then
		greadme_stdin --append <<-EOF
		You may need to configure your database for Zabbix if you have not
		already done so. The database schemas can be found in
		/usr/share/zabbix/database.

		EOF
	fi

	if use agent || use agent2 || use server || use proxy; then
		greadme_stdin --append <<-EOF
		You may need to add these lines to /etc/services:

		zabbix-agent     10050/tcp Zabbix Agent
		zabbix-agent     10050/udp Zabbix Agent
		zabbix-trapper   10051/tcp Zabbix Trapper
		zabbix-trapper   10051/udp Zabbix Trapper

		EOF
	fi

	if use java; then
		greadme_stdin --append <<-EOF
		Since Zabbix 8.0, the Java gateway only accepts connections from
		127.0.0.1 and ::1 by default. Set SERVER in
		/etc/conf.d/zabbix-jmx-proxy to allow other servers or proxies.
		EOF
	fi
}

pkg_preinst() {
	java-pkg-opt-2_pkg_preinst
	greadme_pkg_preinst
}

pkg_postinst() {
	greadme_pkg_postinst

	if use server || use proxy ; then
		local zabbix_homedir=$(egethome zabbix)
		if [[ -n ${zabbix_homedir} && ${zabbix_homedir} != /var/lib/zabbix/home ]]; then
			ewarn
			ewarn "The user 'zabbix' should have its homedir changed"
			ewarn "to /var/lib/zabbix/home if you want to use"
			ewarn "custom alert scripts."
			ewarn
			ewarn "A real homedir might be needed for configfiles"
			ewarn "for custom alert scripts."
			ewarn
			ewarn "To change the homedir use:"
			ewarn "  usermod -d /var/lib/zabbix/home zabbix"
			ewarn
		fi

		if ver_replacing -lt 8.0; then
			ewarn
			ewarn "You are upgrading to Zabbix ${PV}."
			ewarn "The server and proxy upgrade the database schema on their first"
			ewarn "start. Back up your database before starting them."
			ewarn
			ewarn "Zabbix 8.0 supports PostgreSQL >= 15 (TimescaleDB >= 2.20),"
			ewarn "MySQL >= 8.4 and MariaDB >= 10.11. It refuses to start on"
			ewarn "PostgreSQL < 13, MySQL < 8.0.42 and MariaDB < 10.5."
			ewarn
			ewarn "See the upgrade notes before upgrading:"
			ewarn "https://www.zabbix.com/documentation/8.0/en/manual/installation/upgrade_notes_800"
			ewarn
		fi
	fi

	if use server; then
		tmpfiles_process zabbix-server.conf
	fi

	if use proxy; then
		tmpfiles_process zabbix-proxy.conf
	fi

	if use agent; then
		tmpfiles_process zabbix-agentd.conf
	fi

	if use agent2; then
		tmpfiles_process zabbix-agent2.conf
	fi

	if use frontend; then
		webapp_pkg_postinst
	fi
}

pkg_prerm() {
	if use frontend; then
		webapp_pkg_prerm
	fi
}
