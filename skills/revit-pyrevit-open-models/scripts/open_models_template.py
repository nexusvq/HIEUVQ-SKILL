# -*- coding: utf-8 -*-
"""
Reusable IronPython 2.7 script for pyRevit Agent:
Opens one or more .rvt files as visible UI tabs in the target Revit PID,
optionally switches each tab to a 3D view, temporarily isolates specified
Family names (without saving or modifying model data), and zooms to fit.

Expected `inputs` (passed via `pyrevit agent run ... --inputs=<json>`):
  - Option A: {"models": [{"label": "...", "path": "C:\\...\\a.rvt", "activate_3d": true, "isolate_families": ["FamA"], "zoom_to_fit": true}]}
  - Option B: {"config_path": "C:\\path\\to\\models.json"} (JSON file with the same {"models": [...]} schema)
"""
import os
import json
import codecs
import traceback
from System.Collections.Generic import List
from Autodesk.Revit.DB import (
    FilteredElementCollector,
    FamilyInstance,
    View3D,
    ElementId,
    Transaction,
    TemporaryViewMode
)

uiapp = __revit__


def load_models_config():
    cfg = inputs if isinstance(inputs, dict) else {}
    cfg_path = cfg.get("config_path")
    if cfg_path and os.path.exists(cfg_path):
        with codecs.open(cfg_path, "r", "utf-8") as f:
            cfg = json.load(f)
    return cfg.get("models", [])


def pick_3d_view(uidoc, doc):
    active = uidoc.ActiveView
    if isinstance(active, View3D) and not active.IsTemplate:
        return active
    views = [v for v in FilteredElementCollector(doc).OfClass(View3D) if not v.IsTemplate]
    for v in views:
        if v.Name == u"{3D}":
            return v
    for v in views:
        if u"3D" in v.Name.upper():
            return v
    return views[0] if views else None


models = load_models_config()
results = []

for item in models:
    path = item.get("path", u"")
    label = item.get("label") or os.path.basename(path)
    activate_3d = item.get("activate_3d", True)
    zoom_to_fit = item.get("zoom_to_fit", True)
    isolate_families = item.get("isolate_families") or []

    info = {
        "label": label,
        "opened": False,
        "title": None,
        "view": None,
        "matched_count": 0,
        "isolated": False,
        "error": None
    }
    try:
        if not path or not os.path.exists(path):
            info["error"] = "FILE_NOT_FOUND"
            results.append(info)
            continue

        uidoc = uiapp.OpenAndActivateDocument(path)
        doc = uidoc.Document
        info["opened"] = True
        info["title"] = doc.Title

        target_view = uidoc.ActiveView
        if activate_3d:
            v3d = pick_3d_view(uidoc, doc)
            if v3d is not None:
                target_view = v3d
                if uidoc.ActiveView is None or uidoc.ActiveView.Id != target_view.Id:
                    uidoc.ActiveView = target_view

        if target_view is not None:
            info["view"] = target_view.Name

        if isolate_families and target_view is not None:
            fam_set = set([n.upper() for n in isolate_families])
            ids = List[ElementId]()
            for fi in FilteredElementCollector(doc).OfClass(FamilyInstance).WhereElementIsNotElementType():
                try:
                    sym = fi.Symbol
                    if sym is not None and sym.Family is not None:
                        if sym.Family.Name.upper() in fam_set:
                            ids.Add(fi.Id)
                except Exception:
                    pass

            info["matched_count"] = ids.Count
            if ids.Count > 0:
                t = Transaction(doc, u"Temporary Isolate Elements")
                t.Start()
                try:
                    if target_view.IsTemporaryHideIsolateActive():
                        target_view.DisableTemporaryViewMode(TemporaryViewMode.TemporaryHideIsolate)
                    target_view.IsolateElementsTemporary(ids)
                    t.Commit()
                    info["isolated"] = True
                except Exception as tex:
                    if t.HasStarted():
                        t.RollBack()
                    info["error"] = "ISOLATE_FAILED: " + str(tex)
            else:
                info["error"] = "NO_MATCHING_ELEMENTS"

        if zoom_to_fit and target_view is not None:
            try:
                for uiv in uidoc.GetOpenUIViews():
                    if uiv.ViewId == target_view.Id:
                        uiv.ZoomToFit()
                        break
            except Exception:
                pass

    except Exception as ex:
        info["error"] = str(ex) + " | " + traceback.format_exc().splitlines()[-1]

    results.append(info)

print(json.dumps(results, ensure_ascii=False, indent=2))
