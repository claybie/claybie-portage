# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.99.1"

CRATES="
	bitflags@2.13.2
	block-buffer@0.10.4
	cfg-if@1.0.5
	cpufeatures@0.2.17
	crypto-common@0.1.7
	digest@0.10.7
	errno@0.3.15
	fastrand@2.5.0
	generic-array@0.14.7
	getrandom@0.4.4
	itoa@1.0.19
	libc@0.2.192
	linux-raw-sys@0.12.1
	memchr@2.8.4
	once_cell@1.21.4
	proc-macro2@1.0.107
	quote@1.0.47
	r-efi@7.2.0
	rustix@1.1.6
	serde@1.0.230
	serde_core@1.0.230
	serde_derive@1.0.230
	serde_json@1.0.157
	sha1@0.10.7
	shell-words@1.1.1
	syn@3.0.10
	tempfile@3.27.0
	typenum@1.20.1
	unicode-ident@1.0.27
	version_check@0.9.5
	windows-link@0.2.1
	windows-sys@0.61.2
	zmij@1.0.23
"

inherit cargo

DESCRIPTION="A re-write of Gentoo's smart-live-rebuild in rust."
HOMEPAGE="https://github.com/claybie/smartie"
SRC_URI="
	https://github.com/claybie/smartie/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="GPL-2"

# Dependent crate licenses
LICENSE+="MIT Unicode-3.0"

SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

# While dev-vcs/* packages other than "git" are technically required for full functionality, listing them as dependencies is counter-intuitive considering a) the functionality of smartie would not be desired unless such packages were already merged, and b) would pull in a large number of packages not required/desired by many users.
RDEPEND="
	dev-lang/python
	dev-vcs/git
	net-misc/curl
	sys-apps/portage
"

src_install() {
	dobin "$(cargo_target_dir)/smartie"
	dodoc README.md
}
