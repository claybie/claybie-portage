# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {22,23} )

RUST_MIN_VER="1.99.1"
RUST_REQ_USE="rust-src"

inherit cargo git-r3 llvm-r2 linux-info systemd

DESCRIPTION="sched_ext schedulers and tools"
HOMEPAGE="https://github.com/sched-ext/scx"
EGIT_REPO_URI="https://github.com/sched-ext/scx.git"
EGIT_BRANCH="main"

LICENSE="GPL-2"
LICENSE+="
	Apache-2.0 BSD-2 BSD CC0-1.0 ISC MIT MPL-2.0 Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS=""
IUSE="systemd"

DEPEND="
	>=dev-libs/libbpf-1.6:=
	sys-libs/libseccomp
	virtual/libelf:=
	virtual/zlib:=
"
RDEPEND="
	${DEPEND}
	systemd? (
		sys-apps/systemd
		sys-auth/polkit
	)
"
BDEPEND="
	app-misc/jq
	dev-libs/protobuf[protoc(+)]
	>=dev-util/bpftool-7.5.0
	$(llvm_gen_dep '
		>=dev-util/bpf-linker-0.13.0[llvm_slot_${LLVM_SLOT}]
		llvm-core/clang:${LLVM_SLOT}=[llvm_targets_BPF(-)]
		llvm-core/llvm:${LLVM_SLOT}=[llvm_targets_BPF]
	')
"
PDEPEND="sys-kernel/scx-loader"

CONFIG_CHECK="
	~BPF
	~BPF_EVENTS
	~BPF_JIT
	~BPF_JIT_ALWAYS_ON
	~BPF_JIT_DEFAULT_ON
	~BPF_SYSCALL
	~DEBUG_INFO_BTF
	~FTRACE
	~IKCONFIG
	~IKCONFIG_PROC
	~KALLSYMS_ALL
	~SCHED_CLASS_EXT
"

QA_PREBUILT="/usr/bin/vmlinux_docify"

src_unpack() {
	git-r3_src_unpack
	cargo_live_src_unpack

	local rust_sysroot
	rust_sysroot=$("${RUSTC}" --print sysroot) || die
	local registry_dir=${ECARGO_REGISTRY_DIR:-${PORTAGE_ACTUAL_DISTDIR:-${DISTDIR}}/cargo-registry}
	local offline=${ECARGO_OFFLINE:-${EVCS_OFFLINE}}
	# build-std resolves dependencies from the selected toolchain's rust-src.
	RUSTC_BOOTSTRAP=1 CARGO_HOME="${registry_dir}" \
		"${CARGO}" vendor ${offline:+--offline} --locked \
		--manifest-path "${S}/Cargo.toml" \
		--sync "${rust_sysroot}/lib/rustlib/src/rust/library/Cargo.toml" \
		"${ECARGO_VENDOR}" >/dev/null || die "Failed to vendor Rust core dependencies"
}

pkg_setup() {
	linux-info_pkg_setup
	llvm-r2_pkg_setup
	rust_pkg_setup
}

src_compile() {
	local -x CARGO_TARGET_BPFEL_UNKNOWN_NONE_LINKER=bpf-linker
	local -x CARGO_TARGET_BPFEB_UNKNOWN_NONE_LINKER=bpf-linker
	local -x BPF_CLANG=clang-${LLVM_SLOT}
	local -x PATH="$(get_llvm_prefix -b)/bin:${PATH}"
	local tool
	for tool in bpf-linker llvm-objcopy llvm-nm; do
		"${tool}" --version >/dev/null || die "Required Rust BPF tool ${tool} is unavailable"
	done
	[[ -d $("${RUSTC}" --print sysroot)/lib/rustlib/src/rust/library/core ]] ||
		die "The selected Rust toolchain lacks rust-src"
	unset BPF_RUST_TOOLCHAIN
	cargo_src_compile --workspace
}

src_test() {
	local -x CARGO_TARGET_BPFEL_UNKNOWN_NONE_LINKER=bpf-linker
	local -x CARGO_TARGET_BPFEB_UNKNOWN_NONE_LINKER=bpf-linker
	local -x BPF_CLANG=clang-${LLVM_SLOT}
	local -x PATH="$(get_llvm_prefix -b)/bin:${PATH}"
	unset BPF_RUST_TOOLCHAIN
	cargo_src_test --workspace
}

src_install() {
	einfo "Installing schedulers"
	local sched binary
	local build_dir="target/$(usex debug debug release)"
	for sched in scheds/{rust,experimental}/scx_*; do
		[[ -f ${sched}/Cargo.toml ]] || continue
		binary=${sched##*/}
		dobin "${build_dir}/${binary}"
	done

	einfo "Installing tools"
	dobin "${build_dir}"/{scx_characterize,scxcli,scxtop,scxtui,vmlinux_docify}
	newbin "${build_dir}/xtask" scx-xtask

	insinto /usr/lib/scx/plugins
	doins "${build_dir}"/scx_reevdf_{borrowing,heartbeat,virtual_llc}.bpf.o

	insinto /usr/share/scx
	doins services/catalog.json
	insinto /usr/share/polkit-1/actions
	doins tools/scxcli/org.sched_ext.scxcli.policy
	if use systemd; then
		systemd_dounit services/scx.service
		insinto /etc/default
		doins services/scx
	fi

	dodoc README.md CARGO_BUILD.md
	newdoc scheds/experimental/README.md experimental-schedulers.md
	docinto plugins
	dodoc scheds/experimental/scx_reevdf/plugins/README.md

	local readme readme_name
	docinto .
	for readme in scheds/{rust,experimental}/*/README.md ./rust/*/README.md tools/*/README.md; do
		[[ -e ${readme} ]] || continue
		readme_name=${readme%/README.md}
		readme_name=${readme_name##*/}
		newdoc "${readme}" "${readme_name}.md"
	done
}
