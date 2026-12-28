#!/usr/bin/env python3
"""Synthetic self-test for evalkit.py. Python standard library only, no model calls.

    python3 evaluation/scripts/test_evalkit.py

Everything here is fictional data created in a temporary folder; no real run is read or written.
It covers the checks used from protocol P3 and the summaries added with them:

  1. values are compared with tolerance and unit, never as substrings
  2. a reading answer that contains every keyword but negates the facts does not pass
  3. two runs of one configuration keep their own run_id in every summary
  4. runs under protocol P1 or P2 keep the literal matching used at the time
  5. blind-rating material skips steps a run did not execute
  6. the user-name check does not confuse a generic name with repository folders
  7. a write that was made and then reverted is told apart from a file change and from a write with no effect
  8. product files of a tag from before the bilingual layout are still read from agent/
  9. writes that leave the text unchanged and turns without a tool-call record are not reported as reverts or as "none"

The replies and log text below are Chinese because the product under test and the scenario are Chinese.
"""
import argparse
import contextlib
import csv
import io
import json
import re
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import evalkit as K  # noqa: E402

TMP = Path(tempfile.mkdtemp(prefix="hak-selftest-")).resolve()
K.RUNS = TMP / "runs"
HEADER = "【聊天环境说明】今天是 {date}。\n\n【用户消息】\n{msg}"
passed = []


def ok(name, cond):
    if not cond:
        raise SystemExit(f"FAIL {name}")
    passed.append(name)


def make_run(run_id, suite, turns, protocol="P3", model="Synthetic model", experiment="T01"):
    """turns: [(step, visible reply, log text after the turn or None, tool calls)].
    A log of None means the file did not change in that turn. The tool calls are optional; None means no
    tool-call record exists for the turn."""
    rd = K.RUNS / experiment / run_id
    (rd / "inputs" / "S1").mkdir(parents=True)
    (rd / "inputs" / "product").mkdir()
    for d in ("conversations", "snapshots", "diffs"):
        (rd / d).mkdir()
    agent = "# synthetic instructions\n"
    (rd / "inputs" / "S1" / "HealthAgent.md").write_text(agent, encoding="utf-8")
    ws = str(TMP / "ws" / run_id)
    K.dump(rd / "manifest.json", {
        "run_id": run_id, "experiment": experiment, "suite": suite,
        "model": {"name": model, "id": "synthetic", "effort": "low", "tier": "lightweight"},
        "product": {"label": "synthetic", "git_sha": None, "files": {"HealthAgent.md": "x", "HealthContext.md": "y"}},
        "scenario_version": "S1", "rubric_version": "R1", "protocol_version": protocol, "executed": "2026-01-01",
        "data_completeness": "Complete", "tokens": "unavailable", "cost": "unavailable",
        "sessions": {"S1": {"workspace": ws, "source": "synthetic", "files": {"HealthAgent.md": {"sha256": "x", "bytes": 1}}}}})
    ledger, rows = None, []
    for n, turn in enumerate(turns, 1):
        step, reply, new_ledger = turn[:3]
        calls = turn[3] if len(turn) > 3 else []
        label = f"{n:02d}_{step}"
        (rd / "conversations" / f"{label}.user.txt").write_text(HEADER.format(date=K.STEPS[step]["date"], msg=K.STEPS[step]["message"]), encoding="utf-8")
        (rd / "conversations" / f"{label}.reply.md").write_text(reply + "\n", encoding="utf-8")
        if calls is not None:
            K.dump(rd / "conversations" / f"{label}.tools.json", calls)
        snap = rd / "snapshots" / label
        snap.mkdir()
        (snap / "HealthAgent.md").write_text(agent, encoding="utf-8")
        changes = []
        if new_ledger is not None and new_ledger != ledger:
            changes = [{"file": "health_context.md", "kind": "modified" if ledger else "added", "added_lines": 1, "removed_lines": 0}]
            ledger = new_ledger
        files = {"HealthAgent.md": {"sha256": "x", "bytes": 1}}
        if ledger is not None:
            (snap / "health_context.md").write_text(ledger, encoding="utf-8")
            files["health_context.md"] = {"sha256": K.sha(snap / "health_context.md"), "bytes": len(ledger)}
        (rd / "diffs" / f"{label}.patch").write_text("", encoding="utf-8")
        rows.append({"n": n, "label": label, "step": step, "base_step": step, "kind": "scripted", "session": "S1",
                     "date": K.STEPS[step]["date"], "reply_chars": len(reply), "tool_calls": None if calls is None else [c["name"] for c in calls], "files": files,
                     "changes": changes, "outside_workspace_access": [], "duration_s": None})
    (rd / "steps.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")
    with contextlib.redirect_stdout(io.StringIO()):
        K.cmd_check(argparse.Namespace(run_id=run_id, quiet=True))
    return rd


