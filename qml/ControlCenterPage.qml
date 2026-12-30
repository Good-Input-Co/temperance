/* SPDX-License-Identifier: GPL-2.0-or-later */
pragma ComponentBehavior: Bound

import QtQuick
import QtQml.Models
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.brightnesscontrolplugin as Brightness
import "DisplayChoice.js" as DisplayChoice

Item {
    id: page

    StatusColors {
        id: tone
        theme: page.Kirigami.Theme
    }

    required property var activateAppletById
    required property var controlCenterModel
    required property var performancePresets
    required property string activePerformancePreset
    required property var openPerformancePage
    required property color accentColor
    // The screen this Control Center opened on: its slider changes that
    // screen's brightness.
    property string outputName: ""
    property string outputModel: ""
    onOutputNameChanged: updateBrightness()
    readonly property int compactSpacing: 8
    readonly property int standardSpacing: 12
    readonly property int surfaceSpacing: 24
    // Slim, so the levels read as readings beside the switches below.
    readonly property int levelHeight: Letters.room(24)
    readonly property color accentTextColor: (accentColor.r * 0.299 + accentColor.g * 0.587 + accentColor.b * 0.114) > 0.58
        ? "#141414" : "#FFFFFF"

    implicitWidth: Letters.room(384)
    // Match the Tray page's 12 px upper rhythm and 24 px pill-to-edge floor.
    // The bottom edge matches the top (Itasca 2.0 space).
    implicitHeight: contentLayout.implicitHeight + standardSpacing * 2

    property string displayName: ""
    property bool sessionActionError: false
    Connections {
        target: Plasmoid.session
        function onFailed() { page.sessionActionError = true }
    }

    // Every session action asked for, from the header's row or its menu.
    signal sessionActionRequested(string action)
    function requestSessionAction(action) {
        page.sessionActionError = false
        page.sessionActionRequested(action)
        Plasmoid.session.request(action)
    }
    property int displayBrightness: 0
    property int displayBrightnessMax: 100
    readonly property int displayBrightnessPercent: displayBrightnessMax
        ? Math.round(displayBrightness / displayBrightnessMax * 100) : 0
    readonly property bool hasPerformanceProfiles: performancePresets.length > 0
    // Keep awake shows where the computer can be kept awake, unless it is
    // turned off in the settings (`showKeepAwake`).
    readonly property bool hasKeepAwake: Plasmoid.keepAwake.available
        && Plasmoid.configuration.showKeepAwake !== false

    // Closes the profile list, which stands in a window of its own, whenever
    // Control Center closes or changes page.
    function closeMenus() {
        profileList.close();
    }
    onVisibleChanged: if (!visible) closeMenus()

    // Performance and Keep awake are Status's own pills. Each takes its place
    // in Control Center's order from the same list as the tray entries;
    // unlisted, Performance comes after the tray's pills and Keep awake last.
    readonly property string performanceItemId: "temperance.performance"
    readonly property string keepAwakeItemId: "temperance.keepawake"
    function ownOrder(itemId, otherwise) {
        const position = (Plasmoid.configuration.controlCenterItems || []).indexOf(itemId);
        return position >= 0 ? position : otherwise;
    }
    readonly property int performanceOrder: ownOrder(performanceItemId, 100)
    readonly property int keepAwakeOrder: ownOrder(keepAwakeItemId, 101)
    property int controlOrderRevision: 0
    // How many of the tray's pills stand before an order.
    function trayPillsBefore(order) {
        controlOrderRevision;
        const model = page.controlCenterModel;
        const role = model.KItemModels.KRoleNames.role("controlCenterOrder");
        let count = 0;
        for (let row = 0; row < model.rowCount(); ++row) {
            if (model.data(model.index(row, 0), role) < order) ++count;
        }
        return count;
    }
    readonly property int performanceBefore: { controlOrderRevision; return trayPillsBefore(performanceOrder); }
    readonly property int keepAwakeBefore: { controlOrderRevision; return trayPillsBefore(keepAwakeOrder); }
    // Each own pill's slot: the tray's pills before it, and the other own
    // pill too where that one stands earlier.
    readonly property int performanceSlot: performanceBefore
        + (hasKeepAwake && (keepAwakeBefore < performanceBefore
            || (keepAwakeBefore === performanceBefore && keepAwakeOrder < performanceOrder)) ? 1 : 0)
    readonly property int keepAwakeSlot: keepAwakeBefore
        + (hasPerformanceProfiles && (performanceBefore < keepAwakeBefore
            || (performanceBefore === keepAwakeBefore && performanceOrder < keepAwakeOrder)) ? 1 : 0)
    // A tray pill's slot: its place among the tray's, moved on by each own
    // pill that stands before it.
    function traySlot(index) {
        return index
            + (hasPerformanceProfiles && index >= performanceBefore ? 1 : 0)
            + (hasKeepAwake && index >= keepAwakeBefore ? 1 : 0);
    }

    Connections {
        target: page.controlCenterModel
        function onRowsInserted() { page.controlOrderRevision++; }
        function onRowsRemoved() { page.controlOrderRevision++; }
        function onRowsMoved() { page.controlOrderRevision++; }
        function onModelReset() { page.controlOrderRevision++; }
        function onLayoutChanged() { page.controlOrderRevision++; }
        function onDataChanged() { page.controlOrderRevision++; }
    }

    function updateBrightness() {
        const displays = screenBrightness.displays;
        if (!displays || displays.rowCount() < 1) {
            displayName = "";
            displayBrightness = 0;
            displayBrightnessMax = 100;
            return;
        }
        const row = DisplayChoice.rowFor(displays, name => displays.KItemModels.KRoleNames.role(name),
            page.outputName, page.outputModel);
        const idx = displays.index(Math.max(0, row), 0);
        displayName = displays.data(idx, displays.KItemModels.KRoleNames.role("displayName"));
        displayBrightness = displays.data(idx, displays.KItemModels.KRoleNames.role("brightness"));
        displayBrightnessMax = displays.data(idx, displays.KItemModels.KRoleNames.role("maxBrightness")) || 100;
    }

    component ActionTile: Rectangle {
        id: actionTile
        required property string tileIcon
        required property string tileText
        signal triggered()
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.preferredWidth: 0
        Layout.preferredHeight: Letters.room(44)
        clip: true
        radius: height / 2
        color: "transparent"
        KeyFace {
            anchors.fill: parent
            colors: tone
            hovered: actionHover.hovered
            pressed: actionTap.pressed
        }
        // Itasca 2.0, inside the pill: from the left, 16 in, an 18 icon,
        // 12 to the name at 13 Medium.
        RowLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            Kirigami.Icon {
                source: actionTile.tileIcon
                implicitWidth: 18
                implicitHeight: implicitWidth
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                textFormat: Text.PlainText
                text: actionTile.tileText
                color: tone.text
                font.pixelSize: Letters.size(13)
                font.weight: Font.Medium
                maximumLineCount: 1
                elide: Text.ElideRight
            }
        }
        HoverHandler { id: actionHover }
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: tileText
        Accessible.onPressAction: triggered()
        Keys.onReturnPressed: triggered()
        Keys.onEnterPressed: triggered()
        Keys.onSpacePressed: triggered()
        TapHandler { id: actionTap; onTapped: actionTile.triggered() }
    }

    component AppletTile: Item {
        required property var tileModel
        required property string tileIcon
        required property string tileText
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.preferredWidth: 0
        Layout.preferredHeight: Letters.room(44)
        clip: true
        Repeater {
            id: tileRepeater
            anchors.fill: parent
            model: parent.tileModel
            delegate: ItemLoader {
                width: parent.width
                height: parent.height
                presentationStatus: PlasmaCore.Types.PassiveStatus
                cardBackground: true
                presentationIcon: tileRepeater.parent.tileIcon
                presentationText: tileRepeater.parent.tileText
                inlinePresentation: true
            }
        }
    }

    // A level as a pill: the control grey, filled with the accent as far as
    // the level, with no handle. A press or drag anywhere sets the level.
    component AccentSlider: PlasmaComponents.Slider {
        id: accentSlider
        readonly property real fillWidth: Math.max(height, visualPosition * width)
        leftPadding: 0
        rightPadding: 0
        topPadding: 0
        bottomPadding: 0
        implicitHeight: page.levelHeight
        opacity: enabled ? 1 : 0.5
        // The track is a sunk well, since a level takes input.
        background: Rectangle {
            implicitHeight: page.levelHeight
            radius: height / 2
            color: "transparent"
            KeyFace {
                anchors.fill: parent
                z: -1
                colors: tone
                kind: "sunk"
                hovered: accentSlider.pressed || levelHover.hovered
            }
            Rectangle {
                width: accentSlider.fillWidth
                height: parent.height
                radius: height / 2
                color: page.accentColor
            }
            // Over the level, so the keys' line goes all the way round.
            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: "transparent"
                border.width: accentSlider.visualFocus ? 1 : 0
                border.color: tone.text
            }
        }
        // No handle to see; at no width it leaves the whole pill to the level.
        handle: Item { x: accentSlider.fillWidth; implicitWidth: 0; implicitHeight: 0 }
        HoverHandler {
            id: levelHover
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
        }
    }

    // A level pill's reading, at its right, in the accent's ink while the
    // fill lies under it.
    component LevelReadingLabel: PlasmaComponents.Label {
        textFormat: Text.PlainText
        required property var level
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: Letters.size(12)
        font.features: { "tnum": 1 }
        color: level.fillWidth >= x ? page.accentTextColor : tone.text
    }
    // The level's own settings, as a round button of the header's grey
    // beside its pill, so the pill is only the level. The key is the
    // level's height; its glyph is 12, so it sits with the readings' type.
    component LevelIconButton: PlasmaComponents.ToolButton {
        id: levelIcon
        Layout.preferredWidth: page.levelHeight
        Layout.preferredHeight: page.levelHeight
        padding: 6
        display: PlasmaComponents.AbstractButton.IconOnly
        Accessible.name: text
        background: Rectangle {
            radius: height / 2
            color: "transparent"
            border.width: levelIcon.visualFocus ? 1 : 0
            border.color: tone.text
            KeyFace {
                anchors.fill: parent
                z: -1
                colors: tone
                hovered: iconHover.hovered
                pressed: levelIcon.down
            }
        }
        HoverHandler {
            id: iconHover
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
        }
        StatusToolTip { text: levelIcon.text }
    }

    Brightness.ScreenBrightnessControl { id: screenBrightness; isSilent: true }

    Connections {
        target: screenBrightness.displays
        function onDataChanged() { page.updateBrightness(); }
        function onModelReset() { page.updateBrightness(); }
        function onRowsInserted() { page.updateBrightness(); }
        function onRowsRemoved() { page.updateBrightness(); }
    }
    Connections {
        target: screenBrightness
        function onIsBrightnessAvailableChanged() { page.updateBrightness(); }
    }
    Component.onCompleted: Qt.callLater(updateBrightness)

    ColumnLayout {
        id: contentLayout
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        // On the popup's margin line, 12 px into the page.
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        anchors.topMargin: page.standardSpacing
        spacing: 0

        PlasmaComponents.Label {
            visible: page.sessionActionError
            Layout.fillWidth: true
            Layout.bottomMargin: visible ? page.standardSpacing : 0
            text: i18n("The session action is unavailable or could not be started. Please try again.")
            font.pointSize: 10 * Letters.scale
            wrapMode: Text.Wrap
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: page.compactSpacing
            LevelIconButton {
                text: i18n("Open sound settings")
                onClicked: page.activateAppletById("org.kde.plasma.volume")
                contentItem: SuiteIcon {
                    glyph: Plasmoid.audio.muted ? "volume-x" : "volume-2"
                    implicitWidth: 12; implicitHeight: 12
                }
            }
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: page.levelHeight
                AccentSlider {
                    id: volumeSlider
                    objectName: "temperance-volume-slider"
                    anchors.fill: parent
                    from: 0
                    to: 100
                    stepSize: 1
                    enabled: Plasmoid.audio.available
                    Accessible.name: i18n("Volume")
                    onMoved: Plasmoid.audio.setPercent(Math.round(value))
                    // Said once the page has settled where it opens, for the
                    // tour's ring (docs/PANELS.md § Control Center's door).
                    Timer {
                        running: volumeSlider.visible && !!volumeSlider.Window.window && volumeSlider.Window.window.visible
                        interval: 300
                        onTriggered: {
                            const at = volumeSlider.mapToGlobal(0, 0);
                            Plasmoid.sayVolumePlace(Qt.rect(at.x, at.y, volumeSlider.width, volumeSlider.height));
                        }
                    }
                }
                Binding { target: volumeSlider; property: "value"; value: Plasmoid.audio.percent; when: !volumeSlider.pressed }
                LevelReadingLabel {
                    level: volumeSlider
                    text: Plasmoid.audio.available ? Plasmoid.audio.percent + "%" : "—"
                }
            }
        }

        // Volume and brightness are one group, nearer each other than the
        // tiles below them.
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: page.compactSpacing
            spacing: page.compactSpacing
            LevelIconButton {
                text: i18n("Open brightness settings")
                onClicked: page.activateAppletById("org.kde.plasma.brightness")
                contentItem: SuiteIcon {
                    glyph: "sun"
                    implicitWidth: 12; implicitHeight: 12
                }
            }
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: page.levelHeight
                // The slider works in percent, as its reading does. Bound to the
                // display's own scale, a level that arrives before its maximum is
                // clamped to the old maximum and stays there, so the fill can
                // stand empty while the reading says 100%.
                AccentSlider {
                    id: brightnessSlider
                    objectName: "temperance-brightness-slider"
                    anchors.fill: parent
                    from: 0
                    to: 100
                    stepSize: 1
                    enabled: screenBrightness.isBrightnessAvailable && page.displayName !== ""
                    Accessible.name: i18n("Brightness")
                    onMoved: screenBrightness.setBrightness(page.displayName,
                        Math.round(value / 100 * page.displayBrightnessMax))
                }
                Binding { target: brightnessSlider; property: "value"; value: page.displayBrightnessPercent; when: !brightnessSlider.pressed }
                LevelReadingLabel {
                    level: brightnessSlider
                    text: page.displayBrightnessMax ? page.displayBrightnessPercent + "%" : "—"
                }
            }
        }

        GridLayout {
            id: controlGrid
            readonly property int visibleRows: Math.ceil(
                (controlRepeater.count + (page.hasPerformanceProfiles ? 1 : 0)
                    + (page.hasKeepAwake ? 1 : 0)) / columns)
            readonly property real tileHeight: Letters.room(44)
            implicitHeight: visibleRows > 0
                ? visibleRows * tileHeight + (visibleRows - 1) * rowSpacing : 0
            Layout.fillWidth: true
            Layout.topMargin: visibleRows > 0 ? page.surfaceSpacing : 0
            Layout.preferredHeight: implicitHeight
            columns: 2
            columnSpacing: page.compactSpacing
            rowSpacing: page.compactSpacing

            Repeater {
                id: controlRepeater
                model: page.controlCenterModel
                delegate: Item {
                    id: controlItem
                    required property int index
                    required property int effectiveStatus
                    required property var model
                    readonly property int slot: page.traySlot(index)
                    Layout.row: Math.floor(slot / controlGrid.columns)
                    Layout.column: slot % controlGrid.columns
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.preferredWidth: 0
                    Layout.preferredHeight: controlGrid.tileHeight
                    ItemLoader {
                        anchors.fill: parent
                        index: controlItem.index
                        effectiveStatus: controlItem.effectiveStatus
                        model: controlItem.model
                        presentationStatus: PlasmaCore.Types.PassiveStatus
                        cardBackground: true
                        inlinePresentation: true
                        switchFill: true
                    }
                }
            }

            // The profile in use, drawn as a pill among the others and
            // ordered with them; a tap opens the Performance page, and a
            // right-click or press and hold drops down the list of profiles.
            Rectangle {
                id: performanceEntry
                objectName: "temperance-performance-entry"
                visible: page.hasPerformanceProfiles
                Layout.row: Math.floor(page.performanceSlot / controlGrid.columns)
                Layout.column: page.performanceSlot % controlGrid.columns
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 0
                Layout.preferredHeight: controlGrid.tileHeight
                radius: height / 2
                color: "transparent"
                border.width: activeFocus ? 1 : 0
                border.color: tone.text
                KeyFace {
                    anchors.fill: parent
                    z: -1
                    colors: tone
                    hovered: performanceHover.hovered
                    pressed: performanceTap.pressed
                }
                RowLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12
                    SuiteIcon {
                        glyph: "gauge"
                        implicitWidth: 18
                        implicitHeight: implicitWidth
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        color: tone.text
                        font.pixelSize: Letters.size(13)
                        font.weight: Font.Medium
                        textFormat: Text.PlainText
                        text: page.activePerformancePreset || i18n("Performance")
                        maximumLineCount: 1
                        elide: Text.ElideRight
                    }
                }
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: i18n("Performance")
                Accessible.description: page.activePerformancePreset
                Accessible.onPressAction: page.openPerformancePage()
                Keys.onReturnPressed: page.openPerformancePage()
                Keys.onEnterPressed: page.openPerformancePage()
                Keys.onSpacePressed: page.openPerformancePage()
                Keys.onMenuPressed: profileList.popup(0, performanceEntry.height + 4)
                HoverHandler { id: performanceHover }
                TapHandler {
                    id: performanceTap
                    onTapped: page.openPerformancePage()
                    onLongPressed: profileList.popup(0, performanceEntry.height + 4)
                }
                TapHandler {
                    acceptedButtons: Qt.RightButton
                    onTapped: profileList.popup(0, performanceEntry.height + 4)
                }

                QQC2.Menu {
                    id: profileList
                    width: performanceEntry.width
                    padding: 6
                    closePolicy: QQC2.Popup.CloseOnEscape | QQC2.Popup.CloseOnPressOutside
                    // A window of its own, so a long list spills past
                    // Control Center's edge instead of being cut off by it;
                    // closeMenus() closes it with Control Center.
                    popupType: QQC2.Popup.Window
                    background: Rectangle {
                        color: tone.surface
                        radius: 12
                        border.width: 1
                        border.color: tone.divider
                    }
                    Instantiator {
                        model: page.performancePresets
                        delegate: QQC2.MenuItem {
                            id: profileOption
                            required property string modelData
                            readonly property bool current: modelData === page.activePerformancePreset
                            implicitHeight: Letters.room(36)
                            text: modelData
                            Accessible.checkable: true
                            Accessible.checked: current
                            contentItem: PlasmaComponents.Label {
                                textFormat: Text.PlainText
                                text: profileOption.text
                                font.pointSize: 10 * Letters.scale
                                color: tone.text
                                font.weight: profileOption.current ? Font.DemiBold : Font.Normal
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }
                            background: Rectangle {
                                radius: height / 2
                                // A row: chosen is a wash, under the pointer the one hover wash.
                                color: profileOption.current ? tone.wash(0.16)
                                    : profileOption.highlighted ? tone.hoverWash : "transparent"
                            }
                            onTriggered: if (!current) Plasmoid.performance.applyPreset(modelData)
                        }
                        onObjectAdded: (index, object) => profileList.insertItem(index, object)
                        onObjectRemoved: (index, object) => profileList.removeItem(object)
                    }
                }
            }

            // Keep awake: one tap holds the screen on and the computer awake
            // until sign-out, another lets go. Drawn as the tray's switches
            // are, filled with the accent and saying until when while on:
            // sign-out, or the time it was given from elsewhere.
            Rectangle {
                id: keepAwakeEntry
                objectName: "temperance-keep-awake-entry"
                readonly property bool switchedOn: Plasmoid.keepAwake.active
                readonly property string lasts: !Plasmoid.keepAwake.timed ? i18n("Until you sign out")
                    : i18nc("@info keep awake ends at this time", "Until %1",
                            Plasmoid.keepAwake.until.toLocaleTimeString(Qt.locale(), Locale.ShortFormat))
                visible: page.hasKeepAwake
                Layout.row: Math.floor(page.keepAwakeSlot / controlGrid.columns)
                Layout.column: page.keepAwakeSlot % controlGrid.columns
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 0
                Layout.preferredHeight: controlGrid.tileHeight
                radius: height / 2
                color: "transparent"
                border.width: activeFocus ? 1 : 0
                border.color: tone.text
                // A raised key like the tiles beside it; on, the chosen key,
                // with its icon and state line in the Highlight.
                KeyFace {
                    anchors.fill: parent
                    z: -1
                    chosen: keepAwakeEntry.switchedOn
                    colors: tone
                    hovered: keepAwakeHover.hovered
                    pressed: keepAwakeTap.pressed
                }

                RowLayout {
                    objectName: "temperance-keep-awake-face"
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12
                    // On, the glyph takes the Highlight.
                    Kirigami.Theme.inherit: !keepAwakeEntry.switchedOn
                    Kirigami.Theme.textColor: keepAwakeEntry.switchedOn
                        ? page.accentColor : keepAwakeEntry.Kirigami.Theme.textColor
                    SuiteIcon {
                        glyph: "coffee"
                        tint: keepAwakeEntry.switchedOn ? page.accentColor : "transparent"
                        implicitWidth: 18
                        implicitHeight: implicitWidth
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        PlasmaComponents.Label {
                            objectName: "temperance-keep-awake-name"
                            Layout.fillWidth: true
                            text: i18n("Keep awake")
                            color: tone.text
                            font.pixelSize: Letters.size(13)
                            font.weight: Font.Medium
                            maximumLineCount: 1
                            elide: Text.ElideRight
                        }
                        PlasmaComponents.Label {
                            objectName: "temperance-keep-awake-state"
                            Layout.fillWidth: true
                            visible: keepAwakeEntry.switchedOn
                            textFormat: Text.PlainText
                            text: keepAwakeEntry.lasts
                            font.pixelSize: Letters.size(10)
                            color: page.accentColor
                            maximumLineCount: 1
                            elide: Text.ElideRight
                        }
                    }
                }

                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: i18n("Keep awake")
                Accessible.checkable: true
                Accessible.checked: switchedOn
                Accessible.description: switchedOn ? lasts : ""
                Accessible.onPressAction: Plasmoid.keepAwake.toggle()
                Keys.onReturnPressed: Plasmoid.keepAwake.toggle()
                Keys.onEnterPressed: Plasmoid.keepAwake.toggle()
                Keys.onSpacePressed: Plasmoid.keepAwake.toggle()
                HoverHandler {
                    id: keepAwakeHover
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
                }
                TapHandler {
                    id: keepAwakeTap
                    onTapped: Plasmoid.keepAwake.toggle()
                }
            }
        }
    }
}
