-- oink.industries
-- lua source: addons/sam_packs_vip_silver_ready/lua/autorun/sv_sam_packs.lua
if CLIENT then return end

AddCSLuaFile("autorun/sh_sam_packs_config.lua")
include("autorun/sh_sam_packs_config.lua")

SAM_PACKS = SAM_PACKS or {}

--==================================================================
--  GRADE SAM -> PACK
--==================================================================

local function GetSAMRank(ply)
    if not IsValid(ply) then return "" end
    if ply.GetUserGroup then
        local group = string.lower(tostring(ply:GetUserGroup() or ""))
        if group ~= "" then return group end
    end
    if ply.sam_getrank then
        local rank = ply:sam_getrank()
        if istable(rank) and rank.name then return string.lower(tostring(rank.name)) end
        if isstring(rank) then return string.lower(rank) end
    end
    return ""
end

function SAM_PACKS.GetPlayerPack(ply)
    if not IsValid(ply) then return nil, nil end
    local rank = GetSAMRank(ply)
    for packId, cfg in pairs(SAM_PACKS.Packs or {}) do
        if rank == string.lower(tostring(cfg.RankName or "")) then return packId, cfg end
    end
    return nil, nil
end

function SAM_PACKS.HasPack(ply, packId)
    local current = SAM_PACKS.GetPlayerPack(ply)
    return current == packId
end

function SAM_PACKS.IsVIP(ply) return SAM_PACKS.HasPack(ply, "vip") end
function SAM_PACKS.IsSilver(ply) return SAM_PACKS.HasPack(ply, "silver") end

--==================================================================
--  BOOST D'XP PASSIF  (darkrp_leveling_system_fixed)
--
--  On enveloppe Player:addXP pour multiplier tout gain d'XP selon le
--  grade (SAM_PACKS.XPBoost). Le multiplicateur est relu EN DIRECT a
--  chaque gain : le boost s'active/se coupe instantanement avec le grade,
--  sans etat a stocker.
--
--  - carryOver = true => report d'XP d'un level-up interne au systeme,
--    deja boostee au 1er passage : on ne re-multiplie pas.
--  - VXScaleXP (deja lu par addXP) reste libre et n'est pas utilise ici.
--  - Enveloppe posee UNE seule fois (garde __SAM_XPBoost_Wrapped), et
--    seulement apres que le leveling ait defini addXP.
--==================================================================

local function InstallXPBoost()
    local meta = FindMetaTable("Player")
    if not meta or not isfunction(meta.addXP) then return false end
    if meta.__SAM_XPBoost_Wrapped then return true end

    local original = meta.addXP
    function meta:addXP(amount, notify, carryOver)
        if not carryOver then
            local grade = string.lower(tostring(self:GetUserGroup() or ""))
            local mult = SAM_PACKS.XPBoost and SAM_PACKS.XPBoost[grade]
            local n = tonumber(amount)
            if mult and mult > 0 and n then
                amount = n * mult
            end
        end
        return original(self, amount, notify, carryOver)
    end
    meta.AddXP = meta.addXP -- realigner l'alias defini par le leveling
    meta.__SAM_XPBoost_Wrapped = true
    print("[SAM Packs] Boost d'XP premium installe (enveloppe Player:addXP).")
    return true
end

-- Le leveling definit addXP via un module DarkRP : on attend qu'il soit charge.
-- InitPostEntity suffit en pratique ; petit retry par securite sur l'ordre de load.
hook.Add("InitPostEntity", "SAM_PACKS_InstallXPBoost", function()
    if InstallXPBoost() then return end
    local tries = 0
    timer.Create("SAM_PACKS_XPBoostRetry", 3, 10, function()
        tries = tries + 1
        if InstallXPBoost() or tries >= 10 then timer.Remove("SAM_PACKS_XPBoostRetry") end
    end)
end)

--==================================================================
--  SALAIRE x1.5
--==================================================================

hook.Add("playerGetSalary", "SAM_PACKS_SalaryX15", function(ply, amount)
    local packId, cfg = SAM_PACKS.GetPlayerPack(ply)
    if not cfg then return end
    return math.floor((tonumber(amount or 0) or 0) * (SAM_PACKS.SalaryMultiplier or 1.5))
end)

function SAM_PACKS.ApplyMoneyBonus(ply, amount)
    amount = tonumber(amount or 0) or 0
    if SAM_PACKS.GetPlayerPack(ply) then return math.floor(amount * (SAM_PACKS.SalaryMultiplier or 1.5)) end
    return amount
end

--==================================================================
--  LIMITE DE PROPS
--
--  DÉPLACÉE vers l'addon `limule_propslimit` (source unique, réglable dans
--  limule_menu). L'ancien hook PlayerCheckLimit ci-dessous était de toute façon
--  du code mort : SAM enregistre son propre hook en priorité (sam.hook_first),
--  renvoie toujours une valeur non-nil, et court-circuitait celui-ci.
--  On le laisse retiré pour éviter tout doublon / confusion.
--==================================================================

--==================================================================
--  WHITELIST VIP  ->  GmodAdminSuite Job Whitelist (GAS / bWhitelist)
--
--  GAS expose une vraie API :
--    GAS.JobWhitelist:EnableWhitelist(job_index)
--    GAS.JobWhitelist:AddToWhitelist(job_index, list_type, value)
--
--  On whiteliste par USERGROUP : un seul enregistrement par job,
--  valable pour TOUS les joueurs du grade (ex: "prenium_gold").
--  GAS ne respecte la whitelist d'un job que si elle est ACTIVEE,
--  donc on active la whitelist du job avant d'ajouter le usergroup.
--==================================================================

