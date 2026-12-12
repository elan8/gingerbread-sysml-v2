package GingerbreadCooling {
    doc /* The four ways out of Monday's problem, as oven line
         * configurations. Spec42 evaluates both assertions of OvenLine for
         * each one: the line as Sam bought it cannot cool its trays, and the
         * slowed line cannot cover the daily orders. */
    private import Gingerbread::*;
    private import SI::s;

    part stillAir : OvenLine {
        doc /* As bought: no fans, a tray every four minutes. */
        attribute :>> trayInterval = 240 [s];
        attribute :>> coolingPlaces = 3;
        attribute :>> coolingTime = 1200 [s];
    }

    part slowOven : OvenLine {
        doc /* A tray every 6 minutes 40 seconds, so three places give
             * twenty minutes of cooling. */
        attribute :>> trayInterval = 400 [s];
        attribute :>> coolingPlaces = 3;
        attribute :>> coolingTime = 1200 [s];
    }

    part longerConveyor : OvenLine {
        doc /* Five places, a rebuild that takes weeks. */
        attribute :>> trayInterval = 240 [s];
        attribute :>> coolingPlaces = 5;
        attribute :>> coolingTime = 1200 [s];
    }

    part withFans : OvenLine {
        doc /* The fan section cools a tray to 25 °C in twelve minutes. */
        attribute :>> trayInterval = 240 [s];
        attribute :>> coolingPlaces = 3;
        attribute :>> coolingTime = 720 [s];
    }
}
