import QtQuick
import qs.Commons
import qs.Modules.DesktopWidgets
import qs.Services.Media
import qs.Widgets

DraggableDesktopWidget {
  id: root

  property var pluginApi: null

  defaultX: 140
  defaultY: 180
  showBackground: false

  implicitWidth: Math.round(220 * widgetScale)
  implicitHeight: implicitWidth
  width: implicitWidth
  height: implicitHeight

  readonly property real frameRadius: Math.round(Style.radiusL * widgetScale)
  readonly property real frameBorderWidth: Math.max(1, Math.round(Style.borderS * widgetScale))
  readonly property bool hasPlayer: MediaService.currentPlayer !== null
  readonly property string artUrl: MediaService.trackArtUrl || ""

  Rectangle {
    anchors.fill: parent
    radius: root.frameRadius
    color: Qt.alpha(Color.mSurfaceVariant, 0.92)
    border.color: Color.mOutline
    border.width: root.frameBorderWidth
    clip: true

    NImageRounded {
      anchors.fill: parent
      radius: root.frameRadius
      imagePath: root.artUrl
      imageFillMode: Image.PreserveAspectCrop
      fallbackIcon: "disc"
      fallbackIconSize: Math.round((root.hasPlayer ? 42 : 34) * root.widgetScale)
      borderWidth: 0
    }

    Rectangle {
      anchors.fill: parent
      visible: root.artUrl === ""
      radius: root.frameRadius
      color: Qt.alpha(Color.mSurface, root.hasPlayer ? 0.22 : 0.34)
    }
  }
}
