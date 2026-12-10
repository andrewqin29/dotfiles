import QtQuick
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.weather"

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  function refresh() {
    if (panelLoader.item && panelLoader.item.refresh) panelLoader.item.refresh()
  }

  function togglePanel() {
    if (panelLoader.item && panelLoader.item.toggle) panelLoader.item.toggle()
  }

  // Shape contract for shell.summon/hide/toggle routing (Bar.findPanelWidget
  // requires open/close/opened on the bar-widget root). Open maps to the
  // panel's hotkey path so summoning suppresses the center hover reveal,
  // matching what the old per-plugin IpcHandler did.
  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false

  function open() {
    if (panelLoader.item && panelLoader.item.openFromHotkey) panelLoader.item.openFromHotkey()
  }

  function close() {
    if (panelLoader.item && panelLoader.item.close) panelLoader.item.close()
  }

  // Forwarded so this widget can stand in for the panel as the bar's popout
  // identity: Bar.requestPopout prefers closeForPopoutSwitch over close, and
  // KeyboardPanel reads popoutSwitchClosing back off its owner.
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  visible: panelLoader.item && panelLoader.item.label !== ""
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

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

  // Changed from Omarchy's widget: the bar shows the current temperature as
  // text, like the clock, instead of the weather icon. The icon still shows
  // until the first reading arrives, and on a vertical bar, where text doesn't fit.
  readonly property string temperature: panelLoader.item && panelLoader.item.reportTempNum
    ? panelLoader.item.reportTempNum + "°" : ""
  // An icon by temperature, not by sky: sunny from 72°F, sun behind a cloud
  // from 66°F to 71°F, cloudy at 65°F and below. Weather Icons glyphs, the same
  // set Omarchy's weather icons come from.
  readonly property real fahrenheit: panelLoader.item && panelLoader.item.current
    ? parseFloat(String(panelLoader.item.current.temp_F)) : NaN
  readonly property string temperatureIcon: isNaN(fahrenheit) ? ""
    : fahrenheit >= 72 ? ""
    : fahrenheit >= 66 ? ""
    : ""
  readonly property bool showTemperature: !root.vertical && temperature !== ""
  // The panel opens from whichever button is showing.
  readonly property Item button: showTemperature ? temperatureButton : iconButton
  onButtonChanged: injectPanel()

  function handlePress(b) {
    if (!root.bar) return
    if (b === Qt.RightButton) root.bar.run("omarchy-notification-send \"$(omarchy-weather-status)\"")
    else if (b === Qt.MiddleButton) root.refresh()
    else root.togglePanel()
  }

  BarIconButton {
    id: iconButton
    visible: !root.showTemperature
    anchors.fill: parent
    bar: root.bar
    text: panelLoader.item ? panelLoader.item.label : ""
    slotSize: Style.bar.statusSlot
    // Tooltip suppressed because the panel is the detail view.
    tooltipText: ""
    onPressed: function(b) { root.handlePress(b) }
  }

  // The icon and the temperature are drawn separately: the button's own label
  // uses native text rendering, which leaves icon-font glyphs blank, while
  // OpticalGlyph (what Omarchy's bar icons use) draws them.
  WidgetButton {
    id: temperatureButton
    visible: root.showTemperature
    anchors.fill: parent
    bar: root.bar
    text: ""
    labelVisible: false
    hasVisualContent: root.temperature !== ""
    // The clock's side margin, so the two read as one row of text.
    fixedWidth: readout.implicitWidth + 8.75 * 2
    tooltipText: ""
    onPressed: function(b) { root.handlePress(b) }

    Row {
      id: readout
      anchors.centerIn: parent
      spacing: Style.space(4)
      scale: temperatureButton.pressScale

      OpticalGlyph {
        visible: root.temperatureIcon !== ""
        width: Style.bar.iconCanvas
        height: Style.bar.iconCanvas
        anchors.verticalCenter: parent.verticalCenter
        text: root.temperatureIcon
        fontFamily: temperatureButton.fontFamily
        fontSize: Style.bar.iconFont
        paintedSize: Style.bar.iconSize
        color: temperatureButton.foreground
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: root.temperature
        font.family: temperatureButton.fontFamily
        font.pixelSize: temperatureButton.fontSize
        color: temperatureButton.foreground
        renderType: Text.NativeRendering
      }
    }
  }
}
