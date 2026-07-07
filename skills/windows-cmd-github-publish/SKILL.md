---
name: windows-cmd-github-publish
description: "Use when publishing a local Git repository to GitHub from a Windows PC, especially when the user is in cmd.exe, Git is not on PATH, proxy variables are broken, winget Git install fails because Git is already running, or PowerShell syntax like $env: or & fails in CMD."
---

# Windows CMD GitHub Publish

## Overview

Use this skill to publish a local Git repository to GitHub from Windows without mixing CMD and PowerShell syntax. The default assumption for this PC is that the user often uses `cmd.exe`, so commands must be CMD-compatible unless the prompt clearly shows PowerShell.

Core principle: first identify the shell, then use the matching syntax. In CMD, clear proxy variables with `set NAME=` and call Git by its full path when `git` is not found.

## Shell Detection

| Prompt symptom | Shell | Use this syntax |
|---|---|---|
| `C:\path>` | CMD | `set HTTP_PROXY=` and `"C:\Program Files\Git\cmd\git.exe" push origin main` |
| `PS C:\path>` | PowerShell | `$env:HTTP_PROXY=""` and `& "C:\Program Files\Git\cmd\git.exe" push origin main` |

If the user shows CMD errors like `????????????????` after `$env:...`, or `????? &?`, switch immediately to CMD commands.

## Git Path Rule

On this PC, Git was found at:

```bat
C:\Program Files\Git\cmd\git.exe
```

Use the full path when CMD says `git` is not recognized. Do not tell the user to reinstall Git until `where git` and the known full path both fail.

## CMD Publish Recipe

Give this block to a user who is already in `cmd.exe`:

```bat
cd /d "C:\Users\anson\Documents\New project"

set HTTP_PROXY=
set HTTPS_PROXY=
set ALL_PROXY=
set http_proxy=
set https_proxy=
set all_proxy=

"C:\Program Files\Git\cmd\git.exe" log --oneline -3
"C:\Program Files\Git\cmd\git.exe" status --short --branch --untracked-files=no
"C:\Program Files\Git\cmd\git.exe" push origin main
"C:\Program Files\Git\cmd\git.exe" log --oneline -3
```

Successful push output looks like:

```text
To https://github.com/OWNER/REPO.git
   OLD..NEW  main -> main
```

Successful verification shows `origin/main` on the new commit:

```text
NEW (HEAD -> main, origin/main) Commit message
```

## Helper Script

Use `scripts/github-push-cmd.bat` when you want a reusable CMD-first workflow:

```bat
skills\windows-cmd-github-publish\scripts\github-push-cmd.bat --dry-run
skills\windows-cmd-github-publish\scripts\github-push-cmd.bat
```

`--dry-run` prints diagnostics without pushing. Running without arguments executes `git push origin <current-branch>` and verifies the latest log line.

## Winget Git Installer Failure

If `winget install --id Git.Git -e` fails and the log says Git for Windows is in use, the root cause is an existing Git process, not missing Git. Example symptom:

```text
The following process(es) use Git for Windows:
Git for Windows (PID ...)
Please terminate those processes and retry.
```

Prefer using the existing Git executable path. Only retry installation after closing Git processes, terminals, editors, and tools using Git.

## Common Mistakes

| Mistake | Correction |
|---|---|
| Sending `$env:HTTP_PROXY=""` to CMD | Use `set HTTP_PROXY=` |
| Sending `& "C:\Program Files\Git\cmd\git.exe" ...` to CMD | Remove `&`; quote the executable path directly |
| Assuming Git is missing because `git` is not on PATH | Try `"C:\Program Files\Git\cmd\git.exe" --version` |
| Reinstalling Git while Git processes are running | Use existing Git or close processes before installing |
| Reporting GitHub publish success before checking `origin/main` | Run `git log --oneline -3` after push |

## Verification Contract

Before saying the GitHub publish is complete, verify:

1. `git log --oneline -3` shows the intended commit at `HEAD`.
2. `git push origin <branch>` exits successfully.
3. A fresh `git log --oneline -3` shows `origin/<branch>` on the intended commit.
4. The repository URL is stated for the user.

