import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.platform as Platform
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "./sensors"

KCM.SimpleKCM {
    id: colorsPage

    property alias cfg_useCustomColors: useCustomColorsCheck.checked
    property string cfg_fontColor
    property string cfg_labelColor
    property string cfg_iconColor
    property alias cfg_enableThresholdColors: enableThresholdCheck.checked
    property string cfg_warningColor: "#e5a50a"
    property string cfg_criticalColor: "#da4453"
    property alias cfg_cpuWarningThreshold: cpuWarnSlider.value
    property alias cfg_cpuCriticalThreshold: cpuCritSlider.value
    property alias cfg_tempWarningThreshold: tempWarnSlider.value
    property alias cfg_tempCriticalThreshold: tempCritSlider.value
    property alias cfg_systemWarningThreshold: systemWarnSlider.value
    property alias cfg_systemCriticalThreshold: systemCritSlider.value
    property alias cfg_ramWarningThreshold: ramWarnSlider.value
    property alias cfg_ramCriticalThreshold: ramCritSlider.value
    property alias cfg_swapWarningThreshold: swapWarnSlider.value
    property alias cfg_swapCriticalThreshold: swapCritSlider.value
    property alias cfg_ramTempWarningThreshold: ramTempWarnSlider.value
    property alias cfg_ramTempCriticalThreshold: ramTempCritSlider.value
    property alias cfg_gpuWarningThreshold: gpuWarnSlider.value
    property alias cfg_gpuCriticalThreshold: gpuCritSlider.value
    property alias cfg_gpuVramWarningThreshold: gpuVramWarnSlider.value
    property alias cfg_gpuVramCriticalThreshold: gpuVramCritSlider.value
    property alias cfg_gpuTempWarningThreshold: gpuTempWarnSlider.value
    property alias cfg_gpuTempCriticalThreshold: gpuTempCritSlider.value
    property alias cfg_batteryWarningThreshold: batWarnSlider.value
    property alias cfg_batteryCriticalThreshold: batCritSlider.value
    property alias cfg_diskWarningThreshold: diskWarnSlider.value
    property alias cfg_diskCriticalThreshold: diskCritSlider.value
    property alias cfg_diskTempWarningThreshold: diskTempWarnSlider.value
    property alias cfg_diskTempCriticalThreshold: diskTempCritSlider.value
    property alias cfg_coolantTempWarningThreshold: coolantTempWarnSlider.value
    property alias cfg_coolantTempCriticalThreshold: coolantTempCritSlider.value

    readonly property string defaultWarningColor: "#e5a50a"
    readonly property string defaultCriticalColor: "#da4453"

    property string cfg_tempUnit: "C"

    function isRgbHex(value) {
        return /^#[0-9A-Fa-f]{6}$/.test(value)
    }

    function colorToRgbHex(colorValue) {
        if (!colorValue || colorValue.r === undefined || colorValue.g === undefined || colorValue.b === undefined) {
            return ""
        }

        function channelToHex(channel) {
            const value = Math.max(0, Math.min(255, Math.round(channel * 255)))
            return value.toString(16).padStart(2, "0")
        }

        return "#" + channelToHex(colorValue.r) + channelToHex(colorValue.g) + channelToHex(colorValue.b)
    }

    function openColorDialog(dialog, value, fallbackColor) {
        const initialColor = isRgbHex(value) ? value : fallbackColor
        dialog.color = initialColor
        dialog.currentColor = initialColor
        dialog.open()
    }

    Kirigami.FormLayout {

        // === Section: Custom Font Color ===

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Font Color")
        }

        CheckBox {
            id: useCustomColorsCheck
            Kirigami.FormData.label: i18n("Use custom font color:")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Color:")
            enabled: cfg_useCustomColors
            spacing: Kirigami.Units.smallSpacing


            Button {
                id: fontColorButton
                text: ""
                padding: 0
                implicitWidth: Kirigami.Units.gridUnit * 2
                implicitHeight: Kirigami.Units.gridUnit * 1.5
                onClicked: colorsPage.openColorDialog(fontColorDialog, cfg_fontColor, Kirigami.Theme.textColor)

                background: Rectangle {
                    radius: 4
                    border.width: 1
                    border.color: fontColorButton.visualFocus ? Kirigami.Theme.highlightColor : Qt.rgba(1, 1, 1, 0.15)
                    color: "transparent"

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: 3
                        color: colorsPage.isRgbHex(cfg_fontColor) ? cfg_fontColor : Kirigami.Theme.textColor
                    }
                }
            }

            Platform.ColorDialog {
                id: fontColorDialog
                title: i18n("Choose Font Color")
                parentWindow: colorsPage.Window.window
                onAccepted: {
                    const hex = colorsPage.colorToRgbHex(color)
                    if (!hex) {
                        return
                    }

                    if (hex !== fontColorField.text) {
                        fontColorField.text = hex
                    }
                    cfg_fontColor = hex
                }
            }

            TextField {
                id: fontColorField
                placeholderText: "#ffffff"
                text: cfg_fontColor
                maximumLength: 7
                Layout.preferredWidth: 100
                onTextChanged: {
                    if (/^#[0-9A-Fa-f]{6}$/.test(text))
                        cfg_fontColor = text
                }
            }

            Button {
                text: i18n("Reset")
                icon.name: "edit-undo"
                onClicked: { fontColorField.text = ""; cfg_fontColor = "" }
            }
        }

        // === Section: Label Color ===

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Label Color")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Color:")
            enabled: cfg_useCustomColors
            spacing: Kirigami.Units.smallSpacing

            Button {
                id: labelColorButton
                text: ""
                padding: 0
                implicitWidth: Kirigami.Units.gridUnit * 2
                implicitHeight: Kirigami.Units.gridUnit * 1.5
                onClicked: colorsPage.openColorDialog(labelColorDialog, cfg_labelColor, Kirigami.Theme.textColor)

                background: Rectangle {
                    radius: 4
                    border.width: 1
                    border.color: labelColorButton.visualFocus ? Kirigami.Theme.highlightColor : Qt.rgba(1, 1, 1, 0.15)
                    color: "transparent"

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: 3
                        color: colorsPage.isRgbHex(cfg_labelColor) ? cfg_labelColor : Kirigami.Theme.textColor
                    }
                }
            }

            Platform.ColorDialog {
                id: labelColorDialog
                title: i18n("Choose Label Color")
                parentWindow: colorsPage.Window.window
                onAccepted: {
                    const hex = colorsPage.colorToRgbHex(color)
                    if (!hex) { return }
                    if (hex !== labelColorField.text) { labelColorField.text = hex }
                    cfg_labelColor = hex
                }
            }

            TextField {
                id: labelColorField
                placeholderText: i18n("Empty = base text color")
                text: cfg_labelColor
                maximumLength: 7
                Layout.preferredWidth: 100
                onTextChanged: {
                    if (/^#[0-9A-Fa-f]{6}$/.test(text))
                        cfg_labelColor = text
                }
            }

            Button {
                text: i18n("Reset")
                icon.name: "edit-undo"
                onClicked: { labelColorField.text = ""; cfg_labelColor = "" }
            }
        }

        // === Section: Icon Color ===

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Icon Color")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Color:")
            enabled: cfg_useCustomColors
            spacing: Kirigami.Units.smallSpacing

            Button {
                id: iconColorButton
                text: ""
                padding: 0
                implicitWidth: Kirigami.Units.gridUnit * 2
                implicitHeight: Kirigami.Units.gridUnit * 1.5
                onClicked: colorsPage.openColorDialog(iconColorDialog, cfg_iconColor, Kirigami.Theme.textColor)

                background: Rectangle {
                    radius: 4
                    border.width: 1
                    border.color: iconColorButton.visualFocus ? Kirigami.Theme.highlightColor : Qt.rgba(1, 1, 1, 0.15)
                    color: "transparent"

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: 3
                        color: colorsPage.isRgbHex(cfg_iconColor) ? cfg_iconColor : Kirigami.Theme.textColor
                    }
                }
            }

            Platform.ColorDialog {
                id: iconColorDialog
                title: i18n("Choose Icon Color")
                parentWindow: colorsPage.Window.window
                onAccepted: {
                    const hex = colorsPage.colorToRgbHex(color)
                    if (!hex) { return }
                    if (hex !== iconColorField.text) { iconColorField.text = hex }
                    cfg_iconColor = hex
                }
            }

            TextField {
                id: iconColorField
                placeholderText: i18n("Empty = base text color")
                text: cfg_iconColor
                maximumLength: 7
                Layout.preferredWidth: 100
                onTextChanged: {
                    if (/^#[0-9A-Fa-f]{6}$/.test(text))
                        cfg_iconColor = text
                }
            }

            Button {
                text: i18n("Reset")
                icon.name: "edit-undo"
                onClicked: { iconColorField.text = ""; cfg_iconColor = "" }
            }
        }

        // === Section: Threshold Colors ===

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Threshold Colors")
        }

        CheckBox {
            id: enableThresholdCheck
            Kirigami.FormData.label: i18n("Enable threshold coloring:")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Warning color:")
            enabled: cfg_enableThresholdColors
            spacing: Kirigami.Units.smallSpacing


            Button {
                id: warningColorButton
                text: ""
                padding: 0
                implicitWidth: Kirigami.Units.gridUnit * 2
                implicitHeight: Kirigami.Units.gridUnit * 1.5
                onClicked: colorsPage.openColorDialog(warningColorDialog, cfg_warningColor, colorsPage.defaultWarningColor)

                background: Rectangle {
                    radius: 4
                    border.width: 1
                    border.color: warningColorButton.visualFocus ? Kirigami.Theme.highlightColor : Qt.rgba(1, 1, 1, 0.15)
                    color: "transparent"

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: 3
                        color: colorsPage.isRgbHex(cfg_warningColor) ? cfg_warningColor : colorsPage.defaultWarningColor
                    }
                }
            }

            Platform.ColorDialog {
                id: warningColorDialog
                title: i18n("Choose Warning Color")
                parentWindow: colorsPage.Window.window
                onAccepted: {
                    const hex = colorsPage.colorToRgbHex(color)
                    if (!hex) {
                        return
                    }

                    if (hex !== warningColorField.text) {
                        warningColorField.text = hex
                    }
                    cfg_warningColor = hex
                }
            }

            TextField {
                id: warningColorField
                text: cfg_warningColor
                maximumLength: 7
                Layout.preferredWidth: 100
                onTextChanged: {
                    if (/^#[0-9A-Fa-f]{6}$/.test(text))
                        cfg_warningColor = text
                }
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Critical color:")
            enabled: cfg_enableThresholdColors
            spacing: Kirigami.Units.smallSpacing


            Button {
                id: criticalColorButton
                text: ""
                padding: 0
                implicitWidth: Kirigami.Units.gridUnit * 2
                implicitHeight: Kirigami.Units.gridUnit * 1.5
                onClicked: colorsPage.openColorDialog(criticalColorDialog, cfg_criticalColor, colorsPage.defaultCriticalColor)

                background: Rectangle {
                    radius: 4
                    border.width: 1
                    border.color: criticalColorButton.visualFocus ? Kirigami.Theme.highlightColor : Qt.rgba(1, 1, 1, 0.15)
                    color: "transparent"

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: 3
                        color: colorsPage.isRgbHex(cfg_criticalColor) ? cfg_criticalColor : colorsPage.defaultCriticalColor
                    }
                }
            }

            Platform.ColorDialog {
                id: criticalColorDialog
                title: i18n("Choose Critical Color")
                parentWindow: colorsPage.Window.window
                onAccepted: {
                    const hex = colorsPage.colorToRgbHex(color)
                    if (!hex) {
                        return
                    }

                    if (hex !== criticalColorField.text) {
                        criticalColorField.text = hex
                    }
                    cfg_criticalColor = hex
                }
            }

            TextField {
                id: criticalColorField
                text: cfg_criticalColor
                maximumLength: 7
                Layout.preferredWidth: 100
                onTextChanged: {
                    if (/^#[0-9A-Fa-f]{6}$/.test(text))
                        cfg_criticalColor = text
                }
            }
        }

        // === Section: Thresholds Grid ===

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Thresholds")
            visible: cfg_enableThresholdColors
        }

        GridLayout {
            visible: cfg_enableThresholdColors
            columns: 4
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.smallSpacing
            Layout.fillWidth: true

            // --- Header ---
            Label { text: "" }
            Label { text: i18n("Warning"); font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
            Label { text: i18n("Critical"); font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
            Label { text: "" }

            // --- CPU Usage ---
            Label { text: i18n("CPU Usage") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: cpuWarnSlider; from: 10; to: 100; stepSize: 5; value: 70; Layout.fillWidth: true }
                Label { text: Math.round(cpuWarnSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: cpuCritSlider; from: 10; to: 100; stepSize: 5; value: 90; Layout.fillWidth: true }
                Label { text: Math.round(cpuCritSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: cpuWarnSlider.value >= cpuCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- CPU Temperature ---
            Label { text: i18n("CPU Temp") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: tempWarnSlider; from: 30; to: 110; stepSize: 5; value: 60; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(tempWarnSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: tempCritSlider; from: 30; to: 110; stepSize: 5; value: 85; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(tempCritSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: tempWarnSlider.value >= tempCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- System Temperature ---
            Label { text: i18n("System Temp") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: systemWarnSlider; from: 30; to: 110; stepSize: 5; value: 60; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(systemWarnSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: systemCritSlider; from: 30; to: 110; stepSize: 5; value: 85; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(systemCritSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: systemWarnSlider.value >= systemCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- Coolant Temperature ---
            Label { text: i18n("Coolant Temp") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: coolantTempWarnSlider; from: 20; to: 70; stepSize: 5; value: 40; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(coolantTempWarnSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: coolantTempCritSlider; from: 20; to: 70; stepSize: 5; value: 50; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(coolantTempCritSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: coolantTempWarnSlider.value >= coolantTempCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- RAM Usage ---
            Label { text: i18n("RAM Usage") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: ramWarnSlider; from: 10; to: 100; stepSize: 5; value: 70; Layout.fillWidth: true }
                Label { text: Math.round(ramWarnSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: ramCritSlider; from: 10; to: 100; stepSize: 5; value: 90; Layout.fillWidth: true }
                Label { text: Math.round(ramCritSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: ramWarnSlider.value >= ramCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- Swap Usage ---
            Label { text: i18n("Swap Usage") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: swapWarnSlider; from: 10; to: 100; stepSize: 5; value: 70; Layout.fillWidth: true }
                Label { text: Math.round(swapWarnSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: swapCritSlider; from: 10; to: 100; stepSize: 5; value: 90; Layout.fillWidth: true }
                Label { text: Math.round(swapCritSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: swapWarnSlider.value >= swapCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- RAM Temperature ---
            Label { text: i18n("RAM Temp") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: ramTempWarnSlider; from: 30; to: 110; stepSize: 5; value: 60; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(ramTempWarnSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: ramTempCritSlider; from: 30; to: 110; stepSize: 5; value: 85; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(ramTempCritSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: ramTempWarnSlider.value >= ramTempCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- GPU Usage ---
            Label { text: i18n("GPU Usage") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: gpuWarnSlider; from: 10; to: 100; stepSize: 5; value: 70; Layout.fillWidth: true }
                Label { text: Math.round(gpuWarnSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: gpuCritSlider; from: 10; to: 100; stepSize: 5; value: 90; Layout.fillWidth: true }
                Label { text: Math.round(gpuCritSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: gpuWarnSlider.value >= gpuCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- GPU Temperature ---
            Label { text: i18n("GPU Temp") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: gpuTempWarnSlider; from: 30; to: 110; stepSize: 5; value: 60; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(gpuTempWarnSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: gpuTempCritSlider; from: 30; to: 110; stepSize: 5; value: 85; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(gpuTempCritSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: gpuTempWarnSlider.value >= gpuTempCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- GPU VRAM ---
            Label { text: i18n("GPU VRAM") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: gpuVramWarnSlider; from: 10; to: 100; stepSize: 5; value: 70; Layout.fillWidth: true }
                Label { text: Math.round(gpuVramWarnSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: gpuVramCritSlider; from: 10; to: 100; stepSize: 5; value: 90; Layout.fillWidth: true }
                Label { text: Math.round(gpuVramCritSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: gpuVramWarnSlider.value >= gpuVramCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- Battery (inverted) ---
            Label { text: i18n("Battery ↓") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: batWarnSlider; from: 5; to: 60; stepSize: 5; value: 30; Layout.fillWidth: true }
                Label { text: Math.round(batWarnSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: batCritSlider; from: 5; to: 60; stepSize: 5; value: 15; Layout.fillWidth: true }
                Label { text: Math.round(batCritSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: batWarnSlider.value <= batCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- Disk Usage ---
            Label { text: i18n("Disk Usage") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: diskWarnSlider; from: 10; to: 100; stepSize: 5; value: 80; Layout.fillWidth: true }
                Label { text: Math.round(diskWarnSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: diskCritSlider; from: 10; to: 100; stepSize: 5; value: 90; Layout.fillWidth: true }
                Label { text: Math.round(diskCritSlider.value) + "%"; Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: diskWarnSlider.value >= diskCritSlider.value ? cfg_criticalColor : "transparent" }

            // --- Disk Temperature ---
            Label { text: i18n("Disk Temp") }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: diskTempWarnSlider; from: 30; to: 80; stepSize: 5; value: 45; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(diskTempWarnSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            RowLayout {
                Layout.fillWidth: true
                Slider { id: diskTempCritSlider; from: 30; to: 80; stepSize: 5; value: 60; Layout.fillWidth: true }
                Label { text: Utils.formatTemp(diskTempCritSlider.value, cfg_tempUnit); Layout.preferredWidth: 40 }
            }
            Rectangle { Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 5; color: diskTempWarnSlider.value >= diskTempCritSlider.value ? cfg_criticalColor : "transparent" }
        }

        Label {
            visible: cfg_enableThresholdColors
            text: i18n("Battery uses inverted thresholds — warning/critical trigger below the set values.\nA red dot means warning ≥ critical (invalid config).")
            opacity: 0.6
            font.italic: true
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        // --- Reset ---

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        Button {
            icon.name: "edit-undo"
            text: i18n("Reset all to defaults")
            onClicked: {
                useCustomColorsCheck.checked = false
                fontColorField.text = ""
                cfg_fontColor = ""
                labelColorField.text = ""
                cfg_labelColor = ""
                iconColorField.text = ""
                cfg_iconColor = ""
                enableThresholdCheck.checked = false
                warningColorField.text = colorsPage.defaultWarningColor
                cfg_warningColor = colorsPage.defaultWarningColor
                criticalColorField.text = colorsPage.defaultCriticalColor
                cfg_criticalColor = colorsPage.defaultCriticalColor
                cpuWarnSlider.value = 70;  cpuCritSlider.value = 90
                tempWarnSlider.value = 60; tempCritSlider.value = 85
                systemWarnSlider.value = 60; systemCritSlider.value = 85
                coolantTempWarnSlider.value = 40; coolantTempCritSlider.value = 50
                ramWarnSlider.value = 70;  ramCritSlider.value = 90
                swapWarnSlider.value = 70; swapCritSlider.value = 90
                ramTempWarnSlider.value = 60; ramTempCritSlider.value = 85
                gpuWarnSlider.value = 70;  gpuCritSlider.value = 90
                gpuVramWarnSlider.value = 70; gpuVramCritSlider.value = 90
                gpuTempWarnSlider.value = 60; gpuTempCritSlider.value = 85
                batWarnSlider.value = 30;  batCritSlider.value = 15
                diskWarnSlider.value = 80; diskCritSlider.value = 90
                diskTempWarnSlider.value = 45; diskTempCritSlider.value = 60
            }
        }
    }
}
