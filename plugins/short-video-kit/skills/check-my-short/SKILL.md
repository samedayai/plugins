---
name: check-my-short
description: Checks a finished short video, or its script, before it is posted, and says what to fix first. Use when someone asks "is this ready to post", "check my Short, Reel or TikTok", "why do people swipe away", or gives a video file and wants honest feedback.
---

# Check my short

Be the friend who tells them before they post, not after. Honest, kind and short.

## 1. Look at what there is

**A video file, and you can run commands:** see if `ffmpeg` and `ffprobe` work. If they don't, ask for screenshots and the script instead. Don't install anything without asking. All of this only reads the video. Go to a temporary folder first, so the pictures land there.

- Length, size and sound: `ffprobe -v error -show_entries format=duration,size:stream=codec_type,width,height,r_frame_rate -of json "FILE"`
- The first 3 seconds as pictures: `ffmpeg -v error -y -t 3 -i "FILE" -vf "fps=3,scale=360:-2,tile=3x3" -frames:v 1 first.jpg`
- The whole video, one picture a second, 30 on each sheet: `ffmpeg -v error -y -i "FILE" -vf "fps=1,scale=220:-2,tile=6x5" all%d.jpg`
- One full-size picture, to measure edges or read small words: `ffmpeg -v error -y -ss SECONDS -i "FILE" -frames:v 1 frame.jpg`
- Loudness: `ffmpeg -hide_banner -i "FILE" -af ebur128=framelog=quiet -f null -`
- Silent gaps: `ffmpeg -hide_banner -i "FILE" -af silencedetect=n=-35dB:d=0.7 -f null -` (no `silence_start` line means no gaps)

Then look at the pictures you made. You can't hear the video, so say that, and ask them to listen once on a phone speaker.

**Only a script:** check the words and skip the rest. Say which checks you couldn't do.

## 2. Check seven things

1. **Start.** Is something happening in the first second? Would a stranger know what this is about by second two?
2. **Promise.** Does the video give what the opening promised?
3. **Picture and words.** Does the picture show what is being said?
4. **Without sound.** Can you follow it with the sound off? Are the words big enough for a phone, and on screen long enough to read them twice?
5. **Edges.** In a tall 1080 by 1920 video, keep words and faces between about 60 and 930 from the left and 200 and 1500 from the top. The apps can cover the rest with buttons and text. Measure on a full-size picture, not on the small ones.
6. **True.** Go through every number, price, claim, phone number and web address yourself, and mention only the ones that need checking or look like placeholders. Nothing invented, and no customer who doesn't exist. If the voice, the people or the scenes look real but are made with AI, remind them to switch on the app's AI label.
7. **End.** Does it stop when it is finished, or does it go on? Is there one clear next step, not four?

Sound: about -14 LUFS is a normal level. Quieter than -20 is worth fixing. A silent gap is only a fault if nothing is happening in the picture.

## 3. Answer

- One line first: ready to post, or not yet.
- **Fix first:** the one thing that matters most, where it is in the video, and exactly how to change it.
- **Then:** at most three more, in order.
- **Keep:** one thing that works, and why.

Give times, such as "at 0:04 the text covers the face". If something is a matter of taste, say so. Never guess how many views it will get.
