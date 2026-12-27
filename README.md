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

## Short Video Kit

Five skills for Shorts, Reels and TikTok: new ideas from a video that worked, a stronger opening, a timed shot list, one look for every picture, and an honest check before you post.

Ask Claude: *"What should I post next?"*, *"Make a shot list for this script"* or *"Is this video ready to post?"*

```
/plugin marketplace add samedayai/plugins
/plugin install short-video-kit@samedayai
```

- Works on Windows, Mac and Linux. With [ffmpeg](https://ffmpeg.org) installed, the check looks at the video file itself. Without it, send screenshots and the script.
- No Claude Code? Copy a skill from [our page](https://samedayai.co/plugins/short-video-kit) into any AI chat.
- It doesn't promise views, copy other people's videos or make up facts.
