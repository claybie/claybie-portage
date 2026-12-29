# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.99.1"

CRATES="
"

inherit cargo desktop shell-completion systemd xdg

DESCRIPTION="AMD Ryzen SMU control and telemetry CLI, TUI and GUI"
HOMEPAGE="https://github.com/brauliobo/zensmu"
SRC_URI="
	https://github.com/brauliobo/zensmu/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	https://github.com/claybie/claybie-portage/releases/download/${P}/${P}-crates.tar.xz
	${CARGO_CRATE_URIS}
"

LICENSE="MIT"

# Dependent crate licenses
LICENSE+="
	Apache-2.0 BSD-2 BSD Boost-1.0 CC0-1.0 ISC MIT OFL-1.1
	UbuntuFontLicense-1.0 Unicode-3.0 ZLIB
"

SLOT="0"
KEYWORDS="~amd64"
IUSE="+gui systemd"

RDEPEND="
	app-admin/ryzen_smu
	gui? (
		sys-auth/polkit
		media-libs/libglvnd
		dev-libs/wayland
		x11-libs/libxkbcommon
		x11-libs/libX11
		x11-libs/libxcb
		x11-libs/libXcursor
		x11-libs/libXi
		x11-libs/libXrandr
	)
"

DEPEND="${RDEPEND}"

BDEPEND="
	gui? ( virtual/pkgconfig )
"

QA_FLAGS_IGNORED="usr/bin/zensmu.*"

PATCHES=(
	"${FILESDIR}/${PN}-wayland-adwaita-csd.patch"
	"${FILESDIR}/${PN}-wayland-app-id.patch"
	"${FILESDIR}/${P}-cargo-lock.patch"
)

src_configure() {
	local mycargoargs=(
		--package zensmu-cli
	)

	if use gui; then
		mycargoargs+=( --package zensmu-gui )
	fi

	cargo_src_configure "${mycargoargs[@]}"
}

src_install() {
	local release_dir="$(cargo_target_dir)"

	dobin "${release_dir}/zensmu"

	"${release_dir}/zensmu" completions bash \
		> "${T}/zensmu.bash" || die

	"${release_dir}/zensmu" completions zsh \
		> "${T}/_zensmu" || die

	"${release_dir}/zensmu" completions fish \
		> "${T}/zensmu.fish" || die

	"${release_dir}/zensmu" manpage \
		> "${T}/zensmu.1" || die

	newbashcomp "${T}/zensmu.bash" zensmu
	dozshcomp "${T}/_zensmu"
	dofishcomp "${T}/zensmu.fish"

	doman "${T}/zensmu.1"

	printf '%s\n' ryzen_smu > "${T}/zensmu-modules.conf" || die
	insinto /etc/modules-load.d
	newins "${T}/zensmu-modules.conf" zensmu.conf

	if use gui; then
		dobin "${release_dir}/zensmu-gui"

		domenu packaging/desktop/zensmu-gui.desktop

		insinto /usr/share/icons/hicolor/scalable/apps
		doins packaging/desktop/zensmu.svg

		insinto /usr/share/polkit-1/actions
		doins packaging/polkit/org.zensmu.policy
	fi

	if use systemd; then
		systemd_dounit \
			packaging/systemd/zensmu-apply.service \
			packaging/systemd/zensmu-enforce.service

		systemd_douserunit \
			packaging/systemd/zensmu-record.service \
			packaging/systemd/zensmu-exporter.service

		exeinto /usr/lib/systemd/system-sleep
		doexe packaging/systemd/zensmu-resume
	fi

	keepdir /etc/zensmu

	einstalldocs
}

pkg_postinst() {
	xdg_pkg_postinst

	if [[ ${ROOT} == / ]]; then
		if ! modprobe ryzen_smu; then
			ewarn "Could not load ryzen_smu; check dmesg and run modprobe ryzen_smu as root."
		fi
	else
		elog "ryzen_smu has been loaded for this session and is set to load on boot."
		elog "To remove it, run as root:"
		elog "  modprobe -r ryzen_smu"
	fi

	elog "To check hardware driver compatibility, use:"
	elog "  zensmu driver status"
	elog "To check CPU compatibility, run as root:"
	elog "  zensmu doctor"
}
