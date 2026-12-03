"""Resolution app (Amendment A9): walk one rater's disagreements with the primary and record the agreed label.

Unlike annotate_app.py, this app shows BOTH labels and both evidence fields — it is for the joint meeting after
independent labelling, never for labelling itself. It edits only resolved_label / resolution_note in
resolution/<rater>_disagreements.csv (build it first with build_resolution_sheet.py); both raters' label files
stay untouched.

Run:  uv run --frozen --no-sync --with streamlit streamlit run \
          studies/study1/adjudication/second_rater/resolve_app.py -- --rater niko
"""

from __future__ import annotations

import argparse
import csv
import sys
from pathlib import Path

import streamlit as st
from sqlglot.tokens import Tokenizer, TokenType

from build_resolution_sheet import COLUMNS, VALID, sheet_path, write_atomic

HERE = Path(__file__).parent

# Same plain-language verdicts the raters saw in annotate_app.py; stored codes stay as in the protocol.
DISPLAY = {
    "true_positive": "Real error — the flag is right",
    "false_positive": "Not an error — the flag is wrong",
    "out_of_scope": "Not about OMOP — temp / pipeline table",
    "advisory_appropriate": "Worth a look — the warning is right",
    "underclaimed": "Real error — should have been an error, not a warning",
    "false_observation": "Nothing there — the warning is wrong",
    "yes": "Defect present",
    "no": "No defect",
}
TASK_TITLES = {
    "expert_errors": "Expert errors",
    "agent_errors": "Agent errors",
    "blind_sample": "Blinded sample",
    "expert_warnings": "Expert warnings",
    "agent_warnings": "Agent warnings",
    "expert_units": "Expert units (A10)",
}
TASK_QUESTION = {
    "expert_errors": "Is this error finding correct for this query?",
    "agent_errors": "Is this error finding correct for this query?",
    "blind_sample": "Does this query contain a defect that would make its results wrong?",
    "expert_warnings": "Is the reported pattern actually present, and is a warning the right severity?",
    "agent_warnings": "Is the reported pattern actually present, and is a warning the right severity?",
    "expert_units": "Is this error finding correct for this single query?",
}


def parse_rater() -> str:
    ap = argparse.ArgumentParser()
    ap.add_argument("--rater", default=None)
    known, _ = ap.parse_known_args(sys.argv[1:])
    return known.rater or st.query_params.get("rater", "")


def load_rows(path: Path) -> list[dict[str, str]]:
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def save_resolution(path: Path, task: str, item_id: str, label: str, note: str) -> None:
    # Re-read before writing so a sheet rebuilt or edited elsewhere is never clobbered by a stale copy.
    rows = load_rows(path)
    for r in rows:
        if r["task"] == task and r["item_id"] == item_id:
            r["resolved_label"], r["resolution_note"] = label, note
            break
    else:
        raise KeyError(f"{task} {item_id} is no longer in {path.name}; rebuild the sheet")
    write_atomic(path, [{c: r.get(c, "") for c in COLUMNS} for r in rows])


_CLAUSE_KEYWORDS = {
    TokenType.SELECT,
    TokenType.FROM,
    TokenType.WHERE,
    TokenType.GROUP_BY,
    TokenType.ORDER_BY,
    TokenType.HAVING,
    TokenType.QUALIFY,
    TokenType.WINDOW,
    TokenType.LIMIT,
    TokenType.OFFSET,
    TokenType.UNION,
    TokenType.EXCEPT,
    TokenType.INTERSECT,
    TokenType.WITH,
    TokenType.VALUES,
    TokenType.SET,
    TokenType.USING,
}
_LIST_KEYWORDS = {TokenType.SELECT, TokenType.WHERE, TokenType.HAVING, TokenType.GROUP_BY, TokenType.ORDER_BY}
_JOIN_WORDS = {
    TokenType.JOIN,
    TokenType.LEFT,
    TokenType.RIGHT,
    TokenType.INNER,
    TokenType.FULL,
    TokenType.CROSS,
    TokenType.OUTER,
    TokenType.NATURAL,
    TokenType.LATERAL,
    TokenType.ANTI,
    TokenType.SEMI,
}
_SELECT_MODIFIERS = {TokenType.DISTINCT, TokenType.ALL, TokenType.TOP}


