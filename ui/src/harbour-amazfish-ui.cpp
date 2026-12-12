#ifdef QT_QML_DEBUG
#include <QtQuick>
#endif

#include <QQuickView>
#include <QApplication>
#include <QQmlContext>

#ifdef MER_EDITION_SAILFISH
#include <sailfishapp.h>
#else
#include <QQmlApplicationEngine>
#include <QQuickWindow>
#endif

#include <QLoggingCategory>
#include <QStandardPaths>
#ifdef flavor_luneos
#include <QDesktopServices>
#endif
#include <QTranslator>
#ifdef UUITK_EDITION
#include <QFileInfo>
#endif
#ifdef flavor_luneos
#include <QQuickStyle>
#include "luneoslifecycle.h"
#endif

#include "datasource.h"
#include "sportsdatamodel.h"
#include "paimodel.h"
#include "sportsmetamodel.h"
#include "daemoninterface.h"
#include "amazfish.h"

#include "weather/citysearchmodel.h"
#include "weather/citymanager.h"
#include "weather/city.h"
#include "weather/currentweather.h"

#include "trackloader.h"
#include "amazfishconfig.h"

#include "o2/src/o2.h"

QByteArray encryptDecrypt(QByteArray toEncrypt) {
    char       key    = 'K';
    QByteArray output = toEncrypt;

    for (int i = 0; i < toEncrypt.size(); i++) {
        output[i] = toEncrypt.at(i) ^ key;
    }

    return output;
}

int main(int argc, char *argv[])
{
#ifdef PROJECT_GIT_VERSION
    qDebug() << "Starting harbour-amazfish-ui " << PROJECT_GIT_VERSION;
#endif

    QGuiApplication *app;
#ifdef MER_EDITION_SAILFISH
    app = SailfishApp::application(argc, argv);
#else
    app = new QApplication(argc, argv);

  {
    QString tr_path(TRANSLATION_FOLDER);
    if ( !tr_path.isEmpty() ) {
        QString locale = QLocale::system().name();
        QTranslator *translator = new QTranslator();

        if ( !translator->load(QLocale(), "harbour-amazfish-ui", "-", tr_path) ) {
            qWarning() << "Failed to load translation for " << locale << " " << tr_path;
        }

        app->installTranslator(translator);
      }

  }

#endif

    QCoreApplication::setOrganizationName("harbour-amazfish");
    QCoreApplication::setOrganizationDomain("piggz.co.uk");
    QCoreApplication::setApplicationName("harbour-amazfish");
    QGuiApplication::setApplicationDisplayName("Amazfish");

#ifdef flavor_luneos
    // LuneOS ships its Qt Quick Controls look as the QtQuick.Controls.LuneOS
    // style module. When launched by the app manager with "useLuneOSStyle" in
    // appinfo.json, it sets QT_QUICK_CONTROLS_STYLE for us; this is the
    // fallback for running the binary directly. The full module name is
    // required - the short name "LuneOS" makes Qt look for a module by that
    // name and fail.
    if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE")) {
        QQuickStyle::setStyle(QStringLiteral("QtQuick.Controls.LuneOS"));
    }
#endif

#ifdef PROJECT_GIT_VERSION
    // Flatpak sets all file times to a constant, so Qt cannot see that QML in qrc changed. One cache per version.
    if (qEnvironmentVariableIsEmpty("QML_DISK_CACHE_PATH")) {
        QString cachePath = QStandardPaths::writableLocation(QStandardPaths::CacheLocation);
        cachePath += QStringLiteral("/qmlcache-") + PROJECT_GIT_VERSION;
        qputenv("QML_DISK_CACHE_PATH", cachePath.toUtf8());
    }
#endif

    // disable new QML connection syntax debug messages for as long as
    // older Qt versions (5.12 and older) are supported
    QLoggingCategory::setFilterRules(QStringLiteral("qt.qml.connections=false"));

#if (QT_VERSION >= QT_VERSION_CHECK(5, 11, 0))
    // add fallback icon path
    QIcon::setFallbackSearchPaths(QIcon::fallbackSearchPaths() << ":qml/custom-icons");

    qDebug() << QIcon::themeSearchPaths() << QIcon::fallbackSearchPaths();
