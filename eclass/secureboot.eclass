# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# @ECLASS: secureboot.eclass
# @MAINTAINER:
# Nowa Ammerlaan <nowa@gentoo.org>
# @AUTHOR:
# Author: Nowa Ammerlaan <nowa@gentoo.org>
# @SUPPORTED_EAPIS: 7 8
# @BLURB: A small eclass to sign efi files for Secure Boot
# @DESCRIPTION:
# Eclass for packages that install .efi files. A use flag and two user
# variables allow signing these .efi files for use on systems with Secure Boot
# enabled.
#
# Signing the files during emerge ensures that any tooling that actually
# installs the bootloaders and kernels to ESP always uses a signed version.
# This prevents Secure Boot from accidentally breaking when upgrading the
# kernel or the bootloader.
#
# Example use
# @CODE
# src_install() {
# 	default
# 	secureboot_sign_efi_file in.efi out.efi.signed
# }
# @CODE
#
# Or
# @CODE
# src_install() {
# 	default
# 	secureboot_auto_sign
# }
# @CODE
#
# Some tools will automatically detect and use EFI executables with the .signed
# suffix. For tools that do not do this the --in-place argument for
# secureboot_auto_sign can be used to ensure that the signed version is used.

case ${EAPI} in
	7|8) ;;
	*) die "${ECLASS}: EAPI ${EAPI:-0} not supported" ;;
esac

IUSE="secureboot"
BDEPEND="
	secureboot? (
		app-crypt/sbsigntools
		dev-libs/openssl
	)
"

# @ECLASS_VARIABLE: SECUREBOOT_SIGN_CERT
# @USER_VARIABLE
# @DEFAULT_UNSET
# @DESCRIPTION:
# Used with USE=secureboot.  Should be set to the path of the public
# key certificate in PEM format to use.
# If unspecified the SECUREBOOT_SIGN_KEY is assumed to also contain the
# certificate belonging to it.

# @ECLASS_VARIABLE: SECUREBOOT_SIGN_KEY
# @USER_VARIABLE
# @DEFAULT_UNSET
# @DESCRIPTION:
# Used with USE=secureboot.  Should be set to the path of the private
# key in PEM format to use, or a PKCS#11 URI.  With OpenSSL 4, PKCS#11
# URIs require dev-libs/pkcs11-provider.
# If unspecified the following locations are tried in order:
# - /etc/portage/secureboot.pem
# - /var/lib/sbctl/keys/db/db.{key,pem} (from app-crypt/sbctl)
# - the MODULES_SIGN_KEY (and MODULES_SIGN_CERT if set)
# - the contents of CONFIG_MODULE_SIG_KEY in the current kernel
# If none of these exist, a new key will be generated at
# /etc/portage/secureboot.pem.

# @ECLASS_VARIABLE: SECUREBOOT_SIGN_TOOL
# @USER_VARIABLE
# @DESCRIPTION:
# Used with USE=secureboot.  May be set to a signing tool to use when
# signing EFI files.
#
# Valid values: sbsign,systemd-sbsign
#
# Default if unset: sbsign
: "${SECUREBOOT_SIGN_TOOL:=sbsign}"

# @ECLASS_VARIABLE: SECUREBOOT_SIGN_GNUPGHOME
# @USER_VARIABLE
# @DEFAULT_UNSET
# @DESCRIPTION:
# Used with USE=secureboot and a PKCS#11 SECUREBOOT_SIGN_KEY provided
# by a module that talks to gpg-agent, such as app-crypt/scute.  Can be
# set to the GnuPG home directory of a gpg-agent that the user started
# before the build.  The agent keeps the token unlocked, so the PIN is
# only entered once instead of once per signing process.
#
# The eclass exports it as GNUPGHOME and allows writes to it in the
# sandbox.  Signing in pkg_setup and src_install runs as root, so the
# agent must be reachable for root, either by running it as root with
# this home directory, or via an Assuan socket redirection file named
# S.gpg-agent in this directory.  kernel-build.eclass also signs the
# in-tree modules in src_test, which runs as the portage user with
# FEATURES=userpriv; the agent must then be reachable for that user
# too, and the directory writable by it, as gpgsm takes lock files
# there.
#
# While the token is unlocked, any process that can reach the agent can
# sign without entering the PIN.  scute also sends "SCD LEARN --force"
# to the agent, which may rewrite the agent's card stubs, so a dedicated
# agent is preferable to the user's own one.
#
# Default if unset: MODULES_SIGN_GNUPGHOME
: "${SECUREBOOT_SIGN_GNUPGHOME:=${MODULES_SIGN_GNUPGHOME}}"

