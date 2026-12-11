# LAN Friend Sync — v4.2 (dost lobby saath khara, exact condition,
# mera us ki screen, lobby roster broadcast, drop sync, loadout validate)

## v4.2 mein kya ban gaya
- LOBBY TOGETHER: host CREATE ROOM -> lobby screen; dost JOIN -> lobby
  screen (match mein seedha nahi). Net autoload par host-authoritative
  lobby roster broadcast (`net_lobby_profile`/`net_lobby_roster`):
  naam + look items (character/shirt/pants/boots/gloves/mask/cap/
  helmet/backpack/beard/outfit) + outfit colour + gun skin + selected
  primary + poora loadout + us gun ke attachments — sab host sanitize
  (catalog-valid, weapon loadout ke andar). Equip/loadout badlo to
  1.5 s poll se roster refresh, dost ki screen par bhi badal jata hai.
- Friend preview slots (right pehla dost, left doosra) same lobby
  backdrop mein, naam + weapon label, room chip + LEAVE ROOM. Dost ka
  helmet/bag hamesha show (local hide toggles sirf apne character par),
  weapon model + attachments (optic swap samait, match wala logic) +
  gun skin exact. Apna preview bhi ab loadout primary dikhata hai.
- Host START -> `announce_match_start` broadcast, sab dost loading se
  match mein. Match chal raha ho aur dost join kare to roster ke
  started flag se auto match join. Guest match node tayyar ho tab hi
  host roster bhejta hai (`net_client_match_ready` handshake) — lobby
  se aane par peer pehle se connected hone ki race khatam.
- ENEMY WEAPON DROP LAN SYNC: host drop stable drop_id ke saath sab
  clients ko (`net_weapon_drop`), uthana host validate (distance 5 m
  + useful), grant sirf uthane wale ko (`net_drop_grant`, secondary
  slot), node sab se gayab (`net_weapon_drop_taken`), 25 s expiry
  broadcast, mid-match joiner ko pare drops milte hain, rematch par
  drops saaf.
- LOADOUT HOST-VALIDATE: profile ke saath loadout (max 4 primary +
  pistol + melee, sanitize) host copy mein; weapon switch sirf
  carried/melee, host-granted buzzsaw (ammo > 0), ya respawn
  no-damage window mein apne loadout par. Ghalat request reject +
  asal weapon guest ko wapas force. `net_shoot` weapon host copy se
  match na kare to goli ignore.

## Pehle se sync (v4.1 code-verified)
- Look/weapon/attachments/respawn/death/reconnect match ke andar
  (`net_player_profile`, `net_player_weapon`, `net_player_state`,
  `net_kill`, token restore).

## Honest gaps
1. Lobby mein sirf 2 dost slots dikhte hain (3rd+ roster mein hai,
   preview nahi) — room chip par count nazar aata hai.
2. Idle-alive behaviours (look/wave/sneeze/shift) dost preview par
   local procedural hain, dost ki asal harkat network par nahi aati
   (emote sync match ke andar alag se hai, lobby emote sync nahi).
3. Loadout validate switch/shoot par hai; guest ki position/health
   authority pehle jaisi hai (health host, position owner) — speed/
   teleport anti-cheat nahi.
4. Drop uthane par ammo full mag milta hai (victim ki bachi ammo
   sync nahi hoti).
5. Host migration nahi (ENet host-authoritative; host gaya to room
   gaya, reconnect sirf host wapas aaye to).
