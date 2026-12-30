-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/ark_ermite/techniques/gamabunta.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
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
local C = "gamabunta"
local MODELE = "models/slayn/arkaia/arkaia_ermite_01/gamabunta/arkaia_ermite_gamabunta.mdl"

if SERVER then
    AddCSLuaFile("ark_ermite/donnees/gamabunta_seq.lua")
    AddCSLuaFile("ark_ermite/donnees/gamabunta_trajets.lua")
end
include("ark_ermite/donnees/gamabunta_seq.lua")
include("ark_ermite/donnees/gamabunta_trajets.lua")
CreateConVar("ark_gamabunta_echelle", "1", { FCVAR_REPLICATED },
    "Echelle de Gamabunta (1 = ~560 u de haut accroupi)", 0.3, 2)

local FX = {

    fumee = "arkaia_invocation_fumee",
    cercle = "arkaia_invocation_cercle",
    impact = "arkaia_kuchi_gamabunta_c_impact_sol",

    tranchant_0 = "arkaia_gmbken_15_hitpack_4", tranchant_2 = "arkaia_gmbken_17_hitpack_4",
    impact_0 = "arkaia_gmbken_classic_ark_e_hit_v1", impact_1 = "arkaia_gmbken_classic_ark_e_hit_alt_v1",
    impact_2 = "arkaia_gmbken_classic_ark_e_final_v1", geste = "arkaia_gmbken_ark_combo_m1_trail",

    balle = "arkaia_ermite_gmbballe_balle",
    eau = "arkaia_ermite_gmbballe_balle_impact",

    trempe = "arkaia_ermite_kuchiyose_trempe",

    reflet = "arkaia_ermite_gmbballe_reflet",
}

local GENRE = { m1_1 = 0, m1_2 = 1, m1_3 = 0, m1_4 = 2 }

local GARDE, POINTE, BOUCHE, CRANE, BOUCHE_OUVERTE = 1, 4, 7, 10, 14

