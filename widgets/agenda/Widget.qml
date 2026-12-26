import QtQuick
import Nemo
import Nemo.Controls
import org.nemomobile.calendar

// The agenda widget of glacier-home (doc/widgets.md there): the events of today and tomorrow. The agenda model
// reads the local calendar in a thread of its own; the widget never waits for it.
Item {
    id: agendaWidget

    property string place
    property bool showDetails: true
    readonly property int maximumRows: 3

    property date today: startOfToday()

    function startOfToday() {
        const now = new Date()
        now.setHours(0, 0, 0, 0)
        return now
    }

    function dayLabel(time) {
        return time.getDate() === today.getDate() ? qsTr("Today") : qsTr("Tomorrow")
    }

    function rowText(occurrence, event) {
        const time = event.allDay
                ? qsTr("all day")
                : occurrence.startTime.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
        return dayLabel(occurrence.startTime) + " " + time + "  " + event.displayLabel
    }

    visible: agendaModel.count > 0
    implicitHeight: agendaModel.count > 0 ? column.height + Theme.itemSpacingMedium * 2 : 0

    AgendaModel {
        id: agendaModel
        startDate: agendaWidget.today
        endDate: new Date(agendaWidget.today.getFullYear(), agendaWidget.today.getMonth(),
                          agendaWidget.today.getDate() + 1)
    }

    Timer {
        interval: 60 * 1000
        running: true
        repeat: true
        onTriggered: {
            const start = agendaWidget.startOfToday()
            if (start.getTime() !== agendaWidget.today.getTime()) {
                agendaWidget.today = start
            }
        }
    }

    Column {
        id: column
        anchors {
            left: parent.left
            right: parent.right
            margins: Theme.itemSpacingMedium
            verticalCenter: parent.verticalCenter
        }

        // Locked: no titles of events
        Label {
            width: parent.width
            visible: !agendaWidget.showDetails
            text: agendaModel.count === 1
                  ? qsTr("1 event today and tomorrow")
                  : qsTr("%1 events today and tomorrow").arg(agendaModel.count)
            elide: Text.ElideRight
        }

        Repeater {
            model: agendaWidget.showDetails ? agendaModel : null
            delegate: Label {
                required property int index
                required property QtObject event
                required property QtObject occurrence

                width: column.width
                visible: index < agendaWidget.maximumRows
                text: agendaWidget.rowText(occurrence, event)
                elide: Text.ElideRight
            }
        }

        Label {
            width: parent.width
            visible: agendaWidget.showDetails && agendaModel.count > agendaWidget.maximumRows
            text: qsTr("%1 more").arg(agendaModel.count - agendaWidget.maximumRows)
            font.pixelSize: Theme.fontSizeSmall
            elide: Text.ElideRight
        }
    }
}
