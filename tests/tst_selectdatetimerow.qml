import QtQuick
import QtTest

import Nemo

import "../src/qml/components"

Item {
    id: app
    width: 600
    height: 100

    // The component takes this function from the window of the app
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

    // As in AddEventPage: no height set
    Component {
        id: autoHeightComponent

        SelectDateTimeRow {
            width: 600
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

        // The year has four digits: "31.12.26" did not say the century
        function test_showsDateAndTime() {
            const row = createTemporaryObject(rowComponent, app, { selectedDate: new Date(2026, 11, 5, 9, 30) })
            const inputs = fields(row)
            compare(inputs.length, 2)
            compare(inputs[0].text, "05.12.2026")
            compare(inputs[1].text, "09:30")
        }

        // The row takes the height of its text fields, so the next item in a column does not overlap them, and
        // the icons next to the fields are not tiny. The page gave the row the height of a label: the fields
        // reached into the next label and the icons, the field height minus two spacings, were 8 px high.
        function test_heightFitsFields() {
            const row = createTemporaryObject(autoHeightComponent, app)
            const inputs = fields(row)
            compare(inputs.length, 2)
            for (const input of inputs) {
                const fieldBottom = input.mapToItem(row, 0, input.height).y
                verify(fieldBottom <= row.height, "field ends at " + fieldBottom + ", row height " + row.height)
                for (const sibling of input.parent.children) {
                    if (sibling === input) {
                        continue
                    }
                    verify(sibling.height >= input.height / 2, "icon " + sibling.height + ", field " + input.height)
                    const iconBottom = sibling.mapToItem(row, 0, sibling.height).y
                    verify(iconBottom <= row.height, "icon ends at " + iconBottom + ", row height " + row.height)
                }
            }
        }

        function test_editedText() {
            const row = createTemporaryObject(rowComponent, app)
            const inputs = fields(row)
            inputs[0].text = "05.02.2027"
            inputs[1].text = "14:45"
            inputs[1].editingFinished()
            compare(Qt.formatDateTime(row.selectedDate, "yyyy-MM-dd hh:mm"), "2027-02-05 14:45")
        }

        function test_dayMonthAndYearTogether_data() {
            return [
                { tag: "leap day", date: "29.02.2028", result: "2028-02-29 09:30" },
                { tag: "last day of the year", date: "31.12.2027", result: "2027-12-31 09:30" }
            ]
        }

        // Day, month and year are set at once: setting them one by one in today's month and year made 29.02.28
        // 1 March in years without 29 February
        function test_dayMonthAndYearTogether(data) {
            const row = createTemporaryObject(rowComponent, app, { selectedDate: new Date(2026, 11, 5, 9, 30) })
            const inputs = fields(row)
            inputs[0].text = data.date
            inputs[0].editingFinished()
            compare(Qt.formatDateTime(row.selectedDate, "yyyy-MM-dd hh:mm"), data.result)
        }

        function test_invalidInput_data() {
            return [
                { tag: "31 April", date: "31.04.2027", time: "10:00", dateValid: false, timeValid: true },
                { tag: "29 February 2027", date: "29.02.2027", time: "10:00", dateValid: false, timeValid: true },
                { tag: "month 13", date: "01.13.2027", time: "10:00", dateValid: false, timeValid: true },
                { tag: "day 0", date: "00.05.2027", time: "10:00", dateValid: false, timeValid: true },
                { tag: "hour 25", date: "01.05.2027", time: "25:00", dateValid: true, timeValid: false },
                { tag: "minute 99", date: "01.05.2027", time: "10:99", dateValid: true, timeValid: false },
                { tag: "no minutes", date: "01.05.2027", time: "10:", dateValid: true, timeValid: false },
                { tag: "two-digit year", date: "01.05.27", time: "10:00", dateValid: false, timeValid: true }
            ]
        }

        // An invalid date or time is shown in red and does not change the selected date
        function test_invalidInput(data) {
            const row = createTemporaryObject(rowComponent, app, { selectedDate: new Date(2026, 11, 5, 9, 30) })
            const inputs = fields(row)
            inputs[0].text = data.date
            inputs[1].text = data.time
            inputs[1].editingFinished()
            verify(!row.acceptableInput)
            compare(Qt.formatDateTime(row.selectedDate, "yyyy-MM-dd hh:mm"), "2026-12-05 09:30")
            compare(Qt.colorEqual(inputs[0].color, Theme.destructiveColor), !data.dateValid)
            compare(Qt.colorEqual(inputs[1].color, Theme.destructiveColor), !data.timeValid)
        }

        // A date of an all-day event does not depend on the hidden time
        function test_dateOnlyIgnoresTime() {
            const row = createTemporaryObject(rowComponent, app, { selectTime: false })
            const inputs = fields(row)
            inputs[1].text = "99:99"
            inputs[0].text = "29.02.2028"
            inputs[0].editingFinished()
            verify(row.acceptableInput)
            compare(Qt.formatDate(row.selectedDate, "yyyy-MM-dd"), "2028-02-29")
        }

        function typeDigits(digits) {
            for (const digit of digits) {
                keyClick(digit)
            }
        }

        // Typed digits: the mask adds the dots and the colon
        function test_typedDigits() {
            const row = createTemporaryObject(rowComponent, app, { selectedDate: new Date(2026, 11, 5, 9, 30) })
            const inputs = fields(row)
            for (const input of inputs) {
                compare(input.inputMethodHints, Qt.ImhDigitsOnly)
            }
            inputs[0].forceActiveFocus()
            inputs[0].cursorPosition = 0
            typeDigits("30042027")
            keyClick(Qt.Key_Return)
            compare(inputs[0].text, "30.04.2027")
            inputs[1].forceActiveFocus()
            inputs[1].cursorPosition = 0
            typeDigits("2599")
            keyClick(Qt.Key_Return)
            compare(inputs[1].text, "25:99")
            verify(!row.acceptableInput)
            compare(Qt.formatDateTime(row.selectedDate, "yyyy-MM-dd hh:mm"), "2027-04-30 09:30")
        }

        // The Image children that show a theme icon
        function themeIcons(item) {
            let found = []
            for (const child of item.children) {
                if (child.source !== undefined && child.source.toString().startsWith("image://theme/")) {
                    found.push(child)
                }
                found = found.concat(themeIcons(child))
            }
            return found
        }

        // Theme icons are white files: the calendar and clock icons ask for the text color, to show in a light theme
        function test_iconsInTextColor() {
            const row = createTemporaryObject(rowComponent, app)
            const icons = themeIcons(row)
            compare(icons.length, 2)
            for (const icon of icons) {
                verify(icon.source.toString().endsWith("?" + Theme.textColor), icon.source)
            }
        }

        function test_dateOnly() {
            const row = createTemporaryObject(rowComponent, app, { selectTime: false })
            const inputs = fields(row)
            verify(inputs[0].visible)
            verify(!inputs[1].visible)
        }
    }
}
