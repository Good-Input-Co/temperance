/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#include "weatherdoor.h"

#include <QDBusConnection>

bool WeatherDoor::open()
{
    QDBusConnection bus = QDBusConnection::sessionBus();
    return bus.registerObject(QLatin1String(Path), this, QDBusConnection::ExportScriptableSlots | QDBusConnection::ExportScriptableSignals)
        && bus.registerService(QLatin1String(Service));
}

void WeatherDoor::setTemperature(const QString &text)
{
    if (m_temperature == text)
        return;
    m_temperature = text;
    Q_EMIT Changed(text);
}
