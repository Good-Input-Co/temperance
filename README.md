<p align="center">
  <img src="assets/readme/hero-bar.jpg" alt="Control Center open under the Status Bar" width="100%">
</p>

<h1><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/name-dark.png"><img src="assets/readme/name-light.png" alt="Temperance" width="404"></picture></h1>

A Status Bar for KDE Plasma: notifications, weather, battery, common controls,
the System Tray and the time, in one panel widget.

<p>
  <a href="#install"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-install-dark.png"><img src="assets/readme/pill-install-light.png" alt="Install" width="88"></picture></a>
  <a href="#controls"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-controls-dark.png"><img src="assets/readme/pill-controls-light.png" alt="Controls" width="106"></picture></a>
  <a href="docs/README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-docs-dark.png"><img src="assets/readme/pill-docs-light.png" alt="Docs" width="80"></picture></a>
  <a href="https://shuffleplasma.com"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-shuffle-dark.png"><img src="assets/readme/pill-shuffle-light.png" alt="Shuffle for Plasma" width="189"></picture></a>
</p>

For KDE Plasma 6, tested on Plasma 6.8.3. Free and open source.

## What you get

<table>
  <tr>
    <td width="50%" valign="top"><img src="assets/readme/features/notifications-bar.jpg" alt="A notification passing through the Status Bar"><br><b>Notifications &amp; Events</b><br>Notifications pass through the bar, then wait in a history under today's events.</td>
    <td width="50%" valign="top"><img src="assets/readme/features/control-bar.jpg" alt="Control Center opened from the Status Bar"><br><b>Control Center</b><br>Volume, brightness, connections, Keep awake and, where supported, performance profiles. Sleep, Restart and Shut down sit in its header.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="assets/readme/features/calendar-bar.jpg" alt="The calendar opened from the clock in the Status Bar"><br><b>Clock and calendar</b><br>The time, and the date if you like. Tap for a month with holidays and your calendars.</td>
    <td width="50%" valign="top"><b>System Tray</b><br>App and device icons, each shown in the bar, the popup, or nowhere.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><b>Weather</b><br>Current conditions and temperature, off until you turn it on.</td>
    <td width="50%" valign="top"><b>Fits the panel</b><br>Fills the free space, slims for thin panels and stops pages above a bottom dock.</td>
  </tr>
</table>

It replaces Plasma's System Tray presentation and brings its own clock, which you can turn off.

## Controls

<table>
  <tr><th>Task</th><th>Touch</th><th>Keyboard</th></tr>
  <tr><td><b>Notifications &amp; Events</b></td><td>Tap the bell</td><td>—</td></tr>
  <tr><td><b>Control Center</b></td><td>Tap the network icon</td><td>—</td></tr>
  <tr><td><b>System Tray</b></td><td>Tap the tray icon</td><td>—</td></tr>
  <tr><td><b>Calendar</b></td><td>Tap the clock</td><td>—</td></tr>
  <tr><td><b>Weather</b></td><td>Tap the weather icon</td><td>—</td></tr>
</table>

Tap an open page's icon again to close it. Every other input is in [docs/INPUT.md](docs/INPUT.md).

## Install

**Quick start** for Arch Linux or CachyOS with Plasma 6, in Konsole:

```bash
sudo pacman -Syu
git clone https://github.com/Good-Input-Co/temperance.git
cd temperance && ./packaging/build-release.sh
cd release/Temperance-*/ && ./install-system.sh
```

Then put Temperance on the panel (step 4). Every step, explained, is below.

<details>
<summary>Step by step</summary>

These steps are for Arch Linux or CachyOS running KDE Plasma 6.7 or newer in a
Wayland session, the default on both. Temperance is built on your computer
from this page's code, so you type a few commands into **Konsole**, Plasma's
terminal. Open it from the application launcher.

### 1. What you need

Check your Plasma version. It must say 6.7 or higher:

```bash
plasmashell --version
```

Bring the computer up to date. If you just did this for another part of the
suite, skip it:

```bash
sudo pacman -Syu
```

Restart the computer only if that update installed a new `kwin`,
`plasma-workspace` or kernel (`linux`, or `linux-cachyos` on CachyOS): Temperance is built against what is
installed, so that has to be what is running.

Then install what the build needs. Type your password when asked, and answer
`Y`:

```bash
sudo pacman -S --needed base-devel git cmake ninja python dbus extra-cmake-modules qt6-base qt6-declarative qt6-tools kcalendarcore kconfig kcoreaddons kiconthemes ki18n kitemmodels kjobwidgets kio kservice kstatusnotifieritem kwindowsystem kxmlgui kpackage libplasma plasma-workspace pulseaudio-qt libkscreen layer-shell-qt powerdevil kdeclarative kcmutils kirigami ksvg breeze-icons kdeplasma-addons ttf-dejavu noto-fonts
```

If pacman says a package **is up to date -- skipping**, or **there is nothing
to do**, that is normal: it is already installed.

### 2. Download

This puts the code in a folder called `temperance` in your home folder. Use
`git`, not GitHub's Download ZIP: the build reads the download's history.

```bash
cd ~
git clone https://github.com/Good-Input-Co/temperance.git
cd temperance
```

### 3. Install

Build it. It ends with **Built
release/Temperance-…tar.gz**:

```bash
./packaging/build-release.sh
```

Then install what it built. It asks for your password in Konsole (nothing
shows as you type) and restarts the panel, which blinks out for a moment; your
windows stay open:

```bash
cd release/Temperance-*/
./install-system.sh
```

It ends with **Installed Temperance and restarted the panel**.

### 4. Put it on the panel

