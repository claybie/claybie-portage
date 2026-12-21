# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.16"

# Upstream pins these dependencies in build.zig.zon.
declare -A FALCOND_GIT_DEPENDENCIES=(
	[otter-conf-8cf5df2117daba9b3af87cdedf3f92aa24a5f40e.tar.gz]="https://git.pika-os.com/otter-shell/otter-conf.git"
	[otter-desktop-c018c37f32873eb93603a93450e101064de1ded6.tar.gz]="https://git.pika-os.com/otter-shell/otter-desktop.git"
	[otter-utils-de2219f05c41a180bce304cf377a2983c303e870.tar.gz]="https://git.pika-os.com/otter-shell/otter-utils.git"
)

EGIT_MIN_CLONE_TYPE="single+tags"

inherit git-r3 systemd zig

DESCRIPTION="System daemon designed to automatically optimize your Linux gaming experience."
HOMEPAGE="https://github.com/PikaOS-Linux/falcond"
_profiles_commit="2c521cbe01a3fb092ef3ddf61b111a600ef9f673"
SRC_URI="
	https://github.com/PikaOS-Linux/falcond/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/PikaOS-Linux/falcond-profiles/archive/${_profiles_commit}.tar.gz -> ${PN}-profiles-${_profiles_commit}.tar.gz
	${ZBS_DEPENDENCIES_SRC_URI}
"
S="${WORKDIR}/${P}/falcond"
BUILD_DIR="${S}"

LICENSE="MIT LGPL-2.1+"
SLOT="0"
KEYWORDS="~amd64"
RDEPEND="
	app-admin/sudo
	!games-util/gamemode
	sys-apps/dbus
	sys-apps/dmemcg-booster
	sys-kernel/scx-loader
"

src_unpack() {
	ZBS_ARGS_BASE+=( --build-file "${S}/build.zig" )
	default_src_unpack

	cd "${WORKDIR}" || die
	touch build.zig || die
	_git-r3_env_setup
	local dependency
	for dependency in "${!FALCOND_GIT_DEPENDENCIES[@]}"; do
		local repo="${FALCOND_GIT_DEPENDENCIES[${dependency}]}"
		local source="${WORKDIR}/${dependency%.tar.gz}-src"
		local local_id="${CATEGORY}/${PN}/${SLOT%/*}/${dependency%.tar.gz}"
		local commit="${dependency%.tar.gz}"
		commit="${commit##*-}"
		local save_name="${dependency%.tar.gz}"
		save_name="${save_name##*-}"

		git-r3_fetch "${repo}" "refs/tags/v0.11.25" "${local_id}"
		git-r3_checkout "${repo}" "${source}" "${local_id}"
		[[ $(git -C "${source}" rev-parse HEAD) == "${commit}" ]] ||
			die "Unexpected commit checked out from ${repo}"

		ezig fetch --save-exact="${save_name}" \
			"${source}" > /dev/null ||
			die "Failed to unpack Zig dependency: ${dependency}"
	done
}

src_prepare() {
	default

	# Zig 0.16 resolves the unused PipeWire package even when disabled.
	local desktop_zon="${WORKDIR}/zig-pkg/otter_desktop-0.11.25-nwUfzR_gMAAgl_0gKsnjpPiOOkEfVxTP8eL4_3kow8uQ/build.zig.zon"
	grep -qF '.pipewire = .{' "${desktop_zon}" || die "PipeWire dependency not found"
	sed -i '/^        \.pipewire = \.{/,/^        },/d' "${desktop_zon}" || die
	grep -qF '.pipewire = .{' "${desktop_zon}" && die "Failed to remove unused PipeWire dependency"

	# Use the local package cache populated by zig_src_unpack
	mkdir -p "${BUILD_DIR}" || die
	ln -s "${WORKDIR}/zig-pkg" "${S}/zig-pkg" || die
}

src_configure() {
	local my_zbs_args=( --release=fast )
	zig_src_configure
}

src_install() {
	zig_src_install

	insinto /usr/share
	doins -r "${WORKDIR}/${PN}-profiles-${_profiles_commit}/usr/share/falcond"
	systemd_dounit debian/falcond.service
	dodoc "${WORKDIR}/${P}/README.md"
	newdoc "${WORKDIR}/${P}/LICENSE" LICENSE-falcond
	newdoc "${WORKDIR}/${PN}-profiles-${_profiles_commit}/LICENSE" LICENSE-profiles
}
