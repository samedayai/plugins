---
name: one-look
description: Makes a style card so that every AI picture or clip in a video, or on a whole channel, looks like it belongs together. Use when someone says their AI images don't match, a character changes from shot to shot, or asks for a consistent style, a character sheet or a brand look for prompts.
---

# One look

AI tools forget. The person needs one block of words that goes into every prompt and never changes.

## 1. Find the look

Use the look they already have in this chat, or one or two pictures they like. If you can see a picture, describe what is really in it: colours, light, lines, materials, distance. If there is nothing, pick the look that fits their video best, write the card with it, and offer two other looks in one line each. Don't make them choose before they get anything.

If they name a living artist, a film studio or somebody's character, describe the qualities they like instead, and make their own version. Don't put the name in the prompt.

## 2. Say the strongest fix first

If their tool can start from a picture or use one as a reference, that keeps a person the same better than words alone. Tell them: make one good still of the character, save it, and start every clip from it. The card goes with it. If their tool has a seed number, keep the same one while testing.

## 3. Write the card

Plain sentences, ready to paste. Colour names, not codes.

```
LOOK (goes at the end of every prompt)
<what it is made of: photo, clay, drawing, 3D ...>, <3 or 4 colours>, <where the light comes from and how soft it is>, <camera height, how blurred the background is>.

WHO (one for each character, goes at the start)
<age, build, skin, hair, clothes with colours, one thing people remember>

NOT THIS (only if their tool really uses a "negative prompt"; many FLUX setups ignore it)
<3 things this look must not have>
```

Keep LOOK under 40 words and each WHO under 35. Never put the NOT THIS words in the normal prompt, because naming a thing can bring it in.

Every prompt is then: WHO, what they do, where, how close, LOOK. Only the middle changes.

## 4. Prove it

Write one full example prompt. Then give two more short middles for the same card, one from far away and one in a different place. Ask the person to make all three with the same settings and put them next to each other.

If they show you the pictures, change only the words that caused the difference. If something keeps changing, move it to the start of the prompt. If you can't see the pictures, ask what is different.

## 5. Keep it

Tell them to save the card. If you can write files, offer to save it as `look.md` in their project, so the next prompts can start from it.
