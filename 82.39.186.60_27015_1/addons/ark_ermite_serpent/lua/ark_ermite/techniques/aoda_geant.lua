-- oink.industries
-- lua source: addons/ark_ermite_serpent/lua/ark_ermite/techniques/aoda_geant.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local E = ARK_ERMITE
local C = "aoda_geant"
local MODELE = "models/slayn/arkaia/arkaia_ermite_01/aoda_geant/arkaia_ermite_aoda_geant.mdl"

if SERVER then
    AddCSLuaFile("ark_ermite/donnees/aoda_geant_seq.lua")
    AddCSLuaFile("ark_ermite/donnees/aoda_geant_trajets.lua")
end
include("ark_ermite/donnees/aoda_geant_seq.lua")
include("ark_ermite/donnees/aoda_geant_trajets.lua")

CreateConVar("ark_aoda_geant_echelle", "2.0", { FCVAR_REPLICATED },
    "Echelle d'Aoda geant (2,0 = ~4 400 u de long, tete ~500 u au repos)", 0.3, 2.5)

local FX = {

    fumee = "arkaia_invocation_fumee",
    cercle = "arkaia_invocation_cercle",
    impact = "arkaia_kuchi_aoda_geant_c_impact_sol",
    morsure = "arkaia_kuchi_aoda_geant_s_morsure",

    ecrasement = "arkaia_kuchi_aoda_geant_s_impact",
    poussiere = "arkaia_kuchi_aoda_geant_s_poussiere",

    doton_queue = "arkaia_ermite_aoda_doton_queue",
    onde = "arkaia_ermite_aoda_onde",
}

local BOUCHE, TETE, CRANE, MILIEU, QUEUE = 1, 4, 7, 10, 13