local D = {
    code = C, nom = "Invocation : Gamabunta (pilotable)", modele = MODELE,
    pcf = { "arkaia_gmbken_hitpack", "arkaia_gmbken_classic", "arkaia_gmbken_trail", "arkaia_ermite_gmbballe", "arkaia_ermite_gmbballe_reflet", "arkaia_ermite_kuchiyose",
            "arkaia_kuchi_gamabunta_commun",
            "arkaia_invocation_fumee", "arkaia_invocation_cercle" },
    fx = FX,
    sons = { "invocation.wav", "apparition_geant.wav", "fumee.wav", "saut.wav", "pas_1.wav", "atterrissage.wav", "fendre_1.wav",
             "fendre_2.wav", "tourbillon.wav", "touche_1.wav", "touche_2.wav", "touche_3.wav", "sol.wav", "eboulis.wav",
             "teppodama.wav", "eau_1.wav", "eau_2.wav", "souffle.wav" },
    seq = ARK_ERMITE_GAMABUNTA_SEQ or {},
    trajets = ARK_ERMITE_GAMABUNTA_TRAJETS,
    echelle_cvar = "ark_gamabunta_echelle",
    -- boite reduite (27/10, comme Katsuyu geante) : a 380 x 480 il ne trouvait presque jamais de place.
    boite = { r = 85, h = 300 }, vue_h = 540, vitesse = 640, tourne = 300,  -- 170 de large : passe entre les arbres (31/10/2026)
    camera = { haut = 620, recul = 2550, dessus = 620 },      -- reculee le 29/10/2026 (avant : recul 1950, dessus 520)
    crane = CRANE, regard = BOUCHE, selle = "selle", selles = { "selle", "selle_b", "selle_c" }, selle_z = 0, os_tete = "head",

    tranchant = { systeme = FX.geste, attache = "lame_pointe", suivi = 0.12, vie = 0.35,
                  coups = { m1_1 = 1.100, m1_2 = 0.000, m1_3 = 0.367, m1_4 = 1.133 } },
    segment = { GARDE, POINTE },

    portee_verticale = 110, contact_corps = 165, fenetre_serree = 0.2, delai_enchaine = 0.1,
    loco = { idle = "idle", course = "course", course_fin = "course_fin", pas = { 0.170, 0.530 }, son_pas = "pas_1.wav" },

    fondu = { defaut = 0.15, apparition = 0, m1_1 = 0.10, m1_2 = 0.10, m1_3 = 0.10, m1_4 = 0.10 },
    apparition = { seq = "apparition", t_lanceur = 0.55, anim_lanceur = "arkaia_ermite_sumnj11_summon_start", vitesse_lanceur = 1.4,
                   fumee_cp = 6.0, fumee_haut = 0, son = "invocation.wav" },
    sauts = { sur_place = "saut", avant = "saut_avant", reception = "atterrissage", recharge = 1.2 },
    mort = "mort",

    postfx_coups = { m1_4 = 0.55 },
    combo = { "m1_1", "m1_2", "m1_3", "m1_4" },
    techniques = { secondaire = "teppodama" },
    recharges = { teppodama = 6 },

    actions = {
        apparition = { impact = 0.320 },
        saut = { suite = "atterrissage" }, saut_avant = { suite = "atterrissage" },
        atterrissage = { impact = 0.063 },
        m1_1 = { touches = { { 1.211, 0.14 } }, touche_point_bas = true, action = 1.439, beat = "BellyStagger", gel = true },
        m1_2 = { touches = { { 0.097, 0.15 } }, touche_point_bas = true, action = 0.552, beat = "BellyStagger", gel = true },
        m1_3 = { touches = { { 0.380, 0.08 } }, touche_point_bas = true, action = 0.988, beat = "Spin", gel = true },
        m1_4 = { touches = { { 1.284, 0.07 } }, impact = 1.298, beat = "Spin", gel = true, touche_pointe = true },
        teppodama = { tir = 0.642, gel = true },
        mort = { gel = true },
    },

    sons_seq = {
        apparition = { { 0.0, "apparition_geant.wav" }, { 0.32, "atterrissage.wav" }, { 0.33, "sol.wav" }, { 0.36, "eboulis.wav" } },
        saut = { { 0.0, "saut.wav" }, { 0.24, "pas_1.wav" } }, saut_avant = { { 0.0, "saut.wav" }, { 0.24, "pas_1.wav" } },
        atterrissage = { { 0.06, "atterrissage.wav" } },
        m1_1 = { { 1.10, "fendre_1.wav" }, { 1.15, "tourbillon.wav" } },
        m1_2 = { { 0.0, "tourbillon.wav" }, { 0.05, "fendre_2.wav" } },
        m1_3 = { { 0.22, "fendre_1.wav" }, { 0.30, "tourbillon.wav" }, { 0.36, "fendre_2.wav" } },
        m1_4 = { { 1.10, "fendre_2.wav" }, { 1.30, "sol.wav" }, { 1.30, "atterrissage.wav" }, { 1.35, "eboulis.wav" } },
        teppodama = { { 0.60, "souffle.wav" }, { 0.64, "teppodama.wav" } },
        mort = { { 0.9, "atterrissage.wav" } },
    },
    commun = {
        -- frappes elargies (27/10, Slayn : « un peu fort, sans abus ») : sabre 110 -> 260, fin du combo 260 -> 650
        rayon_segment = 260,
        balle_vitesse = 1470, balle_rayon = 170, balle_zone = 300,
        zone_fin = 650, zone_arrivee = 600,
        cp_impact = 3.6, cp_balle = 1.0, cp_eau = 1.0,
        pv = 1600,
        secousse = { 10, 25, 1.4, 3200 },
    },

    niveaux = {
        [1] = { chakra = 160, recharge = 120, duree = 25, plafond = 450,
                degats = { arrivee = 150, m1_1 = 60, m1_2 = 60, m1_3 = 75, m1_4 = 90, m1_4_zone = 75, teppodama = 75, reception = 30 } },
        [2] = { chakra = 167, recharge = 115, duree = 25, plafond = 495,
                degats = { arrivee = 165, m1_1 = 66, m1_2 = 66, m1_3 = 82, m1_4 = 99, m1_4_zone = 82, teppodama = 82, reception = 33 } },
        [3] = { chakra = 175, recharge = 110, duree = 25, plafond = 540,
                degats = { arrivee = 180, m1_1 = 72, m1_2 = 72, m1_3 = 90, m1_4 = 108, m1_4_zone = 90, teppodama = 90, reception = 36 } },
        [4] = { chakra = 182, recharge = 105, duree = 25, plafond = 585,
                degats = { arrivee = 195, m1_1 = 78, m1_2 = 78, m1_3 = 97, m1_4 = 117, m1_4_zone = 97, teppodama = 97, reception = 39 } },
        [5] = { chakra = 190, recharge = 100, duree = 25, plafond = 630,
                degats = { arrivee = 210, m1_1 = 84, m1_2 = 84, m1_3 = 105, m1_4 = 126, m1_4_zone = 105, teppodama = 105, reception = 42 } },
    },
}

