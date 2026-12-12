# Child J — red-shirt AKM hold + guns exact audit (12 Dec, Omer hukum)
No commit/version. H files (character_look/preview) untouched; sirf
Weapons.hold_preset values + build_guns_v40 detail + 4 GLB rebuild.

## Red shirt = character 6 (cap + red tee), P-47
Compare (PUBG lobby AR ref vs hamara pehle):
| Cheez | PUBG | Pehle | Ab |
|---|---|---|---|
| Gun height | chest, stock ~1.45m grip ~1.28m | waist grip 1.08m | grip 1.24m, stock upar chest |
| Muzzle angle | diagonal ~-21° stock-high | flat ~-6° | -22° (dir -0.88,-0.38,0.28) |
| Torso se doori | gun torso se judi, stock silhouette overlap | z=0.16 aagay float | z=0.11 qareeb |
| Elbows | bent, tucked waist | seedhay latke | bent (haath upar+qareeb) |
| Dono haath | grip + handguard wrap | left haath neeche latka khula | bone fore-grip par (lh_fore 0.029m) lekin ungliyan abhi khuli — finger wrap H ka grip kaam, pending |
| Torso turn | halka contrapposto | seedha | stance pehle se (child G/H) |

Stand: low-ready qareeb (z .10→.08, dir -9° down). Run: chest
diagonal zyada (dir -0.42,-0.28,0.86, hand 1.24/z.12).
SMG/Shotgun/DMR/Crossbow lobby bhi chest-diagonal qareeb.
Measured: lobby rh_grip 0.012 lh_fore 0.029; stand 0.020/0.068;
run 0.024/0.008; HOLD DONE fails=0.
Shots 1920: screenshots/v57hold-v58j-{lobby,stand,run}-bear*.png
Compare updated: screenshots/weapon-hold-compare-ar.png (v58j).

## Guns honest looks % (silhouette+detail vs real)
P-416 72, P-47 58, P-SCAR 70, P-Uzi 52, P-UMP 48→55, P-98 68,
P-24 55→60, P-AWM 65, P-SKS 60, P-686 66, P-1897 64, P-92 55→60,
P-Crossbow 45→52, P-249 55, melee 70. 100% procedural se nahi
hoga — AKM link wala model license saaf ho to P-47 sab se bara jump.
Detail add (AABB-safe): hornet panel/port/selector/mag+fore ribs/
rail slots; crossbow cam discs/stirrup/fletching/rail slots;
pistol front serrations/port/grip ribs/beavertail; ridge mag ribs/
fore slots/brake slots/bolt ball/screws. GLB rebuild hornet/
pistol/ridge/crossbow, lobby render verify (hornet/crossbow shot).

## AKM link
WAIT: Omer ka link abhi nahi aaya. Link mile baghair koi download
nahi; aane par license check (ripped/unclear = nahi lagega),
phir grip_frac/fore_frac re-measure + hold re-verify.
