/*
    SPDX-FileCopyrightText: 2026 Jared Carlson

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// The name of a button inside a Status page or on the bar, in the suite's one
// tooltip size (docs/LOOK.md § Tooltips). When it shows stays Plasma's.
PlasmaComponents.ToolTip {
    id: tip

    topPadding: 0
    bottomPadding: 0
    leftPadding: 0
    rightPadding: 0
    implicitWidth: contentWidth
    implicitHeight: contentHeight

    contentItem: ToolTipWords {
        // A "&" before a letter marks a key to press, and is never shown.
        subText: tip.text.replace(/&(?=[^\s&])/g, "")
    }
    background: Rectangle {
        StatusColors {
            id: tone
            theme: tip.contentItem.Kirigami.Theme
        }
        radius: 8
        color: tone.tip
        border.width: 1
        border.color: tone.line
    }
}