def layout_sql(sql: str) -> tuple[str, bool]:
    """Add line breaks and indentation to SQL stored on one line (the census sheets collapsed whitespace).

    Only whitespace between tokens changes: re-serialising through sqlglot's generator would rewrite
    dialect-specific syntax (e.g. DuckDB datediff read as Postgres) and the meeting must see the SQL the
    rule actually flagged. Returns (sql, reformatted); the input is returned untouched when it already has
    line breaks, cannot be tokenised, or the whitespace-only invariant does not hold.
    """
    if sql.count("\n") >= 3 or len(sql) < 100:
        return sql, False
    try:
        toks = Tokenizer().tokenize(sql)
    except Exception:  # noqa: BLE001
        return sql, False

    out: list[str] = []
    # One frame per open paren: [wraps a query?, indent of its clause keywords, clause keyword in progress].
    # Commas inside a non-query paren are call arguments and never break.
    frames: list[list] = [[True, 0, None]]
    case_depth = 0
    after_between = False
    pending: int | None = None  # line break requested by the previous token, with its indent
    line_indent = 0
    prev_end = -1
    for i, tok in enumerate(toks):
        tt = tok.token_type
        gap = sql[prev_end + 1 : tok.start]
        prev_end = tok.end
        nxt = toks[i + 1].token_type if i + 1 < len(toks) else None
        prv = toks[i - 1].token_type if i else None

        closed = frames.pop() if tt == TokenType.R_PAREN and len(frames) > 1 else None
        is_query, base, clause = frames[-1]
        in_list = is_query and case_depth == 0

        indent: int | None = None
        if tt in _CLAUSE_KEYWORDS and in_list:
            indent = base
            frames[-1][2] = tt
        elif tt in _JOIN_WORDS and prv not in _JOIN_WORDS and nxt != TokenType.L_PAREN and in_list:
            indent = base
        elif tt == TokenType.ON and in_list:
            indent = base + 1
        elif tt in (TokenType.AND, TokenType.OR):
            if after_between and tt == TokenType.AND:
                after_between = False
            elif in_list:
                indent = base + 1
        elif closed and closed[0]:
            indent = closed[1] - 1

        if gap.strip():
            out.append(gap)  # a comment lives here; keep it verbatim
        if i == 0:
            pass
        elif pending is not None:
            out.append("\n" + "  " * pending)
            line_indent = pending
        elif indent is not None:
            out.append("\n" + "  " * indent)
            line_indent = indent
        elif gap and not gap.strip():
            out.append(" ")
        out.append(sql[tok.start : tok.end + 1])

        pending = None
        if tt == TokenType.CASE:
            case_depth += 1
        elif tt == TokenType.END and case_depth:
            case_depth -= 1
        elif tt == TokenType.BETWEEN:
            after_between = True
        elif tt == TokenType.L_PAREN:
            opens_query = nxt in (TokenType.SELECT, TokenType.WITH)
            frames.append([opens_query, line_indent + 1, None])
            if opens_query:
                pending = line_indent + 1
        elif tt == TokenType.SEMICOLON:
            frames, case_depth, after_between = [[True, 0, None]], 0, False
            out.append("\n")
            pending = 0
        elif tt == TokenType.COMMA and in_list:
            pending = base if clause == TokenType.WITH else base + 1
        elif tt in _LIST_KEYWORDS and in_list and nxt not in _SELECT_MODIFIERS:
            pending = base + 1
        elif tt in _SELECT_MODIFIERS and prv == TokenType.SELECT and in_list:
            pending = base + 1

    result = "\n".join(line.rstrip() for line in "".join(out).splitlines())
    if "".join(result.split()) != "".join(sql.split()):
        return sql, False
    return result, True


st.set_page_config(page_title="Disagreement resolution", page_icon=":material/handshake:", layout="wide")

rater = parse_rater()
if not rater:
    st.error("Start the app with `-- --rater <id>` or open it with `?rater=<id>` in the URL.")
    st.stop()
path = sheet_path(rater)
if not path.exists():
    st.error(f"No disagreement sheet for `{rater}`. Build it first:")
    st.code(
        "uv run --frozen --no-sync python studies/study1/adjudication/second_rater/"
        f"build_resolution_sheet.py --rater {rater}",
        language="bash",
    )
    st.stop()

rows = load_rows(path)
done = sum(bool(r["resolved_label"]) for r in rows)

