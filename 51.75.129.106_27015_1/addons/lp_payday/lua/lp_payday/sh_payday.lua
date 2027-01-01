-- oink.industries
-- lua source: addons/lp_payday/lua/lp_payday/sh_payday.lua
--[[-------------------------------------------------------------------------
    lp_payday : partagé — adapte PAYDAY Bank Robbery à Liberty Paris SANS modifier ses fichiers
    - réglages forcés (Config.PAYDAY), contenu des coffres, caches d'armes TFA ;
    - métiers : braqueurs = Citoyen / Citoyen VIP, gouvernement = GAMEMODE.CivilProtection, pas de banquier,
      pas de badge ; le PDR_InitJobsConfig d'origine (métiers DarkRP de base) est remplacé ;
    - textes en français (traduction fournie par l'addon, recopiée sur place dans la table utilisée) ;
    - PD_CheckAmountConditions enveloppé : police / délai de 2 h pour toute la banque, fenêtre de 15 min.
    État de la banque (Global2) : LPPD_Fin (fin de la fenêtre du braquage en cours), LPPD_Prochain (prochain possible).
---------------------------------------------------------------------------]]
local P = LPPD
local cfg = P.Config

-- placeholders pour le PDR_InitJobsConfig d'origine (métiers DarkRP de base absents chez nous) : sans eux, sa
-- table « { [TEAM_CHIEF] = true } » provoque une erreur Lua au démarrage. -1 = aucun joueur.
for _, n in ipairs({ "TEAM_GANG", "TEAM_MOB", "TEAM_CHIEF", "TEAM_MAYOR", "TEAM_PD_BANKER" }) do
    if _G[n] == nil then _G[n] = -1 end
end

function P.EnFenetre() return GetGlobal2Float("LPPD_Fin", 0) > CurTime() end
function P.Attente() return math.max(0, GetGlobal2Float("LPPD_Prochain", 0) - CurTime()) end

---------------------------------------------------------------- métiers
local function equipes()
    local crim, gouv = {}, {}
    if TEAM_CITOYEN then crim[TEAM_CITOYEN] = true end
    if TEAM_CITOYEN_VIP then crim[TEAM_CITOYEN_VIP] = true end
    for t in pairs((GAMEMODE and GAMEMODE.CivilProtection) or {}) do gouv[t] = true end
    if next(gouv) == nil and TEAM_POLICE then gouv[TEAM_POLICE] = true end
    local sacs = {}
    for t in pairs(crim) do sacs[t] = true end
    for t in pairs(gouv) do sacs[t] = true end
    return crim, gouv, sacs
end

function P.InitMetiers()
    if not PDRobberyConfig then return end
    local crim, gouv, sacs = equipes()
    PDRobberyConfig.BankerJobs = {}
    PDRobberyConfig.GovernmentJobs = gouv
    PDRobberyConfig.CriminalJobs = crim
    PDRobberyConfig.BagGrabWhiteListed = sacs
    PDRobberyConfig.KeycardHolders = {}            -- système de badges supprimé (décision du 28/10)
end

---------------------------------------------------------------- matériel retiré du F4 (vendeur d'armes)
function P.MasquerF4()
    for _, e in ipairs(DarkRPEntities or {}) do
        if cfg.MaterielF4[e.ent] then
            e.allowed = { -1 }
            e.customCheck = function() return false end
            e.CustomCheckFailMsg = "Vendu par le vendeur d'armes."
        end
    end
end

---------------------------------------------------------------- application des réglages
local function copier(t)
    local r = {}
    for i, v in ipairs(t) do
        local c = {}
        for k, x in pairs(v) do c[k] = istable(x) and table.Copy(x) or x end
        r[i] = c
    end
    return r
end

function P.Appliquer()
    local C = PDRobberyConfig
    if not C then return false end
    for k, v in pairs(cfg.PAYDAY) do C[k] = v end
    C.RequiredCPs = cfg.PoliceMin
    C.RequiredPlayers = cfg.JoueursMin
    C.CacheWeapons = table.Copy(cfg.ArmesCaches)
    C.SafeDrillCD = cfg.Delai                      -- un coffre vidé ne se recharge qu'au braquage suivant
    C.DepositboxRaidCD = cfg.Delai
    if SERVER then P.MajValeurs() end
    -- français : les fichiers de l'addon ont gardé une référence à la table de la langue choisie (« English ») ;
    -- on recopie le français DANS cette table (même méthode que pour la bijouterie)
    local L = C.Language
    local cible = L and L[C.LanguageToUse or "English"]
    local fr = L and L["French"]
    if cible and fr and cible ~= fr then for k, v in pairs(fr) do cible[k] = v end end
    C.AlarmLocationText = "Banque"
    -- métiers (remplace celui de l'addon, appelé aussi plus tard par IsCriminal / IsGovernment)
    _G.PDR_InitJobsConfig = P.InitMetiers
    P.InitMetiers()
    P.EnvelopperConditions()
    return true
end

-- 1.0.12 : nombre de coffres-forts de la banque. On prend le plus grand entre les emplacements enregistrés par
-- PAYDAY (data/pd_bankrobbery/safelocations/<carte>.txt, connus AVANT que les coffres existent : au démarrage ils
-- apparaissent un par un) et les coffres présents sur la carte.
function P.NbCoffres()
    local n = 0
    if SERVER then
        local c = file.Read("pd_bankrobbery/safelocations/" .. string.lower(game.GetMap()) .. ".txt", "DATA")
        local t = c and c ~= "" and util.JSONToTable(c) or nil
        if istable(t) then n = table.Count(t) end
    end
    return math.max(n, #ents.FindByClass("tbfy_pdr_safe"))
end

-- part d'un coffre-fort dans le butin total (arrondie à la dizaine supérieure) ; nil si ButinTotal = 0
function P.ButinParCoffre()
    local total = math.floor(tonumber(cfg.ButinTotal) or 0)
    if total <= 0 then return nil end
    local n = math.max(1, P.NbCoffres())
    return math.ceil(total / n / 10) * 10, n, total
end

-- valeurs des coffres (serveur ; recalculées toutes les 5 min et avant chaque replacement des coffres)
-- coffres-forts : part fixe du butin total (1.0.12) ; coffres de dépôt : valeurs de base × indice économique
function P.MajValeurs()
    local C = PDRobberyConfig
    if not C then return end
    local I = LPArm and LPArm.Indice
    local k = (I and tonumber(I.eco)) or 1
    local function echelle(l)
        local r = copier(l)
        for _, v in ipairs(r) do v.Value = { math.floor(v.Value[1] * k / 10) * 10, math.floor(v.Value[2] * k / 10) * 10 } end
        return r
    end
    local part, n, total = P.ButinParCoffre()
    if part and cfg.Coffres[1] then
        -- un seul contenu possible, à valeur fixe et à 100 % : le total ne dépend ni du tirage de PAYDAY ni de l'indice
        local b = copier({ cfg.Coffres[1] })
        b[1].Value = { part, part }
        b[1].SpawnChance = 100
        C.SafeContents = b
        if P.Log and (P.PartAppliquee ~= part or P.CoffresComptes ~= n) then
            P.Log("info", "butin de la banque : %d € pour %d coffre(s)-fort(s), soit %d € par coffre", total, n, part)
        end
    else
        part, n = nil, nil
        C.SafeContents = echelle(cfg.Coffres)
    end
    P.PartAppliquee, P.CoffresComptes = part, n
    C.DepositboxContents = echelle(cfg.CoffresDepot)
    P.IndiceApplique = k
end

---------------------------------------------------------------- conditions : police, délai de 2 h, fenêtre
-- entity : "safe" | "depositbox" | "weaponcache" | "other" (porte). Tout sauf les caches d'armes = la banque.
function P.EnvelopperConditions()
    if P.CondOrig or not PD_CheckAmountConditions then return end
    P.CondOrig = PD_CheckAmountConditions
    _G.PD_CheckAmountConditions = function(ply, entity)
        if entity == "weaponcache" then      -- caches : ni fenêtre ni délai de la banque ; mode test = sans policiers (1.0.5)
            if P.ModeTest then return true end
            return P.CondOrig(ply, entity)
        end
        if not P.EnFenetre() then
            local att = P.Attente()
            if att > 0 and not P.ModeTest then
                if SERVER then P.Notifier(ply, 1, "La banque a été braquée récemment : sécurité renforcée (encore " .. math.ceil(att / 60) .. " min).", 5) end
                return false
            end
        end
        if P.ModeTest then
            if SERVER then P.Demarrer(ply, entity) end
            return true
        end
        local ok = P.CondOrig(ply, entity)
        if ok and SERVER then P.Demarrer(ply, entity) end
        return ok
    end
end

-- application : le plus tôt possible (Initialize), puis après le chargement des métiers DarkRP (l'addon attend 3 s)
local function appliquerPlusTard()
    P.Appliquer()
    timer.Simple(4, function()
        P.Appliquer()
        P.MasquerF4()
    end)
end
hook.Add("Initialize", "LPPD.Appliquer", function() timer.Simple(0, P.Appliquer) end)
hook.Add("loadCustomDarkRPItems", "LPPD.Appliquer", appliquerPlusTard)
hook.Add("InitPostEntity", "LPPD.Appliquer", function() timer.Simple(1, appliquerPlusTard) end)

