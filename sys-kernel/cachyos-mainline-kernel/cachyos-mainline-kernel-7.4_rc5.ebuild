# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {22..23} )
LLVM_OPTIONAL=1

inherit kernel-build toolchain-funcs llvm-r2 optfeature

# Upstream linux-cachyos-rc release information.
CACHYOS_MAJOR="7.4"
CACHYOS_RC="rc5"
CACHYOS_TAGREL="1"

MY_P="cachyos-${CACHYOS_MAJOR}-${CACHYOS_RC}-${CACHYOS_TAGREL}"

CACHYOS_SERIES="${CACHYOS_MAJOR}"
CACHYOS_PATCH_URI="https://raw.githubusercontent.com/CachyOS/kernel-patches/master/${CACHYOS_SERIES}"
CACHYOS_CONFIG_URI="https://raw.githubusercontent.com/CachyOS/linux-cachyos/master/linux-cachyos-rc"

CACHYOS_PATCH_PREFIX="cachyos-rc-${CACHYOS_MAJOR}-${CACHYOS_RC}"
CACHYOS_CONFIG_PREFIX="linux-cachyos-rc-${CACHYOS_MAJOR}-${CACHYOS_RC}"

# Latest Gentoo patchset.
# This is applied on top of the CachyOS RC source.
GENTOO_PATCHSET="linux-gentoo-patches-7.3.7"

GENTOO_BAD_PATCHES=(
	0003-Bluetooth-Check-key-sizes-only-when-Secure-Simple-Pa.patch
	0009-sctp-do-not-free-a-new-asoc-peeled-off-while-sendmsg.patch
	0010-sctp-do-not-free-a-new-asoc-peeled-off-while-sendmsg.patch
)

DESCRIPTION="CachyOS mainline Linux kernel with Gentoo patches (release candidate)"
HOMEPAGE="https://github.com/CachyOS/linux-cachyos"

SRC_URI="
	https://github.com/CachyOS/linux/releases/download/${MY_P}/${MY_P}.tar.gz

	https://distfiles.gentoo.org/pub/proj/dist-kernel/patchsets/7.3/${GENTOO_PATCHSET}.tar.xz

	${CACHYOS_CONFIG_URI}/config
		-> ${CACHYOS_CONFIG_PREFIX}-config

	bore? (
		${CACHYOS_PATCH_URI}/sched/0001-bore-cachy.patch
			-> ${CACHYOS_PATCH_PREFIX}-bore.patch
	)

	clang? (
		llvm-lto-thin? (
			${CACHYOS_PATCH_URI}/misc/dkms-clang.patch
				-> ${CACHYOS_PATCH_PREFIX}-dkms-clang.patch
		)
		llvm-lto-full? (
			${CACHYOS_PATCH_URI}/misc/dkms-clang.patch
				-> ${CACHYOS_PATCH_PREFIX}-dkms-clang.patch
		)
		llvm-lto-thin-dist? (
			${CACHYOS_PATCH_URI}/misc/dkms-clang.patch
				-> ${CACHYOS_PATCH_PREFIX}-dkms-clang.patch
		)
	)
"

S="${WORKDIR}/${MY_P}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"

IUSE="
	bore
	+rust +clang +llvm-lto-thin llvm-lto-full llvm-lto-thin-dist llvm-lto-none
	kcfi
	autofdo propeller
	hz_ticks_100 hz_ticks_250 hz_ticks_300 hz_ticks_500
	hz_ticks_600 hz_ticks_750 +hz_ticks_1000
	+per-gov
	tickrate_periodic tickrate_idle +tickrate_full
	+preempt_full preempt_lazy
	+o3 os debug
	hugepage_always hugepage_madvise
	mgeneric mgeneric_v1 mgeneric_v2 mgeneric_v3 mgeneric_v4
	+mnative mzen4
"

