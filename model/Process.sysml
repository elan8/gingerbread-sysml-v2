package GingerbreadProcess {
    private import Gingerbread::*;

    action def PrepareCooledTray {
        doc /* Hearth's oven line: one tray from chilled dough to the handoff. */
        in dough : DoughBatch;
        out cooled : Tray;

        action sheetAndCut {
            doc /* Sheet the chilled dough and cut 24 gingerbread men onto a
                 * tray, one tray every four minutes. */
            in dough : DoughBatch;
            out cut : CutTray;
        }
        action bake {
            doc /* Bake for ten minutes at 175 °C in the tunnel oven. */
            in cut : CutTray;
            out baked : BakedTray;
        }
        action cool {
            doc /* Cool on the conveyor, with the fan section, until the tray
                 * is cooled as IF-01 defines. */
            in baked : BakedTray;
            out cooled : Tray;
        }

        flow dough to sheetAndCut.dough;
        flow sheetAndCut.cut to bake.cut;
        flow bake.baked to cool.baked;
        flow cool.cooled to cooled;
        first sheetAndCut then bake;
        first bake then cool;
    }

    action def IceCooledTray {
        doc /* Sugar & Snow's icing machine: one tray from the handoff to
             * iced. */
        in cooled : Tray;
        in icing : IcingSupply;
        out iced : IcedTray;

        action measure {
            doc /* Scan the surface of every cookie at the infeed and record
                 * the highest temperature on the tray. */
            in tray : Tray;
            out measured : Tray;
        }
        action holdUntilCooled {
            doc /* Keep a warm tray at the infeed stop. Repeat the full scan
                 * and release when the highest temperature meets IF-01.
                 * A tray that passes the first scan goes straight on. */
            in tray : Tray;
            out ready : Tray;
            assert constraint readyToIce {
                ready.maxCookieSurfaceTemperature <= lineSpec.readyToIce
            }
        }
        action pipeIcing {
            doc /* Pipe two eyes, a smile and three buttons on every
                 * gingerbread man, in three minutes and twelve seconds per
                 * tray. */
            in tray : Tray;
            in icing : IcingSupply;
            out iced : IcedTray;
        }

        flow cooled to measure.tray;
        flow measure.measured to holdUntilCooled.tray;
        flow holdUntilCooled.ready to pipeIcing.tray;
        flow icing to pipeIcing.icing;
        flow pipeIcing.iced to iced;
        first measure then holdUntilCooled;
        first holdUntilCooled then pipeIcing;
    }

    action def MakeGingerbread {
        doc /* From dough to a packed tray. Sam's kitchen mixes and chills
             * the dough the night before and lets the icing set before
             * packing. */
        in dough : DoughBatch;
        in icing : IcingSupply;
        out iced : IcedTray;
        out packed : PackedTray;

        action mixAndChill {
            doc /* Mix the dough and chill it overnight. */
            in dough : DoughBatch;
            out chilled : DoughBatch;
        }
        action prepare : PrepareCooledTray;
        action ice : IceCooledTray;
        action setAndPack {
            doc /* Let the royal icing set for an hour, then pack the tray. */
            in iced : IcedTray;
            out packed : PackedTray;
        }

        flow dough to mixAndChill.dough;
        flow mixAndChill.chilled to prepare.dough;
        flow prepare.cooled to ice.cooled;
        flow icing to ice.icing;
        flow ice.iced to iced;
        flow ice.iced to setAndPack.iced;
        flow setAndPack.packed to packed;
        first mixAndChill then prepare;
        first prepare then ice;
        first ice then setAndPack;
    }
}
