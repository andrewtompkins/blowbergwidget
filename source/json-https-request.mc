import Toybox.System;
import Toybox.Communications;
import Toybox.Lang;

(:background)
class BlowbergWebService {


    function makeRequest(url as String, parameters as Dictionary, callback as Method) as Void {
        
        var options = {                                             // set the options
            :method => Communications.HTTP_REQUEST_METHOD_GET,      // set HTTP method
            :headers => {                                           // set headers
            "Content-Type" => Communications.REQUEST_CONTENT_TYPE_JSON},
            // set response type
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };

        //var responseCallback = method(:onReceive);                  // set responseCallback to
        // onReceive() method
        // Make the Communications.makeWebRequest() call
        Communications.makeWebRequest(url, parameters, options, callback);
    }
}