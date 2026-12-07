import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Bar-widget entry point. Displays the PatchMon health glyph in the bar and
// loads Panel.qml (the floating surface) through a Loader, forwarding the
// panel lifecycle that Quickshell/Omarchy expects for bar-widget plugins.
BarWidget {
  id: root
  moduleName: "io.github.tug-benson.patchmon"

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false
  readonly property color barForeground: bar ? bar.barForeground : Commons.Color.foreground

  function open() { if (panelLoader.item) panelLoader.item.open() }
  function close() { if (panelLoader.item) panelLoader.item.close() }
  function toggle() { if (panelLoader.item) panelLoader.item.toggle() }
  function closeForPopoutSwitch() { if (panelLoader.item) panelLoader.item.closeForPopoutSwitch() }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
    if ("vertical" in target) target.vertical = root.vertical
    if ("fixedEdge" in target) target.fixedEdge = root.fixedEdge
    if ("barSize" in target) target.barSize = root.barSize
    if ("underFullscreen" in target) target.underFullscreen = root.underFullscreen
  }

  implicitWidth: root.vertical ? Math.max(1, root.barSize) : button.implicitWidth
  implicitHeight: root.vertical ? button.implicitHeight : Math.max(1, root.barSize)

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()
  onVerticalChanged: Qt.callLater(root.injectPanel)
  onFixedEdgeChanged: Qt.callLater(root.injectPanel)
  onBarSizeChanged: Qt.callLater(root.injectPanel)
  onUnderFullscreenChanged: Qt.callLater(root.injectPanel)

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: panelLoader.item ? panelLoader.item.barIcon : "\uF233"
    foreground: panelLoader.item ? panelLoader.item.statusColor : root.barForeground
    slotSize: Style.bar.iconSlot
    tooltipText: panelLoader.item ? panelLoader.item.tooltipText : "PatchMon"
    onPressed: function (b) {
      if (!root.bar) return
      if (b === Qt.MiddleButton) { if (panelLoader.item) panelLoader.item.refresh() }
      else root.toggle()
    }
  }
}