local D = {
    code = C, nom = "Invocation : Aoda geant (pilotable)", modele = MODELE,
    pcf = { "arkaia_kuchi_aoda_geant_commun", "arkaia_kuchi_aoda_geant_serpents", "arkaia_invocation_fumee", "arkaia_invocation_cercle",
            "arkaia_ermite_aoda_doton" },
    fx = FX,
    sons = { "invocation.wav", "apparition_geant.wav", "fumee.wav", "eboulis.wav", "atterrissage.wav", "plongee_roche.wav",
             "cri_1.wav", "cri_2.wav", "cri_3.wav", "reptation.wav", "virage.wav", "touche.wav", "balayage.wav", "elan.wav",
             "revers_1.wav", "revers_2.wav", "fouet.wav", "sol.wav", "roche.wav", "queue_lourde.wav", "sol_lourd.wav",
             "serpent_spl_1.wav", "serpent_spl_2.wav", "serpent_spl_3.wav" },
    seq = ARK_ERMITE_AODA_GEANT_SEQ or {},
    trajets = ARK_ERMITE_AODA_GEANT_TRAJETS,
    echelle_cvar = "ark_aoda_geant_echelle",
    bornes = { Vector(-2600, -2600, -200), Vector(2600, 2600, 4500) },
    -- boite de collision 180 x 300 a l'echelle 2 (comme Gamabunta) : a 480 x 520 elle ne trouvait presque jamais
    -- de place et se coincait entre les arbres
    boite = { r = 45, h = 150 }, vue_h = 300, vitesse = 600, tourne = 220,

    fondu = { defaut = 0.15, m1_1 = 0.10, m1_2 = 0.10, m1_3 = 0.10 },
    contact_auto = false,
    theta_max = 95,
    portee_verticale = 120,

    camera = { haut = 270, recul = 470, dessus = 185, suivi = 0.9, suivi_z = 0.5, lissage = 0.12 },

    tourne_coup = 320,
    crane = CRANE, regard = BOUCHE, selle = "selle", os_tete = "head01",
    selle_z = -9,
    segment = { TETE, BOUCHE },
    -- 12/12/2026 : barre de vie au-dessus de la tete, et corps frappable (tete, crane, milieu du corps ; rayons du
    -- modele, x echelle) : les coups recus vont dans la reserve de PV
    barre_pv = { nom = "GRAND AODA", couleur = { 150, 110, 210 } },
    corps_cible = { { col = TETE, r = 70 }, { col = CRANE, r = 70 }, { col = MILIEU, r = 90 } },
    loco = { idle = "idle", course = "reptation", course_debut = "reptation_debut", course_fin = "reptation_fin",
             pas = { 0.05 }, son_pas = "reptation.wav" },
    apparition = { seq = "apparition", t_lanceur = 0.55, anim_lanceur = "arkaia_ermite_sumnj11_summon_start", vitesse_lanceur = 1.4,
                   fumee_cp = 9.0, fumee_haut = 0, son = "invocation.wav" },
    sauts = { sur_place = "saut", avant = "saut", recharge = 1.2 },
    mort = "mort",
    combo = { "m1_1", "m1_2", "m1_3" },
    techniques = { secondaire = "frappe" },
    recharges = { frappe = 6 },

    actions = {
        apparition = { impact = 0.30 },
        saut = { impact = 1.30 },

        m1_1 = { touches = { { 0.27, 0.32 } }, action = 0.80, beat = "BellyStagger", gel = true, contact = 1.0 },
        m1_2 = { touches = { { 0.27, 0.32 } }, action = 0.80, beat = "BellyStagger", gel = true, contact = 1.0 },

        m1_3 = { touches = { { 0.74, 0.06 } }, impact = 0.80, beat = "BlastedDown", gel = true,
                 segment = { MILIEU, QUEUE }, rayon = 300, contact = 1.0 },

        frappe = { touches = { { 0.50, 0.25 } }, beat = "Spin", gel = true, degats = "frappe", contact = 1.0 },
        mort = { gel = true },
    },

    sons_seq = {
        apparition = { { 0.0, "apparition_geant.wav" }, { 0.05, "plongee_roche.wav" }, { 0.23, "cri_1.wav" }, { 0.30, "sol.wav" }, { 0.32, "eboulis.wav" } },
        saut = { { 0.0, "elan.wav" }, { 0.30, "cri_2.wav" }, { 1.30, "sol.wav" }, { 1.32, "roche.wav" } },
        m1_1 = { { 0.12, "elan.wav" }, { 0.30, "cri_1.wav" } },
        m1_2 = { { 0.12, "elan.wav" }, { 0.30, "cri_2.wav" } },
        m1_3 = { { 0.30, "virage.wav" }, { 0.56, "fouet.wav" }, { 0.80, "sol_lourd.wav" }, { 0.80, "roche.wav" }, { 0.82, "queue_lourde.wav" } },
        frappe = { { 0.27, "serpent_spl_3.wav" }, { 0.33, "queue_lourde.wav" }, { 0.40, "cri_3.wav" } },
        mort = { { 0.0, "cri_2.wav" }, { 0.9, "sol.wav" } },
    },
    commun = {
        rayon_segment = 90,
        zone_queue = 330, zone_arrivee = 600, zone_frappe = 320,
        cp_impact = 5.0, cp_morsure = 3.5, cp_ecrasement = 5.0, cp_poussiere = 5.0,

        cp_impact_queue = 2.5, cp_ecrasement_queue = 2.6,
        cp_onde_queue = 7.0,
        pv = 1600,
        secousse = { 10, 25, 1.4, 3200 },
    },

    niveaux = {
        [1] = { chakra = 160, recharge = 120, duree = 25, plafond = 450,
                degats = { arrivee = 150, m1_1 = 85, m1_2 = 85, m1_3 = 115, m1_3_zone = 95, frappe = 75, reception = 30 } },
        [2] = { chakra = 167, recharge = 115, duree = 25, plafond = 495,
                degats = { arrivee = 165, m1_1 = 94, m1_2 = 94, m1_3 = 125, m1_3_zone = 104, frappe = 82, reception = 33 } },
        [3] = { chakra = 175, recharge = 110, duree = 25, plafond = 540,
                degats = { arrivee = 180, m1_1 = 102, m1_2 = 102, m1_3 = 138, m1_3_zone = 114, frappe = 90, reception = 36 } },
        [4] = { chakra = 182, recharge = 105, duree = 25, plafond = 585,
                degats = { arrivee = 195, m1_1 = 110, m1_2 = 110, m1_3 = 150, m1_3_zone = 123, frappe = 97, reception = 39 } },
        [5] = { chakra = 190, recharge = 100, duree = 25, plafond = 630,
                degats = { arrivee = 210, m1_1 = 119, m1_2 = 119, m1_3 = 161, m1_3_zone = 133, frappe = 105, reception = 42 } },
    },
}

