-- oink.industries
-- lua source: addons/lp_lances/lua/lp_lances/sh_engins.lua
--[[---------------------------------------------------------------------------
    lp_lances — points d'accroche des engins de la caserne (serveur et joueurs)

    Repère : celui du véhicule Glide (X vers l'avant, Y vers la gauche, Z vers le haut), le même que dans
    bspp_lance/sh_camions.lua. Format des points : celui du dev (sorties, aspiration, panneau, extincteurs, sansPompe).

    Positions (1.1.0) : relevées sur les modèles 3D du FPTL, du FA et du CCF eux-mêmes, lus hors jeu (rayons lancés
    depuis l'arrière jusqu'à la première surface du camion). Chaque point est posé SUR une surface du modèle : le code
    du dev y enfonce le raccord et y plaque le tableau (`pos` = point de la paroi, `ang` = vers l'extérieur).
    La 1.0.0 partait des feux arrière de lp_glide ; sur le FPTL ils étaient estimés au bout des dévidoirs, 35 unités
    derrière le rideau : tableau et raccords flottaient derrière le camion.

    Pour les déplacer en jeu : outil « Lances incendie BSPP » du dev (menu Q, Outils, « Sapeurs-Pompiers de Paris »).
    Ses réglages sont gardés dans data/bspp_lance/vehicules.json et passent AVANT les nôtres : lp_lances_etat dit
    lesquels sont en vigueur, lp_lances_defaut les efface pour nos engins.
-----------------------------------------------------------------------------]]
local L = LPLances

local function arriere() return Angle(0, 180, 0) end      -- un Angle neuf par point
local function vec(t) return Vector(t[1], t[2], t[3]) end

-- Engin à pompe : tableau de pompe, arrivée d'eau (gros raccord du tuyau de borne) et deux sorties de lance, tous
-- tournés vers l'arrière. Chaque position est { x, y, z }.
-- litres : réserve d'eau (la « tonne »), lue seulement par la version de bspp_lance qui gère une réserve par engin
-- (pompe:CapaciteEau, 31/12) ; avec la version d'origine le champ est ignoré et l'engin se branche sur une borne.
-- echelle : taille du tableau (0,034 sur le BEA du dev, soit 16 x 9,1 unités ; largeur = 472 x echelle).
local function pompe(nom, litres, t)
    return {
        nom = nom,
        capaciteEau = litres,
        sorties = {
            { pos = vec(t.lanceG), ang = arriere(), embout = true, cote = "Arrière G" },
            { pos = vec(t.lanceD), ang = arriere(), embout = true, cote = "Arrière D" },
        },
        aspiration = { pos = vec(t.eau), ang = arriere(), embout = true },
        panneau = { pos = vec(t.tableau), ang = arriere(), echelle = t.echelle or 0.034, boitier = true },
    }
end

-- Engin sans pompe : seulement des extincteurs dans le menu ALT (nombre à eau, nombre à poudre ; 9 au plus chez le dev).
local function extincteurs(nom, eau, poudre)
    return { nom = nom, sansPompe = true, sorties = {}, extincteurs = { eau, poudre } }
end

-- Une ligne par MODÈLE (bspp_lance reconnaît un camion à son modèle : tous les véhicules de ce modèle sont équipés).
L.Engins = {
    -- FPTL (Renault Midlum, caisse Gimaex). Tout est sur le rideau arrière (plan x = -92,4), dans l'axe du couloir
    -- libre entre les deux dévidoirs (y de 4 à 16,6) pour que les tuyaux pendent entre eux et non au travers :
    -- tableau en haut, à hauteur des feux ; arrivée d'eau dessous ; les deux lances plus bas, au-dessus des dévidoirs.
    -- Supports de dévidoirs : barres en T à z 65,4-67,6 (y > 23 et y < -4), montants à y 32,7 et -13,3.
    ["models/rytrak/rytrak_fptl.mdl"] = pompe("FPTL", 2000, {
        tableau = { -92.4, 10.25, 76 },
        eau     = { -92.4, 10.25, 60.5 },
        lanceG  = { -92.4, 15, 50.5 },
        lanceD  = { -92.4, 5.5, 50.5 },
    }),

    -- FA (Iveco Eurocargo). Le modèle porte déjà un pupitre de pompe à l'arrière gauche (17 x 9, y de 38,1 à 55,1,
    -- z de 42,6 à 51,6, saillant jusqu'à x = -116,8) : le tableau du dev le recouvre exactement (echelle 0,036).
    -- Raccords sur le rideau arrière (plan x = -113,74), sous l'auvent (z 69,3), dans l'axe du couloir libre entre
    -- les deux dévidoirs (y de 4,9 à 14,7) : arrivée d'eau en haut, les deux lances dessous.
    ["models/rytrak/fa_yogi.mdl"] = pompe("FA", 2000, {
        tableau = { -115.4, 46.6, 47.1 }, echelle = 0.036,
        eau     = { -113.74, 10, 60.25 },
        lanceG  = { -113.74, 14.5, 50.25 },
        lanceD  = { -113.74, 5.5, 50.25 },
    }),

    -- CCF (camion-citerne feux de forêts). Le modèle a un poste de pompe entre ses deux dévidoirs tournants : un
    -- pupitre encadré (cadre à x = -112,1, y de -10,25 à 4,25, z de 50,25 à 63,25) et, dessous, quatre tubulures à
    -- bouchon (y = 11,98 / 5,39 / -1,05 / -11,27, z = 33,1, bout vers x = -112,3).
    -- Tableau du dev sur le cadre, à sa largeur (echelle 0,0305), au-dessus de la rangée de boutons du pupitre ;
    -- arrivée d'eau au bout de la tubulure de gauche, lances au bout des deux tubulures de droite.
    ["models/rytrak/rytrak_ccf.mdl"] = pompe("CCF", 4000, {
        tableau = { -112.1, -3, 59 }, echelle = 0.0305,
        eau     = { -112.2, 11.98, 33.05 },
        lanceG  = { -112.4, -1.05, 33.1 },
        lanceD  = { -112.4, -11.27, 33.1 },
    }),

    -- les autres engins : extincteurs seulement
    ["models/rytrak/pariscity_epsa.mdl"]                = extincteurs("EPAN", 1, 2),
    ["models/azok30/renault_midlum_300_fsr.mdl"]        = extincteurs("VSR", 1, 3),
    ["models/rytrak/rmaster2017_vsav.mdl"]              = extincteurs("VSAV", 1, 1),
    ["models/rytrak/renault_master_pompier_rytrak.mdl"] = extincteurs("AR", 1, 1),
    ["models/azok30/renault_master_2017.mdl"]           = extincteurs("VTU", 2, 2),
    ["models/rytrak/landgrimp.mdl"]                     = extincteurs("VIMP", 1, 2),
    -- Non équipé, exprès : le Duster VLR partage son modèle (models/dannio/duster18.mdl) avec le Duster civil,
    -- qui recevrait lui aussi des extincteurs de pompier.
}

L.Poses = L.Poses or {}     -- ce que NOUS avons inscrit chez bspp_lance (gardé d'un rechargement à l'autre)
L.Pret = false

-- Pompe sur les engins déjà sortis (rechargement à chaud, ou bspp_lance chargé après nous). Jamais deux pompes :
-- BsppLance.AttacherPompe le vérifie lui-même.
function L.Equiper()
    if CLIENT or not BsppLance or not BsppLance.AttacherPompe then return 0 end
    local n = 0
    for _, e in ipairs(ents.GetAll()) do
        if e.IsGlideVehicle and L.Engins[string.lower(e:GetModel() or "")] and BsppLance.AttacherPompe(e) then n = n + 1 end
    end
    return n
end

-- Inscrit nos modèles dans la table du dev. Faux tant que bspp_lance n'est pas chargé.
function L.Enregistrer()
    local B = BsppLance
    if not istable(B) or not istable(B.PointsParDefaut) then return false end
    local n = 0
    for modele, points in pairs(L.Engins) do
        local deja = rawget(B.PointsParDefaut, modele)
        if deja == nil or deja == L.Poses[modele] then      -- jamais par-dessus un réglage d'origine du dev
            B.PointsParDefaut[modele] = points
            L.Poses[modele] = points
            n = n + 1
        end
    end
    L.Pret = true
    if L.ReglerAcces then L.ReglerAcces() end       -- 1.2.0 : réservé aux métiers de pompier (sh_acces.lua)
    L.Equiper()
    return true, n
end

-- bspp_lance se charge normalement avant nous (ordre alphabétique des fichiers d'autorun). Si ce n'est pas le cas :
-- nouvel essai au démarrage puis toutes les 2 s pendant une minute. (Aucune valeur rendue par le hook.)
if not L.Enregistrer() then
    local essais = 0
    hook.Add("Initialize", "LPLances.Enregistrer", function() if not L.Pret then L.Enregistrer() end end)
    timer.Create("LPLances.Enregistrer", 2, 30, function()
        essais = essais + 1
        if L.Pret or L.Enregistrer() then timer.Remove("LPLances.Enregistrer") return end
        if essais >= 30 and SERVER then print("[LP:lances] addon bspp_lance introuvable après 60 s : aucun engin équipé.") end
    end)
end

if CLIENT then return end

-- Modèles de nos engins dont les points viennent de l'outil du dev (data/bspp_lance/vehicules.json) et non de nous.
function L.ReglesALOutil()
    local B, liste = BsppLance, {}
    if not istable(B) or not istable(B.Points) then return liste end
    for modele in pairs(L.Engins) do
        if rawget(B.Points, modele) ~= nil then liste[#liste + 1] = modele end
    end
    table.sort(liste)
    return liste
end

local function vers(ply)
    return function(t) if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, t) else print(t) end end
end

-- lp_lances_etat (console du serveur ou superadmin) : ce qui est inscrit, et d'où vient le réglage en vigueur.
concommand.Add("lp_lances_etat", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    local dire = vers(ply)
    local B = BsppLance
    dire("[LP:lances] version " .. L.Version .. " · bspp_lance " .. (istable(B) and "présent" or "ABSENT")
        .. " · inscription " .. (L.Pret and "faite" or "en attente"))
    if not istable(B) or not L.Pret then return end
    local classe = scripted_ents.GetStored("bspp_lance_pompe")
    classe = istable(classe) and (classe.t or classe) or {}
    dire("  réserve d'eau par engin : " .. (classe.CapaciteEau and "gérée par bspp_lance"
        or "NON gérée par cette version de bspp_lance (borne obligatoire pour tous)"))
    -- 1.2.0 : qui a le droit de s'en servir (sh_acces.lua), relu dans la configuration de bspp_lance
    L.ReglerAcces()
    local C = istable(B.Config) and B.Config or {}
    local function ouiNon(v) return v and "OUI" or "non" end
    local ouvert = C.ToutLeMonde or C.SuperAdmins or C.ExtincteurPourTous
    dire("  accès : " .. (ouvert and "OUVERT au-delà des métiers de pompier" or "métiers de pompier seulement")
        .. " (superadmins d'un autre métier : " .. ouiNon(C.SuperAdmins) .. " · extincteur posé ramassé par tous : " .. ouiNon(C.ExtincteurPourTous)
        .. " · tout le monde : " .. ouiNon(C.ToutLeMonde) .. " · objets posés déplacés par les autres : " .. ouiNon(not L.Acces.ObjetsPoses) .. ")")
    local admis = L.MetiersAdmis()
    dire("  métiers admis par bspp_lance : " .. (#admis > 0 and table.concat(admis, ", ") or "aucun métier DarkRP ne contient ses mots-clés"))
    local sorties = {}
    for p in pairs(B.Pompes or {}) do
        local c = IsValid(p) and p:GetParent()
        if IsValid(c) then local m = string.lower(c:GetModel() or "") sorties[m] = (sorties[m] or 0) + 1 end
    end
    local noms = {}
    for modele in pairs(L.Engins) do noms[#noms + 1] = modele end
    table.sort(noms, function(a, b) return L.Engins[a].nom < L.Engins[b].nom end)
    for _, modele in ipairs(noms) do
        local e = L.Engins[modele]
        local source = "lp_lances"
        if istable(B.Points) and rawget(B.Points, modele) ~= nil then source = "outil du dev (data/bspp_lance/vehicules.json)"
        elseif rawget(B.PointsParDefaut, modele) ~= L.Poses[modele] then source = "réglage d'origine du dev" end
        dire(string.format("  %-5s %-28s réglage : %s · en ville : %d", e.nom,
            e.sansPompe and ("extincteurs " .. e.extincteurs[1] .. " eau, " .. e.extincteurs[2] .. " poudre")
                or (#e.sorties .. " lances + pompe, réserve " .. e.capaciteEau .. " L"), source, sorties[modele] or 0))
        if not e.sansPompe and source == "lp_lances" then
            local t, a = e.panneau.pos, e.aspiration.pos
            dire(string.format("        tableau (%g, %g, %g) · arrivée d'eau (%g, %g, %g) · lances (%g, %g, %g) et (%g, %g, %g)",
                t.x, t.y, t.z, a.x, a.y, a.z, e.sorties[1].pos.x, e.sorties[1].pos.y, e.sorties[1].pos.z,
                e.sorties[2].pos.x, e.sorties[2].pos.y, e.sorties[2].pos.z))
        end
    end
    local outil = L.ReglesALOutil()
    if #outil > 0 then
        dire("  " .. #outil .. " engin(s) réglé(s) à l'outil du dev : ces réglages passent avant ceux de lp_lances."
            .. " Pour revenir aux positions de lp_lances : lp_lances_defaut")
    end
end)

-- lp_lances_defaut (console du serveur ou superadmin) : retire, pour NOS engins seulement, les réglages faits avec
-- l'outil du dev. Même geste que la touche R de son outil sur chaque camion, par sa propre fonction
-- BsppLance.ActualiserPoints (fichier réécrit, joueurs prévenus). Le BEA et les autres modèles ne sont pas touchés.
concommand.Add("lp_lances_defaut", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    local dire = vers(ply)
    local B = BsppLance
    if not istable(B) or not istable(B.Points) or not L.Pret then dire("[LP:lances] bspp_lance absent : rien à faire.") return end
    local outil = L.ReglesALOutil()
    if #outil == 0 then dire("[LP:lances] aucun réglage d'outil sur nos engins : les positions de lp_lances sont déjà en vigueur.") return end
    for _, modele in ipairs(outil) do B.Points[modele] = nil end
    if type(B.ActualiserPoints) == "function" then
        B.ActualiserPoints()
        dire("[LP:lances] réglages d'outil retirés sur " .. #outil .. " engin(s) : positions de lp_lances en vigueur.")
    else
        dire("[LP:lances] réglages d'outil retirés sur " .. #outil .. " engin(s), en mémoire seulement"
            .. " (cette version de bspp_lance n'a pas BsppLance.ActualiserPoints : le fichier n'est pas réécrit).")
    end
end)

