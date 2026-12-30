# Temperance

How to install and remove a built copy of Temperance, a Status Bar widget for KDE
Plasma.

It runs only on the Plasma and Qt versions it was built for. The installer warns
you if yours differ, and the panel then shows only that Temperance needs an update.

## Install

Double-click `install-system.sh` and choose **Execute**, or open this folder in a
terminal and run:

```bash
./install-system.sh
```

It asks for your password, installs Temperance and restarts the panel. Your
windows stay open. At the end it says whether the panel has loaded the new
version. If it hasn't, sign out and back in.

If the installer says KDE's calendar library is missing, install `kcalendarcore`
and run it again.

The first time:

1. Right-click the panel and choose **Add Widgets…**.
2. Search for **Temperance** and drag it onto the panel.
3. Remove Plasma's **System Tray** and **Digital Clock**, so nothing shows twice.

Right-click Temperance and choose **Configure Temperance** to set the highlight
color, link calendars, and choose which tray icons become Control Center buttons.
Those leave the tray page.

If you have version 1.0.0, remove that widget and its package first. Its name
changed in 1.1.0, so an update can't replace it.

## Remove

```bash
./uninstall-system.sh
```

It puts Plasma's System Tray back in Temperance's place, so notifications still
show, and restarts the panel. Add the **Digital Clock** back from **Add
Widgets…**.
