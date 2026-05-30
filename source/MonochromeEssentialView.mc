import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.System;
import Toybox.ActivityMonitor;
import Toybox.SensorHistory;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Lang;
import Toybox.Weather;

class MonochromeEssentialView extends WatchUi.WatchFace {
    private const WEATHER_ICONS = [
        $.Rez.Drawables.Weather00, $.Rez.Drawables.Weather01, $.Rez.Drawables.Weather02,
        $.Rez.Drawables.Weather03, $.Rez.Drawables.Weather04, $.Rez.Drawables.Weather05,
        $.Rez.Drawables.Weather06, $.Rez.Drawables.Weather07, $.Rez.Drawables.Weather08,
        $.Rez.Drawables.Weather09, $.Rez.Drawables.Weather10, $.Rez.Drawables.Weather11,
        $.Rez.Drawables.Weather12, $.Rez.Drawables.Weather13, $.Rez.Drawables.Weather14,
        $.Rez.Drawables.Weather15, $.Rez.Drawables.Weather16, $.Rez.Drawables.Weather17,
        $.Rez.Drawables.Weather18, $.Rez.Drawables.Weather19, $.Rez.Drawables.Weather20,
        $.Rez.Drawables.Weather21, $.Rez.Drawables.Weather22, $.Rez.Drawables.Weather23,
        $.Rez.Drawables.Weather24, $.Rez.Drawables.Weather25, $.Rez.Drawables.Weather26,
        $.Rez.Drawables.Weather27, $.Rez.Drawables.Weather28, $.Rez.Drawables.Weather29,
        $.Rez.Drawables.Weather30, $.Rez.Drawables.Weather31, $.Rez.Drawables.Weather32,
        $.Rez.Drawables.Weather33, $.Rez.Drawables.Weather34, $.Rez.Drawables.Weather35,
        $.Rez.Drawables.Weather36, $.Rez.Drawables.Weather37, $.Rez.Drawables.Weather38,
        $.Rez.Drawables.Weather39, $.Rez.Drawables.Weather40, $.Rez.Drawables.Weather41,
        $.Rez.Drawables.Weather42, $.Rez.Drawables.Weather43, $.Rez.Drawables.Weather44,
        $.Rez.Drawables.Weather45, $.Rez.Drawables.Weather46, $.Rez.Drawables.Weather47,
        $.Rez.Drawables.Weather48, $.Rez.Drawables.Weather49, $.Rez.Drawables.Weather50,
        $.Rez.Drawables.Weather51, $.Rez.Drawables.Weather52, $.Rez.Drawables.Weather53
    ];

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        drawDate(dc, w);
        drawTime(dc, w);
        // drawGrid(dc, w);
        drawMetrics(dc, w);
        drawBottomBattery(dc, w, h);
    }

    function pad2(v as Numeric) as String {
        if (v < 10) {
            return "0" + v;
        }
        return "" + v;
    }

    function compactNumber(v as Numeric) as String {
        if (v >= 1000) {
            return (v.toFloat() / 1000.0f).format("%.1f") + "K";
        }

        return v.toNumber().toString();
    }

    function dayName(dow as Numeric) as String {
        if (dow == 1) { return "Sun"; }
        if (dow == 2) { return "Mon"; }
        if (dow == 3) { return "Tue"; }
        if (dow == 4) { return "Wed"; }
        if (dow == 5) { return "Thu"; }
        if (dow == 6) { return "Fri"; }
        return "Sat";
    }

    function drawDate(dc as Dc, w as Numeric) as Void {
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var dateText = Lang.format("$1$/$2$ $3$", [info.month, info.day, dayName(info.day_of_week as Number)]);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(w / 2, 18, Graphics.FONT_MEDIUM, dateText, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
    }

    function drawTime(dc as Dc, w as Numeric) as Void {
        var now = System.getClockTime();
        var hour = now.hour;
        var ampm = "AM";

        if (hour >= 12) {
            ampm = "PM";
        }

        var displayHour = hour % 12;
        if (displayHour == 0) {
            displayHour = 12;
        }

        var timeText = pad2(displayHour) + ":" + pad2(now.min);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText((w / 2) - 20, 59, Graphics.FONT_NUMBER_HOT, timeText, Graphics.TEXT_JUSTIFY_CENTER);

        dc.drawText(w - 78, 93, Graphics.FONT_SYSTEM_TINY, ampm, Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(w - 80, 125, Graphics.FONT_MEDIUM, pad2(now.sec), Graphics.TEXT_JUSTIFY_LEFT);
    }

    function drawGrid(dc as Dc, w as Numeric) as Void {
        var left = 58;
        var right = w - 58;
        var y1 = 164;
        var y2 = 234;
        var y3 = 298;
        var c1 = w / 3;
        var c2 = w * 2 / 3;

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
        dc.setPenWidth(1);
        // dc.drawLine(left, y1, right, y1);
        dc.drawLine(left, y2, right, y2);
        dc.drawLine(left, y3, right, y3);
        dc.drawLine(c1, y1 + 1, c1, y1 + 12);
        dc.drawLine(c2, y1 + 1, c2, y1 + 12);
        dc.drawLine(c1, y2 - 6, c1, y2 + 6);
        dc.drawLine(c2, y2 - 6, c2, y2 + 6);
        dc.drawLine(c1, y3 - 12, c1, y3 - 1);
        dc.drawLine(c2, y3 - 12, c2, y3 - 1);
    }

    function drawMetrics(dc as Dc, w as Numeric) as Void {
        var activeMinutes = 0;
        var heartRateText = getSensorHistoryText(:getHeartRateHistory);
        var bodyBatteryText = getSensorHistoryText(:getBodyBatteryHistory);
        var weatherText = getWeatherTemperatureText();
        var weatherCondition = getWeatherCondition();
        var stepsText = "0";
        var caloriesText = "0";
        var activeMinutesText = "0";

        var info = ActivityMonitor.getInfo();
        if (info != null) {
            var infoSteps = info.steps;
            if (infoSteps != null) {
                stepsText = compactNumber(infoSteps);
            }

            var infoCalories = info.calories;
            if (infoCalories != null) {
                caloriesText = compactNumber(infoCalories);
            }

            var activeMinutesDay = info.activeMinutesDay;
            if (activeMinutesDay != null) {
                activeMinutes = activeMinutesDay.total;
                activeMinutesText = compactNumber(activeMinutes);
            }
        }

        var left = w * 22 / 100;
        var center = w * 49 / 100;
        var right = w * 77 / 100;
        var top = 180;
        var bottom = 248;

        drawHeartCell(dc, left, top, heartRateText);
        drawBodyBatteryCell(dc, center, top, bodyBatteryText);
        drawCaloriesCell(dc, right, top, caloriesText);

        drawStepsCell(dc, left, bottom, stepsText);
        drawWeatherCell(dc, center, bottom, weatherText, weatherCondition);
        drawActiveMinutesCell(dc, right, bottom, activeMinutesText);
    }

    function getSensorHistoryText(methodName as Symbol) as String {
        if ((Toybox has :SensorHistory) && (SensorHistory has methodName)) {
            var getMethod = new Lang.Method(SensorHistory, methodName);
            var iterator = getMethod.invoke({
                :period => 1,
                :order => SensorHistory.ORDER_NEWEST_FIRST
            }) as SensorHistoryIterator;

            if (iterator != null) {
                var sample = iterator.next();
                if (sample != null) {
                    var data = sample.data;
                    if (data != null) {
                        return (data + 0.5).toNumber().toString();
                    }
                }
            }
        }

        return "--";
    }

    function getWeatherTemperatureText() as String {
        if ((Toybox has :Weather) && (Weather has :getCurrentConditions)) {
            var conditions = Weather.getCurrentConditions();
            if (conditions != null) {
                var temperature = conditions.temperature;
                if (temperature != null) {
                    return (temperature + 0.5).toNumber().toString() + "°";
                }
            }
        }

        return "--";
    }

    function getWeatherCondition() as Number? {
        if ((Toybox has :Weather) && (Weather has :getCurrentConditions)) {
            var conditions = Weather.getCurrentConditions();
            if (conditions != null) {
                var condition = conditions.condition;
                if (condition != null) {
                    return condition;
                }
            }
        }

        return null;
    }

    function getWeatherIcon(condition as Number?) as BitmapResource {
        if (condition != null) {
            var index = condition.toNumber();
            if ((index >= 0) && (index < WEATHER_ICONS.size())) {
                return WatchUi.loadResource(WEATHER_ICONS[index]) as BitmapResource;
            }
        }

        return WatchUi.loadResource($.Rez.Drawables.Weather53) as BitmapResource;
    }

    function drawIconValue(dc as Dc, x as Numeric, y as Numeric, value as String, icon as BitmapResource) as Void {
        drawIconValueAt(dc, x, y, value, icon, x - 16, y + 6, x);
    }

    function drawIconValueAt(dc as Dc, x as Numeric, y as Numeric, value as String, icon as BitmapResource, iconX as Numeric, iconY as Numeric, textX as Numeric) as Void {
        dc.drawBitmap(iconX, iconY, icon);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(textX, y + 33, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_CENTER);
    }

    function drawHeartCell(dc as Dc, x as Numeric, y as Numeric, value as String) as Void {
        drawIconValue(dc, x, y, value, WatchUi.loadResource($.Rez.Drawables.IconHeart) as BitmapResource);
    }

    function drawBodyBatteryCell(dc as Dc, x as Numeric, y as Numeric, value as String) as Void {
        drawIconValueAt(dc, x, y, value, WatchUi.loadResource($.Rez.Drawables.IconBattery) as BitmapResource, x - 16, y + 6, x);
    }

    function drawCaloriesCell(dc as Dc, x as Numeric, y as Numeric, value as String) as Void {
        drawIconValueAt(dc, x, y, value, WatchUi.loadResource($.Rez.Drawables.IconCalories) as BitmapResource, x - 16, y + 4, x);
    }

    function drawStepsCell(dc as Dc, x as Numeric, y as Numeric, value as String) as Void {
        drawIconValue(dc, x, y, value, WatchUi.loadResource($.Rez.Drawables.IconSteps) as BitmapResource);
    }

    function drawWeatherCell(dc as Dc, x as Numeric, y as Numeric, value as String, condition as Number?) as Void {
        drawIconValueAt(dc, x, y, value, getWeatherIcon(condition), x - 16, y + 6, x + 7);
    }

    function drawActiveMinutesCell(dc as Dc, x as Numeric, y as Numeric, value as String) as Void {
        drawIconValue(dc, x, y, value, WatchUi.loadResource($.Rez.Drawables.IconActive) as BitmapResource);
    }

    function drawBottomBattery(dc as Dc, w as Numeric, h as Numeric) as Void {
        var stats = System.getSystemStats();
        var battery = 0;
        var charging = false;

        if (stats != null && stats.battery != null) {
            battery = (stats.battery + 0.5).toNumber();
            charging = stats.charging;
        }

        var bx = (w / 2) - 42;
        var by = h - 58;
        var fillW = battery * 26 / 100;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawRectangle(bx, by, 30, 18);
        if (charging) {
            dc.fillPolygon([
                [bx + 17, by + 2],
                [bx + 9, by + 10],
                [bx + 15, by + 10],
                [bx + 12, by + 16],
                [bx + 22, by + 7],
                [bx + 16, by + 7]
            ]);
        } else {
            dc.fillRectangle(bx + 2, by + 2, fillW, 14);
        }
        dc.fillRectangle(bx + 31, by + 3, 3, 12);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(w / 2 - 3, h - 64, Graphics.FONT_XTINY, battery.toString() + "%", Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawBitmap((w / 2) - 38, h - 20, WatchUi.loadResource($.Rez.Drawables.GarminLogo) as BitmapResource);
    }
}
