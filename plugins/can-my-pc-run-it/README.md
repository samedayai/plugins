# Can My PC Run It?

Ask Claude which free AI models your own computer can run. The plugin reads your graphics card, memory, processor and free disk space, compares them with a list of free models, and Claude answers in plain English: what fits, how big the download is, and roughly how fast it should feel.

**Try asking**

- "Can my PC run Qwen 4?"
- "What's the best free AI for my computer?"
- "My friend has an RTX 3060 and 16 GB of memory. What can he run for coding?"

**What it needs:** Windows and Claude Code running on that computer. On a Mac, use the [web checker](https://samedayai.co/tools/can-my-pc-run-ai).

**What it does on your computer:** it runs one read-only PowerShell script, [check.ps1](skills/can-my-pc-run-it/scripts/check.ps1). The script uses Windows' own hardware information. It doesn't open your files, change settings, install anything or use the internet.

**Your details:** the results appear in your Claude chat. The answer includes a link to your result page on samedayai.co. That link contains only your graphics card, memory size and memory type, and nothing reaches the website unless you open it.

**Limits:** speeds are estimates from published memory speeds, not tests. Only the models in the list are covered.

Made by [Same Day AI](https://samedayai.co). MIT licence. Questions: https://samedayai.co/contact
