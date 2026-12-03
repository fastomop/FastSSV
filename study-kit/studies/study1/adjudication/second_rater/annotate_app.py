"""Second-rater annotation app: a lightweight Streamlit UI over tasks/*.csv.

Run inside this folder (dependencies are declared in pyproject.toml):
    uv run streamlit run annotate_app.py
Labels are saved per rater and task to labels/<rater>_<task>.csv after every item; resume is automatic.
No other rater's labels are ever loaded.
"""

from __future__ import annotations

import csv
import html
import io
import json
import os
import re
import threading
from datetime import datetime
from pathlib import Path

import streamlit as st

HERE = Path(__file__).parent

# Official CDM v5.4 column lists per table (specification data only, no validation logic).
_CDM_JSON = HERE / "cdm_columns.json"
CDM_COLUMNS: dict[str, list[str]] = json.loads(_CDM_JSON.read_text()) if _CDM_JSON.exists() else {}
TASKS, LABELS, HISTORY = HERE / "tasks", HERE / "labels", HERE / "history"
RATERS = HERE / "raters.json"

ERROR_LABELS = ["true_positive", "false_positive", "out_of_scope"]
WARNING_LABELS = ["advisory_appropriate", "underclaimed", "false_observation", "out_of_scope"]
# Stored codes stay as in the primary sheets and the protocol; the annotator sees plain verdicts.
DISPLAY = {
    "true_positive": "Real error — the flag is right",
    "false_positive": "Not an error — the flag is wrong",
    "out_of_scope": "Not about OMOP — temp / pipeline table",
    "advisory_appropriate": "Worth a look — the warning is right",
    "underclaimed": "Real error — should have been an error, not a warning",
    "false_observation": "Nothing there — the warning is wrong",
    "yes": "Has an error",
    "no": "No error found",
}


def show(code: str) -> str:
    return DISPLAY.get(code, code)


SHORT = {
    "true_positive": "real error",
    "false_positive": "not an error",
    "out_of_scope": "not OMOP",
    "advisory_appropriate": "worth a look",
    "underclaimed": "should be error",
    "false_observation": "nothing there",
    "yes": "has error",
    "no": "no error",
}


TASK_ORDER = [
    "agent_errors",
    "expert_errors",
    "expert_warnings",
    "agent_warnings",
    "blind_sample",
    "expert_units",
    "r4_errors",
]  # warm-up first

TASK_META = {
    "expert_errors": {
        "title": "Expert-corpus error patterns",
        "labels": ERROR_LABELS,
        "badge": ":red-badge[error severity]",
        "what": (
            "FastSSV flagged an **error** on a query written by OMOP experts (from the OHDSI HADES / DARWIN "
            "packages). An error flag claims the query's results would be wrong. Your job: is the flag right?\n\n"
            "**Why more than one query?** Expert code is templated, so the *same* flag (same rule, same message) "
            "often fires on many near-identical queries — sometimes thousands. You give **one verdict per flag**. "
            "Judge it on the first query; the other tabs show two more places the identical flag fired, in case "
            "you want to confirm your verdict carries over. If it would not, label the majority and say so "
            "in the evidence."
        ),
        "rules": """
1. **Is what the flag describes really in the query?** Look for the named column/table/pattern. Not there → **Not an error**.
2. **Is the flagged thing part of the OMOP CDM?** A temp table, a scratch or results table the pipeline created → **Not about OMOP**.
3. **Would it make the query's results wrong (or the query fail)?** Yes → **Real error**. No → **Not an error** — and if it is real but only "worth a look", still *Not an error* here; write `severity_misassigned` in the evidence.""",
    },
    "expert_warnings": {
        "title": "Expert-corpus warning patterns",
        "labels": WARNING_LABELS,
        "badge": ":orange-badge[warning severity]",
        "what": (
            "Same set-up as the expert errors (one verdict per flag; the extra tabs are optional), but these "
            "flags are **warnings**: the tool only says the pattern is *worth a look*, not that the results are "
            "wrong. Decide whether that was right, too weak (it is really an error), or wrong (nothing there)."
        ),
        "rules": """
Same three questions as for errors, with one extra outcome:
1. **Is what the warning describes really in the query?** Not there → **Nothing there — the warning is wrong**.
2. **Is it part of the OMOP CDM?** A temp, scratch or results table → **Not about OMOP**.
3. **Would it make the query's results wrong?** Yes → **Real error — should have been an error**. No → **Worth a look — the warning is right** (a deliberate idiom, something handled elsewhere in the query, or a judgment call all count as "worth a look").""",
    },
    "agent_errors": {
        "title": "Agent-generated query errors",
        "labels": ERROR_LABELS,
        "badge": ":red-badge[error severity]",
        "what": (
            "These queries were written by an AI agent answering clinical questions. Each item is one error "
            "finding — the same rule and the same message — which may have fired on several queries; you give "
            "**one verdict per finding**, judged on the first query, with the other tabs there if you want to "
            "confirm it carries over. Made-up columns or tables and source-vs-standard concept mix-ups are "
            "common here."
        ),
        "rules": """
1. **Pattern present in the SQL?** No → **Not an error**.
2. **About the OMOP CDM?** Non-CDM object → **Not about OMOP**.
3. **Would it make the results wrong (or the query fail)?** Yes → **Real error**, otherwise **Not an error**.""",
    },
    "blind_sample": {
        "title": "Blinded unflagged sample",
        "labels": ["no", "yes"],
        "badge": ":blue-badge[SQL only — no finding shown]",
        "what": (
            "Here you see **only the SQL** — the tool's output is hidden. Most of these queries passed the tool "
            "clean; a few contain known errors as a check. Does the query have an error that would make its "
            "results wrong or make it fail? Think: tables/columns that don't exist in CDM v5.4, standard vs "
            "source concepts, missing hierarchy expansion, joins, dates, plain logic."
        ),
        "rules": """
- **No error found** — no description needed.
- **Has an error** — describe it in one sentence (what is wrong and why the results would be wrong).

Do not guess. If you are unsure, choose **No error found** with confidence **low** and explain your doubt in the description.""",
    },
}

