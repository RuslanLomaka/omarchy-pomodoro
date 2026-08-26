import QtQuick
import Quickshell.Io

Item {
  id: root
  property var bar
  property string moduleName
  property var settings

  property string phase: "work"
  property string phaseLabel: "Focus"
  property bool running: false
  property int completed: 0
  property string timeText: "25:00"

  readonly property color workColor: "#e5533f"
  readonly property color breakColor: "#3ba55c"
  readonly property color phaseColor: phase === "work" ? workColor : breakColor
  readonly property color fg: bar ? bar.foreground : "#ffffff"

  // Resolve the bundled backend script relative to this plugin's own
  // directory, so the plugin is fully self-contained — no separate install
  // step, no dependency on anything under the user's PATH.
  readonly property string bin: Qt.resolvedUrl("bin/pomodoro").toString().replace("file://", "")

  readonly property string helpText:
    "Pomodoro timer — all via SUPER+SHIFT+T\n" +
    "press once: start/pause\n" +
    "press twice quickly: reset\n" +
    "press three times quickly: skip phase"

  function refresh() {
    if (!statusProc.running) statusProc.running = true
  }

  Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refresh() }

  Process {
    id: statusProc
    command: ["bash", "-lc", root.bin + " status"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try {
          var data = JSON.parse(text.trim())
          root.phase = data.phase
          root.phaseLabel = data.label
          root.running = data.running
          root.completed = data.completed
          root.timeText = data.time
        } catch (e) {}
      }
    }
  }

  implicitWidth: label.implicitWidth + 12
  implicitHeight: bar ? bar.barSize : 26

  Text {
    id: label
    anchors.centerIn: parent
    text: root.timeText
    font.family: bar ? bar.fontFamily : "monospace"
    font.pixelSize: 12
    font.bold: root.running
    color: root.running ? root.phaseColor : root.fg
    opacity: root.running ? 1.0 : 0.6
    Behavior on opacity { NumberAnimation { duration: 150 } }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onEntered: if (root.bar) root.bar.showTooltip(root,
      root.phaseLabel + " · " + (root.running ? "running" : "paused") + " · completed: " + root.completed + "\n\n" + root.helpText)
    onExited: if (root.bar) root.bar.hideTooltip(root)
  }
}
