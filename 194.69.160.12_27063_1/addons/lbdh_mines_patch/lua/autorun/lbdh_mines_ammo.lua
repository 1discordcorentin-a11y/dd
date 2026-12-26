-- oink.industries
-- lua source: addons/lbdh_mines_patch/lua/autorun/lbdh_mines_ammo.lua
--[[----------------------------------------------------------------------------
    lbdh_mines_patch — mines Winnie : filet de sécurité sur les types de munitions

    Pourquoi
      Le workshop "Winnie's Mines" (2329203078) enregistre ses 16 types de
      munitions dans lua/autorun/mine_ammo.lua, MAIS à l'intérieur d'un hook
      "Initialize" :

          hook.Add("Initialize", "Create_mine_ammo", function()
              game.AddAmmoType({name = "ammo_s_mine"}) ... end)

      Or hook.Call parcourt les hooks dans un ordre arbitraire (pairs) et
      s'ARRÊTE au premier hook qui erreur ou qui renvoie une valeur non-nil.
      Si un autre addon casse la chaîne "Initialize" avant celui de Winnie, les
      types de munitions ne sont jamais créés. Conséquences côté mines :
        - GetPrimaryAmmoType() == -1  -> Ammo1() == 0
        - ply:Give("weapon-s-mine") donne bien l'arme mais 0 munition
        - au premier clic, le SWEP fait `if self:Ammo1() <= 0 then StripWeapon()`
          => la mine disparaît des mains sans rien poser
        - aucune caisse ne peut ravitailler (GiveAmmo sur un type -1 = no-op)
      Bref : "les mines sont complètement buggées".

    Ce que fait ce fichier
      Il enregistre les MÊMES noms de munitions, au scope fichier (donc avant
      Initialize, et sans dépendre d'aucune chaîne de hooks). game.AddAmmoType
      dédoublonne par nom : si Winnie les enregistre aussi, la table finale est
      identique et les IDs ne bougent pas. Aucun risque de désync client/serveur
      tant que ce fichier tourne dans les deux realms (AddCSLuaFile ci-dessous).

    Diagnostic : `lbdh_mines_diag [pseudo]` en console serveur / RCON.
------------------------------------------------------------------------------]]

if SERVER then AddCSLuaFile() end

-- Liste identique à celle de Winnie's Mines (lua/autorun/mine_ammo.lua).
local MINE_AMMO = {
    "ammo_s_mine",
    "ammo_haft_mine",
    "ammo_m1a1_mine",
    "ammo_m2a1_mine",
    "ammo_mk2_mine",
    "ammo_mk5_mine",
    "ammo_mle35_mine",
    "ammo_mle39_mine",
    "ammo_tel42_mine",
    "ammo_tnt_mine",
    "ammo_tl35_mine",
    "ammo_christmas_mine",
    "ammo_no74_mine",
    "ammo_s44_mine",
    "ammo_tel35_mine",
    "ammo_tel43_mine",
}

for _, name in ipairs(MINE_AMMO) do
    game.AddAmmoType({ name = name })
end

-- Classes d'armes correspondantes (pour le diagnostic).
local MINE_WEAPONS = {
    "weapon-s-mine",
    "weapon-tel35-mine",
    "weapon-tel42-mine",
    "weapon-tel43-mine",
    "weapon-haft-mine",
    "weapon-m1a1-mine",
    "weapon-m2a1-mine",
    "weapon-mk2-mine",
    "weapon-mk5-mine",
    "weapon-mle1935-mine",
    "weapon-mle1939-mine",
    "weapon-no74-mine",
    "weapon-s44-mine",
    "weapon-tl35-mine",
    "weapon-tnt-mine",
}

if not SERVER then return end

-- Trace au démarrage : si un ID vaut -1 ici, c'est que la table des munitions a
-- été construite sans ce type (donc problème en amont, pas dans cet addon).
hook.Add("InitPostEntity", "LBDH_Mines_AmmoCheck", function()
    local missing = {}
    for _, name in ipairs(MINE_AMMO) do
        if game.GetAmmoID(name) == -1 then missing[#missing + 1] = name end
    end

    if #missing == 0 then
        MsgN("[LBDH-MINES] OK : les " .. #MINE_AMMO .. " types de munitions de mines sont enregistrés.")
    else
        MsgN("[LBDH-MINES] ATTENTION : " .. #missing .. " type(s) manquant(s) -> " .. table.concat(missing, ", "))
    end
end)

local function findPlayer(arg)
    if not arg or arg == "" then return nil end
    arg = string.lower(arg)
    for _, p in ipairs(player.GetAll()) do
        if string.lower(p:Nick()) == arg
        or string.lower(p:SteamID() or "") == arg
        or string.lower(p:SteamID64() or "") == arg then
            return p
        end
    end
    for _, p in ipairs(player.GetAll()) do
        if string.find(string.lower(p:Nick()), arg, 1, true) then return p end
    end
end

concommand.Add("lbdh_mines_diag", function(ply, _, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end

    local function out(msg)
        if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, msg) else MsgN(msg) end
    end

    out("========== Mines Winnie : diagnostic ==========")
    for _, name in ipairs(MINE_AMMO) do
        local id = game.GetAmmoID(name)
        out(string.format("  %-22s id=%s%s", name, tostring(id), id == -1 and "   <-- NON ENREGISTRÉ" or ""))
    end

    -- L'arme est-elle bien enregistrée (addon workshop monté) ?
    out("  weapon-s-mine enregistrée : " .. tostring(weapons.Get("weapon-s-mine") ~= nil))
    out("  entité bouncing_mine_base : " .. tostring(scripted_ents.Get("bouncing_mine_base") ~= nil))
    out("  caisse ammo-case-mines    : " .. tostring(scripted_ents.Get("ammo-case-mines") ~= nil))

    local target = findPlayer(args[1]) or (IsValid(ply) and ply) or nil
    if not IsValid(target) then out("  (précise un pseudo pour le détail joueur)") return end

    out("---------- " .. target:Nick() .. " ----------")
    for _, class in ipairs(MINE_WEAPONS) do
        if target:HasWeapon(class) then
            local wep = target:GetWeapon(class)
            out(string.format("  %-22s réserve=%d (type=%d)",
                class, wep:Ammo1() or 0, wep:GetPrimaryAmmoType() or -1))
        end
    end
end)

