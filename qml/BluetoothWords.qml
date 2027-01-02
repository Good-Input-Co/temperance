/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: LGPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.kde.plasma.extras as PlasmaExtras

// Plasma's Bluetooth page lists the paired devices that aren't connected
// under "Available", the word for what a search for new ones finds. Status
// calls them Saved. The list is the page's own internals, which a Plasma
// release may change; then its words stand as Plasma has them.
QtObject {
    id: words

    // The Bluetooth page, or null while another is shown.
    required property Item page

    // Plasma's word, in the language it is shown in.
    readonly property string plasmas: i18ndc("plasma_applet_org.kde.plasma.bluetooth",
        "@title:column Available but not connected Bluetooth devices", "Available")

    function heading(section: string): string {
        return section === plasmas ? i18nc("@title:column paired Bluetooth devices that aren't connected now", "Saved") : section;
    }

    readonly property Component header: Component {
        PlasmaExtras.ListSectionHeader {
            required property string section
            width: ListView.view ? ListView.view.width - ListView.view.leftMargin - ListView.view.rightMargin : 0
            text: words.heading(section)
        }
    }

    function listIn(item: Item): ListView {
        if (item instanceof ListView)
            return item.section.property === "Section" ? item : null;
        for (const child of item?.children ?? []) {
            const found = listIn(child);
            if (found) return found;
        }
        return null;
    }

    function apply() {
        const list = page ? listIn(page) : null;
        if (list && list.section.delegate !== header) list.section.delegate = header;
    }

    onPageChanged: apply()
    Component.onCompleted: apply()
}
