# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	allocator-api2@0.2.22
	anstream@1.0.1
	anstyle-parse@1.0.1
	anstyle-query@1.1.6
	anstyle-wincon@3.0.12
	anstyle@1.0.15
	anyhow@1.0.105
	approx@0.5.1
	autocfg@1.5.2
	bitflags@2.13.3
	block-buffer@0.12.3
	block2@0.6.2
	by_address@1.2.1
	byteorder@1.5.1
	castaway@0.2.4
	cc@1.16.0
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	clang-format@0.3.0
	clap@4.6.10
	clap_builder@4.6.10
	clap_derive@4.6.9
	clap_lex@1.1.2
	codespan-reporting@0.11.1
	codespan-reporting@0.13.1
	colorchoice@1.0.6
	comfy-table@8.0.1
	compact_str@0.9.1
	const-oid@0.10.3
	convert_case@0.10.0
	convert_case@0.6.0
	cpufeatures@0.3.2
	crossterm@0.29.0
	crossterm_winapi@0.9.1
	crypto-common@0.2.2
	ctrlc@3.5.4
	cxx-build@1.0.206
	cxx-gen@0.7.206
	cxx-qt-build@0.10.0
	cxx-qt-gen@0.10.0
	cxx-qt-lib@0.10.0
	cxx-qt-macro@0.10.0
	cxx-qt@0.10.0
	cxx@1.0.206
	cxxbridge-cmd@1.0.206
	cxxbridge-flags@1.0.206
	cxxbridge-macro@1.0.206
	darling@0.24.1
	darling_core@0.24.1
	darling_macro@0.24.1
	deranged@0.5.9
	derive_more-impl@2.1.1
	derive_more@2.1.1
	digest@0.11.3
	dispatch2@0.3.1
	document-features@0.2.12
	either@1.19.0
	equivalent@1.0.3
	errno@0.3.15
	find-msvc-tools@0.1.18
	foldhash@0.2.0
	getrandom@0.4.4
	hashbrown@0.17.2
	heck@0.5.0
	hybrid-array@0.4.16
	ident_case@1.0.1
	indexmap@2.15.0
	indoc@2.0.9
	instability@0.3.14
	is_terminal_polyfill@1.70.2
	itertools@0.14.0
	itoa@1.0.19
	jobserver@0.1.36
	kasuari@0.4.16
	libc@0.2.192
	libm@0.2.16
	line-clipping@0.3.9
	link-cplusplus@1.0.12
	linux-raw-sys@0.12.1
	litrs@1.1.0
	lock_api@0.4.14
	log@0.4.35
	lru@0.18.5
	memchr@2.8.4
	mio@1.2.6
	nix@0.32.0
	num-conv@0.2.2
	num-traits@0.2.19
	num_threads@0.1.8
	objc2-encode@4.1.0
	objc2@0.6.5
	once_cell_polyfill@1.70.2
	palette@0.7.7
	palette_derive@0.7.7
	palette_math@0.7.7
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	portable-atomic@1.15.0
	powerfmt@0.2.1
	proc-macro2@1.0.113
	qt-build-utils@0.10.0
	quote@1.0.47
	r-efi@7.2.0
	ratatui-core@0.1.2
	ratatui-crossterm@0.1.2
	ratatui-widgets@0.3.2
	ratatui@0.30.2
	redox_syscall@0.5.18
	rustc_version@0.4.1
	rustix@1.1.7
	rustversion@1.0.23
	ryu@1.0.23
	scopeguard@1.2.0
	scratch@1.0.9
	semver@1.0.28
	serde@1.0.230
	serde_core@1.0.230
	serde_derive@1.0.230
	serde_json@1.0.157
	sha2@0.11.3
	shlex@2.0.1
	signal-hook-mio@0.2.5
	signal-hook-registry@1.4.9
	signal-hook@0.3.18
	smallvec@1.16.7
	static_assertions@1.1.0
	strsim@0.11.1
	strum@0.28.0
	strum_macros@0.28.0
	syn@2.0.119
	syn@3.0.12
	termcolor@1.4.1
	thiserror-impl@1.0.69
	thiserror-impl@2.0.27
	thiserror@1.0.69
	thiserror@2.0.27
	time-core@0.1.9
	time@0.3.55
	typenum@1.20.1
	unicode-ident@1.0.27
	unicode-segmentation@1.14.0
	unicode-truncate@2.0.1
	unicode-width@0.1.14
	unicode-width@0.2.3
	utf8parse@0.2.2
	wasi@0.11.1+wasi-snapshot-preview1
	which@8.0.7
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-link@0.101.0
	windows-link@0.2.1
	windows-sys@0.101.0
	windows-sys@0.61.2
	zmij@1.0.23
"

RUST_MIN_VER="1.100.1"
CARGO_OPTIONAL=1

inherit cargo

DESCRIPTION="AMD Ryzen CPU management and monitoring tool (cli-only version)"
HOMEPAGE="https://github.com/delfianto/zentools"
SRC_URI="
	${HOMEPAGE}/releases/download/v${PV}/zentools-${PV}.tar.gz
	${CARGO_CRATE_URIS}
"

S="${WORKDIR}/zentools-${PV}"

LICENSE="MIT"

# Dependent crate licenses
LICENSE+=" Apache-2.0 MIT Unicode-3.0 ZLIB"

SLOT="0"
KEYWORDS="~amd64"

DEPEND="sys-libs/glibc"
RDEPEND="${DEPEND}"

# Lines 191-223 are needed until Gentoo recognizes Rust slot >=1.100.1
BDEPEND="
	|| (
		>=dev-lang/rust-1.100.1:1.100.1
		>=dev-lang/rust-bin-1.100.1:1.100.1
	)
"

pkg_setup() {
	if [[ ${MERGE_TYPE} != binary ]]; then
		local rust_type
		if has_version -b '>=dev-lang/rust-1.100.1:1.100.1'; then
			rust_type=source
		elif has_version -b '>=dev-lang/rust-bin-1.100.1:1.100.1'; then
			rust_type=binary
		else
			die "Rust 1.100.1 slot is not installed"
		fi

		local rust_prefix
		rust_prefix=$(get_rust_path "${BROOT}" 1.100.1 "${rust_type}") || die
		export PATH="${rust_prefix}bin:${PATH}"
		export CARGO="${rust_prefix}bin/cargo"
		export RUSTC="${rust_prefix}bin/rustc"
	fi
}

src_unpack() {
	cargo_src_unpack
}

src_test() {
	cargo_src_test
}

src_configure() {
	cargo_src_configure --bin zentools --locked
}

src_compile() {
	cargo_src_compile
}

src_install() {
	dobin "$(cargo_target_dir)/zentools"
	dosym zentools /usr/bin/zen-epp
	dosym zentools /usr/bin/zen-smu
	dosym zentools /usr/bin/zen-mem

	insinto /usr/share/licenses/${PN}
	doins LICENSE
	dodoc README.md
}
