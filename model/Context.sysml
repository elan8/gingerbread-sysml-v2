package GingerbreadContext {
    private import Gingerbread::*;
    private import GingerbreadProcess::*;

    part def BakeryOwner {
        port order : ~OrderInput;
        port collect : ~FinishedTrays;
    }
    part def MaterialSupplier { port deliver : ~MaterialsInput; }
    part def WorkshopOperator { port controls : ~OperatorInterface; }
    part def SystemsEngineer;

    part def BakeryLineContext {
        doc /* The delivery boundary is the released tray at the line outlet.
             * Upstream dough and icing preparation, electrical utility supply,
             * and distribution at the Hollybell tree lighting are external
             * to the line. Sam Bennett owns the line and is the customer
             * of both machine builders. */
        part line : DemonstrationLine;
        part owner : BakeryOwner;
        part supplier : MaterialSupplier;
        part hearthOperator : WorkshopOperator;
        part sugarSnowOperator : WorkshopOperator;
        connect owner.order to line.orders;
        connect supplier.deliver to line.materials;
        connect hearthOperator.controls to line.baker.operator;
        connect sugarSnowOperator.controls to line.decorator.operator;
        connect line.finished to owner.collect;
    }

    use case def <'UC-01'> SupplyOpeningOrder {
        subject line : DemonstrationLine;
        actor customer : BakeryOwner;
        actor ingredients : MaterialSupplier;
        actor bakingOperator : WorkshopOperator;
        actor decoratingOperator : WorkshopOperator;
        objective {
            doc /* Start with an opening order and issued materials.
                 * Prepare, hand over, decorate and release four trays by
                 * the rehearsal cutoff. Held trays remain recorded. */
        }
    }

    use case def <'UC-02'> CommissionSharedHandoff {
        subject line : DemonstrationLine;
        actor hearth : WorkshopOperator;
        actor sugarSnow : WorkshopOperator;
        actor integrator : SystemsEngineer;
        objective {
            doc /* Check the common tray, leading edge mark and slot signals.
                 * Prove normal transfer and check that a reversed tray
                 * prompts correction before either workshop changes custody. */
        }
    }

    use case def <'UC-03'> ResumeAfterIcingPause {
        subject line : DemonstrationLine;
        actor bakingOperator : WorkshopOperator;
        actor decoratingOperator : WorkshopOperator;
        objective {
            doc /* On a nozzle interruption, protect outstanding reservations.
                 * Clear the nozzle, reconcile outstanding tray IDs and
                 * reopen baking commitments after the restart check. */
        }
    }

    use case def <'UC-04'> ResolveTrayDiscrepancy {
        subject line : DemonstrationLine;
        actor hearth : WorkshopOperator;
        actor sugarSnow : WorkshopOperator;
        objective {
            doc /* Reconcile a repeat or mismatched presentation with the
                 * grant and acceptance records. Count an accepted tray
                 * once and preserve the custody record. */
        }
    }

    dependency RehearsalFlow from ProduceMarketTray to SupplyOpeningOrder;
    dependency HandoffCheck from DecorateAndInspectTray to CommissionSharedHandoff;
    dependency PauseFlow from RecoverFromIcingPause to ResumeAfterIcingPause;
    dependency ReplayCase from GingerbreadControl::replayAfterResume to ResolveTrayDiscrepancy;
    dependency OpeningNeed from TreeLightingPromise to SupplyOpeningOrder;
    dependency PauseNeed from RecoverableShow to ResumeAfterIcingPause;
    dependency OrientationRequirement from VerifyTrayPresentation to CommissionSharedHandoff;
    dependency LedgerRequirement from SingleAcceptance to ResolveTrayDiscrepancy;
}