REQUIRED_USE="
	clang? ( ${LLVM_REQUIRED_USE} )

	llvm-lto-none? ( !clang )
	llvm-lto-thin? ( clang )
	llvm-lto-full? ( clang )
	llvm-lto-thin-dist? ( clang )

	kcfi? ( clang )
	autofdo? ( clang !llvm-lto-none )
	propeller? ( clang !llvm-lto-none )

	^^ ( llvm-lto-thin llvm-lto-full llvm-lto-thin-dist llvm-lto-none )

	^^ (
		hz_ticks_100 hz_ticks_250 hz_ticks_300 hz_ticks_500
		hz_ticks_600 hz_ticks_750 hz_ticks_1000
	)

	^^ ( tickrate_periodic tickrate_idle tickrate_full )
	^^ ( preempt_full preempt_lazy )

	?? ( o3 os debug )
	?? ( hugepage_always hugepage_madvise )

	?? (
		mgeneric mgeneric_v1 mgeneric_v2 mgeneric_v3
		mgeneric_v4 mnative mzen4
	)
"

RDEPEND="
	!sys-kernel/cachyos-sources:${SLOT}
	autofdo? ( dev-util/perf[libpfm] )
"

BDEPEND="
	clang? (
		$(llvm_gen_dep '
			llvm-core/llvm:${LLVM_SLOT}
			llvm-core/clang:${LLVM_SLOT}
			llvm-core/lld:${LLVM_SLOT}
		')
	)
	llvm-lto-none? ( dev-util/pahole )
	!llvm-lto-none? ( dev-util/pahole-cachyos )
	propeller? ( dev-util/llvm-propeller )

	rust? (
		>=dev-util/bindgen-0.72.1
		|| (
			>=dev-lang/rust-bin-1.85.0[rust-src]
			>=dev-lang/rust-1.85.0[rust-src]
		)
	)
"

PDEPEND="
	>=virtual/dist-kernel-${PV}
"

QA_FLAGS_IGNORED="
	usr/src/linux-.*/scripts/gcc-plugins/.*.so
	usr/src/linux-.*/vmlinux
	usr/src/linux-.*/arch/powerpc/kernel/vdso.*/vdso.*.so.dbg
"

_set_hztick_rate() {
	local _HZ_ticks=$1

	if [[ ${_HZ_ticks} == 300 ]]; then
		scripts/config -e HZ_300 --set-val HZ 300 || die
	else
		scripts/config -d HZ_300 \
			-e "HZ_${_HZ_ticks}" \
			--set-val HZ "${_HZ_ticks}" || die
	fi
}

pkg_setup() {
	if use clang; then
		llvm-r2_pkg_setup

		# Remove GCC-specific LTO and unsupported warning flags.
		local flag_var

		for flag_var in CFLAGS CXXFLAGS COMMON_FLAGS WARNING_FLAGS; do
			if [[ -n ${!flag_var} ]]; then
				printf -v "${flag_var}" '%s' \
					"${!flag_var//-flto=auto/}"
				printf -v "${flag_var}" '%s' \
					"${!flag_var//-Werror=lto-type-mismatch/}"
				export "${flag_var}"
			fi
		done

		local llvm_bindir
		llvm_bindir="$(get_llvm_prefix -b)/bin"

		export LLVM=1
		export LLVM_IAS=1
		export CC="${llvm_bindir}/clang"
		export CXX="${llvm_bindir}/clang++"
		export LD="${llvm_bindir}/ld.lld"
		export AR="${llvm_bindir}/llvm-ar"
		export NM="${llvm_bindir}/llvm-nm"
		export OBJCOPY="${llvm_bindir}/llvm-objcopy"
		export OBJDUMP="${llvm_bindir}/llvm-objdump"
		export READELF="${llvm_bindir}/llvm-readelf"
		export STRIP="${llvm_bindir}/llvm-strip"
	else
		tc-export CC CXX
	fi

	kernel-build_pkg_setup
}

src_unpack() {
	unpack "${MY_P}.tar.gz" "${GENTOO_PATCHSET}.tar.xz"
}

src_prepare() {
	local patches_prefix="${DISTDIR}/${CACHYOS_PATCH_PREFIX}"

	# Apply Gentoo distribution-kernel patches, excluding incompatible patches.
	local gentoo_patch
	local patch_name
	local skip_patch

	while IFS= read -r -d '' gentoo_patch; do
		patch_name="${gentoo_patch##*/}"
		skip_patch=false

		for excluded_patch in "${GENTOO_BAD_PATCHES[@]}"; do
			if [[ "${patch_name}" == "${excluded_patch}" ]]; then
				ewarn "Skipping incompatible Gentoo patch: ${patch_name}"
				skip_patch=true
				break
			fi
		done

		if [[ "${skip_patch}" == false ]]; then
			eapply "${gentoo_patch}" || die "Failed to apply Gentoo patch: ${patch_name}"
		fi
	done < <(
		find "${WORKDIR}/${GENTOO_PATCHSET}" -type f -name '*.patch' -print0 | sort -z
	)

	# Fix the MAX96717 field_prep boolean argument for Clang ThinLTO.
	eapply --fuzz=0 -- "${FILESDIR}/max96717-field-prep-boolean.patch" || die "Failed to apply MAX96717 field_prep fix."

	# Apply the optional BORE scheduler patch.
	# Without USE=bore, retain the upstream CachyOS RC scheduler.
	if use bore; then
		eapply --fuzz=0 -- "${patches_prefix}-bore.patch"
	fi

	# Clang DKMS compatibility.
	if use clang && ! use llvm-lto-none; then
		eapply "${patches_prefix}-dkms-clang.patch"
	fi

	# Use the dedicated RC configuration.
	cp "${DISTDIR}/${CACHYOS_CONFIG_PREFIX}-config" .config || die

	# Apply user patches.
	eapply_user

	# Avoid incompatible Clang and LLD sample-profile arguments.
	#if use autofdo; then
	#	sed -i \
	#		-e '/CFLAGS_AUTOFDO_CLANG += -fprofile-sample-use=/s/-fprofile-sample-use=$(CLANG_AUTOFDO_PROFILE) //' \
	#		-e '/KBUILD_LDFLAGS += --lto-sample-profile=/d' \
	#		scripts/Makefile.autofdo || die
	#fi

	# --- CachyOS configuration ---

	# BORE scheduler.
	if use bore; then
		scripts/config -e SCHED_BORE || die
	fi

	# Enable or disable Rust support.
	if use rust; then
		scripts/config \
			--set-str DRM_PANIC_SCREEN qr_code \
			-e DRM_PANIC_SCREEN_QR_CODE \
			--set-str DRM_PANIC_SCREEN_QR_CODE_URL \
				"https://panic.archlinux.org/panic_report#" \
			--set-val DRM_PANIC_SCREEN_QR_VERSION 40 || die
	else
		scripts/config -d RUST || die
	fi

	# KCFI.
	if use kcfi; then
		scripts/config -e CFI -e CFI_AUTO_DEFAULT || die
	else
		scripts/config -d CFI -e CFI_PERMISSIVE || die
	fi

	# LLVM LTO.
	if use llvm-lto-thin; then
		scripts/config \
			-d LTO_NONE \
			-d LTO_CLANG_FULL \
			-d LTO_CLANG_THIN_DIST \
			-e LTO_CLANG_THIN || die
	elif use llvm-lto-thin-dist; then
		scripts/config \
			-d LTO_NONE \
			-d LTO_CLANG_FULL \
			-d LTO_CLANG_THIN \
			-e LTO_CLANG_THIN_DIST || die
	elif use llvm-lto-full; then
		scripts/config \
			-d LTO_NONE \
			-d LTO_CLANG_THIN \
			-d LTO_CLANG_THIN_DIST \
			-e LTO_CLANG_FULL || die
	else
		scripts/config \
			-d LTO_CLANG_FULL \
			-d LTO_CLANG_THIN \
			-d LTO_CLANG_THIN_DIST \
			-e LTO_NONE || die
	fi

	# Tick rate.
	if use hz_ticks_100; then
		_set_hztick_rate 100
	elif use hz_ticks_250; then
		_set_hztick_rate 250
	elif use hz_ticks_300; then
		_set_hztick_rate 300
	elif use hz_ticks_500; then
		_set_hztick_rate 500
	elif use hz_ticks_600; then
		_set_hztick_rate 600
	elif use hz_ticks_750; then
		_set_hztick_rate 750
	elif use hz_ticks_1000; then
		_set_hztick_rate 1000
	else
		die "Invalid HZ_TICKS configuration."
	fi

	# Performance governor.
	if use per-gov; then
		scripts/config \
			-d CPU_FREQ_DEFAULT_GOV_SCHEDUTIL \
			-e CPU_FREQ_DEFAULT_GOV_PERFORMANCE || die
	fi

	# Tick type.
	if use tickrate_periodic; then
		scripts/config \
			-d NO_HZ_IDLE \
			-d NO_HZ_FULL \
			-d NO_HZ \
			-d NO_HZ_COMMON \
			-e HZ_PERIODIC || die
	elif use tickrate_idle; then
		scripts/config \
			-d HZ_PERIODIC \
			-d NO_HZ_FULL \
			-e NO_HZ_IDLE \
			-e NO_HZ \
			-e NO_HZ_COMMON || die
	elif use tickrate_full; then
		scripts/config \
			-d HZ_PERIODIC \
			-d NO_HZ_IDLE \
			-d CONTEXT_TRACKING_FORCE \
			-e NO_HZ_FULL_NODEF \
			-e NO_HZ_FULL \
			-e NO_HZ \
			-e NO_HZ_COMMON \
			-e CONTEXT_TRACKING || die
	fi

	# Preemption.
	scripts/config -e PREEMPT_DYNAMIC || die

	if use preempt_full; then
		scripts/config -e PREEMPT -d PREEMPT_LAZY || die
	elif use preempt_lazy; then
		scripts/config -d PREEMPT -e PREEMPT_LAZY || die
	fi

	# Compiler optimization.
	if use o3; then
		scripts/config \
			-d CC_OPTIMIZE_FOR_PERFORMANCE \
			-e CC_OPTIMIZE_FOR_PERFORMANCE_O3 || die
	elif use os; then
		scripts/config \
			-d CC_OPTIMIZE_FOR_PERFORMANCE \
			-e CC_OPTIMIZE_FOR_SIZE || die
	elif use debug; then
		scripts/config \
			-d CC_OPTIMIZE_FOR_PERFORMANCE \
			-d CC_OPTIMIZE_FOR_PERFORMANCE_O3 \
			-e CC_OPTIMIZE_FOR_SIZE \
			-d SLUB_DEBUG \
			-d PM_DEBUG \
			-d PM_ADVANCED_DEBUG \
			-d PM_SLEEP_DEBUG \
			-d ACPI_DEBUG \
			-d LATENCYTOP \
			-d SCHED_DEBUG \
			-d DEBUG_PREEMPT || die
	fi

	# AutoFDO.
	if use autofdo; then
		scripts/config -e AUTOFDO_CLANG || die
	fi

	# Propeller.
	if use propeller; then
		scripts/config -e PROPELLER_CLANG || die
	fi

	# Transparent Huge Pages.
	if use hugepage_madvise; then
		scripts/config \
			-d TRANSPARENT_HUGEPAGE_ALWAYS \
			-e TRANSPARENT_HUGEPAGE_MADVISE || die
	else
		scripts/config \
			-d TRANSPARENT_HUGEPAGE_MADVISE \
			-e TRANSPARENT_HUGEPAGE_ALWAYS || die
	fi

	# CPU architecture optimization.
	local march_list=(
		mgeneric mgeneric_v1 mgeneric_v2 mgeneric_v3
		mgeneric_v4 mnative mzen4
	)
	local march_found=false
	local MMARCH MARCH_TRIMMED MARCH

	for MMARCH in "${march_list[@]}"; do
		if use "${MMARCH}"; then
			MARCH_TRIMMED="${MMARCH:1}"
			MARCH=$(echo "${MARCH_TRIMMED}" | tr '[:lower:]' '[:upper:]')

			case "${MARCH}" in
				GENERIC)
					scripts/config \
						-e GENERIC_CPU \
						-d MZEN4 \
						-d X86_NATIVE_CPU || die
					;;
				GENERIC_V[1-4])
					scripts/config \
						-e GENERIC_CPU \
						-d MZEN4 \
						-d X86_NATIVE_CPU \
						--set-val X86_64_VERSION \
						"${MARCH//GENERIC_V/}" || die
					;;
				ZEN4)
					scripts/config \
						-d GENERIC_CPU \
						-e MZEN4 \
						-d X86_NATIVE_CPU || die
					;;
				NATIVE)
					scripts/config \
						-d GENERIC_CPU \
						-d MZEN4 \
						-e X86_NATIVE_CPU || die
					;;
			esac

			march_found=true
			break
		fi
	done

	if [[ ${march_found} == false ]]; then
		die "No CPU optimization USE flag selected."
	fi

	# Hostname and console.
	scripts/config --set-str DEFAULT_HOSTNAME "gentoo" || die
	scripts/config --set-val CONSOLE_LOGLEVEL_DEFAULT 7 || die

	# Detect the profile files that will actually be supplied to Kbuild.
	# Persist the result for src_compile and pkg_postinst.
	local profile_dir="/var/lib/kernel-pgo/${PN}-${CACHYOS_MAJOR}"
	local autofdo_profile="${profile_dir}/kernel.afdo"
	local propeller_prefix="${profile_dir}/propeller/kernel"
	local autofdo_used=0
	local propeller_used=0
	local localversion="-cachyos-dist"

	if use autofdo && [[ -s ${autofdo_profile} ]]; then
		autofdo_used=1
	fi

	if use propeller &&
		[[ -s ${propeller_prefix}_cc_profile.txt &&
			-s ${propeller_prefix}_ld_profile.txt ]]; then
		propeller_used=1
	fi

	if [[ ${autofdo_used} == 1 ]]; then
		localversion+="-afdo"
	fi

	if [[ ${propeller_used} == 1 ]]; then
		if [[ ${autofdo_used} == 1 ]]; then
			localversion+="+prop"
		else
			localversion+="-prop"
		fi
	fi

	printf '%s %s\n' "${autofdo_used}" "${propeller_used}" \
		> "${T}/pgo-profile-status" || die

	# LOCALVERSION.
	printf 'CONFIG_LOCALVERSION="%s"\n' "${localversion}" \
		> "${T}/version.config" || die

	echo 'CONFIG_MODPROBE_PATH="/sbin/modprobe"' \
		> "${T}/modprobe.config" || die

	local merge_configs=(
		"${T}/version.config"
		"${T}/modprobe.config"
	)

	kernel-build_merge_configs "${merge_configs[@]}"
}