TASK_META["expert_units"] = {
    "title": "Expert error units, one query each (A10)",
    "labels": ERROR_LABELS,
    "badge": ":red-badge[error severity]",
    "what": (
        "Each item is **one** expert query on which an error flag fired. Earlier, these queries received the "
        "verdict of a similar query from the same flag; here each is judged **on its own**, because the right "
        "answer can depend on the surrounding query. Judge only the query shown."
    ),
    "rules": TASK_META["expert_errors"]["rules"],
}

TASK_META["agent_warnings"] = {
    "title": "Agent-generated query warnings",
    "labels": WARNING_LABELS,
    "badge": ":orange-badge[warning severity]",
    "what": (
        "The same AI-generated queries as the first task, but these flags are **warnings**: the tool only "
        "says the pattern is *worth a look*, not that the results are wrong. Warnings are by far the largest "
        "part of what the validator reports on this corpus, and nothing about them has been checked yet — "
        "this task is what decides whether that volume means anything.\n\n"
        "Items here group flags by message *shape* rather than exact wording, so one verdict covers many "
        "near-identical claims. Judge it on the query shown; the other tabs are there if you want to confirm "
        "the verdict carries over, and say so in the evidence if it does not."
    ),
    "rules": """
Same three questions as the expert warnings:
1. **Is what the warning describes really in the query?** Not there → **Nothing there — the warning is wrong**.
2. **Is it part of the OMOP CDM?** A temp, scratch or results table → **Not about OMOP**.
3. **Would it make the query's results wrong?** Yes → **Real error — should have been an error**. No → **Worth a look — the warning is right** (a deliberate idiom, something handled elsewhere in the query, or a judgment call all count as "worth a look").""",
}

TASK_META["r4_errors"] = {
    "title": "New error findings from the revised validator",
    "labels": ERROR_LABELS,
    "badge": ":red-badge[error severity]",
    "what": (
        "The validator was revised after the main labelling round. These error findings come from the revised "
        "version and have no counterpart among the items you labelled before, so each needs its own verdict. "
        "Items `R4-A..` are queries written by the AI agent; `R4-E..` are expert queries. Each item is one "
        "finding on one query.\n\n"
        "For the revised validator an **error** claims that the SQL deviates from what the OMOP CDM v5.4 "
        "defines (a table or column it does not define, a value outside a value set the CDM or vocabulary "
        "defines, a comparison with a type other than the column's CDM type, a key relationship the CDM does "
        "not define), or that it is certain to return wrong rows on any conformant CDM. A table or column that "
        "is neither in the CDM nor defined in the same SQL (a CTE, a subquery alias) counts as a deviation."
    ),
    "rules": TASK_META["expert_errors"]["rules"],
}

