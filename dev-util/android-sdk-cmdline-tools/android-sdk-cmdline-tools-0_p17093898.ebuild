# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit greadme

DESCRIPTION="Android SDK command-line tools"
HOMEPAGE="https://developer.android.com/tools https://developer.android.com/studio#command-tools"
SRC_URI="https://dl.google.com/android/repository/commandlinetools-linux-$(ver_cut 3)_latest.zip"

S="${WORKDIR}/cmdline-tools"

LICENSE="android"
SLOT="0"
KEYWORDS="~amd64"

RESTRICT="bindist mirror strip"

DEPEND="acct-group/android"
RDEPEND="
	${DEPEND}
	dev-util/android-udev-rules
	>=virtual/jre-17:*
"
BDEPEND="app-arch/unzip"

QA_PREBUILT="opt/android-sdk/cmdline-tools/latest/bin/android"

src_install() {
	local android_sdk_dir="/opt/android-sdk"
	local target="${android_sdk_dir}/cmdline-tools/latest"

	insinto "${target}"
	doins -r lib NOTICE.txt source.properties

	exeinto "${target}/bin"
	doexe bin/*

	# Members of the android group manage the SDK via sdkmanager.
	fowners -R root:android "${android_sdk_dir}"
	fperms -R g+w "${android_sdk_dir}"

	newenvd - "80${PN}" <<-EOF
	PATH="${EPREFIX}${target}/bin"
	ANDROID_HOME="${EPREFIX}${android_sdk_dir}"
	EOF

	greadme_stdin <<-EOF
	Use 'sdkmanager' or 'android sdk' to download further components of
	the Android SDK, for example, the platform tools.

	You must be in the android group to manage the SDK. Run
	'gpasswd -a <USER> android', then have <USER> re-login.

	Upstream deprecated sdkmanager, which is now a wrapper around the
	Android CLI ('android'). On first use, 'android' downloads the actual
	CLI to ~/.android of the invoking user (about 275 MiB unpacked).

	The Android CLI sends usage metrics to Google, unless invoked with
	'android --no-metrics'. The sdkmanager wrapper does not set this flag.
	EOF
}
