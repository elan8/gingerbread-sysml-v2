# Gingerbread production line in SysML v2

Two independently supplied machines bake and decorate gingerbread cookies. This example models their shared conveyor handoff, including what happens when icing pauses, a tray arrives backward, or an arrival notice is sent twice.

| File | Contents |
| --- | --- |
| [Gingerbread.sysml](model/Gingerbread.sysml) | Machine structure, handoff interface, and requirements |
| [Context.sysml](model/Context.sysml) | System context and use cases |
| [Process.sysml](model/Process.sysml) | Baking, decorating, and recovery flows |
| [HandoffController.sysml](model/HandoffController.sysml) | Reservation controller and verification cases |
| [HandoffInteraction.sysml](model/HandoffInteraction.sysml) | Sequence of a reserved tray across an icing pause |
| [Views.sysml](model/Views.sysml) | Model views |

## Validate the model

The model uses SysML v2.0 textual notation and the April 2026 standard-library package. Open the `model/` directory in Spec42, or run this command from the repository root.

```sh
spec42 check model --disable-kpar-library domain --disable-kpar-library method --warnings-as-errors
```

[MIT License](LICENSE)
