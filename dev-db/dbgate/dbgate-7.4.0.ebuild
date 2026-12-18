# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{14,15} )
inherit desktop python-single-r1 wrapper xdg

ELECTRON_VERSION="45.8.2"

DESCRIPTION="Database manager for MySQL, PostgreSQL, SQL Server, MongoDB, SQLite and others"
HOMEPAGE="https://dbgate.org/ https://github.com/dbgate/dbgate"
SRC_URI="
	https://github.com/dbgate/dbgate/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	amd64? ( https://github.com/electron/electron/releases/download/v${ELECTRON_VERSION}/electron-v${ELECTRON_VERSION}-linux-x64.zip )
"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="network-sandbox strip test"

REQUIRED_USE="${PYTHON_REQUIRED_USE}"

BDEPEND="
	${PYTHON_DEPS}
	net-libs/nodejs
	sys-apps/yarn
	app-arch/unzip
	virtual/pkgconfig
"
RDEPEND="
	${PYTHON_DEPS}
	app-accessibility/at-spi2-core
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	virtual/udev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
"

QA_PREBUILT="opt/dbgate/*"

src_unpack() {
	unpack "${P}.tar.gz"
	mkdir -p "${WORKDIR}/electron" || die
	cd "${WORKDIR}/electron" || die
	unpack "electron-v${ELECTRON_VERSION}-linux-x64.zip"
}

src_compile() {
	local node_prefix="${EPREFIX}/usr"
	if [[ -x ${EPREFIX}/usr/$(get_libdir)/node-26/bin/node ]]; then
		node_prefix="${EPREFIX}/usr/$(get_libdir)/node-26"
		export PATH="${node_prefix}/bin:${PATH}"
	fi
	[[ $(node -p 'process.versions.node.split(".")[0]') == 26 ]] ||
		die "DbGate requires Node.js 26 and its matching headers"
	[[ -f ${node_prefix}/include/node/common.gypi ]] ||
		die "Node.js 26 development headers not found in ${node_prefix}"
	grep -Eq '^[[:space:]]*#[[:space:]]*define[[:space:]]+NODE_MAJOR_VERSION[[:space:]]+26([[:space:]]|$)' \
		"${node_prefix}/include/node/node_version.h" ||
		die "Node.js headers in ${node_prefix} do not match Node.js 26"

	export HOME="${T}/home"
	export XDG_CACHE_HOME="${T}/cache"
	export npm_config_cache="${T}/npm-cache"
	export npm_config_nodedir="${node_prefix}"
	export ELECTRON_SKIP_BINARY_DOWNLOAD=1
	mkdir -p "${HOME}" "${XDG_CACHE_HOME}" || die

	# Ignore Windows-only native driver.
	# Update the locked NAN used by optional cpu-features for Node 26.
	node <<'NODE' || die
const fs = require('fs');
const manifestPath = 'plugins/dbgate-plugin-mssql/package.json';
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
if (!manifest.optionalDependencies?.msnodesqlv8) throw new Error('Missing msnodesqlv8 dependency');
delete manifest.optionalDependencies.msnodesqlv8;
fs.writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + '\n');

const lockPath = 'yarn.lock';
const lock = fs.readFileSync(lockPath, 'utf8');
const oldEntry = `nan@^2.19.0:
  version "2.19.0"
  resolved "https://registry.yarnpkg.com/nan/-/nan-2.19.0.tgz#bb58122ad55a6c5bc973303908d5b16cfdd5a8c0"
  integrity sha512-nO1xXxfh/RWNxfd/XPfbIfFk5vgLsAxUR9y5O0cHMJu/AW9U95JLXqthYHjEp+8gQ5p96K9jUp8nbVOxCdRbtw==`;
const newEntry = `nan@^2.19.0:
  version "2.30.0"
  resolved "https://registry.npmjs.org/nan/-/nan-2.30.0.tgz#66d75ca6db19616b3f58a6229f06c806c05d4661"
  integrity sha512-P5mokDkSvCGBz6mZDD/2l+w9QoICRXdCyZ9ONGmTePr40oihJg3Kpn0YU3twKd6PJnwSlLBWNQeOT6yWEV2c4A==`;
if (!lock.includes(oldEntry)) throw new Error('Unexpected NAN lock entry');
fs.writeFileSync(lockPath, lock.replace(oldEntry, newEntry));
NODE

	node adjustPackageJson --community || die
	yarn install --frozen-lockfile --non-interactive || die
	yarn setCurrentVersion || die
	yarn fillPackagedPlugins || die
	yarn plugins:copydist || die
	yarn build:api || die
	yarn build:web || die

	cd app || die
	yarn install --non-interactive || die
	# better-sqlite3 uses N-API, so its native addon can use system Node headers.
	rm -r node_modules/better-sqlite3/prebuilds || die
	(
		cd node_modules/better-sqlite3 || die
		../.bin/node-gyp rebuild --force_build=1 \
			--nodedir="${node_prefix}" || die
	) || die
	yarn predist || die
	./node_modules/.bin/electron-builder --linux --dir --x64 --publish never \
		-c.npmRebuild=false -c.electronDist="${WORKDIR}/electron" || die
}

src_install() {
	dodir /opt/dbgate
	cp -a app/dist/linux-unpacked/. "${ED}/opt/dbgate/" || die
	make_wrapper dbgate "${EPREFIX}/opt/dbgate/dbgate"
	newicon app/icon.png dbgate.png
	make_desktop_entry dbgate DbGate dbgate Development
	dodoc README.md CHANGELOG.md
}
