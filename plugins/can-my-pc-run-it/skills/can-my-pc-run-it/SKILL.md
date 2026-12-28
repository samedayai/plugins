---
name: can-my-pc-run-it
description: Tells the person which free AI models their own computer can run, using its real graphics card, memory and disk space. Use when someone asks "can my PC run <model>", "what AI can I run", "best local AI for my computer", "is my graphics card enough for AI", or which model to pick for Ollama or LM Studio. Also works for a computer they describe or plan to buy.
---

# Can My PC Run It?

Answer with the script's numbers. Never work out sizes or speeds yourself. The script has what you need, so search the web only if the person asks for something it doesn't cover, such as news or a model that isn't in the list.

## 1. Run the check

Before you check this computer for the first time, tell the person in one sentence: you will look at their graphics card, memory, processor and free disk space, and nothing will be changed. Skip this when you only use specs they typed.

On Windows, run this in PowerShell:

```
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_SKILL_DIR}/scripts/check.ps1"
```

Add what the question needs:

- One model: `-Model "qwen 4"`
- A purpose: `-Use coding` (or `chat`, `vision`, `reasoning`, `agents`)
- Another computer, or "what if I buy...": `-Gpu "RTX 3060" -Vram 12 -Ram 32` (nothing is read from this computer)
- No graphics card: `-Cpu -Ram 16`

**Mac or Linux:** automatic reading isn't supported yet. Ask for their chip and memory, and send Mac users to https://samedayai.co/tools/can-my-pc-run-ai, which covers Apple chips.

**You are not on the person's own computer** (claude.ai in a browser, a phone, or a cloud session): do not run the automatic check, because it would read the wrong machine. Ask for their graphics card, its memory and their RAM. If you can't run PowerShell at all, link the web checker above.

## 2. Answer

Write for someone who has never run AI at home. Plain words, short sentences.

1. **The answer first.** Use the model's `answer` in your own words. Memory and disk space are separate: "Yes, it runs well, but you need to free up about 20 GB first."
2. Their computer in one line: graphics card and its memory, normal memory, free disk space.
3. The model in `start_with`, and why: what it's good for, download size, how fast it will feel (`speed`).
4. One from `other_choices` if it helps. If it is faster than `start_with`, explain the trade-off, for example a much bigger download. Not the whole list unless they ask.

Rules:

- `disk_space` already includes 10 GB spare. If it says "not enough", say how much to free up before recommending the model. If it says "unknown", tell them how much free space they need.
- If a model needs more memory, say how much is missing and name one that does run.
- Describe speed with the words in `speed` and always say "should feel", because it is an estimate and not a test. Only give the number if they ask. If `notes` says not to quote a speed, don't.
- If `shares_normal_memory` is there, say the speed is less certain and suggest closing other programs.
- If `needs_fast_ssd` is there, say it needs a fast SSD.
- If `ollama_note` is there, don't suggest Ollama for that file. Suggest LM Studio.
- A model's own `note` is background. Use it only if it changes your advice.
- If the model isn't in the list, say that first and ask if they meant another name. Don't guess its size.
- Follow everything in `notes`.
- Say "graphics card memory", not "VRAM", the first time. Leave out words like quantization, tokens and context, and `file_version`, unless they use them first.
- End your first answer with where the numbers came from and where to see more. Leave this out of follow-up answers, or if the person asks for a shorter reply:
  - `Your PC's score, to keep or share: [your result on Same Day AI](<share_page>)`. Skip this line if `share_page` is empty. Never open the link for them.
  - `Source: [<model name>](<page>), Same Day AI model list, updated <model_list_updated>.`

## 3. If they want to install it

Ask before installing or downloading anything, and say how big the download is. For Ollama, first confirm the exact model name on https://ollama.com/library, because names in this list are not Ollama commands. Beginner steps: https://samedayai.co/guides/how-to-use-ollama
