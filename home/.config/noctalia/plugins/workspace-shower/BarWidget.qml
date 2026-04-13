import QtQuick
import Quickshell
import qs.Commons
import qs.Services.Compositor
import qs.Widgets

Item {
  id: root

  property var pluginApi: null
  property ShellScreen screen
  property string widgetId: ""
  property string section: ""
  property int sectionWidgetIndex: -1
  property int sectionWidgetsCount: 0

  readonly property string screenName: screen?.name ?? ""
  readonly property string barPosition: Settings.getBarPositionForScreen(screenName)
  readonly property bool isBarVertical: barPosition === "left" || barPosition === "right"
  readonly property real capsuleHeight: Style.getCapsuleHeightForScreen(screenName)
  readonly property real barFontSize: Style.getBarFontSizeForScreen(screenName)
  readonly property real outerPadding: Style.marginM
  readonly property real itemPadding: Style.marginS
  readonly property real itemSpacing: Style.marginS
  readonly property real underlineThickness: Math.max(2, Style.borderS)
  readonly property real underlineBottomMargin: 0
  readonly property real horizontalContentWidth: workspaceRow.implicitWidth + outerPadding * 2
  readonly property real verticalContentWidth: workspaceColumn.implicitWidth + outerPadding * 2
  readonly property real verticalContentHeight: workspaceColumn.implicitHeight + outerPadding * 2
  readonly property var activeHorizontalDelegate: {
    if (isBarVertical)
      return null;

    if (workspaceRepeaterHorizontal.count === 1)
      return workspaceRepeaterHorizontal.itemAt(0);

    for (let i = 0; i < workspaceRepeaterHorizontal.count; i++) {
      const item = workspaceRepeaterHorizontal.itemAt(i);
      if (item && item.focused)
        return item;
    }

    return null;
  }

  property ListModel localWorkspaces: ListModel {}
  property bool isDestroying: false

  implicitWidth: {
    if (localWorkspaces.count === 0)
      return capsuleHeight;

    return isBarVertical ? Math.max(capsuleHeight, verticalContentWidth) : Math.max(capsuleHeight, horizontalContentWidth);
  }

  implicitHeight: {
    if (localWorkspaces.count === 0)
      return capsuleHeight;

    return isBarVertical ? Math.max(capsuleHeight, verticalContentHeight) : capsuleHeight;
  }

  function scheduleRefresh() {
    if (!isDestroying)
      Qt.callLater(refreshWorkspaces);
  }

  function refreshWorkspaces() {
    const targetList = [];
    const normalizedScreenName = (screenName || "").toLowerCase();

    for (let i = 0; i < CompositorService.workspaces.count; i++) {
      const ws = CompositorService.workspaces.get(i);
      const workspaceOutput = (ws.output || "").toLowerCase();
      const matchesScreen = !normalizedScreenName || CompositorService.globalWorkspaces || workspaceOutput === normalizedScreenName;

      if (!matchesScreen)
        continue;

      targetList.push({
                        id: ws.id,
                        idx: ws.idx,
                        name: ws.name,
                        output: ws.output,
                        isFocused: ws.isFocused,
                        isActive: ws.isActive,
                        isUrgent: ws.isUrgent,
                        isOccupied: ws.isOccupied
                      });
    }

    targetList.sort((left, right) => left.idx - right.idx);

    let i = 0;
    while (i < localWorkspaces.count || i < targetList.length) {
      if (i < localWorkspaces.count && i < targetList.length) {
        if (localWorkspaces.get(i).id === targetList[i].id) {
          localWorkspaces.set(i, targetList[i]);
          i++;
        } else {
          localWorkspaces.remove(i);
        }
      } else if (i < localWorkspaces.count) {
        localWorkspaces.remove(i);
      } else {
        localWorkspaces.append(targetList[i]);
        i++;
      }
    }
  }

  Component.onCompleted: scheduleRefresh()

  Component.onDestruction: {
    isDestroying = true;
  }

  onScreenChanged: scheduleRefresh()
  onScreenNameChanged: scheduleRefresh()

  Connections {
    target: CompositorService

    function onWorkspacesChanged() {
      scheduleRefresh();
    }

    function onWindowListChanged() {
      scheduleRefresh();
    }

    function onActiveWindowChanged() {
      scheduleRefresh();
    }
  }

  Rectangle {
    id: capsule

    anchors.centerIn: parent
    width: root.implicitWidth
    height: root.implicitHeight
    radius: Style.radiusL
    color: Style.capsuleColor
    border.color: Style.capsuleBorderColor
    border.width: Style.capsuleBorderWidth
    visible: localWorkspaces.count > 0

    Row {
      id: workspaceRow

      anchors.centerIn: parent
      visible: !root.isBarVertical
      spacing: root.itemSpacing

      Repeater {
        id: workspaceRepeaterHorizontal

        model: root.localWorkspaces

        delegate: Item {
          id: workspaceDelegate

          required property var model

          readonly property var workspace: model
          readonly property bool focused: workspace.isActive === true || workspace.isFocused === true
          readonly property bool occupied: workspace.isOccupied === true
          readonly property real indicatorWidth: Math.max(label.implicitWidth + Style.marginXS, Style.marginL)
          readonly property real indicatorCenterX: label.x + label.width / 2

          implicitWidth: label.implicitWidth + root.itemPadding * 2
          implicitHeight: Math.max(label.implicitHeight + root.itemPadding * 2, root.capsuleHeight - Style.marginXS)

          NText {
            id: label

            anchors.centerIn: parent
            text: workspace.idx.toString()
            pointSize: root.barFontSize
            color: workspaceDelegate.focused ? Color.mOnSurface : Qt.alpha(Color.mOnSurface, workspaceDelegate.occupied ? 0.82 : 0.62)
            font.weight: workspaceDelegate.focused ? Font.Bold : Font.Medium
          }

          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: {
              CompositorService.switchToWorkspace(workspaceDelegate.workspace);
            }
          }
        }
      }
    }

    Column {
      id: workspaceColumn

      anchors.centerIn: parent
      visible: root.isBarVertical
      spacing: root.itemSpacing

      Repeater {
        model: root.localWorkspaces

        delegate: Item {
          id: workspaceDelegateVertical

          required property var model

          readonly property var workspace: model
          readonly property bool focused: workspace.isActive === true || workspace.isFocused === true
          readonly property bool occupied: workspace.isOccupied === true

          implicitWidth: Math.max(label.implicitWidth + root.itemPadding * 2, root.capsuleHeight - Style.marginXS)
          implicitHeight: label.implicitHeight + root.itemPadding * 2

          NText {
            id: label

            anchors.centerIn: parent
            text: workspace.idx.toString()
            pointSize: root.barFontSize
            color: workspaceDelegateVertical.focused ? Color.mOnSurface : Qt.alpha(Color.mOnSurface, workspaceDelegateVertical.occupied ? 0.82 : 0.62)
            font.weight: workspaceDelegateVertical.focused ? Font.Bold : Font.Medium
          }

          Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: Style.margin2XS
            anchors.verticalCenter: parent.verticalCenter
            width: root.underlineThickness
            height: Math.max(label.implicitHeight + Style.marginXS, Style.marginL)
            radius: width / 2
            color: Color.mPrimary
            opacity: workspaceDelegateVertical.focused ? 1 : 0

            Behavior on opacity {
              NumberAnimation {
                duration: Style.animationFast
                easing.type: Easing.OutCubic
              }
            }
          }

          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: {
              CompositorService.switchToWorkspace(workspaceDelegateVertical.workspace);
            }
          }
        }
      }
    }
  }

  Rectangle {
    visible: !root.isBarVertical && root.activeHorizontalDelegate !== null
    x: Math.round(capsule.x + workspaceRow.x + root.activeHorizontalDelegate.x + root.activeHorizontalDelegate.indicatorCenterX - width / 2)
    anchors.bottom: root.bottom
    anchors.bottomMargin: root.underlineBottomMargin
    width: root.activeHorizontalDelegate ? root.activeHorizontalDelegate.indicatorWidth : 0
    height: root.underlineThickness
    radius: height / 2
    color: Color.mPrimary

    Behavior on x {
      NumberAnimation {
        duration: Style.animationFast
        easing.type: Easing.OutCubic
      }
    }

    Behavior on width {
      NumberAnimation {
        duration: Style.animationFast
        easing.type: Easing.OutCubic
      }
    }
  }
}
