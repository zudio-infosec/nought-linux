pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import ".."

// Single clock for the whole shell + actually localised formatting.
//
// The QML engine has no Intl, and Qt's Date is local-time only, so a zone
// name cannot be turned into a time in process. This service asks date(1)
// for the target zone's wall clock once a second and keeps it as a Date
// whose fields are read with the UTC getters: the Date is only a carrier
// for the zone's wall-clock numbers, not a claim about the system TZ.
//
// That keeps one clock for the whole shell, a real IANA zone, and no
// per-pixel DateTime plumbing.
Singleton {
    id: root

    readonly property string timeZone: Config.timeZone || ""
    readonly property string timeFormat: Config.timeFormat || "HH:mm"

    // The first frame uses the system clock; the first date(1) answer
    // replaces it with the configured zone.
    property date now: new Date()

    readonly property string hhmm: format(root.timeFormat)
    readonly property bool twelveHour: /a/i.test(root.timeFormat)
    readonly property string period: root.twelveHour
        ? (root.now.getUTCHours() < 12 ? "AM" : "PM")
        : ""
    readonly property string digits: format(root.twelveHour
        ? root.timeFormat.replace(/\s*a\b/gi, "").trim()
        : root.timeFormat)
    readonly property string seconds: format("ss")
    readonly property string dayNum: format("d")
    readonly property string dayShort: format("ddd")
    readonly property string dateLong: format("dddd d MMMM")
    readonly property string monthLong: format("MMMM yyyy")
    readonly property string hourText: format("h")
    readonly property string minuteText: format("mm")
    readonly property bool hasSeconds: /ss|second/i.test(root.timeFormat)

    // ISO 8601 week number, calculated on UTC fields so the zone's own
    // wall date is the date that counts.
    readonly property int weekNumber: {
        const d = new Date(Date.UTC(root.now.getUTCFullYear(),
                                   root.now.getUTCMonth(),
                                   root.now.getUTCDate()));
        const day = (d.getUTCDay() + 6) % 7;          // Monday = 0
        d.setUTCDate(d.getUTCDate() - day + 3);        // Thursday of the week
        const firstThursday = new Date(Date.UTC(d.getUTCFullYear(), 0, 4));
        const fday = (firstThursday.getUTCDay() + 6) % 7;
        firstThursday.setUTCDate(firstThursday.getUTCDate() - fday + 3);
        return 1 + Math.round((d - firstThursday) / (7 * 24 * 3600 * 1000));
    }

    // date(1) handles IANA zones, DST and the tz database. The process is
    // cheap and short-lived; the timer keeps it aligned to the second.
    NProcess {
        id: clockProc
        running: true
        command: ["sh", "-c",
            'zone="$1"; ' +
            'if [ -n "$zone" ] && TZ="$zone" date +%s >/dev/null 2>&1; then ' +
            'TZ="$zone" date +"%Y|%m|%d|%H|%M|%S"; ' +
            'else date +"%Y|%m|%d|%H|%M|%S"; fi',
            "clock", root.timeZone]
        stdout: StdioCollector {
            id: clockOut
            onStreamFinished: root.applyClockText(clockOut.text)
        }
    }

    onTimeZoneChanged: {
        clockProc.running = false;
        clockProc.running = true;
    }

    Timer {
        running: true
        repeat: true
        interval: 1000
        onTriggered: clockProc.running = true
    }

    function applyClockText(text: string): void {
        const p = String(text).trim().split("|");
        if (p.length !== 6) return;
        const y = Number(p[0]), mo = Number(p[1]), d = Number(p[2]);
        const h = Number(p[3]), mi = Number(p[4]), s = Number(p[5]);
        if (![y, mo, d, h, mi, s].every(Number.isFinite)) return;
        root.now = new Date(Date.UTC(y, mo - 1, d, h, mi, s));
    }

    function pad2(n: int): string {
        return String(n).padStart(2, "0");
    }

    function capitalize(s: string): string {
        // WCalendar still asks for this; keep it as a small helper rather
        // than changing every call site.
        return s.length > 0 ? s.charAt(0).toUpperCase() + s.slice(1) : s;
    }

    // Qt/date-ish tokens: HH, mm, ss, d, dd, ddd, dddd, MMM, MMMM,
    // yyyy, h and a. This is deliberately small; the settings offer the
    // formats the shell actually needs.
    function format(f: string): string {
        const d = root.now;
        if (!d || isNaN(d.getTime())) return "--:--";
        const h = d.getUTCHours();
        const m = d.getUTCMinutes();
        const s = d.getUTCSeconds();
        const day = d.getUTCDate();
        const month = d.getUTCMonth();
        const year = d.getUTCFullYear();
        const wd = d.getUTCDay();
        const weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday",
                         "Thursday", "Friday", "Saturday"];
        const weekdaysShort = ["Sun", "Mon", "Tue", "Wed",
                              "Thu", "Fri", "Sat"];
        const months = ["January", "February", "March", "April",
                        "May", "June", "July", "August",
                        "September", "October", "November", "December"];
        const monthsShort = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                            "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

        switch (f) {
        case "HH":
            return pad2(h);
        case "HH:mm":
            return pad2(h) + ":" + pad2(m);
        case "HH:mm:ss":
            return pad2(h) + ":" + pad2(m) + ":" + pad2(s);
        case "h":
            return String(h % 12 || 12);
        case "hh":
            return pad2(h % 12 || 12);
        case "h:mm a":
            return String(h % 12 || 12) + ":" + pad2(m) + (h < 12 ? " AM" : " PM");
        case "h:mm:ss a":
            return String(h % 12 || 12) + ":" + pad2(m) + ":" + pad2(s) + (h < 12 ? " AM" : " PM");
        case "h:mm":
            return String(h % 12 || 12) + ":" + pad2(m);
        case "h:mm:ss":
            return String(h % 12 || 12) + ":" + pad2(m) + ":" + pad2(s);
        case "mm":
            return pad2(m);
        case "ss":
            return pad2(s);
        case "d":
            return String(day);
        case "ddd":
            return weekdaysShort[wd];
        case "dddd":
            return weekdays[wd];
        case "dddd d MMMM":
            return weekdays[wd] + " " + day + " " + months[month];
        case "MMMM":
            return months[month];
        case "MMM":
            return monthsShort[month];
        case "MMMM yyyy":
            return months[month] + " " + year;
        case "yyyy":
            return String(year);
        default:
            return f;
        }
    }

    // Duration in seconds → m:ss, with a guard: MPRIS sometimes returns
    // nonsense lengths (web streams, unknown position).
    function duration(sec: real): string {
        if (!isFinite(sec) || sec <= 0 || sec > 86400) return "--:--";
        const s = Math.floor(sec);
        const m = Math.floor(s / 60);
        if (m >= 60) {
            const h = Math.floor(m / 60);
            return `${h}:${String(m % 60).padStart(2, "0")}:${String(s % 60).padStart(2, "0")}`;
        }
        return `${m}:${String(s % 60).padStart(2, "0")}`;
    }

    function isValidLength(sec: real): bool {
        return isFinite(sec) && sec > 0 && sec <= 86400;
    }
}