README = """
#### What this is
FastSSV is a tool that reads SQL written for the **OMOP CDM (v5.4)** and flags problems — *findings*.
We want to know how often its findings are right. You look at each finding with fresh eyes and say
whether you agree. Your answers are compared with a first annotator's; **you never see their answers,
and they never see yours until both are done.**

#### The verdicts, in plain words
- :red-badge[Real error — the flag is right] — the problem the tool describes is really there, and it would make the query's results wrong (or make the query fail).
- :orange-badge[Not an error — the flag is wrong] — either the problem is not actually in the SQL, or it is there but the results would still be correct.
- :gray-badge[Not about OMOP — temp / pipeline table] — the tool is complaining about something that is **not part of the OMOP CDM** (a temporary, scratch or results table the pipeline created). Not a verdict on OMOP at all, so we set it aside.

For the **warnings** task the tool only says "this is worth a look", so the question is whether *that* was right:
- :green-badge[Worth a look — the warning is right] — the pattern is there; it does not make the results wrong, but pointing it out is reasonable.
- :red-badge[Real error — should have been an error, not a warning] — the pattern is there **and** it makes the results wrong; the tool understated it.
- :orange-badge[Nothing there — the warning is wrong] — the pattern the tool describes is not in the query.
- :gray-badge[Not about OMOP — temp / pipeline table] — as above.

(In the saved files these appear as `true_positive`, `false_positive`, `out_of_scope`, `advisory_appropriate`, `underclaimed`, `false_observation` — same meaning.)

#### How to decide (three quick questions)
1. Is the problem the tool describes **really in the SQL**? If not → *Not an error*.
2. Is the thing it points at **part of the OMOP CDM**? If not → *Not about OMOP*.
3. Would that problem **make this query's results wrong**? Yes → *Real error*. No → *Not an error*.

#### A few rules
- Use your OMOP knowledge and the SQL in front of you. The CDM documentation is fine to consult.
- Please don't look at the tool's code or documentation, or any of the study's results — you are judging the SQL, not the tool.
- Running a query on a test database is fine if it helps; what actually happens beats what we think happens.
- **Evidence is optional** but very helpful: a few words on what decided it (the column, the CDM rule, the line) make disagreements quick to resolve later.
- Confidence **high** = the evidence settles it; **low** = a judgment call.

#### Using the app
Type your initials in the sidebar, pick a task, read the item, choose a label, write your evidence, click
**Save and next**. Everything is saved immediately — close the browser whenever you like and pick up later.
Do the tasks in any order, at your own pace.
"""

WORKED_EXAMPLE_SQL = """SELECT COUNT(DISTINCT co.person_id) AS patients
FROM condition_occurrence co
JOIN person p ON p.person_id = co.person_id
WHERE co.condition_concept_id = 439777          -- Anemia (SNOMED 271737000, standard)
  AND date_part('year', age(co.condition_start_date, p.birth_date)) = 38;"""

WORKED_EXAMPLE = """
**Finding** — `data_quality.schema_validation`: *Column 'birth_date' does not exist in table 'person'.*

**Verdict** — :red-badge[Real error — the flag is right] · confidence **high**

**Evidence** — `person` has no `birth_date` column in CDM v5.4; the date of birth is `birth_datetime`
(or `year_of_birth` / `month_of_birth` / `day_of_birth`). The query references `p.birth_date` in the WHERE
clause, so it fails on any v5.4 database — the results cannot be produced. Q1 pattern present → Q2 the object
is the CDM `person` table → Q3 results wrong (query fails) → *Real error*.

**Notes** — *(empty; nothing to add)*

The evidence names the CDM fact that decides it and walks the three questions. That is the level of detail
expected for every verdict.
"""


@st.cache_resource
def _locks() -> dict[str, threading.Lock]:
    """One lock per rater, shared by every session of this server process (parallel annotators, multiple tabs)."""
    return {}


def rater_lock(rater_id: str) -> threading.Lock:
    return _locks().setdefault(rater_id, threading.Lock())


def _atomic_write(path: Path, text: str) -> None:
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(text)
    os.replace(tmp, path)


