using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Sensor;
using Toybox.Activity;
using Toybox.ActivityMonitor;
using Toybox.Weather;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Math;
using Toybox.Lang;

class WatchFaceView extends WatchUi.WatchFace {

    // Colors
    var COLOR_BACKGROUND   = 0x000000;
    var COLOR_WHITE        = 0xFFFFFF;
    var COLOR_PINK         = 0xFF69B4;
    var COLOR_PINK_LIGHT   = 0xFF8DC1;
    var COLOR_GRAY         = 0x888888;
    var COLOR_DARK_GRAY    = 0x333333;
    var COLOR_BADGE_BG     = 0x10131A;
    var COLOR_MOON_GLOW    = 0x3A1422;

    // Screen dimensions (Forerunner 165: 360x360)
    var SCREEN_W = 360;
    var SCREEN_H = 360;
    var CENTER_X = 180;
    var CENTER_Y = 180;

    // Vertical anchors to keep sections separated on screen
    var DATE_Y = 56;
    var MAIN_ROW_Y = 146;
    var BATTERY_BAR_Y = 222;
    var METRICS_ROW_Y = 288;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc) {
        // No XML layout needed — everything drawn in onUpdate
    }

    function onShow() {}
    function onHide() {}
    function onExitSleep() {}
    function onEnterSleep() {}

    // ─────────────────────────────────────────────
    //  MAIN DRAW
    // ─────────────────────────────────────────────
    function onUpdate(dc) {
        dc.setColor(COLOR_BACKGROUND, COLOR_BACKGROUND);
        dc.clear();

        drawTime(dc);
        drawDate(dc);
        drawMoonPhase(dc);
        drawBodyBattery(dc);
        drawBottomRow(dc);
    }

    // ─────────────────────────────────────────────
    //  TIME  (large, center-right)
    // ─────────────────────────────────────────────
    function drawTime(dc) {
        var clockTime = System.getClockTime();
        var hour      = clockTime.hour;
        var minute    = clockTime.min.format("%02d");

        if (hour > 12) { hour = hour - 12; }
        if (hour == 0) { hour = 12; }

        var hourStr = hour.toString();

        // Draw separately to match the reference style (pink colon).
        dc.setColor(COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(138, MAIN_ROW_Y, Graphics.FONT_NUMBER_MEDIUM, hourStr,
            Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(COLOR_PINK_LIGHT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(144, MAIN_ROW_Y - 1, Graphics.FONT_NUMBER_MEDIUM, ":",
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(174, MAIN_ROW_Y, Graphics.FONT_NUMBER_MEDIUM, minute,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ─────────────────────────────────────────────
    //  DATE  (top center)
    // ─────────────────────────────────────────────
    function drawDate(dc) {
        var today   = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var days    = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
        var dayOfWeek = 1;
        var dayNum = 1;

        try {
            if (today != null) {
                if (today.day_of_week != null) {
                    dayOfWeek = today.day_of_week;
                    if (dayOfWeek instanceof Lang.String) {
                        dayOfWeek = dayOfWeek.toNumber();
                    }
                }
                if (today.day != null) {
                    dayNum = today.day;
                    if (dayNum instanceof Lang.String) {
                        dayNum = dayNum.toNumber();
                    }
                }
            }
        } catch (e) {
            dayOfWeek = 1;
            dayNum = 1;
        }

        var idx = 0;
        if (dayOfWeek != null) {
            idx = dayOfWeek.toNumber() - 1;
        }
        if (idx < 0 || idx >= 7) { idx = 0; }

        var dayName = days[idx];
        var dateStr = dayName + " " + dayNum.toString();

        var dateX = (dc.getWidth() / 2).toNumber() + 70;

        dc.setColor(COLOR_PINK_LIGHT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            dateX,
            DATE_Y,
            Graphics.FONT_SMALL,
            dateStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    // ─────────────────────────────────────────────
    //  MOON PHASE  (left side, vertically centered)
    // ─────────────────────────────────────────────
    function drawMoonPhase(dc) {
        var moonX  = 100;
        var moonY  = MAIN_ROW_Y;

        try {
            var moonBitmap = Application.loadResource(Rez.Drawables.MoonImage);
            dc.drawBitmap(moonX - 30, moonY - 30, moonBitmap);
        } catch (e) {
            // Fallback: draw a simple circle if image fails to load
            var radius = 22;
            dc.setColor(COLOR_MOON_GLOW, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(moonX, moonY, radius + 10);
            dc.setColor(0x1F0C14, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(moonX, moonY, radius + 6);
            dc.setColor(0xCCCCCC, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(moonX, moonY, radius);
            dc.setColor(0x2A2A2A, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(moonX, moonY, radius);
        }
    }

    // Returns moon phase as 0.0–1.0
    // Uses a known new moon reference date (Jan 6 2000) and synodic period
    function getMoonPhase() {
        var SYNODIC = 29.53058867;
        // Reference new moon: Jan 6, 2000 18:14 UTC → Unix approx 947182440 s
        var REF_NEW_MOON_UNIX = 947182440;

        var nowUnix  = Time.now().value();
        var elapsed  = (nowUnix - REF_NEW_MOON_UNIX).toFloat();
        var days     = elapsed / 86400.0;

        // Keep float precision for smooth moon transitions.
        var cycles = days / SYNODIC;
        var phase = cycles - Math.floor(cycles);

        if (phase < 0.0) { phase = phase + 1.0; }
        return phase;
    }

    // ─────────────────────────────────────────────
    //  BODY BATTERY BAR
    // ─────────────────────────────────────────────
    function drawBodyBattery(dc) {
        var bb    = getBodyBattery();
        var sectionShiftX = 90;
        var barY  = BATTERY_BAR_Y + 10;
        var barW  = 260;
        var barX  = ((SCREEN_W - barW) / 2).toNumber() + sectionShiftX;
        var barH  = 11;
        var labelY = barY - 28;

        dc.setColor(COLOR_PINK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(barX, labelY, Graphics.FONT_XTINY, "BODY BATTERY", Graphics.TEXT_JUSTIFY_LEFT);

        dc.setColor(COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(barX + barW, labelY, Graphics.FONT_XTINY, bb.toString(), Graphics.TEXT_JUSTIFY_RIGHT);

        dc.setColor(COLOR_DARK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(barX, barY, barW, barH, 5);

        var fillW = (barW * bb / 100).toNumber();
        dc.setColor(COLOR_PINK_LIGHT, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(barX, barY, fillW, barH, 5);
    }

    function getBodyBattery() {
        try {
            var stats = ActivityMonitor.getInfo();
            if (stats != null && stats has :bodyBattery && stats.bodyBattery != null) {
                return stats.bodyBattery;
            }
        } catch(e) {}
        return 0;
    }

    // ─────────────────────────────────────────────
    //  BOTTOM ROW: Heart Rate | Steps | Weather
    // ─────────────────────────────────────────────
    function drawBottomRow(dc) {
        var sectionShiftX = 120;
        var rowY  = METRICS_ROW_Y + 2;
        var col1X = 70 + sectionShiftX;
        var col2X = CENTER_X + sectionShiftX;
        var col3X = (SCREEN_W - 70) + sectionShiftX;
        var ringR = 24;

        drawEmptyPinkRing(dc, col1X, rowY, ringR);
        drawEmptyPinkRing(dc, col2X, rowY, ringR);
        drawEmptyPinkRing(dc, col3X, rowY, ringR);
    }

    function drawEmptyPinkRing(dc, cx, cy, radius) {
        dc.setColor(COLOR_PINK_LIGHT, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, radius);

        dc.setColor(COLOR_BACKGROUND, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, radius - 3);
    }

    // Heart Rate icon + value
    function drawHeartRate(dc, cx, cy) {
        drawPinkBadge(dc, cx, cy - 4, 21);

        // Icon centered in the badge
        drawHeartIcon(dc, cx, cy - 8, COLOR_PINK_LIGHT, 13);

        var hr = getHeartRate();
        dc.setColor(COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy + 24, Graphics.FONT_XTINY,
            hr > 0 ? hr.toString() : "--",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawBadgeBackground(dc, cx, cy, radius) {
        dc.setColor(COLOR_BADGE_BG, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, radius);
    }

    function drawPinkBadge(dc, cx, cy, radius) {
        dc.setColor(COLOR_BADGE_BG, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, radius - 3);
        dc.setColor(COLOR_PINK_LIGHT, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawCircle(cx, cy, radius);
        dc.setPenWidth(1);
    }

    function drawHeartIcon(dc, cx, cy, color, size) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Approximate heart with two filled circles + triangle
        var r = size / 3;
        dc.fillCircle(cx - r, cy, r);
        dc.fillCircle(cx + r, cy, r);
        // Triangle pointing down
        var pts = [
            [cx - size / 2, cy],
            [cx + size / 2, cy],
            [cx, cy + size * 2 / 3]
        ];
        dc.fillPolygon(pts);
    }

    function getHeartRate() {
        try {
            var actInfo = Activity.getActivityInfo();
            if (actInfo != null && actInfo.currentHeartRate != null) {
                return actInfo.currentHeartRate;
            }
            var hrIter = ActivityMonitor.getHeartRateHistory(1, true);
            if (hrIter != null) {
                var sample = hrIter.next();
                if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
                    return sample.heartRate;
                }
            }
        } catch(e) {}
        return 0;
    }

    // Steps ring + value
    function drawSteps(dc, cx, cy) {
        var steps     = getSteps();
        var ringR     = 33;

        // Draw pink badge circle with dark center
        dc.setColor(COLOR_BADGE_BG, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, ringR - 4);

        // Pink outer circle outline
        dc.setColor(COLOR_PINK_LIGHT, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawCircle(cx, cy, ringR);
        dc.setPenWidth(1);

        // Steps number as main element (small)
        dc.setColor(COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - 6, Graphics.FONT_XTINY,
            formatSteps(steps),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Tiny STEPS label below
        dc.setColor(COLOR_PINK_LIGHT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy + 10, Graphics.FONT_XTINY, "STEPS",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function formatSteps(steps) {
        if (steps >= 1000) {
            var k = (steps / 1000).toNumber();
            var rem = steps % 1000;

            var h = (rem / 100).toNumber();
            var t = ((rem % 100) / 10).toNumber();
            var o = (rem % 10).toNumber();
            return k.toString() + "," + h.toString() + t.toString() + o.toString();
        }
        return steps.toString();
    }

    function getSteps() {
        try {
            var info = ActivityMonitor.getInfo();
            if (info != null && info.steps != null) { return info.steps; }
        } catch(e) {}
        return 0;
    }

    function getStepGoal() {
        try {
            var info = ActivityMonitor.getInfo();
            if (info != null && info.stepGoal != null) { return info.stepGoal; }
        } catch(e) {}
        return 10000;
    }

    // Weather / condition icon
    function drawWeather(dc, cx, cy) {
        drawPinkBadge(dc, cx, cy - 4, 21);
        drawCloudIcon(dc, cx, cy - 8, COLOR_PINK_LIGHT, 16);

        var temp = getTemperature();
        dc.setColor(COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy + 28, Graphics.FONT_XTINY,
            temp != null ? temp.toNumber().toString() + "°" : "--",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function getWeatherCondition() {
        try {
            var cond = Weather.getCurrentConditions();
            if (cond != null) { return cond.condition; }
        } catch(e) {}
        return Weather.CONDITION_CLEAR;
    }

    function getTemperature() {
        try {
            var cond = Weather.getCurrentConditions();
            if (cond != null && cond.temperature != null) { return cond.temperature; }
        } catch(e) {}
        return null;
    }

    function drawCloudIcon(dc, cx, cy, color, size) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var r = size / 2;

        // Cloud shape
        dc.fillCircle(cx - 4, cy + 2, r - 4);
        dc.fillCircle(cx + 4, cy + 2, r - 6);
        dc.fillCircle(cx,     cy - 2, r - 3);
        dc.fillRectangle(cx - (r - 4), cy + 2, (r - 4) * 2 + (r - 6), r - 2);
    }
}
