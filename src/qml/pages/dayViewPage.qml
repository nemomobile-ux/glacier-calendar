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

import org.nemomobile.calendar 1.0

Item{
    id: dayViewPage
    anchors.fill: parent

    property date viewedDate: new Date()
    property bool isToday: compareDate(new Date(), dayViewPage.viewedDate)


    AgendaModel{
        id: agendaModel
        startDate: viewedDate
        endDate: QtDate.addDays(viewedDate, 1)
    }


    ListModel {
        id : hourModel
        ListElement { hour : "00:00" }
        ListElement { hour : "01:00" }
        ListElement { hour : "02:00" }
        ListElement { hour : "03:00" }
        ListElement { hour : "04:00" }
        ListElement { hour : "05:00" }
        ListElement { hour : "06:00" }
        ListElement { hour : "07:00" }
        ListElement { hour : "08:00" }
        ListElement { hour : "09:00" }
        ListElement { hour : "10:00" }
        ListElement { hour : "11:00" }
        ListElement { hour : "12:00" }
        ListElement { hour : "13:00" }
        ListElement { hour : "14:00" }
        ListElement { hour : "15:00" }
        ListElement { hour : "16:00" }
        ListElement { hour : "17:00" }
        ListElement { hour : "18:00" }
        ListElement { hour : "19:00" }
        ListElement { hour : "20:00" }
        ListElement { hour : "21:00" }
        ListElement { hour : "22:00" }
        ListElement { hour : "23:00" }
    }

    Component.onCompleted: {
        var currentDate = new Date();
        if(isToday) {
            currentTimeInd.visible = true
            showCurrentHour()
        }
        currentTimeLine.y = calculateYTime(new Date())
    }

    // The previous and the next day, as the month view moves between months
    function changeDay(step) {
        const date = dayViewPage.viewedDate
        dayViewPage.viewedDate = new Date(date.getFullYear(), date.getMonth(), date.getDate() + step)
    }

    Item {
        id: header
        width: parent.width
        height: Theme.itemHeightLarge

        Image {
            id: previousDay
            width: Theme.itemHeightMedium
            height: width
            anchors {
                left: parent.left
                leftMargin: (Theme.itemHeightLarge - Theme.itemHeightMedium) / 2
                verticalCenter: parent.verticalCenter
            }
            source: "image://theme/caret-left?" + Theme.textColor

            MouseArea {
                anchors.fill: parent
                onClicked: dayViewPage.changeDay(-1)
            }
        }

        Label {
            anchors {
                left: previousDay.right
                right: nextDay.left
                verticalCenter: parent.verticalCenter
            }
            text: dayViewPage.viewedDate.toLocaleDateString()
            font.pixelSize: Theme.fontSizeMedium
            color: Theme.textColor
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }

        Image {
            id: nextDay
            width: Theme.itemHeightMedium
            height: width
            anchors {
                right: parent.right
                rightMargin: (Theme.itemHeightLarge - Theme.itemHeightMedium) / 2
                verticalCenter: parent.verticalCenter
            }
            source: "image://theme/caret-right?" + Theme.textColor

            MouseArea {
                anchors.fill: parent
                onClicked: dayViewPage.changeDay(1)
            }
        }
    }

    ListView {
        id: hourList
        clip: true
        anchors {
            top: header.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }

        model: hourModel
        // The position for the old height can leave the current hour off screen, for example after a rotation
        onHeightChanged: dayViewPage.showCurrentHour()

        delegate: Column {
            id: hourColumn
            width: hourList.width
            height: Theme.itemHeightMedium

            Rectangle {
                height : 1
                width : hourList.width
                color : Theme.fillDarkColor
            }

            Row {
                spacing: 4
                Rectangle {
                    width: Theme.itemWidthSmall
                    height: hourColumn.height-1
                    color: Theme.backgroundColor

                    Text {
                        text: hour
                        id: hourText
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.textColor
                        anchors{
                            left: parent.left
                            leftMargin: Theme.itemSpacingSmall
                            verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }


        ScrollDecorator{
            flickable: hourList
        }

        Item{
            id: currentTimeLine
            width: hourList.width
            visible: isToday
            parent: hourList.contentItem

            z: 1000

            Rectangle{
                id: currentTimeInd
                height : 1
                width : hourList.width
                color : Theme.accentColor
            }
        }



        Repeater{
            id: eventsRepeater
            parent: hourList.contentItem
            model: agendaModel
            property int eventsWidth: parent.width - Theme.itemWidthSmall - Theme.itemSpacingExtraSmall

            delegate: Rectangle{
                id: eventView
                color: Theme.colorToTheme(model.event.color)
                border.color: Theme.textColor
                width:  (eventsRepeater.eventsWidth / getNumberOfOverlapping(model.event.startTime, model.event.endTime)) - Theme.itemSpacingExtraSmall
                height: calculateHeightTime(model.event.startTime,model.event.endTime)
                y: calculateYTime(model.event.startTime)
                x: Theme.itemWidthSmall + getIndexOfOverlapping(model.event.startTime,model.event.endTime, model.event.instanceId) * (width + Theme.itemSpacingExtraSmall)
                z: 2
                clip: true;

                Label{
                    id: eventLabel
                    text: model.event.displayLabel
                    color: Theme.textColorOn(eventView.color)

                    anchors.fill: parent;
                    anchors {
                        fill: parent;
                        topMargin: (eventView.height > Theme.itemHeightSmall) ?  Theme.itemSpacingExtraSmall : 0;
                        bottomMargin: anchors.topMargin;
                        leftMargin: Theme.itemSpacingExtraSmall
                        rightMargin: Theme.itemSpacingExtraSmall;
                    }

                }
                MouseArea {
                    anchors.fill: parent;
                    onClicked: {
                        pageStack.push(Qt.resolvedUrl("AddEventPage.qml"), { oldEvent: model.event })
                    }
                }
            }
        }
    }

    function getNumberOfOverlapping(start, end) {
        var num = 0;
        for (var i = 0; i < agendaModel.count; i++) {
            var event = agendaModel.get(i, AgendaModel.EventObjectRole);
            if (((start < event.endTime) && (start >= event.startTime)) || ((end > event.startTime) && (end <= event.endTime))) {
                num++;
            }

        }
        return num;
    }

    function getIndexOfOverlapping(start, end, instanceId) {
        var num = 0;
        for (var i = 0; i < agendaModel.count; i++) {
            var event = agendaModel.get(i, AgendaModel.EventObjectRole);
            if (event.instanceId === instanceId) {
                break;
            }
            if (((start < event.endTime) && (start >= event.startTime)) || ((end > event.startTime) && (end <= event.endTime))) {
                num++;
            }
        }
        return num;
    }

    function calculateYTime(date) {
        var currentHour = date.getHours();
        var currentMin = date.getMinutes();

        var hourY = hourList.contentItem.height/24
        var minY = hourY/60

        // The first hour is not at 0 after positionViewAtIndex()
        return hourList.originY + hourY*currentHour + minY*currentMin
    }

    function showCurrentHour() {
        if(isToday) {
            hourList.positionViewAtIndex(new Date().getHours(), ListView.Center)
        }
    }

    function calculateHeightTime(start, end) {
        var duration = (end.getTime() - start.getTime()) / 1000;
        var eventHeight = hourList.contentItem.height * duration / 86400;
//        console.log("duration: " + duration + " " + eventHeight)
        return eventHeight;
    }

    Timer {
        interval: 1000;
        repeat: true
        running: isToday
        onTriggered: {
            currentTimeLine.y = calculateYTime(new Date())
        }
    }
}
