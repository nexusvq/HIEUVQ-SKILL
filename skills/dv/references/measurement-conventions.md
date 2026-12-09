# Measurement conventions and validation cases



| Topic | Convention in a typical measured output |
|---|---|
| CAD and geometry | Take bar shape topology, diameter, spacing and bend/hook detailing from the governing CAD sheet, then verify positions and counts in plan and section. When modeling in 3D, **always govern bar extents and cut lengths by the declared concrete cover against the actual host Solid** rather than forcing static CAD lengths; reconcile any length/mass delta transparently against CAD. Treat approved omitted hooks or local detailing exceptions as explicit project decisions. |
| Concrete cover | Keep the project cover reference explicit and check exceptional locations individually. |
| Identity and groups | Tên dự án and Bước are instance fields under Identity Data on structure and rebar. Partition carries the component or layer label from CAD. Schedule Mark carries the CAD bar mark. Revit shows each group heading once. |
| Bending details | Name Drafting Views by component/layer. Show the title, linework, offset segment text and a compact `mark-D-L` or `mark-D-Ltb` line. Put changing segment ranges and valid Δ on the diagram. |
| Rebar detail schedule | Show one row per compatible group and one-bar length in mm. Use Ltb for varying bars and `BIẾN THIÊN` in Ghi chú. Retain Lmin and Lmax in source data for verification. |
| Quantity presentation | Use buckets D ≤ 10, 10 < D ≤ 18, D > 18 for steel mass. Display net concrete in m³, formwork in m², total bar length in m and steel in kg to 3 decimal places. Keep whole-mm dimensions and whole counts where the approved output does. |

## Pre-export free-form rebar verification

Complete these checks before exporting bending details or quantities for free-form rebar:

- **Cover-driven extents on actual host Solid (default rule):** Always derive bar extents, end alignment (e.g., flushing top/bottom end legs with adjacent thickened-edge/toe bars), and cut lengths from the **declared concrete cover against the actual host Solid** rather than constraining bars to match static CAD cut lengths (which may be over-recessed, rounded, or misdrawn). Take bar topology, diameter, bend radius, hook detailing, and nominal spacing from the governing CAD drawings, and report the measured delta versus CAD clearly.
- **Exact nominal interior spacing with end-bay remainder (never fractional equal-split):** Distribute every rebar set at its **exact nominal round pitch** (e.g., `100`, `150`, `200`, `500`, `600 mm` measured along the true perpendicular or governing axis) across all interior bays—never equally subdivide the total span into fractional pitches like `99.5` or `195.2 mm`. Place the first and last bars at exact concrete cover boundaries and **absorb any non-divisible remainder solely in the final gap next to the end bar** (only adjusting the penultimate bar when the remainder would be tighter than bar diameter + minimum clearance). Read back actual bar-to-bar center spacings from Revit curves to verify every interior bay equals the nominal pitch.
- **Link/tie hook seating & true 3D spacing:** For double-hook links or cross-ties connecting two reinforcement mats, orient the hook plane per the governing section and align each hook's bend center directly onto its target host bars so both hooks hug the target bars cleanly (zero floating gap, zero clash with orthogonal longitudinal/transverse bars). Lay out rows and columns using **exact nominal 3D spacing** (using a uniform lateral offset from aligned main bars so every bay stays exact) across the host Solid even when a CAD plan/section schematic illustrates an inconsistent count; verify 3D view filters are not hiding any bar diameter during visual QC.
- **Skewed-member ties and stirrups:** Distinguish the **bar plane / bar direction** from the **distribution axis** along skewed edges, and separate **true section width** from **projected width** along global or bridge axes. Take bar shape topology and spacing from governing drawings and size bar legs to the actual host solid and declared cover.
- **All-position detailing checks:** Inspect **every included bar position** (not only a single representative bar). Verify bend radius, hook tail length, hook direction/orientation (including an along-bar view when closed-tie hooks are offset at existing bends), bar-edge clearances against adjacent bars, and concrete cover against the project's explicit cover reference (to bar edge or centerline). When adjusting geometry, preserve the approved **host**, **Partition / Schedule Mark** and **bar count** unless a change is approved.
- **True varying set vs same-mark bars differing by host:** Treat bars as a **true varying set** (`Ltb`, segment min–max range and uniform `Δ`) only when positions belong to a compatible varying series. Do not collapse separate bars sharing the same mark that differ in size solely because they belong to different hosts into a synthetic varying range; report the conflict or separate them by host/group per project rules.
- **Post-geometry-edit re-export & splice audit:** After editing rebar geometry, identify all affected **Drafting Views** and **static Key Schedules** (static Key Schedules store a snapshot at export time and do not auto-recalculate when rebar changes), re-extract and re-export them, reconcile quantities against the updated model data, and verify that external lap rules are never added on top of geometry that already includes physical splice overlap (no double-counting).
- **Pin placed or adjusted rebar:** Always set `Pinned = true` on every rebar element (`Rebar` / `RebarInSystem`, native or free-form) immediately after placing or repositioning it in Revit so accidental clicks cannot drag bars out of position. When updating an already pinned bar, temporarily unpin (`Pinned = false`) inside the transaction and re-pin (`Pinned = true`) once finished, unless the user explicitly asks to leave it unpinned.