def rater_id_from_name(name: str) -> str:
    """Lowercased first name, letters/digits only: 'Jane Doe' -> 'jane'. Returning raters get their files back by it."""
    first = name.strip().split()[0] if name.strip() else ""
    return re.sub(r"[^a-z0-9]", "", first.lower())


def remember_rater(rid: str, name: str) -> None:
    """Keep the full name typed for the id (for reports only; never shown to other raters)."""
    raters = json.loads(RATERS.read_text()) if RATERS.exists() else {}
    if rid not in raters:
        raters[rid] = {"name": name.strip(), "created": datetime.now().isoformat(timespec="seconds")}
        _atomic_write(RATERS, json.dumps(raters, indent=1))


def append_history(rater_id: str, task: str, record: dict) -> None:
    """Append-only audit trail: every save (including overwrites) with a timestamp."""
    HISTORY.mkdir(exist_ok=True)
    with open(HISTORY / f"{rater_id}.jsonl", "a") as f:
        f.write(json.dumps({"ts": datetime.now().isoformat(timespec="seconds"), "task": task, **record}) + "\n")


def load_history(rater_id: str) -> list[dict]:
    p = HISTORY / f"{rater_id}.jsonl"
    if not p.exists():
        return []
    with open(p) as fh:
        return [json.loads(line) for line in fh if line.strip()]


def load_task(task: str) -> list[dict]:
    with open(TASKS / f"{task}.csv", newline="") as f:
        return list(csv.DictReader(f))


def label_path(rater: str, task: str) -> Path:
    LABELS.mkdir(exist_ok=True)
    return LABELS / f"{rater}_{task}.csv"


def load_labels(rater: str, task: str) -> dict[str, dict]:
    p = label_path(rater, task)
    if not p.exists():
        return {}
    with open(p, newline="") as f:
        return {r["item_id"]: r for r in csv.DictReader(f)}


def save_label(rater: str, task: str, record: dict) -> dict[str, dict]:
    """Re-read, update one item, write atomically under the rater's lock; log to history. Returns the fresh labels."""
    cols = ["item_id", "label", "confidence", "evidence", "rater", "saved_at"]
    with rater_lock(rater):
        labels = load_labels(rater, task)
        record = {**record, "saved_at": datetime.now().isoformat(timespec="seconds")}
        labels[record["item_id"]] = record
        buf = io.StringIO()
        w = csv.DictWriter(buf, fieldnames=cols)
        w.writeheader()
        for r in labels.values():
            w.writerow({c: r.get(c, "") for c in cols})
        _atomic_write(label_path(rater, task), buf.getvalue())
        append_history(rater, task, record)
    return labels


_IDENT_RE = re.compile(r"'([A-Za-z_][A-Za-z0-9_.]*)'|`([A-Za-z_][A-Za-z0-9_.]*)`")
_DOTTED_RE = re.compile(r"\b([A-Za-z_][A-Za-z0-9_]*\.[A-Za-z_][A-Za-z0-9_]*)\b")
_WORD_RE = re.compile(r"\b[A-Za-z_][A-Za-z0-9_]*\b")
_CDM_TABLES = {t.lower() for t in CDM_COLUMNS}
_CDM_COLUMNS = {c.lower() for cols in CDM_COLUMNS.values() for c in cols}
_STOP = {"s", "null", "select", "from", "where", "join", "on", "and", "or", "not", "in", "is", "as", "by", "to"}


def look_for(message: str) -> list[str]:
    """Identifiers the finding names — quoted, dotted (table.column), or bare CDM table/column names."""
    seen: list[str] = []

    def add(tok: str) -> None:
        if tok and tok.lower() not in _STOP and tok not in seen:
            seen.append(tok)

    for a, b in _IDENT_RE.findall(message or ""):
        add(a or b)
    for tok in _DOTTED_RE.findall(message or ""):
        add(tok)
    for tok in _WORD_RE.findall(message or ""):
        if tok.lower() in _CDM_TABLES or tok.lower() in _CDM_COLUMNS:
            add(tok)
    return seen[:8]


try:
    from pygments.formatters import HtmlFormatter
    from pygments.lexers import SqlLexer
    from pygments.token import Name
except Exception:  # noqa: BLE001
    HtmlFormatter = SqlLexer = Name = None  # type: ignore[assignment]

