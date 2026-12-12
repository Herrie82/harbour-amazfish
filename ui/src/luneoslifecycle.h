/*
 * Copyright (C) 2026 Herman van Hazendonk <github.com@herrie.org>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

#ifndef LUNEOSLIFECYCLE_H
#define LUNEOSLIFECYCLE_H

#include <QObject>
#include <QPointer>
#include <QString>
#include <QUrl>

struct LSHandle;
struct LSMessage;
typedef struct _GMainLoop GMainLoop;

// Gives a native webOS card the app lifecycle that qml-runner gives a
// "type": "qml" app. qml-runner registers the app with
// com.webos.applicationManager/registerApp and, on each relaunch, writes the
// relaunch parameters to the window's "launchParams" property; LuneOS.Forms'
// LaunchParams reads them from there. A native app (amazfish is "type":
// "native", so SAM execs the binary and qml-runner never runs) gets none of
// this, so the status bar's app-menu button - which relaunches the app with
// {"palm-command": "open-app-menu"} - was never seen. This does the
// registration itself and feeds the same "launchParams" property, so the
// shared LaunchParams/app-menu QML works unchanged, exactly as in Phone.
class LuneOSLifecycle : public QObject {
    Q_OBJECT
public:
    // appId is the card's id (uk.co.piggz.amazfish); serviceName is the
    // bus name to register, kept distinct from the daemon's so the two do
    // not clash.
    LuneOSLifecycle(const QString &appId, const QString &serviceName, QObject *parent = nullptr);
    ~LuneOSLifecycle() override;

    // The WebOSWindow whose "launchParams" property receives the parameters.
    void setWindow(QObject *window) { m_window = window; }

    // Registers on the bus and subscribes to the lifecycle. Returns false and
    // warns if the bus refuses it; the app then runs without the app menu.
    bool start();

public slots:
    // Opens a URL in the webOS browser (Atlas) through the application manager.
    // Wired to QDesktopServices so the shared Qt.openUrlExternally() calls (the
    // donate and OAuth links) work on LuneOS, where Qt has no URL handler.
    void openUrl(const QUrl &url);

private:
    static bool launchCallback(LSHandle *sh, LSMessage *message, void *ctx);
    // Reply handler for the com.webos.applicationManager/registerApp
    // subscription: turns each {"event":"relaunch"} into handleRelaunch().
    static bool registerAppCallback(LSHandle *sh, LSMessage *message, void *ctx);
    void handleRelaunch(const QString &parameters);

    QString m_appId;
    QString m_serviceName;
    QPointer<QObject> m_window;
    LSHandle *m_handle = nullptr;
    GMainLoop *m_loop = nullptr;
};

#endif // LUNEOSLIFECYCLE_H
