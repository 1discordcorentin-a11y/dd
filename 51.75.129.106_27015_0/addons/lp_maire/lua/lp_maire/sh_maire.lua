-- oink.industries
-- lua source: addons/lp_maire/lua/lp_maire/sh_maire.lua
--[[-------------------------------------------------------------------------
    lp_maire : partagé — réglages appliqués aux addons Slawer (serveur ET client : l'interface de l'ordinateur
    lit la même configuration que le serveur : améliorations, impôt maximum, partis…)
    Les addons Slawer se chargent APRÈS nous (ordre alphabétique) et remplacent leur table de configuration :
    on applique donc au démarrage du jeu (Initialize) puis par sécurité 1 s et 5 s plus tard.
---------------------------------------------------------------------------]]
local P = LPMaire
local cfg = P.Config

function P.EstMaire(ply) return IsValid(ply) and ply.isMayor ~= nil and ply:isMayor() == true end
function P.EnDictature() return GetGlobal2Bool("LPM_Dictature", false) end
function P.Dictateur() return GetGlobal2Entity("LPM_Dictateur", NULL) end

local function nomMetier(ply)
    local j = ply.getJobTable and ply:getJobTable()
    return j and j.name or team.GetName(ply:Team())
end

-- améliorations de la ville (même table des deux côtés)
function P.Ameliorations()
    local pompier = function(p) return IsValid(p) and cfg.Pompiers[nomMetier(p)] == true end
    return {
        [1] = {
            Name = "Primes des forces de l'ordre",
            Description = "Augmente le salaire des policiers, du RAID et du commissaire",
            DefaultLevel = 0,
            Condition = function(p) return IsValid(p) and p.isCP ~= nil and p:isCP() end,
            Levels = { [0] = {}, [1] = { Price = 20000, SalaryBonus = 10 }, [2] = { Price = 40000, SalaryBonus = 20 } },
        },
        [2] = {
            Name = "Budget des sapeurs-pompiers",
            Description = "Augmente le salaire des sapeurs-pompiers",
            DefaultLevel = 0,
            Condition = pompier,
            Levels = { [0] = {}, [1] = { Price = 20000, SalaryBonus = 10 }, [2] = { Price = 40000, SalaryBonus = 20 } },
        },
        [3] = {
            Name = "Capacité du trésor",
            Description = "Augmente la somme que la ville peut garder en caisse",
            DefaultLevel = 0,
            Levels = {
                [0] = {},
                [1] = { Price = 25000,  MaxFunds = 50000 },
                [2] = { Price = 50000,  MaxFunds = 100000 },
                [3] = { Price = 100000, MaxFunds = 150000 },
            },
            OnUpgrade = function(id, niveau)
                local n = Slawer.Mayor.CFG.Upgrades[id].Levels[niveau]
                if n and n.MaxFunds then Slawer.Mayor:SetMaxFunds(n.MaxFunds) end
            end,
        },
    }
end

-- textes français corrigés / adaptés (copiés dans les tables de langue des addons)
local TEXTES_MAIRIE = {
    Taxs = "Impôts", TaxsRecentlyUpdated = "Les impôts ont déjà été changés récemment ! (%i s)",
    TaxSuccessfullyUpdated = "Impôts mis à jour.", SalaryReceived = "Salaire reçu : %s (impôt de %i %%)",
    NotEnoughFunds = "Il n'y a pas les fonds nécessaires !", Policemen = "Police", Licenses = "Port d'arme",
    CityManagement = "Mairie de Paris", AverageTax = "IMPÔT MOYEN", Unlock = "Déverrouiller",
    GovernmentAgents = "FORCES DE L'ORDRE", MayorMessage = "Message de la mairie", News = "Annonce",
}
local TEXTES_ELECTIONS = {
    elections = "Élections municipales", register = "S'inscrire",
    x_elected = "%s a été élu maire",
    time_to_register = "Élections municipales : les candidats peuvent s'inscrire",
    time_to_vote = "Élections municipales : votez pour le prochain maire",
    there_is_already_mayor = "Il y a déjà un maire : pas d'élection pour le moment",
    no_mayor_job = "Aucun métier de maire trouvé (configuration du serveur)",
    no_candidate_elected = "Aucun candidat : la mairie reste vacante",
}

