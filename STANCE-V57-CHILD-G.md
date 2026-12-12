# v5.7 Child G — Lobby stance / posture (Omer 12 Dec)

Omer: lobby kharay honay ka posture theek nahi, seedha stand lagta hai.
PUBG lobby minimum, us se behtar natural confident stance chahiye.

## Research summary
- PUBG lobby: feet shoulder-width se kam, aik paon halka aagay + toe-out,
  weight aik taang par, doosri knee soft; hips halke turned, torso
  counter-turned taake chest camera ki taraf khula; sar viewer ki taraf,
  chin level; gun waist par horizontal dono haathon mein (child C hold);
  idle mein weight shift + look-around + weapon adjust (zinda, freeze nahi).
- Contrapposto (animation posing standard): weight aik leg par, hips aur
  shoulders opposite tilt (S-curve), hip/shoulder counter-rotation,
  free leg knee aagay soft, foot angles mukhtalif. Level hips+shoulders
  = attention/seedha stand, yehi purani galti thi.

## Pehle (measured, char6)
- Feet 0.46m wide A-frame, stagger 0.42 (clip ka split), dono knees locked
- Hip roll -0.4deg, shoulder roll -2.4deg (same sign, level torso)
- Hip yaw 5.3, shoulder yaw 16.5; sar neeche/side (LifeRig look)

## Implementation (sirf character_preview.gd — lobby only, match untouched)
`_apply_stance()` relaxed home pose mein, arm IK se pehle; stance
quaternions `_stance_q` mein store, idle-alive behaviours (look/wave/
sneeze/shift/head-micro) un par compose hote hain (overwrite nahi).
- Weight RIGHT leg (gun/stock side): foot peeche, toe-out 12deg, straight
- Free LEFT leg aagay: toe-out 24deg, knee soft bent (knee foot se aagay)
- Feet leg-IK planted (width ~0.37m, stagger 0.23m) — weight shift par
  slide nahi; ankle height clip se, floor clamp (sole sink nahi)
- Hips yaw ~-9deg (left hip aagay), roll left hip drop; pelvis 3.4cm
  weight foot ki taraf + 2.4cm settle (non-accumulating pos offset)
- Spine+Spine2 counter-yaw total ~19deg, counter-roll; chest open
  (halka peeche lean), breathing spine2 par
- Right shoulder zyada drop (weight side), left uncha
- Neck/head counter-turn viewer ki taraf, chin level halka up, 2deg tilt
- Slow sway weight transfer (hip roll/yaw + pelvis x) + existing
  breathing/head micro/LifeRig look — freeze nahi
- Per-character magnitude table chars 1-9 (1 squared, 3 hip-cocked zyada,
  5-9 Vitruvian moderate) — sab characters par lagta hai
- Toe direction world-yaw aim (`_aim_toe`): bone-local Y shin ke saath
  hai, local offset se toe nahi ghoomta tha (right -49deg, left toe-in tha)
- Child C gun hold compatible: gun dir (0.876,-0.102,0.471) unchanged,
  muzzle horizontal halka neeche, dono haath gun par

## Baad (measured)
| char | hip roll | shoulder roll | hip yaw | shoulder yaw | feet width | stagger | toe L/R |
|---|---|---|---|---|---|---|---|
| 1 | -4.1 | +4.1 | 6.8 | 1.4 | 0.343 | 0.214 | +24/-12 |
| 6 | -4.7 | +3.4 | 8.3 | 2.9 | 0.365 | 0.232 | +24/-12 |
| 9 | -4.7 | +3.4 | 8.3 | 2.9 | 0.365 | 0.232 | +24/-12 |

Hips drift check: pelvis position stable (accumulate nahi hota),
feet planted exact target par rehte hain.

## Screenshots 1920x1080
- screenshots/v57-before-stance-front.png / -34.png / -char6.png
- screenshots/v57-after-stance-front.png / -34.png / -char6.png
Harness: project/scripts/dev_v57_stance.gd (+ scene), --tag=before|after,
12/12 checks PASS after.

## Honest gap
- Front se torso twist ab bhi subtle hai; asal parh hip-cock + shoulder
  tilt + stagger se aata hai. Arms/gun hold ki stiffness child C ka
  area hai, stance usay nahi badalta.
- Sar aksar LifeRig look-around ki wajah se side/neeche hota hai
  (zinda idle) — home gaze viewer ki taraf hai lekin hamesha wahi nahi.
- Legs athletic width par hain, PUBG jitni tang nahi; aur tang karne se
  gun/hip clip ka risk tha.
