# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="Reverse engineering tool for linux games"
HOMEPAGE="https://github.com/korcankaraokcu/PINCE"
SRC_URI="https://github.com/korcankaraokcu/PINCE/releases/download/v${PV}/PINCE-x86_64.AppImage -> ${P}.AppImage"
S="${WORKDIR}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="bindist mirror strip"

RDEPEND="
	dev-libs/glib:2
	dev-libs/wayland
	media-libs/fontconfig
	media-libs/freetype
	media-libs/libglvnd
	x11-libs/libdrm
	x11-libs/libxkbcommon[X]
	x11-libs/xcb-util-keysyms
	x11-libs/xcb-util-wm
	|| ( sys-auth/polkit app-admin/sudo )
"
BDEPEND="app-misc/pax-utils"

QA_PREBUILT="*"
REQUIRES_EXCLUDE="ld-linux.so.2"

src_unpack() {
	cp "${DISTDIR}/${P}.AppImage" "${S}" || die
	chmod +x "${P}.AppImage" || die
	./"${P}.AppImage" --appimage-extract >/dev/null 2>&1 || die "Failed to unpack AppImage"
	rm "${P}.AppImage" squashfs-root/.DirIcon || die
	mv squashfs-root/* . || die
	rmdir squashfs-root || die
}

src_prepare() {
	default

	local QT=( usr/conda/lib/python3.*/site-packages/PyQt6 )
	for F in "${QT}"/*.abi3.so; do
		for L in $(scanelf -qF '%n#F' "${F}" | tr ',' ' '); do
			if [[ ${L} == libQt6* && ! -e ${QT}/Qt6/lib/${L} ]]; then
				rm "${F}" || die
				break
			fi
		done
	done
	rm "${QT}"/Qt6/plugins/{imageformats/libqtiff,platformthemes/libqgtk3,printsupport/libcupsprintersupport}.so || die

	sed -i \
		-e "s|^APPDIR=.*|APPDIR=\"${EPREFIX}/opt/${PN}\"|" \
		-e "s|\"\$APPIMAGE\"|\"${EPREFIX}/opt/${PN}/AppRun\"|g" \
		AppRun || die
	sed -i -e 's|^Exec=.*|Exec=pince|' PINCE.desktop || die
}

src_install() {
	doicon usr/share/icons/hicolor/512x512/apps/PINCE.png
	domenu PINCE.desktop

	dodir /opt/${PN}
	cp -a AppRun opt usr "${ED}/opt/${PN}/" || die
	dosym -r /opt/${PN}/AppRun /usr/bin/pince
}
