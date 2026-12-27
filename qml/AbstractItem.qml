/*
    SPDX-FileCopyrightText: 2016 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2020 Konrad Materka <materka@gmail.com>
    SPDX-FileCopyrightText: 2020 Nate Graham <nate@kde.org>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "StatusGlyphs.js" as StatusGlyphs

PlasmaCore.ToolTipArea {
    id: abstractItem

    StatusColors {
        id: tone
        theme: abstractItem.Kirigami.Theme
    }

    required property int index
    required property var model
    required property int status
    required property int effectiveStatus

    required property string itemId
    /*required*/ property alias text: label.text

    // subclasses need to bind these tooltip properties
    required mainText
    required subText
    required textFormat
    // Its own words in the suite's tooltip size, where Plasma's would stand
    // 16 px clear of them on every side.
    readonly property Item tipWords: ToolTipWords {
        mainText: abstractItem.tipName
        subText: abstractItem.tipDetail
        textFormat: abstractItem.textFormat
    }
    mainItem: tipWords

    // A tooltip never repeats what the tile already shows: On over On. A line
    // of it that is the tile's name or its state goes, unless the tile cut
    // those words short, and with no line left there is no tooltip.
    readonly property string tipName: newWords(mainText)
    readonly property string tipDetail: newWords(subText)
    readonly property bool tipSaysMore: tipName !== "" || tipDetail !== ""
    // Where the state shown is part of a longer tooltip line, that line.
    property string stateLine: ""
    readonly property var shownWords: {
        const shown = [];
        if (inlinePresentation) {
            if (!tileName.truncated) shown.push(tileName.text);
            if (tileState.text !== "" && !tileState.truncated) shown.push(tileState.text, stateLine);
        } else if (inHiddenLayout && !label.truncated) {
            shown.push(label.text);
        }
        return shown.map(plainWords).filter(words => words !== "");
    }

    function plainWords(value) {
        return String(value ?? "").replace(/<[^>]*>/g, "").trim().toLowerCase();
    }

    function newWords(value) {
        return String(value ?? "").split("\n")
            .filter(line => shownWords.indexOf(plainWords(line)) < 0).join("\n").trim();
    }

    readonly property alias iconContainer: iconContainer
    readonly property bool inHiddenLayout: effectiveStatus === PlasmaCore.Types.PassiveStatus
    readonly property bool inVisibleLayout: effectiveStatus === PlasmaCore.Types.ActiveStatus

    property bool effectivePressed: false
    // A tile's tooltip waits for the pointer to move over it. A popup shown
    // again is handed the point of the last tap or click as a hover, with no
    // pointer there, and that alone must not raise a tooltip.
    property bool pointerMoved: false
    property var pointerOrigin: null

    function notePointer(x, y) {
        const point = mouseArea.mapToItem(null, x, y);
        if (!pointerOrigin) {
            pointerOrigin = point;
            return;
        }
        if (pointerMoved || mouseArea.pressed
                || Math.hypot(point.x - pointerOrigin.x, point.y - pointerOrigin.y) <= Kirigami.Units.smallSpacing)
            return;
        pointerMoved = true;
        tooltipDelay.restart();
    }

    function forgetPointer() {
        pointerMoved = false;
        pointerOrigin = null;
        tooltipDelay.stop();
    }

    Timer {
        id: tooltipDelay
        interval: Kirigami.Units.toolTipDelay
        onTriggered: if (mouseArea.containsMouse && !mouseArea.pressed && abstractItem.active) {
            abstractItem.showToolTip()
        }
    }

    Connections {
        target: abstractItem.Window.window
        function onVisibleChanged() { abstractItem.forgetPointer() }
    }
    property bool cardBackground: false
    property string presentationIcon: ""
    property string presentationText: ""
    property bool inlinePresentation: false
    property int nameSize: 13
    property var inlineIcon: presentationIcon
    readonly property string suiteGlyph: typeof inlineIcon === "string" ? StatusGlyphs.applet(inlineIcon) : ""

    function suiteSentenceCaseLabel(value) {
        if (value === "Disks & Devices") return i18n("Disks & devices");
        if (value === "Display Configuration") return i18n("Display configuration");
        return value;
    }

    // A tile's name, and the state it reads under the name: the network in
    // use, whether a switch is on. An entry Temperance knows nothing about
    // shows its name alone.
    property string inlineName: presentationText || suiteSentenceCaseLabel(text)
    property string inlineState: ""
    // Whether what the tile switches is on. A Control Center pill
    // (switchFill) is then filled with the accent, its ink dark or light
    // to stand on it.
    property bool inlineOn: false
    property bool switchFill: false
    readonly property bool filledOn: switchFill && inlineOn
    readonly property color accentInk: (root.accentColor.r * 0.299 + root.accentColor.g * 0.587
        + root.accentColor.b * 0.114) > 0.58 ? "#141414" : "#FFFFFF"

    // Keep these in sync with HiddenItems.qml
    readonly property int margins: Kirigami.Units.smallSpacing
    readonly property int maxTextLines: cardBackground ? 1 : 2

    // input agnostic way to trigger the main action
    signal activated(var pos)

    // proxy signals for MouseArea
    signal clicked(var mouse)
    signal pressed(var mouse)
    signal wheel(var wheel)
    signal contextMenu(var mouse)

    // A tile in a page is one stop for the keys: Enter or Space is a tap, and
    // Menu its menu. A plain entry in the bar keeps the stop on its icon.
    activeFocusOnTab: inlinePresentation
    Accessible.ignored: !inlinePresentation
    Accessible.role: Accessible.Button
    Accessible.name: inlineName
    Accessible.description: inlineState
    Accessible.focusable: inlinePresentation
    Accessible.onPressAction: abstractItem.activated(Qt.point(width / 2, height / 2))
    Keys.onPressed: event => {
        if (!inlinePresentation || !activeFocus || event.isAutoRepeat) return;
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
            abstractItem.activated(Qt.point(width / 2, height / 2));
        else if (event.key === Qt.Key_Menu)
            abstractItem.contextMenu(null);
        else
            return;
        event.accepted = true;
    }

    PulseAnimation {
        targetItem: iconContainer
        // Only pulse where it can be seen: an item in a closed popup or a
        // hidden window would otherwise animate unseen for as long as it asks.
        running: (abstractItem.status === PlasmaCore.Types.NeedsAttentionStatus
                || abstractItem.status === PlasmaCore.Types.RequiresAttentionStatus)
            && Kirigami.Units.longDuration > 0
            && abstractItem.visible
            && !!abstractItem.Window.window && abstractItem.Window.window.visible
    }

    MouseArea {
        id: mouseArea
        propagateComposedEvents: true
        // This needs to be above applets when it's in the grid hidden area
        // so that it can receive hover events while the mouse is over an applet,
        // but below them on regular systray, so collapsing works
        z: abstractItem.inHiddenLayout ? 1 : 0
        anchors.fill: abstractItem
        hoverEnabled: true
        drag.filterChildren: true
        // Necessary to make the whole delegate area forward all mouse events
        acceptedButtons: Qt.AllButtons
        // Using onPositionChanged instead of onEntered because changing the
        // index in a scrollable view also changes the view position.
        // onEntered will change the index while the items are scrolling,
        // making it harder to scroll.
        onPositionChanged: mouse => {
            abstractItem.notePointer(mouse.x, mouse.y)
            if (abstractItem.inHiddenLayout) {
                root.hiddenLayout.currentIndex = abstractItem.index
            }
        }
        onEntered: abstractItem.notePointer(mouseX, mouseY)
        onExited: abstractItem.forgetPointer()
        onClicked: mouse => { abstractItem.clicked(mouse) }
        onPressed: mouse => {
            if (abstractItem.inHiddenLayout) {
                root.hiddenLayout.currentIndex = abstractItem.index
            }
            abstractItem.hideImmediately()
            abstractItem.forgetPointer()
            abstractItem.pressed(mouse)
        }
        onPressAndHold: mouse => {
            if (mouse.button === Qt.LeftButton) {
                abstractItem.contextMenu(mouse)
            }
        }
        onWheel: wheel => {
            abstractItem.wheel(wheel);
            //Don't accept the event in order to make the scrolling by mouse wheel working
            //for the parent scrollview this icon is in.
            wheel.accepted = false;
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: abstractItem.cardBackground ? 0 : Kirigami.Units.smallSpacing / 2
        radius: abstractItem.cardBackground ? height / 2 : Kirigami.Units.cornerRadius
        visible: abstractItem.inHiddenLayout
        color: abstractItem.cardBackground ? "transparent"
            : abstractItem.effectivePressed || mouseArea.containsMouse ? tone.hoverWash : "transparent"
        Behavior on color { ColorAnimation { duration: 140; easing.type: Easing.OutCubic } }
        // A tile in the Control Center is a raised key; on, the chosen key,
        // a step brighter, with its icon and state line in the Highlight.
        KeyFace {
            objectName: "temperance-tile-key"
            anchors.fill: parent
            visible: abstractItem.cardBackground
            colors: tone
            chosen: abstractItem.filledOn
            radius: parent.radius
            hovered: mouseArea.containsMouse
            pressed: abstractItem.effectivePressed
        }
        Rectangle {
            objectName: "temperance-key-line"
            anchors.fill: parent
            visible: abstractItem.inlinePresentation && abstractItem.activeFocus
            radius: parent.radius
            color: "transparent"
            border.width: 1.5
            border.color: tone.text
        }
    }

    ColumnLayout {
        visible: !abstractItem.inlinePresentation
        anchors.fill: abstractItem
        anchors.margins: abstractItem.inHiddenLayout
            ? (abstractItem.cardBackground ? Math.round(abstractItem.margins / 2) : abstractItem.margins) : 0

        spacing: 1

        FocusScope {
            id: iconContainer
            scale: (abstractItem.effectivePressed || mouseArea.containsPress) ? 0.8 : 1

            activeFocusOnTab: !abstractItem.inHiddenLayout
            focus: true // Required in HiddenItemsView so keyboard events can be forwarded to this item
            Accessible.name: abstractItem.text
            Accessible.description: abstractItem.subText
            Accessible.role: Accessible.Button
            Accessible.onPressAction: abstractItem.activated(Plasmoid.popupPosition(iconContainer, iconContainer.width/2, iconContainer.height/2));

            Behavior on scale {
                ScaleAnimator {
                    duration: Kirigami.Units.longDuration
                    easing.type: (abstractItem.effectivePressed || mouseArea.containsPress) ? Easing.OutCubic : Easing.InCubic
                }
            }

            Keys.onPressed: event => {
                switch (event.key) {
                    case Qt.Key_Space:
                    case Qt.Key_Enter:
                    case Qt.Key_Return:
                    case Qt.Key_Select:
                        abstractItem.activated(Qt.point(width/2, height/2));
                        break;
                    case Qt.Key_Menu:
                        abstractItem.contextMenu(null);
                        event.accepted = true;
                        break;
                }
            }

            property alias container: abstractItem
            property alias inVisibleLayout: abstractItem.inVisibleLayout
            readonly property int size: abstractItem.inVisibleLayout ? root.itemSize : Kirigami.Units.iconSizes.medium

            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            implicitWidth: root.vertical && abstractItem.inVisibleLayout ? abstractItem.width : size
            implicitHeight: !root.vertical && abstractItem.inVisibleLayout ? abstractItem.height : size
        }
        PlasmaComponents3.Label {
            id: label
            font.pointSize: 10 * Letters.scale

            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            maximumLineCount: abstractItem.maxTextLines

            visible: abstractItem.inHiddenLayout

            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            textFormat: Text.PlainText
            wrapMode: Text.Wrap

            opacity: visible ? 1 : 0
            Behavior on opacity {
                NumberAnimation {
                    duration: Kirigami.Units.longDuration
                    easing.type: Easing.InOutQuad
                }
            }
        }
    }

    RowLayout {
        objectName: "temperance-tile-face"
        visible: abstractItem.inlinePresentation
        // Itasca 2.0, inside the pill: content from the left, 16 in, an 18
        // icon, 12 to the words; the name 13 Medium (12 in the tray), the
        // state line 10.
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        // On, the icon takes the Highlight; the name stays the text colour.
        Kirigami.Theme.inherit: !abstractItem.filledOn
        Kirigami.Theme.textColor: abstractItem.filledOn
            ? root.accentColor : abstractItem.Kirigami.Theme.textColor

        // Plasma's own status widgets draw from Temperance's glyphs, whatever
        // the icon theme; an application keeps its own icon.
        Kirigami.Icon {
            visible: abstractItem.suiteGlyph === ""
            source: abstractItem.inlineIcon
            implicitWidth: 18
            implicitHeight: implicitWidth
        }
        SuiteIcon {
            visible: abstractItem.suiteGlyph !== ""
            glyph: abstractItem.suiteGlyph || "nm-signal-100-symbolic"
            tint: abstractItem.filledOn ? root.accentColor : "transparent"
            implicitWidth: 18
            implicitHeight: implicitWidth
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PlasmaComponents3.Label {
                id: tileName
                objectName: "temperance-tile-name"
                Layout.fillWidth: true
                textFormat: Text.PlainText
                text: abstractItem.inlineName
                color: tone.text
                font.pixelSize: Letters.size(abstractItem.nameSize)
                font.weight: Font.Medium
                // A long name, such as a tray application's, takes a
                // second line when the tile has no state to show.
                maximumLineCount: abstractItem.inlineState === "" ? 2 : 1
                wrapMode: Text.Wrap
                elide: Text.ElideRight
            }
            PlasmaComponents3.Label {
                id: tileState
                objectName: "temperance-tile-state"
                Layout.fillWidth: true
                visible: text !== ""
                textFormat: Text.PlainText
                text: abstractItem.inlineState
                font.pixelSize: Letters.size(10)
                color: abstractItem.filledOn ? root.accentColor : tone.secondaryText
                maximumLineCount: 1
                elide: Text.ElideRight
            }
        }
    }
}
