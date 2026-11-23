pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root
  property string status: ""
  property var inputs: []
  property string error: ""
  property string message: ""
  property string lastChecked: ""
  readonly property bool checking: check.running
  readonly property bool launching: false
  readonly property bool unresolved: false

  function refresh() { if (!update.running) check.running = true; }
  function start(target) {
    if (update.running) return;
    status = "updating";
    message = "Review the Portage transaction in Ghostty.";
    update.running = true;
  }
  function restore(review) {
    if (!review || !Array.isArray(review.inputs) || typeof review.checked !== "string") return;
    inputs = review.inputs;
    lastChecked = review.checked;
    if (!update.running) status = inputs.length ? "available" : "";
  }
  FileView {
    id: cached
    path: Quickshell.cachePath("gentoo-updates.json")
    atomicWrites: true
    printErrors: false
    onLoaded: {
      try { root.restore(JSON.parse(text())); } catch (error) {}
    }
  }
  Process {
    id: check
    command: ["emerge", "--color=n", "--pretend", "--update", "--deep", "--newuse", "@world"]
    stdout: StdioCollector { id: output }
    onExited: code => {
      if (code) {
        root.error = "Portage could not resolve @world. Review emerge -pvuDN @world.";
        return;
      }
      const packages = [];
      for (const line of output.text.split("\n")) {
        const match = /^\[(?:ebuild|binary)[^\]]*\]\s+(\S+)/.exec(line);
        if (!match) continue;
        const atom = /^(.*)-([0-9][^-]*(?:-r[0-9]+)?)$/.exec(match[1].split(":")[0]);
        if (atom) packages.push({input: atom[1], version: atom[2]});
      }
      const review = {inputs: packages, checked: new Date().toLocaleString(Qt.locale(), "MMM d hh:mm")};
      root.restore(review);
      root.error = "";
      cached.setText(JSON.stringify(review));
    }
  }
  Process {
    id: update
    command: ["ghostty", "--gtk-single-instance=false", "--title=Pond system update",
              "-e", "doas", "emerge", "--ask", "--verbose", "--update", "--deep", "--newuse", "@world"]
    onExited: code => {
      root.message = "";
      root.status = code ? "failed" : "";
      root.refresh();
    }
  }
}
