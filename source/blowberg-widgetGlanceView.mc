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

(:glance)
class blowberg_widgetGlanceView extends WatchUi.GlanceView
{
	var width,height;
	
	var fontTitle=Graphics.FONT_GLANCE;
	var fontData=Graphics.FONT_GLANCE_NUMBER;
	
    function initialize() {
        GlanceView.initialize();             	         
    }
    
    function onLayout(dc) {
    	width=dc.getWidth();
    	height=dc.getHeight();
    }
    
    function onUpdate(dc) {
		dc.setColor(Graphics.COLOR_BLACK,Graphics.COLOR_BLACK);
		dc.clear();
		dc.setColor(Graphics.COLOR_WHITE,Graphics.COLOR_TRANSPARENT);
		dc.drawText(width/2,height/2,fontTitle,"Blowberg",Graphics.TEXT_JUSTIFY_CENTER|Graphics.TEXT_JUSTIFY_VCENTER);
    }   
}