function P.Appliquer()
    local M = Slawer and Slawer.Mayor
    if M and M.CFG and M.CFG.Upgrades then
        local C = M.CFG
        C.Language = "fr"
        C.DisabledModules = C.DisabledModules or {}
        C.DisabledModules.licenses = true           -- pas de permis d'arme sur le serveur (GM.Config.license = false)
        C.AllResetWhenNoMayor = false               -- géré par lp_maire (fin de mandat)
        C.DefaultFunds, C.DefaultMaxFunds = cfg.TresorDepart, cfg.TresorMaxDepart
        C.CanMayorWithdrawFromSafe = true           -- plafond et dictature : lp_maire
        C.MinMaxBonus = { cfg.Primes[1], cfg.Primes[2] }
        C.BonusDelay = cfg.PrimeDelai
        C.MaxTax = cfg.ImpotMax
        C.MayorCanKickCP = cfg.RenvoiPolice
        C.MinCopsToLockpick = cfg.Braquage.PoliceMin
        C.LockpickWhitelist = table.Copy(cfg.Braquage.Metiers)
        C.LockpickTime = cfg.Braquage.Duree
        C.TaxesBlacklist = table.Copy(cfg.SansImpot)
        if not P.AmeliorationsAppliquees or C.Upgrades ~= P.AmeliorationsAppliquees then
            C.Upgrades = P.Ameliorations()
            P.AmeliorationsAppliquees = C.Upgrades
        end
        local L = M.Lang and M.Lang.fr
        if L then for k, v in pairs(TEXTES_MAIRIE) do L[k] = v end end
    end
    local El = Slawer and Slawer.Elections
    if El and El.CFG then
        local E = cfg.Elections
        El.CFG.Language = "fr"
        El.CFG.PoliticalGroups = E.Partis
        El.MinCandidatesToBegin = 1
        El.RegistrationDuration = E.Inscriptions
        El.VotingDuration = E.Vote
        El.MaxCandidates = E.MaxCandidats
        El.PriceToRegister = E.Prix
        El.VoteFromAnywhere = true
        El.RegisterFromAnywhere = false            -- 1.0.3 : candidature au PNJ de la mairie uniquement (vote : partout)
        El.Blacklist = table.Copy(E.Interdits)
        El.HUDTexts = {}                            -- bandeau d'origine remplacé par celui de lp_maire (client)
        local L = El.Lang and El.Lang.fr
        if L then for k, v in pairs(TEXTES_ELECTIONS) do L[k] = v end end
    end
    if CLIENT and P.AppliquerClient then P.AppliquerClient() end
end

---------------------------------------------------------------- 1.0.2 : réglages posés AVANT le chargement de Slawer Mayor
-- Le menu de l'ordinateur fixe ses onglets et leurs noms au chargement de l'addon (langue anglaise par défaut,
-- modules actifs) : les régler après coup ne suffisait pas (onglets « Funds », « Policemen »… visibles).
-- Comme lp_maire se charge avant lui, on prépare Slawer.Mayor pour intercepter sa configuration et sa langue
-- au moment où il les crée :
--   - langue française et textes corrigés dès le chargement ;
--   - modules coupés (décision du 28/10) : licences, policiers, mandats → ni chargés ni dans le menu ;
--   - onglet « Recherchés » retiré du menu seulement : le module reste actif car les télévisions de la mairie
--     affichent les avis de recherche et les annonces du maire (le serveur retire les télés si le module est coupé).
P.ModulesCoupes = { licenses = true, policemen = true, warrants = true }
local function ongletRecherches()
    -- lu par le fichier du menu ? (quelques niveaux d'appel : sans dépendre des appels terminaux de LuaJIT)
    if not (debug and debug.getinfo) then return false end
    for niveau = 2, 5 do
        local i = debug.getinfo(niveau, "S")
        if not i then break end
        local src = string.gsub(tostring(i.short_src or ""), "\\", "/")
        if string.find(src, "vgui/menu.lua", 1, true) then return true end
    end
    return false
end
function P.PreRegler(C)
    if not istable(C) then return end
    C.Language = "fr"
    local brut = {}
    for k, v in pairs(C.DisabledModules or {}) do if k ~= "wanted" then brut[k] = v end end
    for k in pairs(P.ModulesCoupes) do brut[k] = true end
    C.DisabledModules = setmetatable(brut, {
        __index = function(_, k)
            if k ~= "wanted" then return nil end
            local cache = ongletRecherches()
            return cache
        end,
        __newindex = function(t, k, v) if k ~= "wanted" then rawset(t, k, v) end end,
    })
end
Slawer = Slawer or {}
if not Slawer.Mayor then
    local ombre = {}
    Slawer.Mayor = setmetatable({}, {
        __index = function(_, k) return ombre[k] end,
        __newindex = function(t, k, v)
            if k == "CFG" then
                P.PreRegler(v)
                ombre.CFG = v
            elseif k == "Lang" and istable(v) and not getmetatable(v) then
                setmetatable(v, { __newindex = function(l, langue, textes)
                    if langue == "fr" and istable(textes) then for c, t in pairs(TEXTES_MAIRIE) do textes[c] = t end end
                    rawset(l, langue, textes)
                end })
                ombre.Lang = v
            else
                rawset(t, k, v)
            end
        end,
    })
end

hook.Add("Initialize", "LPMaire.Appliquer", function() timer.Simple(0, P.Appliquer) end)
timer.Simple(1, P.Appliquer)
timer.Simple(5, P.Appliquer)

