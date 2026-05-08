/*
 * Snowfall — configuration page.
 *
 * Plasma binds property aliases named cfg_<EntryName> to the matching
 * KConfig entry from main.xml; the framework saves them when the page
 * is applied. SpinBox is integer-only, so double-valued entries
 * (FallSpeed, WindSpeed) are bridged through proxy Items scaled by 10.
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kquickcontrols as KQuickControls
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root
    twinFormLayouts: parentLayout

    // --- KConfig bindings -------------------------------------------------
    property alias cfg_FlakeCount:      flakeSlider.value
    property alias cfg_MaxFps:          fpsSpin.value
    property alias cfg_BackgroundMode:  bgModeCombo.currentIndex
    property alias cfg_BackgroundImage: bgImageField.text
    property alias cfg_FallSpeed:       fallProxy.value
    property alias cfg_WindSpeed:       windProxy.value
    property alias cfg_SnowColor:       snowColorButton.color
    property alias cfg_BackgroundColor: bgColorButton.color

    // Hidden proxies so SpinBoxes (int-only) can drive double KConfig entries.
    Item { id: fallProxy; property real value: 1.0 }
    Item { id: windProxy; property real value: 0.3 }

    // --- Snowfall ---------------------------------------------------------
    RowLayout {
        Kirigami.FormData.label: i18n("Flake count:")
        Slider {
            id: flakeSlider
            from: 10; to: 500; stepSize: 1
            Layout.fillWidth: true
        }
        Label {
            text: flakeSlider.value
            Layout.minimumWidth: Kirigami.Units.gridUnit * 2
            horizontalAlignment: Text.AlignRight
        }
    }

    SpinBox {
        id: fallSpin
        Kirigami.FormData.label: i18n("Fall speed:")
        from: 1; to: 50; stepSize: 1
        value: Math.round(fallProxy.value * 10)
        onValueModified: fallProxy.value = value / 10.0
        textFromValue: (v) => (v / 10.0).toFixed(1)
        valueFromText: (t) => Math.round(parseFloat(t) * 10)
    }

    SpinBox {
        id: windSpin
        Kirigami.FormData.label: i18n("Wind drift:")
        from: -30; to: 30; stepSize: 1
        value: Math.round(windProxy.value * 10)
        onValueModified: windProxy.value = value / 10.0
        textFromValue: (v) => (v / 10.0).toFixed(1)
        valueFromText: (t) => Math.round(parseFloat(t) * 10)
    }

    SpinBox {
        id: fpsSpin
        Kirigami.FormData.label: i18n("Max FPS:")
        from: 15; to: 120; stepSize: 5
    }

    KQuickControls.ColorButton {
        id: snowColorButton
        Kirigami.FormData.label: i18n("Snow color:")
    }

    Item { Kirigami.FormData.isSection: true }

    // --- Background -------------------------------------------------------
    ComboBox {
        id: bgModeCombo
        Kirigami.FormData.label: i18n("Background:")
        model: [i18n("Solid color"), i18n("Image")]
    }

    KQuickControls.ColorButton {
        id: bgColorButton
        Kirigami.FormData.label: i18n("Background color:")
        visible: bgModeCombo.currentIndex === 0
    }

    RowLayout {
        Kirigami.FormData.label: i18n("Background image:")
        visible: bgModeCombo.currentIndex === 1
        TextField {
            id: bgImageField
            Layout.fillWidth: true
            placeholderText: i18n("/path/to/image.jpg")
        }
        Button {
            text: i18n("Browse…")
            onClicked: fileDialog.open()
        }
        FileDialog {
            id: fileDialog
            title: i18n("Choose a background image")
            nameFilters: [i18n("Images (*.png *.jpg *.jpeg *.webp *.bmp)")]
            onAccepted: bgImageField.text = selectedFile
        }
    }
}
