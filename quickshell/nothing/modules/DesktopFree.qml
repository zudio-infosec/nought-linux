import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."
import "../components"
import "../components/widgets"
import "../services"

// Free placement for desktop widgets.
//
// The normal desktop is a tidy column. This is the mode you enter from
// the launcher's Arrange button (or right-click > Arrange free): the
// window goes full-screen, every widget can be dragged anywhere on a
// fine grid, and the right edge resizes it between one and two columns.
//
// Positions are cells, not pixels, so a layout arranged on a wide screen
// still lands sensibly on a narrower one. Heights come from
// WidgetRegistry, so changing a widget's content cannot move its
// neighbours. `locked` pins one tile against accidental dragging; it is
// saved with the layout and survives a reload.
PanelWindow {
    id: win
    required property var modelData

    screen: modelData
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "nothing-widgets-free"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    anchors { top: true; bottom: true; left: true; right: true }

    // Arrow keys move the selected tile by one cell, which is what the
    // arrow keys are for on a laptop without a middle mouse. A locked
    // tile is skipped: you cannot move a pinned tile. The selected tile
    // is drawn with a red border so it is obvious which one the arrows
    // will move, and it is remembered when you lock something else.
    property int selectedIndex: -1

    function selectNearest(col: int, row: int): void {
        const list = Config.widgets;
        if (!Array.isArray(list) || list.length === 0) {
            root.selectedIndex = -1;
            return;
        }
        let best = -1;
        let bestD = Number.MAX_VALUE;
        for (let i = 0; i < list.length; i++) {
            const w = list[i];
            if (!w || typeof w !== "object" || w.id === undefined)
                continue;
            if (w.locked === true)
                continue;
            const d = (w.col - col) * (w.col - col) + (w.row - row) * (w.row - row);
            if (d < bestD) {
                bestD = d;
                best = i;
            }
        }
        root.selectedIndex = best;
    }

    // Move the selected tile one cell. Swapping is intentional: a one-cell
    // shift can push into a neighbour, and the neighbour should step back
    // rather than the newcomer colliding with it.
    function nudgeSelected(dc: int, dr: int): void {
        const list = Config.widgets;
        if (!Array.isArray(list) || list.length === 0)
            return;
        const i = root.selectedIndex;
        if (i < 0 || i >= list.length)
            return;
        const w = list[i];
        if (!w || typeof w !== "object")
            return;
        if (w.locked === true)
            return;
        const span = Math.max(1, Math.min(2, w.w ?? 2));
        const col = Math.max(0, Math.min(win.cols - span, (w.col ?? 0) + dc));
        const row = Math.max(0, Math.min(win.rows - 1, (w.row ?? 0) + dr));
        Config.placeWidget(w.id, col, row, span);
        root.selectedIndex = i;
    }

    // Margins the grid keeps clear: the bar at the top, and enough of an
    // edge that a widget never sits flush against the screen border.
    readonly property real padX: Theme.px(48)
    readonly property real padTop: Theme.px(62)
    readonly property real padBottom: Theme.px(28)

    // The cell is a fixed size and the column count follows from it, not
    // the reverse. 148 is half the 296 the widget column used to be, so a
    // stock two-cell widget is exactly as wide as it always was.
    readonly property real cellW: Theme.px(148)
    // Rows are deliberately much finer than a widget is tall. At 60 the
    // step was bigger than the gap between two tiles, so a widget could
    // only ever land overlapping its neighbour or a long way below it.
    readonly property real cellH: Theme.px(20)

    readonly property real gridW: Math.max(0, width - win.padX * 2)
    readonly property real gridH: Math.max(0, height - win.padTop - win.padBottom)
    readonly property int cols: Math.max(1, Math.floor(win.gridW / win.cellW))
    readonly property int rows: Math.max(1, Math.floor(win.gridH / win.cellH))

    // Where a widget can actually land, given what is already there.
    // Snapping alone is not enough: rows are finer than a widget is tall,
    // so the row a drop lands on says nothing about whether the space is
    // free. This pushes the dropped widget down until it clears everything
    // it overlaps, which is what "put it under the clock" has to mean.
    function settledRow(self: var, col: int, row: int, span: int): int {
        if (win.cellH <= 0)
            return row;
        const x = win.padX + col * win.cellW;
        const w = span * win.cellW - Theme.gap;
        let y = win.padTop + row * win.cellH;
        const h = self.height;

        // Bounded: a cycle of widgets pushing each other would otherwise
        // spin here forever.
        for (let pass = 0; pass < 40; pass++) {
            let hit = false;
            for (let i = 0; i < slots.count; i++) {
                const o = slots.itemAt(i);
                if (!o || o === self || o.height <= 0)
                    continue;
                if (x < o.x + o.width && o.x < x + w
                    && y < o.y + o.height && o.y < y + h) {
                    y = o.y + o.height + Theme.gap;
                    hit = true;
                }
            }
            if (!hit)
                break;
        }
        return Math.max(0, Math.min(win.rows - 1,
            Math.round((y - win.padTop) / win.cellH)));
    }

    Item {
        anchors.fill: parent
        focus: win.editing
        Keys.onEscapePressed: GlobalState.widgetsEditing = false
        Keys.onPressed: (event) => {
            // Arrows move a tile; 1/2 (page) and 3/4 jump further so the
            // keys stay useful on a big screen without mouse juggling.
            const step = (event.key === "Page_Up" || event.key === "Page_Down") ? 6 : 1;
            switch (event.key) {
            case "Left":  root.nudgeSelected(-step, 0); break;
            case "Right": root.nudgeSelected(step, 0);  break;
            case "Up":    root.nudgeSelected(0, -step); break;
            case "Down":  root.nudgeSelected(0, step);  break;
            default: return;
            }
            event.accepted = true;
        }
    }

    // Dim the wallpaper while arranging; the grid below is the only
    // thing that should read as interactive.
    Rectangle {
        anchors.fill: parent
        color: Theme.shade(0.45)
    }

    // A banner, at the top and on a card. At the bottom it landed
    // squarely behind the dock, and bare text on the wallpaper is only
    // legible until someone picks a pale one.
    NCard {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: win.padTop
        radius: Theme.r.pill
        implicitWidth: hint.implicitWidth + Theme.px(28)
        implicitHeight: Theme.px(32)

        NText {
            id: hint
            anchors.centerIn: parent
            text: "Drag to move · right edge resizes · lock pins the tile · click Done or Esc to exit"
            color: Theme.c.onDim
        }
    }

    // Leave arrangement without hunting for the cursor.
    CircleButton {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Theme.px(48)
        icon: "󰄬"
        size: Theme.px(28)
        onActivated: GlobalState.widgetsEditing = false
    }

    Repeater {
        id: slots
        model: Config.widgets

        Item {
            id: slot
            required property var modelData
            required property int index

            readonly property string wid: modelData?.id ?? ""
            // Width in cells, not pixels. One is a count, the other a size.
            readonly property int span: Math.max(1, Math.min(2,
                modelData?.w ?? 2))
            readonly property bool locked: modelData?.locked === true

            readonly property int cellCol: Math.max(0,
                Math.min(win.cols - slot.span, modelData?.col ?? 0))
            readonly property int cellRow: Math.max(0,
                Math.min(win.rows - 1, modelData?.row ?? 0))

            readonly property real homeX: win.padX + slot.cellCol * win.cellW
            readonly property real homeY: win.padTop + slot.cellRow * win.cellH

            width: slot.span * win.cellW - Theme.gap
            height: WidgetRegistry.height(slot.wid)
            visible: width > 0 && height > 0

            Component.onCompleted: {
                x = slot.homeX;
                y = slot.homeY;
            }
            onHomeXChanged: if (!grip.drag.active) x = slot.homeX
            onHomeYChanged: if (!grip.drag.active) y = slot.homeY

            Behavior on x {
                enabled: !grip.drag.active
                NumberAnimation { duration: Theme.med; easing.type: Theme.ease }
            }
            Behavior on y {
                enabled: !grip.drag.active
                NumberAnimation { duration: Theme.med; easing.type: Theme.ease }
            }
            Behavior on width {
                NumberAnimation { duration: Theme.med; easing.type: Theme.ease }
            }
            Behavior on height {
                NumberAnimation { duration: Theme.med; easing.type: Theme.ease }
            }

            WidgetView {
                width: parent.width
                height: parent.height
                widget: slot.wid
            }

            // Arrange-mode frame. A locked tile keeps a faint border so
            // the pin is visible before you click it.
            Rectangle {
                anchors.fill: parent
                anchors.margins: -Theme.px(4)
                radius: Theme.r.card
                color: "transparent"
                border.width: win.editing ? 1 : 0
                border.color: slot.locked ? Theme.c.onFaint
                            : grip.drag.active ? Theme.c.red : Theme.c.onDim
                visible: win.editing
            }

            // Selecting on a plain click gives the arrows something to move,
            // and the pin button stays a click-to-pin without moving the
            // tile. A lock icon has its own MouseArea above this one, so
            // clicking it never selects or drags.
            MouseArea {
                id: grip
                anchors.fill: parent
                enabled: win.editing
                visible: win.editing

                onClicked: (mouse) => {
                    if (mouse.button !== Qt.LeftButton) return;
                    root.selectedIndex = slot.index;
                }

                cursorShape: grip.drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                drag.target: slot
                drag.threshold: Theme.px(4)
                drag.minimumX: win.padX
                drag.minimumY: win.padTop
                drag.maximumX: Math.max(win.padX,
                    win.padX + win.gridW - slot.width)
                drag.maximumY: Math.max(win.padTop,
                    win.padTop + win.gridH - slot.height)

                onReleased: {
                    if (win.cellW <= 0 || win.cellH <= 0)
                        return;
                    const col = Math.max(0, Math.min(
                        win.cols - slot.span,
                        Math.round((slot.x - win.padX) / win.cellW)));
                    const raw = Math.max(0, Math.min(
                        win.rows - 1,
                        Math.round((slot.y - win.padTop) / win.cellH)));
                    const row = win.settledRow(slot, col, raw, slot.span);
                    Config.placeWidget(slot.wid, col, row, slot.span);
                    slot.x = win.padX + col * win.cellW;
                    slot.y = win.padTop + row * win.cellH;
                }
            }

            // Right-edge handle: width only, one or two cells. Height is
            // the widget's own business and stays that way.
            Rectangle {
                id: handle
                visible: win.editing
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(5)
                height: Theme.px(34)
                radius: width / 2
                color: sizer.drag.active ? Theme.c.red : Theme.c.onDim

                MouseArea {
                    id: sizer
                    anchors.fill: parent
                    anchors.margins: -Theme.px(8)
                    enabled: win.editing && !slot.locked
                    cursorShape: Qt.SizeHorCursor
                    // The pointer is mapped into the slot, so its x IS the
                    // width being asked for. QML's MouseEvent carries only
                    // x and y, both local to this handle.
                    onPositionChanged: (m) => {
                        if (!pressed || win.cellW <= 0)
                            return;
                        const want = sizer.mapToItem(slot, m.x, 0).x;
                        const w = Math.max(1, Math.min(2,
                            Math.min(win.cols - slot.cellCol,
                                     Math.round(want / win.cellW))));
                        if (w !== slot.span)
                            Config.placeWidget(slot.wid, slot.cellCol,
                                               slot.cellRow, w);
                    }
                }
            }

            // Pin/unpin. A locked tile cannot be dragged or resized; it
            // still can be removed from the launcher, which is the
            // deliberate way to take it off the desktop.
            CircleButton {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Theme.px(6)
                icon: slot.locked ? "󰐮" : "󰐕"
                size: Theme.px(20)
                z: 6
                onActivated: Config.setWidgetLocked(slot.wid, !slot.locked)
            }
        }
    }
}