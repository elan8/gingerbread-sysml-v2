package GingerbreadControl {
    private import Gingerbread::*;
    private import ScalarValues::Real;
    private import SI::s;

    enum def VerificationMethodKind { test; }
    metadata def VerificationMethod { attribute kind : VerificationMethodKind; }

    part def HandoffController {
        doc /* One representative slot and one in-flight tray ID. The
             * line-level capacity model accounts for both staging places. */
        state protocol {
            attribute outstanding : Real;
            attribute acceptanceCount : Real;
            attribute paused : Real;

            entry; then open;
            state open {
                entry action initialize {
                    assign outstanding := 0;
                    then assign acceptanceCount := 0;
                    then assign paused := 0;
                }
            }
            state reserved {
                entry action markOutstanding {
                    assign outstanding := 1;
                    then assign paused := 0;
                }
            }
            state pausedEmpty { entry action markPaused { assign paused := 1; } }
            state pausedReserved { entry action markPaused { assign paused := 1; } }
            state handedOff {
                entry action acknowledge {
                    assign outstanding := 0;
                    then assign acceptanceCount := acceptanceCount + 1;
                }
            }
            state pausedAccepted {
                entry action acknowledgeWhilePaused {
                    assign outstanding := 0;
                    then assign acceptanceCount := acceptanceCount + 1;
                }
            }
            state resumedAccepted { entry action clearPause { assign paused := 0; } }

            transition grant first open accept ReserveSlot then reserved;
            transition pauseOpen first open accept PauseDecorator then pausedEmpty;
            transition resumeEmpty first pausedEmpty accept ResumeDecorator then open;
            transition pauseOutstanding first reserved accept PauseDecorator then pausedReserved;
            transition resumeOutstanding first pausedReserved accept ResumeDecorator then reserved;
            transition receive first reserved accept TrayArrived then handedOff;
            transition receiveDuringPause first pausedReserved accept TrayArrived then pausedAccepted;
            transition resumeAccepted first pausedAccepted accept ResumeDecorator then resumedAccepted;
        }
    }

    verification <'VC-01'> normalHandoff {
        @VerificationMethod { kind = VerificationMethodKind::test; }
        subject controller : HandoffController;
        objective { verify SingleAcceptance; }
        action stimulus {
            send new ReserveSlot() to controller;
            then accept after 1 [s];
            then send new TrayArrived() to controller;
            then accept after 1 [s];
        }
        assert constraint acknowledged {
            controller.protocol.outstanding == 0 and controller.protocol.acceptanceCount == 1
        }
    }

    verification <'VC-02'> reservationSurvivesPause {
        @VerificationMethod { kind = VerificationMethodKind::test; }
        subject controller : HandoffController;
        objective { verify ProtectedCapacity; }
        action stimulus {
            send new ReserveSlot() to controller;
            then accept after 1 [s];
            then send new PauseDecorator() to controller;
            then accept after 1 [s];
        }
        assert constraint retained {
            controller.protocol.paused == 1
            and controller.protocol.outstanding == 1 and controller.protocol.acceptanceCount == 0
        }
    }

    verification <'VC-03'> replayAfterResume {
        @VerificationMethod { kind = VerificationMethodKind::test; }
        subject controller : HandoffController;
        objective { verify SingleAcceptance; }
        action stimulus {
            send new ReserveSlot() to controller;
            then accept after 1 [s];
            then send new PauseDecorator() to controller;
            then accept after 1 [s];
            then send new TrayArrived() to controller;
            then accept after 1 [s];
            then send new ResumeDecorator() to controller;
            then accept after 1 [s];
            then send new TrayArrived() to controller;
            then accept after 1 [s];
        }
        assert constraint oneAcknowledgement {
            controller.protocol.paused == 0
            and controller.protocol.outstanding == 0 and controller.protocol.acceptanceCount == 1
        }
    }

    verification <'VC-04'> blockNewGrantDuringPause {
        @VerificationMethod { kind = VerificationMethodKind::test; }
        subject controller : HandoffController;
        objective { verify ProtectedCapacity; }
        action stimulus {
            send new PauseDecorator() to controller;
            then accept after 1 [s];
            then send new ReserveSlot() to controller;
            then accept after 1 [s];
        }
        assert constraint noGrant {
            controller.protocol.paused == 1
            and controller.protocol.outstanding == 0 and controller.protocol.acceptanceCount == 0
        }
    }

    verification <'VC-05'> checkReversedTray {
        subject line : DemonstrationLine;
        objective { verify VerifyTrayPresentation; }
        doc /* Planned fit-up check. Present a reversed tray and confirm it
             * is held for correction without transferring custody or
             * consuming the original reservation. */
    }

    verification <'VC-06'> checkRejectedFinish {
        subject line : DemonstrationLine;
        objective { verify CheckBeforeRelease; }
        doc /* Planned inspection trial. Present representative icing and
             * breakage defects. Check which trays are held and confirm that
             * only approved trays reach the market release point. */
    }
}
