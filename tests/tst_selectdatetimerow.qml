import QtQuick
import QtTest

import "../src/qml/components"

Item {
    id: app
    width: 600
    height: 100

    // The component takes these functions from the window of the app
    function formatDate(date) {
        return Qt.formatDate(date, "dd.MM.yy")
    }

    function formatTime(date) {
        return Qt.formatTime(date, "hh:mm")
    }

    Component {
        id: rowComponent

        SelectDateTimeRow {
            width: 600
            height: 50
        }
    }

    TestCase {
        name: "SelectDateTimeRow"
        when: windowShown

        // The text fields in the order on the screen: the date, then the time
        function fields(item) {
            let found = []
            for (const child of item.children) {
                if (child.inputMask !== undefined) {
                    found.push(child)
                } else {
                    found = found.concat(fields(child))
                }
            }
            return found
        }

        function test_showsDateAndTime() {
            const row = createTemporaryObject(rowComponent, app, { selectedDate: new Date(2026, 11, 5, 9, 30) })
            const inputs = fields(row)
            compare(inputs.length, 2)
            compare(inputs[0].text, "05.12.26")
            compare(inputs[1].text, "09:30")
        }

        function test_editedText() {
            const row = createTemporaryObject(rowComponent, app)
            const inputs = fields(row)
            inputs[0].text = "05.02.27"
            inputs[1].text = "14:45"
            inputs[1].editingFinished()
            compare(Qt.formatDateTime(row.selectedDate, "yyyy-MM-dd hh:mm"), "2027-02-05 14:45")
        }

        function test_dateOnly() {
            const row = createTemporaryObject(rowComponent, app, { selectTime: false })
            const inputs = fields(row)
            verify(inputs[0].visible)
            verify(!inputs[1].visible)
        }
    }
}
