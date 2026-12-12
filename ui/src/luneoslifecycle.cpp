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

#include "luneoslifecycle.h"

#include <QDebug>
#include <QJsonDocument>
#include <QJsonObject>

#include <glib.h>
#include <luna-service2/lunaservice.h>

LuneOSLifecycle::LuneOSLifecycle(const QString &appId, const QString &serviceName, QObject *parent)
    : QObject(parent)
    , m_appId(appId)
    , m_serviceName(serviceName)
{
}

LuneOSLifecycle::~LuneOSLifecycle()
{
    if (m_handle) {
        LSError lserror;
        LSErrorInit(&lserror);
        if (!LSUnregister(m_handle, &lserror)) {
            qWarning() << "LuneOSLifecycle: LSUnregister failed:" << lserror.message;
            LSErrorFree(&lserror);
        }
        m_handle = nullptr;
    }

    if (m_loop) {
        g_main_loop_unref(m_loop);
        m_loop = nullptr;
    }
}

bool LuneOSLifecycle::start()
{
    // Register as an application service. The bus name is kept distinct from
    // the daemon's, but the appId ties this connection to the card, so SAM's
    // registerApp resolves it. A plain LSRegister carries no appId; SAM then
    // answers a relaunch by restarting the app instead of delivering the
    // event, and the app menu never opens.
    LSError lserror;
    LSErrorInit(&lserror);
    if (!LSRegisterApplicationService(m_serviceName.toUtf8().constData(),
                                      m_appId.toUtf8().constData(),
                                      &m_handle, &lserror)) {
        qWarning() << "LuneOSLifecycle: LSRegisterApplicationService failed:" << lserror.message;
        LSErrorFree(&lserror);
        return false;
    }

    // Attach to a loop on the default GMainContext. The loop is not run here;
    // Qt's event loop drives that context, so replies arrive on the Qt thread.
    m_loop = g_main_loop_new(nullptr, FALSE);
    if (!LSGmainAttach(m_handle, m_loop, &lserror)) {
        qWarning() << "LuneOSLifecycle: LSGmainAttach failed:" << lserror.message;
        LSErrorFree(&lserror);
        return false;
    }

    // Subscribe to the app lifecycle so SAM delivers {"event":"relaunch"} in
    // place. The status bar's app-menu button relaunches the app with
    // {"palm-command":"open-app-menu"}; registerAppCallback feeds that to the
    // window's launchParams, which LuneOS.Forms' LaunchParams turns into the
    // app menu. A plain LSCall, so the hub attaches the app identity itself.
    LSMessageToken token = LSMESSAGE_TOKEN_INVALID;
    if (!LSCall(m_handle, "luna://com.webos.applicationManager/registerApp",
                "{\"subscribe\":true}", &LuneOSLifecycle::registerAppCallback,
                this, &token, &lserror)) {
        qWarning() << "LuneOSLifecycle: registerApp subscribe failed:" << lserror.message;
        LSErrorFree(&lserror);
    }

    return true;
}

void LuneOSLifecycle::openUrl(const QUrl &url)
{
    if (!m_handle || !url.isValid())
        return;

    // The webOS application manager has no "open"; launch the browser (Atlas)
    // and hand it the URL as its "target" parameter, the way AppLauncher does.
    QJsonObject params;
    params.insert(QStringLiteral("target"), url.toString());
    QJsonObject request;
    request.insert(QStringLiteral("id"), QStringLiteral("org.webosports.app.atlas"));
    request.insert(QStringLiteral("params"), params);
    const QByteArray payload = QJsonDocument(request).toJson(QJsonDocument::Compact);

    LSError lserror;
    LSErrorInit(&lserror);
    LSMessageToken token = LSMESSAGE_TOKEN_INVALID;
    if (!LSCall(m_handle, "luna://com.webos.applicationManager/launch",
                payload.constData(), &LuneOSLifecycle::launchCallback, this,
                &token, &lserror)) {
        qWarning() << "LuneOSLifecycle: openUrl launch failed:" << lserror.message;
        LSErrorFree(&lserror);
    }
}

bool LuneOSLifecycle::launchCallback(LSHandle *sh, LSMessage *message, void *ctx)
{
    Q_UNUSED(sh);
    Q_UNUSED(ctx);
    const char *payload = LSMessageGetPayload(message);
    if (payload) {
        const QJsonDocument doc = QJsonDocument::fromJson(QByteArray(payload));
        if (doc.isObject() && !doc.object().value(QStringLiteral("returnValue")).toBool(true))
            qWarning() << "LuneOSLifecycle: browser launch rejected:" << payload;
    }
    return true;
}

bool LuneOSLifecycle::registerAppCallback(LSHandle *sh, LSMessage *message, void *ctx)
{
    Q_UNUSED(sh);
    LuneOSLifecycle *self = static_cast<LuneOSLifecycle *>(ctx);
    const char *payload = LSMessageGetPayload(message);
    if (!self || !payload)
        return true;

    const QJsonObject response = QJsonDocument::fromJson(QByteArray(payload)).object();
    if (response.value(QStringLiteral("event")).toString() == QStringLiteral("relaunch")) {
        const QJsonObject parameters = response.value(QStringLiteral("parameters")).toObject();
        self->handleRelaunch(QString::fromUtf8(
            QJsonDocument(parameters).toJson(QJsonDocument::Compact)));
    }
    return true;
}

void LuneOSLifecycle::handleRelaunch(const QString &parameters)
{
    if (!m_window || parameters.isEmpty())
        return;

    // The relaunch carries the launch parameters, e.g.
    // {"palm-command":"open-app-menu"} from the status bar's app-menu button.
    // Hand them to the window as qml-runner does, so LuneOS.Forms' LaunchParams
    // picks them up and opens the app menu.
    m_window->setProperty("launchParams", parameters);
}
