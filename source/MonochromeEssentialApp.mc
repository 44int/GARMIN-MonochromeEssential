using Toybox.Application;
using Toybox.WatchUi;

class MonochromeEssentialApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [ new MonochromeEssentialView() ];
    }
}
