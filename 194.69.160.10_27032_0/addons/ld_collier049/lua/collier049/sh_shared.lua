-- oink.industries
-- lua source: addons/ld_collier049/lua/collier049/sh_shared.lua
-- Fonctions partagées serveur + client
-- Les erreurs des hooks passent par COL049.Wrap.
local hook = setmetatable({ Add = function(e, i, f) return _G.hook.Add(e, i, COL049.Wrap(i, f)) end }, { __index = _G.hook })
local cfg = COL049.Config

function COL049.Job(ply) return team.GetName(ply:Team()) end

-- Renvoie la catégorie DarkRP du joueur (Player), si elle existe.
function COL049.Category(ply)
    local t = RPExtraTeams and RPExtraTeams[ply:Team()]
    return t and t.category or nil
end

-- Un joueur correspond à une liste s'il y figure par son job OU par sa catégorie
local function InList(list, ply)
    if list[COL049.Job(ply)] then return true end
    local cat = COL049.Category(ply)
    return cat ~= nil and list[cat] == true
end
COL049.InList = InList

function COL049.IsStaff(ply)
    return IsValid(ply) and cfg.StaffGroups[ply:GetUserGroup()] == true
end

-- Vérifie si le joueur (Player) occupe un métier ciblé par le collier.
function COL049.IsSubject(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local config = COL049.Config
    if config.DebugMode and (ply:IsBot() or ply:GetNWBool("COL_TestSubject")) then return true end
    -- DarkRP peut créer le métier après le chargement de la configuration.
    local subjectTeam = _G[config.SubjectTeam]
    return subjectTeam ~= nil and ply:Team() == subjectTeam
end

function COL049.IsSecurity(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if cfg.DebugMode or COL049.IsStaff(ply) then return true end
    return InList(cfg.SecurityJobs, ply)
end

function COL049.GetsAlerts(ply)
    return COL049.IsSecurity(ply) or InList(cfg.AlertJobs, ply)
end

function COL049.IsCollared(ply) return IsValid(ply) and ply:GetNWBool("COL_Collared") end
function COL049.IsSedated(ply)
    if not IsValid(ply) then return false end
    local expires = ply:GetNWFloat("COL_Sedated")
    return expires > 0 and expires > CurTime()
end
function COL049.GetEscort(ply) local e = ply:GetNWEntity("COL_Escort"); return IsValid(e) and e or nil end

-- Capacités inhibées : plus d'attaque tant que le collier est verrouillé
hook.Add("StartCommand", "COL049.Block", function(ply, cmd)
    if cfg.BlockAttacks and COL049.IsCollared(ply) then
        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)
    end
end)

-- Sédation : le sujet est fortement ralenti
hook.Add("SetupMove", "COL049.Sedate", function(ply, mv)
    if COL049.IsSedated(ply) then
        mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * cfg.SedateSpeed)
        mv:SetMaxSpeed(mv:GetMaxSpeed() * cfg.SedateSpeed)
        if mv:KeyDown(IN_JUMP) then mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP))) end
    end
end)