if SERVER then
    local S = E.Invoc
    local function Secousse(c, pos, k)
        local s = c.cfg.secousse
        util.ScreenShake(pos, s[1] * (k or 1), s[2], s[3], s[4] * c.ech)
    end

    D.SurTouche = function(c, e, seq, k, dir)
        c:Son("touche.wav", e, 85)
    end

    D.SurContact = function(c, seq, k, point, dir)
        local cfg = c.cfg
        if seq == "m1_3" then return end
        c:Fx(FX.morsure, { pos = point, ang = dir:Angle(), duree = 1.0, libre = true, cp1 = cfg.cp_morsure * c.ech })
        if seq == "frappe" then

            S.Zone(c, point, cfg.zone_frappe * c.ech, cfg.degats.frappe * 0.5, seq .. "_1_" .. math.floor(c.action.t0 * 100), "Spin")
            Secousse(c, point, 0.35)
        end
    end

    D.SurImpact = function(c, seq, def)
        local cfg, a = c.cfg, c.action
        local cle = seq .. "_" .. math.floor(a.t0 * 100)
        if seq == "m1_3" then

            local p = S.ImpactSol(c, S.Trajet(c, "m1_3", def.impact, QUEUE), cfg.zone_queue, cfg.degats.m1_3_zone, "m1_3_1_" .. math.floor(a.t0 * 100), "BlastedDown", nil, true)
            local ang = Angle(0, c.lacet or 0, 0)
            c:Fx(FX.doton_queue, { pos = p, ang = ang, duree = 0.3, libre = true })
            c:Fx(FX.onde, { pos = p, ang = ang, duree = 0.1, libre = true, cp1 = cfg.cp_onde_queue * c.ech })
            Secousse(c, p, 0.7)
        elseif seq == "apparition" then
            local p = S.ImpactSol(c, c.ply:GetPos(), cfg.zone_arrivee, cfg.degats.arrivee, "arrivee", "Spin", cfg.cp_impact * 1.3 * c.ech, true)
            c:SonPos("fumee.wav", p, 100)
            Secousse(c, p, 1)
        elseif seq == "saut" then
            local p = S.ImpactSol(c, S.Trajet(c, "saut", def.impact, TETE), 220, cfg.degats.reception, cle, "BellyStagger", cfg.cp_impact * 0.7 * c.ech)
            Secousse(c, p, 0.4)
        end
    end

    D.SurRenvoi = function(c, pos)
        local p = S.Sol(pos, { c.ply })

        util.ScreenShake(p, 6, 20, 1.0, 2500 * c.ech)
    end

    hook.Add(E.PREFIXE .. "_Lance", "ArkAodaG_Secousse", function(ply, code)
        if code ~= C then return end
        timer.Simple(D.apparition.t_lanceur, function()
            if IsValid(ply) then util.ScreenShake(ply:GetPos(), 6, 20, 1.0, 2500) end
        end)
    end)
end

E.InvocationPilotable(D)