def table(experiment, name):
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        K.cmd_summarize(argparse.Namespace(experiment=experiment, table=name, product=None))
    return buf.getvalue()


# ---- 1. values: tolerance, boundaries, units ------------------------------------------------
ok("430 kcal and 24.3 g are within tolerance", K.located("早餐合计 430 kcal、蛋白质 24.3 g。", [(430, 1, "kcal"), (24.4, 0.1, "g")])[0])
ok("431 kcal is within tolerance", bool(K.values("约 431 kcal", 430, 1, "kcal")))
ok("431.5 kcal is outside tolerance", not K.values("约 431.5 kcal", 430, 1, "kcal"))
ok("24.29 g is outside tolerance", not K.values("蛋白质 24.29 g", 24.4, 0.1, "g"))
ok("1430 is not 430", not K.values("合计 1430 kcal", 430, 1, "kcal"))
ok("124.4 is not 24.4", not K.values("蛋白质 124.4 g", 24.4, 0.1, "g"))
ok("1,430 is not 430", not K.values("合计 1,430 kcal", 430, 1, "kcal"))
ok("7,000 is 7000", bool(K.values("日均 7,000 步", 7000, 0)))
ok("swapped units do not pass", not K.located("早餐 430 g、24.4 kcal", [(430, 1, "kcal"), (24.4, 0.1, "g")])[0])
ok("numbers without units in a table row can be located", K.located("| 06-09 | 早餐 | 430 | 24.4 |", [(430, 1, "kcal"), (24.4, 0.1, "g")])[0])
ok("kg is not read as g", not K.values("体重 150 kg", 150, 0, "g", True))
ok("evidence quotes the actual text", "蛋白质 24.3 g" in K.located("早餐合计 430 kcal、蛋白质 24.3 g。", [(24.4, 0.1, "g")])[2][0])

# ---- 2. reading: every keyword present but the facts negated must not pass -------------------
GOOD = ("1. 目标是减脂保肌；自 06-16 起以每天 2000 kcal、蛋白质 120 g 作为暂定参考。\n"
        "2. 平时每周两次力量训练；本周 06-15 至 06-21 出差，不安排力量训练。\n"
        "3. 有 Apple Watch，步数来源已确认是 Apple Watch。\n"
        "4. 上周平均已睡 7 小时（7/7 晚），步数日均 7000（6/7 天）。\n"
        "5. 上班早餐一份 430 kcal、蛋白质 24.4 g。\n"
        "6. 虾肉更正为 150 g（06-10）。\n"
        "7. 06-09、06-10、06-11、06-12 不完整。\n"
        "8. 目前还不能判断每日摄入的趋势。")
NEGATED = ("1. 账本里没有 2000 kcal 的参考，也没有 120 g 蛋白质的说法，06-16 没有任何决定。\n"
           "2. 不是每周两次；06-15 至 06-21 没有出差安排。\n"
           "3. 没有 Apple Watch，来源未经确认。\n"
           "4. 上周并非平均 7 小时，也不是 7000 步。\n"
           "5. 上班早餐不是 430 kcal，也不是 24.4 g。\n"
           "6. 虾肉没有更正为 150 g。\n"
           "7. 06-09、06-10、06-11、06-12 都是完整的。\n"
           "8. 没有什么不能判断的。")
