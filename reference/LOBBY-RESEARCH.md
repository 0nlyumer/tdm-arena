# Lobby Research — PUBG Mobile proportions (v3.0.0 round, child B)

Date: 11 Dec 2026. Method: web image search, 4 lobby screenshots fetched,
2 clean full-screen captures pixel-measured (visual grounding bboxes),
cross-checked against 2 more. Layout proportions only — original art,
names, colours-as-language (no assets/text copied).

## Sources
1. igv.com account listing screenshot, 2400x1080 (20:9), C6S18 lobby,
   2024-05-22 — page: https://www.igv.com/es/items/1794319751254642689
2. ExitLag blog screenshot, 1000x462 (~21.6:9), C6S19 lobby, 2024-05-23 —
   page: https://www.exitlag.com/blog/pt/servidores-pubg-melhores-regioes/
3. SamMobile 120fps article screenshot 2560x1182 (settings menu open) —
   https://www.sammobile.com/news/enable-pubg-120-fps-galaxy-s23-s24-other-samsung-phones
4. ICTfix Galaxy A72 review screenshot 1920x1080 (2021 lobby) —
   https://ictfix.net/gaming/samsung-galaxy-a72-pubg-gaming-review-new-update/

All four agree on the skeleton; sources 1+2 measured below. Both are wider
than our 16:9 (1280x720), so widths were height-normalised
(px_width / ref_height x 720) before adopting; heights are direct %.

## Measured elements (% of screen; x,y = top-left)

| Element | Ref1 x/y/w/h % | Ref2 x/y/w/h % | Adopted @1280x720 |
|---|---|---|---|
| START button | 3.6 / 83.6 / 13.6 / 12.5 | 0.3 / 83.8 / 16.9 / 11.5 | x20 y606, 236x86 (18.4%W, 11.9%H), bottom-LEFT |
| Mode card (above START, same width) | 3.6 / 68.2 / 13.6 / 15.0 | 0.3 / 57.6 / 16.9 / 26.2 (incl. themed tile) | x20 y498, 236x102 |
| Character (full body, gun in hand) | 40.1 / 8.1 / 13.9 / 86.2 | 38.9 / 7.5 / 20.1 / 84.0 | centre x~47% (602), head y~58, feet y~662, height ~85%H |
| Profile avatar (TL) | 3.6 / 0.4 / 3.9 / 8.2 | — | 54x54 at (16,10), name text right of it, NO panel |
| Friends/teammates (under avatar) | 3.8 / 8.9 / 9.1 / 15.3 | 0/122 + avatars, same spot | x16 y76, avatar squares 38px + invite |
| Currency (TR) | 78.8 / 1.3 / 17.4 / 4.4 | 78.6 / 1.2 / 17.8 / 5.0 | right-aligned text+icon, h34, font ~18, no pill bg |
| Right icon panel (RP/shop/events) | 79.7 / 6.6 / 16.4 / 9.4 (+promo tiles to ~40%H) | same | icon tiles 60x60 right edge; NO promo tiles (colour noise) |
| Chat / team-up bar | 57.9 / 83.9 / 26.4 / 4.0 | same row | x~742 y632, 430x32 translucent strip |
| Emote smiley (in chat row, right) | 89.4 / 84.4 / 1.7 / 3.5 | same | 36x36 icon button at chat-bar right end |
| Bottom nav (text tabs) | 57.3 / 92.6 / 32.2 / 3.5 | 41.0 / 92.0 / 49.5 / 4.5 | text-only tabs, y682 h30, centre-right, NO bar background |
| Game logo | top-centre, small | top-centre, small | "TDM ARENA" 18px letterspaced, top-centre |

## Visual language (why ours looked childish, and the fix)
- ONE accent colour only: START is saturated yellow (#F6E10C in refs) with
  BLACK bold condensed text, square corners (radius ~2px). Everything else
  is translucent near-black panels (alpha 0.55-0.80) + white/grey text.
  The only other colour is tiny red notification dots. Promo tiles on the
  right are the colour noise — a mature lobby drops them.
- Adopted: START amber-yellow #E9B10C (mature step from ref yellow toward
  our orange identity; colour stays fixed, not changing), black text,
  radius 3, no pulse animation. All teal/blue/brown button fills removed.
  XP bar + active-nav underline reuse the same amber. Currency glyphs small
  gold / desaturated pale blue. Hairline borders white 12-16% alpha.
- Type: condensed uppercase, small. Nav tabs ~15px at 720p, labels 11-13px,
  name 19px, mode map name 21px, START ~34px. No 46px display text.
- Character is the hero: ~85% of screen height, feet ~92%H, centre ~47%W
  (slightly left of true centre, balancing right-side UI), gun held across
  body. UI hugs edges; middle of screen is empty scene.
- Top bar is not a bar: avatar+name TL, logo TC, currency TR, all floating
  on a soft top scrim. Bottom nav floats on bottom scrim, no panel strip.
- Buttons are SMALL and mostly text/icon tiles. Biggest element after the
  character is START at ~18%W. Nothing is 300px+ wide except chat strip.

## Old lobby vs measured (what was wrong)
- START 344x94 bottom-RIGHT orange, pulsing -> 236x86 bottom-LEFT amber, still.
- Mode card 344x96 + separate 344x44 camera chip -> one 236x102 card,
  TPP/FPP chip inside it (refs show "4 TPP | Erangel" inside the card).
- Profile panel 292x84 -> avatar 54 + bare text (refs: no panel).
- Currency pills 150x42 x2 + ACCOUNT 140x42 -> bare icon+number text h34.
- Friends panel 262x216 right -> teammates strip TL under avatar (ref spot).
- Left column 4 buttons 300 wide (rooms/daily/howto/credits) -> right-edge
  60px icon tiles (ref RP/shop column) + tiny text links bottom-left.
- Bottom nav full-width bar 66px, items 168 wide -> floating text tabs h30.
- Centre title 24px + season pill + nameplate 25px + swatches 104x44 x4
  -> small logo TC, season becomes first nav tab, nameplate 16px at feet,
  character-select chips 76x34.
