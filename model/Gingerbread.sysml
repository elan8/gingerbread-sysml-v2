package Gingerbread {
    private import ScalarValues::*;
    private import SI::mm;
    private import SI::s;
    private import ISQ::DurationValue;
    private import ISQ::LengthValue;
    private import GingerbreadProcess::*;
    private import RequirementDerivation::*;

    item def MarketOrder { attribute requiredTrays : Integer; }
    item def DoughBatch;
    item def DoughSheet;
    item def IcingSupply;
    item def OperatorCommand;
    item def MachineStatus;

    item def Tray {
        attribute trayId : Integer;
        attribute cookieCount : Integer;
    }

    item def EmptyTray :> Tray;
    item def UnbakedTray :> Tray;
    item def BakedTray :> Tray;
    item def CooledTray :> BakedTray;
    item def DecoratedTray :> Tray;

    item def HandoffMessage { attribute trayId : Integer; }
    item def ReserveSlot :> HandoffMessage;
    item def TrayArrived :> HandoffMessage;
    item def PauseDecorator :> OperatorCommand;
    item def ResumeDecorator :> OperatorCommand;
    item def SlotReserved :> HandoffMessage { attribute slotId : Integer; }
    item def TrayAccepted :> HandoffMessage;

    port def TrayHandoff {
        out item tray : CooledTray;
        out item reserve : ReserveSlot;
        out item arrived : TrayArrived;
        in item reserved : SlotReserved;
        in item accepted : TrayAccepted;
    }

    interface def TrayHandoffInterface {
        doc /* The arrow on the back of the envelope, written down.
             * Hearth asks for a place before it bakes, Sugar & Snow grants
             * it, the cooled tray and its arrival notice cross together,
             * and the decorator answers with exactly one acceptance. */
        end bakerSide : TrayHandoff;
        end decoratorSide : ~TrayHandoff;
        flow of ReserveSlot from bakerSide.reserve to decoratorSide.reserve;
        flow of SlotReserved from decoratorSide.reserved to bakerSide.reserved;
        flow of CooledTray from bakerSide.tray to decoratorSide.tray;
        flow of TrayArrived from bakerSide.arrived to decoratorSide.arrived;
        flow of TrayAccepted from decoratorSide.accepted to bakerSide.accepted;
    }

    port def FinishedTrays { out item tray : DecoratedTray; }
    port def OrderInput { in item order : MarketOrder; }
    port def MaterialsInput {
        in item dough : DoughBatch;
        in item emptyTray : EmptyTray;
        in item icing : IcingSupply;
    }
    port def OperatorInterface {
        in item command : OperatorCommand;
        out item status : MachineStatus;
    }

    part def HandoffSpecification {
        attribute trayLength : LengthValue;
        attribute trayWidth : LengthValue;
        attribute cookiesPerTray : Integer;
        attribute stagingPlaces : Integer;
        attribute bakingInterval : DurationValue;
        attribute decoratingTime : DurationValue;
        attribute openingOrderTrays : Integer;
        attribute rehearsalCutoff : DurationValue;
    }

    part rehearsalSpec : HandoffSpecification {
        attribute :>> trayLength = 300 [mm];
        attribute :>> trayWidth = 200 [mm];
        attribute :>> cookiesPerTray = 24;
        attribute :>> stagingPlaces = 2;
        attribute :>> bakingInterval = 240 [s];
        attribute :>> decoratingTime = 192 [s];
        attribute :>> openingOrderTrays = 4;
        attribute :>> rehearsalCutoff = 1500 [s];
    }

    part def DoughSheeter;
    part def CutterAndTrayLoader;
    part def BatchOven;
    part def CoolingConveyor;
    part def BakeryController;
    part def TrayIntakeGuide;
    part def AccumulationConveyor {
        doc /* Independently stopped, single-tray conveyor zones in FIFO
             * order. A zone is available only when empty and unreserved.
             * The icing head and the upstream discharge are outside this
             * buffer. */
        attribute positions : Integer;
    }
    part def IcingStation;
    part def FinishInspectionStation;

    part def BakingMachine {
        doc /* Hearth Workshop cuts and bakes the figures, cools the trays
             * and presents them to the shared handoff. */
        port outlet : TrayHandoff;
        port operator : OperatorInterface;
        part sheeter : DoughSheeter;
        part cutterAndLoader : CutterAndTrayLoader;
        part oven : BatchOven;
        part cooling : CoolingConveyor;
        part bakeController : BakeryController;
        perform action prepareTray : PrepareCooledTray;
        bind outlet.tray = prepareTray.cooled;
        bind outlet.reserved = prepareTray.grant;
        allocate prepareTray.sheetDough to sheeter;
        allocate prepareTray.cutAndLoad to cutterAndLoader;
        allocate prepareTray.commitBake to oven;
        allocate prepareTray.commitBake to bakeController;
        allocate prepareTray.coolOnConveyor to cooling;
        allocate prepareTray.verifyReadyForIcing to bakeController;
    }

    part def DecoratingMachine {
        doc /* Sugar & Snow owns the accumulation conveyor and icing head.
             * It accepts cooled trays, then pipes and checks the icing
             * before presenting the result. */
        port intake : ~TrayHandoff;
        port outlet : FinishedTrays;
        port operator : OperatorInterface;
        part guide : TrayIntakeGuide;
        part bufferConveyor : AccumulationConveyor {
            attribute :>> positions = rehearsalSpec.stagingPlaces;
        }
        part icingHead : IcingStation;
        part inspection : FinishInspectionStation;
        part slotController : GingerbreadControl::HandoffController;
        perform action decorateTray : DecorateAndInspectTray;
        perform action recover : RecoverFromIcingPause;
        bind intake.tray = decorateTray.cooled;
        bind intake.reserved = decorateTray.grant;
        bind intake.accepted = decorateTray.accepted;
        bind outlet.tray = decorateTray.saleable;
        allocate decorateTray.checkIdentityAndOrientation to guide;
        allocate decorateTray.holdForCorrection to guide;
        allocate decorateTray.stageAndAcknowledge to bufferConveyor;
        allocate decorateTray.stageAndAcknowledge to slotController;
        allocate decorateTray.indexAtIcingHead to icingHead;
        allocate decorateTray.pipeIcing to icingHead;
        allocate decorateTray.inspectFinish to inspection;
        allocate recover.freezeNewGrants to slotController;
        allocate recover.clearNozzle to icingHead;
        allocate recover.checkIcingAndReconcileTrayIds to slotController;
        allocate recover.resumeAndRestoreGrants to slotController;
    }

    part def DemonstrationLine {
        port orders : OrderInput;
        port materials : MaterialsInput;
        port finished : FinishedTrays;
        part baker : BakingMachine;
        part decorator : DecoratingMachine;
        ref part handoffSpec = rehearsalSpec;
        interface <'IF-01'> handoff : TrayHandoffInterface
            connect bakerSide ::> baker.outlet to decoratorSide ::> decorator.intake {
            doc /* Automatic transfer from the baker's cooling conveyor to
                 * the decorator's buffer conveyor. A full buffer prevents
                 * admission at the boundary. The slot grant and acceptance
                 * notice coordinate tray movement and custody. */
        }
        perform action makeTray : ProduceTrayWithBothMachines;
        bind makeTray.order = orders.order;
        bind makeTray.dough = materials.dough;
        bind makeTray.emptyTray = materials.emptyTray;
        bind makeTray.icing = materials.icing;
        bind makeTray.requestSlot.request = baker.outlet.reserve;
        bind makeTray.grantSlot.request = decorator.intake.reserve;
        bind makeTray.grantSlot.grant = decorator.intake.reserved;
        bind makeTray.bakeAndCool.cooled = baker.outlet.tray;
        bind makeTray.decorateAndInspect.cooled = decorator.intake.tray;
        bind makeTray.decorateAndInspect.accepted = decorator.intake.accepted;
        bind makeTray.decorateAndInspect.saleable = decorator.outlet.tray;
        bind finished.tray = makeTray.finished;
        allocate makeTray.requestSlot to baker.bakeController;
        allocate makeTray.grantSlot to decorator.slotController;
        allocate makeTray.bakeAndCool to baker;
        allocate makeTray.decorateAndInspect to decorator;
        allocate makeTray.releaseForMarket to decorator;
    }

    part demonstration : DemonstrationLine;

    requirement <'CR-01'> TreeLightingPromise {
        subject line : DemonstrationLine;
        doc /* On live television, Sam Bennett promised every child in
             * Hollybell a gingerbread cookie at the Christmas tree lighting.
             * The line must release four trays of correctly iced cookies
             * within 25 minutes of the first cooled tray reaching the handoff. */
    }

    requirement <'CR-02'> RecoverableShow {
        subject line : DemonstrationLine;
        doc /* The workshops need to pause icing and resume the demonstration
             * with every committed tray accounted for. */
    }

    requirement <'CR-03'> PrizeDemand {
        subject line : DemonstrationLine;
        doc /* Since the national prize, orders run to 2,500 figures a day.
             * Over one eight-hour shift, the line's nominal rate must cover
             * that demand. This is the spreadsheet check: it says nothing
             * about pauses or queues. */
        attribute dailyFigures : Integer = 2500;
        attribute shiftLength : DurationValue = 28800 [s];
        require constraint {
            rehearsalSpec.cookiesPerTray * shiftLength >= dailyFigures * rehearsalSpec.bakingInterval
        }
    }

    requirement <'SR-01'> DemonstrationOutput {
        subject line : DemonstrationLine;
        doc /* Complete four trays, each planned for 24 figures, by the
             * inclusive 25-minute cutoff in the reference rehearsal. */
        attribute requiredTrays : Integer = rehearsalSpec.openingOrderTrays;
        attribute cutoff : DurationValue = rehearsalSpec.rehearsalCutoff;
        attribute completedTraysByCutoff : Integer {
            doc /* Count decoration completions at or before cutoff in the
                 * tray-flow simulation. Check physical finish separately. */
        }
        require constraint { completedTraysByCutoff >= requiredTrays }
    }

    requirement <'SR-02'> ProtectedCapacity {
        subject controller : GingerbreadControl::HandoffController;
        doc /* Grant a staging reservation only while a place is free and
             * icing is running. Preserve outstanding reservations when
             * decorating pauses. Hearth commits a bake only against a grant. */
    }

    requirement <'SR-03'> SingleAcceptance {
        subject controller : GingerbreadControl::HandoffController;
        doc /* Acknowledge a committed tray once. Repeating its arrival after
             * a pause shall leave its acceptance count unchanged. */
    }

    requirement <'SR-04'> VerifyTrayPresentation {
        subject line : DemonstrationLine;
        doc /* Verify the tray identity and leading edge against the grant
             * before accepting it. Retain the grant while a reversible
             * presentation error is corrected. */
    }

    requirement <'SR-05'> CheckBeforeRelease {
        subject line : DemonstrationLine;
        doc /* Release only trays that pass the agreed icing and breakage
             * checks. Identify held trays and record their disposition. */
    }

    #derivation connection OutputNeed {
        end #original ::> TreeLightingPromise;
        end #derive ::> DemonstrationOutput;
        end #derive ::> CheckBeforeRelease;
    }
    #derivation connection PauseNeed {
        end #original ::> RecoverableShow;
        end #derive ::> ProtectedCapacity;
        end #derive ::> SingleAcceptance;
        end #derive ::> VerifyTrayPresentation;
    }

    satisfy PrizeDemand by demonstration;
    satisfy DemonstrationOutput by demonstration;
    satisfy VerifyTrayPresentation by demonstration;
    satisfy CheckBeforeRelease by demonstration;
    satisfy ProtectedCapacity by demonstration.decorator.slotController;
    satisfy SingleAcceptance by demonstration.decorator.slotController;
}