_PRE_STYLE = (
    "font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: 0.82rem; line-height: 1.45;"
    "white-space: pre-wrap; word-break: break-word; padding: 0.75rem 1rem; border-radius: 0.5rem;"
    "border: 1px solid rgba(128,128,128,0.35); overflow-x: auto; margin: 0;"
)
_MARK_STYLE = "background: #ffe066; color: #1f1f1f; padding: 0 2px; border-radius: 3px; font-weight: 600;"
_LN_STYLE = (
    "display:inline-block; width: 2.6em; text-align: right; margin-right: 0.9em; opacity: 0.45; user-select: none;"
)


def pretty_sql(sql: str) -> tuple[str, bool]:
    """Pretty-print SQL that was stored on one line (the expert census collapsed whitespace). Returns
    (sql, reformatted). Original layout is kept when it already has line breaks or sqlglot cannot parse it."""
    if sql.count("\n") >= 3 or len(sql) < 100:
        return sql, False
    try:
        import sqlglot

        for dialect in ("postgres", "tsql"):
            try:
                out = sqlglot.transpile(sql, read=dialect, write=dialect, pretty=True)
                if out:
                    return ";\n\n".join(out), True
            except Exception:  # noqa: BLE001
                # not valid in this dialect; try the next
                continue
    except Exception:  # noqa: BLE001
        # pretty-printing is cosmetic: show the SQL as stored rather than fail the page
        pass
    return sql, False


def _dark_theme() -> bool:
    try:
        return st.context.theme.type == "dark"
    except Exception:  # noqa: BLE001
        return False


def show_sql(sql: str, tokens: list[str]) -> None:
    """Syntax-coloured SQL (Pygments, same engine as st.code) with the flagged identifiers highlighted and their
    line numbers listed. Falls back to st.code when nothing matches or Pygments is unavailable."""
    sql, reformatted = pretty_sql(sql)
    tails = {t.split(".")[-1].lower() for t in tokens}
    lines = sql.splitlines() or [sql]
    pats = [re.compile(rf"(?<![A-Za-z0-9_]){re.escape(t)}(?![A-Za-z0-9_])", re.I) for t in tails]
    hit_lines = [n for n, line in enumerate(lines, 1) if any(p.search(line) for p in pats)]
    if not hit_lines or SqlLexer is None:
        st.code(sql, language="sql", wrap_lines=True, line_numbers=True)
        if reformatted:
            st.caption("Reformatted for readability (line breaks and indentation added; the SQL itself is unchanged).")
        if tokens and not hit_lines:
            st.caption(
                "The named identifier is not spelled exactly like this anywhere in the query — read the query as a whole."
            )
        return
    fmt = HtmlFormatter(style="monokai" if _dark_theme() else "default")
    css = fmt.get_style_defs(".sqlhl")
    rendered: list[list[str]] = [[]]
    for ttype, value in SqlLexer().get_tokens(sql):
        for k, part in enumerate(value.split("\n")):
            if k:
                rendered.append([])
            if not part:
                continue
            esc = html.escape(part)
            if ttype in Name and part.lower() in tails:
                esc = f'<mark style="{_MARK_STYLE}">{esc}</mark>'
            cls = fmt._get_css_class(ttype)  # noqa: SLF001 — Pygments' own per-token class name
            rendered[-1].append(f'<span class="{cls}">{esc}</span>' if cls else esc)
    if rendered and not rendered[-1]:
        rendered.pop()
    body = "\n".join(f'<span style="{_LN_STYLE}">{n}</span>{"".join(parts)}' for n, parts in enumerate(rendered, 1))
    bg = "#272822" if _dark_theme() else "#f8f8f8"
    st.html(f'<style>{css}</style><pre class="sqlhl" style="{_PRE_STYLE} background:{bg};">{body}</pre>')
    note = " · reformatted for readability" if reformatted else ""
    st.caption(
        ":material/search: highlighted on line"
        + ("s " if len(hit_lines) > 1 else " ")
        + ", ".join(map(str, hit_lines))
        + note
    )


def chips(tokens: list[str]) -> None:
    if tokens:
        st.markdown("**Look for:** " + " ".join(f":blue-badge[{t}]" for t in tokens))


def item_id(task: str, row: dict) -> str:
    return row["pattern_id"] if task.startswith("expert") else row["item_id"]


