package GingerbreadViews {
    private import StandardViewDefinitions::*;

    view bakeryContext : InterconnectionView {
        expose GingerbreadContext::BakeryLineContext;
    }
    view useCases : GeneralView {
        expose GingerbreadContext::SupplyOpeningOrder;
        expose GingerbreadContext::CommissionSharedHandoff;
        expose GingerbreadContext::ResumeAfterIcingPause;
        expose GingerbreadContext::ResolveTrayDiscrepancy;
    }
    view machineDecomposition : InterconnectionView {
        expose Gingerbread::BakingMachine;
        expose Gingerbread::DecoratingMachine;
    }
    view lineProcess : ActionFlowView {
        expose GingerbreadProcess::ProduceMarketTray;
    }
    view bakerProcess : ActionFlowView {
        expose GingerbreadProcess::PrepareCooledTray;
    }
    view decoratorProcess : ActionFlowView {
        expose GingerbreadProcess::DecorateAndInspectTray;
    }
    view icingPause : ActionFlowView {
        expose GingerbreadProcess::RecoverFromIcingPause;
    }
    view reservationState : StateTransitionView {
        expose GingerbreadControl::HandoffController::protocol;
    }
    view envelopeArrow : InterconnectionView {
        expose Gingerbread::DemonstrationLine::baker;
        expose Gingerbread::DemonstrationLine::decorator;
        expose Gingerbread::DemonstrationLine::handoff;
    }
    view handoffSequence : SequenceView {
        expose GingerbreadInteraction::ReservedTrayThroughPause;
    }
}
