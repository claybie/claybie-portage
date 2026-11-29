# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.99.0"

inherit cargo git-r3

DESCRIPTION="A re-write of Gentoo's smart-live-rebuild in rust."
HOMEPAGE="https://github.com/claybie/smartie"
EGIT_REPO_URI="https://github.com/claybie/smartie.git"

LICENSE="GPL-2"
SLOT="0"
RESTRICT="test"

# While dev-vcs/* packages other than "git" are technically required for full functionality, listing them as dependencies is counter-intuitive considering a) the functionality of smartie would not be desired unless such packages were already merged, and b) would pull in a large number of packages not required/desired by most users.
RDEPEND="
	dev-lang/python
	dev-vcs/git
	net-misc/curl
	sys-apps/portage
"

src_unpack() {
	git-r3_src_unpack
	cd "${S}" || die
	cargo_live_src_unpack
}

src_install() {
	dobin "$(cargo_target_dir)/smartie"
	dodoc README.md
}
