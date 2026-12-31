import QtQuick
import QtQuick.Layouts
import "../.."
import ".."
import "../../services"

// Light sliders: screen in two phases (software gamma, then panel),
// keyboard on its own. Hosted by the flyout and, inline, by the
// control centre.
ColumnLayout {
    id: root
    spacing: Theme.px(10)

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.px(8)

        NIcon {
            text: Brightness.extraDim
                ? "󰖔"
                : (Brightness.value > 0.5 ? "󰃠" : "󰃞")
            size: Theme.z.iconM
        }

        NText {
            Layout.fillWidth: true
            text: "Light"
            font.pixelSize: Theme.f.big
            font.weight: Font.Medium
        }
    }

    NLabel { text: "Backlight" }

    LevelRow {
        Layout.fillWidth: true
        icon: Brightness.extraDim ? "󰖔" : (Brightness.value > 0.5 ? "󰃠" : "󰃞")
        // The panel backlight is its own 0..100 scale. Night Light is a
        // separate row below: folding gamma into this slider made the
        // bar stop at 30% while the dimmer was active, which read as
        // "the screen is locked at full brightness".
        value: Brightness.value
        onMoved: (v) => Brightness.set(v)
    }

    NLabel {
        text: "Night Light"
        visible: NightLight.available
    }

    LevelRow {
        Layout.fillWidth: true
        visible: NightLight.available
        icon: "󰖔"
        // 25..100 gamma, shown as 0..100 so the slider stays on the
        // same scale as the backlight instead of stopping at 30%.
        value: NightLight.gammaNorm
        onMoved: (v) => NightLight.setGamma(25 + v * 75)
    }

    NLabel {
        text: "Keyboard"
        visible: Brightness.kbdAvailable
    }

    LevelRow {
        Layout.fillWidth: true
        visible: Brightness.kbdAvailable
        icon: Brightness.kbdValue > 0 ? "󰌌" : "󰌐"
        value: Brightness.kbdValue
        onMoved: (v) => Brightness.setKbd(v)
    }
}
