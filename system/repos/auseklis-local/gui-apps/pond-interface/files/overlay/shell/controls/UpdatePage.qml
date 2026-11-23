import QtQuick
import "." as Controls
import ".." as Shell
import "../updates" as Updates
Page {
  id: root
  property var service: Controls.State
  property var updates: Updates.State
  title: "Available updates"; kind: "updates"
  Label {
    text: root.updates.status === "updating" ? (root.updates.message || "Updating system…")
        : root.updates.status === "restart" ? "Restart needed to finish the update."
        : root.updates.unresolved ? "An update needs attention. Review it to continue."
        : root.updates.checking ? "Checking for system updates…"
        : root.updates.lastChecked ? "Checked " + root.updates.lastChecked : "No completed system check yet."
  }
  Label { visible: !!text; text: root.updates.error; color: "#FFB78A"; opacity: 1 }
  Text {
    text: "SYSTEM · " + root.updates.inputs.length; color: "white"
    font.family: Shell.Theme.fontFamily; font.pixelSize: 11; font.letterSpacing: 1; opacity: 0.6
  }
  Repeater {
    model: root.updates.inputs
    delegate: Shell.DetailLine {
      required property var modelData
      width: parent.width; label: modelData.input; value: modelData.version
    }
  }
  Label { visible: root.updates.inputs.length === 0; text: root.updates.unresolved ? "Changes already downloaded; activation is pending." : "No package updates listed." }
  Shell.ActionButton {
    width: parent.width; text: root.updates.launching ? "Opening Ghostty…" : root.updates.unresolved ? "Resume system update" : "Update all"
    interactive: root.interactive && root.updates.status !== "updating" && !root.updates.launching
    onClicked: { root.stackController.closeAll(); root.updates.start("all"); }
  }
  Label { text: "Opens a terminal to review, build and confirm before applying." }
  Shell.ActionButton {
    width: parent.width
    text: root.updates.checking ? "Checking…" : "Check for updates"
    interactive: root.interactive && !root.updates.checking && root.updates.status !== "updating" && !root.updates.launching
    onClicked: { root.updates.refresh(); }
  }
}