#endif

    SportsDataModel sportsDataModel;
    SportsMetaModel sportsMetaModel;
    PaiModel paiModel;
    DaemonInterface daemonInterface;
    DataSource dataSource;

    qmlRegisterType<CitySearchModel>("org.SfietKonstantin.weatherfish", 1, 0, "CitySearchModel");
    qmlRegisterType<CityManager>("org.SfietKonstantin.weatherfish", 1, 0, "CityManager");
    qmlRegisterType<City>("org.SfietKonstantin.weatherfish", 1, 0, "City");
    qmlRegisterType<CurrentWeather>("org.SfietKonstantin.weatherfish", 1, 0, "CurrentWeather");
    qmlRegisterType<TrackLoader>("uk.co.piggz.amazfish", 1, 0, "TrackLoader");
    qmlRegisterType<O2>("com.pipacs.o2", 1, 0, "O2");

    qmlRegisterUncreatableType<DataSource>("uk.co.piggz.amazfish", 1, 0, "DataSource", "Data Source type available only for enum datatypes");
    qmlRegisterUncreatableType<Amazfish>("uk.co.piggz.amazfish", 1, 0, "Amazfish", "Amazfish type available only for enum datatypes");

    qmlRegisterSingletonType<AmazfishConfig>("uk.co.piggz.amazfish", 1, 0, "AmazfishConfig", AmazfishConfig::qmlInstance);


#ifdef MER_EDITION_SAILFISH
    QQuickView *view = SailfishApp::createView();
#else
    QQmlApplicationEngine *view = new QQmlApplicationEngine();
#endif
    view->rootContext()->setContextProperty("DaemonInterfaceInstance", &daemonInterface);
    view->rootContext()->setContextProperty("SportsModel", &sportsDataModel);
    view->rootContext()->setContextProperty("SportsMeta", &sportsMetaModel);
    view->rootContext()->setContextProperty("PaiModel", &paiModel);
    view->rootContext()->setContextProperty("dataSource", &dataSource);

    view->rootContext()->setContextProperty("STRAVA_CLIENT_SECRET", encryptDecrypt("}{s{--z*.x{y{ss///x/x){*xz{(|yy/{syr-/})"));
    view->rootContext()->setContextProperty("STRAVA_CLIENT_ID", "13707");

#ifdef DISABLE_SYSTEMD
    view->rootContext()->setContextProperty("ENABLE_SYSTEMD", "NO");
#else
    view->rootContext()->setContextProperty("ENABLE_SYSTEMD", "YES");
#endif

    // Lets shared QML keep a webOS-only behaviour (e.g. live settings with no
    // Save button) without changing the other flavours.
#ifdef flavor_luneos
    view->rootContext()->setContextProperty("IS_LUNEOS", "YES");
#else
    view->rootContext()->setContextProperty("IS_LUNEOS", "NO");
#endif

#ifdef MER_EDITION_SAILFISH
    view->setSource(QUrl("qrc:/qml/harbour-amazfish.qml"));
    view->show();
#elif UUITK_EDITION
    view->rootContext()->setContextProperty("APPLICATION_FILE_DIR",  QFileInfo(QCoreApplication::applicationFilePath()).absolutePath());
    view->load(QUrl("qrc:/qml/harbour-amazfish.qml"));
#else
    view->load(QUrl("qrc:/qml/harbour-amazfish.qml"));
    if (view->rootObjects().isEmpty()) {
        return -1;
    }

    if (QQuickWindow* window = qobject_cast<QQuickWindow*>(view->rootObjects().at(0))) {
        window->setIcon(QIcon(":/icons/172x172/harbour-amazfish-ui.png"));

#ifdef flavor_luneos
        // Register for the webOS app lifecycle so the status bar's app-menu
        // button reaches us. Native apps do not get this from qml-runner, so
        // we do it ourselves and feed the window's launchParams; see
        // LuneOSLifecycle. The bus name is distinct from the daemon's.
        static LuneOSLifecycle lifecycle(QStringLiteral("uk.co.piggz.amazfish"),
                                         QStringLiteral("uk.co.piggz.amazfish.ui"));
        lifecycle.setWindow(window);
        lifecycle.start();

        // Qt has no URL handler on LuneOS, so Qt.openUrlExternally() (the donate
        // and OAuth links) does nothing. Route http/https through the lifecycle
        // service, which opens them in the browser.
        QDesktopServices::setUrlHandler(QStringLiteral("http"), &lifecycle, "openUrl");
        QDesktopServices::setUrlHandler(QStringLiteral("https"), &lifecycle, "openUrl");
#endif
    }

#endif

    int result = app->exec();
    // Delete the QML before daemonInterface goes away, so that its bindings do not see a null object.
    delete view;
    return result;
}