src_configure() {
	kernel-build_src_configure
	export KV_FULL
}

# Consume profiles generated separately and stored under /var/lib/kernel-pgo.
# Profiles are shared by all RCs and revisions within the same CachyOS major.minor
# series, and regenerated only when moving to a new series.
src_compile() {
	# Reconstruct kernel-build's MAKEARGS in the compile phase.
	# Bash arrays do not survive the Portage phase boundary.

	local HOSTLD
	local LD
	local CC
	local AR
	local NM
	local STRIP
	local OBJCOPY
	local OBJDUMP
	local READELF

	HOSTLD="$(tc-getBUILD_LD)"
	if type -P "${HOSTLD}.bfd" &>/dev/null; then
		HOSTLD+=.bfd
	fi

	tc-export_build_env

	# Select target tools according to the requested compiler.
	# Keep the host linker independent of the target LLVM toolchain.
	if use clang; then
		local llvm_bindir
		llvm_bindir="$(get_llvm_prefix -b)/bin"

		CC="${llvm_bindir}/clang"
		LD="${llvm_bindir}/ld.lld"
		AR="${llvm_bindir}/llvm-ar"
		NM="${llvm_bindir}/llvm-nm"
		STRIP="${llvm_bindir}/llvm-strip"
		OBJCOPY="${llvm_bindir}/llvm-objcopy"
		OBJDUMP="${llvm_bindir}/llvm-objdump"
		READELF="${llvm_bindir}/llvm-readelf"
	else
		CC="$(tc-getCC)"
		LD="$(tc-getLD)"
		if type -P "${LD}.bfd" &>/dev/null; then
			LD+=.bfd
		fi

		AR="$(tc-getAR)"
		NM="$(tc-getNM)"
		STRIP="$(tc-getSTRIP)"
		OBJCOPY="$(tc-getOBJCOPY)"
		OBJDUMP="$(tc-getOBJDUMP)"
		READELF="$(tc-getREADELF)"
	fi

	MAKEARGS=(
		V=1
		WERROR=0

		HOSTCC="$(tc-getBUILD_CC)"
		HOSTCXX="$(tc-getBUILD_CXX)"
		HOSTLD="${HOSTLD}"
		HOSTAR="$(tc-getBUILD_AR)"
		HOSTCFLAGS="${BUILD_CFLAGS//-flto=thin/}"
		HOSTLDFLAGS="${BUILD_LDFLAGS//-flto=thin/}"

		CROSS_COMPILE="${CHOST}-"
		CC="${CC}"
		LD="${LD}"
		AR="${AR}"
		NM="${NM}"
		STRIP="${STRIP}"
		OBJCOPY="${OBJCOPY}"
		OBJDUMP="${OBJDUMP}"
		READELF="${READELF}"
		TAR=gtar

		ARCH="$(tc-arch-kernel)"
	)

	if use clang; then
		# Let Kbuild select the LLVM integrated assembler and LLVM tools.
		MAKEARGS+=( LLVM=1 LLVM_IAS=1 )
	else
		# GCC builds use the Gentoo target assembler.
		MAKEARGS+=( AS="$(tc-getAS)" )
	fi

	if type -P xz &>/dev/null; then
		export XZ_OPT="-T$(makeopts_jobs) --memlimit-compress=50% -q"
	fi

	if type -P zstd &>/dev/null; then
		export ZSTD_NBTHREADS="$(makeopts_jobs)"
	fi

	if type -P pigz &>/dev/null; then
		MAKEARGS+=( KGZIP="pigz" )
	fi

	if type -P pbzip2 &>/dev/null; then
		MAKEARGS+=( KBZIP2="pbzip2" )
	elif type -P lbzip2 &>/dev/null; then
		MAKEARGS+=( KBZIP2="lbzip2" )
	fi

	local profile_dir="/var/lib/kernel-pgo/${PN}-${CACHYOS_MAJOR}"
	local autofdo_profile="${profile_dir}/kernel.afdo"
	local propeller_prefix="${profile_dir}/propeller/kernel"
	local autofdo_used
	local propeller_used

	[[ -r ${T}/pgo-profile-status ]] ||
		die "PGO profile status from src_prepare is missing"

	read -r autofdo_used propeller_used < "${T}/pgo-profile-status" ||
		die "Unable to read PGO profile status"

	[[ ${autofdo_used} == 0 || ${autofdo_used} == 1 ]] &&
		[[ ${propeller_used} == 0 || ${propeller_used} == 1 ]] ||
		die "Invalid PGO profile status"

	if [[ ${autofdo_used} == 1 ]]; then
		[[ -s ${autofdo_profile} ]] ||
			die "AutoFDO profile disappeared after src_prepare: ${autofdo_profile}"

		MAKEARGS+=( "CLANG_AUTOFDO_PROFILE=${autofdo_profile}" )
		einfo "Using AutoFDO profile: ${autofdo_profile}"
	elif use autofdo; then
		ewarn "AutoFDO profile not found: ${autofdo_profile}"
		ewarn "Continuing without AutoFDO profile-guided optimization."
		ewarn "Record a representative workload with perf, then convert the"
		ewarn "recording with llvm-profgen to create kernel.afdo."
		ewarn "Documentation: https://docs.kernel.org/dev-tools/autofdo.html"
	fi

	if [[ ${propeller_used} == 1 ]]; then
		[[ -s ${propeller_prefix}_cc_profile.txt &&
			-s ${propeller_prefix}_ld_profile.txt ]] ||
			die "Propeller profile pair changed after src_prepare: ${propeller_prefix}"

		MAKEARGS+=( "CLANG_PROPELLER_PROFILE_PREFIX=${propeller_prefix}" )
		einfo "Using Propeller profiles with prefix: ${propeller_prefix}"
	elif use propeller; then
		ewarn "Propeller profile pair not found under ${profile_dir}."
		ewarn "Expected: propeller/kernel_cc_profile.txt and propeller/kernel_ld_profile.txt"
		ewarn "Continuing without Propeller profile-guided optimization."
		ewarn "Generate both profiles from a perf recording with create_llvm_prof"
		ewarn "or generate_propeller_profiles."
		ewarn "Documentation: https://docs.kernel.org/dev-tools/propeller.html"
	fi

	kernel-build_src_compile
}