if [[ -z ${_SECUREBOOT_ECLASS} ]]; then
_SECUREBOOT_ECLASS=1

inherit linux-info

# @FUNCTION: _secureboot_check_keypair
# @USAGE: <key> <cert>
# @INTERNAL
# @DESCRIPTION:
# Check that <key>, a PEM file or PKCS#11 URI, and the PEM certificate
# <cert> exist and belong together.  Compares public keys instead of
# signing anything, which would cost a PIN or touch on a hardware token.
_secureboot_check_keypair() {
	local key=${1} cert=${2} key_args=() key_pub cert_pub

	if [[ ${key} == pkcs11:* ]]; then
		# OpenSSL 4 removed the ENGINE API
		if has_version -b ">=dev-libs/openssl-4"; then
			# Load default first: without a property query, OpenSSL uses
			# the first registered implementation, and pkcs11-provider
			# also offers digests if the PKCS#11 module does, which would
			# route hashing through the module.
			key_args=( -provider default -provider pkcs11 )
		else
			key_args=( -engine pkcs11 -inform ENGINE )
		fi
	else
		# Without it, pkey also accepts DER, which signing tools reject
		key_args=( -inform PEM )
	fi

	# Re-encode with the default provider only: pkcs11-provider exports
	# PKCS#1 instead of SubjectPublicKeyInfo, and libp11's ENGINE may
	# print diagnostics to stdout, which the PEM reader skips.
	key_pub=$(openssl pkey "${key_args[@]}" -in "${key}" -pubout |
		openssl pkey -pubin -pubout) || return 1
	cert_pub=$(openssl x509 -inform PEM -in "${cert}" -noout -pubkey) || return 1
	[[ ${key_pub} == "${cert_pub}" ]]
}

# @FUNCTION: _secureboot_setup_gnupghome
# @USAGE: <variable name>
# @INTERNAL
# @DESCRIPTION:
# If the named variable is set, export its value as GNUPGHOME and allow
# writes to it in the sandbox, see SECUREBOOT_SIGN_GNUPGHOME.
_secureboot_setup_gnupghome() {
	local var=${1}
	[[ -n ${!var} ]] || return 0

	[[ -d ${!var} ]] || die "${var}=${!var} is not a directory"
	export GNUPGHOME=${!var}
	# gpgsm takes lock files there; carried over into later phases
	addwrite "${GNUPGHOME}"
}

