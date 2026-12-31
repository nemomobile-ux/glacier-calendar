// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import QtTest

Item {
    id: app
    width: 540
    height: 800

    // The page takes this function from the window of the app
    function compareDate(d1, d2) {
        return d1.getFullYear() === d2.getFullYear() && d1.getMonth() === d2.getMonth()
                && d1.getDate() === d2.getDate()
    }

    Loader {
        id: loader
        anchors.fill: parent
    }

    TestCase {
        name: "DayViewDays"
        when: windowShown

        // The item that shows the theme icon NAME
        function icon(item, name) {
            for (const child of item.children) {
                if (child.source !== undefined && child.source.toString().startsWith("image://theme/" + name)) {
                    return child
                }
                const found = icon(child, name)
                if (found !== null) {
                    return found
                }
            }
            return null
        }

        function cleanup() {
            loader.source = ""
        }

        function day(date) {
            return Qt.formatDate(date, "yyyy-MM-dd")
        }

        // The day view had no way to another day: the arrows in the header move one day back and forward,
        // also over the end of a month and a year
        function test_arrowsChangeDay() {
            loader.setSource("../src/qml/pages/dayViewPage.qml", { viewedDate: new Date(2026, 11, 31) })
            tryCompare(loader, "status", Loader.Ready)
            const page = loader.item
            const next = icon(page, "caret-right")
            const previous = icon(page, "caret-left")
            verify(next !== null, "no arrow to the next day")
            verify(previous !== null, "no arrow to the previous day")
            verify(next.visible && next.width > 0)

            mouseClick(next)
            compare(day(page.viewedDate), "2027-01-01")
            mouseClick(previous)
            mouseClick(previous)
            compare(day(page.viewedDate), "2026-12-30")
        }

        // The header shows the viewed day
        function test_headerShowsDay() {
            loader.setSource("../src/qml/pages/dayViewPage.qml", { viewedDate: new Date(2026, 11, 31) })
            tryCompare(loader, "status", Loader.Ready)
            const page = loader.item
            const next = icon(page, "caret-right")
            verify(next !== null, "no arrow to the next day")
            mouseClick(next)
            const date = new Date(2027, 0, 1)
            let shown = false
            for (const child of next.parent.children) {
                if (child.text === date.toLocaleDateString()) {
                    shown = child.visible
                }
            }
            verify(shown, "the header does not show " + date.toLocaleDateString())
        }
    }
}
