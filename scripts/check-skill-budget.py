#!/usr/bin/env python3
"""check-skill-budget.py — fail when the skill listing or SessionStart payload exceeds budget.

Usage: python3 scripts/check-skill-budget.py [--root DIR]
Exit 1 on any violation, else print OK and exit 0.
"""
import argparse, json, os, re, subprocess, sys, tempfile
from pathlib import Path

LISTING_MAX = 10000
CORE_MAX = 350
REF_MAX = 90
TASK_BRIEF_MAX_BYTES = 3072
PAYLOAD_MAX = 1500
EN_DIRS = ("skills", "agents", "hooks", "scripts", ".githooks")
NON_EN = re.compile("[\u0400-\u04ff]")
LANG_NAMES = re.compile(r"\b(?:Russian|Ukrainian|Belarusian|Chinese|Japanese|Korean|Spanish|German|French"
                        r"|Portuguese|Italian|Arabic|Hindi|Turkish)\b")
ABSENT_FILES = ("FLOW.yaml", "capability-map", "project-state.template.yaml", "protected.yaml")
CORE = {
    "task-brief", "requirements-gathering", "brainstorm", "decomposition", "dev",
    "systematic-debugging", "incident-triage", "code-review", "receiving-code-review",
    "verification-before-completion", "refactoring", "service-architecture",
    "system-architecture", "orchestration", "research-methodology", "codebase-archaeology",
}


def unquote(v):
    v = v.strip()
    if len(v) >= 2 and v[0] == v[-1] == '"':
        try:
            return json.loads(v)  # YAML double-quoted escapes ~ JSON for our use
        except ValueError:
            return v[1:-1].replace('\\"', '"')
    if len(v) >= 2 and v[0] == v[-1] == "'":
        return v[1:-1].replace("''", "'")
    return v


def frontmatter(text):
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return {}
    out, i = {}, 1
    while i < len(lines) and lines[i].strip() != "---":
        m = re.match(r"^([A-Za-z0-9_-]+):\s*(.*)$", lines[i])
        i += 1
        if not m:
            continue
        key, val = m.group(1), m.group(2)
        if re.match(r"^[>|][+-]?$", val.strip()):
            parts = []
            while i < len(lines) and lines[i].strip() != "---" and (not lines[i].strip() or lines[i][0] in " \t"):
                parts.append(lines[i].strip())
                i += 1
            val = " ".join(parts)
        else:
            val = unquote(val)
        out[key] = " ".join(val.split())
    return out