if SERVER then
    local S = E.Invoc
    local function Secousse(c, pos, k)
        local s = c.cfg.secousse
        util.ScreenShake(pos, s[1] * (k or 1), s[2], s[3], s[4] * c.ech)
    end

    D.SurTouche = function(c, e, seq, k, dir)
        c:Son("touche_" .. math.random(3) .. ".wav", e, 85)
    end

    local function Marques(c, seq, pos, hmin)
        local g = GENRE[seq] or 0

        local sol = S.Sol(pos, { c.ply })
        local h = (hmin or 160) * c.ech
        if pos.z < sol.z + h then pos = Vector(pos.x, pos.y, sol.z + h) end
        local ang = (-Angle(0, c.lacet, 0):Forward()):Angle()
        c:Fx(FX["tranchant_" .. (g == 2 and 2 or 0)], { pos = pos, ang = ang, duree = 0.6, libre = true })
        c:Fx(FX["impact_" .. g], { pos = pos, ang = ang, duree = 0.6, libre = true })
    end
    D.SurContact = function(c, seq, k, point, dir)
        if seq ~= "m1_4" then Marques(c, seq, point) end
    end

    D.SurImpact = function(c, seq, def)
        local cfg, a = c.cfg, c.action
        local cle = seq .. "_" .. math.floor(a.t0 * 100)
        if seq == "m1_4" then

            local g, pt = S.Trajet(c, "m1_4", 1.333, GARDE), S.Trajet(c, "m1_4", 1.333, POINTE)
            local gz = c.ply:GetPos().z
            local entree = (g.z > pt.z) and (g + (pt - g) * math.Clamp((g.z - gz) / (g.z - pt.z), 0, 1)) or pt
            local p = S.ImpactSol(c, entree, cfg.zone_fin, cfg.degats.m1_4_zone, cle, "Spin", cfg.cp_impact * c.ech, true)
            Marques(c, seq, p, 70)
            Secousse(c, p, 0.5)
        elseif seq == "apparition" then
            local p = S.ImpactSol(c, c.ply:GetPos(), cfg.zone_arrivee, cfg.degats.arrivee, "arrivee", "Spin", cfg.cp_impact * 1.3 * c.ech, true)

            c:SonPos("fumee.wav", p, 100)
            Secousse(c, p, 1)
        elseif seq == "atterrissage" then
            local p = S.ImpactSol(c, c.ply:GetPos(), 220, cfg.degats.reception, cle, "BellyStagger", cfg.cp_impact * 0.7 * c.ech)
            Secousse(c, p, 0.4)
        end
    end

    D.SurTir = function(c, seq, def)
        local cfg, t0 = c.cfg, c.action.t0

        local proj = S.Tirer(c, seq, def.tir, BOUCHE_OUVERTE, {
            vitesse = cfg.balle_vitesse * c.ech, rayon = cfg.balle_rayon * c.ech, portee = 8000, duree = 5,
            SurImpact = function(ent, pos, normale, cible)
                local ang = (normale or Vector(0, 0, 1)):Angle()
                if not c:Actif() then E.FxLibre(FX.eau, pos, ang, 2.0, cfg.cp_eau * c.ech) return end
                c:Fx(FX.eau, { pos = pos, ang = ang, duree = 2.0, libre = true, cp1 = cfg.cp_eau * c.ech })
                c:SonPos("eau_" .. math.random(2) .. ".wav", pos, 95)
                if IsValid(cible) then
                    S.Frapper(c, cible, cfg.degats.teppodama, "tep_" .. math.floor(t0 * 100), "Spin", pos)
                    if cible:IsPlayer() or cible:IsNPC() then c:Fx(FX.trempe, { ent = cible, duree = 3, libre = true }) end
                end

                local direct = IsValid(cible) and cible or nil
                local clez = "tepz_" .. math.floor(t0 * 100)
                for _, e in ipairs(c:Cibles(pos + Vector(0, 0, 40), cfg.balle_zone * c.ech)) do
                    if e ~= direct then S.Frapper(c, e, cfg.degats.teppodama * 0.5, clez, "Spin", pos) end
                end
            end,
        })
        if IsValid(proj) then
            c:Fx(FX.balle, { ent = proj, duree = 5, cp1 = cfg.cp_balle * c.ech })

        end
    end

    D.SurRenvoi = function(c, pos)
        local p = S.Sol(pos, { c.ply })

        util.ScreenShake(p, 6, 20, 1.0, 2500 * c.ech)
    end

    hook.Add(E.PREFIXE .. "_Lance", "ArkGmb_Secousse", function(ply, code)
        if code ~= C then return end
        timer.Simple(D.apparition.t_lanceur, function()
            if IsValid(ply) then util.ScreenShake(ply:GetPos(), 6, 20, 1.0, 2500) end
        end)
    end)
