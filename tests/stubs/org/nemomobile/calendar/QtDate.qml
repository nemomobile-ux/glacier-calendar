// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: LGPL-2.0-or-later

pragma Singleton
import QtQuick

// Test stand-in for the QtDate singleton of nemo-qml-plugin-calendar
QtObject {
    function addDays(date, days) {
        return new Date(date.getFullYear(), date.getMonth(), date.getDate() + days)
    }
}
