import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Application;
import Toybox.Lang;
import Toybox.Communications;
import Toybox.WatchUi;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
using Toybox.Math;

using Toybox.Time;
using Toybox.Time.Gregorian;

class blowberg_widgetView extends WatchUi.View {

    hidden var windData as Array = [];

    var _tides = [];
    var _windData = [];

    function initialize() {
        View.initialize();
    
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.MainLayout(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
  
        // Force a redraw
        //WatchUi.requestUpdate();
    }

        // Update the view
    function onUpdate(dc as Dc) as Void {

        var app = Application.getApp() as blowberg_widgetApp;
        if (app.hasComp) {
             var complicationsPublisher = new ComplicationsPublisher();
            complicationsPublisher.publishTideUpdates();
        }

        dc.setClip(0, 0, dc.getWidth(), dc.getHeight());
        dc.clear();

        // Load latest data from storage
        _tides = getTides();    // copy to avoid appending issues
        _windData = getWindReadings();

        // Draw
        drawTides(dc);
        drawWind(dc);
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

        
    function getWindReadings() as Array {
        var storedData = Storage.getValue("windData");
        if (storedData == null) {
            return [];
        }
        // Use instanceof Array (works for Storage objects)
        if (!(storedData instanceof Array)) {
            return [];
        }
        return storedData as Array;
    }

    function getTides() as Array {
        var storedData = Storage.getValue("tides");
        if (storedData == null) {
            return [];
        }
        if (!(storedData instanceof Array)) {
            return [];
        }
        return storedData as Array;
    }

function drawTides(dc as Dc) as Void {

    if (_tides == null || _tides.size() == 0) {
        return;
    }

    // ---- CONFIG ----
    var WINDOW_HOURS     = 36.0;   // hours shown on screen
    var BAR_AREA_H       = 45;     // max vertical bar height
    var BAR_WIDTH        = 2;      // smaller width → more bars
    var GAP_WIDTH        = 1;      // gap between bars
    var POINT_SIZE       = 4;      // red dot radius
    var MIN_BAR_HEIGHT   = 3;      // minimum bar height at low tide

    var screenW = dc.getWidth();
    var screenH = dc.getHeight();
    var bottomY = screenH;

    // ---- CURRENT TIME ----
    var now = System.getClockTime();
    var clockHour = now.hour + (now.min / 60.0);

    // ---- FIND CLOSEST TIDE TO NOW ----
    var closest = _tides[0];
    var minDiff = 999.0;
    for (var i = 0; i < _tides.size(); i++) {
        var time = _tides[i]["time"];
        var tideHourOfDay = time - (Math.floor(time / 24.0) * 24.0);
        var diff = tideHourOfDay - clockHour;
        if (diff < 0) { diff = -diff; }
        if (diff < minDiff) {
            minDiff = diff;
            closest = _tides[i];
        }
    }

    var baseDay = Math.floor(closest["time"] / 24.0);
    var currentHour = baseDay * 24.0 + clockHour;

    // ---- TIME WINDOW ----
    var halfWindow  = WINDOW_HOURS / 2.0;
    var windowStart = currentHour - halfWindow;
    var windowEnd   = currentHour + halfWindow;
    var duration    = windowEnd - windowStart;

    // ---- MIN / MAX HEIGHT (all tides) ----
    var minH = _tides[0]["height"];
    var maxH = _tides[0]["height"];
    for (var i = 1; i < _tides.size(); i++) {
        var h = _tides[i]["height"];
        if (h < minH) { minH = h; }
        if (h > maxH) { maxH = h; }
    }

    // ---- DRAW TIDE BARS ----
    dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);

    for (var x = 0; x < screenW; x += BAR_WIDTH) {

        // Map pixel to time (centered on currentHour)
        var t = windowStart + ((x + BAR_WIDTH/2.0) / screenW) * duration;

        // Find bracketing tide points (with extrapolation if before first or after last)
        var prev = _tides[0];
        var next = _tides[1];  // safe default

        if (t >= _tides[_tides.size()-1]["time"]) {
            prev = _tides[_tides.size()-2];
            next = _tides[_tides.size()-1];
        } 
        else if (t > _tides[0]["time"]) {
            for (var i = 0; i < _tides.size() - 1; i++) {
                if (t >= _tides[i]["time"] && t <= _tides[i+1]["time"]) {
                    prev = _tides[i];
                    next = _tides[i+1];
                    break;
                }
            }
        }

        // Cosine interpolation for smooth wave
        var factor = 0.0;
        if (next["time"] != prev["time"]) {
            factor = (t - prev["time"]) / (next["time"] - prev["time"]);
        }
        var cosFactor = (1 - Math.cos(factor * Math.PI)) / 2.0;
        var height = prev["height"] * (1 - cosFactor) + next["height"] * cosFactor;

        // Normalize height and apply minimum bar height
        var norm = 0.0;
        if (maxH != minH) {
            norm = (height - minH) / (maxH - minH);
        }
            var barH = norm * BAR_AREA_H;
            if (barH < MIN_BAR_HEIGHT) {
                barH = MIN_BAR_HEIGHT;
            }

            // Ensure the bottom is at bottomY
            var y = bottomY - barH;

            // Round coordinates to integer
            y = Math.floor(y);
            barH = Math.ceil(bottomY - y);

        var centerX = screenW / 2;

        // Inside the loop for each bar:
        // Compute the bar index of the "now" bar
        var nowBarIndex = (screenW / 2) / BAR_WIDTH;

        // Inside the loop
        var currentBarIndex = x / BAR_WIDTH;
        if (currentBarIndex == nowBarIndex) {
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        } else {
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        }

        // Draw the bar
        dc.fillRectangle(x, y, BAR_WIDTH - GAP_WIDTH, barH);

        // Draw vertical bar
        //dc.fillRectangle(x, y, BAR_WIDTH - GAP_WIDTH, barH);
    }

    // ---- DRAW ORIGINAL DATA POINTS AS RED DOTS ----
    dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
    for (var i = 0; i < _tides.size(); i++) {
        var t = _tides[i];
        var x = ((t["time"] - windowStart) / duration) * screenW;

        var norm = 0.0;
        if (maxH != minH) {
            norm = (t["height"] - minH) / (maxH - minH);
        }
        var barH = norm * BAR_AREA_H;
        if (barH < MIN_BAR_HEIGHT) {
            barH = MIN_BAR_HEIGHT;
        }
        var y = (bottomY - barH) + 2;

        //dc.fillCircle(x, y, POINT_SIZE);
    }

    // ---- NOW LINE (CENTERED) ----
    var centerX = screenW / 2;
    dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
    //dc.drawLine(centerX, bottomY - BAR_AREA_H, centerX, bottomY);
}

function interpCos(a as Float, b as Float, t as Float) as Float {
    var mu = (1 - Math.cos(t * Math.PI)) / 2;
    return (a * (1 - mu) + b * mu);
}


function drawWind(dc as Dc) as Void {

      var windReadings = _windData;

      /*
      var testWindReadings = [
                {
                    "avg"  => 12.3,
                    "low"  => 8.1,
                    "high" => 15.6,
                    "dir"  => "NW",
                    "time" => "10:15"
                },
                {
                    "avg"  => 11.8,
                    "low"  => 7.4,
                    "high" => 13.2,
                    "dir"  => "W",
                    "time" => "10:30"
                },
                {
                    "avg"  => 10.2,
                    "low"  => 6.2,
                    "high" => 11.9,
                    "dir"  => "NNW",
                    "time" => "10:45"
                }
            ];
    */
    windReadings = windReadings;


    if (windReadings.size() == 0) {


    } else {

for (var i = 0; i < windReadings.size(); i++) {

    var reading = windReadings[i];
    var avg = reading["avg"];   // Number
    var dir = reading["dir"];   // String

    var textX = (dc.getWidth() / 2) - 30;
    var textY = (dc.getHeight() / 2);
    var lineHeight = 26;
    var dirOffset = 60;

    // Format number (this is the ONLY supported way)

    // Draw average
    dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
    dc.drawText(
        textX,
        textY + (i * lineHeight),
        Graphics.FONT_MEDIUM,
        avg,
        Graphics.TEXT_JUSTIFY_LEFT
    );

    // Draw direction
    dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);
    dc.drawText(
        textX + dirOffset,
        textY + (i * lineHeight),
        Graphics.FONT_MEDIUM,
        dir,
        Graphics.TEXT_JUSTIFY_LEFT
        
    );
}
  }
}
}