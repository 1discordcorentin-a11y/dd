-- oink.industries
-- lua source: addons/limule_mechanic_system/lua/mechanic_system/shared/sh_mechanic_config.lua
-- Config et données partagées du système de mécanique.
-- LBDH : la config est maintenant une vraie config LimuleLib v3 (limule_menu > Mécanique > Configuration, ou
-- limule_config_set lbdh_mecano <clé> <valeur>), recopiée dans LimuleMechanic.Config (bind). Avant, seul
-- RepairDistance était lu ; RepairAmount et MinigameTime étaient morts (le montant était codé en dur).
-- Les tables de données (couleurs de fils, organes, symptômes) sont partagées : le serveur tire le mini-jeu et
-- sa solution, le client ne fait que l'afficher.

LimuleMechanic = LimuleMechanic or {}
local M = LimuleMechanic
M.A = Limule.GetAddon("lbdh_mecano")
local A = M.A

M.ARME = "weapon_mechanic_wrench"

-- lbdh_mecano.partout : réparer quel que soit le poste (staff, essais). Donnée ou retirée à un rang dans SAM.
A.Perm.Register("partout", { min = "superadmin", desc = "lbdh_mecano.perm.partout" })

M.Config = M.Config or {}
A.Config({
    name = "lbdh_mecano.nom",
    bind = M.Config,
    fields = {
        { key = "Distance", type = "int", default = 150, min = 60, max = 300, client = true, name = "lbdh_mecano.cfg.distance" },
        { key = "Rupture", type = "int", default = 250, min = 100, max = 600, client = true, name = "lbdh_mecano.cfg.rupture" },
        { key = "Duree", type = "float", default = 5, min = 2, max = 30, name = "lbdh_mecano.cfg.duree" },
        { key = "ChanceMinijeu", type = "float", default = 0.5, min = 0, max = 1, name = "lbdh_mecano.cfg.chance" },
        { key = "TempsMinijeu", type = "int", default = 30, min = 10, max = 120, name = "lbdh_mecano.cfg.temps" },
        { key = "FautesMax", type = "int", default = 3, min = 1, max = 10, name = "lbdh_mecano.cfg.fautes" },
        { key = "RatesBoulons", type = "int", default = 6, min = 1, max = 20, name = "lbdh_mecano.cfg.rates" },
        { key = "Recharge", type = "float", default = 0, min = 0, max = 60, name = "lbdh_mecano.cfg.recharge" },
        { key = "PVLeger", type = "int", default = 600, min = 10, max = 5000, name = "lbdh_mecano.cfg.pv" },
        { key = "PartLourd", type = "float", default = 0.075, min = 0.01, max = 1, name = "lbdh_mecano.cfg.part" },
        { key = "SeuilLourd", type = "int", default = 4000, min = 500, max = 100000, name = "lbdh_mecano.cfg.seuil" },
        -- LBDH : suffixe exact des 10 jobs de chars (« ✪ Enlisted Man · Armored », « ✠ Mannschaft · Panzer »...),
        -- cherché dans le NOM seulement : « Armored » / « Panzer » seuls prenaient aussi les catégories d'infanterie
        -- (41st Armored Infantry, 37. Panzergrenadier-Regiment) et « ✠ Panzer Jäger ».
        { key = "Jobs", type = "strlist", default = { "· Armored", "· Panzer" }, maxItems = 32, itemMax = 64, name = "lbdh_mecano.cfg.jobs" },
        { key = "JobsKits", type = "bool", default = true, name = "lbdh_mecano.cfg.jobs_kits" },
        { key = "LVS", type = "bool", default = true, client = true, name = "lbdh_mecano.cfg.lvs" },
        { key = "XP", type = "bool", default = true, name = "lbdh_mecano.cfg.xp" },
    },
})

