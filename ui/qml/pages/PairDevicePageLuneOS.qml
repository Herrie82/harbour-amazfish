import QtQuick 2.0
import LuneOS.Bluetooth 0.2
import QtQml.Models 2.2
import uk.co.piggz.amazfish 1.0
import "../components"
import "../components/platform"

// LuneOS pairing page. bluetooth2 owns BlueZ here, so discovery runs through
// LuneOS.Bluetooth instead of BluezQt. The actual pairing is still handed to
// the daemon with DaemonInterfaceInstance.pair(), as on the other platforms.
PageListPL {
    id: page
    title: qsTr("Pair Device")

    placeholderText: qsTr("No devices found")
    placeholderEnabled: (delegateModel.count === 0) && !busy
    property bool busy: (BluetoothManager.discovering && !page.count) || DaemonInterfaceInstance.connectionState == "pairing"

    property string pattern
    property string _deviceName
    property string _deviceAddress
    property string _deviceType

    property variant enforcedDeviceType

    function startDiscovery() {
        BluetoothManager.powered = true;
        if (BluetoothManager.discovering) {
            return;
        }
        BluetoothManager.discoveringMode = true;
        BluetoothManager.searchAgain();
    }

    function stopDiscovery() {
        BluetoothManager.discoveringMode = false;
    }

    Connections {
        target: DaemonInterfaceInstance

        onConnectionStateChanged: {
            if (DaemonInterfaceInstance.connectionState == "paired" || DaemonInterfaceInstance.connectionState == "connected") {
                AmazfishConfig.pairedAddress = _deviceAddress
                AmazfishConfig.pairedName = _deviceName
                AmazfishConfig.pairedType = _deviceType
                console.log("Paired with", AmazfishConfig.pairedName, AmazfishConfig.pairedType, AmazfishConfig.pairedAddress, _deviceName, _deviceAddress);
                app.pages.pop(app.rootPage);
            }
        }
    }

    BluetoothDevicesModel {
        id: devicesModel
    }

    DeviceListModel {
        id: deviceListModel
    }

    function deviceListFind(friendlyName) {
        for (var i = 0; i < deviceListModel.count; i++) {
            var device = deviceListModel.get(i);
            try {
                var regex = new RegExp(device.pattern)
                if (regex.test(friendlyName)) {
                    return device;
                }

            } catch(e) {
                console.error("Invalid regex: " + device.pattern, e);
            }
        }
        return {
            deviceType: "",
            icon: "",
            auth: false,
            pattern: ""
        }
    }

    DelegateModel {
        id: delegateModel
        model: devicesModel

        groups: DelegateModelGroup {
            id: visibleItems
            name: "visible"
            includeByDefault: false
        }

        filterOnGroup: enforcedDeviceType ? "" : "visible"

        items.onChanged: {
            var itemsCount = items.count
            if (itemsCount > 0) {
                items.setGroups(0, itemsCount, "items")
            }

            for (var i = 0; i < itemsCount; ++i) {
                var btItem = items.get(i)
                var device = deviceListFind(btItem.model.FriendlyName);
                btItem.inVisible = (device.deviceType !== "");
            }

        }

        delegate: ListItemPL {
            id: listItem
            property var device: deviceListFind(model.FriendlyName)
            contentHeight: styler.themeItemSizeLarge

            onClicked: {
                var device_auth = (enforcedDeviceType !== undefined) ? enforcedDeviceType.auth : device.auth;

                _deviceName = model.FriendlyName;
                _deviceType = (enforcedDeviceType !== undefined) ? enforcedDeviceType.deviceType : device.deviceType
                _deviceAddress = model.Address;

                if (device_auth) {
                    var authdialog = app.pages.push(Qt.resolvedUrl("./AuthKeyDialog.qml"));
                    authdialog.accepted.connect(function() {
                        page.stopDiscovery();
                        DaemonInterfaceInstance.pair(_deviceName, _deviceType, _deviceAddress);
                    })
                    return;
                }

                stopDiscovery();
                DaemonInterfaceInstance.pair(_deviceName, _deviceType, _deviceAddress);
            }

            Item {
                anchors {
                    left: parent.left
                    right: parent.right
                    margins: styler.themeHorizontalPageMargin
                    verticalCenter: parent.verticalCenter
                }
                height: nameLabel.height + addressLabel.height + styler.themePaddingSmall

                Image {
                    id: iconImage
                    source: device.icon
                    height: parent.height
                    fillMode: Image.PreserveAspectFit
                }


                LabelPL {
                    id: nameLabel
                    anchors.left: iconImage.right
                    width: parent.width - iconImage.paintedWidth
                    text: model.FriendlyName
                    color: listItem.pressed ? styler.themeHighlightColor : styler.themePrimaryColor
                }

                LabelPL {
                    id: addressLabel
                    anchors {
                        top: nameLabel.bottom
                        topMargin: styler.themePaddingSmall
                        left: iconImage.right
                    }
                    width: nameLabel.width
                    text: model.Address
                    color: listItem.pressed ? styler.themeSecondaryHighlightColor : styler.themeSecondaryColor
                }
            }
        }
    }

    // Set to undefined when pairing to show busy indicator only
    model: (DaemonInterfaceInstance !== undefined) && !DaemonInterfaceInstance.pairing && delegateModel.count > 0
           ? delegateModel
           : undefined


    pageMenu: PageMenuPL {

        PageMenuItemPL {
            text: (enforcedDeviceType !== undefined) ? enforcedDeviceType.deviceType : qsTr("Select device type")
            onClicked: {
                if (enforcedDeviceType !== undefined) {
                    enforcedDeviceType = undefined
                } else {

                    var enforceTypeDialog = app.pages.push(Qt.resolvedUrl("./PairDeviceTypeDialog.qml"));
                    enforceTypeDialog.selected.connect(function(d) {
                        enforcedDeviceType = d;
                    })

                    return;
                }

            }
        }

        PageMenuItemPL {
            enabled: (DaemonInterfaceInstance !== undefined) && !DaemonInterfaceInstance.pairing
            iconSource: BluetoothManager.discovering ? "" : (styler.iconDeviceScan !== undefined ? styler.iconDeviceScan : "")
            text: BluetoothManager.discovering
                  ? qsTr("Stop scanning")
                  : qsTr("Scan for devices")
            onClicked: {
                if (BluetoothManager.discovering) {
                    stopDiscovery();
                } else {
                    startDiscovery();
                }
            }
        }

        PageMenuItemPL {
            visible: text != ""
            text: BluetoothManager.discovering
                  ? qsTr("Scanning for devices...")
                  : DaemonInterfaceInstance.pairing
                    ? qsTr("Pairing...")
                    : ""
        }

    }

    BusyIndicatorPL {
        id: busyIndicator
        anchors.centerIn: parent
        running: busy
    }

    Component.onCompleted: startDiscovery()
    Component.onDestruction: stopDiscovery()
}
