# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DOTNET_PKG_COMPAT="11.0"
NUGETS="
argu@6.2.5
castle.core@5.2.1
coverlet.collector@10.1.1
dotnet.reproduciblebuilds@1.2.25
fsharp.control.asyncseq@4.15.0
fsharp.core@11.0.101
humanizer.core@2.14.1
icsharpcode.decompiler@11.2.0.10050
ionide.keepachangelog.tasks@0.1.8
microsoft.applicationinsights@2.23.0
microsoft.bcl.asyncinterfaces@10.0.10
microsoft.bcl.asyncinterfaces@10.0.6
microsoft.build.framework@18.12.2
microsoft.build.locator@1.11.2
microsoft.build@18.12.2
microsoft.codeanalysis.analyzers@5.9.0
microsoft.codeanalysis.common@5.12.0
microsoft.codeanalysis.csharp.features@5.12.0
microsoft.codeanalysis.csharp.workspaces@5.12.0
microsoft.codeanalysis.csharp@5.12.0
microsoft.codeanalysis.elfie@1.0.0
microsoft.codeanalysis.features@5.12.0
microsoft.codeanalysis.scripting.common@5.12.0
microsoft.codeanalysis.visualbasic.workspaces@5.12.0
microsoft.codeanalysis.visualbasic@5.12.0
microsoft.codeanalysis.workspaces.common@5.12.0
microsoft.codeanalysis.workspaces.msbuild@5.12.0
microsoft.codeanalysis@5.12.0
microsoft.codecoverage@18.12.0
microsoft.diasymreader@2.2.10
microsoft.extensions.caching.memory@11.0.0
microsoft.extensions.configuration.binder@11.0.0
microsoft.extensions.configuration@11.0.0
microsoft.extensions.dependencyinjection@10.0.10
microsoft.extensions.dependencyinjection@11.0.0
microsoft.extensions.dependencymodel@8.0.2
microsoft.extensions.logging.configuration@11.0.0
microsoft.extensions.logging.console@11.0.0
microsoft.extensions.logging@11.0.0
microsoft.extensions.options.configurationextensions@11.0.0
microsoft.net.stringtools@18.12.2
microsoft.net.test.sdk@18.12.0
microsoft.testing.extensions.telemetry@2.4.1
microsoft.testing.extensions.trxreport.abstractions@2.4.1
microsoft.testing.extensions.vstestbridge@2.4.1
microsoft.testing.platform.msbuild@2.4.1
microsoft.testing.platform@2.4.1
microsoft.testplatform.adapterutilities@18.10.1
microsoft.testplatform.objectmodel@18.12.0
microsoft.testplatform.objectmodel@18.9.0
microsoft.testplatform.testhost@18.12.0
microsoft.visualstudio.solutionpersistence@1.0.52
nuget.frameworks@8.0.0
nunit3testadapter@6.3.1
nunit@4.6.1
system.composition.attributedmodel@10.0.10
system.composition.convention@10.0.10
system.composition.hosting@10.0.10
system.composition.runtime@10.0.10
system.composition.typedparts@10.0.10
system.composition@10.0.10
system.configuration.configurationmanager@10.0.10
system.configuration.configurationmanager@4.4.0
system.configuration.configurationmanager@4.5.0
system.diagnostics.eventlog@10.0.10
system.diagnostics.eventlog@6.0.0
system.reflection.metadataloadcontext@10.0.10
system.security.cryptography.protecteddata@10.0.10
system.security.cryptography.protecteddata@4.4.0
"

inherit dotnet-pkg

DESCRIPTION="Roslyn-based LSP language server for C#"
HOMEPAGE="https://github.com/razzmatazz/csharp-language-server/"

if [[ "${PV}" == *9999* ]] ; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/razzmatazz/${PN}"
else
	SRC_URI="https://github.com/razzmatazz/${PN}/archive/${PV}.tar.gz
		-> ${P}.gh.tar.gz"
	KEYWORDS="~amd64"
fi

SRC_URI+=" ${NUGET_URIS} "
LICENSE="MIT"
SLOT="0"
# Tests hang. Also they spin up a web server so maybe that's part of the problem.
RESTRICT="test"

DOTNET_PKG_PROJECTS=( src/CSharpLanguageServer )
DOTNET_PKG_BAD_PROJECTS=( tests/CSharpLanguageServer.Tests )
DOCS=( CHANGELOG.md README.md )

src_unpack() {
	dotnet-pkg_src_unpack

	if [[ -n "${EGIT_REPO_URI}" ]] ; then
		git-r3_src_unpack
	fi
}

src_install() {
	dotnet-pkg-base_install
	dotnet-pkg-base_dolauncher "/usr/share/${P}/CSharpLanguageServer" csharp-ls
	einstalldocs
}
