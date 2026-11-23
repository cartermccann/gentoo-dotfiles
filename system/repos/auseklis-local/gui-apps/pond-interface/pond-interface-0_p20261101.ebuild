EAPI=8

inherit cmake font

DESCRIPTION="Pond desktop shell and locker with the perkons Hyprland adapter"
HOMEPAGE="https://github.com/bflycomputer/pond-interface"
COMMIT=f77883588cf0b27bc4c5fa5c0ee2dc1814a448a6
SRC_URI="https://github.com/bflycomputer/pond-interface/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/pond-interface-${COMMIT}"
LICENSE="BSD OFL-1.1"
SLOT="0"
KEYWORDS="amd64"

DEPEND=">=dev-qt/qtbase-6.11:6=[dbus,gui] >=dev-qt/qtdeclarative-6.11:6=[opengl,svg]
 kde-frameworks/networkmanager-qt:6 dev-libs/wayland"
BDEPEND=">=dev-qt/qtshadertools-6.11:6 virtual/pkgconfig"
RDEPEND="${DEPEND} >=gui-apps/quickshell-0.3.2[bluetooth,hyprland,layer-shell,mpris,networkmanager,notifications,pam,pipewire,screencopy,session-lock,tray,upower,wayland]
 || ( gui-apps/vicinae-bin gui-apps/vicinae ) gui-apps/hyprlock dev-qt/qtimageformats:6 dev-qt/qtwayland:6
 dev-python/pyqt6 dev-python/pygobject sys-auth/elogind sys-power/upower
 gui-apps/wl-clipboard app-misc/brightnessctl app-misc/ddcutil gnome-extra/zenity
 media-fonts/ibm-plex media-fonts/jetbrains-mono net-misc/networkmanager
 media-libs/libpulse net-wireless/iw app-misc/fastfetch sys-power/power-profiles-daemon"

PATCHES=( "${FILESDIR}/session-startup.patch" )

src_prepare() {
 cp -r "${FILESDIR}"/overlay/. . || die
 cat "${FILESDIR}/install-rules.cmake" >> CMakeLists.txt || die
 sed -i 's|lib/qt6/qml|${POND_QML_INSTALL_DIR}|g' screenshot/native/CMakeLists.txt || die
 sed -i 's|/usr/bin/systemctl|/usr/bin/loginctl|g; s|"/usr/bin/loginctl", "suspend"|"pond-session", "suspend"|g' lockscreen/session/Shell.qml || die
 find config shell lockscreen screenshot wallpaper -type f \( -name '*.qml' -o -name '*.desktop' \) -exec sed -i 's|qs -c pond-shell|pond-shell|g' {} + || die
 sed -i 's|"/usr/bin/iw"|"iw"|g' shell/wifi/State.qml || die
 cmake_src_prepare
}

src_configure() {
 local mycmakeargs=(-DBUILD_SHARED_LIBS=ON "-DPOND_QML_INSTALL_DIR=$(get_libdir)/qt6/qml" '-DCMAKE_INSTALL_RPATH=$ORIGIN')
 cmake_src_configure
}

src_compile() {
 cmake_src_compile
 local shader qsb
 qsb="$(qmake6 -query QT_INSTALL_BINS)/qsb"
 [[ -x ${qsb} ]] || die "Missing Qt shader compiler at ${qsb}"
 while IFS= read -r -d '' shader; do
  "${qsb}" --glsl '100 es,120,150' --hlsl 50 --msl 12 -o "${shader}.qsb" "${shader}" || die
 done < <(find shell lockscreen wallpaper screenshot \( -name '*.frag' -o -name '*.vert' \) -print0)
}

src_install() {
 cmake_src_install
 local qml="/usr/$(get_libdir)/qt6/qml/Pond" item
 insinto /usr/share/pond-interface
 doins -r shell lockscreen
 rm -r "${ED}"/usr/share/pond-interface/lockscreen/{greeter,frontend/system} || die
 insinto "${qml}/Daylight"
 doins -r wallpaper/daylight/.
 insinto "${qml}/Wallpaper"
 for item in wallpaper/*; do [[ ${item} == */daylight ]] || doins -r "${item}"; done
 insinto "${qml}/Screenshot"
 for item in screenshot/*; do [[ ${item} == */native ]] || doins -r "${item}"; done
 insinto /usr/share/pond-interface/config
 doins -r config/{fastfetch,gtk-3.0,gtk-4.0,glib-2.0}
 insinto /usr/share/fonts/pond
 doins config/fastfetch/fastfetch-flowers.ttf "${FILESDIR}"/fonts/*.ttf
 insinto /usr/share/doc/${PF}/fonts
 doins "${FILESDIR}"/fonts/*.txt
 insinto /usr/share/pond-interface
 doins "${FILESDIR}"/fonts.conf
 insinto /usr/share/wallpapers/pond
 newins lockscreen/frontend/assets/lock-background.png pond-dusk.png
 dobin "${FILESDIR}"/{pond-shell,pond-lock,pond-session}
 dobin "${FILESDIR}"/pond-desktop
 insinto /usr/share/pond-interface/session/dbus-1/services
 doins "${FILESDIR}/org.freedesktop.Notifications.service"
 insinto /usr/share/wayland-sessions
 doins "${FILESDIR}/pond.desktop"
 dosym /usr/share/wayland-sessions/pond.desktop /etc/ly/wayland-sessions/pond.desktop
 insinto /etc/elogind/logind.conf.d
 doins "${FILESDIR}/80-pond-lock.conf"
 insinto /etc/pam.d
 doins "${FILESDIR}"/pond-lock.pam
 mv "${ED}/etc/pam.d/pond-lock.pam" "${ED}/etc/pam.d/pond-lock" || die
 dodoc LICENSE
}
