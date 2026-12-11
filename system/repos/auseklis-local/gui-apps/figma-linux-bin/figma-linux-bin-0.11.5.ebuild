EAPI=8

inherit desktop xdg

DESCRIPTION="Unofficial Figma desktop app for Linux, upstream release build"
HOMEPAGE="https://github.com/Figma-Linux/figma-linux"
SRC_URI="https://github.com/Figma-Linux/figma-linux/releases/download/v${PV}/figma-linux_${PV}_linux_amd64.zip -> ${P}.zip"
S="${WORKDIR}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="-* amd64"
RESTRICT="mirror strip"
QA_PREBUILT="*"

BDEPEND="app-arch/unzip"
RDEPEND="
	app-accessibility/at-spi2-core:2
	app-misc/ca-certificates
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	virtual/libudev
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libdrm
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

src_install() {
	local s
	for s in 24 128 192 256; do
		[[ -f icons/${s}x${s}.png ]] && newicon -s ${s} icons/${s}x${s}.png figma-linux.png
	done
	domenu "${FILESDIR}/figma-linux.desktop"
	dobin "${FILESDIR}/figma-linux"
	rm -f AppRun *.desktop || die
	dodir /opt/figma-linux
	cp -a . "${ED}/opt/figma-linux/" || die
	chmod -R a+rX "${ED}/opt/figma-linux" || die
	fperms 4711 /opt/figma-linux/chrome-sandbox
}