## Required decisions for each new preset

- Scope and breakdown: model and phase, linked model inclusion, work breakdown, and quantity per unit or aggregate.
- Rebar: mapping for groups and marks, grades and kg/m table, dimension reference for straight hook legs and bends, cut-length basis, cover reference, laps or couplers, rounding, diameter bins and units.
- Concrete: material-to-class mapping, voids and inserts, layers and cast-in-place/precast boundaries, separate measurement items.
- Formwork: which contact and free faces to exclude, soffits, chamfers, opening edges, permanent formwork, construction joints, earth-contact surfaces and any hole-size thresholds. Infer candidate faces from geometry and apply the approved project rules.
- Outputs: example Revit schedules, Drafting Views or sheets, and the accepted XLSX template. Confirm version-specific API and native bending detail behavior on the target Revit version.

## Cases to qualify before declaring broader support

| Fixture | What to prove |
|---|---|
| Abutment, pier or retaining wall | Check both layers, shape-driven bars, varying/free-form bars and excluded positions where available. Check hooks, casting joints, face deductions and same marks reused in different groups. |
| Beam, slab or bridge deck | Check work phases or casting segments, variable/curved geometry, openings, soffit and edge formwork. Use a sample with independently checked quantities. |
| Additional systems as requested | Multiplanar bars, area/path reinforcement, nested or linked models, couplers, prestressing and structural steel require suitable samples and extraction methods. |
| Skewed free-form rebar & multi-host marks | Verify bar direction vs distribution axis, true vs projected width, all-position bend/hook/clearance/cover checks, separation of true varying sets from same-mark bars differing by host, and post-edit re-export of Drafting Views and static Key Schedules without double-counting splices. |
| Preview vs Drafting View per preset | Run existing offline preview/layout and live Revit Drafting View readback checks across each active preset (e.g. standard layout vs compact/DV layout) as specified in [bending-detail-publishing.md](bending-detail-publishing.md), confirming true centerline dimensions remain intact even when routes are straightened or shapes are compacted. |

Keep the source revision, verified deliverables, a few independently checked rows and applicable rules per fixture. Report grouped differences, unsupported elements and why any item is excluded. Preserve numerical precision and describe how display rounding is reconciled.

## Autodesk references

- [Rebar centerline geometry indexed by position](https://help.autodesk.com/cloudhelp/2026/ENU/Revit-API-MainReference/files/html/7be7e413-bfac-bbd3-17b6-ff2008771afa.htm)
- [Bending details in a Revit 2025 schedule](https://help.autodesk.com/cloudhelp/2025/ENU/RevitLT-DocumentPresent/files/GUID-3EAADA59-590A-4173-B051-B0BEDDBBE475.htm)
- [Column and grand totals in Revit 2025](https://help.autodesk.com/cloudhelp/2025/ENU/Revit-DocumentPresent/files/GUID-A31811A6-D02B-498D-9AF9-4CA3DDB18A7F.htm)
- [Material area and volume API and its limits](https://help.autodesk.com/cloudhelp/2024/PTB/Revit-API/files/Revit_API_Developers_Guide/Revit_Geometric_Elements/Material/Revit_API_Revit_API_Developers_Guide_Revit_Geometric_Elements_Material_Material_quantities_html.html)
