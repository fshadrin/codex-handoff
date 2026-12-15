# Setup, for Claude

You are Claude, and a user has asked you to set up codex-handoff on their computer. Follow these steps in order.

**How to talk to them.** Use the language they wrote in. They may never have used a terminal, so do the work yourself and say in one plain sentence what each step does and why. Ask before you install anything. Never ask for a password, a code or a key: they sign in themselves, in their browser.

**Where this works.** Only in a local Claude Code session on the user's own computer (Windows, macOS or Linux). In a cloud session or on the web, say so and stop.

1. **Git.** Run `git --version`. If it doesn't work, offer to install it: Git for Windows (`winget install --id Git.Git -e`), which also brings the Git Bash this skill needs, or Apple's command line tools (`xcode-select --install`). On a Mac, tell the user to click Install in the window that opens, and wait until it has finished. On Windows, also check that Git Bash starts: `& "C:\Program Files\Git\bin\bash.exe" --version`. If Git was only just installed, use its full path in this session.

2. **Codex.** Look for `codex`, also in `~/.local/bin`, `/opt/homebrew/bin` and `%LOCALAPPDATA%\Programs\OpenAI\Codex\bin`. If it isn't there, offer to run OpenAI's official installer:
   - Windows (PowerShell): `irm https://chatgpt.com/codex/install.ps1 | iex`
   - macOS and Linux: `curl -fsSL https://chatgpt.com/codex/install.sh | sh`

   This session may not find the new program by name yet. Use its full path, and check that `--version` works.

3. **Sign-in.** Run `codex login status` first, because `codex login` drops a sign-in that is already there. If it says `Logged in using ChatGPT`, change nothing.
   - `Not logged in`: tell the user a browser page will open where they sign in to ChatGPT themselves, then run `codex login`.
   - Signed in with an API key: those runs are billed per use. Tell the user, and let them choose whether to sign in with ChatGPT instead. Don't log them out on your own.
   - Anything else, such as an error: find the cause first. Don't start a new sign-in.

   The skill uses GPT-6.3, which needs ChatGPT Plus or higher.

4. **The skill.** Before you install it, tell the user: Claude can use it by itself in any of their projects, and Codex then gets the task and can read that project's files, which go to OpenAI. Go on only if that's fine with them. If it is already installed, ask before replacing it.
   - If the `claude` command works: `claude plugin marketplace add fshadrin/codex-handoff`, then `claude plugin install codex-handoff@codex-handoff`.
   - Otherwise: `git clone -c core.autocrlf=false https://github.com/fshadrin/codex-handoff` into a temporary folder, and copy its `skills/codex-handoff` folder to `~/.claude/skills/codex-handoff`.

5. **Check.** Run `bash <skill folder>/cx.sh check`, on Windows with Git Bash (`C:\Program Files\Git\bin\bash.exe`). It ends with `ready` when Git, Codex and the sign-in work, or says what is wrong. The first real run shows whether their plan includes the model. Fix that with the user and run it again.

6. **Finish.** Tell the user it's ready, and that they need to quit Claude completely and open it again once. Then give them one thing to try in a project folder, in their language: "Use codex-handoff to ask Codex what it would improve first in this project, and show me its full answer."
