#!/bin/bash

# JabRef may need some custom options to work and look properly on certain
# systems. You can set them via the JABREF_OPTIONS environment variable.
#     -Dglass.gtk.uiScale=144dpi   scale up the UI to look better on high DPI displays
#     -Djdk.gtk.version=2          workaround for misbehaving menus, e.g. on i3wm
# You can for example run JabRef as follows:
#     JABREF_OPTIONS="-Dglass.gtk.uiScale=144dpi -Djdk.gtk.version=2" jabref
#
# JabRef requires Java 25 or newer. If JAVA_HOME is not set, the active VM is
# used when it is new enough, otherwise the first installed VM that is.

MIN_JAVA=25

if [[ -z ${JAVA_HOME} ]]; then
	ver=$(java-config -g PROVIDES_VERSION 2>/dev/null)
	if [[ ${ver%%.*} -ge ${MIN_JAVA} ]] 2>/dev/null; then
		JAVA_HOME=$(java-config -g JAVA_HOME)
	else
		for vm in /usr/share/java-config-2/vm/*; do
			ver=$(java-config --select-vm="${vm##*/}" -g PROVIDES_VERSION 2>/dev/null)
			if [[ ${ver%%.*} -ge ${MIN_JAVA} ]] 2>/dev/null; then
				JAVA_HOME=$(java-config --select-vm="${vm##*/}" -g JAVA_HOME)
				break
			fi
		done
	fi
	if [[ -z ${JAVA_HOME} ]]; then
		echo "JabRef requires Java ${MIN_JAVA} or newer, but none was found." >&2
		exit 1
	fi
fi
export JAVA_HOME

case ${0##*/} in
	jabkit) exec /usr/share/jabref/bin/jabkit "$@" ;;
	jabls) exec /usr/share/jabref/bin/jabls-cli "$@" ;;
	jabsrv) exec /usr/share/jabref/bin/jabsrv-cli "$@" ;;
	*) JABGUI_OPTS="${JABGUI_OPTS} ${JABREF_OPTIONS}" exec /usr/share/jabref/bin/jabgui "$@" ;;
esac
