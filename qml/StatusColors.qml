/*
    SPDX-FileCopyrightText: 2026 Jared Carlson
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami

// Temperance's colours, read from the theme of the item they paint. On a dark
// ground they are the suite's values, leaning toward the ground's colour as
// far as the ground leans from grey, so a plain dark style looks as it always
// has and a tinted one carries its tint; on a light ground the ink and the
// ground come from the theme and every wash, control and line is that ink
// laid over the ground.
QtObject {
    id: tone
    objectName: "temperanceStatusColors"

    // The Kirigami.Theme of the item being coloured: `item.Kirigami.Theme`.
    required property QtObject theme

    readonly property color ground: theme ? theme.backgroundColor : "#141414"
    readonly property color themeInk: theme ? theme.textColor : "#F8F8FF"
    readonly property bool dark: Kirigami.ColorUtils.brightnessForColor(ground) === Kirigami.ColorUtils.Dark

    // White on dark, the theme's text colour on light: the base of every wash.
    readonly property color ink: dark ? "#FFFFFF" : themeInk
    readonly property color text: dark ? "#F8F8FF" : themeInk
    // On light the steps are stronger (Itasca 2.0: 75 and 62 percent) for
    // the same contrast as dark's.
    readonly property color secondaryText: dark ? "#A8FFFFFF" : wash(0.75)
    readonly property color faintText: dark ? "#88FFFFFF" : wash(0.62)
    // Itasca 2.0 signals: one red and one yellow, the ground picks the shade.
    readonly property color errorText: dark ? "#FF6B6B" : "#C21F1F"
    // The edge of what came in during Do Not Disturb, in the history.
    readonly property color focusMark: dark ? "#F5B83D" : "#9A6700"

    // The popup's own panel, and the solid controls and lines drawn on it.
    readonly property color surface: dark ? suite("#141414") : ground
    readonly property color control: dark ? suite("#242424") : over(0.07)
    readonly property color controlHover: dark ? suite("#333333") : over(0.12)
    readonly property color controlPressed: dark ? suite("#4A4A4A") : over(0.22)
    readonly property color line: dark ? suite("#333333") : over(0.16)
    readonly property color divider: dark ? suite("#5a5a5a") : over(0.32)

    // Itasca 2.0 depth: raised is something to press, sunk takes input,
    // flat is to read. Flat shades and lines on the object itself, no
    // shadow. Lines strong enough to carry the light on a bright screen
    // (J, 16 Dec): a key has a 1 px lit top edge, a 2 px shaded base and a
    // 1 px line under it; a well a 3 px shaded top inside, a 1 px line above
    // it and a 1 px lit lip below it.
    readonly property color keyFill: dark ? suite("#2E2E2E") : "#FFFFFF"
    readonly property color keyTopLine: dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(1, 1, 1, 0)
    readonly property color keyBottomLine: dark ? Qt.rgba(0, 0, 0, 0.45) : Qt.rgba(0, 0, 0, 0.20)
    readonly property color keyUnderLine: Qt.rgba(0, 0, 0, 0.35)
    // The chosen key, a step brighter.
    readonly property color chosenKeyFill: dark ? suite("#3A3A3A") : "#FFFFFF"
    readonly property color chosenKeyTopLine: keyTopLine
    // A sunk well, such as a field or a track.
    readonly property color sunkFill: dark ? suite("#0E0E0E") : over(0.05)
    readonly property color sunkShade: dark ? Qt.rgba(0, 0, 0, 0.85) : Qt.rgba(0, 0, 0, 0.16)
    readonly property color sunkShadeSoft: dark ? Qt.rgba(0, 0, 0, 0.35) : Qt.rgba(0, 0, 0, 0.07)
    readonly property color sunkAboveLine: dark ? Qt.rgba(0, 0, 0, 0.35) : Qt.rgba(0, 0, 0, 0.12)
    readonly property color sunkLip: dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(1, 1, 1, 0.9)
    // The main button: Ghost White, with only its bottom line.
    readonly property color mainFill: dark ? "#F8F8FF" : themeInk
    readonly property color mainText: dark ? "#141414" : ground
    readonly property color mainBottomLine: Qt.rgba(0, 0, 0, 0.16)
    readonly property color mainWash: dark ? Qt.rgba(0.08, 0.08, 0.08, 0.10) : Qt.rgba(1, 1, 1, 0.12)
    // The one hover wash, everywhere.
    readonly property color hoverWash: dark ? Qt.rgba(1, 1, 1, 0.13) : wash(0.08)

    // How far the ground leans from grey: nothing on a plain style, the
    // look's tint on a tinted one, so the suite's dark greys lean with it.
    readonly property var lean: {
        const mean = (ground.r + ground.g + ground.b) / 3;
        return [ground.r - mean, ground.g - mean, ground.b - mean];
    }

    // One of the suite's dark values, leaning as the ground does.
    function suite(value) {
        const c = Qt.color(value);
        const channel = (v, i) => Math.round(Math.min(1, Math.max(0, v + lean[i])) * 255) / 255;
        return Qt.rgba(channel(c.r, 0), channel(c.g, 1), channel(c.b, 2), c.a);
    }

    // The ink at a given strength, for see-through washes and fills.
    function wash(alpha) {
        return Qt.rgba(ink.r, ink.g, ink.b, alpha);
    }

    // The ink at a given strength laid solid over the ground.
    function over(alpha) {
        return Qt.tint(ground, wash(alpha));
    }
}
