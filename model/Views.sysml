package GingerbreadViews {
    private import StandardViewDefinitions::*;

    view bakeryContext : InterconnectionView {
        expose GingerbreadContext::BakeryLineContext;
    }
    view useCases : GeneralView {
        expose GingerbreadContext::SupplyTreeLightingOrder;
        expose GingerbreadContext::RunDailyProduction;
        expose GingerbreadContext::HoldWarmTray;
        expose GingerbreadContext::CommissionHandoff;
    }
    view machineDecomposition : InterconnectionView {
        expose Gingerbread::OvenLine;
        expose Gingerbread::IcingMachine;
    }
    view lineProcess : ActionFlowView {
        expose GingerbreadProcess::MakeGingerbread;
    }
    view ovenLineProcess : ActionFlowView {
        expose GingerbreadProcess::PrepareCooledTray;
    }
    view icingProcess : ActionFlowView {
        expose GingerbreadProcess::IceCooledTray;
    }
    view envelopeArrow : InterconnectionView {
        expose Gingerbread::ProductionLine::ovenLine;
        expose Gingerbread::ProductionLine::icingMachine;
        expose Gingerbread::ProductionLine::handoff;
    }
}
