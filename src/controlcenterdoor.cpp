/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#include "controlcenterdoor.h"

#include <QDBusConnection>

bool ControlCenterDoor::open()
{
    QDBusConnection bus = QDBusConnection::sessionBus();
    return bus.registerObject(QLatin1String(Path), this, QDBusConnection::ExportScriptableSlots | QDBusConnection::ExportScriptableSignals)
        && bus.registerService(QLatin1String(Service));
}

void ControlCenterDoor::setShown(bool shown)
{
    if (m_shown == shown)
        return;
    m_shown = shown;
    if (!shown)
        m_volume = QRect();
    Q_EMIT Changed(shown);
}

QStringList ControlCenterDoor::VolumePlace() const
{
    if (m_volume.isEmpty())
        return {};
    return {QString::number(m_volume.x()), QString::number(m_volume.y()), QString::number(m_volume.width()), QString::number(m_volume.height())};
}
