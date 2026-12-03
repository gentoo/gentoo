# These checks need only be performed once for each package, and are thus
# confined to a single phase. Alas, portage employs an astonishingly crude
# heuristic, whereby it searches this file for the names of phases, comments
# included, and assumes that any phase so named has work to do. It then runs
# that phase serially for every package, which these read-only checks do not
# require. Ergo, one must never name a phase verbatim here. This constraint is
# satisfied below by the use of a bracket expression.
#
# Note that /bin is absent while baselayout is being installed for a stage1.

if [[ ${EBUILD_PHASE} != [s]etup || ! -e ${EROOT%/}/bin || ! -L ${EROOT%/}/etc/portage/make.profile ]]; then
	return
fi

case $(readlink -- "${EROOT%/}/etc/portage/make.profile")/ in
	*/23.0/split-usr/* | */23.0/*/split-usr/*)
		if [[ -L ${EROOT%/}/bin ]]; then
			eerror ""
			eerror "Your profile is of type split-usr, but your directories"
			eerror "on-disk are of type merged-usr."
			eerror "Please switch back to your last valid profile setting and"
			eerror "read the documentation about merged-usr and profile changes."
			eerror ""
			die "ERROR: 23.0 split-usr profile, but disk is merged-usr"
		fi
		;;
	*/23.0/*)
		if [[ ! -L ${EROOT%/}/bin ]]; then
			eerror ""
			eerror "Your profile is of type merged-usr, but your directories"
			eerror "on-disk are of type split-usr."
			eerror "Please switch back to your last valid profile setting and"
			eerror "read the documentation about merged-usr and profile changes."
			eerror ""
			die "ERROR: 23.0 merged-usr profile, but disk is split-usr"
		fi
esac
