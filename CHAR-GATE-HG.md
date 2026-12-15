# CHAR GATE HG — 15 Dec 2026 (work only, koi commit/release/version/staging NAHI)

## Gate faisla
**Gate NOT met. 100% ya near-100% ka koi dawa nahi.** Char5 slits patli hui magar baqi hain, Char7 ka bara centre tab gaya magar chhota kala nishan + skin slit baqi, Char1 bowl/cap halka behtar magar baqi, Char8 arc gayab barqarar. Identity teeno ki reference se door hai.

## Naapi hui root causes (blind tint nahi)
- **Char5 fringe inverted-V thi:** centre ymin 1.792, temple (x±0.05) 1.743–1.766 — centre uncha, temple neeche; bara matha + curtain read. Bob tang thi: hair rx 0.063, sar brow par xmax 0.057. Side hair ymin 1.702, cards 1.691.
- **Char5 "strings" hair nahi:** Char5Necklace/Char5Cord geometry hai (x±0.085, y1.594–1.809). Accessory hai, delete nahi ki; face shot mein ab bhi hair strings jaisi lagti hai — imandaar gap.
- **Char7 tab geometry centre-neeche nahi thi:** centre ymin 1.891 sab se uncha tha; shell front z 0.103 vs matha z 0.055 (y1.885) overhang + centre lift tab/notch banata tha. Crown flat (ymax 1.948 centre tak).
- **Char1 crown flat:** ymax 2.015 (|x|<0.03), 2.007 (|x|0.07); shell front z 0.099 vs matha z 0.046 — cap/brim overhang.
- **Char8 arc gayab barqarar:** y1.93 cap zmax 0.072 > brim 0.066; y1.94 cap 0.068 > brim 0.062. Char8 geometry chhui nahi.
- **Slit diagnostic sabaq:** pehla hide-prim diag GHALAT tha — CharacterLook.apply() body ko PerfMergedBody mein merge karta hai, asal prim hide karne se merged copy nahi chhupta. Valid saboot: raw GLB (apply baghair) mein Char5 slit nahi, Char7 X nahi; merged-surface hide (diag5) mein cards hide karne par slit bare safed semicircle ban gayi (eye/lid top fringe-brow gap se), shell hide par bhi rahi. Hair textures (shell/cards) mein safed band nahi — texture wajah nahi.
- **Groove fold:** groove derivative amp×n Char5 0.079, Char7 0.104, Char1 0.115 radius 0.07–0.09 ke barabar/ziyada — shell/cards fold. Amp kam ki: Char5 0.0018→0.0007 (n36), Char7 0.0026→0.0008 (n40), Char1 0.0024→0.0010 (n40). Outward frac 0.986→0.996–1.000 (Char5/7), degen 0.

## Rebuild (Char1/5/7 hair+scalp+cards, LOD0/1/2; 9 GLB)
- Char5: rx 0.070, rzf 0.112, edge [1.782,1.780,1.728,1.700,1.696] (centre eye-top 1.773 se oopar, brow-top 1.786 ke qareeb), sweep −0.004, lift 0, taper 0.90, cards 520/320/210 chaudi 0.0105. Side hair ymin 1.702→1.725, cards 1.691→1.719, bob x±0.077/cards ±0.081. Fringe centre 1.779–1.790, x−0.05 1.785, x+0.05 1.764.
- Char7: rx 0.093, rzf 0.112, edge [1.876,1.864,1.842,1.834,1.832], lift 0.014→0.004, cards 560/340/220 hang 0.35. Fringe centre 1.876, x±0.05 1.865–1.873 — bara tab/notch GAYA.
- Char1: rx 0.089, rzf 0.112, edge [1.986,1.976,1.942,1.930,1.924], sweep −0.013, crown_p 0.30. Centre below-brow 0, centre ymin 1.983. Tee/sleeve HG mein chhua nahi (HF sleeve barqarar, rewear laal verified).
- GLB roughness Char5/7 hair 0.75→0.92 align ki; slit is se nahi gayi (look material override karta hai) — dawa nahi.

## Verify
- Winding/normal: 27 WIND + 27 VERIFY lines (har rebuilt prim LOD0/1/2), outward 0.989–1.000, degen 0. Flipped: Char5/7/8/9 [] har LOD; Char1 file sirf purane Char3/Char4 card/cap (HG ne nahi chhue).
- Heights: Char1 1.632, Char5 1.601, Char7 1.604, Char8 1.604, Char9 1.595; soles ~0 (−0.002..0.000).
- Grip final: Char1 R6/L5mm clear_min 0.170; Char5 R6/L3mm clear_min 0.053 — clearance variance band barqarar, hair surgery ne rig/gun/grip nahi chhua.
- Mats 86/26/18/19/20, clips LOD0 50/50/2/2/2, extensionsRequired none — 15 files QA pass.
- Fresh --import before-shots se pehle aur har rebuild ke baad; chars/lobby1/lobby5 exit 0, script error 0.
- Rewearable: Char1 laal tee+sleeve, Char5 laal top composites mein verified. Lobby5 shots ne lobby1 shots overwrite kiye (same prefix) — lobby1 saboot logs mein hai.
- Staged: kuch nahi (git diff --cached khali). version.json/updater/lobby stamp/cloud chhue nahi. Gun files doosre agent ki hain, HG ki nahi.

## Saboot (6400×928 wide composites)
- screenshots/v111hg-char5-before-final.png
- screenshots/v111hg-char78-before-final.png
- screenshots/v111hg-char1-before-final.png
- screenshots/v111hg-height-char9-before-final.png
- screenshots/v111hg-lobby-before-final.png (lobby5/Char5)
- screenshots/v111hg-rewear-before-final.png, v111hg-rewear78-before-final.png
- Diag: v111hg-diag5-5a/5b/7a/7b.png (merged-surface hide, valid), v111hg-diag4-5/7.png (raw GLB). Diag1/2 hide nataij PerfMergedBody ki wajah se invalid hain.
- Logs: logs/hg-measure*.log, hg3-dry.log, hg3-surgery.log, hg3-measure-final.log, hg3-qa.log, hg3-flipped.log, hg3-import-final.log, hg3-final-*.log, hg-diag5.log. Tools: tools/free_chars/hg_*.py, harness project/scripts/dev_v111hg.gd + scenes/dev_v111hg.tscn.

## Baqi gaps (imandaar)
- Char5: safed slits patli magar wazeh baqi; necklace strings; bara matha, chaudi/sapaat identity reference se door; strand realism kamzor.
- Char7: chhota kala X-nishan mathay par + oopar skin slit baqi (applied-look se jura, raw GLB mein nahi); kala smooth cap read baqi.
- Char1: bowl/cap halka kam magar baqi; socket/grey eye read baqi.
- Char8: arc gayab, magar muted navy cap + lambi identity gap baqi.
- Grip/clearance variance; phone touch/gyro/FPS Omer ke device test baghair sabit nahi.
- Agla qadam: Char5 eye/lid top ko fringe ke peeche asal occlusion se band karna (lid/eye geometry ya fringe z-profile), Char7 X ka applied-look source surface-bucket level par pin karna, phir identity/head proportions — sirf hair tuning se gate nahi milega.
