EAPI=8

inherit desktop xdg

DESCRIPTION="Acira Browser upstream Linux build"
HOMEPAGE="https://acirabrowser.com"
MY_PV="0.1.0-beta.13.4"
MY_IMAGE="AciraBrowser-${MY_PV}-linux-x86_64.AppImage"
SRC_URI="https://github.com/Acira-dev/AciraBrowserUpdates/releases/download/v${MY_PV}-linux-24e08e3c/${MY_IMAGE}"
S="${WORKDIR}/squashfs-root"
LICENSE="AGPL-3"
SLOT="0"
KEYWORDS="-* amd64"
RESTRICT="mirror strip"
QA_PREBUILT="*"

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

src_unpack() {
	cp "${DISTDIR}/${MY_IMAGE}" image || die
	chmod +x image || die
	./image --appimage-extract > /dev/null || die
}

src_install() {
	newicon -s 512 usr/share/icons/hicolor/512x512/apps/AciraBrowser.png acira-browser.png
	domenu "${FILESDIR}/acira-browser.desktop"
	dobin "${FILESDIR}/acira-browser"
	rm -r AppRun usr acira-browser.desktop AciraBrowser.png .DirIcon || die
	dodir /opt/acira-browser
	cp -a . "${ED}/opt/acira-browser/" || die
	chmod -R a+rX "${ED}/opt/acira-browser" || die
}
