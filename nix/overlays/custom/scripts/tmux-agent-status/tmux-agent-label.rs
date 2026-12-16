use std::collections::HashSet;
use std::process::Command;
use std::{env, fs, io};

const TMUX: &str = env!("TMUX_BIN");
const FORMAT: &str = "#{pane_id}|#{pane_pid}|#{window_active_clients}|#{@agent_type}|#{@agent_status}|#{@agent_name_user}";

type Icon = (&'static str, &'static str);

fn agent(path: &[u8]) -> Option<Icon> {
    let mut name = path.rsplit(|&c| c == b'/').next()?;
    name = name.strip_prefix(b".").unwrap_or(name);
    for suffix in [b"-wrapped".as_slice(), b".js", b".mjs", b".cjs"] {
        name = name.strip_suffix(suffix).unwrap_or(name);
    }
    match name {
        b"cursor-agent" => Some(("#dadada", "")),
        b"claude" => Some(("#d97757", "")),
        b"codex" => Some(("#10a37f", "")),
        b"gemini" => Some(("#4796e3", "")),
        b"omo" => Some(("##6ff7f7", "")),
        b"opencode" => Some(("#9aa5ce", "󱞟")),
        _ => None,
    }
}

fn identify(cmdline: &[u8]) -> Option<Icon> {
    let mut args = cmdline.split(|&c| c == 0);
    let exe = args.next()?.rsplit(|&c| c == b'/').next()?;
    let python = exe
        .strip_prefix(b"python")
        .is_some_and(|s| s.iter().all(|&c| c.is_ascii_digit() || c == b'.'));
    // Gemini can run as `node --no-warnings .../gemini.js`. Ignore file arguments of ordinary programs.
    if python || matches!(exe, b"node" | b"bun" | b"deno") {
        agent(args.find(|s| !s.starts_with(b"-"))?)
    } else {
        agent(exe)
    }
}

fn detect(root: u32) -> io::Result<Option<Icon>> {
    let mut level = vec![root];
    let mut seen = HashSet::from([root]);
    while !level.is_empty() {
        level.sort_unstable();
        for pid in &level {
            if let Some(icon) = identify(&fs::read(format!("/proc/{pid}/cmdline"))?) {
                return Ok(Some(icon));
            }
        }
        let mut next = Vec::new();
        for pid in level {
            for thread in fs::read_dir(format!("/proc/{pid}/task"))? {
                let children = fs::read_to_string(thread?.path().join("children"))?;
                for child in children.split_ascii_whitespace() {
                    let pid = child.parse::<u32>().map_err(io::Error::other)?;
                    if seen.insert(pid) {
                        next.push(pid);
                    }
                }
            }
        }
        level = next;
    }
    Ok(None)
}

fn render((color, icon): Icon, state: &str) {
    print!(" #[fg={color}]{icon} #[fg=default]");
    match state {
        "running" => print!("#[fg={color}]#[fg=default]"),
        "waiting" => print!("#[fg=#ffba0a]⏸ #[fg=default]"),
        "done" => print!("#[fg=#9ece6a]󰸞 #[fg=default]"),
        "error" => print!("#[fg=#db4b4b] #[fg=default]"),
        _ => (),
    }
}

fn snapshot(window: &str) -> io::Result<String> {
    let output = Command::new(TMUX)
        .args(["list-panes", "-t", window, "-F", FORMAT])
        .output()?;
    if !output.status.success() {
        return Ok(String::new());
    }
    String::from_utf8(output.stdout).map_err(io::Error::other)
}

fn restore_name(window: &str, saved: &str) -> io::Result<()> {
    let mut command = Command::new(TMUX);
    if saved == "<automatic>" {
        command.args(["set-option", "-w", "-t", window, "automatic-rename", "on"]);
    } else {
        command.args(["rename-window", "-t", window, "#{@agent_name_user}"]);
    }
    for key in [
        "@agent_name_material",
        "@agent_name_refresh",
        "@agent_name_user",
    ] {
        command.args([";", "set-option", "-wu", "-t", window, key]);
    }
    command.output()?;
    Ok(())
}

fn main() -> io::Result<()> {
    let Some(window) = env::args().nth(1).filter(|w| !w.is_empty()) else {
        return Ok(());
    };
    let panes = snapshot(&window)?;
    let mut saved = "";
    let mut restore = true;
    let mut missing = Vec::new();
    let mut clear = Vec::new();

    for row in panes.lines() {
        let fields: Vec<_> = row.splitn(6, '|').collect();
        let [pane, pid, visible, kind, state, name] = fields[..] else {
            return Ok(());
        };
        saved = name;
        let icon = if kind == "process" {
            ("#7aa2f7", "")
        } else {
            let root = pid.parse().map_err(io::Error::other)?;
            match detect(root) {
                Ok(Some(icon)) => {
                    restore = false;
                    icon
                }
                Ok(None) => {
                    missing.push((pane, root, state));
                    continue;
                }
                Err(_) => {
                    restore = false;
                    continue;
                }
            }
        };
        let mut status = state;
        if status == "done" && visible != "0" {
            clear.push((pane, true));
            status = "";
        }
        if kind != "process" || !status.is_empty() {
            render(icon, status);
        }
    }

    // A concurrent exit can make /proc omit a live sibling. Confirm absence only before destructive updates.
    restore &= !saved.is_empty();
    for (pane, root, state) in missing {
        if !restore && state.is_empty() {
            continue;
        }
        if !matches!(detect(root), Ok(None)) {
            restore = false;
        } else if !state.is_empty() {
            clear.push((pane, false));
        }
    }
    if (restore || !clear.is_empty()) && snapshot(&window)? == panes {
        for (pane, clear_type) in clear {
            let mut command = Command::new(TMUX);
            command.args(["set-option", "-pu", "-t", pane, "@agent_status"]);
            if clear_type {
                command.args([";", "set-option", "-pu", "-t", pane, "@agent_type"]);
            }
            command.output()?;
        }
        if restore {
            restore_name(&window, saved)?;
        }
    }
    Ok(())
}