def hook_len(root, project_dir, fails, label):
    env = {"PATH": os.environ.get("PATH", ""), "HOME": os.environ.get("HOME", ""),
           "CLAUDE_PLUGIN_ROOT": "/" + "x" * 99, "COMFANION_USAGE_LOG": "0",
           "CLAUDE_PROJECT_DIR": project_dir}
    stdin = '{"session_id":"budget-check","hook_event_name":"SessionStart"}'
    try:
        r = subprocess.run(["bash", str(root / "hooks" / "session-start")], input=stdin, env=env,
                           capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.TimeoutExpired) as e:
        fails.append(f"hook ({label}) did not run: {e}")
        return None
    if r.returncode != 0:
        fails.append(f"hook ({label}) exited {r.returncode}: {r.stderr.strip()[:120]}")
        return None
    try:
        ctx = json.loads(r.stdout)["hookSpecificOutput"]["additionalContext"]
    except (ValueError, KeyError, TypeError):
        fails.append(f"hook ({label}) output is not valid SessionStart JSON")
        return None
    if "comfanion:task-brief" not in ctx:
        fails.append(f"hook ({label}) payload does not contain the router (comfanion:task-brief)")
    return len(ctx)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    root = Path(ap.parse_args().root).resolve()
    fails, rows, total = [], [], 0

    for sk in sorted((root / "skills").glob("*/SKILL.md")):
        d = sk.parent.name
        fm = frontmatter(sk.read_text(encoding="utf-8"))
        name, desc = fm.get("name", ""), fm.get("description", "")
        tier = "off" if fm.get("disable-model-invocation", "").lower() == "true" else ("core" if d in CORE else "ref")
        rows.append((d, tier, len(desc)))
        if name != d:
            fails.append(f"{d}: frontmatter name '{name}' != directory name")
        if not desc:
            fails.append(f"{d}: no description")
        if tier == "core" and len(desc) > CORE_MAX:
            fails.append(f"{d}: core description {len(desc)} > {CORE_MAX}")
        if tier == "ref" and len(desc) > REF_MAX:
            fails.append(f"{d}: ref description {len(desc)} > {REF_MAX}")
        if tier != "off":
            total += len(f"- comfanion:{d}: {desc}\n")
        for ref in ABSENT_FILES:
            if ref in desc:
                fails.append(f"{d}: description references {ref}")
    tiers = {d: t for d, t, _ in rows}
    for c in sorted(CORE):
        if c not in tiers:
            fails.append(f"core skill missing: {c}")
        elif tiers[c] == "off":
            fails.append(f"core skill disabled (disable-model-invocation): {c}")
    if total > LISTING_MAX:
        fails.append(f"listing {total} > {LISTING_MAX}")

    tb = root / "skills" / "task-brief" / "SKILL.md"
    if not tb.is_file():
        fails.append("skills/task-brief/SKILL.md is missing")
    elif tb.stat().st_size > TASK_BRIEF_MAX_BYTES:
        fails.append(f"skills/task-brief/SKILL.md {tb.stat().st_size} bytes > {TASK_BRIEF_MAX_BYTES}")

    sizes = []
    with tempfile.TemporaryDirectory() as empty, tempfile.TemporaryDirectory() as withstate:
        Path(withstate, "project-state.yaml").write_text("")
        for label, pd in (("no state", empty), ("with state", withstate)):
            n = hook_len(root, pd, fails, label)
            sizes.append(n)
            if n is not None and n > PAYLOAD_MAX:
                fails.append(f"payload ({label}) {n} > {PAYLOAD_MAX}")
    if None not in sizes and sizes[0] == sizes[1]:
        fails.append("payload identical with and without project-state.yaml (state line must be conditional)")

    banned = [re.compile("pony" + "tail", re.I), re.compile("cave" + "man", re.I)]
    me = Path(__file__).resolve()
    for dp, dns, fns in os.walk(root):
        dns[:] = [x for x in dns if x != ".git" and not os.path.islink(os.path.join(dp, x))
                  and not os.path.exists(os.path.join(dp, x, ".git"))]  # skip nested repos/worktrees
        for fn in fns:
            p = os.path.join(dp, fn)
            rel = os.path.relpath(p, root)
            en = rel.split(os.sep)[0] in EN_DIRS and Path(p).resolve() != me
            try:
                lines = Path(p).read_text(encoding="utf-8").splitlines()
            except (OSError, UnicodeDecodeError):
                continue
            for n, line in enumerate(lines, 1):
                if any(b.search(line) for b in banned):
                    fails.append(f"third-party name at {rel}:{n}")
                if en and NON_EN.search(line):
                    fails.append(f"non-English text at {rel}:{n}")
                if en and LANG_NAMES.search(line):
                    fails.append(f"language name at {rel}:{n}")

    print(f"{'skill':42} {'tier':5} desc")
    for d, t, n in rows:
        print(f"{d:42} {t:5} {n}")
    counts = {t: sum(1 for _, x, _ in rows if x == t) for t in ("core", "ref", "off")}
    print(f"tiers: core={counts['core']} ref={counts['ref']} off={counts['off']}")
    print(f"listing: {total} / {LISTING_MAX} (headroom {LISTING_MAX - total})")
    print(f"payload: no-state={sizes[0]} with-state={sizes[1]} (max {PAYLOAD_MAX})")
    for f in fails:
        print(f"FAIL: {f}")
    if fails:
        sys.exit(1)
    print("OK")


if __name__ == "__main__":
    main()
