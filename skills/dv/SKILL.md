---
name: dv
description: Build or verify Revit rebar bending details, rebar schedules, concrete and formwork quantities, and matching XLSX takeoffs. Use for structural models with native or free-form rebar, varying bars, and project-specific CAD detailing or measurement rules.
---

# DV · Revit rebar details and quantities

Use verified Revit geometry to produce coordinated bending details and quantity tables. When the task includes modeling or checking against CAD, resolve the drawing rules before publishing. Keep measurement rules and presentation conventions in a named project preset.

## Scope and connections

- Identify the exact RVT, revision, model scope and output views. For live Revit, follow the workspace's 765T Flow discovery and guidance rules. Verify the instance and document before reads or writes. Use dedicated Flow or RevitCortex tools where they cover the task. Use supported local Revit APIs for operations the tools cannot perform, within the user's authorizations.
- Establish which CAD dimensions, shape sheets and schedules govern. Use explicit CAD dimensions and approved exceptions. Compare drawings, marks, counts and the model. Raise discrepancies that change geometry, quantities or fabrication documentation and cannot be resolved from the approved sources.
- Set the project units, materials, cover reference (to edge or centerline), grouping and measurement rules. Cover, hook exceptions, lap policy and formwork exclusions depend on the project. Read [measurement conventions and validation cases](references/measurement-conventions.md) when adapting to a new structural system.

## Rebar and bending details

1. Gather host, Partition, Schedule Mark, bar type, nominal diameter, grade and included bar positions. Read the centerline chain for every included position, keeping bends, end legs and multiplanar segments. When modeling rebar in Revit, **always size bar extents and cut lengths from the declared concrete cover against the actual host Solid** (taking topology, diameter, spacing and bend/hook rules from CAD rather than forcing static CAD cut lengths that may be misdrawn or over-recessed), **keep all interior bays strictly at exact nominal design spacing (e.g. `100`, `200`, `500`, `600 mm`) and absorb any non-divisible remainder only in the final end bay** (never equally subdivide into fractional pitches), seat link/tie hooks snugly around their target transverse/main bars on exact 3D spacing without clashing orthogonal layers, and pin every created/adjusted bar (`Pinned = true`) once verified. Before exporting free-form rebar, complete the pre-export geometry checks in [measurement conventions and validation cases](references/measurement-conventions.md) (skewed tie bar plane vs distribution axis, true vs projected width, all-position bends/hooks/clearances/cover, and preserving approved host, mark and count). Verify count against the model and list geometry that cannot be measured or classified.
2. Group by project scope, structural group, Partition, Schedule Mark and diameter, keeping incompatible grades or shapes separate. Distinguish a true varying bar set from bars sharing the same mark that differ in size because they belong to different hosts; report conflicting marks or separate by host before producing one bending detail. When comparing drawing and model, check the number of bends, hook angles, hook direction and straight lengths separately. A hook's straight leg and its bend arc are separate dimensions.
3. For varying bars, compute Ltb as the sum of the actual lengths of included bars divided by their number. Calculate segment ranges from corresponding segments on the actual bars. Display Δ when the mapped series has a common increment within the project tolerance. Keep the underlying lengths and the basis used for cut length available for reconciliation.
4. Use the approved drawing format. Read [Revit bending detail publishing](references/bending-detail-publishing.md) for drafting and verifying shape diagrams—including preview vs Drafting View parity per preset while keeping true centerline dimensions even when a preset straightens or compacts geometry—and for direct Revit API export when the user does not want to use the add-in.

When developing or testing Rebar shape, update the relevant reference with reusable techniques that have been verified in Revit. Record project-specific drawing choices as examples or presets. Keep the direct API workflow usable independently of the add-in.

## Quantities and publishing

1. Use one set of numeric source records for Revit and Excel. Calculate using source precision, use the agreed kg/m and diameter bins, and round for reporting. Reconcile net concrete volume with openings, joins, embeds, parts and nonconcrete layers. Obtain formwork separately by classifying contact faces and applying the documented construction sequence and deductions.
2. For a Revit schedule, group by the agreed fields, enable totals on quantitative columns and set grand totals. Populate one row per valid bar group with the correct one-bar length or Ltb and a varying note where applicable. Bind requested per-element metadata as instance parameters in Identity Data, using stable shared GUIDs when the same schema must work across projects. When the user needs a live, hand-editable schedule (especially for multi-unit precast components with a `SỐ LƯỢNG CẤU KIỆN` column that must auto-recalculate totals without scripts or add-ins), publish normal non-Key `Detail Items` schedules backed by native Revit Family Formulas embedded in the placed `Nexus_QC_*` cards (see [bending-detail-publishing.md](references/bending-detail-publishing.md)).
3. Before applying, show the selected scope, changes and exceptions when the tools support preview. Publish the schedules and views in scope. Resolve existing outputs by their owned identities so reruns update them predictably. Follow the user's save directions for the intended RVT.
4. Read back the model and generated views. Compare count, total length, weight, net concrete and formwork by group and at the grand total against the exported workbook. Check display precision and varying notes. Preserve numeric cells and the source revision in Excel. After any rebar geometry edit, identify every affected Drafting View and static Key Schedule that must be re-exported, re-extract and reconcile quantities from the updated model data, and verify that splices/laps are not double-counted.

## Reusable output templates

- Start from [dv.json](assets/dv.json) when the requested template is **DV**. This layout uses section headers in the detailed table and totals in three diameter bands. It includes drawing layout defaults. Use a distinct neutral ID and display name for each new template.
- Keep layout data independent of project models, organization or employee names, and engineering inputs. Set stock length, lap lengths, approved unit masses and the scope from the current project. Resolve legacy model parameters at runtime by their IDs, definitions and units.
- The direct API workflow can read the bundled JSON in place. To make these templates available in the Rebar shape add-in, run [install-dv.ps1](scripts/install-dv.ps1). See [template format and installation](references/template-format.md).

