import Toybox.System;
import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Communications;
using Toybox.Time.Gregorian as Calendar;

(:background)
class CompPubServiceDelegate extends Toybox.System.ServiceDelegate {
	
    var macwindUrl = "https://mac-wind.appspot.com/data/15min.json";
    var tidesUrl = "https://www.tide-forecast.com/osm/points_of_interest.json?bbox=17.251281738281254,-34.34343606848294,19.580383300781254,-33.45435978951701";
    const LAST_TIDES_FETCH_KEY = "lastTidesFetchDay";

	function initialize() {
        System.ServiceDelegate.initialize();

                // Register ONCE for 10-minute wakeups
        if (Background.getTemporalEventRegisteredTime() == null) {
            Background.registerForTemporalEvent(new Time.Duration(10 * 60));
        }

                    //var tidesData = Storage.getValue(("tides"));

            //var tidesString = tidesToString(tidesData);
            //println(tidesString);

        //Communications.registerForPhoneAppMessages(method(:phoneMessageCallback));
    }

    function onTemporalEvent() {

        var webService = new BlowbergWebService();
        webService.makeRequest(macwindUrl, {}, method(:macwindResponseCallback));

        //var complicationsPublisher = new ComplicationsPublisher();

        /*

        var windData = Storage.getValue("windData");
        if (windData != null) {
            var windDataString = windDataToString(windData);
            System.println("publish wind data "+ windDataString);
            Complications.updateComplication(0, { :value => windDataString });
        }

        var tideData = Storage.getValue("tides");
        if (tideData != null) {
            var tideDataString = tidesToString(tideData);
            System.println("publish tide data "+ tideDataString);
            Complications.updateComplication(1, { :value => tideDataString });
        }
    
        */
        //WatchUi.requestUpdate();
        //System.exit();
    }

    function tidesToString(tides as Array) as String {
        var result = "";
        for (var i = 0; i < tides.size(); i += 1) {
            var tide = tides[i];
            var itemStr = tide["time"].toString() + "," + tide["height"].toString();
            if (i < tides.size() - 1) {
                itemStr += "|";
            }
            result += itemStr;
        }
        return result;
    }

    function windDataToString(windData as Array) as String {
        var result = "";

        for (var i = 0; i < windData.size(); i += 1) {
            var windReading = windData[i];
            // Convert each wind reading object to a string "avg,dir"
            var itemStr = windReading["avg"] + "," + windReading["dir"];

            if (i < windData.size() - 1) {
                itemStr += "|";
            }
            result += itemStr;
        }
        return result;
        
    }

    function macwindResponseCallback(responseCode as Number, data as Array<Dictionary>?) as Void {
        if (responseCode == 200) {

            //println(data);

            var string = "";


            var top3 = [];

            if (data.size() > 3) {
                for (var i = 0; i < 3 && i < data.size(); i++) {

                    var item = data[i];
                    var avg = item["avg"];
                    var dir = item["dir"];

                    string += avg + "," + dir;

                    if (i < 2) {
                        string += "|";
                    }

                    top3.add(item);
                }

                Complications.updateComplication(0, { :value => string });
            }

            if (shouldFetchTides()) {
                var webService = new BlowbergWebService();
                webService.makeRequest(tidesUrl, {}, method(:tidesCallback));
            } else {
                Background.exit({});
            }

        } else {
            System.println("Response: " + responseCode);            // print response code
            Background.exit({});
        }


    }

    function tidesCallback(responseCode as Number, data as Dictionary?) as Void {
        if (responseCode == 200) {

            var tidesString = getTidesDataFromResponse(data);

            //var tidesData = Storage.getValue(("tides"));
            //var tidesString = tidesToString(tidesData);
            println(tidesString);
            Complications.updateComplication(1, { :value => tidesString });

            Background.exit({});

        } else {
            System.println("Response: " + responseCode);
            Background.exit({});
        }
    }

    function shouldFetchTides() as Boolean {
        var today = getTodayString();
        var lastFetch = Storage.getValue(LAST_TIDES_FETCH_KEY);

        if (lastFetch == null || !lastFetch.equals(today)) {
            Storage.setValue(LAST_TIDES_FETCH_KEY, today);
            return true;
        }
        return false;
    }


    function decimalHoursSinceDayStart(dayStr as String, timeStr as String) as Float {
        // Parse the time string to decimal hours (0–24)
        return parseTimeToDecimal(timeStr); // no timestamp needed
    }

    function getTodayString() as String {
        var now  = Time.now();
        var info = Calendar.info(now, Time.FORMAT_SHORT);
        return info.year + "-" + pad2(info.month) + "-" + pad2(info.day);
    }

