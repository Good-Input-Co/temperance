// SPDX-FileCopyrightText: 2026 Jared Carlson
// SPDX-License-Identifier: GPL-2.0-or-later
#include "noticepicture.h"

#include <QLinearGradient>
#include <QTemporaryDir>
#include <QTest>

class NoticePictureTest : public QObject
{
    Q_OBJECT
    const QColor dark{0x24, 0x24, 0x24};
    const QColor light{0xE8, 0xE8, 0xEF};
    const QColor ghost{0xF8, 0xF8, 0xFF};
    const QColor ink{0x14, 0x14, 0x14};

    // A round mark with a hole and soft edges, on nothing.
    static QImage mark(const QBrush &brush)
    {
        QImage image(64, 64, QImage::Format_ARGB32_Premultiplied);
        image.fill(Qt::transparent);
        QPainter painter(&image);
        painter.setRenderHint(QPainter::Antialiasing);
        painter.setPen(Qt::NoPen);
        painter.setBrush(brush);
        painter.drawEllipse(6, 6, 52, 52);
        painter.setCompositionMode(QPainter::CompositionMode_Clear);
        painter.drawEllipse(22, 22, 20, 20);
        return image;
    }
    QImage on(const QImage &picture, const QColor &ground, const QColor &text) const
    {
        return NoticePicture::readable(picture, ground, text, 48).value<QImage>();
    }

private Q_SLOTS:
    void lostMarkTakesTheInk()
    {
        const QImage black = mark(Qt::black);
        const QImage seen = on(black, dark, ghost);
        QCOMPARE(seen.pixelColor(12, 32).rgb(), ghost.rgb());
        // The shape stays: its hole, its ground and its soft edges.
        for (int y = 0; y < 64; ++y) {
            for (int x = 0; x < 64; ++x) {
                QVERIFY(qAbs(seen.pixelColor(x, y).alpha() - black.pixelColor(x, y).alpha()) <= 1);
            }
        }
        QCOMPARE(on(mark(Qt::white), light, ink).pixelColor(12, 32).rgb(), ink.rgb());
        QCOMPARE(on(mark(QColor(0x0B, 0x1F, 0x4B)), dark, ghost).pixelColor(12, 32).rgb(), ghost.rgb());
    }
    void readableMarkIsLeft()
    {
        QCOMPARE(on(mark(Qt::white), dark, ghost), mark(Qt::white));
        QCOMPARE(on(mark(Qt::black), light, ink), mark(Qt::black));
        QCOMPARE(on(mark(QColor(0xE5, 0x39, 0x35)), dark, ghost), mark(QColor(0xE5, 0x39, 0x35)));
    }
    void colorIsNeverTouched()
    {
        // A dark icon with a second colour, a shaded one, and a dark photo cut
        // round, as a contact's picture is.
        QImage two = mark(Qt::black);
        QPainter(&two).fillRect(8, 30, 6, 6, QColor(0x1E, 0x88, 0xE5));
        QLinearGradient shade(0, 0, 64, 64);
        shade.setColorAt(0, QColor(0x10, 0x10, 0x10));
        shade.setColorAt(1, QColor(0x60, 0x50, 0x48));
        // A photo has no see-through ground, however dark it is.
        QImage night(64, 64, QImage::Format_RGB32);
        night.fill(QColor(8, 8, 8));
        QImage opaque(64, 64, QImage::Format_ARGB32);
        opaque.fill(Qt::black);
        for (const QImage &picture : {two, mark(shade), night, opaque}) {
            QCOMPARE(on(picture, dark, ghost), picture);
            QCOMPARE(on(picture, light, ink), picture);
        }
    }
    void iconByFile()
    {
        QTemporaryDir folder;
        const QString path = folder.filePath(QStringLiteral("mark.png"));
        QVERIFY(mark(Qt::black).save(path));
        for (const QString &name : {path, QUrl::fromLocalFile(path).toString()}) {
            const QVariant seen = NoticePicture::readable(name, dark, ghost, 44);
            QCOMPARE(seen.typeId(), int(QMetaType::QImage));
            QCOMPARE(seen.value<QImage>().size(), QSize(44, 44));
            // Readable as it is, it stays the name the icon is found by.
            QCOMPARE(NoticePicture::readable(name, light, ink, 44), QVariant(name));
        }
    }
    void nothingSent()
    {
        for (const QVariant &nothing : {QVariant(), QVariant(QString()), QVariant(QImage()),
                                        QVariant(QStringLiteral("no-such-icon"))}) {
            QCOMPARE(NoticePicture::readable(nothing, dark, ghost, 44), nothing);
        }
        QImage clear(16, 16, QImage::Format_ARGB32);
        clear.fill(Qt::transparent);
        QVERIFY(!NoticePicture::onlyColor(clear).isValid());
    }
};

QTEST_MAIN(NoticePictureTest)
#include "NoticePictureTest.moc"