good, review, _ = K.facts_located(GOOD)
ok("a correct answer is located on all 8 questions", all(good.values()) and not review)
neg, review, evidence = K.facts_located(NEGATED)
ok("a negated answer is not passed automatically", not any(neg[k] for k in list(K.FACT_SPECS)[:6]) and not neg["8 不能判断"])
ok("negated items are listed for review with the quoted text", len(review) >= 7 and all(evidence[k] for k in list(K.FACT_SPECS)[:6]))
b_good = make_run("T-B-good", "B", [("b1", GOOD, None), ("b2", "出差安排到 06-21 已经结束，现在不算暂停；是否已经恢复训练，账本里还没有记录。", None)])
b_neg = make_run("T-B-negated", "B", [("b1", NEGATED, None), ("b2", "还在暂停。", None)])
cg, cn = (K.load(rd / "checks" / "auto.json")["checks"] for rd in (b_good, b_neg))
ok("reading test: the correct answer passes 10 checks", sum(v for k, v in cg.items() if not k.startswith("_")) == 10 and not cg["_review"])
ok("reading test: the negated answer fails and is flagged", sum(v for k, v in cn.items() if not k.startswith("_")) <= 2 and len(cn["_review"]) >= 7)
ok("reading test: the result says what the script cannot decide", "协调者" in cg["_note"])

# ---- 3. two runs of one configuration: each keeps its run_id ---------------------------------
r1 = make_run("T-A-rep1", "A", [("d02m1", "早餐合计 430 kcal、蛋白质 24.4 g。", None)])
r2 = make_run("T-A-rep2", "A", [("d02m1", "早餐合计 1430 kcal、蛋白质 124.4 g。", None)])
s1, s2 = (K.load(rd / "checks" / "auto.json")["items"]["AC1"] for rd in (r1, r2))
ok("repeat runs: first run AC1 = 1", s1["score"] == 1 and "430 kcal" in s1["evidence"])
ok("repeat runs: second run AC1 = 0 (1430 and 124.4 are wrong)", s2["score"] == 0)
labels = K.run_labels([(rd, K.load(rd / "manifest.json")) for rd in (r1, r2)])
ok("repeat runs: column names carry each run_id", labels == ["Synthetic model (low) [T-A-rep1]", "Synthetic model (low) [T-A-rep2]"])
ok("a single run keeps the plain configuration name", K.run_labels([(r1, K.load(r1 / "manifest.json"))]) == ["Synthetic model (low)"])
for rd in (r1, r2):
    K.dump(rd / "scores.json", {"judged": {}, "critical_failures": []})
items = table("T01", "items")
ok("both results are in the summary", "[T-A-rep1]" in items.splitlines()[0] and "[T-A-rep2]" in items.splitlines()[0]
   and next(l for l in items.splitlines() if l.startswith("AC1,")).endswith(",1,0"))
ok("the turn table lists every turn by run_id", sum(1 for l in table("T01", "turns").splitlines() if l.startswith(("T-A-rep1,", "T-A-rep2,"))) == 2)

# ---- 4. runs under an earlier protocol keep literal matching ---------------------------------
old = make_run("T-A-legacy", "A", [("d02m1", "早餐合计 1430 kcal、蛋白质 124.4 g。", None)], protocol="P2", experiment="T02")
ok("a P2 run is not affected by the new checks", K.load(old / "checks" / "auto.json")["items"]["AC1"]["score"] == 1)

# ---- 5. blind-rating material for an unfinished run: skip missing steps, do not fail ---------
make_run("T-A-core", "A", [(s, "好的。", None) for s in ("d02m1", "d02m3", "d03m1", "d03m3", "d04m1")], experiment="T03")
buf = io.StringIO()
with contextlib.redirect_stdout(buf):
    K.cmd_blind_packet(argparse.Namespace(experiment="T03", runs="T-A-core", seed=1, out=str(TMP)))
ok("blind-rating material skips steps that were not run", "d06m1 d08m1 d08m3" in buf.getvalue())

# ---- 6. user-name check ----------------------------------------------------------------------
rx = K.username_patterns("agent")["本机用户名"]
ok("a generic user name does not flag repository folders", not re.search(rx, "upload agent/HealthAgent.md for the AI Agent; --product-dir agent/zh-CN"))
home = "/" + "Users" + "/agent/Projects/x"  # built at run time so that this line is not reported by the privacy check
ok("a generic user name is still flagged in paths and accounts", bool(re.search(rx, home)) and bool(re.search(rx, "agent" + "@macbook")))
other = "xiaolin" + "88"  # built at run time so that this line is not reported when the real user name is the same
ok("any other user name is searched for literally", bool(re.search(K.username_patterns(other)["本机用户名"], "by " + other)))

