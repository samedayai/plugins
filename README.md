# Same Day AI plugins for Claude

Small, free, useful plugins. Plain English, open source (MIT).

## Can My PC Run It?

Ask Claude: *"Can my PC run Qwen 4?"* or *"What's the best free AI for my computer?"*

It reads four things on your computer (graphics card, memory, processor, free disk space), compares them with our list of free AI models, and tells you what fits, how big the download is and roughly how fast it will feel.

**Install** (Claude Code, or the Code tab in the Claude desktop app):

```
/plugin marketplace add samedayai/plugins
/plugin install can-my-pc-run-it@samedayai
```

- **Windows** for now. On a Mac, use the [web checker](https://samedayai.co/tools/can-my-pc-run-ai).
- **Private:** the check is read-only, installs nothing and sends nothing to us. Your answer includes a link to your own result page; it holds only your specs, and nothing is sent unless you open it.
- **Speeds are estimates**, worked out from your card's memory speed. They are not tests.

Read the whole script before you run it: [check.ps1](plugins/can-my-pc-run-it/skills/can-my-pc-run-it/scripts/check.ps1)
