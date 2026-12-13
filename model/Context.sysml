package GingerbreadContext {
    private import Gingerbread::*;
    private import GingerbreadProcess::*;

    part def BakeryOwner {
        port order : ~OrderInput;
        port collect : ~FinishedTrays;
    }
    part def MaterialSupplier { port deliver : ~MaterialsInput; }
    part def WorkshopOperator;
    part def SystemsEngineer;

    part def BakeryLineContext {
        doc /* Sam Bennett owns the line and is the customer of both
             * machine builders. Mixing the dough, setting the icing and
             * handing out cookies at the tree lighting happen in Sam's
             * kitchen and on the green, outside the two machines. */
        part line : ProductionLine;
        part owner : BakeryOwner;
        part supplier : MaterialSupplier;
        connect owner.order to line.orders;
        connect supplier.deliver to line.materials;
        connect line.finished to owner.collect;
    }

    use case def <'UC-01'> SupplyTreeLightingOrder {
        subject line : ProductionLine;
        actor customer : BakeryOwner;
        actor hearth : WorkshopOperator;
        actor sugarSnow : WorkshopOperator;
        objective {
            doc /* Make four trays of iced gingerbread men on the morning of
                 * the tree lighting, and have their icing set by five o'clock. */
        }
    }

    use case def <'UC-02'> RunDailyProduction {
        subject line : ProductionLine;
        actor customer : BakeryOwner;
        actor hearth : WorkshopOperator;
        actor sugarSnow : WorkshopOperator;
        objective {
            doc /* Make 2,500 iced gingerbread men in an eight-hour shift. */
        }
    }

    use case def <'UC-03'> HoldWarmTray {
        subject line : ProductionLine;
        actor sugarSnow : WorkshopOperator;
        objective {
            doc /* Measure a tray as it enters the icing machine, hold it at
                 * the stop while it is warmer than 25 °C, and ice it once it
                 * has cooled. */
        }
    }

    use case def <'UC-04'> CommissionHandoff {
        subject line : ProductionLine;
        actor hearth : WorkshopOperator;
        actor sugarSnow : WorkshopOperator;
        actor integrator : SystemsEngineer;
        objective {
            doc /* Run real trays from the oven line into the icing machine,
                 * measure them at the handoff, and agree what "cooled" means
                 * before either workshop signs off. */
        }
    }

    dependency PromiseFlow from MakeGingerbread to SupplyTreeLightingOrder;
    dependency HoldFlow from IceCooledTray to HoldWarmTray;
    dependency PromiseNeed from TreeLightingPromise to SupplyTreeLightingOrder;
    dependency OrderNeed from DailyOrders to RunDailyProduction;
    dependency HoldRequirement from IceOnlyCooledTrays to HoldWarmTray;
    dependency HandoffRequirement from CooledMeansReadyToIce to CommissionHandoff;
}