end

E.InvocationPilotable(D)

-- PLACE PLUS FACILE (27/10/2026, repris de Katsuyu geante : meme cadre, meme refus « pas de place »).
-- Le cadre veut la boite de la forme geante (r 180, h 400) libre a 4 u au-dessus des pieds : en
-- ville ou pres d'un mur, 17 joueurs sur 70 seulement l'avaient (mesure du 26/10). Faute de place
-- sur place, on cherche le coin libre le plus proche, au sol, a vue et a moins de 800 u ; le
-- lanceur y est porte APRES le paiement (sinon un lancer refuse faute de chakra deviendrait une
-- teleportation gratuite), puis le Lancer du cadre refait son propre test, le meme qu'ici.
if SERVER then
    local RAYONS, DIRECTIONS, ECART_Z = { 120, 240, 360, 480, 640, 800 }, 16, 96

    local function BoiteLibre(pos, r, h)
        local tr = util.TraceHull({ start = pos + Vector(0, 0, 4), endpos = pos + Vector(0, 0, 4),
            mins = Vector(-r, -r, 0), maxs = Vector(r, r, h), filter = player.GetAll(), mask = MASK_PLAYERSOLID_BRUSHONLY })
        return not (tr.StartSolid or tr.Hit)
    end

    local function CoinLibre(ply)
        local cv = D.echelle_cvar and GetConVar(D.echelle_cvar)
        local ech = (cv and cv:GetFloat()) or D.echelle or 1
        local r, h = D.boite.r * ech, D.boite.h * ech
        local o = ply:GetPos()
        local oeil = o + Vector(0, 0, 40)
        for _, d in ipairs(RAYONS) do
            for i = 0, DIRECTIONS - 1 do
                local a = math.rad(i * 360 / DIRECTIONS)
                local x, y = o.x + math.cos(a) * d, o.y + math.sin(a) * d
                local sol = util.TraceLine({ start = Vector(x, y, o.z + ECART_Z), endpos = Vector(x, y, o.z - 240),
                    mask = MASK_PLAYERSOLID_BRUSHONLY })
                local p = sol.HitPos
                if sol.Hit and not sol.StartSolid and sol.HitNormal.z >= 0.7 and math.abs(p.z - o.z) <= ECART_Z then
                    local vue = util.TraceLine({ start = oeil, endpos = p + Vector(0, 0, 40), filter = player.GetAll(),
                        mask = MASK_PLAYERSOLID_BRUSHONLY })
                    if not vue.Hit and BoiteLibre(p, r, h) then return p end
                end
            end
        end
    end

    local def = E.Techniques[D.code]
    if def and not def.ArkPlaceOrig then
        local verifier, lancer = def.Verifier, def.Lancer
        def.ArkPlaceOrig = { verifier, lancer }
        def.Verifier = function(ply, cfg)
            ply.ArkGeanteCoin = nil
            local ok, motif = verifier(ply, cfg)
            if ok or motif ~= "pas de place" then return ok, motif end
            local p = CoinLibre(ply)
            if not p then return ok, motif end
            ply.ArkGeanteCoin = p
            return true
        end
        def.Lancer = function(ctx)
            local ply = ctx.ply
            local p = IsValid(ply) and ply.ArkGeanteCoin
            if p then
                ply.ArkGeanteCoin = nil
                ply:SetPos(p)
                ply:SetLocalVelocity(vector_origin)
            end
            return lancer(ctx)
        end
    end
end
-- FIN PLACE PLUS FACILE

