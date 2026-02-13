import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Communications;

class ComplicationsPublisher {

    var hasComp=false;

    function publishWindUpdates() {

        var windData = Storage.getValue("windData");
        if (windData != null) {
            var windDataString = windDataToString(windData);
            System.println("publish wind data "+ windDataString);
            Complications.updateComplication(0, { :value => windDataString });
        }
    }

    function publishTideUpdates() {

        var tideData = Storage.getValue("tides");
        if (tideData != null) {
            var tideDataString = tidesToString(tideData);
            System.println("publish tide data "+ tideDataString);
            Complications.updateComplication(1, { :value => tideDataString });
        }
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
}
