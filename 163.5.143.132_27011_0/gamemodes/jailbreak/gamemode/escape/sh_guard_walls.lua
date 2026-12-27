-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/escape/sh_guard_walls.lua
-- Map jb_busted : murs invisibles qui n'arretent QUE les gardiens. Remplace l'ancien gamemode/escape/sh_guard_walls.lua (meme nom, meme place).
-- PARTAGE : a charger cote serveur ET cote client. Redemarrer le serveur apres l'installation.
-- Il allume les 4 murs de la map : mur_gardien_porte, mur_gardien_bus, mur_gardien_nord, mur_gardien_ouest.
-- Ces murs sont en matiere "playerclip" : les balles, la visee, les outils, les objets et le bus passent toujours.
-- NE PAS allumer ces murs (Fire "Enable") sans ce fichier : ils bloqueraient tout le monde.
if not string.StartWith(game.GetMap(), "jb_busted") then return end

local PREFIXE = "mur_gardien_"

-- Le joueur est-il arrete par les murs ? (jb_wall_free = gardien autorise a sortir, regle plus bas)
local function Arrete(ply)
    return ply:Team() == TEAM_GUARD and not ply:GetNW2Bool("jb_wall_free")
end

hook.Add("ShouldCollide", "Busted_GuardWalls", function(a, b)
    if a:IsPlayer() then a, b = b, a end                  -- a = le mur, b = le joueur
    if not b:IsPlayer() or not a.BustedMur then return end
    return Arrete(b)
end)

-- Quand un joueur change d'equipe ou recoit le droit de sortir, le moteur doit relire la regle
local function Relire(ply)
    local etat = Arrete(ply)
    if ply.BustedMurEtat ~= etat then ply.BustedMurEtat = etat ply:CollisionRulesChanged() end
end

if SERVER then
    local function Activer()
        local n = 0
        for _, mur in ipairs(ents.FindByName(PREFIXE .. "*")) do
            mur.BustedMur = true
            mur:SetNWBool("BustedMur", true)
            mur:SetCustomCollisionCheck(true)
            mur:Fire("Enable")
            n = n + 1
        end
        print("[Jailbreak] jb_busted: " .. n .. " murs de gardiens actifs")
    end
    hook.Add("InitPostEntity", "Busted_GuardWalls", Activer)
    hook.Add("PostCleanupMap", "Busted_GuardWalls", Activer)

    -- Gardiens autorises dehors (memes cas que dans sv_busted_map.lua)
    timer.Create("Busted_GuardWallsFree", 0.2, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            local libre = (ply.JBDuty or ply.JBSummon or ply.JBHeldBy) and true or false
            if ply:GetNW2Bool("jb_wall_free") ~= libre then ply:SetNW2Bool("jb_wall_free", libre) end
            Relire(ply)
        end
    end)
else
    timer.Create("Busted_GuardWallsFree", 0.2, 0, function()
        for _, mur in ipairs(ents.FindByClass("func_brush")) do
            if not mur.BustedMur and mur:GetNWBool("BustedMur") then
                mur.BustedMur = true
                mur:SetCustomCollisionCheck(true)
            end
        end
        if IsValid(LocalPlayer()) then Relire(LocalPlayer()) end
    end)
end

