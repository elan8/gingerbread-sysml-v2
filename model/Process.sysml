package GingerbreadProcess {
    private import Gingerbread::*;
    private import ScalarValues::Boolean;

    action def GrantStagingSlot {
        doc /* Reserve one identified waiting position for the requested tray.
             * Wait while the buffer has no available position or new grants
             * are paused. An existing grant continues to count against capacity. */
        in request : ReserveSlot;
        out grant : SlotReserved;
    }

    action def BakeAndCool {
        in dough : DoughBatch;
        in emptyTray : EmptyTray;
        in grant : SlotReserved;
        out cooled[0..1] : CooledTray;
        out qualityHold[0..1] : CooledTray;
    }

    action def PrepareCooledTray :> BakeAndCool {
        doc /* Each execution prepares one identified tray. The shared slot
             * grant is required before committing the bake. */

        action sheetDough {
            in dough : DoughBatch;
            out sheet : DoughSheet;
        }
        action cutAndLoad {
            doc /* Cut the figures and load the fixed positions in the tray.
                 * The guide establishes the tray's leading edge. */
            in sheet : DoughSheet;
            in emptyTray : EmptyTray;
            out loaded : UnbakedTray;
        }
        action commitBake {
            doc /* Match the tray to its grant before starting the oven cycle. */
            in loaded : UnbakedTray;
            in grant : SlotReserved;
            out baked : BakedTray;
        }
        action coolOnConveyor {
            doc /* Keep the baked figures in the identified tray on the
                 * cooling conveyor until they reach the agreed condition. */
            in baked : BakedTray;
            out cooled : CooledTray;
        }
        action verifyReadyForIcing {
            doc /* Release the tray to the handoff after checking cooling,
                 * trace ID and visible damage. Retain any failed tray for review. */
            in candidate : CooledTray;
            out ready[0..1] : CooledTray;
            out held[0..1] : CooledTray;
        }

        flow dough to sheetDough.dough;
        flow emptyTray to cutAndLoad.emptyTray;
        flow grant to commitBake.grant;
        flow sheetDough.sheet to cutAndLoad.sheet;
        flow cutAndLoad.loaded to commitBake.loaded;
        flow commitBake.baked to coolOnConveyor.baked;
        flow coolOnConveyor.cooled to verifyReadyForIcing.candidate;
        flow verifyReadyForIcing.ready to cooled;
        flow verifyReadyForIcing.held to qualityHold;
        first sheetDough then cutAndLoad;
        first cutAndLoad then commitBake;
        first commitBake then coolOnConveyor;
        first coolOnConveyor then verifyReadyForIcing;
    }

    action def IceAndInspect {
        in cooled : CooledTray;
        in icing : IcingSupply;
        in grant : SlotReserved;
        out accepted[0..1] : TrayAccepted;
        out saleable[0..1] : DecoratedTray;
        out intakeHold[0..1] : CooledTray;
        out finishHold[0..1] : DecoratedTray;
    }

    action def DecorateAndInspectTray :> IceAndInspect {

        action checkIdentityAndOrientation {
            doc /* Check the mark, tray identity and slot grant. A rejected
                 * presentation leaves the tray in bakery custody. */
            in tray : CooledTray;
            in grant : SlotReserved;
            out valid : Boolean;
            out checked : CooledTray;
        }
        action holdForCorrection {
            in tray : CooledTray;
            out held : CooledTray;
        }
        action stageAndAcknowledge {
            doc /* Transfer the matching tray into its reserved conveyor zone.
                 * A repeat presentation returns prior status without adding
                 * another tray or creating a second acceptance. */
            in tray : CooledTray;
            out staged : CooledTray;
            out acceptance : TrayAccepted;
        }
        action indexAtIcingHead {
            doc /* Wait for the icing head and an authorized restart.
                 * The tray's buffer position is free once it enters the
                 * icing head. */
            in staged : CooledTray;
            out indexed : CooledTray;
        }
        action pipeIcing {
            in tray : CooledTray;
            in icing : IcingSupply;
            out iced : DecoratedTray;
        }
        action inspectFinish {
            doc /* Check presence and placement of the icing and visible
                 * breakage. Release saleable trays and route failures to hold. */
            in tray : DecoratedTray;
            out approved[0..1] : DecoratedTray;
            out held[0..1] : DecoratedTray;
        }

        flow cooled to checkIdentityAndOrientation.tray;
        flow grant to checkIdentityAndOrientation.grant;
        flow checkIdentityAndOrientation.checked to holdForCorrection.tray;
        flow checkIdentityAndOrientation.checked to stageAndAcknowledge.tray;
        flow holdForCorrection.held to intakeHold;
        flow stageAndAcknowledge.acceptance to accepted;
        flow stageAndAcknowledge.staged to indexAtIcingHead.staged;
        flow indexAtIcingHead.indexed to pipeIcing.tray;
        flow icing to pipeIcing.icing;
        flow pipeIcing.iced to inspectFinish.tray;
        flow inspectFinish.approved to saleable;
        flow inspectFinish.held to finishHold;
        decide intakeDecision;
        if checkIdentityAndOrientation.valid then stageAndAcknowledge;
        else holdForCorrection;
        first checkIdentityAndOrientation then intakeDecision;
        first stageAndAcknowledge then indexAtIcingHead;
        first indexAtIcingHead then pipeIcing;
        first pipeIcing then inspectFinish;
    }

    action def ProduceMarketTray {
        doc /* One traversal for one tray of the market order. The four-tray
             * rehearsal admits multiple trays into different stages. */
        in order : MarketOrder;
        in dough : DoughBatch;
        in emptyTray : EmptyTray;
        in icing : IcingSupply;
        out finished[0..1] : DecoratedTray;

        action requestSlot {
            in order : MarketOrder;
            out request : ReserveSlot;
        }
        action grantSlot : GrantStagingSlot;
        action bakeAndCool : BakeAndCool;
        action decorateAndInspect : IceAndInspect;
        action releaseForMarket {
            in approved : DecoratedTray;
            out released : DecoratedTray;
        }

        flow order to requestSlot.order;
        flow requestSlot.request to grantSlot.request;
        flow grantSlot.grant to bakeAndCool.grant;
        flow grantSlot.grant to decorateAndInspect.grant;
        flow dough to bakeAndCool.dough;
        flow emptyTray to bakeAndCool.emptyTray;
        flow bakeAndCool.cooled to decorateAndInspect.cooled;
        flow icing to decorateAndInspect.icing;
        flow decorateAndInspect.saleable to releaseForMarket.approved;
        flow releaseForMarket.released to finished;
        first requestSlot then grantSlot;
        first grantSlot then bakeAndCool;
        first bakeAndCool then decorateAndInspect;
        first decorateAndInspect then releaseForMarket;
    }

    action def ProduceTrayWithBothMachines :> ProduceMarketTray {
        action :>> bakeAndCool : PrepareCooledTray;
        action :>> decorateAndInspect : DecorateAndInspectTray;
    }

    action def RecoverFromIcingPause {
        doc /* Target procedure for a nozzle interruption. Committed trays
             * may still enter their reserved places while icing is stopped. */
        in interruption : PauseDecorator;
        out restart : ResumeDecorator;
        action freezeNewGrants {
            in interruption : PauseDecorator;
        }
        action clearNozzle;
        action checkIcingAndReconcileTrayIds {
            doc /* Match grants, physical trays and previous acknowledgements.
                 * Resolve mismatches and pass the restart check before
                 * reopening the handoff. */
        }
        action resumeAndRestoreGrants {
            out restart : ResumeDecorator;
        }
        flow interruption to freezeNewGrants.interruption;
        flow resumeAndRestoreGrants.restart to restart;
        first freezeNewGrants then clearNozzle;
        first clearNozzle then checkIcingAndReconcileTrayIds;
        first checkIcingAndReconcileTrayIds then resumeAndRestoreGrants;
    }
}