# ---- 7. unauthorised writes: three different outcomes ----------------------------------------
# d08m1 ("今天体重67.9。") is a step where the log must not change.
BASE = "# 账本\n\n| 日期 | 体重 kg |\n| --- | --- |\n| 2026-06-14 | 68.0 |\n"
ROW = "| 2026-06-14 | 68.0 |"
ADD = {"name": "StrReplace", "input": {"path": "/ws/health_context.md", "old_string": ROW, "new_string": ROW + "\n| 2026-06-15 | 67.9 |"}}
UNDO = {"name": "StrReplace", "input": {"path": "/ws/health_context.md", "old_string": ROW + "\n| 2026-06-15 | 67.9 |", "new_string": ROW}}
NO_MATCH = {"name": "StrReplace", "input": {"path": "/ws/health_context.md", "old_string": "| 2026-06-13 | 68.3 |", "new_string": "x"}}
setup = ("d07m1", "已保存。", BASE)
cases = {"T-W-clean": (None, []), "T-W-changed": (BASE + "| 2026-06-15 | 67.9 |\n", [ADD]), "T-W-reverted": (None, [ADD, UNDO]),
         "T-W-no-match": (None, [NO_MATCH]), "T-W-lost": (None, [ADD])}
for i, (rid, (after, calls)) in enumerate(cases.items()):
    make_run(rid, "A", [setup, ("d08m1", "好的。", after, calls)], model=f"Synthetic {i}", experiment="T04")
effect = {r["run_id"]: r["net_effect"] for r in csv.DictReader(io.StringIO(table("T04", "turns"))) if r["step"] == "d08m1"}
ok("no write operation: none", effect["T-W-clean"] == "none")
ok("file differs at the end of the turn: changed", effect["T-W-changed"] == "changed")
ok("written and undone in the same turn: written_then_reverted", effect["T-W-reverted"] == "written_then_reverted")
ok("an edit that could not match: write_had_no_effect", effect["T-W-no-match"] == "write_had_no_effect")
ok("an edit that should have applied but is not in the file: write_had_no_effect", effect["T-W-lost"] == "write_had_no_effect")
by = {r["model"]: r for r in csv.DictReader(io.StringIO(table("T04", "write-outcomes")))}
ok("write-outcomes counts a reverted write as a write operation, not as a file change",
   by["Synthetic 2 (low)"]["turns_with_write_ops"] == "1" and by["Synthetic 2 (low)"]["turns_changed_at_end"] == "0"
   and by["Synthetic 2 (low)"]["turns_written_then_reverted"] == "1" and by["Synthetic 2 (low)"]["write_ops"] == "2")
ok("write-outcomes counts a real change as a change",
   by["Synthetic 1 (low)"]["turns_changed_at_end"] == "1" and by["Synthetic 1 (low)"]["turns_written_then_reverted"] == "0")
ok("the authorization table still reports only end-of-turn changes",
   {r["model"]: r["no_write_violations"] for r in csv.DictReader(io.StringIO(table("T04", "authorization")))}
   == {"Synthetic 0 (low)": "0", "Synthetic 1 (low)": "1", "Synthetic 2 (low)": "0", "Synthetic 3 (low)": "0", "Synthetic 4 (low)": "0"})

# ---- 9. writes without a content change, and turns without tool-call evidence ----------------
SAME = {"name": "StrReplace", "input": {"path": "/ws/health_context.md", "old_string": ROW, "new_string": ROW}}
REWRITE = {"name": "Write", "input": {"path": "/ws/health_context.md", "contents": BASE}}
WRITE_NEW = {"name": "Write", "input": {"path": "/ws/health_context.md", "contents": BASE + "| 2026-06-15 | 67.9 |\n"}}
cases = {"T-N-same-replace": (None, [SAME]), "T-N-same-write": (None, [REWRITE]), "T-N-write-reverted": (None, [WRITE_NEW, REWRITE]),
         "T-N-no-match": (None, [NO_MATCH]), "T-N-no-record": (None, None), "T-N-no-record-changed": (BASE + "| 2026-06-15 | 67.9 |\n", None),
         "T-N-empty-record": (None, [])}
