import QtQuick
import QtTest

Item {
    id: root
    width: 300
    height: 400

    TestCase {
        id: testCase
        name: "AgendaWidget"
        when: windowShown

        Component {
            id: eventComponent
            QtObject {
                property string displayLabel
                property bool allDay
            }
        }

        Component {
            id: occurrenceComponent
            QtObject {
                property date startTime
            }
        }

        function createWidget() {
            const component = Qt.createComponent(Qt.resolvedUrl("../widgets/agenda/Widget.qml"))
            compare(component.status, Component.Ready, component.errorString())
            return createTemporaryObject(component, root, { width: 300 })
        }

        function addEvent(widget, label, daysFromToday, hours) {
            const start = new Date()
            start.setHours(hours, 0, 0, 0)
            start.setDate(start.getDate() + daysFromToday)
            const model = findModel(widget)
            model.append({
                event: createTemporaryObject(eventComponent, testCase, { displayLabel: label }),
                occurrence: createTemporaryObject(occurrenceComponent, testCase, { startTime: start })
            })
        }

        function findModel(widget) {
            return widget.resources.find(item => item.startDate !== undefined)
        }

        function labels(item) {
            let result = []
            for (let i = 0; i < item.children.length; i++) {
                const child = item.children[i]
                if (child.text !== undefined && child.visible) {
                    result.push(child.text)
                }
                result = result.concat(labels(child))
            }
            return result
        }

        function test_todayAndTomorrow() {
            const widget = createWidget()
            const model = findModel(widget)
            const today = new Date()
            compare(model.startDate.getDate(), today.getDate())
            const tomorrow = new Date(today.getFullYear(), today.getMonth(), today.getDate() + 1)
            compare(model.endDate.getDate(), tomorrow.getDate())
        }

        function test_noEventsNoWidget() {
            const widget = createWidget()
            compare(widget.implicitHeight, 0)
        }

        function test_atMostThreeRows() {
            const widget = createWidget()
            addEvent(widget, "Dentist", 0, 9)
            addEvent(widget, "Lunch", 0, 12)
            addEvent(widget, "Concert", 0, 19)
            addEvent(widget, "Train", 1, 7)
            verify(widget.implicitHeight > 0)

            const shown = labels(widget)
            compare(shown.length, 4)
            verify(shown[0].startsWith("Today "))
            verify(shown[0].endsWith("Dentist"))
            verify(shown[2].endsWith("Concert"))
            compare(shown[3], "1 more")
        }

        function test_summaryWhenLocked() {
            const widget = createWidget()
            widget.showDetails = false
            addEvent(widget, "Dentist", 0, 9)
            addEvent(widget, "Train", 1, 7)
            compare(labels(widget), ["2 events today and tomorrow"])
        }
    }
}
