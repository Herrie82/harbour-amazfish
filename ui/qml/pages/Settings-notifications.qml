import QtQuick 2.0
import uk.co.piggz.amazfish 1.0
import "../components"
import "../components/platform"

DialogListPL {
    id: notifPage

    title: qsTr("Notifications settings")
    acceptText: qsTr("Save Settings")
    onAccepted: {
        saveSettings();
    }

    // webOS has no Save button: settings are live. On LuneOS each change is
    // saved at once and the header Accept button is hidden. The other flavours
    // keep the Save-on-accept dialog. IS_LUNEOS is a context property set in
    // harbour-amazfish-ui.cpp.
    property bool liveSave: (typeof IS_LUNEOS !== "undefined") && (IS_LUNEOS === "YES")
    property bool hideAcceptButton: liveSave

    // The list has one switch per app, added the first time that app sends a
    // notification. It is empty until then, so explain that rather than show a
    // blank page.
    placeholderEnabled: settingsListModel.count === 0
    placeholderText: qsTr("No notifications yet.\nEach app that sends you a notification is added here, with a switch to forward it to the watch or not.")

    model: ListModel {
        id: settingsListModel
    }
    delegate: ListItemPL {
        width: parent.width
        height: textSwitch.height

        TextSwitchPL {
            id: textSwitch
            text: name
            checked: value
            anchors.verticalCenter: parent.verticalCenter
            onCheckedChanged: {
                settingsListModel.setProperty(index, "value", checked)
                if (notifPage.liveSave)
                    notifPage.saveSettings()
            }

        }
        menu: ContextMenuPL {
            id: contextMenu

            ContextMenuItemPL {
                iconName: styler.iconDelete
                text: qsTr("Remove")
                onClicked: {
                    settingsListModel.remove(index)
                    if (notifPage.liveSave)
                        notifPage.saveSettings()
                }
            }

        }

    }

    Component.onCompleted: {
        var settings = AmazfishConfig.notificationSettings;
        var keys = Object.keys(settings);

        settingsListModel.clear();

        for (var i = 0; i < keys.length; i++) {
            var key = keys[i];
            settingsListModel.append({"name": key, "value": settings[key]});
        }
    }

    function saveSettings() {
            var newSettings = {};

            for (var i = 0; i < settingsListModel.count; i++) {
                var item = settingsListModel.get(i);
                newSettings[item.name] = item.value;
            }
            AmazfishConfig.notificationSettings = newSettings;
        }
}