src_install() {
	KV_FULL=$(<"${WORKDIR}/build/include/config/kernel.release")
	[[ -n ${KV_FULL} ]] || die "Unable to determine kernel release"
	export KV_FULL

	# Install the build-time profile status for pkg_postinst.
	[[ -s ${T}/pgo-profile-status ]] ||
		die "PGO profile status from src_prepare is missing"
	insinto "/usr/lib/${PN}"
	newins "${T}/pgo-profile-status" "pgo-profile-status-${PV}"

	# Preserve the unstripped vmlinux for future Propeller profile generation.
	# Capture it before kernel-build_src_install() can move or strip it.
	if use autofdo || use propeller; then
		local vmlinux="${WORKDIR}/build/vmlinux"
		local staging_dir="/usr/lib/${PN}"
		local staging_file="${staging_dir}/vmlinux-${PV}"
		local nm

		[[ -s ${vmlinux} ]] ||
			die "Cannot preserve PGO binary: ${vmlinux} is missing"

		# Select the matching symbol inspection tool.
		if use clang; then
			nm="$(get_llvm_prefix -b)/bin/llvm-nm"
		else
			nm="$(tc-getNM)"
		fi

		# Refuse to preserve a stripped or otherwise unusable binary.
		"${nm}" -n "${vmlinux}" > "${T}/vmlinux.nm" ||
			die "Unable to read symbols from ${vmlinux}"

		grep -qE ' [Tt] _text$' "${T}/vmlinux.nm" ||
			die "The built vmlinux has no _text symbol"

		# Stage the binary in a package-owned location.
		insinto "${staging_dir}"
		newins "${vmlinux}" "vmlinux-${PV}"

		# Explicitly prevent Portage from stripping this file.
		dostrip -x "${staging_file}"

		einfo "Staging unstripped kernel vmlinux for PGO preservation."
		einfo "Build ID: $(file -b "${vmlinux}" | sed -n 's/.*BuildID\\[sha1\\]=\\([^, ]*\\).*/\\1/p')"
	fi

	kernel-build_src_install
}

