EAPI=8

inherit desktop xdg

DESCRIPTION="Vicinae desktop launcher, upstream Linux release"
HOMEPAGE="https://github.com/vicinaehq/vicinae"
SRC_URI="https://github.com/vicinaehq/vicinae/releases/download/v${PV}/vicinae-linux-x86_64-v${PV}.tar.gz"
S="${WORKDIR}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="-* amd64"
RESTRICT="strip"

RDEPEND="
    !gui-apps/vicinae
    >=sys-libs/glibc-2.38
    dev-libs/openssl:0/3
    dev-libs/qtkeychain
    dev-libs/wayland
    >=dev-qt/qtbase-6.11:6[X,dbus,gui,network,opengl]
    >=dev-qt/qtdeclarative-6.11:6
    dev-qt/qtsvg:6
    dev-qt/qtwayland:6
    kde-frameworks/syntax-highlighting:6
    kde-plasma/layer-shell-qt:6
    media-libs/libglvnd
    net-libs/nodejs
    sci-libs/libqalculate:0/23.3
    virtual/libudev
    x11-libs/libxcb
    x11-libs/libxkbcommon
    x11-libs/xcb-util-keysyms
"

src_install() {
    dobin bin/vicinae
    exeinto /usr/libexec/vicinae
    doexe libexec/vicinae/*
    insinto /usr/share
    doins -r share/icons share/vicinae
    domenu share/applications/*.desktop
}