    function pad2(n as Number) as String {
        if (n < 10) {return "0" + n;}
        return "" + n;
    }

    function parseTimeToDecimal(timeStr as String) as Float {
        // Input examples: " 7:51AM", "10:06PM"

        // 1. Remove leading space if it exists
        if (timeStr.substring(0, 1).equals(" ")) {
            timeStr = timeStr.substring(1, timeStr.length());
        }

        var colon = timeStr.find(":");

        if (colon == null) {
            return 0.0; // invalid format fallback
        }

        // 3. Extract hour
        var hourStr = timeStr.substring(0, colon);
        var hour = hourStr.toNumber();

        // 4. Extract minute
        var minStr = timeStr.substring(colon + 1, colon + 3);
        var min = minStr.toNumber();

        // 5. AM/PM
        var isPM = timeStr.find("PM") != null;
        var isAM = timeStr.find("AM") != null;

        if (isPM && hour != 12) {
            hour += 12;
        } else if (isAM && hour == 12) {
            hour = 0;
        }   

        return hour + (min / 60.0);
    }

    function getTidesDataFromResponse(data as Dictionary) as String {

        var loc  = data["locations"][0];
        var days = loc["days"];

        var parts = [];

        // Get today's date
        var now = Time.now();
        var time = Calendar.info(now, Time.FORMAT_SHORT);

        var todayStr = time.year + "-" + pad2(time.month) + "-" + pad2(time.day);

        var todayIndex = -1;

        // Find today in days array
        for (var i = 0; i < days.size(); i ++) {
            if (days[i]["date"].equals(todayStr)) {
                todayIndex = i;
                break;
            }
        }

        if (todayIndex == -1) {
            return ""; // no data for today
        }

        // --- add last tide from yesterday, if available ---
        if (todayIndex > 0) {
            var yesterdayTides = days[todayIndex - 1]["tides"];
            if (yesterdayTides.size() > 0) {
                var lastYesterday = yesterdayTides[yesterdayTides.size() - 1];
                var x = parseTimeToDecimal(lastYesterday["time"]) - 24;
                var y = lastYesterday["height"];
                parts.add(floatToString6(x) + "," + floatToString6(y));
            }
        }

        // --- add all tides from today ---
        var todayTides = days[todayIndex]["tides"];
        for (var i = 0; i < todayTides.size(); i += 1) {
            var t = todayTides[i];
            var x = parseTimeToDecimal(todayTides[i]["time"]);
            var y = t["height"];
            parts.add(floatToString6(x) + "," + floatToString6(y));
        }

        // --- add first tide from tomorrow, if available ---
        if (todayIndex + 1 < days.size()) {
            var tomorrowTides = days[todayIndex + 1]["tides"];
            if (tomorrowTides.size() > 0) {
                var firstTomorrow = tomorrowTides[0];
                var x = parseTimeToDecimal(firstTomorrow["time"]) + 24;
                var y = firstTomorrow["height"];
                parts.add(floatToString6(x) + "," + floatToString6(y));
            }
        }


        // --- join manually ---
        var result = "";
        for (var i = 0; i < parts.size(); i += 1) {
            if (i > 0) {result += "|";}
            result += parts[i];
        }

        return result;
    }

    function floatToString6(f as Float) as String {
        // Round to 6 decimals
        var n = Math.round(f * 1000000) / 1000000.0;
        var s = "" + n;

        // Ensure at least one decimal point
        var hasDot = false;
        for (var i = 0; i < s.length(); i += 1) {
            if (s.substring(i, 1).equals(".")) {
                hasDot = true;
                break;
            }
        }
        if (!hasDot) {
            s += ".0";
        }

        // Count decimals
        var dotIndex = -1;
        for (var i = 0; i < s.length(); i += 1) {
            if (s.substring(i, 1).equals(".")) {
                dotIndex = i;
                break;
            }
        }

        var decimals = 0;
        if (dotIndex >= 0) {
            decimals = s.length() - dotIndex - 1;
        }

        // Pad to 6 decimals
        while (decimals < 6) {
            s += "0";
            decimals += 1;
        }

        return s;
    }


    function splitString(s as String, delimiter as String) as Array {
        var result = [] as Array<String>;
        var segment = "";

        var chars = s.toCharArray();
        var delimChar = delimiter.toCharArray()[0];

        for (var i = 0; i < chars.size(); i++) {
            if (chars[i] == delimChar) {
                result.add(segment);
                segment = "";
            } else {
                segment += chars[i]; // Monkey C automatically converts char code to string
            }
        }

        // add the last segment
        result.add(segment);

        return result;
    }

}