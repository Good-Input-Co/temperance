/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#pragma once

#include <QObject>
#include <QRect>
#include <QStringList>

// The door other programs open Control Center by, one for the whole shell
// however many Status Bars it shows. docs/PANELS.md § Control Center's door
// is its contract; its scriptable members are the interface.
class ControlCenterDoor : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "co.goodinput.Temperance.ControlCenter")

public:
    static constexpr char Service[] = "co.goodinput.Temperance";
    static constexpr char Path[] = "/ControlCenter";

    using QObject::QObject;

    // False when the bus or the path is taken; nothing else needs the door.
    bool open();
    void setShown(bool shown);
    // Where the volume level is on the screen, as the page that draws it says.
    void setVolumePlace(const QRect &place) { m_volume = place; }

public Q_SLOTS:
    Q_SCRIPTABLE bool Shown() const { return m_shown; }
    // The volume level's x, y, width and height on the desktop, in logical
    // pixels; nothing while Control Center is closed.
    Q_SCRIPTABLE QStringList VolumePlace() const;
    // As a tap on the icons at the end of that display's bar; an empty name
    // is the first bar.
    Q_SCRIPTABLE void Toggle(const QString &output) { Q_EMIT asked(output); }

Q_SIGNALS:
    Q_SCRIPTABLE void Changed(bool shown);
    void asked(const QString &output);

private:
    bool m_shown = false;
    QRect m_volume;
};
