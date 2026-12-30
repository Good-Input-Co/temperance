/*
    SPDX-FileCopyrightText: 2026 Jared Carlson

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick

import org.kde.kirigami as Kirigami

// What a tooltip says, with its room round it: 24 px for one line. A name
// with a detail under it is told apart by weight and strength alone.
Item {
    id: words

    property string mainText: ""
    property string subText: ""
    property int textFormat: Text.PlainText
    readonly property int widest: Letters.room(260)
    readonly property int lineHeight: Letters.size(16)

    // Text counts one line even with no words in it.
    readonly property int nameLines: mainText !== "" ? name.lineCount : 0
    readonly property int detailLines: subText !== "" ? detail.lineCount : 0
    implicitWidth: Math.min(widest, Math.ceil(Math.max(name.implicitWidth, detail.implicitWidth))) + 16
    implicitHeight: (nameLines + detailLines) * lineHeight + 8

    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.inherit: false

    StatusColors {
        id: tone
        theme: words.Kirigami.Theme
    }

    Text {
        id: name
        objectName: "temperance-tooltip-name"
        x: 8
        y: 4
        width: words.width - 16
        visible: text !== ""
        text: words.mainText
        textFormat: Text.PlainText
        color: tone.text
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Letters.size(12)
        font.weight: Font.DemiBold
        lineHeightMode: Text.FixedHeight
        lineHeight: words.lineHeight
        wrapMode: Text.Wrap
    }
    Text {
        id: detail
        objectName: "temperance-tooltip-detail"
        x: 8
        y: 4 + words.nameLines * words.lineHeight
        width: words.width - 16
        visible: text !== ""
        text: words.subText
        textFormat: words.textFormat
        color: words.nameLines > 0 ? tone.secondaryText : tone.text
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Letters.size(12)
        font.weight: words.nameLines > 0 ? Font.Normal : Font.DemiBold
        lineHeightMode: Text.FixedHeight
        lineHeight: words.lineHeight
        wrapMode: Text.Wrap
        maximumLineCount: 8
        elide: Text.ElideRight
    }
}
