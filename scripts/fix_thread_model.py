import argparse
import json
import sqlite3
import sys
import time
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--db", default=str(Path.home() / ".codex" / "state_5.sqlite"))
    parser.add_argument("--thread-id", required=True)
    parser.add_argument("--model", default="gpt-5.6-sol")
    parser.add_argument("--reasoning-effort", default="medium")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    db_path = Path(args.db)
    if not db_path.exists():
        raise SystemExit(f"Missing SQLite db: {db_path}")

    conn = sqlite3.connect(str(db_path))
    cur = conn.cursor()
    row = cur.execute(
        "select id, title, model, reasoning_effort, updated_at, updated_at_ms from threads where id = ?",
        (args.thread_id,),
    ).fetchone()

    if row is None:
        raise SystemExit(f"Thread not found: {args.thread_id}")

    before = {
        "id": row[0],
        "title": row[1],
        "model": row[2],
        "reasoning_effort": row[3],
        "updated_at": row[4],
        "updated_at_ms": row[5],
    }

    if not args.dry_run:
        now_ms = int(time.time() * 1000)
        now_s = int(time.time())
        cur.execute(
            """
            update threads
            set model = ?, reasoning_effort = ?, updated_at = ?, updated_at_ms = ?
            where id = ?
            """,
            (args.model, args.reasoning_effort, now_s, now_ms, args.thread_id),
        )
        conn.commit()

    row = cur.execute(
        "select id, title, model, reasoning_effort, updated_at, updated_at_ms from threads where id = ?",
        (args.thread_id,),
    ).fetchone()
    conn.close()

    after = {
        "id": row[0],
        "title": row[1],
        "model": row[2],
        "reasoning_effort": row[3],
        "updated_at": row[4],
        "updated_at_ms": row[5],
    }

    sys.stdout.write(
        json.dumps(
            {
                "db": str(db_path),
                "dry_run": args.dry_run,
                "before": before,
                "after": after,
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
