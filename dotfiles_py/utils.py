import functools
import hashlib
import logging
import os
import shlex
import shutil
import subprocess
import sys
import time
from collections.abc import Callable, Mapping, Sequence
from pathlib import Path
from typing import Any, ClassVar, Concatenate, overload

import click
import typer
from rich.logging import RichHandler
from ruamel.yaml import YAML

_logger = logging.getLogger(__name__)


def _paths2shell(paths: Sequence[Path]) -> str:
    # Hopefully no one is that crazy to use colon in the path...
    return ":".join([str(p) for p in paths])


def shell_command(
    cmd: Sequence[str | Path] | str,
    *,
    extra_env: Mapping[str, str | Path] | None = None,
    extra_paths: Sequence[Path] | None = None,
    capture_output: bool = False,
    cwd: Path | None = None,
) -> str:
    extra_env = extra_env or {}
    extra_paths = extra_paths or []

    if "PATH" in extra_env:
        msg = "Do not pass PATH to extra_env. Use extra_paths instead."
        raise ValueError(msg)

    extra_paths_str = _paths2shell(extra_paths)
    print_cmd = ""

    if cwd is not None:
        print_cmd += f"cd {shlex.quote(str(cwd))} && "

    for k, val in extra_env.items():
        print_cmd += f"{shlex.quote(str(k))}={shlex.quote(str(val))} "

    if extra_paths:
        print_cmd += f'PATH="{extra_paths_str}:${{PATH}}" '

    if isinstance(cmd, list):
        print_cmd += " ".join([shlex.quote(str(arg)) for arg in cmd])
    elif isinstance(cmd, str):
        print_cmd += cmd
    else:
        msg = f"Unexpected command type for run_shell util: {type(cmd)}"
        raise TypeError(msg)

    if capture_output:
        print_cmd += " &> $CAPTURE"

    return print_cmd.strip()


def run_shell(  # noqa: PLR0913
    cmd: Sequence[str | Path],
    *,
    env: Mapping[str, str | Path] | None = None,
    extra_env: Mapping[str, str | Path] | None = None,
    extra_paths: Sequence[Path] | None = None,
    capture_output: bool = False,
    cwd: Path | None = None,
    check: bool = True,
    loglevel: int = logging.INFO,
) -> subprocess.CompletedProcess[str]:
    extra_env = dict(extra_env) if extra_env is not None else {}
    extra_paths = list(extra_paths) if extra_paths is not None else []

    # `env` replaces the inherited environment entirely, while `extra_env` is layered on top of either base.
    run_env = os.environ.copy() if env is None else {k: str(v) for k, v in env.items()}
    run_env.update({k: str(v) for k, v in extra_env.items()})

    if extra_paths:
        new_path = _paths2shell(extra_paths).strip()
        if not new_path:
            msg = f"PATH is empty, cannot add extra_paths {extra_paths}"
            raise ValueError(msg)
        if "PATH" in run_env and run_env["PATH"].strip():
            new_path += ":" + run_env["PATH"]
        run_env["PATH"] = new_path

    print_cmd = shell_command(
        cmd,
        extra_env=extra_env,
        extra_paths=extra_paths,
        capture_output=capture_output,
        cwd=cwd,
    )
    _logger.log(loglevel, f"[RUNNING IN SHELL]: {print_cmd}")
    return subprocess.run(  # noqa: S603
        cmd,
        env=run_env,
        check=check,
        capture_output=capture_output,
        text=True,
        cwd=cwd,
    )


def sudo_shell(  # noqa: PLR0913
    cmd: Sequence[str | Path],
    *,
    env: Mapping[str, str | Path] | None = None,
    extra_env: Mapping[str, str | Path] | None = None,
    extra_paths: Sequence[Path] | None = None,
    capture_output: bool = False,
    cwd: Path | None = None,
    check: bool = True,
    loglevel: int = logging.INFO,
) -> subprocess.CompletedProcess[str]:
    if os.geteuid() != 0:
        sudo = shutil.which("sudo")
        if sudo is None:
            msg = "sudo is required for this command but is not available on PATH."
            raise RuntimeError(msg)
        cmd = [sudo, "--", *cmd]

    return run_shell(
        cmd,
        env=env,
        extra_env=extra_env,
        extra_paths=extra_paths,
        capture_output=capture_output,
        cwd=cwd,
        check=check,
        loglevel=loglevel,
    )