-- Valeur de config (avec repli si la config n'est pas encore appliquée).
local DEFAUTS = {
    Distance = 150, Rupture = 250, Duree = 5, ChanceMinijeu = 0.5, TempsMinijeu = 30, FautesMax = 3,
    RatesBoulons = 6, Recharge = 0, PVLeger = 600, PartLourd = 0.075, SeuilLourd = 4000, Jobs = { "· Armored", "· Panzer" },
    JobsKits = true, LVS = true, XP = true,
}
function M.Cfg(cle)
    local v = M.Config[cle]
    if v == nil then return DEFAUTS[cle] end
    return v
end

-- === Mini-jeux =================================================================
-- Numéros envoyés sur le réseau (u8).
M.JEU = { BOULONS = 1, CABLAGE = 2, DIAG = 3, ROUE = 4 }
M.JEU_CLE = { "boulons", "cablage", "diag", "roue" }
M.JEU_ICONE = { "gauge", "plugs-connected", "magnifying-glass", "tire" }

-- Serrage au couple : 4 boulons, aiguille en aller-retour (0 -> 1 -> 0) à vitesse croissante.
M.BOULONS = { n = 4, vitesse = 1.5, pas = 0.2, largeur = 0.15, zoneMin = 0.3, zoneMax = 0.8, tolerance = 0.012 }

-- Position de l'aiguille (0..1) au temps t (s) depuis le départ du boulon, à la vitesse v (parcours / s).
-- Même formule des deux côtés : le client dessine, le serveur juge le temps renvoyé.
function M.Aiguille(t, v)
    local u = (math.max(0, t) * v) % 2
    if u <= 1 then return u end
    return 2 - u
end

function M.VitesseBoulon(k)
    return M.BOULONS.vitesse + M.BOULONS.pas * (k - 1)
end

-- Câblage : teintes de gaine d'époque (gardées de la branche test), 4 fils.
M.FILS = {
    { cle = "rouge", col = Color(196, 70, 52) },
    { cle = "bleu", col = Color(74, 110, 168) },
    { cle = "jaune", col = Color(222, 176, 58) },
    { cle = "vert", col = Color(110, 150, 72) },
}

-- Recherche de panne : organes d'un moteur à essence des années 40 (carburateur et magnéto, gardés de la branche
-- test), avec une icône Phosphor. Indices réseau = position dans la table (1..7).
M.ORGANES = {
    { cle = "carburateur", icone = "drop" },
    { cle = "pistons", icone = "cylinder" },
    { cle = "magneto", icone = "lightning" },
    { cle = "pompe", icone = "gas-pump" },
    { cle = "vilebrequin", icone = "gear-six" },
    { cle = "bougies", icone = "sparkle" },
    { cle = "dynamo", icone = "battery-charging" },
}
-- Symptômes : organe en cause + organes qu'il pourrait aussi évoquer (jamais montrés avec lui : une seule bonne
-- réponse par manche). Règle d'exercice simplifiée, pas un manuel d'atelier.
M.SYMPTOMES = {
    { cle = "carbu1", organe = 1, aussi = { 6 } },   -- « s'encrasse » évoque aussi les bougies
    { cle = "carbu2", organe = 1, aussi = { 4, 3 } },
    { cle = "pompe1", organe = 4, aussi = { 1 } },
    { cle = "pompe2", organe = 4, aussi = { 1 } },
    { cle = "magneto1", organe = 3, aussi = { 6 } },
    { cle = "magneto2", organe = 3, aussi = { 6 } },
    { cle = "bougies1", organe = 6, aussi = { 3 } },
    { cle = "bougies2", organe = 6, aussi = { 2 } },
    { cle = "pistons1", organe = 2, aussi = {} },
    { cle = "pistons2", organe = 2, aussi = {} },
    { cle = "vilo1", organe = 5, aussi = {} },
    { cle = "vilo2", organe = 5, aussi = {} },
    { cle = "dynamo1", organe = 7, aussi = {} },
    { cle = "dynamo2", organe = 7, aussi = {} },
}
M.DIAG = { manches = 3, choix = 4 }

-- Roue : 5 écrous, maintien d'une seconde, serrage en étoile (de l'écrou i, on passe à i + 2).
M.ROUE = { n = 5, maintien = 1.0 }
function M.EcrouSuivant(i, n)
    n = n or M.ROUE.n
    return (i + 1) % n + 1
end

-- Raisons d'arrêt envoyées au client (u8) -> clé de texte.
M.RAISON = { "temps", "fautes", "loin", "arme", "mort", "abandon", "cible", "vehicule" }
M.RAISON_ID = {}
for i, r in ipairs(M.RAISON) do M.RAISON_ID[r] = i end

-- === Cibles ====================================================================
-- Résout ce que vise la clé : renvoie cible, genre ("roue" | "vehicule" | "char" | "lvs") ou nil, cléDeRefus.
-- Partagé : le HUD client montre l'aide, le serveur décide (avec ses propres traces).

