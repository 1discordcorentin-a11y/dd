-- oink.industries
-- lua source: addons/sunseteasy_event/lua/sam/modules/sunset_event.lua
if SAM_LOADED then return end

-- Les commandes SAM de l'accès event (sunseteasy_event, 16/12/2026). SAM charge tout seul ce dossier.
-- Permission « event » : superadmin par défaut, à donner à un autre grade dans le menu SAM (Ranks > Permissions).

local sam, command = sam, sam.command

local function nomDe(ply)
  return sam.isconsole(ply) and "console" or (ply:Nick() .. " " .. ply:SteamID64())
end

command.new("event")
  :SetCategory("Event")
  :SetPermission("event", "superadmin")
  :AddArg("player", { single_target = true })
  :AddArg("length", { optional = true, default = 1440, min = 0, hint = "durée (12h, 3d, 1w, 0 = sans fin)" })
  :Help("Donne l'accès event : AdvDupe2 et 300 props. Le joueur garde son grade et son VIP.")
  :OnExecute(function(ply, cibles, duree)
    local cible = cibles[1]
    local ok, texte, ecrit = SunsetEvent.Donner(cible, duree, nomDe(ply))
    if not ok then return ply:sam_send_message("Accès event refusé : {S Red}.", { S = texte }) end
    ply:sam_send_message("{S Blue} a l'accès event {S_2 Green}.", { S = cible:Nick(), S_2 = texte })
    if not ecrit then
      ply:sam_send_message("{S Red}", { S = "Attention : pas enregistré sur le disque, l'accès sera perdu au redémarrage." })
    end
  end)
:End()

command.new("unevent")
  :SetCategory("Event")
  :SetPermission("event", "superadmin")
  :AddArg("player", { single_target = true })
  :Help("Retire l'accès event. Les props déjà posés restent.")
  :OnExecute(function(ply, cibles)
    local cible = cibles[1]
    local ok = SunsetEvent.Retirer(cible:SteamID64(), nomDe(ply))
    ply:sam_send_message(ok and "{S Blue} n'a plus l'accès event." or "{S Blue} n'avait pas l'accès event.", { S = cible:Nick() })
  end)
:End()

command.new("uneventid")
  :SetCategory("Event")
  :SetPermission("event", "superadmin")
  :AddArg("steamid", { allow_higher_target = true })
  :Help("Retire l'accès event à un joueur déconnecté, avec son SteamID.")
  :OnExecute(function(ply, steamid)
    local ok, nom = SunsetEvent.Retirer(util.SteamIDTo64(steamid), nomDe(ply))
    ply:sam_send_message(ok and "{S Blue} n'a plus l'accès event." or "{S Blue} n'avait pas l'accès event.", { S = nom or steamid })
  end)
:End()

command.new("eventliste")
  :SetCategory("Event")
  :SetPermission("event", "superadmin")
  :Help("Qui a l'accès event, et pour combien de temps.")
  :OnExecute(function(ply)
    local n = 0
    for id64, a in pairs(SunsetEvent.Acces) do
      local reste = SunsetEvent.Reste(id64)
      if reste then
        n = n + 1
        ply:sam_send_message("{S Blue} ({S_2}) : {S_3 Green}", { S = a.nom, S_2 = util.SteamIDFrom64(id64), S_3 = reste })
      end
    end
    if n == 0 then ply:sam_send_message("Personne n'a l'accès event.") end
  end)
:End()

