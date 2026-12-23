-- oink.industries
-- lua source: addons/sunseteasy_event/lua/sunseteasy_event/sh_event.lua
--[[
  sunseteasy_event : l'accès « event » (16/12/2026), pour ceux qui construisent les events du serveur.

  Ce n'est PAS un grade SAM : comme le VIP, il s'ajoute au grade (joueur, modo, VIP…) et n'en retire rien.
  Il donne ce qui est réglé juste en dessous : l'AdvDupe2 et 300 props.

  LE DONNER (dans le chat, ou menu SAM > Commands > Event ; permission SAM « event », superadmin par défaut) :
    !event <joueur> [durée]      durée : 12h, 3d, 1w ; 0 = sans fin ; rien = Config.dureeDefaut
    !unevent <joueur>            le retirer
    !uneventid <steamid>         le retirer à un joueur déconnecté
    !eventliste                  qui l'a, et pour combien de temps
  Les commandes sont dans lua/sam/modules/sunset_event.lua, l'enregistrement dans sv_event.lua.

  COMMENT ÇA MARCHE. sunseteasy_vip enveloppe déjà les deux fonctions de SAM (HasPermission et GetLimit) : il demande
  ici en plus (PermissionSAM et LimiteSAM de sh_vip.lua). Ne pas les envelopper une 2e fois : les deux addons se
  remettraient l'un sur l'autre sans fin. Sans sunseteasy_vip, l'accès event ne donne donc rien.
]]

SunsetEvent = SunsetEvent or {}

SunsetEvent.Config = {
  permissions = { advdupe2 = true },   -- permissions SAM données (le nom d'un tool = sa permission)
  limites = { props = 300 },           -- limites SAM ; la plus grande gagne (un superadmin reste sans limite)
  dureeDefaut = 1440,                  -- minutes, quand !event est tapé sans durée (1440 = 1 jour ; 0 = sans fin)
}

--- Le joueur a-t-il l'accès event ?
function SunsetEvent.Est(ply)
  return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool("SunsetEvent", false)
end

function SunsetEvent.Permission(ply, perm)
  return SunsetEvent.Config.permissions[perm] == true and SunsetEvent.Est(ply)
end

--- Sa limite event pour ce genre (« props »…), ou nil
function SunsetEvent.Limite(ply, genre)
  local n = SunsetEvent.Config.limites[genre]
  return n and SunsetEvent.Est(ply) and n or nil
end