def sudo_python(
    args: Sequence[str | Path], *, capture_output: bool = False, check: bool = True
) -> subprocess.CompletedProcess[str]:
    return sudo_shell([sys.executable, *args], capture_output=capture_output, check=check)


def sudo_cat(path: Path) -> str:
    return sudo_python(
        # catless cat.
        [
            "-c",
            f"from pathlib import Path; print(Path('{path}').read_text(), end='')",
        ],
        capture_output=True,
    ).stdout


def sudo_mkdir(
    path: Path, *, parents: bool = False, exist_ok: bool = False, check: bool = True
) -> subprocess.CompletedProcess[str]:
    return sudo_python(
        [
            "-c",
            (
                "import sys; from pathlib import Path; "
                "Path(sys.argv[1]).mkdir(parents=sys.argv[2] == '1', exist_ok=sys.argv[3] == '1')"
            ),
            path,
            str(int(parents)),
            str(int(exist_ok)),
        ],
        check=check,
    )


@overload
def retry[**P, R](
    func: Callable[P, R],
    *,
    delay: float = ...,
    max_tries: int = ...,
    suppress_logger: bool = ...,
) -> Callable[P, R]: ...
@overload
def retry[**P, R](
    func: None = None,
    *,
    delay: float = ...,
    max_tries: int = ...,
    suppress_logger: bool = ...,
) -> Callable[[Callable[P, R]], Callable[P, R]]: ...


def retry[**P, R](
    func: Callable[P, R] | None = None,
    *,
    delay: float = 5,
    max_tries: int = 5,
    suppress_logger: bool = False,
) -> Callable[[Callable[P, R]], Callable[P, R]] | Callable[P, R]:
    if max_tries <= 0:
        msg = f"max_tries must be greater than 0, got {max_tries}"
        raise ValueError(msg)

    def retry_decorator(func: Callable[P, R]) -> Callable[P, R]:
        @functools.wraps(func)
        def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
            for i in range(max_tries):
                wrapper.current_try = i  # type: ignore[attr-defined]
                try:
                    return func(*args, **kwargs)
                # pylint: disable-next=broad-except
                except Exception as exc:
                    if i + 1 >= max_tries:
                        raise
                    if not suppress_logger:
                        _logger.warning(f"Function '{func.__name__}' failed with error:")
                        _logger.warning(f"  {type(exc).__name__}: {exc}")
                        _logger.warning(f"  Retry {i + 2} of {max_tries}...")
                    time.sleep(delay)
            msg = "Unreachable."
            raise AssertionError(msg)

        return wrapper

    if func is not None:
        return retry_decorator(func)

    return retry_decorator


def git_files(repo_path: Path, *ext: str) -> list[str]:
    return run_shell(
        ["git", "ls-files", *[f"*{e}" for e in ext]], capture_output=True, cwd=repo_path
    ).stdout.splitlines()


@functools.cache
def repo_path() -> Path:
    # The CLI may run from a Nix store copy, so the repo location cannot be derived from `__file__`;
    # resolve it from the current directory instead.
    result = run_shell(
        ["git", "rev-parse", "--show-toplevel"], capture_output=True, check=False, loglevel=logging.DEBUG
    )
    if result.returncode != 0:
        msg = "Not inside a git repository, run this command from within the dotfiles repo checkout."
        raise RuntimeError(msg)
    root = Path(result.stdout.strip())
    if not (root / "dotfiles_py").is_dir():
        msg = f"{root} does not look like the dotfiles repository."
        raise RuntimeError(msg)
    return root


def sha1(path: Path) -> str:
    with path.open("rb") as f:
        digest = hashlib.file_digest(f, "sha1")
        return digest.hexdigest()


