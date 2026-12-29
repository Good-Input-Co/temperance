/*
    SPDX-FileCopyrightText: 2026 Jared Carlson
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#pragma once

#include <QColor>
#include <QIcon>
#include <QImage>
#include <QPainter>
#include <QUrl>
#include <QVariant>

#include <algorithm>
#include <cmath>

// The icons and pictures applications send with a notification. A phone's app
// often sends its status mark, a shape in one colour that the phone would tint
// itself: black, it is lost on a dark card, and white on a light one.
namespace NoticePicture
{
// The one colour a cut-out shape is drawn in. Invalid for anything else: a
// photo, a picture without a see-through ground, an icon in several colours.
inline QColor onlyColor(const QImage &picture)
{
    if (picture.isNull() || !picture.hasAlphaChannel()) {
        return {};
    }
    const QImage pixels = picture.convertToFormat(QImage::Format_ARGB32);
    // Fainter than this, a pixel's colour is mostly rounding.
    constexpr int solid = 64;
    // How far a channel may stray: soft edges and rounding, not a second colour.
    constexpr int stray = 24;
    bool open = false;
    bool drawn = false;
    int low[3] = {255, 255, 255};
    int high[3] = {0, 0, 0};
    for (int y = 0; y < pixels.height(); ++y) {
        const auto *line = reinterpret_cast<const QRgb *>(pixels.constScanLine(y));
        for (int x = 0; x < pixels.width(); ++x) {
            const QRgb pixel = line[x];
            open = open || qAlpha(pixel) == 0;
            if (qAlpha(pixel) < solid) {
                continue;
            }
            drawn = true;
            const int channels[3] = {qRed(pixel), qGreen(pixel), qBlue(pixel)};
            for (int i = 0; i < 3; ++i) {
                low[i] = std::min(low[i], channels[i]);
                high[i] = std::max(high[i], channels[i]);
                if (high[i] - low[i] > stray) {
                    return {};
                }
            }
        }
    }
    if (!open || !drawn) {
        return {};
    }
    return QColor((low[0] + high[0]) / 2, (low[1] + high[1]) / 2, (low[2] + high[2]) / 2);
}

// The contrast of two colours, 1 to 21, as WCAG counts it.
inline double contrast(const QColor &one, const QColor &other)
{
    const auto light = [](const QColor &color) {
        const auto linear = [](double value) {
            return value <= 0.04045 ? value / 12.92 : std::pow((value + 0.055) / 1.055, 2.4);
        };
        return 0.2126 * linear(color.redF()) + 0.7152 * linear(color.greenF()) + 0.0722 * linear(color.blueF()) + 0.05;
    };
    const double a = light(one);
    const double b = light(other);
    return std::max(a, b) / std::min(a, b);
}

// Whether a picture is a one-colour shape that does not stand out from the
// ground 3 to 1.
inline bool isLost(const QImage &picture, const QColor &ground)
{
    const QColor color = onlyColor(picture);
    return color.isValid() && contrast(color, ground) < 3;
}

// The same shape in the ink.
inline QImage inInk(const QImage &picture, const QColor &ink)
{
    QImage drawn = picture.convertToFormat(QImage::Format_ARGB32_Premultiplied);
    QPainter painter(&drawn);
    painter.setCompositionMode(QPainter::CompositionMode_SourceIn);
    painter.fillRect(QRect(QPoint(), drawn.deviceIndependentSize().toSize()), ink);
    return drawn;
}

// A picture, or an icon by name or file, as it can be seen on the ground: a
// shape that would be lost comes back in the ink, all else as it was sent.
// An icon is looked at in the size shown, in pixels.
inline QVariant readable(const QVariant &source, const QColor &ground, const QColor &ink, int pixels)
{
    QImage picture;
    if (source.typeId() == QMetaType::QImage) {
        picture = source.value<QImage>();
    } else if (const QString name = source.toString(); !name.isEmpty()) {
        const QUrl url(name);
        picture = QIcon::fromTheme(url.isLocalFile() ? url.toLocalFile() : name)
                      .pixmap(QSize(pixels, pixels), 1.0)
                      .toImage();
    }
    return isLost(picture, ground) ? QVariant(inInk(picture, ink)) : source;
}
}
