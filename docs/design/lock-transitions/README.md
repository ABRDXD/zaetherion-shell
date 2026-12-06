# Four cuts for the Fluid lock

**First pick · [Clock pull](clock-pull.dc.html).** Look at 15:52 in the black clock tile beside the calendar. The colon pinches shut. As the tile widens, its black face takes on charcoal gray. A slit at the baseline admits the poster texture through that same stock. The 52 pulls the tile's right edge with it while the 15 takes the other side of the baseline. The four captured figures carry on into the lock's two sizes of type. At their feet the launcher bezel opens into the music deck or the quiet poster's small print. On unlock the field withdraws first. Follow the small awake time back to the same four slots as the desktop closes around it. [Watch the lock, wake and return](clock-pull.mp4).

**[Rule press](rule-press.dc.html).** The line that the password rises from can also take it back. Two ribbed steel jaws meet at that height. When the desktop locks they pull apart, catching a narrow reflection of the widgets in their bevels and leaving a printed impression between them. The dock stays pinned until the lower jaw reaches it. On release the field goes into its slot first. The jaws come home, exposing the desktop at its original size above and below the sheet. The last trace of the lock is a line being pulled into the left margin.

**[Concertina](concertina.dc.html).** Watch the dock icons fold face to face. Six lengths of the frozen desktop stand on alternating left and right creases. The first crease catches just left of centre. The load works outward, leaving the poster visible between the folded faces. One facet catches the light while its mate goes dark. After the password withdraws, the outer creases release first and the same six lengths lay the desktop flat again. The widths of the icons tell you exactly how much paper the machine is holding.

**[Galley exchange](galley.dc.html).** The sheet is set in three long metal trays, divided at the password rule and the deck rule. The middle tray runs against the other two. Its knurled end pushes a strip of the desktop right through the opposite margin. At the foot, the dock and the cassette deck occupy opposite ends of one runner. Release the password and the middle tray draws back first, the deck follows, and the clock tray closes the bed. The ragged intermediate image is the point of this cut. Each row is a rigid piece that weighs something.

Open any board directly in a browser. **Replay lock** starts on the desktop. **Replay unlock** starts on the accepted-password fixture. Switch **Poster** at any playhead position to compare the same instant with music. Drag the timeline to stop on a frame. **Play**, **0.25×** and **Loop** work on the selected take. Loop leaves 480 ms between takes for inspection.

To see an interrupted entry, stop halfway through a lock and press **Wake here**, click the frame, or type a letter. The wake begins at the current pose. Scrub back across the point where you interrupted it to see the join.

## Cue sheets

All times are milliseconds from lock or password acceptance. **P** is the wake's press curve, `cubic-bezier(.76,0,.18,1)`. Distances are in pixels on the 1920 × 1080 bed. Clock pull has its own cue sheet below. These shared registration tracks apply to Rule press, Concertina and Galley exchange.

| From | Over | What happens | Curve |
|---:|---:|---|---|
| Lock 0 | 72 | Drain the frozen desktop's colour. Frame zero carries the original pixels. | P |
| 320 | 640 | The hours travel 820 px from the left. The minute block, caption and seconds line travel 1150 px from the right into their printed positions. | P |
| 440 | 590 | The season or vertical title clears the right trim and travels 380 px home. | P |
| 590 | 480 | The foot comes up 220 px. With music, the lyric travels 460 px from below and the sleeve, scale, transport and counter rise together onto the deck rail. | P |
| Unlock 0 | 180 | The accepted strip moves its top 16 px up to the rule. Its contents travel another 84 px behind the slot lip, taking the four squares and 解錠 key with them. | P |
| 80 | 300 | The name and 合言葉を pull 680 px left beyond the margin. | P |
| 110 | 360 | 鍵 pulls back out through the top, the rule retracts to its left anchor and the power keys slip out to the right. The little hours and minutes clear the left trim. The music deck sinks 220 px into the foot. | P |
| Last 90 | 90 | Return colour to the visible desktop. At the endpoint the entire original capture is in register. Release the session here. | P |

### Clock pull · 1160 in / 910 out

The desktop clock sets the poster. Contents fade at 30–375 ms while the peripheral cards move 24 px toward their nearest edge. From 35–595 ms, each black face takes the same graphite gray. The island widens from 155 ms and the dock follows at 245 ms. Once the surfaces meet, their joins disappear into the common ground. From 535 ms the texture prints through, followed by Japanese type, music metadata and playback controls. The figures carry their original spacing into the two poster sizes along one continuous path. The accepted password retracts first on return. Opening the stock in reverse restores each surface before its contents. An output with no visible clock goes straight to the poster.