-- Resout un nom de job OU un TEAM_VARIABLE vers son job_index (team).
local function ResolveJobIndex(jobRef)
    jobRef = string.Trim(tostring(jobRef or ""))
    if jobRef == "" then return nil end

    -- 1) Si c'est une variable TEAM_ globale (ex: "TEAM_US_BAR")
    if _G[jobRef] ~= nil and tonumber(_G[jobRef]) ~= nil then
        local idx = tonumber(_G[jobRef])
        if RPExtraTeams and RPExtraTeams[idx] then return idx end
    end

    -- 2) Si c'est directement un nombre
    local asNum = tonumber(jobRef)
    if asNum and RPExtraTeams and RPExtraTeams[asNum] then return asNum end

    -- 3) Sinon, recherche par nom de job (insensible casse/espaces)
    if RPExtraTeams then
        local target = string.lower(jobRef)
        for teamId, job in pairs(RPExtraTeams) do
            if string.lower(string.Trim(tostring(job.name or ""))) == target then
                return teamId
            end
        end
    end
    return nil
end

-- Renvoie true si GAS est charge et pret.
local function GASReady()
    return GAS ~= nil and GAS.JobWhitelist ~= nil
        and GAS.JobWhitelist.AddToWhitelist ~= nil
        and GAS.JobWhitelist.LIST_TYPE_USERGROUP ~= nil
end

-- Applique les whitelists d'une liste de jobs pour un usergroup donne.
function SAM_PACKS.ApplyUsergroupWhitelists(usergroup, jobs)
    if not GASReady() then
        print("[SAM Packs] GmodAdminSuite Job Whitelist non detecte, whitelists VIP non appliquees (reessai plus tard).")
        return false
    end
    if not istable(jobs) or #jobs == 0 then return true end

    usergroup = string.lower(tostring(usergroup or ""))
    if usergroup == "" then return false end

    local applied, missing = 0, {}
    for _, jobRef in ipairs(jobs) do
        local job_index = ResolveJobIndex(jobRef)
        if job_index then
            -- Active la whitelist du job si elle ne l'est pas deja
            if not GAS.JobWhitelist:IsWhitelistEnabled(job_index) then
                GAS.JobWhitelist:EnableWhitelist(job_index)
            end
            -- Ajoute le usergroup a la whitelist (idempotent : REPLACE INTO)
            GAS.JobWhitelist:AddToWhitelist(job_index, GAS.JobWhitelist.LIST_TYPE_USERGROUP, usergroup)
            applied = applied + 1
        else
            table.insert(missing, tostring(jobRef))
        end
    end

    print(string.format("[SAM Packs] Whitelists usergroup '%s' appliquees : %d job(s).", usergroup, applied))
    if #missing > 0 then
        print("[SAM Packs] Jobs introuvables (verifie les noms/TEAM_ dans la config) : " .. table.concat(missing, ", "))
    end
    return true
end

-- Applique les packs qui ont WhitelistJobs, puis les grades whitelist-only.
function SAM_PACKS.ApplyAllUsergroupWhitelists()
    if not GASReady() then return false end
    for _, cfg in pairs(SAM_PACKS.Packs or {}) do
        SAM_PACKS.ApplyUsergroupWhitelists(cfg.RankName, cfg.WhitelistJobs)
    end
    for usergroup, jobs in pairs(SAM_PACKS.ExtraWhitelists or {}) do
        SAM_PACKS.ApplyUsergroupWhitelists(usergroup, jobs)
    end
    return true
end

-- Tente d'appliquer des que GAS + DarkRP sont prets.
-- bWhitelist:Init est lance a la fin du chargement du module GAS.
hook.Add("bWhitelist:Init", "SAM_PACKS_ApplyWhitelists_OnInit", function()
    timer.Simple(1, function() SAM_PACKS.ApplyAllUsergroupWhitelists() end)
end)

-- Filet de securite : retente quelques fois apres le demarrage du serveur,
-- au cas ou l'ordre de chargement des addons varie.
hook.Add("InitPostEntity", "SAM_PACKS_ApplyWhitelists_PostEntity", function()
    local tries = 0
    timer.Create("SAM_PACKS_WhitelistRetry", 5, 12, function()
        tries = tries + 1
        if GASReady() then
            SAM_PACKS.ApplyAllUsergroupWhitelists()
            timer.Remove("SAM_PACKS_WhitelistRetry")
        elseif tries >= 12 then
            print("[SAM Packs] Abandon : GmodAdminSuite Job Whitelist toujours non detecte apres 60s.")
            timer.Remove("SAM_PACKS_WhitelistRetry")
        end
    end)
end)

-- Commande admin pour re-appliquer a la main si besoin (ex: apres avoir ajoute un job).
concommand.Add("sam_packs_reapply_whitelists", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    local ok = SAM_PACKS.ApplyAllUsergroupWhitelists()
    local msg = ok and "[SAM Packs] Whitelists re-appliquees." or "[SAM Packs] Echec : GAS non detecte."
    if IsValid(ply) then ply:ChatPrint(msg) else print(msg) end
end)

--==================================================================
--  COMMANDES CHAT (!vip, !essential, !silver : affichage des avantages)
--==================================================================

hook.Add("PlayerSay", "SAM_PACKS_Commands", function(ply, text)
    local msg = string.lower(string.Trim(text or ""))
    for _, cfg in pairs(SAM_PACKS.Packs or {}) do
        if cfg.InfoCommands and cfg.InfoCommands[msg] then
            ply:ChatPrint("===== AVANTAGES " .. cfg.DisplayName .. " =====")
            for _, line in ipairs(cfg.Advantages or {}) do ply:ChatPrint("- " .. line) end
            return ""
        end
    end
end)

