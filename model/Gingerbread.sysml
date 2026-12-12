package Gingerbread {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;
    private import GingerbreadProcess::*;
    private import RequirementDerivation::*;

    item def MarketOrder { attribute cookies : Integer; }
    item def DoughBatch;
    item def IcingSupply;

    item def Tray {
        attribute cookies : Integer = 24;
        attribute maxCookieSurfaceTemperature : ThermodynamicTemperatureValue {
            doc /* Highest of the surface temperatures measured for every
                 * cookie on this tray at the icing machine's infeed. */
        }
    }
    item def CutTray :> Tray;
    item def BakedTray :> Tray;
    item def IcedTray :> Tray;
    item def PackedTray :> Tray;

    port def TrayOut {
        out item tray : Tray;
    }

    interface def TrayHandoff {
        doc /* The arrow on the back of the envelope, written down. The tray
             * that crosses it carries the property nobody wrote down at
             * first: the highest cookie surface temperature on the tray. */
        end ovenLine : TrayOut;
        end icingMachine : ~TrayOut;
        flow of Tray from ovenLine.tray to icingMachine.tray;
    }

    port def FinishedTrays { out item tray : IcedTray; }
    port def OrderInput { in item order : MarketOrder; }
    port def MaterialsInput {
        in item dough : DoughBatch;
        in item icing : IcingSupply;
    }

    part def LineSpecification {
        doc /* The agreed values of the line, as signed in the envelope,
             * version two. */
        attribute cookiesPerTray : Integer;
        attribute trayInterval : DurationValue;
        attribute bakeTime : DurationValue;
        attribute ovenTemperature : ThermodynamicTemperatureValue;
        attribute coolingPlaces : Integer;
        attribute coolingTimeStillAir : DurationValue;
        attribute coolingTimeWithFans : DurationValue;
        attribute icingTime : DurationValue;
        attribute setTime : DurationValue;
        attribute readyToIce : ThermodynamicTemperatureValue;
        attribute dailyCookies : Integer;
        attribute requiredTraysPerShift : Integer;
        attribute shiftLength : DurationValue;
        assert constraint minimumWholeTrayCount {
            (requiredTraysPerShift - 1) * cookiesPerTray < dailyCookies and
            requiredTraysPerShift * cookiesPerTray >= dailyCookies
        }
    }

    part lineSpec : LineSpecification {
        attribute :>> cookiesPerTray = 24;
        attribute :>> trayInterval = 240 [s];
        attribute :>> bakeTime = 600 [s];
        attribute :>> ovenTemperature = 175 ['°C_abs'];
        attribute :>> coolingPlaces = 3;
        attribute :>> coolingTimeStillAir = 1200 [s];
        attribute :>> coolingTimeWithFans = 720 [s];
        attribute :>> icingTime = 192 [s];
        attribute :>> setTime = 3600 [s];
        attribute :>> readyToIce = 25 ['°C_abs'];
        attribute :>> dailyCookies = 2500;
        attribute :>> requiredTraysPerShift = 105;
        attribute :>> shiftLength = 28800 [s];
    }

    part def SheeterAndCutter;
    part def TunnelOven;
    part def CoolingConveyor {
        doc /* Moves baked trays from the oven to the icing machine. A tray
             * stays on it for its number of places times the time between
             * trays. */
        attribute places : Integer;
    }
    part def FanSection {
        doc /* Forced-air cooling over the cooling conveyor. Offered as an
             * option in Hearth's quote, crossed out, and fitted after the
             * first joint run. */
    }
    part def InfeedStop;
    part def InfeedThermometer {
        doc /* Scan each cookie surface and report the highest temperature
             * on the tray. Repeat the scan when a tray is held. */
    }
    part def IcingHead;

    part def OvenLine {
        doc /* Hearth Workshop sheets and cuts the dough, bakes the trays and
             * cools them on the way to the handoff. */
        attribute trayInterval : DurationValue;
        attribute coolingPlaces : Integer;
        attribute coolingTime : DurationValue;
        assert constraint coolingFits { coolingPlaces * trayInterval >= coolingTime }
        assert constraint coversDailyOrders {
            lineSpec.shiftLength >= lineSpec.requiredTraysPerShift * trayInterval
        }
        port outlet : TrayOut;
        part sheeterAndCutter : SheeterAndCutter;
        part oven : TunnelOven;
        part cooling : CoolingConveyor {
            attribute :>> places = coolingPlaces;
        }
        part fans : FanSection[0..1];
        perform action prepareTray : PrepareCooledTray;
        bind outlet.tray = prepareTray.cooled;
        allocate prepareTray.sheetAndCut to sheeterAndCutter;
        allocate prepareTray.bake to oven;
        allocate prepareTray.cool to cooling;
    }

    part def IcingMachine {
        doc /* Sugar & Snow pipes two eyes, a smile and three buttons on every
             * gingerbread man in royal icing. It scans every cookie as its
             * tray comes in and holds the tray if any cookie is too warm. */
        port intake : ~TrayOut;
        port outlet : FinishedTrays;
        part stop : InfeedStop;
        part thermometer : InfeedThermometer;
        part head : IcingHead;
        perform action iceTray : IceCooledTray;
        bind intake.tray = iceTray.cooled;
        bind outlet.tray = iceTray.iced;
        allocate iceTray.measure to thermometer;
        allocate iceTray.holdUntilCooled to stop;
        allocate iceTray.pipeIcing to head;
    }

    part def ProductionLine {
        port orders : OrderInput;
        port materials : MaterialsInput;
        port finished : FinishedTrays;
        part ovenLine : OvenLine {
            attribute :>> trayInterval = lineSpec.trayInterval;
            attribute :>> coolingPlaces = lineSpec.coolingPlaces;
            attribute :>> coolingTime = lineSpec.coolingTimeWithFans;
            part :>> fans[1];
        }
        part icingMachine : IcingMachine;
        interface handoff : TrayHandoff
            connect ovenLine ::> ovenLine.outlet to icingMachine ::> icingMachine.intake {
            doc /* Hearth owns the tray until it enters the icing machine.
                 * Sugar & Snow measures it there and ices it only when it
                 * is cooled, as IF-01 defines. */
        }
        perform action makeGingerbread : MakeGingerbread;
        bind makeGingerbread.dough = materials.dough;
        bind makeGingerbread.icing = materials.icing;
        bind finished.tray = makeGingerbread.iced;
        allocate makeGingerbread.prepare to ovenLine;
        allocate makeGingerbread.ice to icingMachine;
    }

    part line : ProductionLine;

    requirement <'CR-01'> TreeLightingPromise {
        subject line : ProductionLine;
        doc /* On live television, Sam Bennett promised every child in
             * Hollybell an iced gingerbread man when the Christmas tree
             * lights up on the green: 96 cookies, four trays of 24, on the
             * table at five o'clock with their icing set. */
    }

    requirement <'CR-02'> DailyOrders {
        subject line : ProductionLine;
        doc /* Since the national prize, orders run to 2,500 cookies a day,
             * made in one eight-hour shift, from the Monday after the tree
             * lighting. */
    }

    requirement <'SR-01'> TrayRate {
        subject line : ProductionLine;
        doc /* Deliver at least 105 complete trays of 24 iced gingerbread men
             * per eight-hour shift to cover the daily order of 2,500. */
        require constraint {
            lineSpec.shiftLength >= lineSpec.requiredTraysPerShift * lineSpec.trayInterval
        }
    }

    requirement <'SR-02'> CoolingFitsTheConveyor {
        subject ovenLine : OvenLine;
        doc /* Every tray reaches the icing machine cooled, as IF-01 defines,
             * at the tray rate of SR-01: the time a tray spends on the
             * cooling conveyor is at least the time it needs to cool. */
        require constraint { lineSpec.coolingPlaces * lineSpec.trayInterval >= lineSpec.coolingTimeWithFans }
    }

    requirement <'SR-03'> IceOnlyCooledTrays {
        subject icingMachine : IcingMachine;
        doc /* Scan the surface of every cookie at the icing machine's infeed.
             * Hold a warm tray and scan it again before release. Ice only
             * when all cookies meet IF-01. */
    }

    requirement <'SR-04'> SetBeforePacking {
        subject line : ProductionLine;
        doc /* Let the royal icing set for an hour before trays are stacked
             * or packed. */
    }

    requirement <'IF-01'> CooledMeansReadyToIce {
        doc /* The highest cookie surface temperature on the tray, measured
             * at the icing machine's infeed, is at most 25 °C. */
        subject tray : Tray;
        require constraint { tray.maxCookieSurfaceTemperature <= lineSpec.readyToIce }
    }

    #derivation connection OrderNeed {
        end #original ::> DailyOrders;
        end #derive ::> TrayRate;
        end #derive ::> CoolingFitsTheConveyor;
    }
    #derivation connection PromiseNeed {
        end #original ::> TreeLightingPromise;
        end #derive ::> IceOnlyCooledTrays;
        end #derive ::> SetBeforePacking;
    }
    #derivation connection HandoffNeed {
        end #original ::> IceOnlyCooledTrays;
        end #derive ::> CooledMeansReadyToIce;
    }

    satisfy TrayRate by line;
    satisfy CoolingFitsTheConveyor by line.ovenLine;
    satisfy IceOnlyCooledTrays by line.icingMachine;
    satisfy SetBeforePacking by line;
}
