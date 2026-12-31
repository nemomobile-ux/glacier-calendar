// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import QtTest

Item {
    id: app
    width: 540
    height: 300

    // The page takes this function from the window of the app
    function compareDate(d1, d2) {
        return d1.getFullYear() === d2.getFullYear() && d1.getMonth() === d2.getMonth()
                && d1.getDate() === d2.getDate()
    }

    // As in CalendarViewPage: the page is loaded into a Loader that fills the page
    Loader {
        id: loader
        width: app.width
    }

    TestCase {
        name: "DayViewHour"
        when: windowShown

        function hourList(item) {
            for (const child of item.children) {
                if (child.contentY !== undefined) {
                    return child
                }
            }
            return null
        }

        function cleanup() {
            loader.source = ""
        }

        function timeLineShown(list) {
            const now = new Date()
            const y = list.originY + list.contentHeight * (now.getHours() * 60 + now.getMinutes()) / (24 * 60)
            return y >= list.contentY && y <= list.contentY + list.height
        }

        // A tap on today in the month view opens the day at midnight: it showed 00:00, not the current hour.
        // Fails before the fix only from 06:00.
        function test_todayFromMonthView() {
            loader.height = app.height
            const now = new Date()
            loader.setSource("../src/qml/pages/dayViewPage.qml",
                             { viewedDate: new Date(now.getFullYear(), now.getMonth(), now.getDate()) })
            tryCompare(loader, "status", Loader.Ready)
            const list = hourList(loader.item)
            tryVerify(function() { return timeLineShown(list) }, 1000, "view from " + list.contentY)
        }

        // Today's view shows the current time, also after the window got another size (rotation). It kept the
        // position of the first size, so a page made in portrait showed the morning hours in landscape.
        // Fails before the fix only from 06:00, when the current hour is not on the first screen.
        function test_currentHourVisible() {
            loader.height = 1200
            loader.source = "../src/qml/pages/dayViewPage.qml"
            tryCompare(loader, "status", Loader.Ready)
            const list = hourList(loader.item)
            verify(list !== null)
            wait(50)
            loader.height = app.height
            tryVerify(function() { return timeLineShown(list) }, 1000, "view from " + list.contentY)
        }
    }
}
