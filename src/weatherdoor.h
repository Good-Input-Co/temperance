/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#pragma once

#include <QObject>
#include <QString>

// The door other programs read the bar's temperature by, one for the whole
// shell however many Status Bars it shows. docs/PANELS.md § The weather's
// door is its contract; its scriptable members are the interface.
class WeatherDoor : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "co.goodinput.Temperance.Weather")

public:
    static constexpr char Service[] = "co.goodinput.Temperance";
    static constexpr char Path[] = "/Weather";

    using QObject::QObject;

    // False when the bus or the path is taken; nothing else needs the door.
    bool open();
    void setTemperature(const QString &text);

public Q_SLOTS:
    // As the bar writes it, such as 24°; empty while it isn't shared or not
    // known.
    Q_SCRIPTABLE QString Temperature() const { return m_temperature; }

Q_SIGNALS:
    Q_SCRIPTABLE void Changed(const QString &temperature);

private:
    QString m_temperature;
};
