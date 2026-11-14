package vn.trolymuavu.app

import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

/**
 * Home screen widget (idea doc §7.3, design doc §8.11).
 * Keep this class name: Flutter asks the widget to redraw by this name (home_widget_bridge.dart).
 */
class TroLyWidgetProvider : HomeWidgetGlanceWidgetReceiver<TroLyWidget>() {
    override val glanceAppWidget = TroLyWidget()
}
