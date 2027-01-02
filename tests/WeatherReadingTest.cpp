// SPDX-License-Identifier: GPL-2.0-or-later
// When the weather icon asks an online service, and what it sends
// (qml/WeatherReading.qml). A server here stands in for Open-Meteo.
#include <QElapsedTimer>
#include <QGuiApplication>
#include <QJSEngine>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QTcpServer>
#include <QTcpSocket>
#include <QThread>

#include <memory>

static int failures = 0;

static void check(bool condition, const QString &message)
{
    if (condition) return;
    ++failures;
    qWarning().noquote() << "FAIL:" << message;
}

static void settle(int milliseconds)
{
    QElapsedTimer timer;
    timer.start();
    while (timer.elapsed() < milliseconds) {
        QCoreApplication::processEvents(QEventLoop::AllEvents, 5);
        QThread::msleep(2);
    }
}

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    QTcpServer server;
    QStringList asked;
    bool silent = false;
    QObject::connect(&server, &QTcpServer::newConnection, &server, [&] {
        QTcpSocket *socket = server.nextPendingConnection();
        QObject::connect(socket, &QTcpSocket::readyRead, socket, [&asked, &silent, socket] {
            const QString line = QString::fromUtf8(socket->readLine());
            socket->readAll();
            if (!line.startsWith(QStringLiteral("GET "))) return;
            asked.append(line.section(QLatin1Char(' '), 1, 1));
            if (silent) return;
            const QByteArray body = !asked.last().startsWith(QStringLiteral("/search"))
                ? QByteArray("{\"current\":{\"temperature_2m\":10.0}}")
                : asked.last().endsWith(QStringLiteral("name=Minneapolis"))
                    ? QByteArray("{\"results\":[{\"latitude\":44.97997,\"longitude\":-93.26384}]}")
                : asked.last().endsWith(QStringLiteral("name=Portland%2C%20ME"))
                    ? QByteArray("{\"results\":[{\"latitude\":43.66147,\"longitude\":-70.25533}]}")
                : asked.last().endsWith(QStringLiteral("name=Portland"))
                    ? QByteArray("{\"results\":[{\"latitude\":45.52345,\"longitude\":-122.67621}]}")
                    : QByteArray("{}");
            socket->write("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nConnection: close\r\nContent-Length: "
                + QByteArray::number(body.size()) + "\r\n\r\n" + body);
            socket->disconnectFromHost();
        });
    });
    if (!server.listen(QHostAddress::LocalHost)) return 1;
    const QString address = QStringLiteral("http://127.0.0.1:%1").arg(server.serverPort());

    QQmlEngine engine;
    const auto widget = [&engine](const QString &script) {
        const QJSValue value = engine.evaluate(QLatin1Char('(') + script + QLatin1Char(')'));
        check(!value.isError(), value.toString());
        return QVariant::fromValue(value);
    };
    const auto make = [&](const QString &script, bool fallback, const QString &unit) {
        QQmlComponent component(&engine, QUrl::fromLocalFile(QStringLiteral(WEATHER_READING_QML)));
        std::unique_ptr<QObject> reading(component.createWithInitialProperties({
            {QStringLiteral("applet"), widget(script)}, {QStringLiteral("active"), true},
            {QStringLiteral("unit"), unit}, {QStringLiteral("onlineFallback"), fallback},
            {QStringLiteral("forecastAddress"), QString(address + QStringLiteral("/forecast"))},
            {QStringLiteral("searchAddress"), QString(address + QStringLiteral("/search"))},
            {QStringLiteral("patience"), 60}}));
        if (!reading) {
            qCritical().noquote() << component.errorString();
            std::exit(1);
        }
        asked.clear();
        return reading;
    };
    const auto text = [](const std::unique_ptr<QObject> &reading) { return reading->property("text").toString(); };
    const QString place = QStringLiteral("Plasmoid: { configuration: { placeDisplayName: 'Minneapolis, Crystal Airport, MN' } }");
    const QString fahrenheit = QStringLiteral("fahrenheit"), celsius = QStringLiteral("celsius"), own = QStringLiteral("weather");

    // The widget has a reading: nobody is asked, whatever unit is shown.
    for (const auto &[shown, wanted] : {std::pair{fahrenheit, QStringLiteral("72°")}, {celsius, QStringLiteral("22°")},
                                        {own, QStringLiteral("72°")}}) {
        const auto tooltip = make(QStringLiteral("{ displayTemperatureUnit: 6002, toolTipSubText: 'Cloudy 72 °F\\nHumidity: 40%', %1 }").arg(place), true, shown);
        settle(300);
        check(text(tooltip) == wanted, QStringLiteral("the tooltip's 72 °F shows as %1 in %2").arg(text(tooltip), shown));
        const auto page = make(QStringLiteral("{ displayTemperatureUnit: 6002, fullRepresentationItem: { lastObservation: { temperature: 22.2 }, "
            "metaData: { temperatureUnit: 6001 }, station: { latitude: 44.97997, longitude: -93.26384 } }, %1 }").arg(place), true, shown);
        settle(300);
        check(text(page) == wanted, QStringLiteral("the page's 22.2 °C shows as %1 in %2").arg(text(page), shown));
        check(asked.isEmpty(), QStringLiteral("asked although the widget has a reading: ") + asked.join(QLatin1Char(' ')));
    }
    const auto cold = make(QStringLiteral("{ displayTemperatureUnit: 6001, toolTipSubText: 'Snow \u22125 °C' }"), true, celsius);
    check(text(cold) == QStringLiteral("-5°"), QStringLiteral("five below shows as ") + text(cold));

    // Digits and degree signs as other languages write them.
    for (const QString &said : {QStringLiteral("٢٢ °C"), QStringLiteral("۲۲ °C"), QStringLiteral("२२ °C"), QStringLiteral("22 ℃"),
                                QStringLiteral("٢١٫٧ °C")}) {
        const auto other = make(QStringLiteral("{ displayTemperatureUnit: 6001, toolTipSubText: '%1' }").arg(said), true, celsius);
        check(text(other) == QStringLiteral("22°"), said + QStringLiteral(" shows as ") + text(other));
    }

    // A widget with no place set asks for one in its tooltip; that is no place
    // and is not sent.
    const auto unset = make(QStringLiteral("{ displayTemperatureUnit: 6002, toolTipMainText: 'Please Configure', toolTipSubText: '', "
        "Plasmoid: { configuration: { placeDisplayName: '' } } }"), true, fahrenheit);
    settle(400);
    check(asked.isEmpty(), QStringLiteral("no place is set, yet sent ") + asked.join(QLatin1Char(' ')));

    // It has none: asked only after the wait, only for a rounded place, and the
    // place's name only once.
    const QString none = QStringLiteral("{ displayTemperatureUnit: 6002, toolTipSubText: '', %1 }").arg(place);
    const auto lost = make(none, true, fahrenheit);
    settle(20);
    check(asked.isEmpty() && text(lost) == QStringLiteral("—°"), QStringLiteral("asked before the widget had its time"));
    settle(400);
    check(text(lost) == QStringLiteral("50°"), QStringLiteral("the online 10 °C shows as ") + text(lost));
    check(asked.size() == 4 && asked.last() == QStringLiteral("/forecast?latitude=45.0&longitude=-93.3&current=temperature_2m"),
        QStringLiteral("sent ") + asked.join(QLatin1Char(' ')));
    asked.clear();
    QMetaObject::invokeMethod(lost.get(), "request");
    settle(200);
    check(asked.size() == 1 && asked.first().startsWith(QStringLiteral("/forecast")),
        QStringLiteral("a second time sent ") + asked.join(QLatin1Char(' ')));
    // Its own reading comes back: shown at once, and nobody is asked again.
    asked.clear();
    lost->setProperty("applet", widget(QStringLiteral("{ displayTemperatureUnit: 6002, toolTipSubText: '61 °F', %1 }").arg(place)));
    check(text(lost) == QStringLiteral("61°"), QStringLiteral("the widget's new reading shows as ") + text(lost));
    settle(300);
    check(asked.isEmpty(), QStringLiteral("asked after the reading came back"));

    // Of two towns with one name, the one in the widget's own state.
    const auto maine = make(QStringLiteral("{ displayTemperatureUnit: 6002, toolTipSubText: '', "
        "Plasmoid: { configuration: { placeDisplayName: 'Portland, Intl Jetport, ME' } } }"), true, celsius);
    settle(400);
    check(asked.contains(QStringLiteral("/forecast?latitude=43.7&longitude=-70.3&current=temperature_2m")),
        QStringLiteral("for Portland in Maine it sent ") + asked.join(QLatin1Char(' ')));

    // A question nobody answers is given up on, and asked again.
    silent = true;
    const auto dropped = make(none, true, fahrenheit);
    settle(150);
    check(asked.size() == 1, QStringLiteral("waiting on an answer, sent ") + asked.join(QLatin1Char(' ')));
    silent = false;
    settle(600);
    check(text(dropped) == QStringLiteral("50°"), QStringLiteral("after a dropped question it shows ") + text(dropped));

    // Switched off, nothing is sent at all.
    const auto off = make(none, false, fahrenheit);
    settle(400);
    check(asked.isEmpty() && text(off) == QStringLiteral("—°"), QStringLiteral("asked with the online fallback off"));

    if (failures == 0) qInfo("PASS: the weather icon asks online only when it has to, and only roughly where");
    return failures == 0 ? 0 : 1;
}
