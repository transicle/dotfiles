//@ pragma Env QS_NO_RELOAD_POPUP=1
import Quickshell
import Quickshell.Wayland
import QtQuick

// Desktop-style drag selection box. Sits above the wallpaper, below windows.
ShellRoot {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "dragbox"
            // Hyprland only keeps a drag on this layer if something has keyboard focus.
            // With no focused window, take focus on click so the drag isn't lost over waybar.
            WlrLayershell.keyboardFocus: ToplevelManager.activeToplevel ? WlrKeyboardFocus.None : WlrKeyboardFocus.OnDemand
            anchors { top: true; bottom: true; left: true; right: true }

            MouseArea {
                id: area
                anchors.fill: parent
                property real startX: 0
                property real startY: 0
                onPressed: mouse => {
                    startX = mouse.x;
                    startY = mouse.y;
                    box.x = mouse.x;
                    box.y = mouse.y;
                    box.width = 0;
                    box.height = 0;
                    box.opacity = 1;
                }
                onPositionChanged: mouse => {
                    const mx = Math.max(0, Math.min(width, mouse.x));
                    const my = Math.max(0, Math.min(height, mouse.y));
                    box.x = Math.min(startX, mx);
                    box.y = Math.min(startY, my);
                    box.width = Math.abs(mx - startX);
                    box.height = Math.abs(my - startY);
                }
                onReleased: box.opacity = 0
                onCanceled: box.opacity = 0
            }

            Rectangle {
                id: box
                opacity: 0
                visible: opacity > 0 && (width > 2 || height > 2)
                // Change these to restyle it (#AARRGGBB)
                color: "#403d9bff"
                border.color: "#cc6bb5ff"
                border.width: 1
                radius: 3
            }
        }
    }
}
