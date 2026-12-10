package GingerbreadInteraction {
    private import Gingerbread::*;
    private import GingerbreadContext::WorkshopOperator;

    occurrence def ReservedTrayThroughPause {
        doc /* One intended handoff from the interface agreement. The baker
             * commits this tray after the grant and before the icing pause.
             * The tray crosses the conveyor with the first arrival notice.
             * After resume, the repeated notice leaves the acceptance count
             * unchanged. VC-03 checks that count on the controller. */

        ref part baker : BakingMachine {
            event occurrence requestSent;
            then event occurrence grantReceived;
            then event occurrence arrivalSent;
            then event occurrence acceptanceReceived;
            then event occurrence replaySent;
        }
        ref part decorator : DecoratingMachine {
            event occurrence requestReceived;
            then event occurrence grantSent;
            then event occurrence pauseReceived;
            then event occurrence arrivalReceived;
            then event occurrence acceptanceSent;
            then event occurrence resumeReceived;
            then event occurrence replayReceived;
        }
        ref part icingOperator : WorkshopOperator {
            event occurrence pauseSent;
            then event occurrence resumeSent;
        }

        message reserveSlot of ReserveSlot
            from baker.requestSent to decorator.requestReceived;
        message slotReserved of SlotReserved
            from decorator.grantSent to baker.grantReceived;
        message pauseIcing of PauseDecorator
            from icingOperator.pauseSent to decorator.pauseReceived;
        message trayArrived of TrayArrived
            from baker.arrivalSent to decorator.arrivalReceived;
        message trayAccepted of TrayAccepted
            from decorator.acceptanceSent to baker.acceptanceReceived;
        message resumeIcing of ResumeDecorator
            from icingOperator.resumeSent to decorator.resumeReceived;
        message replayArrival of TrayArrived
            from baker.replaySent to decorator.replayReceived;

        succession first reserveSlot then slotReserved;
        succession first slotReserved then pauseIcing;
        succession first pauseIcing then trayArrived;
        succession first trayArrived then trayAccepted;
        succession first trayAccepted then resumeIcing;
        succession first resumeIcing then replayArrival;
    }
}
