/*
    SPDX-FileCopyrightText: 2026 carlsonjm
    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.plasmoid

// The temperature the weather icon shows. It is Plasma's Weather widget's own
// whenever that has one. Only when the widget has given none for a while, and
// the online fallback is allowed, is Open-Meteo asked, about once an hour, for
// the widget's place rounded to a tenth of a degree. The widget's live reading
// and its station's coordinates are its own internals, which a Plasma release
// may change; the place it is set to is its saved setting, so the fallback
// still finds it then (tests/WeatherContractTest.cpp watches the rest).
Item {
    id: reading
    visible: false

    // The Weather widget's root item in the tray, or null.
    required property var applet
    required property bool active
    // weather, fahrenheit or celsius.
    required property string unit
    required property bool onlineFallback

    // Set by the tests, so that they ask nobody.
    property string forecastAddress: "https://api.open-meteo.com/v1/forecast"
    property string searchAddress: "https://geocoding-api.open-meteo.com/v1/search"
    // How long the widget is given to find its own reading, at sign-in or
    // after losing one, before anyone else is asked.
    property int patience: 60000

    // KUnitConversion's numbers, which the widget's units are.
    readonly property int kelvin: 6000
    readonly property int celsius: 6001
    readonly property int fahrenheit: 6002
    readonly property int widgetUnit: {
        const set = applet ? Number(applet.displayTemperatureUnit) : NaN;
        if (set === celsius || set === fahrenheit || set === kelvin) return set;
        return Qt.locale().measurementSystem === Locale.ImperialUSSystem ? fahrenheit : celsius;
    }

    // In Celsius, NaN for none: the widget's own reading, its last one while
    // it finds the next, and the online one.
    readonly property real own: ownReading()
    property real last: NaN
    property real online: NaN
    readonly property real shown: Number.isFinite(own) ? own : Number.isFinite(online) ? online : last
    readonly property string text: {
        if (!Number.isFinite(shown)) return "—°";
        const inFahrenheit = unit === "fahrenheit" || (unit === "weather" && widgetUnit === fahrenheit);
        // Rounded a hair up, so that 72 °F read back from Celsius is still 72;
        // never "-0".
        return (Math.round((inFahrenheit ? shown * 9 / 5 + 32 : shown) + 1e-9) || 0) + "°";
    }

    function toCelsius(value, valueUnit) {
        if (valueUnit === fahrenheit) return (value - 32) * 5 / 9;
        if (valueUnit === kelvin) return value - 273.15;
        return value;
    }

    // The widget's full view has the reading itself, but a widget in a tray
    // that was never opened has no full view; its tooltip has it from the start.
    function ownReading() {
        if (!applet) return NaN;
        const page = applet.fullRepresentationItem;
        const measured = page && page.lastObservation ? page.lastObservation.temperature : undefined;
        const measuredUnit = page && page.metaData ? Number(page.metaData.temperatureUnit) : NaN;
        if (measured !== undefined && measured !== null && measured !== "" && Number.isFinite(Number(measured))
                && [kelvin, celsius, fahrenheit].includes(measuredUnit))
            return toCelsius(Number(measured), measuredUnit);
        // Arabic, Persian and Hindi write their own digits, and some fonts'
        // ℃ and ℉ are one letter.
        const tooltip = String(applet.toolTipSubText || "").replace(/<[^>]*>/g, " ")
            .replace(/[\u0660-\u0669\u06F0-\u06F9\u0966-\u096F]/g, digit => {
                const code = digit.charCodeAt(0);
                return String(code - (code >= 0x0966 ? 0x0966 : code >= 0x06F0 ? 0x06F0 : 0x0660));
            })
            .replace(/\u066B/g, ".").replace(/[\u200E\u200F\u061C]/g, "")
            .replace(/\u2103/g, "°C").replace(/\u2109/g, "°F");
        const match = tooltip.match(/([-\u2212]?)([0-9]+(?:[.,][0-9]+)?)\s*(?:°\s*([CF])?|(K)\b)/);
        if (!match) return NaN;
        const value = Number(match[2].replace(",", ".")) * (match[1] ? -1 : 1);
        return toCelsius(value, match[3] === "C" ? celsius : match[3] === "F" ? fahrenheit
            : match[4] ? kelvin : widgetUnit);
    }

    // The place the Weather widget is set to, from its saved setting. Its
    // tooltip is not asked: with no place set, that asks for one, in words
    // that would be sent as if they were a place.
    readonly property string place: {
        const settings = applet && applet.Plasmoid ? applet.Plasmoid.configuration : null;
        return settings ? String(settings.placeDisplayName || "").trim() : "";
    }
    // Where that name was found, kept so that it is sent only once.
    property var found: null

    // Counts the places and settings asked about: an answer to an earlier one
    // is dropped.
    property int round: 0
    property bool pending: false

    function ask(address, answered) {
        const asked = round;
        const request = new XMLHttpRequest();
        request.onreadystatechange = function() {
            if (request.readyState !== XMLHttpRequest.DONE || asked !== reading.round) return;
            let answer = null;
            if (request.status >= 200 && request.status < 300) {
                try {
                    answer = JSON.parse(request.responseText);
                } catch (error) {
                    console.warn("Temperance: unable to parse the online weather", error);
                }
            }
            answered(answer);
        };
        request.open("GET", address, true);
        request.send();
    }

    // A tenth of a degree is about 11 km (7 miles), as fine as the forecast's
    // own squares; the place itself is never sent closer than that.
    function rounded(degrees) {
        return degrees.toFixed(1);
    }

    function fetchTemperature(latitude, longitude) {
        ask(forecastAddress + "?latitude=" + rounded(latitude) + "&longitude=" + rounded(longitude)
            + "&current=temperature_2m", function(answer) {
            reading.pending = false;
            const temperature = answer && answer.current ? answer.current.temperature_2m : null;
            if (typeof temperature === "number") reading.online = temperature;
        });
    }

    function request() {
        if (pending || !onlineFallback || !applet || Number.isFinite(own)) return;
        const station = applet.fullRepresentationItem ? applet.fullRepresentationItem.station : null;
        const latitude = station ? parseFloat(station.latitude) : NaN;
        const longitude = station ? parseFloat(station.longitude) : NaN;
        if (Number.isFinite(latitude) && Number.isFinite(longitude)) {
            pending = true;
            fetchTemperature(latitude, longitude);
        } else if (found) {
            pending = true;
            fetchTemperature(found.latitude, found.longitude);
        } else if (place) {
            // Without coordinates, the place the widget is set to is looked up
            // by its name. The widget's coordinates come only from its full
            // view, so this is the usual way on a second display. The place
            // search knows towns, not the station names the widget saves
            // ("Minneapolis, Crystal Airport, MN"), so when the whole name finds
            // nothing its first part is tried with the name's last part, the
            // state or country, and only then alone: many towns share a name.
            pending = true;
            find(placeCandidates(place), 0);
        }
    }

    // The names to look the place up by, the widget's own first.
    function placeCandidates(location) {
        const parts = location.split(",").map(part => part.trim()).filter(part => part.length > 0);
        const names = [location];
        if (parts.length > 1) {
            if (parts.length > 2) names.push(parts[0] + ", " + parts[parts.length - 1]);
            names.push(parts[0]);
        }
        return names.filter((name, index) => names.indexOf(name) === index);
    }

    function find(names, index) {
        if (index >= names.length) {
            pending = false;
            return;
        }
        ask(searchAddress + "?count=1&language=en&format=json&name=" + encodeURIComponent(names[index]), function(answer) {
            if (!answer) {
                reading.pending = false;
                return;
            }
            const result = answer.results && answer.results.length ? answer.results[0] : null;
            if (!result) {
                reading.find(names, index + 1);
                return;
            }
            reading.found = { "latitude": Number(result.latitude), "longitude": Number(result.longitude) };
            reading.fetchTemperature(reading.found.latitude, reading.found.longitude);
        });
    }

    function restart() {
        round += 1;
        online = NaN;
        pending = false;
        attempts = 0;
        if (waiting.running) waiting.restart();
    }
    onOnlineFallbackChanged: restart()
    onPlaceChanged: {
        found = null;
        last = NaN;
        restart();
    }
    onOwnChanged: {
        if (Number.isFinite(own)) {
            last = own;
            restart();
        }
    }

    // While the widget has no reading, ask after a minute, then 2 and 10
    // minutes later until a temperature arrives, then once an hour. Nothing
    // runs while the widget has one, or without a widget.
    property int attempts: 0
    readonly property var retryDelays: [patience, patience * 2, patience * 10, patience * 60]

    Timer {
        id: waiting
        interval: Number.isFinite(reading.online) ? reading.patience * 60
            : reading.retryDelays[Math.min(reading.attempts, reading.retryDelays.length - 1)]
        running: reading.active && !!reading.applet && !Number.isFinite(reading.own)
        repeat: true
        onRunningChanged: if (running) reading.attempts = 0
        onTriggered: {
            reading.last = NaN;
            reading.attempts += 1;
            // One still unanswered a minute or more later never will be: a
            // network that dropped it says nothing. Its late answer is dropped.
            if (reading.pending) {
                reading.round += 1;
                reading.pending = false;
            }
            reading.request();
        }
    }
}
