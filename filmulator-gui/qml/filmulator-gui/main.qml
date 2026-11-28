import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import "gui_components"
import "colors.js" as Colors

ApplicationWindow {
    id: root
    title: qsTr("Filmulator")
    property real uiScale: settings.getUiScale()
    property int tempVisibility
    width: 1366 * uiScale
    height: 768 * uiScale
    minimumWidth: 1200 * uiScale
    minimumHeight: 700 * uiScale

    signal tooltipWanted(string text, int x, int y)
    signal imageURL(string newURL)
    property bool cropping: false
    property bool helpMode: false

    onClosing: (close) => {
        close.accepted = false
        importModel.exitWorker()
        filmProvider.exitWorker()
        close.accepted = true
    }

    Rectangle {
        id: fillRect
        anchors.fill: parent
        color: Colors.darkGray
    }

    SlimSplitView {
        anchors.fill: parent
        orientation: Qt.Vertical

        Item {
            id: tabContainer
            Layout.fillHeight: true
            Layout.minimumHeight: 200 * uiScale
            TabBar {
                id: tabs

                background:  Rectangle {
                    //needs to be invisible
                    color: "#00000000"
                }
                property real tabwidth: 105
                property real tabheight: 61
                property real rectx: 4
                property real recty: 28.5
                property real rectheight: 54

                Shortcut {
                    sequence: "Ctrl+1"
                    onActivated: tabs.currentIndex = 0
                }
                Shortcut {
                    sequence: "Ctrl+2"
                    onActivated: tabs.currentIndex = 1
                }
                Shortcut {
                    sequence: "Ctrl+3"
                    onActivated: tabs.currentIndex = 2
                }
                Shortcut {
                    sequence: "Ctrl+4"
                    onActivated: tabs.currentIndex = 3
                }
                Connections {
                    target: queueItem
                    function onDoubleClicked() {
                        tabs.currentIndex = 2
                    }
                }

                TabButton {
                    id: importButton
                    text: qsTr("Import")
                    width: tabs.tabwidth * uiScale
                    height: tabs.tabheight * uiScale
                    background: Rectangle {
                        x: tabs.rectx * uiScale
                        //WTF WHY!? why doesn't it scale properly if I don't do this instead of just uiscale?
                        y: tabs.recty * (1+1.2*(uiScale-1))
                        width: parent.width - 5*uiScale
                        height: tabs.rectheight * uiScale
                        radius: 8 * uiScale
                        border.width: 1 * uiScale
                        border.color: parent.checked ? Colors.lightOrange : Colors.middleGray
                        gradient: Gradient {
                            GradientStop { color: importButton.checked ? "#222222" : "#000000"; position: 0.0 }
                            GradientStop { color: "#111111";                                    position: 0.15}
                            GradientStop { color: "#111111";                                    position: 1.0 }
                        }
                        Item {
                            x: 0
                            y: 1.5 * uiScale
                            width: parent.width
                            height: (parent.height/2)*1.1
                            Text {
                                color: importButton.checked ? "white" : Colors.brightGray
                                text: importButton.text
                                anchors.centerIn: parent
                                //anchors.horizontalCenter: parent.horizontalCenter
                                //y: 7.75 * uiScale
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.bold: true
                                font.pixelSize: 12.0 * uiScale
                            }
                            FilmProgressBar {
                                id: importTabProgress
                                mini: true
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 22 * uiScale
                                width: parent.width - 8*uiScale
                                height: 6 * uiScale
                                value: importModel.progress
                                visible: (value > 0 && value < 1)
                                Connections {
                                    target: importModel
                                    function onProgressChanged() { importTabProgress.value = importModel.progress }
                                }
                                uiScale: root.uiScale
                            }
                        }
                    }
                    contentItem: Item {
                        //dummy to hide the default text
                    }
                }
                TabButton {
                    id: organizeButton
                    text: qsTr("Organize")
                    width: tabs.tabwidth * uiScale
                    height: tabs.tabheight * uiScale
                    background: Rectangle {
                        x: tabs.rectx * uiScale
                        //WTF WHY!? why doesn't it scale properly if I don't do this instead of just uiscale?
                        y: tabs.recty * (1+1.2*(uiScale-1))
                        width: parent.width - 5*uiScale
                        height: tabs.rectheight * uiScale
                        radius: 8 * uiScale
                        border.width: 1 * uiScale
                        border.color: parent.checked ? Colors.lightOrange : Colors.middleGray
                        gradient: Gradient {
                            GradientStop { color: organizeButton.checked ? "#222222" : "#000000"; position: 0.0 }
                            GradientStop { color: "#111111";                                      position: 0.15}
                            GradientStop { color: "#111111";                                      position: 1.0 }
                        }
                        Item {
                            x: 0
                            y: 1.5 * uiScale
                            width: parent.width
                            height: (parent.height/2)*1.1
                            Text {
                                color: organizeButton.checked ? "white" : Colors.brightGray
                                text: organizeButton.text
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.bold: true
                                font.pixelSize: 12.0 * uiScale
                            }
                        }
                    }
                    contentItem: Item {
                        //dummy to hide the default text
                    }
                }
                TabButton {
                    id: filmulateButton
                    text: qsTr("Filmulate")
                    width: tabs.tabwidth * uiScale
                    height: tabs.tabheight * uiScale
                    background: Rectangle {
                        x: tabs.rectx * uiScale
                        //WTF WHY!? why doesn't it scale properly if I don't do this instead of just uiscale?
                        y: tabs.recty * (1+1.2*(uiScale-1))
                        width: parent.width - 5*uiScale
                        height: tabs.rectheight * uiScale
                        radius: 8 * uiScale
                        border.width: 1 * uiScale
                        border.color: parent.checked ? Colors.lightOrange : Colors.middleGray
                        gradient: Gradient {
                            GradientStop { color: filmulateButton.checked ? "#222222" : "#000000"; position: 0.0 }
                            GradientStop { color: "#111111";                                       position: 0.15}
                            GradientStop { color: "#111111";                                       position: 1.0 }
                        }
                        Item {
                            x: 0
                            y: 1.5 * uiScale
                            width: parent.width
                            height: (parent.height/2)*1.1
                            Text {
                                color: filmulateButton.checked ? "white" : Colors.brightGray
                                text: filmulateButton.text
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.bold: true
                                font.pixelSize: 12.0 * uiScale
                            }
                        }
                    }
                    contentItem: Item {
                        //dummy to hide the default text
                    }
                }
                TabButton {
                    id: settingsButton
                    text: qsTr("Settings")
                    width: tabs.tabwidth * uiScale
                    height: tabs.tabheight * uiScale
                    background: Rectangle {
                        x: tabs.rectx * uiScale
                        //WTF WHY!? why doesn't it scale properly if I don't do this instead of just uiscale?
                        y: tabs.recty * (1+1.2*(uiScale-1))
                        width: parent.width - 5*uiScale
                        height: tabs.rectheight * uiScale
                        radius: 8 * uiScale
                        border.width: 1 * uiScale
                        border.color: parent.checked ? Colors.lightOrange : Colors.middleGray
                        gradient: Gradient {
                            GradientStop { color: settingsButton.checked ? "#222222" : "#000000"; position: 0.0 }
                            GradientStop { color: "#111111";                                      position: 0.15}
                            GradientStop { color: "#111111";                                      position: 1.0 }
                        }
                        Item {
                            x: 0
                            y: 1.5 * uiScale
                            width: parent.width
                            height: (parent.height/2)*1.1
                            Text {
                                color: settingsButton.checked ? "white" : Colors.brightGray
                                text: settingsButton.text
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.bold: true
                                font.pixelSize: 12.0 * uiScale
                            }
                        }
                    }
                    contentItem: Item {
                        //dummy to hide the default text
                    }
                }
            }

            StackLayout {
                id: mainContent
                x: 0
                y: Math.ceil(36 * uiScale)
                width: parent.width
                height: parent.height-y

                currentIndex: tabs.currentIndex

                Import {
                    id: importItem
                    helpMode: root.helpMode
                    Component.onCompleted: {
                        importItem.tooltipWanted.connect(root.tooltipWanted)
                    }
                    uiScale: root.uiScale
                }

                Organize {
                    id: organizeItem
                    onOrganizeTab: tabs.currentIndex == 1
                    helpMode: root.helpMode
                    Component.onCompleted: {
                        organizeItem.tooltipWanted.connect(root.tooltipWanted)
                    }
                    uiScale: root.uiScale
                }

                Edit {
                    id: editItem
                    onEditTab: tabs.currentIndex == 2
                    helpMode: root.helpMode
                    Component.onCompleted: {
                        editItem.tooltipWanted.connect(root.tooltipWanted)
                        editItem.imageURL.connect(root.imageURL)
                        if (startOnFilmulate)
                        {
                            tabs.currentIndex = 2
                        }
                    }
                    onRequestingCroppingChanged: {
                        root.cropping = editItem.requestingCropping
                    }
                    uiScale: root.uiScale
                }

                Settings {
                    id: settingsItem
                    helpMode: root.helpMode
                    Component.onCompleted: {
                        settingsItem.tooltipWanted.connect(root.tooltipWanted)
                    }
                    uiScale: root.uiScale
                }
            }
            Rectangle {
                id: tabBottomBorder
                x: 0
                y: 36 * uiScale
                width: parent.width
                height: 1 * uiScale
                color: Colors.whiteGrayH
            }

            ToolButton {
                id: helpButton
                x: parent.width - width - 2 * uiScale
                y: 2 * uiScale
                width: 100 * uiScale
                height: 32 * uiScale
                text: qsTr("Help")
                tooltipText: root.helpMode ? qsTr("Make helpful tips show up only after a delay.") : qsTr("Show helpful tips immediately when you hover over tools.")
                highlight: root.helpMode
                noOutlineClick: true
                onTriggered: {
                    root.helpMode = !root.helpMode
                }
                tooltipInstant: true //we always want this button to show tooltips instantly
                Component.onCompleted: {
                    helpButton.tooltipWanted.connect(root.tooltipWanted)
                }
                uiScale: root.uiScale
            }
        }


        Rectangle {
            id: queue
            color: Colors.darkGray
            height: 100 * uiScale
            Layout.minimumHeight: 50 * uiScale

            Queue {
                id: queueItem
                onEditTab: tabs.currentIndex == 2
                anchors.fill: parent
                uiScale: root.uiScale
                Connections {
                    target: root
                    function onImageURL(newURL) {
                        //This is for telling the queue to grab the same image as the main editor
                        // so that the queue matches what you see in the editor.
                        if (!root.cropping) {
                            console.log("main.qml queueItem update url")
                            queueItem.url = newURL;
                        } else {
                            console.log("REMOVEME queueItem we're cropping now")
                        }
                    }
                }
                helpMode: root.helpMode
                Component.onCompleted: {
                    queueItem.tooltipWanted.connect(root.tooltipWanted)
                }
            }
        }
    }


    //Tooltip handling
    onTooltipWanted: (text, x, y) => {
        tooltipText.text = text
        tooltipCatcher.primed = true
        tooltipCatcher.xInput = x
        tooltipCatcher.yInput = y
        tooltipCatcher.startX = x
        tooltipCatcher.startY = y
        tooltipCatcher.enabled = true
        tooltipCatcher.visible = true
    }

    MouseArea {
        id: tooltipCatcher
        acceptedButtons: Qt.NoButton
        anchors.fill: fillRect
        hoverEnabled: true
        enabled: false
        visible: false
        propagateComposedEvents: true
        property int xInput
        property int yInput
        property real startX
        property real startY
        property Item sourceItem
        property bool primed: false

        onEnabledChanged: {
            if (enabled) {
                console.log("tooltip requested")
                console.log(xInput)
                console.log(yInput)
                tooltipCatcher.setPosition(xInput, yInput)
            }
        }

        //In Qt6, these first two have been firing instantly when the tooltip starts.
        //So I put a tiny box under where we expect the cursor to be (hoverItem)
        // with a hover handler, and only disable the tooltip if the mouse
        // is not where it was when the tooltip was triggered.
        onPositionChanged: {
            if (!hoverDetector.hovered) {
                console.log("tooltip pos changed")
                tooltipCatcher.visible = false
                tooltipCatcher.enabled = false
                tooltipCatcher.primed = false
            }
        }
        onExited: {
            if (!hoverDetector.hovered) {
                console.log("tooltip exited")
                tooltipCatcher.visible = false
                tooltipCatcher.enabled = false
                tooltipCatcher.primed = false
            }
        }
        onWheel: {
            console.log("tooltip wheeled")
            tooltipCatcher.visible = false
            tooltipCatcher.enabled = false
            tooltipCatcher.primed = false
            wheel.accepted = false
        }

        Rectangle {
            id: hoverItem
            width: 1
            height: 1
            z: 11
            color: Colors.brightOrange
            HoverHandler {
                id: hoverDetector
            }
        }

        Rectangle {
            id: tooltipBox
            color: Colors.darkGray
            border.color: Colors.lowGray
            border.width: 2 * uiScale
            radius: 10 * uiScale
            property int padding: 6 * uiScale
            property int maxWidth: 250 * uiScale
            property int minHeight: 30 * uiScale
            property int posPad: 10 * uiScale
            property bool topAnchor: true //what side the tooltip is coming from
            property bool leftAnchor: true
            width: Math.min(maxWidth, tooltipText.contentWidth + 2*padding)
            //For some reason, this switch needs to exist in height so that 1-line tooltips are displayed correctly the first time.
            height: parent.primed ? (tooltipText.contentHeight + 2*padding) : 12
            z: 10
            Rectangle {
                id: sharpOutline
                color: parent.border.color
                width: parent.radius
                height: parent.radius
                x: parent.leftAnchor ? 0 : parent.width-width
                y: parent.topAnchor  ? 0 : parent.height-height
            }
            Rectangle {
                id: sharpOutlineMask
                color: parent.color
                width: parent.radius
                height: parent.radius
                x: parent.leftAnchor ? parent.border.width : parent.width-width-parent.border.width
                y: parent.topAnchor  ? parent.border.width : parent.height-height-parent.border.width
            }
            Text {
                id: tooltipText
                x: parent.padding
                y: parent.padding
                width: parent.maxWidth - 2*parent.padding
                wrapMode: Text.WordWrap
                color: "#FFFFFFFF"
                font.pixelSize: 12.0 * uiScale
            }
        }
        function setPosition(xIn, yIn) {
            hoverItem.x = xIn
            hoverItem.y = yIn
            if (tooltipBox.height + yIn < root.height) {
                tooltipBox.y = yIn
                tooltipBox.topAnchor = true
            }
            else {
                tooltipBox.y = yIn - tooltipBox.height
                tooltipBox.topAnchor = false
            }
            if (tooltipBox.width + xIn + tooltipBox.posPad < root.width) {
                tooltipBox.x = xIn + tooltipBox.posPad
                tooltipBox.leftAnchor = true
            }
            else {
                tooltipBox.x = xIn - tooltipBox.width
                tooltipBox.leftAnchor = false
            }
        }
    }

    //Global keyboard shortcut handling
    Shortcut {
        id: fullscreenAction
        sequence: StandardKey.FullScreen
        onActivated: {
            if (root.visibility !== 5) {
                root.tempVisibility = root.visibility
                root.visibility = 5//"FullScreen"
            }
            else {
                root.visibility = root.tempVisibility
            }
        }
    }
    Shortcut {
        id: enterEater
        sequence: StandardKey.InsertParagraphSeparator
        onActivated: {
            //do nothing
            //this doesn't seem to be activated, but just in case...
        }
    }
    Shortcut {
        id: spaceEater
        sequence: " "
        onActivated: {
            //do nothing
        }
    }
}