1. Right-click an empty part of the panel and choose **Add Widgets…**.
2. Search for **Temperance** and drag it onto the panel. It needs a
   horizontal panel, such as Plasma's own along the bottom.
3. Temperance brings its own tray, notifications and clock. Remove Plasma's
   **System Tray** and **Digital Clock** from that panel, so they don't show
   twice: right-click each and choose **Remove**, or remove them in the
   panel's edit mode.

### 5. Check it worked

- The bar shows a bell, a network icon, the battery where there is one, a tray
  icon and the time.
- Tap the clock: a month calendar opens. Tap it again to close it.
- Tap the network icon: Control Center opens, with volume, brightness and
  connections.

**Configure Temperance**, in the widget's right-click menu, sets the highlight
colour, which tray entries show, and linked calendars.

### 6. Update

After every Plasma or Qt update, the panel says Temperance needs an update.
Build and install it again, which also brings in a newer Temperance:

```bash
cd ~/temperance
git pull
./packaging/build-release.sh
cd release/Temperance-*/
./install-system.sh
```

Upgrading from 1.0.0: remove the old widget from the panel first, then add
Temperance as a new widget.

### 7. Uninstall

```bash
cd ~/temperance
./packaging/uninstall-system.sh
```

It asks for your password, takes Temperance off every panel and puts Plasma's
System Tray back in its place, so notifications show again. Put the clock back
from **Add Widgets…**: **Digital Clock**. To delete the download too, run
`rm -rf ~/temperance`.

</details>

## Details

<details>
<summary>Status Bar and notifications</summary>

The bar shows recent notifications, weather, battery, tray entries, and the time over the optional date. If enabled, volume or brightness changes show briefly. Turned-off sections give their space to the rest.

An app's notifications group together and keep the app's own actions, such as reply. Critical and selected system alerts show as larger banners with the app's buttons, kept until answered unless you set a time. The bell shows how many are waiting, or just the bell.
</details>

<details>
<summary>Calendar, Control Center and tray</summary>

The calendar is a small card in the corner. Link calendars by pasting their private iCal address from Google, iCloud or Outlook; they are read-only and refresh every ten minutes. Today's next timed event shows in the bar.

Control Center's header always shows Shut down and keeps Lock and Log out behind More. Each other control can stand, wait behind More, or hide. Controls the machine lacks are left out. Control Center and the tray work with notifications or weather off.
</details>

<details>
<summary>Settings and privacy</summary>

**Configure Temperance**, in the widget's menu, opens Shuffle Settings where installed, otherwise:

- **Tray Entries**: where each tray entry appears.
- **Appearance**: session controls, highlight color, width, notification and weather sections, the bell, temperature unit, weather app, clock and font, important alerts, popup pin, Control Center entries.
- **Calendar**: linked calendars and their colors.

The temperature comes from Plasma's Weather widget. Only when that has had none for a minute, and the online fallback is on, Temperance asks Open-Meteo about once an hour, sending the widget's place rounded to about 11 km (7 miles). Where the widget gives only a place's name, that name is sent once after sign-in to find it.
</details>

## For developers

<details>
<summary>Building, checks and attribution</summary>

Read `AGENTS.md` first; `docs/README.md` indexes the docs.

Building needs C++20, CMake, Ninja, ECM, Qt 6.9 and KDE Frameworks 6.20 or newer, with development files for Plasma, PlasmaQuick, Qt Concurrent/Core/DBus/Gui/Network/Quick/Widgets, KCalendarCore, PulseAudioQt, libkscreen, and Plasma Workspace's NotificationManager and KWorkspace; the tests add LayerShellQt.

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build
tests/verify.sh                    # the repository checks
./packaging/build-release.sh   # the release archive
```

The tray host in `src/`, `libdbusmenuqt/` and `qml/` derives from KDE Plasma Workspace 6.7.4; `tools/upstream.sh` records it file by file.
</details>

## Part of Shuffle

Temperance works on its own. Shuffle calls it Status.
[Shuffle for Plasma](https://shuffleplasma.com) is a touch-first desktop with
the parts already set up to work together.

<p align="center">
<a href="https://github.com/Good-Input-Co/kadunce"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-kadunce-dark.png"><img src="assets/readme/dock-kadunce-light.png" alt="Kadunce" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/tettegouche"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-tettegouche-dark.png"><img src="assets/readme/dock-tettegouche-light.png" alt="Tettegouche" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/temperance"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-temperance-dark.png"><img src="assets/readme/dock-temperance-light.png" alt="Temperance" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/gooseberry"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-gooseberry-dark.png"><img src="assets/readme/dock-gooseberry-light.png" alt="Gooseberry" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/split-rock"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-split-rock-dark.png"><img src="assets/readme/dock-split-rock-light.png" alt="Split Rock" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/shuffle-keyboard"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-shuffle-keyboard-dark.png"><img src="assets/readme/dock-shuffle-keyboard-light.png" alt="Shuffle Keyboard" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/output-browser"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-output-dark.png"><img src="assets/readme/dock-output-light.png" alt="Output Browser" width="112"></picture></a>
</p>

## Help and bugs

Report a bug in this repository's [Issues](../../issues).

## License

Licensed GPL-2.0-or-later ([LICENSE](LICENSE)); see the SPDX headers, [LICENSES](LICENSES), and [docs/THIRD_PARTY_NOTICES.md](docs/THIRD_PARTY_NOTICES.md) for per-file terms and attribution. The project names and marks are not covered by that licence; see [docs/TRADEMARKS.md](docs/TRADEMARKS.md).

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/good-input-white.png"><img src="assets/readme/good-input-ink.png" alt="Good Input" width="140"></picture><br><i>Good software starts with good input.</i></p>
