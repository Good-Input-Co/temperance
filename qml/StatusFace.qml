/*
    SPDX-FileCopyrightText: 2011 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2020 Konrad Materka <materka@gmail.com>
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: LGPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.kde.kirigami as Kirigami

// What a status icon draws: lifted while a finger is on it, as a touched
// piece lifts elsewhere in the suite, and grown a little under a pointer.
Item {
    property bool touched: false
    property bool hovered: false
    // The keyboard is on it: the strong line marks it.
    property bool keyed: false
    Rectangle {
        objectName: "temperance-key-line"
        anchors.centerIn: parent
        width: parent.width
        height: Math.min(parent.height, 28)
        radius: height / 2
        color: "transparent"
        border.width: 1.5
        border.color: Kirigami.Theme.textColor
        opacity: parent.keyed ? 1 : 0
        visible: opacity > 0
        Behavior on opacity {
            enabled: Kirigami.Units.longDuration > 0
            NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
        }
    }
    scale: touched ? 1.12 : hovered ? 1.06 : 1
    Behavior on scale {
        id: statusFaceScale
        enabled: Kirigami.Units.longDuration > 0
        NumberAnimation {
            duration: statusFaceScale.targetValue > 1.1 ? 180 : 140
            easing.type: Easing.OutCubic
        }
    }
}
