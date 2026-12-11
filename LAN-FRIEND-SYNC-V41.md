# LAN Friend Sync — v4.1 verify/document (Omer: dost lobby saath khara,
# exact kapray/weapon/helmet meri screen, mera us ki screen, respawn sahi)

## Jo pehle se sync hai (code-verified)
- Look items: character (1-5) + shirt/pants/boots/gloves/mask/cap +
  helmet + backpack + beard + outfit — `CharacterLook.equipped_items()`
  -> host sanitize (`sanitize_look_items`, catalog-validated) ->
  `net_player_profile` -> har client `Player.set_net_look()` se wahi
  geometry/colour apply karta hai. Kapray/helmet/bag exact.
- Weapon: `net_player_weapon` (host broadcast, change par) + attachments
  per-gun `net_attach` (scope/grip/mag/muzzle/stock/laser meshes match).
- Respawn/death: `net_player_state` (hp/alive/pos) + `net_kill`;
  respawn par `on_respawn()` dono taraf, spawn protection host time.
- Reconnect: token + roster re-send + profile restore (net.gd/match.gd).

## Gaps (staged, honest)
1. LOBBY mein dost saath khara NAHI dikhta abhi — look sync match ke
   andar hai; offline-room/lobby screen par friend preview slot nahi.
   Next: lobby backdrop mein doosra preview node, host roster se look
   payload le kar `CharacterLook.apply` — data path tayyar hai, sirf
   lobby UI + roster broadcast lobby phase mein chahiye.
2. Enemy-weapon drop (v4.1) LAN client par sync nahi — host/authority
   par chalta hai; client ko drop node/pickup grant RPC chahiye.
3. Loadout (4+pistol/melee) LAN mein host-validate nahi hota — client
   apna selected bhejta hai weapon sync se; cheating rokna ho to host
   par loadout payload + switch validation lagana hoga.
4. Idle-alive behaviours (look/wave/sneeze/shift) sirf local lobby
   preview hain, network par nahi jate (emote sync alag se hai).