with st.sidebar:
    st.header("Resolution", divider="gray")
    st.caption(f"Second rater: `{rater}` · sheet `{path.name}`")
    st.progress(done / len(rows) if rows else 1.0, text=f"{done} of {len(rows)} resolved")
    tasks_present = list(dict.fromkeys(r["task"] for r in rows))
    task_filter = st.segmented_control(
        "Task",
        ["all", *tasks_present],
        default="all",
        format_func=lambda t: "All" if t == "all" else TASK_TITLES.get(t, t),
        key="task_filter",
    )
    only_open = st.toggle("Only unresolved", value=True, key="only_open")
    for t in tasks_present:
        sub = [r for r in rows if r["task"] == t]
        st.caption(f"{TASK_TITLES.get(t, t)}: {sum(bool(r['resolved_label']) for r in sub)}/{len(sub)}")

visible = [
    r
    for r in rows
    if (task_filter in (None, "all") or r["task"] == task_filter) and not (only_open and r["resolved_label"])
]

st.title("Disagreement resolution")
if not visible:
    st.success("Nothing left in this view.", icon=":material/task_alt:")
    st.caption("Run `compare_estimates.py` to see the estimates with these resolutions applied.")
    st.stop()

keys = [f"{r['task']}|{r['item_id']}" for r in visible]
# A save queues the next item here: the selector owning "current" is already drawn when the save runs.
if "pending_current" in st.session_state:
    st.session_state.current = st.session_state.pop("pending_current")
if st.session_state.get("current") not in keys:
    st.session_state.current = keys[0]


def step(delta: int) -> None:
    i = keys.index(st.session_state.current)
    st.session_state.current = keys[(i + delta) % len(keys)]


with st.container(horizontal=True, vertical_alignment="bottom"):
    st.button("Previous", icon=":material/arrow_back:", on_click=step, args=(-1,))
    st.selectbox(
        "Item",
        keys,
        key="current",
        format_func=lambda k: f"{TASK_TITLES.get(k.split('|')[0], k)} · {k.split('|')[1]}",
        label_visibility="collapsed",
    )
    st.button("Next", icon=":material/arrow_forward:", on_click=step, args=(1,))
    st.caption(f"{keys.index(st.session_state.current) + 1} of {len(keys)} in view")

row = visible[keys.index(st.session_state.current)]
task, item = row["task"], row["item_id"]

st.subheader(f"{TASK_TITLES.get(task, task)} · {item}")
st.markdown(f"**Question:** {TASK_QUESTION.get(task, '')}")
if row["rule_or_source"]:
    st.caption(f"{'Source' if task == 'blind_sample' else 'Rule'}: `{row['rule_or_source']}`")
if row["message"]:
    st.info(row["message"], icon=":material/report:")
sql, reformatted = layout_sql(row["sql"])
st.code(sql, language="sql", wrap_lines=True, line_numbers=True, height=420)
if reformatted:
    st.caption("Line breaks and indentation added for reading; the SQL text itself is unchanged.")

left, right = st.columns(2)
with left.container(border=True):
    st.markdown(f"**Primary:** {DISPLAY.get(row['primary_label'], row['primary_label'])}")
    st.write(row["primary_evidence"] or "_No evidence recorded._")
with right.container(border=True):
    conf = f" · confidence {row['second_confidence']}" if row["second_confidence"] else ""
    st.markdown(f"**Second rater:** {DISPLAY.get(row['second_label'], row['second_label'])}{conf}")
    st.write(row["second_evidence"] or "_No evidence recorded._")

options = sorted(VALID[task], key=lambda o: (o not in (row["primary_label"], row["second_label"]), o))
with st.form(f"resolve-{task}-{item}", border=True):
    label = st.radio(
        "Agreed label",
        options,
        index=options.index(row["resolved_label"]) if row["resolved_label"] in options else None,
        format_func=lambda o: DISPLAY.get(o, o),
    )
    note = st.text_area(
        "Reason (required)",
        value=row["resolution_note"],
        height=220,
        placeholder="What settled it — e.g. the CDM rule, the execution result, or the context that was missed.",
    )
    saved = st.form_submit_button("Save and go to next", type="primary", icon=":material/save:")

if saved:
    if label is None or not note.strip():
        st.warning("Choose a label and write the reason before saving.", icon=":material/warning:")
    else:
        save_resolution(path, task, item, label, note.strip())
        i = keys.index(st.session_state.current)
        if only_open:
            # The saved item leaves the unresolved view, so the next one slides into its position.
            remaining = keys[:i] + keys[i + 1 :]
            st.session_state.pending_current = remaining[min(i, len(remaining) - 1)] if remaining else None
        else:
            st.session_state.pending_current = keys[(i + 1) % len(keys)]
        st.toast(f"Saved {item}", icon=":material/check:")
        st.rerun()
