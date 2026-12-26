/*
    SPDX-FileCopyrightText: 2026 Jared Carlson
    SPDX-License-Identifier: GPL-2.0-or-later
*/
.pragma library

// Which of the notifications that wait stand over the history, so that one
// sender in a loop cannot fill it: the newest few of each sender, and so many
// in all. Entries come newest first, each with its key and its sender. Each
// step asked for, by pressing the line that counts the rest, shows more.
const perSender = 3;
const inAll = 12;
const perStep = 20;

function choose(entries, steps) {
    const ofOne = perSender + steps * perStep;
    const ofAll = inAll + steps * perStep;
    const counts = new Map();
    const shown = new Set();
    for (const entry of entries) {
        if (shown.size >= ofAll) break;
        const before = counts.get(entry.sender) || 0;
        if (before >= ofOne) continue;
        counts.set(entry.sender, before + 1);
        shown.add(entry.key);
    }
    return { shown: shown, hidden: entries.length - shown.size };
}
