#!/usr/bin/env python3
"""Render TRACKER.md from docs/data/tracker.json.

The GitHub Pages site (docs/index.html) is the interactive tracker. This script
writes a plain-Markdown snapshot of the same data so the tracker is readable in
the repo itself, including on a private repo without Pages.

Usage (from the repo root):
    python tools/build_tracker_md.py
Standard library only.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "docs" / "data" / "tracker.json"
OUT = ROOT / "TRACKER.md"

TRACKS = [
    ("cabinet", "Cabinet", ["Critical dims", "Mockup", "Final CAD", "CAD freeze", "CNC files", "Makerspace cut", "Assemble", "Finish"]),
    ("computer", "Computer", ["Inventory", "Bench build", "Software", "Integrate"]),
    ("controls", "Controllers", ["Design", "Front I/O", "Order", "Build", "Test"]),
]
TRACK_NAME = {t[0]: t[1] for t in TRACKS}
STAGE = {"none": "Not ordered", "ordered": "Ordered", "onhand": "On hand", "installed": "Installed"}
KSTAGE = {"plan": "Not ordered / to model", "ordered": "Ordered", "inhand": "In hand", "modeled": "Modeled"}
DSTATE = {"decided": "Decided", "proposed": "Proposed", "open": "Open", "future": "Later"}
GROUP_ORDER = ["Cabinet", "Computer", "Control panel", "Front I/O"]


def cell(text):
    return str(text if text is not None else "").replace("|", "\\|").replace("\n", " ")


def money(x, dec=True):
    return f"${x:,.2f}" if dec else f"${x:,.0f}"


def order_key(r):
    return (r.get("order") is None, r.get("order") or 0, r["id"])


def ext(r):
    q, u = r.get("qty"), r.get("unit")
    return q * u if isinstance(q, (int, float)) and isinstance(u, (int, float)) else 0


def main():
    d = json.loads(DATA.read_text(encoding="utf-8"))
    meta, tasks, bom, decisions, staging = d.get("meta", {}), d["tasks"], d["bom"], d["decisions"], d["staging"]
    by_id = {t["id"]: t for t in tasks}

    def waiting_on(t):
        if t["status"] == "done":
            return []
        return [by_id[n] for n in t.get("needs", []) if n in by_id and by_id[n]["status"] != "done"]

    def disp(t):
        if t["status"] in ("done", "doing"):
            return t["status"]
        return "wait" if waiting_on(t) else "todo"

    def counts(lst):
        c = {"done": 0, "doing": 0, "wait": 0, "todo": 0}
        for t in lst:
            c[disp(t)] += 1
        c["total"] = len(lst)
        return c

    def bom_totals(rows):
        o = {"Buy": 0.0, "Optional": 0.0, "Future": 0.0, "ordered": 0.0, "check": 0}
        for r in rows:
            e = ext(r)
            if r["status"] in o:
                o[r["status"]] += e
            if r["status"] == "Buy" and r.get("stage") in ("ordered", "onhand", "installed"):
                o["ordered"] += e
            if r["status"] == "Check":
                o["check"] += 1
        return o

    # dependents, for "blocking the most work"
    dep = {}
    for t in tasks:
        for n in t.get("needs", []):
            dep.setdefault(n, []).append(t)

    def unblocks(t):
        seen, stack = set(), [t["id"]]
        while stack:
            for x in dep.get(stack.pop(), []):
                if x["id"] not in seen and x["status"] != "done":
                    seen.add(x["id"])
                    stack.append(x["id"])
        return len(seen)

    L = []
    w = L.append
    w(f"# {meta.get('project', 'Build tracker')}: tracker snapshot")
    w("")
    w(f"Generated from `docs/data/tracker.json` (data as of {meta.get('asOf', '?')}). "
      "Don't edit this file by hand: change the JSON (or use Edit mode on the Pages site and commit the downloaded file), "
      "then run `python tools/build_tracker_md.py`.")
    w("")
    w("## Summary")
    w("")
    w("| Track | Done | In progress | Waiting | Ready | Total | % done | To buy | Ordered |")
    w("|---|---:|---:|---:|---:|---:|---:|---:|---:|")
    for tid, name, _ in TRACKS + [("all", "**All**", [])]:
        lst = tasks if tid == "all" else [t for t in tasks if t["track"] == tid]
        rows = bom if tid == "all" else [r for r in bom if r["track"] == tid]
        c, b = counts(lst), bom_totals(rows)
        pct = round(100 * c["done"] / c["total"]) if c["total"] else 0
        w(f"| {name} | {c['done']} | {c['doing']} | {c['wait']} | {c['todo']} | {c['total']} | {pct}% | {money(b['Buy'], False)} | {money(b['ordered'], False)} |")
    b = bom_totals(bom)
    w("")
    w(f"Parts budget: {money(b['Buy'])} to buy ({money(b['ordered'])} ordered so far), "
      f"{money(b['Optional'])} optional, {money(b['Future'])} for later add-ons. Before shipping and tax; rows marked Est. are placeholders.")
    w("")

    w("## Needs attention")
    w("")
    pend = sorted([x for x in decisions if x["state"] in ("open", "proposed")], key=order_key)
    if pend:
        w("**Decisions open or awaiting an OK**")
        w("")
        for x in pend:
            w(f"- {DSTATE[x['state']]}: **{cell(x['topic'])}** ({TRACK_NAME.get(x['track'], x['track'])}): {cell(x['choice'])}")
        w("")
    checks = [r for r in bom if r["status"] == "Check"]
    if checks:
        w("**Parts to confirm before ordering**")
        w("")
        for r in checks:
            w(f"- `{r['id']}` {cell(r['item'])}: {cell(r.get('notes') or r.get('spec'))}")
        w("")
    blockers = sorted([(unblocks(t), t) for t in tasks if t["status"] != "done"], key=lambda p: (-p[0], order_key(p[1])))
    blockers = [p for p in blockers if p[0] > 0][:6]
    if blockers:
        w("**Blocking the most work** (unfinished tasks waiting on each)")
        w("")
        for n, t in blockers:
            w(f"- {n}: `{t['id']}` {cell(t['title'])} ({TRACK_NAME[t['track']]} · {t['phase']})")
        w("")

    label = {"done": "done", "doing": "in progress", "wait": "waiting", "todo": "ready"}
    for tid, name, phases in TRACKS:
        lst = sorted([t for t in tasks if t["track"] == tid], key=order_key)
        c = counts(lst)
        w(f"## {name}")
        w("")
        w(f"{c['done']} of {c['total']} done · {c['doing']} in progress · {c['wait']} waiting · {c['todo']} ready to start")
        w("")
        extra = [p for p in dict.fromkeys(t["phase"] for t in lst) if p not in phases]
        for ph in phases + extra:
            items = [t for t in lst if t["phase"] == ph]
            if not items:
                continue
            pc = counts(items)
            w(f"### {ph} ({pc['done']}/{pc['total']})")
            w("")
            for t in items:
                ds = disp(t)
                box = "x" if ds == "done" else " "
                tags = [label[ds]] if ds != "done" else []
                if t.get("kind") == "decision":
                    tags.append("decision")
                wo = waiting_on(t)
                line = f"- [{box}] `{t['id']}` **{cell(t['title'])}**"
                if tags:
                    line += " · _" + ", ".join(tags) + "_"
                if wo:
                    line += " · waiting on " + ", ".join(f"`{x['id']}`" for x in wo)
                w(line)
                if t.get("detail"):
                    w(f"  {t['detail']}")
            w("")
        decs = sorted([x for x in decisions if x["track"] == tid], key=order_key)
        if decs:
            w(f"### {name} decisions")
            w("")
            w("| Topic | State | Choice | Notes |")
            w("|---|---|---|---|")
            for x in decs:
                w(f"| {cell(x['topic'])} | {DSTATE.get(x['state'], x['state'])} | {cell(x['choice'])} | {cell(x.get('note'))} |")
            w("")

    w("## Bill of materials")
    w("")
    groups = {}
    for r in sorted(bom, key=order_key):
        groups.setdefault(r["group"], []).append(r)
    for g in sorted(groups, key=lambda x: GROUP_ORDER.index(x) if x in GROUP_ORDER else 99):
        rows = groups[g]
        t = bom_totals(rows)
        w(f"### {g} ({money(t['Buy'])} to buy" + (f", {money(t['Optional'])} optional" if t["Optional"] else "") + ")")
        w("")
        w("| ID | Part | Spec | Qty | Unit | Ext | Status | Stage | Source |")
        w("|---|---|---|---:|---:|---:|---|---|---|")
        for r in rows:
            unit = money(r["unit"]) if isinstance(r.get("unit"), (int, float)) else "?"
            e = money(ext(r)) if isinstance(r.get("unit"), (int, float)) else "–"
            src = f"[{r['source'].split('/')[2].removeprefix('www.')}]({r['source']})" if (r.get("source") or "").startswith("https://") else ""
            basis = f" ({r['basis']})" if r.get("basis") == "Est." else ""
            w(f"| `{r['id']}` | {cell(r['item'])} | {cell(r['spec'])} | {r.get('qty', '')} | {unit}{basis} | {e} | {r['status']} | {STAGE.get(r.get('stage') or 'none', r.get('stage'))} | {src} |")
        w("")

    dims = [r for r in sorted(bom, key=order_key) if r.get("dims")]
    if dims:
        w("### Design data")
        w("")
        for r in dims:
            w(f"- `{r['id']}` **{cell(r['item'])}**: {r['dims']}")
        w("")

    w("## Control panel design staging")
    w("")
    for ph, title in (("fit", "Stage 1: mechanical fitment"), ("look", "Stage 2: lighting and aesthetics")):
        rows = sorted([r for r in staging if (r.get("phase") or "fit") == ph], key=order_key)
        if not rows:
            continue
        w(f"### {title}")
        w("")
        w("| ID | Part | Role | Buy | CAD source | Stage |")
        w("|---|---|---|---|---|---|")
        for r in rows:
            if (r.get("qty") or 0) > 0:
                unit = r.get("unit")
                buy = "Free" if unit == 0 else f"{r['qty']} x {money(unit) if isinstance(unit, (int, float)) else '?'}"
                buy += f" ({r['vendor']})" if r.get("vendor") else ""
            else:
                buy = r.get("vendorNote") or "No sample"
            cad = r.get("cad", "")
            if r.get("cadUrl"):
                cad = f"[{cad}]({r['cadUrl']})"
            w(f"| `{r['id']}` | {cell(r['part'])} | {cell(r.get('role'))} | {cell(buy)} | {cad} | {KSTAGE.get(r.get('stage') or 'plan')} |")
        w("")

    OUT.write_text("\n".join(L).rstrip() + "\n", encoding="utf-8")
    print(f"Wrote {OUT.relative_to(ROOT)} ({len(tasks)} tasks, {len(bom)} parts, {len(decisions)} decisions)")


if __name__ == "__main__":
    main()