pkg_postinst() {
	kernel-build_pkg_postinst

	# Copy the staged, unstripped vmlinux into persistent PGO storage.
	if use autofdo || use propeller; then
		local staging_file="${ROOT%/}/usr/lib/${PN}/vmlinux-${PV}"
		local profile_dir="${ROOT%/}/var/lib/kernel-pgo/${PN}-${CACHYOS_MAJOR}"
		local persistent_vmlinux="${profile_dir}/vmlinux"

		if [[ -s ${staging_file} ]]; then
			install -D -m 0644 \
				"${staging_file}" \
				"${persistent_vmlinux}" ||
				die "Failed to preserve unstripped vmlinux"

			einfo "Preserved unstripped kernel binary:"
			einfo "  ${persistent_vmlinux}"
		else
			die "Staged PGO vmlinux is missing: ${staging_file}"
		fi
	fi

	ewarn ""
	ewarn "${PN} is not supported by the Gentoo Kernel Project."
	ewarn "Report ebuild problems to the overlay maintainer."
	ewarn ""

	if use mnative; then
		ewarn "This kernel was built with -march=native optimization for the local CPU."
		ewarn "It is not portable to machines of different architectures."
	fi

	# Report only profile optimizations that were actually passed to Kbuild.
	local pgo_status_file="${ROOT%/}/usr/lib/${PN}/pgo-profile-status-${PV}"
	local autofdo_used
	local propeller_used

	[[ -r ${pgo_status_file} ]] ||
		die "Installed PGO profile status is missing: ${pgo_status_file}"

	read -r autofdo_used propeller_used < "${pgo_status_file}" ||
		die "Unable to read installed PGO profile status"

	[[ ${autofdo_used} == 0 || ${autofdo_used} == 1 ]] &&
		[[ ${propeller_used} == 0 || ${propeller_used} == 1 ]] ||
		die "Invalid installed PGO profile status"

	if [[ ${autofdo_used} == 1 && ${propeller_used} == 1 ]]; then
		elog " "
		elog "Kernel successfully compiled with both AutoFDO and Propeller profile-guided optimization!"
		elog " "
	elif [[ ${autofdo_used} == 1 ]]; then
		elog " "
		elog "Kernel successfully compiled with AutoFDO profile-guided optimization!"
		elog " "
	elif [[ ${propeller_used} == 1 ]]; then
		elog " "
		elog "Kernel successfully compiled with Propeller profile-guided optimization!"
		elog " "
	fi

	optfeature "userspace KSM helper" sys-process/uksmd
	optfeature "NVIDIA opensource module" "x11-drivers/nvidia-drivers[kernel-open]"
	optfeature "NVIDIA module" x11-drivers/nvidia-drivers
	optfeature "Realtek RTL8125 2.5GbE driver" net-misc/r8125
	optfeature "sched_ext schedulers" sys-kernel/scx-loader
}
