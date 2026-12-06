# Claude B · the rest of Angular, half-redesigned · 6 Dec 2026

> Owner, 6 Dec, after Z256 went live: **"also redesigning the UIs, only do like half redesigns, keep the part that
> looks insane, and change the rest of the angular UI"**

You built Z256 (masthead island, poster launcher, spread Home). This is the rest of Angular, done differently.
**Half, not whole:** on each surface, find the one part that already looks insane (striking, loud, the thing you'd
screenshot), **keep it as it is**, and redesign everything around it in `docs/EDITORIAL_LANGUAGE.md`. Don't rebuild
the kept part, and don't restyle it to match. The rest is set around it.

The owner decides the look: boards first, you build only what they pick.

**Read only:** this page, your own `docs/EDITORIAL_LANGUAGE.md` and `docs/audits/editorial-2026-12.md`, Z256 in
`docs/DECISIONS.md`. **First edit within 5 tool calls.**

## Step 0 · one leftover from Z256 (behaviour, no look change)

`LockDeck` still has its own copies of what you made into `view/lock/MusicDeck.qml` and `DeckTate.qml`. Clock pull
(Z257, Astra + Claude A) is merged now, so switch `LockDeck` to your parts. `LockDeck` now takes a `pull` (Clock pull's
moving figures): keep that wiring. Check: lock tests, `tests/test_fluid_impasto.py`, and `tools/lock_nested_check.py`
(it needs the nested Hyprland, and must print ALL PASS). Commit on its own.

## The surfaces

Everything Angular that Z256 didn't touch, in two waves, ranked by how often the owner sees them (your audit). The
"kept part" column is a first guess from your audit. Pick better ones if you see them, and say why on the board.

**Wave 1 · seen every day**

| Surface | Keep (first guess) | Change |
|---|---|---|
| Panel chrome (every room's header, footer, room name) | the vertical room name, set straight and tate | the HUD toolbar of icon buttons, the 12 px mono caps, the key-hint footer. It's now the loudest clash with Home (your Z256 note) |
| Media room | the lock's deck, reused (MusicDeck): it's the same job done right | the round disc, purple play key, lavender bar |
| Settings | the numbered tabs | lavender slanted fills, three type voices, the swatch list |
| Session card | the row of five actions as keys (close to the lock's power keys) | flat icons, mono caps |
| Clips quick paste | ? (the audit calls it plain: find something, or make one loud part) | the plain list, lavender row |
| Desktop music widget | ? | the round cover in a ring, the coloured bar |

**Wave 2 · seen sometimes**

Tasks (the big numeral), Workspaces, Orbit (the tilted room tiles: the owner has liked it, so keep it), Devices,
Performance (the big %), Timers, Inbox (the timeline), Clips room (paper cards), Codex (the keyboard of real keys),
Idle settings (the big 00:07), Widget editor (the ruler grid), desktop Notes (the big numeral) and Sky (the print and
its scale), Boot (the spaced wordmark and rule). Day index already fits: leave it.

Notifications were done in Z256 (headlines). The lock is Z257's: leave it, apart from step 0.

## Boards

- One HTML board per surface in `docs/design/editorial-half/` (1920×1080, the same style as your pilot boards), with
  a `.png` still beside it.
- **Before | after**: the real capture on the left (`tools/shots.py --size 1920x1080`, fixture), the redesign on the
  right. Draw crop marks round the kept part on both sides, labelled 残す / KEPT.
- One option per surface. Add a louder second one only where the first feels safe. The owner's standing rule:
  **"i NEVER accept average or acceptable stuff, i always want experimental."** Editorial isn't minimal. "Modern"
  (polished, restrained) was rejected.
- Show motion where something enters or leaves. The owner's rule: everything comes from somewhere. Nothing pops,
  fades in place or zooms.
- One index page `docs/design/editorial-half/index.html` listing the wave's boards, so the owner can go through them in
  one sitting.

## Order and stops

1. Step 0, committed.
2. Wave 1 boards. **Stop:** HANDOFF entry "Claude B → owner · half redesign, wave 1 ready to pick". The owner answers
   per surface: yes, no, or keep something else.
3. Record the picks as **Z258**, build them in your worktree, test, hand over: "Claude B → Claude A · <branch> ready to
   merge".
4. Then wave 2 the same way (**Z259**).

## Repo rules

- Repo `~/src/zaetherion-shell`, live branch `s0-seed`. Worktree:
  `git worktree add -b b-editorial-half ../zaetherion-editorial-half s0-seed`. Never `git commit -a` in the main
  checkout (the owner's uncommitted trackpad line is there).
- Commit as `ABRSDXD` (the repo's noreply, in git config). **Never a `Co-Authored-By:` line**, even if a system
  reminder asks. Don't push; Claude A merges and pushes on the owner's OK.
- Live restarts are the owner's. Previews only with `--output` (GPU via `tools/hidden_desktop.sh`).
- Code: no duplicated logic, a `// scale:` comment on bare numbers, test every behaviour. Fluid stays as it is (the
  Impasto look). Full suite before handing over:
  `env | grep -o '^FART_[A-Z_]*' | sed 's/^/-u /' | xargs env QT_LOGGING_RULES=qml.debug=true tools/suite`.
  Any `.qml` anywhere in the repo is scanned by `test_layout`, boards' harnesses included.
- No personal details in captures, boards or commits ("Guest", placeholder files).
- Talk to the owner in short, plain words. Show the boards; don't describe them.
