/*
    SPDX-FileCopyrightText: 2026 Jared Carlson
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

import org.kde.plasma.components as PlasmaComponents

// A page's or a group's name, at the size asked for. Not Kirigami's Heading,
// which also sets its size from the desktop's font.
PlasmaComponents.Label {
    textFormat: Text.PlainText
    font.weight: Font.Normal
    Accessible.role: Accessible.Heading
}
