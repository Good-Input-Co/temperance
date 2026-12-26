/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#include "traypicture.h"

#include <QTest>

class TrayPictureTest : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void takesOnlyWholePictures()
    {
        QVERIFY(TrayPicture::holds(22, 22, 22 * 22 * 4));
        QVERIFY(TrayPicture::holds(22, 22, 22 * 22 * 4 + 1));
        QVERIFY(!TrayPicture::holds(22, 22, 22 * 22 * 4 - 1));
        QVERIFY(!TrayPicture::holds(20000, 20000, 256));
        QVERIFY(!TrayPicture::holds(0, 22, 256));
        QVERIFY(!TrayPicture::holds(-8, -8, 256));
        // Sizes whose product is past what 32 bits hold.
        QVERIFY(!TrayPicture::holds(65536, 65536, 256));
        QVERIFY(!TrayPicture::holds(2147483647, 2147483647, 256));
    }
};

QTEST_GUILESS_MAIN(TrayPictureTest)
#include "TrayPictureTest.moc"
