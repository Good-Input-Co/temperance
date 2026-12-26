<p align="center">
  <img src="assets/readme/hero-bar.jpg" alt="Control Center open under the bar on a Shuffle desktop, with volume, brightness and six buttons" width="100%">
</p>

<h1><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/name-dark.png"><img src="assets/readme/name-light.png" alt="Temperance" width="404"></picture></h1>

Your notifications, quick settings, system tray, weather and clock in one KDE
Plasma panel widget. Temperance takes the place of Plasma's System Tray and
Digital Clock. Made for touch, and it works with a mouse too.

<p>
  <a href="#install"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-install-dark.png"><img src="assets/readme/pill-install-light.png" alt="Install" width="88"></picture></a>
  <a href="#controls"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-controls-dark.png"><img src="assets/readme/pill-controls-light.png" alt="Controls" width="106"></picture></a>
  <a href="docs/README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-docs-dark.png"><img src="assets/readme/pill-docs-light.png" alt="Docs" width="80"></picture></a>
  <a href="https://shuffleplasma.com"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-shuffle-dark.png"><img src="assets/readme/pill-shuffle-light.png" alt="Shuffle for Plasma" width="189"></picture></a>
</p>

Free and open source, for KDE Plasma 6.7 or newer. Tested on every Plasma
release since 6.7. Works on its own; part of Shuffle for Plasma.

## What you get

<table>
  <tr>
    <td width="50%" valign="top"><img src="assets/readme/features/notifications-bar.jpg" alt="One line in the bar reading &quot;Recordbox, New album added: Road Trip&quot;, beside a count of 2"><br><b>Notifications &amp; Events</b><br>A new notification shows as a line in the bar. Tap the bell, or its count, for the full list and today's events.</td>
    <td width="50%" valign="top"><img src="assets/readme/features/control-bar.jpg" alt="Control Center with volume and brightness levels above buttons for Networks, Bluetooth, Cards, KDE Connect, Keyboard and Keep awake"><br><b>Control Center</b><br>Volume, brightness, networks, Bluetooth and Keep awake, with power buttons at the top. You choose which buttons show.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="assets/readme/features/calendar-bar.jpg" alt="December beside three days of events, with Film night at 8:00 p.m."><br><b>Clock and calendar</b><br>Tap the time for a month with holidays, the calendars you link and the next few days.</td>
    <td width="50%" valign="top"><img src="assets/readme/features/weather-1226.jpg" alt="The right end of the Status Bar, with a moon and 26 degrees beside the connection and battery icons"><br><b>Weather</b><br>The temperature in the bar, and the forecast a tap away. Off until you turn it on.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><b>System Tray</b><br>Your apps' and devices' icons, sorted into groups. Choose which stay in the bar and which stay hidden.</td>
    <td width="50%" valign="top"><b>Fits your panel</b><br>Uses the space beside your other widgets, and slims down on a thin panel.</td>
  </tr>
</table>

The pictures are from a Shuffle desktop, which draws its own clock. Elsewhere it's
at Temperance's right end. Control Center's buttons have changed:
one that's on is gray with a colored icon. **Cards** needs Kadunce, a separate app.

## Controls

<table>
  <tr><th>Task</th><th>Touch</th><th>Keyboard</th></tr>
  <tr><td><b>Notifications &amp; Events</b></td><td>Tap the bell</td><td>—</td></tr>
  <tr><td><b>Control Center</b></td><td>Tap the network icon</td><td>—</td></tr>
  <tr><td><b>System Tray</b></td><td>Tap the tray icon</td><td>—</td></tr>
  <tr><td><b>Calendar</b></td><td>Tap the clock</td><td>—</td></tr>
  <tr><td><b>Weather</b></td><td>Tap the weather icon</td><td>—</td></tr>
</table>

Tap the icon again to close its page. Every tap and key, and what happens, is in
[docs/INPUT.md](docs/INPUT.md).

## Install

