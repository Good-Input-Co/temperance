/*
    SPDX-FileCopyrightText: 2026 Jared Carlson
    SPDX-License-Identifier: GPL-2.0-or-later
*/
.pragma library

// Which of the notifications that wait stand over the history, so that one
// sender in a loop cannot fill it: the newest few of each sender, and so many
// in all. Important ones have places of their own, whoever sent them, so no
// flood of the others hides one. Entries come newest first, each with its key,
// its sender and whether it is important. Each step asked for, by pressing the
// line that counts the rest, shows more.
const perSender = 3;
const inAll = 12;
const important = 50;
const perStep = 20;

function choose(entries, steps) {
    const ofOne = perSender + steps * perStep;
    const ofAll = inAll + steps * perStep;
    const counts = new Map();
    const shown = new Set();
    let others = 0;
    let foremost = 0;
    for (const entry of entries) {
        if (entry.important) {
            if (foremost >= important + steps * perStep) continue;
            ++foremost;
            shown.add(entry.key);
            continue;
        }
        if (others >= ofAll) continue;
        const before = counts.get(entry.sender) || 0;
        if (before >= ofOne) continue;
        counts.set(entry.sender, before + 1);
        ++others;
        shown.add(entry.key);
    }
    return { shown: shown, hidden: entries.length - shown.size };
}
