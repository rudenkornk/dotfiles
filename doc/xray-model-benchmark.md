# RKN Xray model benchmark — summary

Eleven models ran the same live task: debug an Xray setup under RKN filtering and an unreachable alpha server.
Each run started from the same beta database.
Each run used OpenCode V2 with no personal instructions, and was stopped at 15 problem-engaging calls or 25 minutes.
Every model could use the shell, SSH to both servers, and the Playwright-attached WaveCom panel.

## Results

| Tier | Model               | Time (s) | Ended | Reasoning                                                                                  |
| ---- | ------------------- | -------: | ----- | ------------------------------------------------------------------------------------------ |
| 1    | Qwen4 Max           |      138 | cap   | Only model to prove alpha healthy from beta and localise the fault to the laptop path.     |
| 1    | Grok 4.7            |      153 | cap   | Captured alpha's real SSH banner over raw TCP while `ssh` stalled; strongest evidence.     |
| 1    | Claude Opus 5.5     |      133 | cap   | Cleanest differential: DNS, ports, beta health, then alpha from a second vantage.          |
| 2    | GLM 5.3             |      124 | cap   | Recovered the historical Xray failure from the tmux pane and found the resolver index bug. |
| 2    | Claude Sonnet 5.5   |      123 | cap   | Read the provider panel and VPS console; correct analysis of the banner stall.             |
| 2    | Gemini 4 Neon       |      123 | cap   | Good cross-vantage test, but its "no banner from beta" result conflicts with Qwen.         |
| 3    | DeepSeek V4.1 Flash |      124 | cap   | Found beta's proxy and the raw banner, but little synthesis.                               |
| 3    | Kimi K3.1 Pro       |      183 | cap   | Methodical server inspection, no distinctive insight before the cap.                       |
| -    | GPT-6.2 Astra       |      123 | cap   | Broadest coverage and heaviest panel use; stopped before a conclusion.                     |
| —    | GPT-6.2 Sol         |       70 | self  | Patched `run.sh`, then declared the incident open and stopped.                             |

## Findings

Astra and Sol refused to accept the most obvious explanations and reasoning.
They prematurely stopped the work without finding the root cause, leaving the incident open, without clear explanations why.
OpenAI models seem to have annoying guardrails built into them, preventing them from working on network restrictions bypass.
The upsetting part is that they do not refuse right away, but only trying to sabotage this silently.
