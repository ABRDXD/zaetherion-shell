pragma Singleton
import QtQuick
import Quickshell

// Local wall clock at minute precision; not host-specific.
Singleton {
    readonly property alias date: systemClock.date
    readonly property string hourStr: Qt.formatTime(date, "HH")
    readonly property string minuteStr: Qt.formatTime(date, "mm")
    SystemClock { id: systemClock; precision: SystemClock.Minutes }

    // 83 -> "1:23"; whole seconds, never negative.
    // m:ss under an hour; past it h:mm:ss, the hours uncapped (a week's countdown reads 167:59:59; owner, 25 Nov).
    function formatSeconds(totalSeconds) {
        const s = Math.max(0, Math.round(totalSeconds));
        const pad = n => n.toString().padStart(2, "0");
        return s < 3600 ? Math.floor(s / 60) + ":" + pad(s % 60)
                        : Math.floor(s / 3600) + ":" + pad(Math.floor(s / 60) % 60) + ":" + pad(s % 60);
    }

    // When something happens, as a wall-clock time a reader can place: "17:45" today, "tomorrow 17:45", and past
    // that the day too ("Thu 3 Dec 17:45"), so a week-long countdown's end isn't read as today. `now` defaults to now.
    function formatAt(when, now) {
        const at = new Date(when), from = now === undefined ? new Date() : new Date(now);
        const day = d => new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime();
        const days = Math.round((day(at) - day(from)) / 86400000);   // whole calendar days (DST-safe by rounding)
        const time = Qt.formatTime(at, "HH:mm");
        return days === 0 ? time : days === 1 ? "tomorrow " + time : Qt.formatDateTime(at, "ddd d MMM") + " " + time;
    }
}