**Quick start** for Arch Linux or CachyOS with Plasma 6.7 or newer. Paste this
into Konsole, Plasma's terminal:

```bash
sudo pacman -Syu --needed base-devel git cmake ninja python dbus extra-cmake-modules qt6-base qt6-declarative qt6-tools kcalendarcore kconfig kcoreaddons kiconthemes ki18n kitemmodels kjobwidgets kio kservice kstatusnotifieritem kwindowsystem kxmlgui kpackage libplasma plasma-workspace pulseaudio-qt libkscreen layer-shell-qt powerdevil kdeclarative kcmutils kirigami ksvg breeze-icons kdeplasma-addons ttf-dejavu noto-fonts
git clone https://github.com/Good-Input-Co/temperance.git
cd temperance && ./packaging/build-release.sh
cd release/Temperance-*/ && ./install-system.sh
```

It builds the widget, runs its tests, asks for your password and restarts the
panel. Then right-click the panel, choose **Add Widgets…** and drag
**Temperance** onto it. Remove Plasma's System Tray and Digital Clock, so
nothing shows twice. If the first line updated Plasma or the kernel, restart the
computer.

After every Plasma or Qt update, build and install it again (step 6). Until you
do, Temperance shows only a message that it needs an update.

<details>
<summary>Step by step</summary>

Temperance is built on your computer from the code on this page. Open **Konsole**
from the application launcher to type the commands. You need a Wayland session,
the default on Arch Linux and CachyOS.

### 1. What you need

Check your Plasma version. It must say 6.7 or higher:

```bash
plasmashell --version
```

Then run the quick start's first line, from `sudo pacman` to `noto-fonts`. It
updates the computer and installs what the build needs. Type your password when
asked, and answer `Y`.

Restart if that updated `kwin`, `plasma-workspace` or the kernel (`linux`, or
`linux-cachyos` on CachyOS). Temperance is built for the versions you have
installed, so those need to be the ones that are running.

### 2. Download

This puts the code in a folder called `temperance` in your home folder. Use
`git`, not GitHub's Download ZIP, because the build reads the Git history.

```bash
cd ~
git clone https://github.com/Good-Input-Co/temperance.git
cd temperance
```

### 3. Install

Build it. This also runs the tests, and ends with **Built** and the path of a
`Temperance-…tar.gz` file:

```bash
./packaging/build-release.sh
```

Then install what it built. Nothing shows as you type the password. The panel
disappears for a moment as it restarts, and your windows stay open:

```bash
cd release/Temperance-*/
./install-system.sh
```

It says **Installed Temperance and restarted the panel**. If it adds that the
panel hasn't loaded it yet, sign out and back in.

### 4. Put it on the panel

1. Right-click the panel and choose **Add Widgets…**.
2. Search for **Temperance** and drag it onto a horizontal panel, such as
   Plasma's own along the bottom.
3. Right-click Plasma's **System Tray** and **Digital Clock** on that panel and
   choose **Remove**, so nothing shows twice.

### 5. Check it worked

- The bar shows a bell, a network icon, a tray icon and the time, and a battery
  if your computer has one.
- Tap the clock. A month calendar opens.
- Tap the network icon. Control Center opens.

Right-click Temperance and choose **Configure Temperance** to set it up.

### 6. Update

This also gets the newest Temperance:

```bash
cd ~/temperance
git pull
./packaging/build-release.sh
cd release/Temperance-*/
./install-system.sh
```

### 7. Uninstall

```bash
cd ~/temperance
./packaging/uninstall-system.sh
```

It asks for your password and takes Temperance off every panel. It puts Plasma's
System Tray back, so notifications still show. Add the **Digital Clock** back
from **Add Widgets…**. To delete the download too, run `rm -rf ~/temperance`.

</details>

## Details

<details>
<summary>Status Bar and notifications</summary>

The bar shows recent notifications, weather, battery, tray icons and the time, with the date if you like. Turn a part off and the others use its space.

