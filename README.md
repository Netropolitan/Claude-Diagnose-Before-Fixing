# /diagnose — Root-Cause Analysis Before Code Changes

A Claude Code command that forces a structured diagnostic process before any code changes are made. Claude must understand the problem, explain the root cause, account for why it wasn't caught earlier, and get explicit approval before touching a single line of code.

## Why This Exists

AI coding assistants have a pattern of:
- Jumping to fixes without understanding the problem
- Adding complexity to solve problems that don't exist
- Iterating on broken foundations instead of questioning assumptions
- "Fixing" symptoms while creating new bugs elsewhere

This command breaks that cycle by making diagnosis a mandatory, separate phase from implementation.

## How It Works

```
You describe the problem
        |
        v
   Phase 1: INVESTIGATE (read-only, no code changes)
        |
        v
   Phase 2: EXPLAIN (root cause + why it wasn't caught)
        |
        v
   Phase 3: ASSESS (confidence + blast radius)
        |
        v
   You approve? --NO--> Back to Phase 1
        |
       YES
        |
        v
   Phase 4: IMPLEMENT (minimal, targeted fix)
```

### The Phases

| Phase | What Happens | Code Changes? |
|-------|-------------|---------------|
| **1. Investigate** | Read code, trace execution, identify what changed, map dependencies | No |
| **2. Explain** | Present root cause with file paths and line numbers, explain the causal chain | No |
| **3. Assess** | State confidence level, propose fix in plain English, declare blast radius | No |
| **4. Implement** | Apply the minimal fix — only after your explicit approval | Yes |

### The Absolute Rule

**No code changes during Phases 1-3.** Not a single line. No "quick fixes". No "while I'm here" improvements. Read-only until you explicitly approve.

## Anti-Patterns This Command Prevents

| Anti-Pattern | How /diagnose Prevents It |
|-------------|---------------------------|
| "Let me just try this quick fix" | No code changes until Phase 4 |
| Adding complexity to solve non-problems | Phase 3 asks "is this the simplest fix?" |
| Fixing symptoms instead of root causes | Phase 2 requires tracing the full causal chain |
| Fixes that break other things | Phase 3 requires explicit blast radius assessment |
| Repeating the same failed approach | Phase 2 requires explaining why previous attempts failed |
| Assuming instead of investigating | Phase 1 requires reading actual code, not guessing |

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI

## Installation

### Quick Install (one command)

```bash
curl -fsSL https://raw.githubusercontent.com/Netropolitan/Claude-Diagnose/main/install.sh | bash
```

This downloads the command file and places it in `~/.claude/commands/`. Restart Claude Code after running it.

### Manual Install

Copy the command file into your Claude Code commands directory:

```bash
# Global (available in all projects)
mkdir -p ~/.claude/commands
cp command/diagnose.md ~/.claude/commands/diagnose.md
```

Or for a specific project only:

```bash
# Per-project
mkdir -p .claude/commands
cp command/diagnose.md .claude/commands/diagnose.md
```

### Verify

Start a new Claude Code session and type `/diagnose` — you should see the command activate and begin Phase 1.

### Uninstall

```bash
rm ~/.claude/commands/diagnose.md
```

## Usage

Invoke with `/diagnose` followed by a description of the problem:

```
/diagnose
The login form submits successfully but the user isn't redirected
to the dashboard — they stay on the login page with no error message.
```

```
/diagnose
The API returns 200 but the response body is empty when filtering
by date range. It worked yesterday.
```

```
/diagnose
After the last refactor, clicking "Save" in the editor throws a
TypeError in the console and the data isn't persisted.
```

Claude will then:
1. Read the relevant code and trace the execution path
2. Explain the root cause with file paths and line numbers
3. Assess confidence and propose the minimal fix in plain English
4. Wait for your approval before writing any code

## When to Use

Use `/diagnose` when:
- Something is broken and you don't know why
- A previous fix introduced new problems
- Claude's last attempt made things worse
- You want to understand a problem before any code is written
- Multiple things broke at once and the root cause is unclear

Don't use when:
- The fix is trivially obvious (typo, missing import)
- You already know the root cause and just want Claude to implement the fix
- The task is new feature development, not debugging

## License

MIT License. See [LICENSE](LICENSE) for details.
