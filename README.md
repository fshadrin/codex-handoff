# Codex hand-off

An add-on (a "skill") for Claude. It lets Claude team up with Codex, the coding AI from the makers of ChatGPT. You talk to Claude. Claude passes big jobs to Codex, checks the work, and asks Codex for a second opinion when a decision matters.

You don't need to know how to code. You install the Claude app, paste one message, and Claude does the rest of the setup with you.

This is a personal project. It isn't made or endorsed by Anthropic or OpenAI.

## What you need

- A Mac or a Windows 11 computer.
- A paid [Claude plan](https://claude.com/pricing) (Pro or higher).
- A paid [ChatGPT plan](https://chatgpt.com/pricing) (Plus or higher). Codex is included in it.

These are two separate subscriptions, and you need both.

## Step 1. Install the Claude app

1. Download it from [claude.com/download](https://claude.com/download), install it and sign in.
2. Click **Code** at the top of the left side of the app. This add-on only works there, not in the normal chat.

## Step 2. Let Claude set everything up

1. Make a new, empty folder for your first project, and call it `my-first-project`. Put it in your own user folder, not on the Desktop or in OneDrive or iCloud.
2. In the **Code** part of the Claude app, look just under the message box. Choose **Local**, then **Open folder**, and pick that folder.
3. Copy the message below (the copy button is in its top right corner), paste it to Claude and send it.

```text
Please set up the codex-handoff skill on this computer. I'm new to this, so explain each step in plain words, and ask me before you install anything.

1. Check whether Git is installed. If not, install it from the official source (Git for Windows, or Apple's command line tools on a Mac).
2. Download https://github.com/fshadrin/codex-handoff into a temporary folder with: git clone -c core.autocrlf=false
3. Copy its folder skills/codex-handoff to .claude/skills/codex-handoff in my home folder, so that SKILL.md and cx.sh are directly inside. If something is already there, ask me first.
4. Check whether the Codex CLI is installed. If not, install it with OpenAI's official installer.
   Windows PowerShell: irm https://chatgpt.com/codex/install.ps1 | iex
   Mac: curl -fsSL https://chatgpt.com/codex/install.sh | sh
5. Start "codex login" so a sign-in page opens in my browser. I will sign in there myself with my ChatGPT account.
6. Tell me when all of this is done, and remind me to close the Claude app completely and open it again.
```

Claude asks before it does things on your computer. Read what it says, and approve the steps that match the list above. When the ChatGPT page opens in your browser, sign in there. **Never type a password into the chat with Claude.**

## Step 3. Check that it works

1. Close the Claude app completely. Windows: right-click its icon near the clock and choose **Quit**. Mac: press **Cmd+Q**.
2. Open it again, go to **Code**, and choose **Local** and the same folder.
3. Send this:

```text
Run the codex-handoff check and tell me if everything is ready.
```

You want to hear that it's **ready**. If something is missing, Claude says what it is. Ask it to help you fix that.

## Step 4. Try it

```text
Use codex-handoff to get a second opinion from Codex: what is a simple, useful first project I could build in this folder, and why? Show me Codex's full answer.
```

It can take several minutes. When you like an idea, say "use codex-handoff to build it".

## Good to know

- **It uses both of your plans.** Each plan has a usage limit that refills over time. Big or creative jobs use a lot, because both AIs work on them. For everyday jobs you can say "use best value".
- **It only works on your own computer,** in the Code part of the app with **Local** chosen. It doesn't work on the Claude website, on your phone or with **Cloud** chosen.
- **What Codex sees.** Claude sends Codex the task, and Codex reads your project's files. They go to OpenAI under your own ChatGPT account.
- **It keeps its working files** in a folder called `codex-handoff` in your user folder.
- **To update it,** ask Claude: "update my codex-handoff skill from https://github.com/fshadrin/codex-handoff".
- **To remove it,** ask Claude: "delete the codex-handoff skill from my skills folder".

## If something goes wrong

| What you see | What to do |
|---|---|
| The Code part of the app won't open | It needs a paid Claude plan. Check that you're signed in to the account that has it. |
| Claude can't find the skill | Close the app completely and open it again. If that doesn't help, send the message from step 2 again. |
| Codex is not installed, or not signed in | Tell Claude: "Help me install Codex and sign in with codex login". Then do step 3 again. |
| A limit was reached | One of your plans is used up for now. Claude tells you when it refills. |
| Anything else | Copy the error message, paste it to Claude and ask "What does this mean, and how do I fix it?" |

## If you already use Claude Code in a terminal

Install it as a plugin, then sign in with `codex login`:

```text
/plugin install codex-handoff --marketplace fshadrin/codex-handoff
```
