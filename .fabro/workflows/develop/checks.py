# ruff: noqa: INP001
import hashlib
import json
import secrets
import subprocess
import sys
from collections.abc import Iterator
from contextlib import contextmanager
from pathlib import Path
from tempfile import TemporaryDirectory

CACHE = Path(".git/fabro/checks")
COMMANDS = Path(".git/fabro/checks.json")
SAMPLE = 3
type Checks = dict[str, list[list[str]]]


def git(*args: str) -> str:
    return subprocess.check_output(["git", *args], text=True).strip()  # noqa: S603, S607


@contextmanager
def checkout(commit: str) -> Iterator[Path]:
    if commit == git("rev-parse", "HEAD"):
        if git("status", "--porcelain"):
            msg = "Commit or discard pending edits before checking HEAD"
            raise ValueError(msg)
        yield Path.cwd()
        return
    with TemporaryDirectory() as tmp:
        path = Path(tmp) / "tree"
        git("worktree", "add", "--quiet", "--detach", str(path), commit)
        try:
            yield path
        finally:
            git("worktree", "remove", "--force", str(path))


def read_checks() -> Checks:
    checks: Checks = json.loads(COMMANDS.read_text())
    if not isinstance(checks, dict) or checks.keys() != {"format", "lint", "revision", "history"}:
        msg = "Expected format, lint, revision and history command lists"
        raise ValueError(msg)
    for group, commands in checks.items():
        if not isinstance(commands, list):
            msg = f"{group}: expected a list of commands"
            raise TypeError(msg)
        for argv in commands:
            if not isinstance(argv, list) or not argv or not all(isinstance(arg, str) for arg in argv) or not argv[0]:
                msg = f"{group}: expected a nonempty argument array for each command"
                raise ValueError(msg)
    return checks


def check(commit: str, *, reformat: bool = False, audit: bool = False, final: bool = False) -> None:
    tree = git("rev-parse", f"{commit}^{{tree}}")
    if reformat and git("diff", "--ignore-all-space", f"{commit}^", commit):
        msg = f"{commit}: reformat must change whitespace only"
        raise ValueError(msg)
    checks = read_checks()
    keys = {"format": tree, "lint": tree, "revision": commit, "history": commit}
    if reformat:
        del keys["format"]
    if not final:
        del keys["history"]
    pending = {}
    for group, key in keys.items():
        commands = checks[group]
        digest = hashlib.sha256(json.dumps(commands).encode()).hexdigest()
        stamp = CACHE / f"{'audit' if audit else 'check'}-{group}-{digest}-{key}"
        if commands and not stamp.exists():
            pending[stamp] = commands
    if not pending:
        return
    CACHE.mkdir(parents=True, exist_ok=True)
    with checkout(commit) as path:
        for stamp, commands in pending.items():
            for argv in commands:
                sys.stderr.write(f"{commit}: {json.dumps(argv)}\n")
                subprocess.run(argv, cwd=path, stdin=subprocess.DEVNULL, stdout=sys.stderr, check=True)  # noqa: S603
            stamp.touch()


def validate_series(implementation: list[str], reformats: set[str], *, audit: bool) -> None:
    commits = git("rev-list", "--reverse", "refs/fabro/base..HEAD").splitlines()
    for index, sha in enumerate(commits):
        if sha in reformats and (sha == commits[-1] or commits[index + 1] in reformats):
            msg = f"{sha}: the commit after reformatting must restore formatter compliance"
            raise ValueError(msg)
        check(sha, reformat=sha in reformats, final=sha == commits[-1])
    if not audit:
        return
    candidates = [sha for sha in implementation if sha != commits[-1]]
    sample = secrets.SystemRandom().sample(candidates, min(SAMPLE, len(candidates)))
    for sha in sample:
        check(sha, reformat=sha in reformats, audit=True)
    CACHE.mkdir(parents=True, exist_ok=True)
    (CACHE / "report").write_text(
        f"Configured checks for {len(commits)} revisions, history checks at {commits[-1]} only:\n"
        f"{json.dumps(read_checks(), indent=2)}\n"
        f"Formatting deferred for preparatory whitespace commits: {', '.join(sorted(reformats)) or 'none'}.\n"
        f"Style audit sample: {', '.join(sample) or 'none'}.\n",
    )
