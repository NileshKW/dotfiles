import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.DesktopWidgets
import qs.Services.Location
import qs.Services.System
import qs.Widgets

DraggableDesktopWidget {
  id: root

  property var pluginApi: null

  defaultX: 400
  defaultY: 170
  showBackground: false

  implicitWidth: Math.round(312 * widgetScale)
  implicitHeight: Math.round(348 * widgetScale)
  width: implicitWidth
  height: implicitHeight

  readonly property var now: Time.now
  readonly property int todayDay: now.getDate()
  readonly property int todayMonth: now.getMonth()
  readonly property int todayYear: now.getFullYear()
  readonly property real frameRadius: Math.round(Style.radiusL * widgetScale)
  readonly property real frameBorderWidth: Math.max(1, Math.round(Style.borderS * widgetScale))
  readonly property real contentMargin: Math.round(Style.marginM * widgetScale)
  readonly property real cellSize: Math.round(34 * widgetScale)
  readonly property int firstDayOfWeek: Settings.data.location.firstDayOfWeek === -1 ? I18n.locale.firstDayOfWeek : Settings.data.location.firstDayOfWeek
  readonly property bool showEventDots: Settings.data.location.showCalendarEvents && CalendarService.available

  property int displayMonth: todayMonth
  property int displayYear: todayYear

  readonly property var weekdayLabels: {
    var labels = [];
    for (var i = 0; i < 7; i++) {
      var dayIndex = (root.firstDayOfWeek + i) % 7;
      var dayName = I18n.locale.dayName(dayIndex, Locale.ShortFormat);
      labels.push(dayName.substring(0, 2).toUpperCase());
    }
    return labels;
  }

  readonly property var daysModel: {
    var firstOfMonth = new Date(root.displayYear, root.displayMonth, 1);
    var lastOfMonth = new Date(root.displayYear, root.displayMonth + 1, 0);
    var firstOfMonthDayOfWeek = firstOfMonth.getDay();
    var lastOfMonthDayOfWeek = lastOfMonth.getDay();
    var daysBefore = (firstOfMonthDayOfWeek - root.firstDayOfWeek + 7) % 7;
    var daysAfter = (root.firstDayOfWeek - lastOfMonthDayOfWeek - 1 + 7) % 7;
    var days = [];
    var prevMonthLastDay = new Date(root.displayYear, root.displayMonth, 0).getDate();

    for (var prevOffset = daysBefore - 1; prevOffset >= 0; prevOffset--) {
      var prevDate = new Date(root.displayYear, root.displayMonth, -prevOffset);
      days.push({
                  "day": prevMonthLastDay - prevOffset,
                  "month": prevDate.getMonth(),
                  "year": prevDate.getFullYear(),
                  "currentMonth": false,
                  "today": false
                });
    }

    for (var day = 1; day <= lastOfMonth.getDate(); day++) {
      days.push({
                  "day": day,
                  "month": root.displayMonth,
                  "year": root.displayYear,
                  "currentMonth": true,
                  "today": day === root.todayDay && root.displayMonth === root.todayMonth && root.displayYear === root.todayYear
                });
    }

    for (var nextDay = 1; nextDay <= daysAfter; nextDay++) {
      var nextDate = new Date(root.displayYear, root.displayMonth + 1, nextDay);
      days.push({
                  "day": nextDay,
                  "month": nextDate.getMonth(),
                  "year": nextDate.getFullYear(),
                  "currentMonth": false,
                  "today": false
                });
    }

    return days;
  }

  function loadVisibleMonthEvents() {
    if (!CalendarService.available) {
      return;
    }

    var nowDate = new Date();
    var monthStart = new Date(root.displayYear, root.displayMonth, 1);
    var monthEnd = new Date(root.displayYear, root.displayMonth + 1, 0);
    var dayMs = 24 * 60 * 60 * 1000;
    var daysBehind = Math.max(0, Math.ceil((nowDate - monthStart) / dayMs));
    var daysAhead = Math.max(0, Math.ceil((monthEnd - nowDate) / dayMs));

    CalendarService.loadEvents(daysAhead + 30, daysBehind + 30);
  }

  function moveMonth(delta) {
    var date = new Date(root.displayYear, root.displayMonth + delta, 1);
    root.displayYear = date.getFullYear();
    root.displayMonth = date.getMonth();
    root.loadVisibleMonthEvents();
  }

  function resetMonth() {
    root.displayMonth = root.todayMonth;
    root.displayYear = root.todayYear;
    root.loadVisibleMonthEvents();
  }

  function eventsForDate(year, month, day) {
    if (!root.showEventDots) {
      return [];
    }

    var start = Math.floor(new Date(year, month, day).getTime() / 1000);
    var end = start + 86400;

    return CalendarService.events.filter(function (event) {
      return (event.start >= start && event.start < end) || (event.end > start && event.end <= end) || (event.start < start && event.end > end);
    });
  }

  Component.onCompleted: root.loadVisibleMonthEvents()
  onShowEventDotsChanged: if (showEventDots) root.loadVisibleMonthEvents()

  Rectangle {
    anchors.fill: parent
    radius: root.frameRadius
    color: Qt.alpha(Color.mSurfaceVariant, 0.92)
    border.color: Color.mOutline
    border.width: root.frameBorderWidth

    ColumnLayout {
      anchors.fill: parent
      anchors.margins: root.contentMargin
      spacing: Math.round(Style.marginS * root.widgetScale)

      Item {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.round(88 * root.widgetScale)
        clip: true

        Rectangle {
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          height: parent.height + root.frameRadius
          radius: root.frameRadius
          color: Color.mPrimary
        }

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: Math.round(Style.marginL * root.widgetScale)
          anchors.rightMargin: Math.round(Style.marginL * root.widgetScale)
          anchors.topMargin: Math.round(Style.marginM * root.widgetScale)
          anchors.bottomMargin: Math.round(Style.marginM * root.widgetScale)
          spacing: Math.round(Style.marginM * root.widgetScale)

          NText {
            text: root.todayDay
            color: Color.mOnPrimary
            pointSize: Math.round(Style.fontSizeXXXL * 1.35 * root.widgetScale)
            font.weight: Style.fontWeightBold
            Layout.alignment: Qt.AlignVCenter
          }

          ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            NText {
              text: I18n.locale.monthName(root.todayMonth, Locale.LongFormat).toUpperCase()
              color: Color.mOnPrimary
              pointSize: Math.round(Style.fontSizeL * root.widgetScale)
              font.weight: Style.fontWeightBold
              elide: Text.ElideRight
            }

            NText {
              text: I18n.locale.dayName(root.now.getDay(), Locale.LongFormat) + "  " + root.todayYear
              color: Qt.alpha(Color.mOnPrimary, 0.75)
              pointSize: Math.round(Style.fontSizeS * root.widgetScale)
              font.weight: Style.fontWeightMedium
              elide: Text.ElideRight
            }
          }
        }
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: Math.round(Style.marginXS * root.widgetScale)

        NText {
          text: I18n.locale.monthName(root.displayMonth, Locale.LongFormat).toUpperCase() + " " + root.displayYear
          color: Color.mOnSurface
          pointSize: Math.round(Style.fontSizeM * root.widgetScale)
          font.weight: Style.fontWeightBold
          Layout.fillWidth: true
          elide: Text.ElideRight
        }

        NIconButton {
          baseSize: Math.round(Style.baseWidgetSize * root.widgetScale)
          applyUiScale: false
          icon: "chevron-left"
          colorFg: Color.mPrimary
          onClicked: root.moveMonth(-1)
        }

        NIconButton {
          baseSize: Math.round(Style.baseWidgetSize * root.widgetScale)
          applyUiScale: false
          icon: "calendar"
          colorFg: Color.mPrimary
          onClicked: root.resetMonth()
        }

        NIconButton {
          baseSize: Math.round(Style.baseWidgetSize * root.widgetScale)
          applyUiScale: false
          icon: "chevron-right"
          colorFg: Color.mPrimary
          onClicked: root.moveMonth(1)
        }
      }

      GridLayout {
        Layout.fillWidth: true
        columns: 7
        columnSpacing: 0
        rowSpacing: 0

        Repeater {
          model: root.weekdayLabels

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(18 * root.widgetScale)

            NText {
              anchors.centerIn: parent
              text: modelData
              color: Color.mPrimary
              pointSize: Math.round(Style.fontSizeS * root.widgetScale)
              font.weight: Style.fontWeightBold
            }
          }
        }
      }

      GridLayout {
        Layout.fillWidth: true
        columns: 7
        columnSpacing: Math.round(Style.marginXXS * root.widgetScale)
        rowSpacing: Math.round(Style.marginXXS * root.widgetScale)

        Repeater {
          model: root.daysModel

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.cellSize

            readonly property var dayData: modelData
            readonly property var dayEvents: root.eventsForDate(dayData.year, dayData.month, dayData.day)

            Rectangle {
              width: root.cellSize
              height: root.cellSize
              anchors.centerIn: parent
              radius: Math.round(Style.radiusM * root.widgetScale)
              color: dayData.today ? Color.mSecondary : "transparent"

              NText {
                anchors.centerIn: parent
                text: dayData.day
                color: dayData.today ? Color.mOnSecondary : (dayData.currentMonth ? Color.mOnSurface : Color.mOnSurfaceVariant)
                opacity: dayData.currentMonth ? 1.0 : 0.45
                pointSize: Math.round(Style.fontSizeM * root.widgetScale)
                font.weight: dayData.today ? Style.fontWeightBold : Style.fontWeightMedium
              }

              Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Math.max(1, Math.round(Style.marginXXS * root.widgetScale))
                spacing: Math.max(1, Math.round(root.widgetScale))
                visible: dayEvents.length > 0

                Repeater {
                  model: Math.min(dayEvents.length, 3)

                  Rectangle {
                    width: Math.max(3, Math.round(4 * root.widgetScale))
                    height: width
                    radius: width / 2
                    color: dayData.today ? Color.mOnSecondary : Color.mPrimary
                    opacity: dayData.currentMonth ? 1.0 : 0.55
                  }
                }
              }
            }
          }
        }
      }

      Item {
        Layout.fillHeight: true
      }
    }
  }
}
