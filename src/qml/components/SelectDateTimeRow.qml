/*
 * Copyright (C) 2021-2024 Chupligin Sergey <neochapay@gmail.com>
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */

import QtQuick
import QtQuick.Controls

import Nemo
import Nemo.Controls

Row{
    id: dateTimeRow
    property date selectedDate: new Date()
    property bool selectTime: true
    readonly property bool acceptableInput: dateFromText(selectDateLabel.text) !== null
                                            && (!selectTime || timeFromText(selectTimeLabel.text) !== null)

    spacing: Theme.itemSpacingSmall

    Row {
        id: selectDateRow
        height: parent.height
        spacing: Theme.itemSpacingSmall
        width: parent.width/2 - spacing

        Image {
            id: selectDateImage
            height: selectDateLabel.height-Theme.itemSpacingSmall*2
            width: height
            source: "image://theme/calendar-alt"

            anchors.bottom: parent.bottom
        }

        TextField{
            id: selectDateLabel
            // The same format as dateFromText() reads, with the year in four digits
            text: Qt.formatDate(selectedDate, "dd.MM.yyyy")
            inputMask: "99.99.9999"
            inputMethodHints: Qt.ImhDigitsOnly
            color: dateTimeRow.dateFromText(selectDateLabel.text) !== null ? Theme.textColor : Theme.destructiveColor
            onEditingFinished: dateTimeRow.formatDate()
            width: parent.width - selectDateImage.width - 2*Theme.itemSpacingSmall
        }
    }

    Row {
        id: selectTimeRow
        height: parent.height
        spacing: Theme.itemSpacingSmall
        width: parent.width/2 - spacing


        Image {
            id: selectTimeImage
            height: selectTimeLabel.height-Theme.itemSpacingSmall*2
            width: height
            source: "image://theme/clock"

            visible: selectTime

            anchors.bottom: parent.bottom
        }

        TextField{
            id: selectTimeLabel
            text: app.formatTime(selectedDate)

            visible: selectTime
            inputMask: "99:99"
            inputMethodHints: Qt.ImhDigitsOnly
            color: dateTimeRow.timeFromText(selectTimeLabel.text) !== null ? Theme.textColor : Theme.destructiveColor
            width: parent.width - selectTimeImage.width - 2*Theme.itemSpacingSmall


            onEditingFinished: dateTimeRow.formatDate()
        }
    }

    // Midnight of the day in the text "dd.mm.yyyy", or null for a day that does not exist
    function dateFromText(text) {
        const parts = text.split(".")
        if (parts.length !== 3 || parts[2].length !== 4) {
            return null
        }
        const day = Number(parts[0])
        const month = Number(parts[1]) - 1
        const date = new Date(Number(parts[2]), month, day)
        if (date.getDate() !== day || date.getMonth() !== month) {
            return null
        }
        return date
    }

    // [hours, minutes] of the text "hh:mm", or null
    function timeFromText(text) {
        const match = /^([01]?[0-9]|2[0-3]):([0-5][0-9])$/.exec(text)
        if (match === null) {
            return null
        }
        return [Number(match[1]), Number(match[2])]
    }

    function formatDate() {
        if (!acceptableInput) {
            return
        }
        const date = dateFromText(selectDateLabel.text)
        const time = timeFromText(selectTimeLabel.text)
        if (time !== null) {
            date.setHours(time[0], time[1])
        }
        selectedDate = date
    }
}
