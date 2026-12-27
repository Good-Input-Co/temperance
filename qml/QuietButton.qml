/*
    SPDX-FileCopyrightText: 2026 Jared Carlson
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// Words to press that only show more or less of what is already here: plain
// at rest, beside raised keys that do something. The target keeps its 44 px;
// the hover wash and the keyboard's ring are 28.
PlasmaComponents.AbstractButton {
    id: quiet
    required property QtObject colors
    implicitWidth: label.implicitWidth + leftPadding + rightPadding
    implicitHeight: Letters.room(44)
    leftPadding: 10
    rightPadding: 10
    topPadding: 0
    bottomPadding: 0
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    contentItem: PlasmaComponents.Label {
        id: label
        text: quiet.text
        textFormat: Text.PlainText
        color: quiet.hovered || quiet.down || quiet.visualFocus ? quiet.colors.text : quiet.colors.secondaryText
        font.pixelSize: Letters.size(10)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    background: Item {
        Rectangle {
            anchors.centerIn: parent
            width: parent.width
            height: Letters.room(28)
            radius: height / 2
            color: quiet.down ? quiet.colors.wash(0.20) : quiet.hovered ? quiet.colors.hoverWash : "transparent"
            border.width: quiet.visualFocus ? 1 : 0
            border.color: quiet.colors.text
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }
}