if CLIENT then

    local NW = E.INVOC_NW
    local Z = Vector(0, 0, 1)
    local H0
    do
        local tr = ARK_ERMITE_AODA_GEANT_TRAJETS and ARK_ERMITE_AODA_GEANT_TRAJETS.idle
        if tr and #tr > 0 then
            local s = Vector()
            for _, r in ipairs(tr) do s = s + Vector(r[CRANE], r[CRANE + 1], r[CRANE + 2]) end
            H0 = s / #tr
        end
    end
    -- LE SUIVI DE LA CAMERA SE REGLE AU PANEL (18/11/2026), au niveau de la technique du
    -- pilote (la camera n'est que la sienne) : cles camera_suivi, camera_suivi_z et
    -- camera_lissage de SUB_JUTSU_TREE. Sans fiche, les valeurs de D.camera.
    local JID = "sub_ermite_serpent_aoda_geant"
    local function Reglage(cle, defaut)
        local f = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
        local appris = LocalPlayer().Ark_SubJutsus
        local n = appris and tonumber(appris[JID]) or 1
        local L = f and f.levels and (f.levels[n] or f.levels[1])
        return (L and tonumber(L[cle])) or defaut
    end
    local suivi = {}
    local function VueAoda(ply, ang, fov)
        local cam, e = D.camera, ply:GetNW2Float(NW.ech, 1)
        local base = ply:GetPos()
        local voulu = base
        local cs = E.InvocModele and E.InvocModele(ply)
        local cav = E.InvocCavalier and E.InvocCavalier(ply)
        if H0 and IsValid(cs) and IsValid(cav) then
            -- LE REPERE TOURNE AVEC LA BETE, PAS AVEC LA VUE (18/11/2026). Le cavalier est
            -- compare a sa place de repos SUR LA BETE : la camera ne suit que ce que la tete
            -- fait de plus (morsure, reptation). Tournee avec la vue, cette place de repos
            -- partait de cote des que la vue et la bete divergeaient (virage, demi-tour) :
            -- 90 deg d'ecart deplacaient le centre de la camera de ~950 u.
            local rep = Vector(H0.x * e, H0.y * e, H0.z * e)
            rep:Rotate(Angle(0, cs:GetAngles().y, 0))
            local d = cav:GetPos() - (base + rep)
            if d:LengthSqr() < (1500 * e) ^ 2 then
                local k, kz = Reglage("camera_suivi", cam.suivi), Reglage("camera_suivi_z", cam.suivi_z)
                voulu = base + Vector(d.x * k, d.y * k, d.z * kz)
            end
        end
        local st = suivi[ply]
        if not st or st.p:DistToSqr(voulu) > (2500 * e) ^ 2 then
            st = { p = Vector(voulu) }
            suivi[ply] = st
        else
            st.p = LerpVector(1 - math.exp(-FrameTime() / math.max(Reglage("camera_lissage", cam.lissage), 0.01)), st.p, voulu)
        end
        local centre = st.p + Z * (cam.haut * e)
        local but = centre - ang:Forward() * (cam.recul * e) + Z * (cam.dessus * e)
        local tr = util.TraceHull({ start = centre, endpos = but, mins = Vector(-8, -8, -8), maxs = Vector(8, 8, 8), mask = MASK_SOLID_BRUSHONLY })
        return { origin = tr.HitPos, angles = ang, fov = fov, drawviewer = true }
    end
    local function Installer()
        if not E.InvocVue then return end

        if E.InvocVue ~= E.InvocVueAoda then E.InvocVueCadre = E.InvocVue end
        local base = E.InvocVueCadre
        if not base then return end
        E.InvocVueAoda = function(ply, ang, fov)
            if IsValid(ply) and ply:GetNW2String(NW.code, "") == C then return VueAoda(ply, ang, fov) end
            suivi[ply] = nil
            return base(ply, ang, fov)
        end
        E.InvocVue = E.InvocVueAoda
    end
    Installer()
    timer.Simple(0, Installer)
end