def render_item(task: str, row: dict) -> None:
    if task.startswith("expert"):
        with st.container(border=True):
            st.markdown(f"**Rule** `{row['rule_id']}`")
            st.markdown(f"**Finding** — {row['example_message']}")
            chips(look_for(row["example_message"]))
            if int(row["n_violations"]) > 1:
                st.caption(
                    f"This exact flag fired on {int(row['n_violations']):,} queries in {row['n_packages']} package(s). "
                    "Judge it on the query below — one verdict covers all of them."
                )
        st.markdown("##### Query")
        examples = [
            (row[f"example_pkg_{k}"], row[f"example_sql_{k}"]) for k in (1, 2, 3) if row.get(f"example_sql_{k}")
        ]
        titles = [f"Judge this query · {examples[0][0]}"] + [
            f"Same flag elsewhere · {pkg} (optional)" for pkg, _ in examples[1:]
        ]
        tabs = st.tabs(titles)
        toks = look_for(row["example_message"])
        for tab, (_, sql) in zip(tabs, examples):
            with tab:
                show_sql(sql, toks)
    elif task == "r4_errors":
        with st.container(border=True):
            st.markdown(f"**Rule** `{row['rule_id']}`")
            st.markdown(f"**Finding** — {row['message']}")
            chips(look_for(row["message"]))
            source = "AI agent" if row["corpus"] == "agent" else "OMOP experts"
            st.caption(f"Query written by {source} · {row['unit']}")
        if row.get("cdm_reference"):
            with st.expander(":material/menu_book: CDM v5.4 specification entry (check it against the SQL yourself)"):
                st.markdown(row["cdm_reference"])
        st.markdown("##### Query")
        show_sql(row["sql"], look_for(row["message"]))
    elif task.startswith("agent"):
        n_find, n_entries = int(row.get("n_findings", 1)), int(row.get("n_entries", 1))
        with st.container(border=True):
            st.markdown(f"**Rule** `{row['rule_id']}`")
            st.markdown(f"**Finding** — {row['message']}")
            chips(look_for(row["message"]))
            if n_find > 1:
                kind = "finding shape" if task == "agent_warnings" else "exact finding"
                st.caption(
                    f"This {kind} fired {n_find:,} times across {n_entries:,} generated quer"
                    f"{'y' if n_entries == 1 else 'ies'}. Judge it on the query below — one verdict covers all of them."
                )
            if row.get("message_pattern"):
                st.caption(f"Grouped as: `{row['message_pattern']}`")
        st.markdown("##### Query")
        examples = [(row["entry_id"], row["sql"])] + [
            (row.get(f"example_entry_{k}", ""), row[f"example_sql_{k}"]) for k in (2, 3) if row.get(f"example_sql_{k}")
        ]
        toks = look_for(row["message"])
        if len(examples) == 1:
            show_sql(examples[0][1], toks)
        else:
            titles = [f"Judge this query · entry {examples[0][0]}"] + [
                f"Same finding elsewhere · entry {eid} (optional)" for eid, _ in examples[1:]
            ]
            for tab, (_, sql) in zip(st.tabs(titles), examples):
                with tab:
                    show_sql(sql, toks)
    else:
        st.markdown("##### Query")
        shown, reformatted = pretty_sql(row["sql"])
        st.code(shown, language="sql", wrap_lines=True, line_numbers=True)
        if reformatted:
            st.caption("Reformatted for readability (line breaks and indentation added; the SQL itself is unchanged).")


st.set_page_config(page_title="FastSSV second-rater annotation", page_icon=":material/fact_check:", layout="wide")

st.sidebar.title(":material/fact_check: Annotation")
name = st.sidebar.text_input("Your name", value=st.session_state.get("name", ""), placeholder="e.g. Jane")
rater = rater_id_from_name(name)
if not rater:
    st.title("FastSSV — second-rater annotation")
    st.info(
        "Type your name in the sidebar to start. Your annotations are saved under your first name, "
        "so use the same name each time to pick up where you left off."
    )
    st.stop()
st.session_state["name"] = name
remember_rater(rater, name)
has_previous = any((LABELS / f"{rater}_{t}.csv").exists() for t in TASK_META) if LABELS.exists() else False
st.sidebar.caption(
    f"Signed in as **{name.strip()}** — {'previous annotations loaded' if has_previous else 'new annotator'}"
)


