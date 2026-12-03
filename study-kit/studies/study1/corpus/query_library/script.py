#!/usr/bin/env python3
"""Convert the OHDSI QueryLibrary markdown (an upstream `queries/` checkout beside this folder) into SQL files,
one per category plus one combined file, with each query's title and description as comments.
"""

import re
import sys
from pathlib import Path


def extract_query_info(md_content: str) -> dict | None:
    """Extract title, description, and SQL from a markdown query file."""

    title_match = re.search(r"^# (.+)$", md_content, re.MULTILINE)
    if not title_match:
        return None
    title = title_match.group(1).strip()

    desc_match = re.search(r"## Description\s*\n(.+?)(?=\n##|\n```|\Z)", md_content, re.DOTALL)
    description = desc_match.group(1).strip() if desc_match else ""

    sql_match = re.search(r"```sql\s*\n(.+?)```", md_content, re.DOTALL)
    if not sql_match:
        return None
    sql = sql_match.group(1).strip()

    # Replace schema template variables. @vocab shares the cdm schema; leaving
    # any @param unrendered makes FastSSV skip semantic analysis entirely
    # (meta.unrendered_sqlrender_template), so all schema params must go.
    sql = sql.replace("@cdm.", "cdm.").replace("@vocab.", "cdm.").replace("@results.", "results.")

    return {"title": title, "description": description, "sql": sql}


def process_queries(queries_dir: Path, output_dir: Path):
    """Process all query markdown files and generate SQL output files."""

    combined = []

    for category_dir in sorted(queries_dir.iterdir()):
        if not category_dir.is_dir():
            continue

        category_name = category_dir.name
        queries = []

        for md_file in sorted(category_dir.glob("*.md")):
            content = md_file.read_text(encoding="utf-8")
            query_info = extract_query_info(content)

            if query_info:
                queries.append(query_info)
            else:
                print(f"Warning: Could not parse {md_file}")

        if not queries:
            continue

        output_file = output_dir / f"{category_name}.sql"

        with open(output_file, "w", encoding="utf-8") as f:
            for i, query in enumerate(queries):
                if i > 0:
                    f.write("\n")

                f.write(f"-- {query['title']}\n")

                if query["description"]:
                    f.write(f"-- {query['description']}\n")

                f.write(query["sql"])
                f.write("\n")

        print(f"Generated {output_file} with {len(queries)} queries")
        combined.extend((category_name, q) for q in queries)

    # Single combined file per package, the layout studies/study1/analysis_lib.py
    # expects for expert-corpus strata (root/<package>/<one file>.sql).
    combined_file = output_dir / "QueryLibrary" / "query_library.sql"
    combined_file.parent.mkdir(exist_ok=True)
    with open(combined_file, "w", encoding="utf-8") as f:
        f.write(f"-- Combined OHDSI QueryLibrary SQL ({len(combined)} queries, schema params substituted)\n")
        f.write("-- Source: https://github.com/OHDSI/QueryLibrary\n")
        for category_name, query in combined:
            sql = query["sql"].rstrip()
            if not sql.endswith(";"):
                sql += ";"
            f.write(f"\n-- [{category_name}] {query['title']}\n{sql}\n")
    print(f"Generated {combined_file} with {len(combined)} queries")


def main():
    script_dir = Path(__file__).parent
    project_root = script_dir.parent

    queries_dir = project_root / "queries"
    output_dir = script_dir

    if not queries_dir.exists():
        print(f"Error: Queries directory not found at {queries_dir}")
        return 1

    output_dir.mkdir(parents=True, exist_ok=True)

    process_queries(queries_dir, output_dir)
    print("Done!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
