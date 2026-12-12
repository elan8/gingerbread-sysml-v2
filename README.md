# Gingerbread production line in SysML v2

Two independently supplied machines bake and decorate gingerbread cookies: an oven line that sheets, cuts, bakes and cools the trays, and an icing machine that pipes royal icing on them. Both pass their own acceptance tests, yet the icing runs at the first joint run. The arrow between them said "cooled trays", and each supplier read it differently: safe to handle (38 °C) or room temperature (25 °C).

This example models that handoff as an interface, turns "cooled" into a requirement measured at the icing machine's infeed, and checks whether the cooling fits the conveyor at the line's daily rate.

| File | Contents |
| --- | --- |
| [Gingerbread.sysml](model/Gingerbread.sysml) | Machines, the tray handoff interface, line values, and requirements including IF-01 (at most 25 °C at the infeed) |
| [Context.sysml](model/Context.sysml) | Bakery context and use cases |
| [Process.sysml](model/Process.sysml) | Production process from dough to a packed tray |
| [Views.sysml](model/Views.sysml) | Model views |
| [Cooling.sysml](analysis/Cooling.sysml) | Cooling study: four oven line configurations |

## Validate the model

The model uses SysML v2.0 textual notation and the April 2026 standard-library package. Open the repository in Spec42, or run these commands from the repository root.

```sh
spec42 check model --disable-kpar-library domain --disable-kpar-library method --warnings-as-errors
spec42 check analysis --library-path model --disable-kpar-library domain --disable-kpar-library method
```

The first command reports no errors or warnings. The cooling study is expected to report exactly two warnings, one for each configuration that doesn't work:

```text
warning [analysis_constraint_failed] Constraint 'coolingFits' evaluated to false in 'stillAir'.
warning [analysis_constraint_failed] Constraint 'coversDailyOrders' evaluated to false in 'slowOven'.
```

The line as bought cannot cool a tray to 25 °C in the time it spends on the conveyor, and slowing the line down to make the cooling fit no longer covers the daily orders. The longer conveyor and the fan section pass both checks.

[MIT License](LICENSE)
