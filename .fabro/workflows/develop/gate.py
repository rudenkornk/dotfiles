# ruff: noqa: INP001
import json
import subprocess
import sys
from typing import Never

from checks import CACHE, COMMANDS, check, git
from plan import PLAN, STATE, OverBudgetError, check_budget, load, reconcile, render, require, submit

REVISION = STATE / "revision"
STAGE = STATE / "stage"
BUDGET = STATE / "budget"
HANDOFF = STATE / "handoff.json"


def handoff(**updates: str) -> None:
    current = json.loads(HANDOFF.read_text())
    HANDOFF.write_text(json.dumps(current | updates, ensure_ascii=False, indent=2) + "\n")


def route(label: str, **context: str) -> Never:
    if context:
        handoff(**context)
    sys.stdout.write(json.dumps({"preferred_next_label": label, "context_updates": context}) + "\n")
    sys.exit(0)


def revision() -> str:
    return git("rev-parse", "HEAD") + ":" + git("hash-object", str(PLAN), str(COMMANDS))


def snapshot() -> None:
    changes = git("status", "--porcelain")
    require(not changes, f"Uncommitted changes in run workspace: {changes}")
    git("merge-base", "--is-ancestor", "refs/fabro/base", "HEAD")
    spec = (STATE / "spec").read_text().strip()
    require(not git("diff", "refs/fabro/approved", "HEAD", "--", spec), "Unapproved spec change")


def check_spec_history() -> None:
    spec = (STATE / "spec").read_text().strip()
    span = "refs/fabro/base..HEAD"
    revisions = git("log", "--reverse", "--format=%H", span, "--", spec).splitlines()
    require(revisions[:1] == git("rev-list", "--reverse", span).splitlines()[:1], "Commit the approved spec first")
    blobs = [git("rev-parse", f"{sha}:{spec}") for sha in revisions]
    require(blobs == (STATE / "approvals").read_text().splitlines(), "Keep exactly the approved spec revisions")


def planned() -> Never:
    snapshot()
    require(git("rev-parse", "HEAD") == git("rev-parse", "refs/fabro/approved"), "Plan before implementing")
    plan = load()
    reconcile(plan)
    require(all(n.status != "active" for n in plan.values()), "Do not start work before plan validation")
    render(plan)
    check_budget(plan)
    route(
        "Ready",
        validation="",
        review_stage="development",
        review_feedback="",
        architect_guidance="",
        developer_request="",
        counterargument="",
    )


def budget() -> Never:
    response = json.load(sys.stdin)
    low, high = response["range"]
    require(type(low) is int and type(high) is int and 1 <= low <= high, "Invalid budget")
    BUDGET.write_text(json.dumps([low, high]))
    route("Ready", validation="", architect_guidance=response["guidance"])


def submission(*, disputed: bool) -> Never:
    snapshot()
    response = sys.stdin.read().strip()
    if disputed:
        stage = STAGE.read_text()
        require(stage in {"spec", "design"} and bool(response), "Expected a spec or design counterargument")
        (STATE / f"{stage}.reply").write_text(response)
        if revision() == REVISION.read_text():
            route(stage.capitalize())
    check_spec_history()
    submit(load(), audit=True)
    (STATE / "submission").write_text(response)
    REVISION.write_text(revision())
    span = "refs/fabro/base..HEAD"
    paths = ["--", ".", ":!nix/secrets"]
    diff = git("diff", "--no-ext-diff", "refs/fabro/base", "HEAD", *paths)
    (STATE.parent / "fabro-review").write_text(diff + "\n")
    report = (CACHE / "report").read_text()
    history = git("log", "--reverse", "--format=full", "--no-ext-diff", "-p", span, *paths)
    (STATE.parent / "fabro-commits").write_text(report + "\n" + history + "\n")
    route("Style")


def unchanged() -> None:
    snapshot()
    require(revision() == REVISION.read_text(), "History, plan or checks changed during read-only review")


def review(stage: str) -> Never:
    unchanged()
    STAGE.write_text(stage)
    reply = STATE / f"{stage}.reply"
    argument = reply.read_text() if reply.exists() else ""
    reply.unlink(missing_ok=True)
    route(
        "Review",
        review_stage=stage,
        counterargument=argument,
        review_feedback="",
        developer_request="",
        architect_guidance="",
        validation="",
    )


def finding() -> Never:
    message = sys.stdin.read()
    handoff(review_feedback=message)
    feedback = " ".join(message.lower().split())
    seen = STATE / "findings"
    previous = seen.read_text().splitlines() if seen.exists() else []
    if feedback in previous:
        route("Arbitrate")
    with seen.open("a") as log:
        log.write(feedback + "\n")
    route("Respond")


def validate(command: str) -> Never:
    try:
        if command == "planned":
            planned()
        if command in {"submit", "dispute"}:
            submission(disputed=command == "dispute")
        sys.exit(f"Unknown gate: {command}")
    except OverBudgetError as error:
        route("Budget", validation=str(error))
    except (ValueError, TypeError, AttributeError, FileNotFoundError, subprocess.CalledProcessError) as error:
        route("Repair", validation=str(error))


def main(command: str, *args: str) -> None:
    if command == "record":
        with (STATE / "discussion").open("a") as log:
            log.write(f"## {args[0]}\n\n{sys.stdin.read().strip()}\n\n")
        handoff(validation="")
        return
    if command == "message":
        handoff(**{args[0]: sys.stdin.read()}, validation="")
        return
    if command == "spec":
        check(*args)
        return
    if command == "review":
        review(*args)
    if command == "verify":
        unchanged()
        return
    if command == "budget":
        budget()
    if command == "finding":
        finding()
    validate(command)


if __name__ == "__main__":
    main(*sys.argv[1:])