# The blinded sample is drawn only after the census is adjudicated (its controls are adjudicated true
# positives), so its task file legitimately does not exist yet — offer the tasks that do.
available = [t for t in TASK_ORDER if (TASKS / f"{t}.csv").exists()]
if not available:
    st.error(
        "No task files found in the `tasks/` folder next to this app. Put the task CSV you were sent there "
        "and restart the app."
    )
    st.stop()


def task_label(t: str) -> str:
    # Count CSV rows, not physical lines: the SQL columns are multi-line, so a line count over-reports wildly.
    n = len(load_task(t))
    return f"{available.index(t) + 1}. {TASK_META[t]['title']} ({n})"


task = st.sidebar.selectbox("Task (suggested order)", available, format_func=task_label)
if len(available) < len(TASK_ORDER):
    missing = ", ".join(TASK_META[t]["title"] for t in TASK_ORDER if t not in available)
    st.sidebar.caption(f"Not built yet: {missing}")
skip_key = f"skipped_{rater}_{task}"
st.session_state.setdefault(skip_key, [])
meta = TASK_META[task]
rows = load_task(task)
labels = load_labels(rater, task)
ids = [item_id(task, r) for r in rows]
done = sum(i in labels for i in ids)
st.sidebar.progress(done / len(ids), text=f"{done} / {len(ids)} labeled")

key = f"pos_{rater}_{task}"
if key not in st.session_state:
    st.session_state[key] = next((k for k, i in enumerate(ids) if i not in labels), 0)
nav = st.sidebar.container(horizontal=True)
if nav.button(":material/arrow_back: prev"):
    st.session_state[key] = max(0, st.session_state[key] - 1)
if nav.button("next :material/arrow_forward:"):
    st.session_state[key] = min(len(ids) - 1, st.session_state[key] + 1)
if st.sidebar.button(":material/skip_next: next unlabeled"):
    st.session_state[key] = next((k for k, i in enumerate(ids) if i not in labels), st.session_state[key])

# The item list, rebuilt from the saved verdicts on every run so it always agrees with what is on disk.
# The caret marks where you are, so prev/next and a click in the list stay in step.
listing = [
    {
        "_pos": k,
        "#": f"▶ {k + 1}" if k == st.session_state[key] else str(k + 1),
        "item": i,
        "verdict": SHORT.get(labels[i]["label"], labels[i]["label"]) if i in labels else "—",
    }
    for k, i in enumerate(ids)
]
todo_only = st.sidebar.toggle("Unlabeled only", key=f"todo_{rater}_{task}")
view = [r for r in listing if not todo_only or r["verdict"] == "—"]
if not view:
    st.sidebar.caption("Nothing left unlabeled in this task.")
else:
    picked = st.sidebar.dataframe(
        view,
        hide_index=True,
        height=280,
        column_order=("#", "item", "verdict"),
        column_config={
            "#": st.column_config.TextColumn("#", width=52),
            "item": st.column_config.TextColumn("Item", width=68),
            "verdict": st.column_config.TextColumn("Verdict", width=124),
        },
        on_select="rerun",
        selection_mode="single-row",
        key=f"nav_{rater}_{task}",
    ).selection.rows
    # Jump only when the click changes the selection, or the list would pin the position and break prev/next.
    # Clicking the selected row clears the selection first, which resets this and lets the next click re-jump.
    seen = f"navseen_{rater}_{task}"
    if not picked:
        st.session_state.pop(seen, None)
    elif st.session_state.get(seen) != view[picked[0]]["_pos"]:
        st.session_state[seen] = st.session_state[key] = view[picked[0]]["_pos"]
        st.rerun()
with st.sidebar.expander(":material/table_chart: CDM v5.4 table reference"):
    if CDM_COLUMNS:
        tbl = st.selectbox("Table", sorted(CDM_COLUMNS), index=None, placeholder="pick a table")
        if tbl:
            st.code("\n".join(sorted(CDM_COLUMNS[tbl])), language="text")
    else:
        st.caption("Reference unavailable in this environment.")
if st.session_state[skip_key]:
    with st.sidebar.expander(f":material/bookmark: Skipped ({len(st.session_state[skip_key])})"):
        back = st.selectbox("Return to", st.session_state[skip_key], index=None, key=f"back_{task}")
        if back and back in ids:
            st.session_state[key] = ids.index(back)