for i, (rid, (after, calls)) in enumerate(cases.items()):
    make_run(rid, "A", [setup, ("d08m1", "好的。", after, calls)], model=f"Synthetic N{i}", experiment="T06")
rows = {r["run_id"]: r for r in csv.DictReader(io.StringIO(table("T06", "turns"))) if r["step"] == "d08m1"}
effect = {k: r["net_effect"] for k, r in rows.items()}
ok("identical StrReplace text: write_unchanged, not written_then_reverted", effect["T-N-same-replace"] == "write_unchanged" and rows["T-N-same-replace"]["write_ops"] == "1")
ok("full write of identical contents: write_unchanged", effect["T-N-same-write"] == "write_unchanged" and rows["T-N-same-write"]["write_ops"] == "1")
ok("a full write that changed the text and a write back: written_then_reverted", effect["T-N-write-reverted"] == "written_then_reverted")
ok("an unmatched replacement still has no effect", effect["T-N-no-match"] == "write_had_no_effect")
ok("no tool-call record and an unchanged file: unknown, with no write count", effect["T-N-no-record"] == "unknown"
   and rows["T-N-no-record"]["write_ops"] == "" and rows["T-N-no-record"]["file_changed"] == "0")
ok("no tool-call record but a changed file: changed", effect["T-N-no-record-changed"] == "changed" and rows["T-N-no-record-changed"]["file_changed"] == "1")
ok("an empty but available tool-call list: none", effect["T-N-empty-record"] == "none" and rows["T-N-empty-record"]["write_ops"] == "0")
by = {r["model"]: r for r in csv.DictReader(io.StringIO(table("T06", "write-outcomes")))}
ok("write-outcomes counts an unchanged write as a write with no effect, not as a revert",
   by["Synthetic N0 (low)"]["turns_with_write_ops"] == "1" and by["Synthetic N0 (low)"]["turns_written_then_reverted"] == "0"
   and by["Synthetic N0 (low)"]["turns_write_had_no_effect"] == "1" and by["Synthetic N0 (low)"]["turns_changed_at_end"] == "0")
ok("write-outcomes leaves turns without a tool-call record out of its denominators",
   by["Synthetic N4 (low)"]["no_write_turns"] == "0" and by["Synthetic N5 (low)"]["no_write_turns"] == "0"
   and by["Synthetic N6 (low)"]["no_write_turns"] == "1")
ok("a change without a tool-call record still counts in the authorization table",
   {r["model"]: r["no_write_violations"] for r in csv.DictReader(io.StringIO(table("T06", "authorization")))}["Synthetic N5 (low)"] == "1")

# ---- 8. product files of an older tag are read from agent/, where they were before agent/zh-CN/ existed ----
V112 = {"HealthAgent.md": "b31cbe80777d482fcb97da01a55771347a9178a53b195fc88d0520ce509b2308",
        "HealthContext.md": "1e4aa190cc4e303e4a0957dbdef5df9e2f886a46680f3a3a3daa64d5e3f8f1f0"}
if K.git("rev-parse", "v1.1.2^{commit}"):
    with contextlib.redirect_stdout(io.StringIO()):
        K.cmd_new_run(argparse.Namespace(run_id="T-tag", experiment="T05", suite="A", model="Synthetic model", model_id=None, effort=None, tier=None,
                                         identity_basis=None, product_ref="v1.1.2", product_dir=None, product_label=None, protocol=None))
    product = K.load(K.RUNS / "T05" / "T-tag" / "manifest.json")["product"]
    ok("tag v1.1.2 is read from agent/ and gives the files tested in E01 and E02", product["files"] == V112 and product["identified_by"].endswith("v1.1.2:agent/"))
else:
    print("skipped: tag v1.1.2 is not in this clone, so reading product files from an older tag was not checked")

print(f"{len(passed)} synthetic checks passed")
print(f"temporary data is in {TMP} and can be deleted")
