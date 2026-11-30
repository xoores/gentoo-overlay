# Copyright 2020-2022 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{10..14} )
DISTUTILS_USE_PEP517=hatchling
inherit distutils-r1

DESCRIPTION="A vibe coded KDE/Qt system tray GUI for USBGuard."
HOMEPAGE="https://github.com/gunchev/usbguard_gui"
SRC_URI="https://github.com/gunchev/usbguard_gui/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-2.0"
SLOT="0"
KEYWORDS="~amd64 ~x86"

DEPEND="
	dev-python/pyqt6
	dev-python/dbus-fast
	sys-auth/polkit
"

distutils_enable_tests pytest

python_install() {
	distutils-r1_python_install
	insinto /etc/polkit-1/rules.d/
	doins rpm/70-usbguard_gui.rules
}
