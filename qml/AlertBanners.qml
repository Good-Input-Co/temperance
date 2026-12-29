/*
    SPDX-FileCopyrightText: 2011 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2020 Konrad Materka <materka@gmail.com>
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: LGPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.draganddrop as DnD
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.clock as PlasmaClock
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as DBus

PlasmaCore.Dialog {
    id: criticalAlertPopup
    // The Status Bar whose state this draws, and what of it this reads.
    required property Item bar
    required property Item criticalPopupAnchor
    required property var notificationHistory
    required property var priorityNotifications

    component BannerActionButton: Item {
        id: bannerActionButton
        property bool closeGlyph: false
        property string text: ""
        // A card that has only just come, or moved, is not pressed by a finger
        // that was on its way to something else.
        property bool armed: true
        signal clicked()
        readonly property bool hovered: bannerActionHover.hovered
        readonly property bool pressed: bannerActionTap.pressed
        implicitWidth: 44
        implicitHeight: 40
        Layout.preferredWidth: 44
        Layout.minimumWidth: 44
        Layout.maximumWidth: 44
        Layout.preferredHeight: 40
        Layout.minimumHeight: 40
        Layout.maximumHeight: 40
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: text

        Rectangle {
            id: bannerActionVisual
            anchors.centerIn: parent
            width: 28
            height: 28
            radius: height / 2
            color: bannerActionButton.hovered || bannerActionButton.pressed
                ? bannerTone.hoverWash : "transparent"
            border.width: bannerActionButton.activeFocus ? 1 : 0
            border.color: bannerTone.text
            Behavior on color { ColorAnimation { duration: 120 } }

            Canvas {
                id: bannerActionGlyph
                anchors.centerIn: parent
                width: 18
                height: 18
                antialiasing: true
                readonly property color ink: bannerTone.text
                onInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.beginPath();
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 2.2;
                    ctx.lineCap = "round";
                    if (bannerActionButton.closeGlyph) {
                        ctx.moveTo(5, 5);
                        ctx.lineTo(13, 13);
                        ctx.moveTo(13, 5);
                        ctx.lineTo(5, 13);
                    } else {
                        ctx.moveTo(5, 9);
                        ctx.lineTo(13, 9);
                    }
                    ctx.stroke();
                }
            }
        }

        HoverHandler {
            id: bannerActionHover
        }
        TapHandler {
            id: bannerActionTap
            // The press is this mark's alone: shared, the card behind it would
            // take the same tap as its own.
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: {
                if (!bannerActionButton.armed) return;
                bannerActionButton.forceActiveFocus();
                bannerActionButton.clicked();
            }
        }
        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Return
                    || event.key === Qt.Key_Enter
                    || event.key === Qt.Key_Space) {
                bannerActionButton.clicked();
                event.accepted = true;
            }
        }
        Accessible.onPressAction: bannerActionButton.clicked()
    }

    // One of the application's own answers: a raised key, 40 px tall in a
    // 44 px target.
    component BannerKey: PlasmaComponents.AbstractButton {
        id: bannerKey
        property bool armed: true
        signal answered()
        implicitWidth: keyLabel.implicitWidth + 28
        implicitHeight: Letters.room(44)
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: text
        Accessible.onPressAction: answered()
        onClicked: if (armed) answered()
        Keys.onReturnPressed: answered()
        Keys.onEnterPressed: answered()
        contentItem: Item {
            PlasmaComponents.Label {
                id: keyLabel
                anchors.verticalCenter: parent.verticalCenter
                x: 14
                width: parent.width - 28
                horizontalAlignment: Text.AlignHCenter
                textFormat: Text.PlainText
                text: bannerKey.text
                color: bannerTone.text
                font.pixelSize: Letters.size(13)
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
        }
        background: Item {
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 2
                anchors.bottomMargin: 2
                radius: height / 2
                color: "transparent"
                border.width: bannerKey.activeFocus ? 1 : 0
                border.color: bannerTone.text
                scale: bannerKey.down ? 0.96 : 1
                Behavior on scale { NumberAnimation { duration: bar.motionEnabled ? 100 : 0 } }
                KeyFace {
                    anchors.fill: parent
                    z: -1
                    colors: bannerTone
                    hovered: bannerKey.hovered
                    pressed: bannerKey.down
                }
            }
        }
    }

    // An open page of Status stands where the banners do, so they step aside
    // for it and come back as it closes. One that arrives meanwhile shows over
    // the page, unless the page is the history, which lists it.
    property bool aside: false

    visualParent: criticalPopupAnchor
    location: Plasmoid.location
    type: PlasmaCore.Dialog.CriticalNotification
    floating: Plasmoid.windowGutter
    // A banner never takes the keys from what is being typed in: the next
    // Space or Enter would answer it.
    flags: Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
    hideOnWindowDeactivate: false
    backgroundHints: PlasmaCore.Dialog.NoBackground
    visible: priorityNotifications.count > 0 && bannerStack.stackHeight > 0 && !aside

    mainItem: Item {
        id: bannerStack
        width: Letters.room(360)
        // Wayland rejects zero-size window geometry, even briefly
        // during a show/hide transition. Animate cards, not this host.
        height: Math.max(1, stackHeight)
        property real stackHeight: 0

        // The alert's own window takes the look's colours, whatever
        // ground the bar it comes from sits on.
        StatusColors {
            id: bannerTone
            theme: bannerStack.Kirigami.Theme
        }
        // An icon in one colour that this ground would hide is drawn in the ink.
        function readableIcon(name) {
            return name.length > 0 ? Plasmoid.readablePicture(name, bannerTone.surface, bannerTone.text,
                Math.ceil(Kirigami.Units.iconSizes.small * Screen.devicePixelRatio)) : "";
        }
        readonly property real heightLimit: bar.notificationPopupHeightLimit
        clip: true

        Connections {
            target: bar.systemTrayState
            function onExpandedChanged() { criticalAlertPopup.aside = bar.systemTrayState.expanded; }
            function onPageChanged() { if (bar.notificationsInView) criticalAlertPopup.aside = true; }
        }
        Connections {
            target: priorityNotifications
            function onRowsInserted() { if (!bar.notificationsInView) criticalAlertPopup.aside = false; }
        }

        // Two banners at most, and the second only while both leave the
        // screen its better part. The rest wait in one line under them.
        readonly property int mostShown: 2
        readonly property int waitingHeight: Letters.room(44)
        // The banners up now, by notification, oldest first. A new one goes
        // behind them rather than pushing them from under a finger.
        property var shownIds: []
        property int waiting: 0
        property string waitingSummary: ""
        property string waitingIcon: ""

        function reflow() {
            // The model runs newest first; the longest waiting leads.
            const cards = [];
            for (let row = bannerRepeater.count - 1; row >= 0; --row) {
                const card = bannerRepeater.itemAt(row);
                if (card) cards.push(card);
            }
            const up = shownIds.map(id => cards.find(card => card.notificationId === id)).filter(card => !!card);
            const queue = up.concat(cards.filter(card => !up.includes(card)));
            const ids = [];
            let used = 0;
            for (const card of queue) {
                const gap = used > 0 ? 4 : 0;
                const more = queue.length > ids.length + 1 ? 4 + waitingHeight : 0;
                const cardHeight = Math.min(card.implicitHeight, heightLimit - more);
                const fits = ids.length === 0 || (ids.length < mostShown
                    && (used + gap + cardHeight + more <= heightLimit * 0.6));
                if (!fits) break;
                card.y = used + gap;
                card.height = cardHeight;
                card.visible = true;
                used += gap + cardHeight;
                ids.push(card.notificationId);
            }
            for (const card of cards)
                if (!ids.includes(card.notificationId)) card.visible = false;
            const rest = cards.filter(card => !ids.includes(card.notificationId));
            waiting = rest.length;
            if (rest.length > 0) {
                const newest = rest[rest.length - 1];
                waitingSummary = newest.summary;
                waitingIcon = newest.applicationIconName;
                waitingLine.y = used + 4;
                used += 4 + waitingHeight;
            }
            shownIds = ids;
            stackHeight = used;
        }
        onHeightLimitChanged: Qt.callLater(reflow)

        Repeater {
            id: bannerRepeater
            model: priorityNotifications
            onItemAdded: Qt.callLater(bannerStack.reflow)
            onItemRemoved: Qt.callLater(bannerStack.reflow)

        delegate: Rectangle {
            id: criticalCard
            objectName: "importantBanner"
            required property int index
            required property int notificationId
            required property string summary
            required property string body
            required property string applicationName
            required property string applicationIconName
            required property bool hasDefaultAction
            required property bool resident
            required property var actionNames
            required property var actionLabels
            // The application's own answers, as the history shows them.
            readonly property var answers: {
                const found = [];
                const names = actionNames || [];
                const labels = actionLabels || [];
                for (let i = 0; i < Math.min(names.length, labels.length); ++i)
                    if (names[i] && names[i] !== "default" && labels[i])
                        found.push({name: names[i], label: labels[i]});
                return found;
            }
            // Four fit; past that the history has the rest.
            readonly property int answersShown: answers.length > 4 ? 3 : answers.length
            function sourceIndex() {
                return priorityNotifications.mapToSource(priorityNotifications.index(index, 0));
            }
            // An answer ends the notification, unless its application says it
            // keeps it up itself.
            readonly property int afterAnswer: resident
                ? NotificationManager.Notifications.None : NotificationManager.Notifications.Close
            function answer(name) {
                notificationHistory.invokeAction(sourceIndex(), name, afterAnswer);
            }
            function openInHistory() {
                bar.minimizePriorityNotification(sourceIndex());
                bar.showStatusPage("notifications");
            }
            property bool armed: false
            Timer {
                id: arming
                interval: 400
                onTriggered: criticalCard.armed = true
            }
            function rearm() {
                armed = false;
                arming.restart();
            }
            onYChanged: if (visible) rearm()
            // An application can change its answers while a finger is on the way.
            readonly property string pressable: JSON.stringify([answers, hasDefaultAction])
            onPressableChanged: rearm()
            Component.onCompleted: rearm()

            width: bannerStack.width
            implicitHeight: criticalContent.implicitHeight + 4 + 12
            visible: false
            clip: true
            property real entranceProgress: 0
            opacity: entranceProgress
            // In from the panel's side, as the pages come.
            transform: Translate {
                y: (1 - criticalCard.entranceProgress)
                    * (Plasmoid.location === PlasmaCore.Types.TopEdge ? -12 : 12)
            }
            onVisibleChanged: {
                if (visible) {
                    rearm();
                    bannerEntrance.restart();
                } else {
                    bannerEntrance.stop();
                    entranceProgress = 0;
                }
            }
            NumberAnimation {
                id: bannerEntrance
                target: criticalCard
                property: "entranceProgress"
                from: 0
                to: 1
                duration: bar.motionEnabled ? 180 : 0
                easing.type: Easing.OutCubic
            }
            onImplicitHeightChanged: Qt.callLater(bannerStack.reflow)
            Behavior on y {
                enabled: criticalCard.visible
                NumberAnimation { duration: bar.motionEnabled ? 220 : 0; easing.type: Easing.OutCubic }
            }
            color: bannerTone.surface
            radius: 12
            border.width: 1
            border.color: bannerTone.line

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (!criticalCard.armed) return;
                    if (criticalCard.hasDefaultAction)
                        notificationHistory.invokeDefaultAction(criticalCard.sourceIndex(), criticalCard.afterAnswer);
                    else
                        criticalCard.openInHistory();
                }
            }

            ColumnLayout {
                id: criticalContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                anchors.topMargin: 4
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    // The marks' targets reach past the text's edge, so the
                    // marks themselves stand near the card's.
                    Layout.rightMargin: -8
                    spacing: 0

                    Kirigami.Icon {
                        visible: criticalCard.applicationIconName.length > 0
                        Layout.rightMargin: 8
                        implicitWidth: Kirigami.Units.iconSizes.small
                        implicitHeight: implicitWidth
                        source: bannerStack.readableIcon(criticalCard.applicationIconName)
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        textFormat: Text.PlainText
                        text: criticalCard.applicationName || i18n("System alert")
                        font.pointSize: 10 * Letters.scale
                        color: bannerTone.secondaryText
                        elide: Text.ElideRight
                    }
                    BannerActionButton {
                        objectName: "importantKeep"
                        armed: criticalCard.armed
                        text: i18n("Keep for later")
                        onClicked: bar.minimizePriorityNotification(criticalCard.sourceIndex())
                    }
                    BannerActionButton {
                        objectName: "importantDismiss"
                        armed: criticalCard.armed
                        closeGlyph: true
                        text: i18n("Dismiss")
                        onClicked: notificationHistory.close(criticalCard.sourceIndex())
                    }
                }

                PlasmaComponents.Label {
                    id: criticalSummary
                    Layout.fillWidth: true
                    text: criticalCard.summary
                    textFormat: Text.PlainText
                    font.pointSize: 10 * Letters.scale
                    color: bannerTone.text
                    font.weight: Font.DemiBold
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
                PlasmaComponents.Label {
                    id: criticalBody
                    Layout.fillWidth: true
                    Layout.topMargin: 2
                    visible: text.length > 0
                    text: criticalCard.body
                    textFormat: Text.StyledText
                    font.pointSize: 10 * Letters.scale
                    Accessible.name: bar.plainNotificationText(text)
                    color: bannerTone.text
                    opacity: 0.78
                    wrapMode: Text.Wrap
                    maximumLineCount: 4
                    elide: Text.ElideRight
                }
                // Its target reaches up over the end of the text and down to
                // the answers, so the words stand one line under the text.
                QuietButton {
                    id: criticalMore
                    objectName: "importantShowMore"
                    colors: bannerTone
                    text: i18n("Show more")
                    visible: criticalSummary.truncated || criticalBody.truncated
                    Layout.alignment: Qt.AlignRight
                    Layout.rightMargin: -rightPadding
                    Layout.topMargin: -10
                    onClicked: if (criticalCard.armed) criticalCard.openInHistory()
                }

                // Two to a row, an odd one across the last. Labels too long
                // for half the width each take a row.
                GridLayout {
                    id: answerGrid
                    objectName: "importantAnswers"
                    Layout.fillWidth: true
                    Layout.topMargin: criticalMore.visible ? -4 : 10
                    visible: criticalCard.answersShown > 0
                    columnSpacing: 8
                    rowSpacing: 4
                    readonly property int keyCount: criticalCard.answersShown
                        + (criticalCard.answers.length > criticalCard.answersShown ? 1 : 0)
                    readonly property real halfWidth: (bannerStack.width - 24 - columnSpacing) / 2
                    property bool pairs: true
                    function measure() {
                        let widest = 0;
                        for (let i = 0; i < answerKeys.count; ++i) {
                            const key = answerKeys.itemAt(i);
                            if (key) widest = Math.max(widest, key.implicitWidth);
                        }
                        pairs = widest <= halfWidth;
                    }
                    columns: 2

                    Repeater {
                        id: answerKeys
                        model: criticalCard.answers.slice(0, criticalCard.answersShown)
                        onItemAdded: Qt.callLater(answerGrid.measure)
                        onItemRemoved: Qt.callLater(answerGrid.measure)
                        delegate: BannerKey {
                            required property int index
                            required property var modelData
                            objectName: "importantAnswer-" + modelData.name
                            Layout.fillWidth: true
                            Layout.preferredWidth: answerGrid.halfWidth
                            Layout.columnSpan: !answerGrid.pairs
                                || (index === answerGrid.keyCount - 1 && index % 2 === 0) ? 2 : 1
                            onImplicitWidthChanged: Qt.callLater(answerGrid.measure)
                            armed: criticalCard.armed
                            text: modelData.label
                            onAnswered: criticalCard.answer(modelData.name)
                        }
                    }
                    BannerKey {
                        visible: criticalCard.answers.length > criticalCard.answersShown
                        Layout.fillWidth: true
                        Layout.preferredWidth: answerGrid.halfWidth
                        Layout.columnSpan: answerGrid.pairs ? 1 : 2
                        armed: criticalCard.armed
                        text: i18n("More")
                        onAnswered: criticalCard.openInHistory()
                    }
                }
            }
        }
        }

        // What waits behind the banners: the newest by name, and how many
        // more. It opens the history, which has them all.
        PlasmaComponents.AbstractButton {
            id: waitingLine
            objectName: "importantWaiting"
            visible: bannerStack.waiting > 0
            width: bannerStack.width
            height: bannerStack.waitingHeight
            leftPadding: 12
            rightPadding: 14
            Accessible.role: Accessible.Button
            Accessible.name: bannerStack.waitingSummary + ", " + waitingCount.text
            onClicked: bar.showStatusPage("notifications")
            background: Rectangle {
                radius: 12
                color: waitingLine.hovered || waitingLine.down
                    ? Qt.tint(bannerTone.surface, bannerTone.hoverWash) : bannerTone.surface
                border.width: 1
                border.color: bannerTone.line
            }
            contentItem: RowLayout {
                spacing: 8
                Kirigami.Icon {
                    visible: bannerStack.waitingIcon.length > 0
                    implicitWidth: Kirigami.Units.iconSizes.small
                    implicitHeight: implicitWidth
                    source: bannerStack.readableIcon(bannerStack.waitingIcon)
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    textFormat: Text.PlainText
                    text: bannerStack.waitingSummary
                    font.pointSize: 10 * Letters.scale
                    color: bannerTone.text
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                PlasmaComponents.Label {
                    id: waitingCount
                    textFormat: Text.PlainText
                    font.pointSize: 10 * Letters.scale
                    text: bannerStack.waiting > 1
                        ? i18np("%1 more waiting", "%1 more waiting", bannerStack.waiting - 1)
                        : i18nc("@info one important notification behind the ones showing", "Waiting")
                    color: bannerTone.secondaryText
                }
            }
        }
    }
}
