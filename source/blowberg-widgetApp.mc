import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Communications;

//(:background)
class blowberg_widgetApp extends Application.AppBase {

    var hasComp = false;

    function initialize() {
        AppBase.initialize();

        hasComp=(Toybox has :Complications);
        
        ///if(Background.getTemporalEventRegisteredTime() == null) {
        //    Background.registerForTemporalEvent(new Time.Duration(10 * 60));
        //}
    }

    function phoneMessageCallback(msg as PhoneAppMessage) as Void {
        var data = msg.data; // Dictionary sent from Android

        if (data == null) {
            return;
        }

            // Make sure it's a dictionary
        if (!(data instanceof Dictionary)) {
            System.println("Message data is not a Dictionary, ignoring");
            return;
        }

        if (data.hasKey("windReadings")) {
            var windData = data["windReadings"];
            Storage.setValue("windData", windData);
            WatchUi.requestUpdate();
            var complicationsPublisher = new ComplicationsPublisher();
            complicationsPublisher.publishWindUpdates();
        }

        if (data.hasKey("tides")) {
            //var tideString = data["tideData"] as String;
            //var tidePoints = parseTideString(tideString);
            //Storage.setValue("tides", tidePoints);
            var tideData = data["tides"];
            Storage.setValue("tides", tideData);
            WatchUi.requestUpdate();
            var complicationsPublisher = new ComplicationsPublisher();
            complicationsPublisher.publishTideUpdates();
        }
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {

    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    function onBackgroundData(data) {

        //WatchUi.requestUpdate();
    }    

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        //Background.registerForTemporalEvent(new Time.Duration(10 * 60));
        return [ new blowberg_widgetView() ];
    }   

    
    function getGlanceView() {
        //Background.registerForTemporalEvent(new Time.Duration(10 * 60));
        return [ new blowberg_widgetGlanceView() ];
    }

    function getServiceDelegate(){  
        return [new CompPubServiceDelegate()];
    }    
}

function getApp() as blowberg_widgetApp {
    return Application.getApp() as blowberg_widgetApp;
}