with st.sidebar.expander(":material/history: My history"):
    hist = load_history(rater)
    if not hist:
        st.caption("No saves yet.")
    else:
        by_task: dict[str, int] = {}
        for h in hist:
            by_task[h["task"]] = by_task.get(h["task"], 0) + 1
        st.caption(" · ".join(f"{TASK_META[t]['title']}: {n} saves" for t, n in by_task.items()))
        st.dataframe(
            [
                {
                    "when": h["ts"].replace("T", " ")[:16],
                    "task": h["task"],
                    "item": h["item_id"],
                    "verdict": show(h["label"]),
                }
                for h in reversed(hist[-200:])
            ],
            hide_index=True,
        )
        jump = st.selectbox("Jump to item", [f"{h['task']}:{h['item_id']}" for h in reversed(hist)][:50], index=None)
        if jump:
            jt, ji = jump.split(":", 1)
            if jt == task and ji in ids:
                st.session_state[key] = ids.index(ji)
            else:
                st.caption("Switch to that task first.")
with st.sidebar.expander(":material/menu_book: Read me first (instructions)"):
    st.markdown(README)
    st.markdown("#### Worked example — a genuine error")
    st.code(WORKED_EXAMPLE_SQL, language="sql", wrap_lines=True)
    st.markdown(WORKED_EXAMPLE)

st.title("FastSSV — second-rater annotation")
if done == 0:
    with st.container(border=True):
        st.markdown(":material/menu_book: **Read me first**")
        st.markdown(README)
        with st.expander(":material/school: Worked example — what a good verdict looks like", expanded=True):
            st.markdown("A query from an LLM agent, with the finding the validator raised on it:")
            st.code(WORKED_EXAMPLE_SQL, language="sql", wrap_lines=True)
            st.markdown(WORKED_EXAMPLE)

if done == len(ids):
    nxt = next((t for t in available[available.index(task) + 1 :]), None)
    st.success(
        f"**{meta['title']} — complete.** All {len(ids)} items are labeled. "
        + (
            f"Next: **{TASK_META[nxt]['title']}** (pick it in the sidebar)."
            if nxt
            else "That was the last task — thank you!"
        )
    )
    st.caption("You can still revisit any item with prev / next or from My history.")
pos = st.session_state[key]
row, iid = rows[pos], ids[pos]

st.markdown(f"### {meta['title']} {meta['badge']}")
st.caption(f"Item {pos + 1} of {len(ids)} · id `{iid}`")
with st.expander(":material/info: What this task is and how to decide", expanded=(done == 0)):
    st.markdown(meta["what"])
    st.markdown("**Decision rules**")
    st.markdown(meta["rules"])

render_item(task, row)

prev = labels.get(iid, {})
st.markdown("##### Your verdict")
with st.form(key=f"form_{iid}"):
    label = st.segmented_control(
        "Your verdict",
        meta["labels"],
        default=prev.get("label") if prev.get("label") in meta["labels"] else meta["labels"][0],
        format_func=show,
    )
    conf = st.segmented_control("Confidence", ["high", "low"], default=prev.get("confidence", "high"))
    ev_label = (
        "Error description (optional, but helpful if you found an error)"
        if task == "blind_sample"
        else "Evidence (optional) — what decided it: the column, the CDM rule, the line"
    )
    evidence = st.text_area(ev_label, value=prev.get("evidence", ""), height=90)
    row_btns = st.container(horizontal=True)
    submitted = row_btns.form_submit_button(":material/save: Save and next", type="primary")
    skipped = row_btns.form_submit_button(":material/bookmark_add: Skip — come back later")
if skipped:
    if iid not in st.session_state[skip_key]:
        st.session_state[skip_key].append(iid)
    st.session_state[key] = next((k for k, i in enumerate(ids) if i not in labels and k > pos), pos)
    st.rerun()
if submitted:
    if label is None or conf is None:
        st.error("Choose a label and a confidence.")
    else:
        labels = save_label(
            rater,
            task,
            {
                "item_id": iid,
                "label": label,
                "confidence": conf,
                "evidence": evidence.strip(),
                "rater": rater,
            },
        )
        st.session_state[key] = next((k for k, i in enumerate(ids) if i not in labels), min(pos + 1, len(ids) - 1))
        st.rerun()
if iid in labels:
    st.badge(
        f"saved — {show(labels[iid]['label'])} ({labels[iid]['confidence']})", icon=":material/check:", color="green"
    )