### Rule press · 1160 in / 800 out

| From | Over | What happens | Curve |
|---:|---:|---|---|
| Lock 0 | 340 | Two thin edges at y 640 feed from the left across the desktop. Their bevels deepen to 42 px as the steel takes the load. | P |
| 150 | 1010 | The upper jaw travels from y 640 to the top trim, laying down the upper impression. The unprinted desktop stays flat ahead of it. | P |
| 220 | 820 | The lower jaw travels 440 px to the foot and takes the dock under last. Each bevel carries 64 scan lines of adjacent desktop; the teeth run out at the screen edges. | P |
| Unlock 145 | 540 | The upper jaw returns from the top toward the password rule. Desktop pixels above it already occupy their final positions. | P |
| 180 | 460 | The lower jaw returns from the foot. The dock comes clear while the two edges are still far apart. | P |
| 630 | 130 | Retract the steel edges from right to left. Colour returns from 710 to 800. | P |

**Build cost.** Two source rectangles from one frozen texture, two clipped bevels and two narrow resamples of the same texture. The registration ticks are part of the jaw. No custom shader required.

### Concertina · 1220 in / 840 out

| From | Over | What happens | Curve |
|---:|---:|---|---|
| Lock 0, 74, 148, 222, 296, 370 | 850 each | Counting bays 1–6 from the left, fold 3, 4, 2, 5, 1, 6. Each 320 px bay collapses onto its left crease if odd or its right crease if even. | P |
| Throughout each fold | Same stroke | Project two 160 px faces into the remaining span. The ridge moves toward the far edge, the near face catches light and the far face casts a shadow onto the poster. Both faces and their shadow reach zero width at the spine. | Linked to fold |
| Unlock 130, 172, 214, 256, 298, 340 | 450 each | Open bays 6, 1, 5, 2, 4, 3. Each opens from the crease that took its desktop pixels. The last ridge lays flat at 790. Colour returns from 750 to 840. | P |

**Build cost.** Twelve horizontally scaled texture crops. For fold fraction `p`, span is `320(1−p)` and the first facet takes `span × (0.5 + 0.32 sin(πp))`. The second gets the remainder. Mirror odd/even bays. Use the same sine for the ridge light and the 42 px contact shadow. Plain transforms and flat shading suffice.

### Galley exchange · 1180 in / 820 out

| From | Over | What happens | Curve |
|---:|---:|---|---|
| Lock 0 | 850 | The middle row (y 640–936) draws its poster from the right and sends the matching desktop strip out through the left. | P |
| 110 | 980 | The upper row enters from the left. Its steel end displaces the clock and upper desktop widgets toward the right. | P |
| 260 | 920 | The foot feeds from the left. Watch the dock ride the leading end while the sleeve takes its place at the trailing end. | P |
| Unlock 140 | 480 | The emptied password tray runs back to the right. Its desktop strip returns from the left. | P |
| 190 | 510 | The foot returns to the left. The dock rides back into register from the right. | P |
| 230 | 510 | The clock tray follows the foot. Its end clears the left trim at 740. Colour returns from 730 to 820. | P |

**Build cost.** Three rectangular clips on a shared poster texture and three matching crops of the desktop. Each pair travels one screen width with a 28 px steel lip at the join. Render the evolving wake into the shared poster so it stays aligned across the rails. No custom shader required.

## Interruption and handover

- On input, start the approved 1550 ms wake immediately on the sheet already in the machine. Continue the interrupted mechanism and registration tracks from their sampled lock time to the end in the lesser of 240 ms or the remaining entry time. The playhead advances linearly through those remaining curves. The wake clock starts at zero alongside it. A resting poster goes directly into the same wake.
- In the shell, acquire the session lock before presenting frame zero. The visible desktop is a per-output frozen image. It accepts no desktop input. All outputs run their own mechanism together, including idle-triggered locks.
- Keep that image until the final unlock frame. A window that changed while locked can update at takeover. The board can verify registration against the fixture only. Under reduced motion, lock, wake and unlock settle on their destination in one frame.
- The plates adapt the approved no-music and music-awake board markup, with the same fixed time for comparison. Wallpaper, sun cover and grain are local copies of the lock-deck fixtures. The desktop is the supplied Fluid dock capture. The name and password squares are placeholders.
