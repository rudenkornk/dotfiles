# ruff: noqa: INP001
import json
import re
import sys
from dataclasses import asdict, dataclass, field
from graphlib import TopologicalSorter
from pathlib import Path

from checks import check, git, validate_series

PLAN = Path("__artifacts/fabro/plan.json")
STATE = Path(".git/fabro")
KINDS = {"refactor", "scaffold", "feature", "integration", "fix", "reformat"}


def require(condition: bool, message: str) -> None:  # noqa: FBT001
    if not condition:
        raise ValueError(message)


@dataclass
class Node:
    id: str
    kind: str
    title: str
    objective: str
    verification: str
    depends_on: list[str] = field(default_factory=list)
    decision: str = ""
    status: str = "pending"
    commit: str = ""

    def validate(self) -> None:
        require(bool(re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*", self.id)), f"Invalid ID: {self.id}")
        require(self.kind in KINDS, f"{self.id}: unknown kind {self.kind}")
        for text in (self.title, self.objective, self.verification):
            require(bool(text.strip()) and len(text.splitlines()) == 1, f"{self.id}: expected a nonempty line")
        require(isinstance(self.depends_on, list), f"{self.id}: expected a list of dependencies")
        require(isinstance(self.decision, str) and isinstance(self.commit, str), f"{self.id}: expected text")
        require(len(set(self.depends_on)) == len(self.depends_on), f"{self.id}: duplicate dependency")
        require(self.status in {"pending", "active", "completed"}, f"{self.id}: unknown status")
        require((self.status == "completed") == bool(self.commit), f"{self.id}: inconsistent status and commit")


type Plan = dict[str, Node]


def load() -> Plan:
    nodes = [Node(**data) for data in json.loads(PLAN.read_text())]
    plan = {node.id: node for node in nodes}
    require(bool(plan) and len(plan) == len(nodes), "Expected a nonempty plan with unique IDs")
    require(len({n.title for n in nodes}) == len(nodes), "Use distinct commit titles")
    require(sum(n.status == "active" for n in nodes) <= 1, "Only one node can be active")
    for node in nodes:
        node.validate()
        require(set(node.depends_on) <= plan.keys(), f"{node.id}: unknown dependency")
        if node.status != "pending":
            require(ready(plan, node), f"{node.id}: unfinished dependency")
    order = TopologicalSorter({n.id: n.depends_on for n in nodes}).static_order()
    return {key: plan[key] for key in order}


def ready(plan: Plan, node: Node) -> bool:
    return all(plan[key].status == "completed" for key in node.depends_on)


def render(plan: Plan) -> None:
    lines = ["# Implementation plan", "", "```mermaid", "flowchart TD"]
    for node in plan.values():
        title = node.title.replace("#", "#35;").replace('"', "#quot;").replace("<", "#60;").replace(">", "#62;")
        lines.append(f'    n_{node.id}["{node.id} · {node.kind}: {title}"]')
        lines.extend(f"    n_{dep} --> n_{node.id}" for dep in node.depends_on)
    lines.append("```")
    for node in plan.values():
        lines.extend(["", f"## {node.id}: {node.title}", "", f"{node.kind} · {node.status} `{node.commit or '-'}`"])
        lines.extend(["", node.objective])
        if node.decision:
            lines.extend(["", f"Decision: {node.decision}"])
        lines.extend(["", f"Verification: {node.verification}"])
    PLAN.with_suffix(".md").write_text("\n".join(lines) + "\n")


def save(plan: Plan) -> None:
    PLAN.write_text(json.dumps([asdict(node) for node in plan.values()], indent=2) + "\n")
    render(plan)


class OverBudgetError(ValueError):
    pass


def check_budget(plan: Plan) -> None:
    low, high = json.loads((STATE / "budget").read_text())
    if len(plan) > high + max(2, high * 3 // 10):
        msg = f"Plan has {len(plan)} nodes; Architect estimated {low}-{high}. Explain the extra prerequisites."
        raise OverBudgetError(msg)


def series() -> dict[str, str]:
    spec = (STATE / "spec").read_text().strip()
    commits: dict[str, str] = {}
    span = "refs/fabro/base..HEAD"
    require(not git("rev-list", "--merges", span), "Expected linear history")
    log = git("log", "--reverse", "--format=%x00%H %s", "--name-only", "--no-renames", span)
    for record in log.split("\0")[1:]:
        subject, _, files = record.partition("\n")
        sha, title = subject.split(" ", 1)
        paths = files.strip().splitlines()
        require(bool(paths), f"{sha}: empty commit")
        require(PLAN.as_posix() not in paths and PLAN.with_suffix(".md").as_posix() not in paths, "Untrack the plan")
        if spec in paths:
            require(paths == [spec], f"{sha}: commit the spec separately")
            continue
        require(title not in commits, f"Duplicate commit title: {title}")
        commits[title] = sha
    return commits


def reconcile(plan: Plan, *, remap: bool = False) -> list[Node]:
    by_title = {node.title: node for node in plan.values()}
    done: set[str] = set()
    ordered: list[Node] = []
    for title, sha in series().items():
        require(title in by_title, f"Unplanned commit: {title}")
        node = by_title[title]
        require(set(node.depends_on) <= done, f"{node.id}: commit precedes a prerequisite")
        if remap:
            node.status, node.commit = "completed", sha
        require(node.commit == sha, f"{node.id}: stale commit; reconcile the plan after rewriting")
        done.add(node.id)
        ordered.append(node)
    for node in plan.values():
        require(not node.commit or node.id in done, f"{node.id}: missing commit")
    return ordered


def reopen(plan: Plan, key: str) -> None:
    require(key in plan, f"Unknown node: {key}")
    affected = {key}
    for node in plan.values():
        if node.id in affected or affected.intersection(node.depends_on):
            affected.add(node.id)
            node.status, node.commit = "pending", ""


def submit(plan: Plan, *, audit: bool = False) -> None:
    check_budget(plan)
    nodes = reconcile(plan)
    require(len(nodes) == len(plan), "Complete all nodes before review")
    for index, node in enumerate(nodes):
        if node.kind == "reformat":
            require(index + 1 < len(nodes) and node.id in nodes[index + 1].depends_on, "Missing reformat consumer")
            parent = git("rev-parse", f"{nodes[index + 1].commit}^")
            require(parent == node.commit, "Reformat must precede its consumer")
    reformats = {node.commit for node in nodes if node.kind == "reformat"}
    validate_series([node.commit for node in nodes], reformats, audit=audit)
    render(plan)


def main(command: str, key: str = "") -> None:
    plan = load()
    if command == "reopen":
        reopen(plan, key)
    elif command == "start":
        check_budget(plan)
        reconcile(plan)
        node = plan[key]
        require(not any(n.status == "active" for n in plan.values()), "Finish or reopen the active node")
        require(node.status == "pending" and ready(plan, node), f"{key} is not ready")
        node.status = "active"
    elif command == "complete":
        node = plan[key]
        require(node.status == "active", f"{key} is not active")
        node.status, node.commit = "completed", git("rev-parse", "HEAD")
        reconcile(plan)
        check(node.commit, reformat=node.kind == "reformat")
    elif command == "sync":
        reconcile(plan, remap=True)
    elif command == "submit":
        submit(plan)
    elif command == "ready":
        check_budget(plan)
        for node in plan.values():
            if node.status == "pending" and ready(plan, node):
                sys.stdout.write(f"{node.id}: {node.title}\n")
    else:
        sys.exit("Expected ready | start ID | complete ID | reopen ID | sync | submit")
    save(plan)


if __name__ == "__main__":
    main(*sys.argv[1:])