-- Char Gredwitch (même test que lbdh_gred_patch/lbdh_feu_char.lua) ; champs posés côté serveur seulement.
local function estChar(v)
    return v.IsArmored == true or v.gred_sv_simfphys_smokereloadtime ~= nil
end

local function estLVS(e)
    return IsValid(e) and e.LVS == true
end

-- LBDH : seuls les LVS TRACTÉS se réparent à la clé (pièces de DCA). Les avions LBDH (lunasflightschool_basescript,
-- base lvs_base) ont aussi ENT.LVS = true : liste blanche plutôt que « tout LVS ». Partagé (le HUD s'en sert).
local function estBasee(classe, base)
    return scripted_ents and scripted_ents.IsBasedOn and scripted_ents.IsBasedOn(classe, base) == true or false
end

function M.LVSTracte(e)
    if not IsValid(e) or e.LVSlfs or e.LFS then return false end
    local classe = e:GetClass()
    local AV = LBDH_Avions
    if AV and AV.IsPlaneClass and AV.IsPlaneClass(classe) then return false end
    if string.sub(classe, 1, 11) == "lvs_trailer" then return true end
    if AV and AV.DCAFixes and AV.DCAFixes[classe] then return true end
    return estBasee(classe, "lvs_base_wheeldrive_trailer")
end

function M.Resoudre(ent)
    if not IsValid(ent) then return nil end
    local classe = ent:GetClass()

    if classe == "gmod_sent_vehicle_fphysics_wheel" then
        local base = ent.GetBaseEnt and ent:GetBaseEnt()
        if IsValid(base) and base.IsSimfphyscar then return ent, "roue" end
        return nil
    end
    if ent.IsSimfphyscar then return ent, estChar(ent) and "char" or "vehicule" end

    -- Pièce d'un véhicule (attachements simfphys, tourelle ou roue LVS) : on remonte au véhicule.
    local parent = ent:GetParent()
    if IsValid(parent) and parent.IsSimfphyscar then return parent, estChar(parent) and "char" or "vehicule" end
    local lvs = (estLVS(ent) and ent) or (ent.GetBase and estLVS(ent:GetBase()) and ent:GetBase())
        or (estLVS(parent) and parent) or nil
    if lvs then
        -- API LVS (vue dans le dépôt : lbdh_lvs_patch, lbdh_avions) : GetHP / SetHP / GetMaxHP.
        if not M.Cfg("LVS") or not M.LVSTracte(lvs) or not (lvs.GetHP and lvs.SetHP and lvs.GetMaxHP) then
            return nil, nil, "lbdh_mecano.refus.lvs"
        end
        return lvs, "lvs"
    end

    -- Emplacements et pièces Gredwitch : leurs PV (self.HP) ne sont pas ceux de l'entité ; refus net plutôt
    -- qu'une réparation sans effet.
    if string.sub(classe, 1, 5) == "gred_" then return nil, nil, "lbdh_mecano.refus.pas_reparable" end
    return nil
end

-- PV actuels et max d'une cible (véhicule, char, LVS) ; nil pour une roue.
function M.PV(cible, genre)
    if genre == "lvs" then return cible:GetHP(), cible:GetMaxHP() end
    if genre == "vehicule" or genre == "char" then return cible:GetCurHealth(), cible:GetMaxHealth() end
end

-- La cible a-t-elle besoin d'une réparation ?
function M.ABesoin(cible, genre)
    if not IsValid(cible) then return false end
    if genre == "roue" then return cible.GetDamaged and cible:GetDamaged() == true end
    local pv, max = M.PV(cible, genre)
    if not pv or not max or max <= 0 then return false end
    if pv < max - 0.5 then return true end
    return (genre ~= "lvs" and cible.OnFire and cible:OnFire()) == true
end

-- Clé du texte « le véhicule / la roue / le char / l'engin ».
M.GENRE_LE = { vehicule = "lbdh_mecano.genre.le_vehicule", roue = "lbdh_mecano.genre.la_roue",
    char = "lbdh_mecano.genre.le_char", lvs = "lbdh_mecano.genre.l_engin" }
M.GENRE_ID = { vehicule = 1, roue = 2, char = 3, lvs = 4 }
M.GENRE = { "vehicule", "roue", "char", "lvs" }

