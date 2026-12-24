/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#include "controlcenterdoor.h"

#include <QDBusConnection>
#include <QDBusMessage>
#include <QSignalSpy>
#include <QTest>

class ControlCenterDoorTest : public QObject
{
    Q_OBJECT

private:
    // As another program reaches it, over a connection of its own.
    static QDBusMessage ask(const QString &method, const QVariantList &arguments = {})
    {
        QDBusMessage message = QDBusMessage::createMethodCall(QLatin1String(ControlCenterDoor::Service), QLatin1String(ControlCenterDoor::Path),
                                                              QStringLiteral("co.goodinput.Temperance.ControlCenter"), method);
        message.setArguments(arguments);
        return QDBusConnection::connectToBus(QDBusConnection::SessionBus, QStringLiteral("other")).call(message, QDBus::BlockWithGui);
    }

private Q_SLOTS:
    void opensSaysAndAsks()
    {
        ControlCenterDoor door;
        QVERIFY(door.open());
        QSignalSpy asked(&door, &ControlCenterDoor::asked);
        QSignalSpy changed(&door, &ControlCenterDoor::Changed);

        QCOMPARE(ask(QStringLiteral("Shown")).arguments().value(0), QVariant(false));
        door.setShown(true);
        door.setShown(true);
        QCOMPARE(changed.size(), 1);
        QCOMPARE(ask(QStringLiteral("Shown")).arguments().value(0), QVariant(true));

        QCOMPARE(ask(QStringLiteral("Toggle"), {QStringLiteral("eDP-1")}).type(), QDBusMessage::ReplyMessage);
        QCOMPARE(asked.size(), 1);
        QCOMPARE(asked.first().first().toString(), QStringLiteral("eDP-1"));
        door.setVolumePlace(QRect(900, 120, 260, 40));
        QCOMPARE(ask(QStringLiteral("VolumePlace")).arguments().value(0).toStringList(), QStringList({QStringLiteral("900"), QStringLiteral("120"), QStringLiteral("260"), QStringLiteral("40")}));
        door.setShown(false);
        QVERIFY(ask(QStringLiteral("VolumePlace")).arguments().value(0).toStringList().isEmpty());
        // Its own workings are not on the bus.
        QCOMPARE(ask(QStringLiteral("setShown"), {false}).type(), QDBusMessage::ErrorMessage);
    }
};

QTEST_GUILESS_MAIN(ControlCenterDoorTest)
#include "ControlCenterDoorTest.moc"
