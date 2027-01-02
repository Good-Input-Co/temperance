/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#include "weatherdoor.h"

#include <QDBusConnection>
#include <QDBusMessage>
#include <QSignalSpy>
#include <QTest>

class WeatherDoorTest : public QObject
{
    Q_OBJECT

private:
    // As another program reaches it, over a connection of its own.
    static QDBusMessage ask(const QString &method, const QVariantList &arguments = {})
    {
        QDBusMessage message = QDBusMessage::createMethodCall(QLatin1String(WeatherDoor::Service), QLatin1String(WeatherDoor::Path),
                                                              QStringLiteral("co.goodinput.Temperance.Weather"), method);
        message.setArguments(arguments);
        return QDBusConnection::connectToBus(QDBusConnection::SessionBus, QStringLiteral("other")).call(message, QDBus::BlockWithGui);
    }

private Q_SLOTS:
    void saysTheTemperature()
    {
        WeatherDoor door;
        QVERIFY(door.open());
        QSignalSpy changed(&door, &WeatherDoor::Changed);

        QCOMPARE(ask(QStringLiteral("Temperature")).arguments().value(0).toString(), QString());
        door.setTemperature(QStringLiteral("24°"));
        door.setTemperature(QStringLiteral("24°"));
        QCOMPARE(changed.size(), 1);
        QCOMPARE(ask(QStringLiteral("Temperature")).arguments().value(0).toString(), QStringLiteral("24°"));
        door.setTemperature({});
        QCOMPARE(changed.size(), 2);
        QCOMPARE(ask(QStringLiteral("Temperature")).arguments().value(0).toString(), QString());
        // Its own workings are not on the bus.
        QCOMPARE(ask(QStringLiteral("setTemperature"), {QStringLiteral("99°")}).type(), QDBusMessage::ErrorMessage);
    }
};

QTEST_GUILESS_MAIN(WeatherDoorTest)
#include "WeatherDoorTest.moc"