def makelike[**P](  # noqa: C901
    artifact: Path,
    *sources: Path | Callable[[], Path],
    auto_create: bool = False,
) -> Callable[[Callable[Concatenate[Path, list[Path], P], None]], Callable[P, Path]]:
    def makelike_decorator(func: Callable[Concatenate[Path, list[Path], P], None]) -> Callable[P, Path]:  # noqa: C901
        @functools.wraps(func)
        def wrapper(*args: P.args, **kwargs: P.kwargs) -> Path:  # noqa: C901, PLR0912
            forward_sources: list[Path] = []

            uptodate = True
            artifact_mtime = None
            reason = f"Target {func.__name__} with artifact {artifact} is "
            if not artifact.exists():
                uptodate = False
                reason += f"not up-to-date, because its artifact {artifact} does not exist"
            else:
                artifact_mtime = artifact.stat().st_mtime

            for source in sources:
                if callable(source):
                    source_path = source()
                elif isinstance(source, Path):
                    source_path = source
                else:
                    msg = f"Unexpected type for source: {type(source)}"
                    raise TypeError(msg)

                if not source_path.exists():
                    msg = f"Source file {source_path} does not exist for a makelike function {func.__name__}!"
                    raise FileNotFoundError(msg)
                forward_sources.append(source_path)
                if not uptodate:
                    continue

                if artifact_mtime is None:
                    msg = f"Artifact {artifact} mtime is None!"
                    raise FileNotFoundError(msg)

                if source_path.stat().st_mtime > artifact_mtime:
                    reason += f"not up-to-date, because source {source_path} is newer than artifact {artifact}"
                    uptodate = False

            if uptodate:
                reason += "up-to-date"
                _logger.debug(reason)
                return artifact

            _logger.debug(reason)
            func(artifact, forward_sources, *args, **kwargs)
            if auto_create:
                artifact.parent.mkdir(parents=True, exist_ok=True)
                artifact.touch()

            if not artifact.exists():
                msg = f"Artifact {artifact} was not created in makelike function {func.__name__}!"
                raise FileNotFoundError(msg)
            return artifact

        return wrapper

    return makelike_decorator


def yaml_read(path: Path) -> tuple[dict[str, Any] | list[Any], YAML]:
    yaml = YAML()
    yaml.preserve_quotes = True
    val = yaml.load(path)
    if not isinstance(val, dict | list):
        msg = f"Expected a dictionary or list in {path}, got {type(val)}"
        raise TypeError(msg)
    return val, yaml


def yaml_write(path: Path, data: dict[str, Any], yaml: YAML | None = None, *, width: int = 120) -> None:
    if yaml is None:
        yaml = YAML()

    if width is not None:
        yaml.width = width

    yaml.dump(data, path)


class _LoggerFormatter(logging.Formatter):
    formats: ClassVar = {
        logging.DEBUG: "[grey]%(message)s[/]",
        logging.INFO: "[green]%(message)s[/]",
        logging.WARNING: "[yellow][WARNING]: %(message)s[/]",
        logging.ERROR: "[red][ERROR]: %(message)s[/]",
    }

    def __init__(self) -> None:
        super().__init__()
        self.formatters = {level: logging.Formatter(fmt) for level, fmt in self.formats.items()}

    def format(self, record: Any) -> str:  # noqa: ANN401
        formatter = self.formatters[logging.DEBUG]
        for level, fmt in self.formatters.items():
            if record.levelno >= level:
                formatter = fmt

        return formatter.format(record)


def setup_logger(logger: logging.Logger | None = None) -> None:
    logger = logger or logging.getLogger()
    handler = RichHandler(show_time=False, show_path=False, show_level=False, markup=True)
    handler.setFormatter(_LoggerFormatter())
    handler.console.stderr = True
    logger.addHandler(handler)


@overload
def typer_exit[**P, R](
    func: Callable[P, R],
    *,
    exceptions: tuple[type[Exception], ...] = ...,
    code: int = ...,
) -> Callable[P, R]: ...


@overload
def typer_exit[**P, R](
    func: None = None,
    *,
    exceptions: tuple[type[Exception], ...] = ...,
    code: int = ...,
) -> Callable[[Callable[P, R]], Callable[P, R]]: ...


def typer_exit[**P, R](
    func: Callable[P, R] | None = None,
    *,
    exceptions: tuple[type[Exception], ...] = (Exception,),
    code: int = 1,
) -> Callable[[Callable[P, R]], Callable[P, R]] | Callable[P, R]:
    def exit_decorator(func: Callable[P, R]) -> Callable[P, R]:
        @functools.wraps(func)
        def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
            try:
                return func(*args, **kwargs)
            except (click.exceptions.Exit, click.Abort, click.ClickException):
                # Click's own control-flow exceptions subclass the generic ones,
                # but they already carry proper rendering and exit codes, so click's main loop must see them untouched.
                raise
            except exceptions as exc:
                _logger.debug("Traceback:", exc_info=exc)
                _logger.error(str(exc) or type(exc).__name__)  # noqa: TRY400
                raise typer.Exit(code) from exc

        return wrapper

    if func is not None:
        return exit_decorator(func)

    return exit_decorator
