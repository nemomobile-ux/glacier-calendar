// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick

// Test stand-in for the AgendaModel of nemo-qml-plugin-calendar: no events
ListModel {
    enum AgendaRoles {
        EventObjectRole = 257
    }

    property date startDate
    property date endDate
}