# @FUNCTION: secureboot_pkg_setup
# @DESCRIPTION:
# Checks if required user variables are set before starting the build
secureboot_pkg_setup() {
	debug-print-function ${FUNCNAME} "$@"
	use secureboot || return

	# If we are merging a binary then the files in this binary
	# are already signed, no need to check the variables.
	if [[ ${MERGE_TYPE} != binary ]]; then
		_secureboot_setup_gnupghome SECUREBOOT_SIGN_GNUPGHOME

		if [[ -z ${SECUREBOOT_SIGN_KEY} ]]; then
			# No key specified, try some usual suspects
			linux-info_pkg_setup
			local module_sig_key=
			if linux_config_exists MODULE_SIG_KEY; then
				: "$(linux_chkconfig_string MODULE_SIG_KEY)"
				module_sig_key=${_//\"}
				# Convert to absolute path if required
				if [[ ${module_sig_key} != pkcs11:* &&
					${module_sig_key} != /* ]]
				then
					module_sig_key=${KV_OUT_DIR}/${module_sig_key}
				fi
			fi

			# Check both the SYSROOT and ROOT, like linux-info.eclass
			ewarn "No Secure Boot signing key specified."
			if [[ -r ${SYSROOT}/etc/portage/secureboot.pem ]]; then
				ewarn "Using ${SYSROOT}/etc/portage/secureboot.pem as signing key"
				export SECUREBOOT_SIGN_KEY=${SYSROOT}/etc/portage/secureboot.pem
				export SECUREBOOT_SIGN_CERT=${SYSROOT}/etc/portage/secureboot.pem
			elif [[ -r ${ROOT}/etc/portage/secureboot.pem ]]; then
				ewarn "Using ${ROOT}/etc/portage/secureboot.pem as signing key"
				export SECUREBOOT_SIGN_KEY=${ROOT}/etc/portage/secureboot.pem
				export SECUREBOOT_SIGN_CERT=${ROOT}/etc/portage/secureboot.pem
			elif [[ -r ${SYSROOT}/var/lib/sbctl/keys/db/db.key &&
				-r ${SYSROOT}/var/lib/sbctl/keys/db/db.pem ]]
			then
				ewarn "Using keys maintained by app-crypt/sbctl"
				export SECUREBOOT_SIGN_KEY=${SYSROOT}/var/lib/sbctl/keys/db/db.key
				export SECUREBOOT_SIGN_CERT=${SYSROOT}/var/lib/sbctl/keys/db/db.pem
			elif [[ -r ${ROOT}/var/lib/sbctl/keys/db/db.key &&
				-r ${ROOT}/var/lib/sbctl/keys/db/db.pem ]]
			then
				ewarn "Using keys maintained by app-crypt/sbctl"
				export SECUREBOOT_SIGN_KEY=${ROOT}/var/lib/sbctl/keys/db/db.key
				export SECUREBOOT_SIGN_CERT=${ROOT}/var/lib/sbctl/keys/db/db.pem
			elif [[ -r ${MODULES_SIGN_KEY} ]]; then
				ewarn "Using the kernel module signing key"
				export SECUREBOOT_SIGN_KEY=${MODULES_SIGN_KEY}
				if [[ -r ${MODULES_SIGN_CERT} ]]; then
					export SECUREBOOT_SIGN_CERT=${MODULES_SIGN_CERT}
				else
					export SECUREBOOT_SIGN_CERT=${MODULES_SIGN_KEY}
				fi
			elif [[ -r ${KV_OUT_DIR}/certs/signing_key.x509 ]] &&
				[[ -r ${module_sig_key} || ${module_sig_key} == pkcs11:* ]]
			then
				ewarn "Using keys maintained by the kernel"
				openssl x509 \
					-in "${KV_OUT_DIR}/certs/signing_key.x509" -inform DER \
					-out "${T}/secureboot.pem" -outform PEM ||
						die "Failed to convert kernel certificate to PEM format"
				export SECUREBOOT_SIGN_KEY=${module_sig_key}
				export SECUREBOOT_SIGN_CERT=${T}/secureboot.pem
			else
				ewarn "No candidate keys found, generating a new key"
				local openssl_gen_args=(
					req -new -batch -nodes -utf8 -sha256 -days 36500 -x509
					-outform PEM -out "${SYSROOT}/etc/portage/secureboot.pem"
					-keyform PEM -keyout "${SYSROOT}/etc/portage/secureboot.pem"
					)
				if [[ -r ${KV_OUT_DIR}/certs/x509.genkey ]]; then
					openssl_gen_args+=(
						-config "${KV_OUT_DIR}/certs/x509.genkey"
					)
				elif [[ -r ${KV_OUT_DIR}/certs/default_x509.genkey ]]; then
					openssl_gen_args+=(
						-config "${KV_OUT_DIR}/certs/default_x509.genkey"
					)
				else
					openssl_gen_args+=(
						-subj '/CN=Build time autogenerated kernel key'
					)
				fi
				(
					umask 066
					openssl "${openssl_gen_args[@]}" ||
						die "Failed to generate new signing key"
					# Generate DER format key as well for easy inclusion in
					# either the UEFI dB or MOK list.
					openssl x509 \
						-in "${SYSROOT}/etc/portage/secureboot.pem" -inform PEM \
						-out "${ROOT}/etc/portage/secureboot.x509" -outform DER ||
							die "Failed to convert signing certificate to DER format"
				)
				export SECUREBOOT_SIGN_KEY=${SYSROOT}/etc/portage/secureboot.pem
				export SECUREBOOT_SIGN_CERT=${SYSROOT}/etc/portage/secureboot.pem
			fi
		elif [[ -z ${SECUREBOOT_SIGN_CERT} ]]; then
			ewarn "A SECUREBOOT_SIGN_KEY was specified but no SECUREBOOT_SIGN_CERT"
			ewarn "was set. Assuming the certificate is in the same file as the key."
			export SECUREBOOT_SIGN_CERT=${SECUREBOOT_SIGN_KEY}
		fi

		# Sanity check: fail early if key/cert in DER format or does not exist
		_secureboot_check_keypair "${SECUREBOOT_SIGN_KEY}" "${SECUREBOOT_SIGN_CERT}" ||
			die "Secure Boot signing certificate or key not found, not PEM format, or not matching."
	fi
}

# @FUNCTION: secureboot_sign_efi_file
# @USAGE: <input file> [<output file>]
# @DESCRIPTION:
# Sign a file using sbsign and the requested key/certificate.
# If the file is already signed with our key then the file is skipped.
# If no output file is specified the output file will be the same
# as the input file, i.e. the file will be overwritten.
secureboot_sign_efi_file() {
	debug-print-function ${FUNCNAME} "$@"
	use secureboot || return

	local input_file=${1}
	local output_file=${2:-${1}}

	ebegin "Signing ${input_file}"
	local return=1
	if sbverify "${input_file}" --cert "${SECUREBOOT_SIGN_CERT}" &> /dev/null; then
		ewarn "${input_file} already signed, skipping"
		return=0
	else
		# Common arguments
		local args=(
			"--output=${output_file}"
		)

		case ${SECUREBOOT_SIGN_TOOL} in
			sbsign)
				args+=(
					"--key=${SECUREBOOT_SIGN_KEY}"
					"--cert=${SECUREBOOT_SIGN_CERT}"
				)
				if [[ ${SECUREBOOT_SIGN_KEY} == pkcs11:* ]]; then
					# 0.9.5_p1 replaced --engine with --provider
					if has_version -b ">=app-crypt/sbsigntools-0.9.5_p1"; then
						# Upstream sbsign loads only the providers given,
						# which disables the implicit default provider.
						# Load it first, or pkcs11-provider may also
						# take over hashing.
						args+=( "--provider=default" "--provider=pkcs11" )
					else
						args+=( "--engine=pkcs11" )
					fi
				fi

				"${EPREFIX}/usr/bin/sbsign" "${input_file}" "${args[@]}"
			;;
			systemd-sbsign)
				args+=(
					"--private-key=${SECUREBOOT_SIGN_KEY}"
					"--certificate=${SECUREBOOT_SIGN_CERT}"
				)
				if [[ ${SECUREBOOT_SIGN_KEY} == pkcs11:* ]]; then
					# OpenSSL 4 removed the ENGINE API
					if has_version -b ">=dev-libs/openssl-4"; then
						args+=( "--private-key-source=provider:pkcs11" )
					else
						args+=( "--private-key-source=engine:pkcs11" )
					fi
				fi

				"${EPREFIX}/usr/lib/systemd/systemd-sbsign" sign "${input_file}" "${args[@]}"
			;;
			*) die "Unsupported value SECUREBOOT_SIGN_TOOL=${SECUREBOOT_SIGN_TOOL}" ;;
		esac
		return=${?}
	fi
	eend ${return} || die "Signing ${input_file} failed"
}

# @FUNCTION: secureboot_auto_sign
# @USAGE: [--in-place]
# @DESCRIPTION:
# Automatically discover and sign efi files in the image directory.
#
# By default signed files gain the .signed suffix. If the --in-place
# argument is given the efi files are replaced with a signed version in place.
secureboot_auto_sign() {
	debug-print-function ${FUNCNAME} "$@"
	use secureboot || return

	[[ ${EBUILD_PHASE} == install ]] ||
		die "${FUNCNAME[0]} can only be called in the src_install phase"

	local -a efi_execs
	mapfile -td '' efi_execs < <(
		find "${ED}" -type f \
			\( -iname '*.efi' -o -iname '*.efi32' -o -iname '*.efi64' \) \
			-print0 || die
	)
	(( ${#efi_execs[@]} )) ||
		die "${FUNCNAME[0]} was called but no efi executables were found"

	local suffix
	if [[ ${1} == --in-place ]]; then
		suffix=""
	elif [[ -n ${1} ]]; then
		die "Invalid argument ${1}"
	else
		suffix=".signed"
	fi

	for efi_exec in "${efi_execs[@]}"; do
		secureboot_sign_efi_file "${efi_exec}" "${efi_exec}${suffix}"
	done
}

fi

EXPORT_FUNCTIONS pkg_setup
