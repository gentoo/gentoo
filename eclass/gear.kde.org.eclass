# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# @ECLASS: gear.kde.org.eclass
# @MAINTAINER:
# kde@gentoo.org
# @SUPPORTED_EAPIS: 8 9
# @PROVIDES: kde.org
# @BLURB: Support eclass for KDE Gear packages.
# @DESCRIPTION:
# This eclass extends kde.org.eclass for KDE Gear release group to assemble
# default SRC_URI for tarballs, set up git-r3.eclass for stable/master branch
# versions or restrict access to unreleased (packager access only) tarballs
# in Gentoo KDE overlay.
#
# This eclass unconditionally inherits kde.org.eclass and all its public
# variables and helper functions (not phase functions) may be considered as
# part of this eclass's API.

if [[ -z ${_GEAR_KDE_ORG_ECLASS} ]]; then
_GEAR_KDE_ORG_ECLASS=1

case ${EAPI} in
	8|9) ;;
	*) die "${ECLASS}: EAPI ${EAPI:-0} not supported" ;;
esac

# @ECLASS_VARIABLE: KDE_PV_UNRELEASED
# @INTERNAL
# @DESCRIPTION:
# For proper description see kde.org.eclass manpage.
KDE_PV_UNRELEASED=( )

inherit kde.org

HOMEPAGE="https://apps.kde.org/"

# @ECLASS_VARIABLE: KDE_ORG_SCHEDULE_URI
# @INTERNAL
# @DESCRIPTION:
# For proper description see kde.org.eclass manpage.
KDE_ORG_SCHEDULE_URI+="/KDE_Gear_${PV:0:5}_Schedule"

# @ECLASS_VARIABLE: _KDE_SRC_URI
# @INTERNAL
# @DESCRIPTION:
# Helper variable to construct release group specific SRC_URI.
_KDE_SRC_URI="mirror://kde/"

if [[ ${KDE_BUILD_TYPE} == live ]]; then
	if [[ ${PV} == ??.??.49.9999 ]]; then
		EGIT_BRANCH="release/$(ver_cut 1-2)"
	fi
elif [[ -z ${KDE_ORG_COMMIT} ]]; then
	case ${PV} in
		??.??.[6-9]? )
			_KDE_SRC_URI+="unstable/release-service/${PV}/src/"
			RESTRICT+=" mirror"
			;;
		*) _KDE_SRC_URI+="stable/release-service/${PV}/src/" ;;
	esac

	SRC_URI="${_KDE_SRC_URI}${KDE_ORG_TAR_PN}-${PV}.tar.xz"
fi

# list of applications ported to KF6 having to block SLOT=5; TODO: drop on 2026-09-01
if $(ver_test -gt 24.01.75) && $(ver_test -lt 26.08.1); then
	case ${PN} in
		akonadi | \
		akonadi-calendar | \
		akonadi-contacts | \
		akonadi-import-wizard | \
		akonadi-mime | \
		akonadi-search | \
		akonadiconsole | \
		akregator | \
		calendarjanitor | \
		calendarsupport | \
		eventviews | \
		grantlee-editor | \
		grantleetheme | \
		incidenceeditor | \
		kaddressbook | \
		kcalutils | \
		kdepim-addons | \
		kdepim-runtime | \
		kidentitymanagement | \
		kimap | \
		kldap | \
		kmail | \
		kmail-account-wizard | \
		kmailtransport | \
		kmime | \
		konsolekalendar | \
		kontact | \
		kontactinterface | \
		korganizer | \
		kpimtextedit | \
		ksmtp | \
		libgravatar | \
		libkdepim | \
		libksieve | \
		libktnef | \
		mailcommon | \
		mailimporter | \
		mbox-importer | \
		merkuro | \
		messagelib | \
		pim-data-exporter | \
		pim-sieve-editor | \
		pimcommon | \
		zanshin)
			RDEPEND+=" !${CATEGORY}/${PN}:5" ;;
		*) ;;
	esac
fi

# list of applications ported to KF6 post-24.02 having to block SLOT=5
if $(ver_test -gt 24.04.75); then
	case ${PN} in
		audex | \
		kio-perldoc | \
		kolourpaint | \
		signon-kwallet-extension)
			RDEPEND+=" !${CATEGORY}/${PN}:5" ;;
		*) ;;
	esac
fi

# list of applications ported to KF6 post-24.05 having to block SLOT=5
if $(ver_test -gt 24.07.75); then
	case ${PN} in
		k3b | \
		kde-dev-scripts | \
		kdevelop | \
		kdevelop-php | \
		kdevelop-python | \
		kgraphviewer | \
		kimagemapeditor | \
		kmplot | \
		kompare | \
		krdc | \
		libkomparediff2 | \
		lokalize | \
		massif-visualizer | \
		poxml | \
		skanlite)
			RDEPEND+=" !${CATEGORY}/${PN}:5" ;;
		*) ;;
	esac
fi

# list of applications ported to KF6 post-24.08 having to block SLOT=5
if $(ver_test -gt 24.11.75); then
	case ${PN} in
		cantor | \
		kalzium | \
		kmix | \
		kwave | \
		marble | \
		minuet | \
		step)
			RDEPEND+=" !${CATEGORY}/${PN}:5" ;;
		*) ;;
	esac
fi

# list of applications ported to KF6 post-25.04 having to block SLOT=5
if $(ver_test -gt 25.07.50); then
	case ${PN} in
		artikulate | \
		kamoso | \
		kig | \
		kqtquickcharts | \
		ktouch)
			RDEPEND+=" !${CATEGORY}/${PN}:5" ;;
		*) ;;
	esac
fi

# list of applications ported to KF6 post-25.08 having to block SLOT=5
if $(ver_test -gt 25.11.50); then
	case ${PN} in
		rocs | \
		umbrello)
			RDEPEND+=" !${CATEGORY}/${PN}:5" ;;
		*) ;;
	esac
fi

fi
