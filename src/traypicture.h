/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: GPL-2.0-or-later
*/

#pragma once

#include <QtGlobal>

// The pictures an app sends for its icon: a width, a height and four bytes for
// each pixel (the StatusNotifierItem specification's icon pixmaps).
namespace TrayPicture
{
// Whether what was sent has every pixel its size says.
constexpr bool holds(qint32 width, qint32 height, qsizetype bytes)
{
    return width > 0 && height > 0 && qint64(width) * height <= bytes / 4;
}
}