An app's notifications group together and keep the app's own actions, such as reply. Critical and selected system alerts show as larger banners, timed or kept until dismissed. The bell shows how many are waiting, or just the bell.
</details>

<details>
<summary>Calendar, Control Center and tray</summary>

**Calendar:** link a Google, iCloud or Outlook calendar by pasting its private iCal address in the settings. Temperance reads it every ten minutes and can't change it.

**Control Center:** Sleep, Restart and Shut down are at the top, Lock and Log out under **More**. You can move or hide all but Shut down. Controls your computer doesn't have don't appear.

**Performance:** on an ASUS ROG Flow Z13 with the `z13ctl-plus` helper, a Performance page sets power profiles, the fan curve and the charge limit.
</details>

<details>
<summary>Settings and privacy</summary>

**Configure Temperance**, in the widget's right-click menu, has three pages. On a Shuffle desktop it opens Shuffle Settings instead.

- **Tray Entries**: where each tray icon appears.
- **Appearance**: highlight color, width, clock, weather, notifications, important alerts and Control Center's buttons.
- **Calendar**: linked calendars and their colors.

The temperature comes from Plasma's Weather widget. Only when that has had none for a minute, and the online fallback is on, Temperance asks Open-Meteo about once an hour, sending the widget's place rounded to about 11 km (7 miles). Where the widget gives only a place's name, that name is sent once after sign-in to find it.
</details>

## For developers

<details>
<summary>Building, checks and attribution</summary>

Start with [AGENTS.md](AGENTS.md), the rules for working here, and
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), how it works.
[docs/README.md](docs/README.md) lists every other page.

The build needs C++20, Qt 6.9 or newer and KDE Frameworks 6.20 or newer. The
quick start lists the packages.

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build
tests/verify.sh                 # every check, before a change
./packaging/build-release.sh    # the release archive
```

The tray code in `src/`, `libdbusmenuqt/` and `qml/` comes from KDE Plasma Workspace 6.7.4. `tools/upstream.sh` lists each file.
</details>

## Part of Shuffle

Temperance works on any Plasma desktop.
[Shuffle for Plasma](https://shuffleplasma.com) is a desktop for any PC, especially
tablets, with all the parts set up to work together. It calls Temperance **Status**.

<p align="center">
<a href="https://github.com/Good-Input-Co/kadunce"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-kadunce-dark.png"><img src="assets/readme/dock-kadunce-light.png" alt="Kadunce" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/tettegouche"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-tettegouche-dark.png"><img src="assets/readme/dock-tettegouche-light.png" alt="Tettegouche" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/temperance"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-temperance-dark.png"><img src="assets/readme/dock-temperance-light.png" alt="Temperance" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/gooseberry"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-gooseberry-dark.png"><img src="assets/readme/dock-gooseberry-light.png" alt="Gooseberry" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/split-rock"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-split-rock-dark.png"><img src="assets/readme/dock-split-rock-light.png" alt="Split Rock" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/shuffle-keyboard"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-shuffle-keyboard-dark.png"><img src="assets/readme/dock-shuffle-keyboard-light.png" alt="Shuffle Keyboard" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/output-browser"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-output-dark.png"><img src="assets/readme/dock-output-light.png" alt="Output Browser" width="112"></picture></a>
</p>

## Help and bugs

Report a bug in this repository's [Issues](../../issues). Say what you did, what
happened, and your Plasma version (`plasmashell --version`).

## License

Temperance is licensed under GPL-2.0-or-later. See [LICENSE](LICENSE). Some files
have other licenses, named at the top of each. The texts are in
[LICENSES](LICENSES), and the credits in
[docs/THIRD_PARTY_NOTICES.md](docs/THIRD_PARTY_NOTICES.md).

The project names and marks are not covered by that license. See
[docs/TRADEMARKS.md](docs/TRADEMARKS.md).

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/good-input-white.png"><img src="assets/readme/good-input-ink.png" alt="Good Input" width="140"></picture><br><i>Good software starts with good input.</i></p>
