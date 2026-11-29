# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {22..23} )
LLVM_OPTIONAL=1
PYTHON_COMPAT=( python3_{13..14} python3_{13,14}t )

inherit bash-completion-r1 estack flag-o-matic git-r3 linux-info llvm-r2 toolchain-funcs python-single-r1

DESCRIPTION="Userland tools for Linux Performance Counters"
HOMEPAGE="https://perfwiki.github.io/main/"

EGIT_CLONE_TYPE=shallow
EGIT_MIN_CLONE_TYPE=shallow
EGIT_REPO_URI="https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git"

S_K="${WORKDIR}/${P}"
S="${S_K}/tools/perf"

LICENSE="GPL-2"
SLOT="0"
IUSE="abi_mips_o32 abi_mips_n32 abi_mips_n64 babeltrace capstone big-endian +bpf caps crypt debug gtk java libpfm +libtraceevent lzma numa perl +python +rust +slang systemtap tcmalloc"

REQUIRED_USE="
	${PYTHON_REQUIRED_USE}
	bpf? ( ${LLVM_REQUIRED_USE} )
"

# setuptools (and Python) are always needed even if not building Python bindings
BDEPEND="
	${PYTHON_DEPS}
	>=app-arch/tar-1.34-r2
	$(python_gen_cond_dep '
		dev-python/setuptools[${PYTHON_USEDEP}]
	')
	app-alternatives/yacc
	app-alternatives/lex
	sys-apps/which
	virtual/pkgconfig
	app-text/asciidoc
	app-text/sgml-common
	app-text/xmlto
	sys-process/time
	rust? ( || ( dev-lang/rust dev-lang/rust-bin ) )
"

RDEPEND="
	babeltrace? ( dev-util/babeltrace:= )
	bpf? (
		dev-libs/libbpf
		dev-util/bpftool
		dev-util/pahole-cachyos
		$(llvm_gen_dep '
			llvm-core/clang:${LLVM_SLOT}=
			llvm-core/llvm:${LLVM_SLOT}=
		')
	)
	caps? ( sys-libs/libcap )
	capstone? ( <dev-libs/capstone-6 )
	crypt? ( dev-libs/openssl:= )
	gtk? ( x11-libs/gtk+:2 )
	java? ( virtual/jre:* )
	libpfm? ( dev-libs/libpfm:= )
	libtraceevent? ( dev-libs/libtraceevent )
	lzma? ( app-arch/xz-utils )
	numa? ( sys-process/numactl )
	perl? ( dev-lang/perl:= )
	python? ( ${PYTHON_DEPS} )
	slang? ( sys-libs/slang )
	systemtap? ( dev-debug/systemtap )
	tcmalloc? ( dev-util/google-perftools )
	app-arch/zstd:=
	dev-libs/elfutils
	virtual/zlib:=
	virtual/libcrypt
"

DEPEND="${RDEPEND}
	>=sys-kernel/linux-headers-5.10
	java? ( virtual/jdk )
"

QA_FLAGS_IGNORED=(
	'usr/bin/perf-read-vdso32' # not linked with anything except for libc
	'usr/libexec/perf-core/dlfilters/.*' # plugins
)

pkg_setup() {
	local CONFIG_CHECK="
		~DEBUG_INFO
		~FTRACE
		~FTRACE_SYSCALLS
		~FUNCTION_TRACER
		~KALLSYMS
		~KALLSYMS_ALL
		~KPROBES
		~KPROBE_EVENTS
		~PERF_EVENTS
		~STACKTRACE
		~TRACEPOINTS
		~UPROBES
		~UPROBE_EVENTS
	"

	use bpf && llvm-r2_pkg_setup

	# We enable python unconditionally as libbpf always generates
	# API headers using python script
	python_setup

	if use bpf ; then
		CONFIG_CHECK+="~BPF ~BPF_EVENTS ~BPF_SYSCALL ~DEBUG_INFO_BTF ~HAVE_EBPF_JIT"
	fi

	linux-info_pkg_setup

	if linux_chkconfig_present UNWINDER_ORC; then
		if linux_chkconfig_present FRAME_POINTER; then
			einfo "ORC unwinding is enabled. perf can collect kernel callchains using ORC; compiler frame pointers are also present but are not required for ORC-based kernel unwinding."
		else
			einfo "ORC unwinding is enabled. perf can collect kernel callchains without compiler frame pointers, avoiding their kernel-wide overhead."
		fi
	elif linux_chkconfig_present UNWINDER_FRAME_POINTER; then
		einfo "Frame-pointer unwinding is enabled. perf can collect kernel callchains using compiler-generated frame pointers, at the cost of increased kernel code size and potentially lower performance compared with ORC."
	elif linux_chkconfig_present FRAME_POINTER; then
		einfo "Compiler frame pointers are enabled, but neither the ORC nor frame-pointer unwinder is selected. perf may have limited support for reliable kernel callchain collection."
	else
		einfo "Neither the ORC nor frame-pointer unwinder is selected, and compiler frame pointers are absent. perf can still record samples, but kernel callchains may be unavailable or incomplete."
	fi
}

src_prepare() {
	default

	# Drop some upstream too-developer-oriented flags and fix the
	# Makefile in general
	sed -i \
		-e "s@\$(sysconfdir_SQ)/bash_completion.d@$(get_bashcompdir)@" \
		"${S}"/Makefile.perf || die

	# A few places still use -Werror w/out $(WERROR) protection.
	sed -i -e 's@-Werror@@' \
		"${S}"/Makefile.perf "${S_K}"/tools/lib/bpf/Makefile \
		"${S_K}"/tools/lib/perf/Makefile || die

	# Avoid the call to make kernelversion
	sed -i -e '/PERF-VERSION-GEN/d' Makefile.perf || die
	echo "#define PERF_VERSION \"$(git -C "${S_K}" describe)\"" > PERF-VERSION-FILE

	# The code likes to compile local assembly files which lack ELF markings.
	find -name '*.S' -exec sed -i '$a.section .note.GNU-stack,"",%progbits' {} +
}

puse() { usex "$1" "" 1; }

perf_make() {
	# The arch parsing is a bit funky. The perf tools package is integrated
	# into the kernel, so it wants an ARCH that looks like the kernel arch,
	# but it also wants to know about the split value -- i386/x86_64 vs just
	# x86. We can get that by telling the func to use an older linux version.
	# It's kind of a hack, but not that bad ...

	# LIBDIR sets a search path of perf-gtk.so. Bug 515954

	local arch=$(tc-arch-kernel)
	local java_dir
	use java && java_dir="${EPREFIX}/etc/java-config-2/current-system-vm"

	# perf directly invokes LD for linking without going through CC, on mips
	# it is required to specify the emulation. Port of below buildroot patch:
	# https://patchwork.ozlabs.org/project/buildroot/patch/20170217105905.32151-1-Vincent.Riera@imgtec.com/
	local linker="$(tc-getLD)"
	if use mips
	then
		if use big-endian
		then
			use abi_mips_n64 && linker+=" -m elf64btsmip"
			use abi_mips_n32 && linker+=" -m elf32btsmipn32"
			use abi_mips_o32 && linker+=" -m elf32btsmip"
		else
			use abi_mips_n64 && linker+=" -m elf64ltsmip"
			use abi_mips_n32 && linker+=" -m elf32ltsmipn32"
			use abi_mips_o32 && linker+=" -m elf32ltsmip"
		fi
	fi

	# FIXME: NO_CORESIGHT
	local emakeargs=(
		V=1 VF=1
		HOSTCC="$(tc-getBUILD_CC)" HOSTLD="$(tc-getBUILD_LD)"
		CC="$(tc-getCC)" CXX="$(tc-getCXX)" AR="$(tc-getAR)" LD="${linker}" NM="$(tc-getNM)"
		CLANG="${CHOST}-clang"
		PKG_CONFIG="$(tc-getPKG_CONFIG)"
		prefix="${EPREFIX}/usr" bindir_relative="bin"
		tipdir="share/doc/${PF}"
		EXTRA_CFLAGS="${CPPFLAGS} ${CFLAGS}"
		EXTRA_LDFLAGS="${LDFLAGS}"
		ARCH="${arch}"
		BUILD_BPF_SKEL=$(usex bpf 1 "")
		BUILD_NONDISTRO=
		JDIR="${java_dir}"
		CORESIGHT=
		GTK2=$(usex gtk 1 "")
		feature-gtk2-infobar=$(usex gtk 1 "")
		LIBPERL=$(usex perl 1 "")
		NO_AUXTRACE=
		NO_BACKTRACE=
		NO_CAPSTONE=$(puse capstone)
		NO_DEMANGLE=
		NO_JVMTI=$(puse java)
		NO_LIBAUDIT=1
		NO_LIBBABELTRACE=$(puse babeltrace)
		NO_LIBBIONIC=1
		NO_LIBBPF=$(puse bpf)
		NO_LIBCAP=$(puse caps)
		NO_LIBCRYPTO=$(puse crypt)
		NO_LIBELF=
		NO_LIBLLVM=$(puse bpf)
		NO_LIBNUMA=$(puse numa)
		NO_LIBPFM4=$(puse libpfm)
		NO_LIBPYTHON=$(puse python)
		NO_LIBTRACEEVENT=$(puse libtraceevent)
		NO_LIBUNWIND=1
		NO_RUST=$(puse rust)
		NO_SDT=$(puse systemtap)
		NO_SHELLCHECK=1
		NO_SLANG=$(puse slang)
		NO_LZMA=$(puse lzma)
		NO_ZLIB=
		TCMALLOC=$(usex tcmalloc 1 "")
		WERROR=0
		DEBUG=$(usex debug 1 "")
		libdir="${EPREFIX}/usr/$(get_libdir)"
		LIBDIR="${EPREFIX}/usr/libexec/perf-core"
		"$@"
	)
	NO_JEVENTS=$(puse python) emake "${emakeargs[@]}"
}

src_compile() {
	filter-lto

	# capstone-6 compatibility (#964350)
	append-cppflags -DCAPSTONE_AARCH64_COMPAT_HEADER -DCAPSTONE_SYSTEMZ_COMPAT_HEADER

	perf_make -f Makefile.perf
	perf_make -C Documentation man
}

src_test() {
	:
}

src_install() {
	perf_make -f Makefile.perf install DESTDIR="${D}"

	if use python; then
		perf_make -f Makefile.perf install-python_ext DESTDIR="${D}"
	fi

	if use gtk; then
		local libdir
		libdir="$(get_libdir)"

		# On some architectures it ends up in lib even on 64-bit,
		# for example ppc64.
		[[ -f "${ED}"/usr/lib/libperf-gtk.so ]] && libdir="lib"

        if [[ -f "${ED}"/usr/${libdir}/libperf-gtk.so ]]; then
            mv "${ED}"/usr/${libdir}/libperf-gtk.so \
                "${ED}"/usr/libexec/perf-core || die
        fi

	fi

	dodoc CREDITS
	dodoc *txt Documentation/*.txt

	# perf needs this decompressed to print out tips for users
	docompress -x /usr/share/doc/${PF}/tips.txt

	doman Documentation/*.1
}

pkg_postinst() {
	linux-info_get_any_version

	if ! linux_config_exists; then
		einfo "No usable kernel configuration found; skipping unwinder information."
		return
	fi

	if linux_chkconfig_present UNWINDER_ORC; then
		if linux_chkconfig_present FRAME_POINTER; then
			einfo "ORC unwinding is enabled. perf can collect kernel callchains using ORC; compiler frame pointers are also present but are not required for ORC-based kernel unwinding."
		else
			einfo "ORC unwinding is enabled. perf can collect kernel callchains without compiler frame pointers, avoiding their kernel-wide overhead."
		fi
	elif linux_chkconfig_present UNWINDER_FRAME_POINTER; then
		einfo "Frame-pointer unwinding is enabled. perf can collect kernel callchains using compiler-generated frame pointers, at the cost of increased kernel code size and potentially lower performance compared with ORC."
	elif linux_chkconfig_present FRAME_POINTER; then
		einfo "Compiler frame pointers are enabled, but neither the ORC nor frame-pointer unwinder is selected. perf may have limited support for reliable kernel callchain collection."
	else
		einfo "Neither the ORC nor frame-pointer unwinder is selected, and compiler frame pointers are absent. perf can still record samples, but kernel callchains may be unavailable or incomplete."
	fi
}
