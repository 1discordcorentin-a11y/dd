-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/techniques/forme.lua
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

local E = ARK_MATATABI
local C = "nibi"
local PCF = "arkaia_matatabi_nibi"
local COL = ARK_MATATABI_NIBI_COL or { head = 1, jaw = 4, r_hand = 7, l_hand = 10, r_foot = 13, l_foot = 16, spine1 = 19, pelvis = 22, neck = 25 }
local FX = {
    aura = PCF .. "_aura",
    colonne = "arkaia_matatabi_souris_chakra",
    pilier = "arkaia_matatabi_assaut_colonne",
    coup = "arkaia_matatabi_griffe_impact",

    atk01 = "arkaia_matatabi_nibi_moveset_atk01",

    e_eclosion = "arkaia_matatabi_nibi_entree_eclosion", e_explosion = "arkaia_matatabi_nibi_entree_explosion",

    e_roches_k43 = "arkaia_matatabi_nibi_entree_roches_k43", e_roches_k55 = "arkaia_matatabi_nibi_entree_roches_k55",
    e_roches_k66 = "arkaia_matatabi_nibi_entree_roches_k66",

}

local ORBE = { charge = "arkaia_matatabi_nibi_orbe_charge", vol = "arkaia_matatabi_nibi_orbe_vol", impact = "arkaia_matatabi_nibi_orbe_impact",
               crocs = "arkaia_matatabi_nibi_orbe_crocs" }

local CROC_FX = { "arkaia_matatabi_nibi_croc_eclair", "arkaia_matatabi_nibi_croc_onde", "arkaia_matatabi_nibi_orbe_cr_giclee",
                  "arkaia_matatabi_nibi_croc_gouttes" }

local function SansPfxCommun()
    local F = E.FORMES[C]
    return F and F.PriseActive and not F.PriseActive()
end

local D = {
    code = C,
    hud_duree = true,
    -- 06/12/2026, report de Nagi : « La transformation reste 30 seconde a tout casser j'aimerai quon puisse avec une barre de
    -- vie et un message en haut comme Shukaku et faire en sorte quil nest pas de limite juste 50K HP ». Sans fin
    -- (`duree_forme` 0 au panel, pas de chien de garde) : elle finit quand la reserve (`pv`, 50 000) tombe a 0, par
    -- Recharger, la mort ou le K.O. Barre de la reserve et bandeau comme Shukaku (_forme_pilotable.lua).
    duree_max = 0,
    hud_pv = { nom = "MATATABI", titre = "MATATABI S'EST EVEILLE",
               sous_titre = "Toute personne tuee par Matatabi perdra son personnage definitivement.", couleur = { 70, 150, 255 } },
    nom = "Yugito : forme du Nibi (pilotable)",
    modele = "models/slayn/arkaia/arkaia_matatabi/nibi/arkaia_matatabi_nibi.mdl",
    pcf = { PCF, "arkaia_matatabi_souris", "arkaia_matatabi_assaut", "arkaia_matatabi_griffe", "arkaia_matatabi_nibi_flammes",
            "arkaia_matatabi_nibi_moveset", "arkaia_matatabi_nibi_orbe", "arkaia_matatabi_assaut_chakra",
            "arkaia_matatabi_nibi_entree", "arkaia_matatabi_nibi_croc", "arkaia_matatabi_nibi_cri" },
    fx = FX,
    sons = { "s_pl_se_throw_fire_00.wav", "s_hit_s.wav", "s_pl_se_swing_midium_00.wav", "s_pl_se_swing_large_01.wav",
             "s_exp2.wav", "s_yatai2.wav", "s_lfe.wav", "s_pl_se_hit_explosion_01.wav", "s_nibi_entree_boom.wav",
             "s_pl_se_housenka.wav", "s_pl_se_gatsuga_hit_m2400.wav",
             "s_pl_se_swing_midium_00_p400.wav", "s_hit_s_p400.wav", "s_pl_se_swing_midium_02.wav", "s_pl_se_gatsuga_hit.wav",
             "s_cri_eclosion.wav", "s_cri_retour.wav", "s_rugit_1.wav", "s_rugit_2.wav", "s_feule_1.wav", "s_feule_2.wav",
             "s_feule_3.wav", "s_feule_4.wav", "s_grogne_1.wav", "s_grogne_2.wav", "s_grogne_3.wav" },
    seq = ARK_MATATABI_NIBI_SEQ or {},
    trajets = ARK_MATATABI_NIBI_TRAJETS,
    segment = { COL.spine1, COL.r_hand },
    boite = { r = 56, h = 130 },

    -- LA BOITE DE COLLISION EST PLUS PETITE QUE LA BETE (13/11/2026, report : « pas assez de place a chaque
    -- fois, et il se bloque dans les arbres »). 190 x 480 demandaient ~9,5 m de large et 12 m de haut libres :
    -- en foret, presque jamais. 100 x 320 (~5 m sur 8 m) passent entre les arbres ; le modele, lui, garde sa
    -- taille et peut deborder un peu sur le decor. Sert aussi a la verification de place au lancer.
    -- Encore trop large en jeu (meme jour, « c'est les arbres qui bloquent ») : 40 x 200 (~2 m sur 5 m), a peine
    -- plus qu'un joueur. Le modele deborde davantage sur le decor ; en echange la bete passe ou passe un joueur.
    boite_max = { r = 40, h = 200 },

    echelle = 7.0,
    bornes = { Vector(-560, -300, -80), Vector(260, 300, 520) },
    vue_h = 120,
    vitesse = 430,
    tourne = 300,
    fondu = { defaut = 0.15 },
    camera = { haut = 110, recul = 430, dessus = 70 },
    portee_visee = 650, cone_visee = 60,

    loco = { idle = "idle", course = "course", chute = "chute", atterrissage = "atterrissage", son_atterrissage = { "s_hit_s_p400.wav" },
             pas = { 4 / 30, 16 / 30 }, son_pas = "s_hit_s.wav", niveau_pas = 80 },

    apparition = { seq = "entree", t_lanceur = 0.42, decalage = 3 / 30, anim_lanceur = "arkaia_matatabi_souris_lancer", vitesse_lanceur = 0.65 },

    substitut = { apparition = "idle" },
    croissance = { duree = 0.65, echelle_min = 0.09 },
    retrait = { duree = 0.6, echelle_min = 0.15 },
    sauts = { sur_place = "saut", avant = "saut", recharge = 1.2 },

    combo = { "m1_1" },
    combo_suite = {
        m1_1 = "m1_2",
        m1_2 = function(c)
            if c.branche_forcee ~= nil then return c.branche_forcee end
            local p = c.ply
            if p:KeyDown(IN_FORWARD) or p:KeyDown(IN_BACK) or p:KeyDown(IN_MOVELEFT) or p:KeyDown(IN_MOVERIGHT) then return "m1_3b" end
            return "m1_3"
        end,
        m1_3 = function(c) return SansPfxCommun() and "m1_4c" or "m1_4" end,
    },
    techniques = { secondaire = "projection", special = "orbe" },
    recharges = { projection = 5, orbe = 3 },     -- une sphere toutes les 3 s (Toshi, 27/11/2026)
    actions = {

        entree = { anim = "skl2", gel = true, elans = { { 12 / 30, 23 / 30, 260, nil, 45 } },
                   evenements = { { 31 / 30, function(c) E.FORMES[C].Entree(c) end } } },

        m1_1 = { action = 9 / 30, gel = true, elans = { { 0, 3 / 30, 204, nil, 150 } },
                 boites = { { 7 / 30, 8 / 30 + 0.02, reaction = "dmf0",
                              centres = { { 203.6, 22.6, "m1_1", 27.1 }, { 158.3, 22.6, "m1_1", 27.1 }, { 108.6, 22.6, "m1_1", 36.2 } } } } },

        m1_2 = { action = 18 / 30, gel = true, elans = { { 3 / 30, 6 / 30, 679, nil, 120 }, { 6 / 30, 14 / 30, 407, nil, 120 } },
                 boites = { { 15 / 30, 17 / 30 + 0.02, reaction = "col4", rayon = 40.7,
                              centres = { { 104.1, 4.5, "m1_2" }, { 104.1, 54.3, "m1_2" }, { 104.1, 104.1, "m1_2" }, { 104.1, 153.8, "m1_2" } } } },
                 evenements = { { 15 / 30, function(c, a) c:Fx(FX.atk01, { pos = c.ply:GetPos(), ang = Angle(0, a.lacet or c.lacet, 0), duree = 1.2, libre = true }) end } } },

        m1_3 = { action = 12 / 30, gel = true, elans = { { 4 / 30, 8 / 30, 543, nil, 140, true } }, pfx_force = 1.4, sans_pfx_commun = SansPfxCommun,
                 boites = { { 9 / 30, 11 / 30 + 0.02, reaction = "prise", rayon = 40.7, sans_impact = true, centres = { { 144.8, 45.2, "m1_3" } },
                              SurTouche = function(c, e)
                                  c.prise_combo = { e = e, t = CurTime() }
                                  E.FORMES[C].Croc(c, e, false)
                                  E.FORMES[C].Tenir(c, e, "m1_3")
                              end } } },

        m1_4 = { action = 18 / 30, gel = true, pfx_force = 1.6, touches = { { 16 / 30, 1 / 30 + 0.02 } }, segment = { COL.neck, COL.head }, rayon = 45.2,
                 reaction = "col3",

                 evenements = { { 0, function(c, a) E.FORMES[C].TenirAtk03(c, a) end }, { 16 / 30, function(c, a)
                     local p = c.prise_combo
                     c.prise_combo = nil
                     if p and IsValid(p.e) then E.FORMES[C].Lacher(p.e, "rise") end
                     if p and IsValid(p.e) and CurTime() - p.t < 2 then
                         if E.Forme.Frapper(c, p.e, c.cfg.degats.m1_4, "m1_4_1_" .. math.floor(a.t0 * 100), "col3") then
                             E.FORMES[C].SurTouche(c, p.e, "m1_4", 1, (p.e:WorldSpaceCenter() - c.ply:GetPos()):GetNormalized())
                         end
                     end
                 end } } },

        m1_4c = { anim = "m1_3", action = 18 / 30, gel = true, sans_pfx_commun = SansPfxCommun, elans = { { 4 / 30, 8 / 30, 543, nil, 140, true } },
                  boites = { { 9 / 30, 11 / 30 + 0.02, reaction = "col3", rayon = 40.7, centres = { { 144.8, 45.2, "m1_4" } } } } },

        m1_3b = { anim = "m1_3", action = 12 / 30, gel = true, pfx_force = 1.4, sans_pfx_commun = SansPfxCommun, elans = { { 4 / 30, 8 / 30, 543, nil, 140, true } },
                  boites = { { 9 / 30, 11 / 30 + 0.02, reaction = "sta0", rayon = 45.2, centres = { { 149.3, 40.7, "m1_3b" } } } } },

        projection = { gel = true, elans = { { 3 / 30, 14 / 30, 1629, nil, 50, true } },
                       boites = { { 17 / 30, 17 / 30 + 0.04, reaction = "sta0", rayon = 45.2, cylindre = true, sans_impact = true,
                                    centres = { { 46.1, 0, "proj_prise" } }, SurTouche = function(c, e)

                                        if not E.FORMES[C].PriseActive() then E.FORMES[C].ProjNote(c, e) return end
                                        if not E.Immobiliser(e, 15 / 30, c.ply, c.jid) then return end
                                        E.FORMES[C].Tenir(c, e, "projection")
                                    end },
                                  { 31 / 30, 32 / 30 + 0.02, reaction = "sdg0", rayon = 27.1, centres = { { 46.1, 0, "proj" } } } },

                       evenements = { { 30 / 30, function(c) E.FORMES[C].LacherTous(c, "projection", "slam") end },
                                      { 31 / 30, function(c, a) E.FORMES[C].ProjFrappe(c, a) end } } },

        orbe = { anim = "skl1_2", gel = true, sans_visee = true, evenements = {
            { 0, function(c, a) E.FORMES[C].OrbeCharge(c, a) end },
            { 12 / 30, function(c) E.FORMES[C].OrbeTir(c) end } } },
        saut = { elan = { 0.05, 0.45, 300, 380 } },
    },

    sons_seq = {
        m1_1 = { { 1 / 30, "s_pl_se_swing_midium_00_p400.wav" } },
        m1_2 = { { 18 / 30, "s_hit_s.wav" } },

        m1_3 = { { 2 / 30, "s_pl_se_swing_midium_02.wav" } },
        m1_3b = { { 2 / 30, "s_pl_se_swing_midium_02.wav" } },
        m1_4 = { { 10 / 30, "s_pl_se_swing_large_01.wav" } },
        m1_4c = { { 2 / 30, "s_pl_se_swing_large_01.wav" } },
        projection = { { 3 / 30, "s_pl_se_swing_large_01.wav" }, { 17 / 30, "s_pl_se_swing_midium_00.wav" } },
        orbe = { { 1 / 30, "s_pl_se_housenka.wav" }, { 10 / 30, "s_pl_se_gatsuga_hit_m2400.wav" } },
        apparition = { { 0, "s_pl_se_throw_fire_00.wav" } },

        entree = { { 12 / 30, "s_pl_se_swing_large_01.wav" } },
    },

    -- cris du demon : un par action au plus toutes les ecart_attaques secondes, grognements entre deux actions
    cris = {
        transformation = { "s_cri_eclosion.wav" },
        attaques = {
            m1_1 = { "s_feule_1.wav", "s_feule_2.wav" }, m1_2 = { "s_feule_3.wav", "s_feule_4.wav" },
            m1_3 = { "s_feule_1.wav", "s_feule_4.wav" }, m1_3b = { "s_feule_2.wav", "s_feule_3.wav" },
            m1_4 = { "s_rugit_1.wav", "s_rugit_2.wav" }, m1_4c = { "s_rugit_1.wav", "s_rugit_2.wav" },
            projection = { "s_rugit_2.wav" }, orbe = { "s_rugit_1.wav" },
        },
        ecart_attaques = 1.2,
        idle = { "s_grogne_1.wav", "s_grogne_2.wav", "s_grogne_3.wav" }, idle_pause = { 6, 10 }, niveau_idle = 92,
        retour = { "s_cri_retour.wav" }, niveau = 110,
    },
    commun = {
        rayon_segment = 70,
        pv = 50000,
        orbe_vitesse = 2600,
        orbe_rayon = 45.2,
        orbe_visee = 30000,
        entree_zone = 520,
        entree_recul = 1400, entree_haut = 520, entree_etourdi = 1.6,

        entree_recul_joueur = 340, entree_haut_joueur = 400,
        entree_degats = 500,
        orbe_zone = 160,
    },

    niveaux = {},
}
do
    local BASE = { m1_1 = 52, m1_2 = 52, m1_3 = 0, m1_4 = 52, m1_3b = 52, proj_prise = 39, proj = 52, orbe = 169 }
    local NIV = { { 160, 120, 450 }, { 167, 115, 495 }, { 175, 110, 540 }, { 182, 105, 585 }, { 190, 100, 630 } }
    for i, n in ipairs(NIV) do
        local k = 1 + 0.1 * (i - 1)
        local dg = {}
        for cle, v in pairs(BASE) do dg[cle] = math.Round(v * k) end
        D.niveaux[i] = { chakra = n[1], recharge = n[2], duree_forme = 0, plafond = n[3], degats = dg }
    end
end

if CLIENT then
    local NIBI = {

        ressort = { elasticite = 0.7, raideur = 0.15, mouvement = 1.0, pas = 1 / 30, gravite = 0 },

        queues_cles = { garde = true, fin = true },

        ondulation = { arc_pas = 6, lat_pas = 12, amp0 = 4, amp_pas = 2, dephasage = 0.65,
                       omega = { 2 * math.pi / 1.05, 2 * math.pi / 1.25 }, phase = { 0, 2.2 } },
        chaines = { { "r tail01", "r tail02", "r tail03", "r tail04", "r tail05", "r tail06", "r tail07" },
                    { "l tail01", "l tail02", "l tail03", "l tail04", "l tail05", "l tail06", "l tail07" } },

        ambiante = Vector(0.136, 0.327, 0.482),
        directe = Vector(1.048, 1.176, 0.389),
    }
    E.NIBI_RENDU = NIBI
    local LUM = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = NIBI.directe, dir = Vector(0, 0, -1) } }

    NIBI.ecran = { 26, 26 }
    NIBI.teinte = { 255, 255, 255 }
    local DOS = "slayn/arkaia/arkaia_matatabi/nibi/arkaia_matatabi_nibi_"
    local MAT_ECRAN = Material(DOS .. "ecran")
    local MASQUES = { { "_body_1", DOS .. "masque_tatouage" }, { "_eff00", DOS .. "masque_vide" }, { "_coque", DOS .. "masque_vide" },
                      { "", DOS .. "masque_plein" } }
    local function Masques(ent)
        if ent.ArkNibiMasques then return ent.ArkNibiMasques end
        local t = {}
        for i, nom in ipairs(ent:GetMaterials() or {}) do
            for _, m in ipairs(MASQUES) do
                if m[1] == "" or string.find(nom, m[1], 1, true) then t[i - 1] = m[2] break end
            end
        end
        ent.ArkNibiMasques = t
        return t
    end
    local function Dessiner(self, flags)
        local A = NIBI.ambiante
        local f, r = EyeVector(), EyeAngles():Right()
        local d = LUM[1].dir
        d.x, d.y, d.z = f.x * 0.35 + r.x * 0.5, f.y * 0.35 + r.y * 0.5, -0.8
        d:Normalize()
        LUM[1].color = NIBI.directe
        local ecran = bit.band(flags or 0, bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SHADOWTEXTURE or 0)) == 0
        if ecran then
            render.ClearStencil()
            render.SetStencilEnable(true)
            render.SetStencilWriteMask(255) render.SetStencilTestMask(255) render.SetStencilReferenceValue(1)
            render.SetStencilCompareFunction(STENCIL_ALWAYS) render.SetStencilPassOperation(STENCIL_REPLACE)
            render.SetStencilFailOperation(STENCIL_KEEP) render.SetStencilZFailOperation(STENCIL_KEEP)
        end
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(A.x, A.y, A.z)
        render.SetLocalModelLights(LUM)
        self:DrawModel(flags)
        render.SetLocalModelLights()
        render.SuppressEngineLighting(false)
        if ecran then
            render.SetStencilReferenceValue(0)
            render.OverrideColorWriteEnable(true, false)
            for i, mat in pairs(Masques(self)) do self:SetSubMaterial(i, mat) end
            self:DrawModel(flags)
            self:SetSubMaterial()
            render.OverrideColorWriteEnable(false, false)
            render.SetStencilReferenceValue(1)
            render.SetStencilCompareFunction(STENCIL_EQUAL) render.SetStencilPassOperation(STENCIL_KEEP)
            local w, h = ScrW(), ScrH()
            cam.Start2D()
            surface.SetMaterial(MAT_ECRAN)
            local tc = NIBI.teinte
            surface.SetDrawColor(tc[1], tc[2], tc[3], NIBI.ecran[1])
            surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, 5, 5)
            surface.SetDrawColor(tc[1], tc[2], tc[3], NIBI.ecran[2])
            surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, 3, 3)
            cam.End2D()
            render.SetStencilEnable(false)
        end
    end
    E.NibiDessiner = Dessiner

    local MR, MN, MT = Matrix(), Matrix(), Matrix()
    local VA, VS, VD, SA, UP = Vector(), Vector(), Vector(), Vector(), Vector()
    local function Tourner(Mb, a, s, pos)
        local la, ls = a:Length(), s:Length()
        if la < 1e-4 or ls < 1e-4 then Mb:SetTranslation(pos) return Mb end
        local ax, ay, az = a.x / la, a.y / la, a.z / la
        local sx, sy, sz = s.x / ls, s.y / ls, s.z / ls
        local cx, cy, cz = ay * sz - az * sy, az * sx - ax * sz, ax * sy - ay * sx
        local c = ax * sx + ay * sy + az * sz
        local k = 1 / (1 + math.max(c, -0.9999))
        MR:SetField(1, 1, c + cx * cx * k)  MR:SetField(1, 2, cx * cy * k - cz) MR:SetField(1, 3, cx * cz * k + cy)
        MR:SetField(2, 1, cx * cy * k + cz) MR:SetField(2, 2, c + cy * cy * k)  MR:SetField(2, 3, cy * cz * k - cx)
        MR:SetField(3, 1, cx * cz * k - cy) MR:SetField(3, 2, cy * cz * k + cx) MR:SetField(3, 3, c + cz * cz * k)
        MR:SetTranslation(vector_origin)
        MT:Set(Mb)
        MT:SetTranslation(vector_origin)
        MN:Set(MR)
        MN:Mul(MT)
        MN:SetTranslation(pos)
        return MN
    end

    function D.ConstruireOs(cs, m)
        local R = m.ressorts
        if not R then
            R = { ids = {}, x = {}, v = {}, L = {}, d = {}, ad = {}, t = CurTime(), reste = 0, img = -1 }
            for c, noms in ipairs(NIBI.chaines) do
                R.ids[c], R.x[c], R.v[c], R.L[c], R.d[c], R.ad[c] = {}, {}, {}, {}, {}, {}
                for i, n in ipairs(noms) do R.ids[c][i] = cs:LookupBone(n) or -1 end
            end
            m.ressorts = R
        end
        local P = NIBI.ressort
        local nouvelle = R.img ~= FrameNumber()
        R.img = FrameNumber()
        local pas = 0
        if nouvelle then
            local t = CurTime()
            R.reste = math.min(R.reste + (t - R.t), 0.25)
            R.t = t
            pas = math.floor(R.reste / P.pas)
            R.reste = R.reste - pas * P.pas
        end
        local anim, ap = R.anim or {}, R.ap or {}
        R.anim, R.ap = anim, ap
        for c, ids in ipairs(R.ids) do
            local X, V, L = R.x[c], R.v[c], R.L[c]
            local ok, n = true, #ids
            for i = 1, n do
                local id = ids[i]
                local M = id >= 0 and cs:GetBoneMatrix(id)
                if not M then ok = false break end
                anim[i] = M
                ap[i] = ap[i] or Vector()
                ap[i]:Set(M:GetTranslation())
            end
            if ok then
                local Dd, AD = R.d[c], R.ad[c]
                if not X[1] then
                    for i = 1, n do X[i] = Vector() X[i]:Set(ap[i]) V[i] = Vector() Dd[i] = Vector() AD[i] = Vector() end
                    for i = 2, n do
                        L[i] = X[i]:Distance(X[i - 1])
                        Dd[i]:Set(ap[i]) Dd[i]:Sub(ap[i - 1]) Dd[i]:Normalize()
                    end
                end
                for i = 2, n do
                    AD[i]:Set(ap[i]) AD[i]:Sub(ap[i - 1])
                    L[i] = AD[i]:Length()
                    AD[i]:Normalize()
                end
                local kr = P.raideur * P.mouvement
                local cles = m.seq and NIBI.queues_cles[m.seq]
                for _ = 1, pas do
                    if c == 1 then R.ts = (R.ts or 0) + P.pas end
                    for i = 2, n do

                        if i == 2 then VD:Set(AD[2])
                        elseif cles then VD:Set(Dd[i - 1]) VD:Add(AD[i]) VD:Sub(AD[i - 1]) VD:Normalize()
                        else VD:Set(Dd[i - 1]) end
                        if i >= 3 then

                            local O = NIBI.ondulation
                            SA.x, SA.y, SA.z = VD.y, -VD.x, 0
                            if SA:LengthSqr() < 1e-4 then SA:Set(cs:GetRight()) end
                            SA:Normalize()
                            UP.x = SA.y * VD.z - SA.z * VD.y
                            UP.y = SA.z * VD.x - SA.x * VD.z
                            UP.z = SA.x * VD.y - SA.y * VD.x
                            UP:Normalize()
                            local k = i - 3
                            local ph = R.ts * O.omega[c] - k * O.dephasage + O.phase[c]
                            local amp = math.rad(O.amp0 + O.amp_pas * k)
                            local b = math.rad(O.arc_pas)
                            VD:Mul(math.cos(b)) UP:Mul(-math.sin(b) + math.tan(amp * 0.6) * math.cos(ph + 1.57)) VD:Add(UP)
                            SA:Mul(math.tan(amp) * math.sin(ph)) VD:Add(SA)

                            local dr = cs:GetRight()
                            local sg = ((ap[1].x - cs:GetPos().x) * dr.x + (ap[1].y - cs:GetPos().y) * dr.y) >= 0 and 1 or -1
                            local tl = math.tan(math.rad(O.lat_pas)) * sg
                            VD.x, VD.y = VD.x + dr.x * tl, VD.y + dr.y * tl
                            VD:Normalize()
                        end

                        VD:Sub(Dd[i])
                        VD:Mul(kr)
                        VD.z = VD.z - P.gravite
                        local v = V[i]
                        v:Mul(P.elasticite)
                        v:Add(VD)
                        Dd[i]:Add(v)
                        Dd[i]:Normalize()
                    end
                end
                X[1]:Set(ap[1])

                local sol = cs:GetPos().z + 6
                for i = 2, n do
                    X[i]:Set(Dd[i]) X[i]:Mul(L[i]) X[i]:Add(X[i - 1])
                    if X[i].z < sol then
                        X[i].z = sol
                        Dd[i]:Set(X[i]) Dd[i]:Sub(X[i - 1]) Dd[i]:Normalize()
                        X[i]:Set(Dd[i]) X[i]:Mul(L[i]) X[i]:Add(X[i - 1])
                        if V[i].z < 0 then V[i].z = 0 end
                    end
                end
                for i = 1, n do
                    local j = math.min(i + 1, n)
                    local k = j == i and i - 1 or i
                    VA:Set(ap[j]) VA:Sub(ap[k])
                    VS:Set(X[j]) VS:Sub(X[k])
                    cs:SetBoneMatrix(ids[i], Tourner(anim[i], VA, VS, X[i]))
                end
            end
        end
        if m.criT0 and D.CriOs then D.CriOs(cs, m) end
    end

    E.NibiConstruireOs = D.ConstruireOs

    NIBI.os_B = { "spine", "spine1", "neck", "head", "l upperarm", "r upperarm", "pelvis", "r tail03", "l tail03", "r tail05", "l tail05" }
    function E.NibiFlammesSysteme(k)
        return "arkaia_matatabi_nibi_flammes_k" .. string.format("%02d", math.Round((k or D.echelle or 1) * 10))
    end

    function E.NibiVariante(cs, _, k)
        local st = cs.ArkNibiVar
        if not st then
            st = { ps = {}, ids = {} }
            cs.ArkNibiVar = st
            local bg = cs:FindBodygroupByName("coque")
            if bg and bg >= 0 then cs:SetBodygroup(bg, 0) end
        end
        local sys = E.NibiFlammesSysteme(k)
        if st.sys ~= sys then
            for _, ps in ipairs(st.ps) do if IsValid(ps) then ps:StopEmission(false, true) end end
            st.ps, st.ids, st.sys = {}, {}, sys
            for _, n in ipairs(NIBI.os_B) do
                local id = cs:LookupBone(n)
                local ps = id and CreateParticleSystem(cs, sys, PATTACH_CUSTOMORIGIN)
                if ps then st.ps[#st.ps + 1] = ps st.ids[#st.ids + 1] = id end
            end
        end
        for i, ps in ipairs(st.ps) do
            local M = cs:GetBoneMatrix(st.ids[i])
            if M and IsValid(ps) then ps:SetControlPoint(0, M:GetTranslation()) end
        end
    end
    function E.NibiVarianteFin(cs)
        local st = IsValid(cs) and cs.ArkNibiVar
        if st then for _, ps in ipairs(st.ps) do if IsValid(ps) then ps:StopEmission(false, true) end end cs.ArkNibiVar = nil end
    end

    function D.SurModeleClient(ply, m, cs, seq, cyc)
        if cs.RenderOverride ~= Dessiner then cs.RenderOverride = Dessiner end
        if D.CriSurModele then D.CriSurModele(ply, m) end
        if not m.nait then E.NibiVariante(cs) end
    end

    D.SurRetraitClient = E.NibiVarianteFin
end

-- Joueurs dont `ArkNibiTenu` a ete mis a vrai par Poser (19/12/2026). Le crochet SetupMove plus bas lisait ce NW2 pour
-- CHAQUE commande de CHAQUE joueur (~2 700 lectures par seconde a 90 joueurs), alors qu'il n'est jamais vrai avec
-- `ark_nibi_morsure_prise 0` (defaut). Seul Poser l'ecrit a vrai : ce miroir contient donc toujours au moins les joueurs
-- tenus, et le NW2 est relu derriere lui (la Chastiefol le remet a faux sans toucher au miroir). Meme reponse.
local TENU_LUA = setmetatable({}, { __mode = "k" })
if SERVER then
    for _, p in ipairs(player.GetAll()) do   -- rechargement du fichier pendant une prise
        if p:GetNW2Bool("ArkNibiTenu", false) then TENU_LUA[p] = true end
    end
end

if SERVER then

    local cvPrise = CreateConVar("ark_nibi_morsure_prise", "0", FCVAR_NONE, "Nibi S : 1 = prise a la gueule (ancien comportement), 0 = simple coup de croc", 0, 1)

    local cvCriV5 = CreateConVar("ark_matatabi_cri_v5", "0", FCVAR_NONE, "Nibi S : 1 = pic du cri a l'eclosion, 2 = fichier entier a l'eclosion, 0 = aucun cri", 0, 2)

    local cvRugissement = CreateConVar("ark_matatabi_rugissement", "0", FCVAR_NONE, "Nibi S : 1 = entree avec rugissement, 0 = entree v4 a l'identique", 0, 1)
    util.AddNetworkString("ArkMatatabi_NibiCri")
    local CRI_ONDES = { { 0, "_onde_fort" }, { 0.30, "_onde" }, { 0.60, "_onde" }, { 0.80, "_onde" }, { 1.20, "_onde" } }

    function D.Rugir(c)
        net.Start("ArkMatatabi_NibiCri")
            net.WriteEntity(c.ply)
        net.Broadcast()
        local suf = string.format("_k%02d", math.Round((D.echelle or 1) * 10))
        for _, o in ipairs(CRI_ONDES) do
            timer.Simple(o[1], function()
                if not IsValid(c.ply) or c.fini then return end
                E.FxLibre("arkaia_matatabi_nibi_cri" .. o[2] .. suf, c.ply:GetPos(), angle_zero, 1.4, 1)
            end)
        end
        c:Journal("RUGISSEMENT pic a l'eclosion")
    end
    function D.PriseActive() return cvPrise:GetBool() end
    util.AddNetworkString("ArkMatatabi_NibiCroc")
    function D.SurDebut(c)

        c:Son("s_pl_se_throw_fire_00.wav", c.ply, 95)

        if cvRugissement:GetBool() and cvCriV5:GetInt() == 1 then D.Crier(c, { "s_nibi_cri_v5_a_pic.wav" }) end

    end
    function D.SurApparition(c)

        if ARK_POSTFX and ARK_POSTFX.Declencher then

            pcall(ARK_POSTFX.Declencher, "grande_invocation", c.ply:GetPos() + Vector(0, 0, 90), 3500, nil, { couleur = Color(70, 150, 255) })
        end

        E.Forme.SonPos(c, "s_lfe.wav", c.ply:GetPos() + Vector(0, 0, 90), 110)
        c:Fx(FX.aura, { pos = c.ply:GetPos(), ang = Angle(0, c.lacet, 0), duree = 1.5, libre = true })

        c:Fx(FX.e_eclosion, { pos = c.ply:GetPos() + Vector(0, 0, 180), ang = Angle(0, c.lacet, 0), duree = 1.0, libre = true })
        D.Crier(c, (cvRugissement:GetBool() and cvCriV5:GetInt() == 2) and { "s_nibi_cri_v5_a.wav" } or D.cris.transformation)
        if cvRugissement:GetBool() then D.Rugir(c) end
    end

    function D.Crier(c, liste, niveau)
        if not liste or #liste == 0 then return end
        E.Forme.Son(c, liste[math.random(#liste)], c.ply, niveau or D.cris.niveau or 100)
    end
    function D.SurJouer(c, seq)
        local L = D.cris.attaques[seq]
        if not L or (c.criAttaque or 0) > CurTime() then return end
        c.criAttaque = CurTime() + (D.cris.ecart_attaques or 0)
        D.Crier(c, L)
    end
    function D.SurPas(c, t)
        local L = D.cris.idle
        if #L == 0 or c.action then c.criIdle = nil return end
        if not c.criIdle then c.criIdle = t + math.Rand(D.cris.idle_pause[1], D.cris.idle_pause[2]) return end
        if t >= c.criIdle then c.criIdle = nil D.Crier(c, L, D.cris.niveau_idle) end
    end

    local ROCHES = { { -25, 1000, "e_roches_k55", 0.02 }, { -60, 1000, "e_roches_k55", 0.09 }, { -100, 1000, "e_roches_k66", 0 },
                     { -150, 1100, "e_roches_k43", 0.05 }, { 150, 1150, "e_roches_k43", 0.11 },
                     { 130, 1300, "e_roches_k43", 0.07 } }

    function D.Entree(c)
        local S = E.Forme
        local cfg, ply = c.cfg, c.ply
        local sol = S.Sol(S.Point(c, 55, 0), player.GetAll())
        local lacet = (c.action and c.action.lacet) or c.lacet
        local yaw = Angle(0, lacet, 0)
        c:Fx(FX.e_explosion, { pos = sol, ang = yaw, duree = 4.0, libre = true })
        for _, r in ipairs(ROCHES) do
            local a = Angle(0, lacet + r[1], 0)

            local p = S.Sol(sol + a:Forward() * r[2] + Vector(0, 0, 200), player.GetAll()) + Vector(0, 0, 8)
            timer.Simple(r[4], function() E.FxLibre(FX[r[3]], p, a, 3.0, 1) end)
        end

        S.SonPos(c, "s_nibi_entree_boom.wav", sol, 140)

        if ARK_POSTFX and ARK_POSTFX.Declencher then ARK_POSTFX.Declencher("atterrissage_geant", sol, 4000, nil, { force = 1, couleur = Color(70, 150, 255) }) end
        local n = 0
        for _, e in ipairs(c:Cibles(sol + Vector(0, 0, 40), cfg.entree_zone)) do

            local j = e:IsPlayer()
            if c:Toucher(e, { degats = cfg.entree_degats or 0, cle = "entree",
                              recul = j and cfg.entree_recul_joueur or cfg.entree_recul,
                              haut = j and cfg.entree_haut_joueur or cfg.entree_haut, depuis = sol, recul_entier = true }) then
                n = n + 1
                E.QuandAuSol(c, e, j and 2 * cfg.entree_haut_joueur / 600 or 0, function()
                    if e:IsPlayer() and ARK_CC and ARK_CC.Add then ARK_CC.Add(e, "stun", c.jid, cfg.entree_etourdi, ply)
                    elseif E.Immobiliser then E.Immobiliser(e, cfg.entree_etourdi) end
                    D.Reaction(c, e, "sdg2")
                end)
            end
        end
        c:Journal("NIBI_ENTREE explosion r %d : %d cible(s) au sol %.0f %.0f %.0f", cfg.entree_zone, n, sol.x, sol.y, sol.z)
    end
    function D.SurFin(c, pos)

        local chemin = E.CheminSon(C, "s_pl_se_throw_fire_00.wav")
        -- 06/12 nuit : sons de la bete a tous ceux a portee, niveau selon sa taille (sv_moteur.lua, E.SonPortee)
        E.SonPortee(chemin, nil, pos, 95, 100, 1, D.echelle, c.ply)
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
        if D.cris.retour and #D.cris.retour > 0 then
            local cri = E.CheminSon(C, D.cris.retour[math.random(#D.cris.retour)])
            E.SonPortee(cri, nil, pos, D.cris.niveau or 100, 100, 1, D.echelle, c.ply)
            hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), cri, "jouer")
        end
        local k = D.echelle or 1
        E.FxLibre(FX.aura, pos, angle_zero, 1.5, k)
        E.FxLibre(FX.pilier, pos, Angle(0, c.lacet or 0, 0), 1.0, k)
    end

    local CROCS = { m1_3 = true, m1_3b = true, m1_4 = true, m1_4c = true }
    function D.Croc(c, cible, lourd)
        if not IsValid(cible) then return end
        if not D.PriseActive() then D.CrocSimple(c, cible, lourd) return end
        local p = cible:WorldSpaceCenter()
        local dir = p - c.ply:GetPos()
        dir.z = 0
        dir:Normalize()
        c:Fx(ORBE.crocs .. string.format("_k%02d", math.Round((D.echelle or 1) * 10)), { pos = p, ang = dir:Angle(), duree = 2.0, libre = true, cp1 = 1 })
        E.Forme.SonPos(c, "s_pl_se_gatsuga_hit.wav", p, 100)
        E.Forme.SonPos(c, lourd and "s_pl_se_hit_explosion_01.wav" or "s_hit_s.wav", p, 100)
    end
    function D.SurTouche(c, cible, seq, k, dir)
        if IsValid(cible) and CROCS[seq] then D.Croc(c, cible, seq == "m1_4" or seq == "m1_4c") return end
        if IsValid(cible) then
            c:Fx(FX.coup, { pos = cible:WorldSpaceCenter(), ang = dir:Angle(), duree = 1.0, libre = true })

            local lourd = seq == "m1_4" or seq == "projection"
            E.Forme.SonPos(c, lourd and "s_pl_se_gatsuga_hit.wav" or "s_hit_s.wav", cible:WorldSpaceCenter(), 95)
        end
    end

    local VIC = "arkaia_matatabi_nibivic_"
    local VDUREE = { dmf0 = 0.4667, sta0 = 1.4, col4 = 0.9667, col3 = 1.3, sdg0 = 1.6333, sdg2 = 1.9667, dxn0 = 0.5333, prise = 0.4667 }
    local RELEVE = { col4 = true, col3 = true, sdg0 = true, sdg2 = true, prise = true }
    function D.Reaction(c, cible, genre)
        if not D.PriseActive() then

            if genre == "prise" then genre = "sta0" end
            local a = c.action
            if IsValid(cible) and not cible:IsPlayer() and a and CROCS[a.seq] and VDUREE[genre] then D.ReactionPNJ(c, cible, genre) return end
        end
        if not VDUREE[genre] then if E.Reaction then E.Reaction(c, cible, genre) end return end
        if not IsValid(cible) or not cible:IsPlayer() or not cible:Alive() then return end
        if E.Protege(cible, c.ply, c.jid) then return end   -- mode staff, immunise, autre monde... (audit S18-04)
        local cast = cible[E.PREFIXE]
        if cast and not cast.fini then return end
        local jeton = (cible.ArkNibiReac or 0) + 1
        cible.ArkNibiReac = jeton
        local d = VDUREE[genre]
        local total = d + (RELEVE[genre] and VDUREE.dxn0 or 0)
        E.Immobiliser(cible, total, c.ply, c.jid)
        E.EtatAnim(cible, { seq = VIC .. genre, t0 = CurTime(), vitesse = 1, boucle = false, fin = RELEVE[genre] and 0.03 or 0.08,
                            fout = 0.03, haut = false })
        if RELEVE[genre] then
            timer.Simple(d, function()
                if IsValid(cible) and cible.ArkNibiReac == jeton and cible:Alive() then
                    E.EtatAnim(cible, { seq = VIC .. "dxn0", t0 = CurTime(), vitesse = 1, boucle = false, fin = 0, fout = 0.1, haut = false })
                end
            end)
        end
        timer.Simple(total + 0.05, function()
            if not IsValid(cible) or cible.ArkNibiReac ~= jeton then return end
            local s = cible[E.PREFIXE .. "_Etat"]
            if s and s.anim and string.sub(tostring(s.anim.seq), 1, #VIC) == VIC then E.EtatAnim(cible, nil, 0.1) end
        end)
    end

    local GUEULE, BASSIN = ARK_MATATABI_NIBI_GUEULE or {}, ARK_MATATABI_NIBI_PRISE_BASSIN or {}
    local TENUS = {}
    local GRAV = 600
    local function Gueule(c, seq, ta)
        local g = GUEULE[seq]
        if not g or #g == 0 then return nil end
        local f = math.Clamp(ta * 30, 0, #g - 1)
        local i = math.floor(f)
        local a, b = g[i + 1], g[math.min(i + 2, #g)]
        local x = f - i
        local v = Vector(Lerp(x, a[1], b[1]), Lerp(x, a[2], b[2]), Lerp(x, a[3], b[3])) * (D.echelle or 1)
        v:Rotate(Angle(0, c.lacet, 0))

        return c.ply:GetPos() + v, c.lacet + ((x < 0.5) and a[4] or b[4] or 0)
    end
    local function Bassin(img)
        local b = BASSIN[math.Clamp(math.floor(img + 0.5), 0, #BASSIN - 1) + 1]
        return b and Vector(b[1], b[2], b[3]) or Vector(0, 0, 40)
    end
    local function Poser(e, p)
        if e:IsPlayer() then
            TENU_LUA[e] = true
            e:SetNW2Vector("ArkNibiTenuPos", p)
            e:SetNW2Bool("ArkNibiTenu", true)
        else
            e:SetPos(p)
            if e.SetLocalVelocity then e:SetLocalVelocity(vector_origin) end
        end
    end
    local function Liberer(e)
        TENUS[e] = nil
        if IsValid(e) and e:IsPlayer() then TENU_LUA[e] = nil e:SetNW2Bool("ArkNibiTenu", false) end
    end

    local function Degager(e, p, vers)
        local mi, ma = e:OBBMins(), e:OBBMaxs()
        local filtre = function(x) return not (x:IsPlayer() or x:IsNPC() or x:IsNextBot()) end
        local function Sol(q)
            local tr = util.TraceHull({ start = q, endpos = q - Vector(0, 0, 6000), mins = mi, maxs = ma, filter = filtre, mask = MASK_PLAYERSOLID })
            if tr.StartSolid then return nil end
            return tr.HitPos + Vector(0, 0, 2)
        end
        local function Libre(q)
            return not util.TraceHull({ start = q, endpos = q, mins = mi, maxs = ma, filter = filtre, mask = MASK_PLAYERSOLID }).StartSolid
        end
        local s = Sol(p)
        if not s and vers then
            for k = 1, 8 do
                local q = LerpVector(k / 8, p, Vector(vers.x, vers.y, p.z))
                s = Sol(q)
                if s then break end
            end
        end
        s = s or (IsValid(e) and e:GetPos()) or p
        if Libre(s) then return s end
        for _, r in ipairs({ 40, 80, 120, 160, 220 }) do
            for k = 0, 7 do
                local q = s + Angle(0, k * 45, 0):Forward() * r + Vector(0, 0, 8)
                local q2 = Libre(q) and Sol(q + Vector(0, 0, 40))
                if q2 and Libre(q2) then return q2 end
            end
        end
        return s
    end
    local function AnimVictime(e, seq, t0, vitesse, lacet, fout)
        E.EtatAnim(e, { seq = VIC .. seq, t0 = t0 or CurTime(), vitesse = vitesse or 1, boucle = false, fin = 0.05, fout = fout or 0.1,
                        haut = false, lacet = lacet })
    end

    local POINT_CROC = { 159.3, 36.0, 13.3 }

    local RECUL = { leger = { joueur = 800, t = 0.20, pnj = 148, pnj_t = 0.30 }, lourd = { joueur = 1100, t = 0.25, pnj = 247, pnj_t = 0.40 } }
    local RECUL_PNJ_MAX, RECUL_PNJ_FENETRE, RECUL_PNJ_TENUE = 450, 3, 0.25

    local CROC_RETARD_FX, CROC_RETARD_SON = 0.10, 0.15
    local RECULS_PNJ = {}
    local function ReculsPNJTick()
        local t = CurTime()
        for e, r in pairs(RECULS_PNJ) do
            if not IsValid(e) or e:Health() <= 0 or t >= r.t0 + r.duree + RECUL_PNJ_TENUE then
                RECULS_PNJ[e] = nil
            else
                local x = math.min((t - r.t0) / r.duree, 1)
                local voulu = r.p0 + r.dir * (r.dist * (1 - (1 - x) * (1 - x)))
                local haut = Vector(0, 0, 18)
                local mur = util.TraceHull({ start = r.pos + haut, endpos = voulu + haut, mins = e:OBBMins(), maxs = e:OBBMaxs(), mask = MASK_SOLID_BRUSHONLY })
                local sol = util.TraceLine({ start = voulu + Vector(0, 0, 64), endpos = voulu - Vector(0, 0, 256), mask = MASK_SOLID_BRUSHONLY })
                if not mur.Hit and not sol.StartSolid and sol.Hit then
                    voulu.z = sol.HitPos.z + 1
                    r.pos = voulu
                end
                e:SetPos(r.pos)
                e:SetLocalVelocity(vector_origin)
            end
        end
        if next(RECULS_PNJ) == nil then hook.Remove("Tick", "ArkMatatabi_NibiReculPNJ") end
    end
    local function ReculPNJ(c, e, r)
        local t = CurTime()
        local cumul = e.ArkNibiReculCumul
        if not cumul or t - cumul.t > RECUL_PNJ_FENETRE then cumul = { t = t, d = 0 } end
        local dist = math.min(r.pnj, RECUL_PNJ_MAX - cumul.d)
        cumul.t, cumul.d = t, cumul.d + math.max(dist, 0)
        e.ArkNibiReculCumul = cumul
        if dist <= 0 then return end
        local dir = e:GetPos() - c.ply:GetPos()
        dir.z = 0
        if dir:LengthSqr() < 1 then dir = c.ply:GetForward() dir.z = 0 end
        dir:Normalize()
        RECULS_PNJ[e] = { t0 = t, duree = r.pnj_t, dist = dist, dir = dir, p0 = e:GetPos(), pos = e:GetPos() }
        hook.Add("Tick", "ArkMatatabi_NibiReculPNJ", ReculsPNJTick)
        c:Journal("RECUL_PNJ %d : %.0f u en %.2f s (cumul %.0f u)", e:EntIndex(), dist, r.pnj_t, cumul.d)
    end
    local PFX_RAYON = 2600
    local function PfxCroc(c, p, lourd)
        local force = lourd and 1.25 or 1
        for _, h in ipairs(player.GetHumans()) do
            local d = h:GetPos():Distance(p)
            if h == c.ply or d <= PFX_RAYON then
                net.Start("ArkMatatabi_NibiCroc")
                    net.WriteVector(p)
                    net.WriteFloat(h == c.ply and force or force * (1 - 0.6 * d / PFX_RAYON))
                    net.WriteBool(h == c.ply)
                net.Send(h)
            end
        end
    end
    function D.CrocSimple(c, cible, lourd)
        local a = c.action
        local cast = cible[E.PREFIXE]
        if not (cast and not cast.fini) and not (cible:IsPlayer() and E.FormeDe and E.FormeDe(cible)) then
            local r = lourd and RECUL.lourd or RECUL.leger
            local j = cible:IsPlayer()
            local cle = "croc_recul_" .. ((a and a.seq) or "?") .. "_" .. math.floor(((a and a.t0) or CurTime()) * 100)
            if c:Toucher(cible, { degats = 0, cle = cle, recul = j and r.joueur or 0, haut = 0, recul_entier = j }) then
                if j then
                    local rc = cible[E.PREFIXE .. "_Recul"]
                    if rc then rc.fin = CurTime() + r.t end
                else
                    ReculPNJ(c, cible, r)
                end
            end
        end

        if a then
            if a.croc then return end
            a.croc = true
        end
        local p = E.Forme.Point(c, POINT_CROC[1], POINT_CROC[2], POINT_CROC[3])
        local ang = Angle(0, (a and a.lacet) or c.lacet, 0)
        local suf = string.format("_k%02d", math.Round((D.echelle or 1) * 10))
        timer.Simple(CROC_RETARD_FX, function()
            if not IsValid(c.ply) then return end
            for _, nom in ipairs(CROC_FX) do c:Fx(nom .. suf, { pos = p, ang = ang, duree = 2.0, libre = true, cp1 = 1 }) end
        end)
        timer.Simple(CROC_RETARD_SON, function()
            E.Forme.SonPos(c, "s_pl_se_gatsuga_hit.wav", p, 100)
            E.Forme.SonPos(c, lourd and "s_pl_se_hit_explosion_01.wav" or "s_hit_s.wav", p, 100)
        end)
        PfxCroc(c, p, lourd)
        c:Journal("CROC %s point %.0f %.0f %.0f (cible a %.0f u)", (a and a.seq) or "?", p.x, p.y, p.z, p:Distance(cible:WorldSpaceCenter()))
    end

    function D.ReactionPNJ(c, e, genre)
        if e:Health() <= 0 then return end
        local jeton = (e.ArkNibiReac or 0) + 1
        e.ArkNibiReac = jeton
        local d = VDUREE[genre]
        local total = d + (RELEVE[genre] and VDUREE.dxn0 or 0)
        local v = c.ply:GetPos() - e:GetPos()
        v.z = 0
        local lacet = v:LengthSqr() > 1 and v:Angle().y or nil
        AnimVictime(e, genre, CurTime(), 1, lacet, 0.1)
        if RELEVE[genre] then
            timer.Simple(d, function()
                if IsValid(e) and e.ArkNibiReac == jeton and e:Health() > 0 then AnimVictime(e, "dxn0", CurTime(), 1, lacet, 0.1) end
            end)
        end
        timer.Simple(total + 0.05, function()
            if not IsValid(e) or e.ArkNibiReac ~= jeton then return end
            local s = e[E.PREFIXE .. "_Etat"]
            if s and s.anim and string.sub(tostring(s.anim.seq), 1, #VIC) == VIC then E.EtatAnim(e, nil, 0.1) end
        end)
    end

    function D.ProjNote(c, e)
        local a = c.action
        if not a then return end
        a.proj_cibles = a.proj_cibles or {}
        a.proj_cibles[#a.proj_cibles + 1] = e
    end
    function D.ProjFrappe(c, a)
        if not a.proj_cibles then return end
        local cle = "projection_b2_" .. math.floor(a.t0 * 100)
        for _, e in ipairs(a.proj_cibles) do
            if IsValid(e) and (e:GetPos() - c.ply:GetPos()):Length2D() <= 900 and E.Forme.Frapper(c, e, c.cfg.degats.proj, cle, "sdg0") then
                D.SurTouche(c, e, "projection", 2, (e:WorldSpaceCenter() - c.ply:GetPos()):GetNormalized())
            end
        end
    end
    function D.Tenir(c, e, seq)
        if not D.PriseActive() then return end
        if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then return end
        if e:IsPlayer() and E.FormeDe and E.FormeDe(e) then return end
        if E.Protege(e, c.ply, c.jid) then return end   -- un joueur protege n'est pas pris dans la gueule (audit S18-04)
        local cast = e[E.PREFIXE]
        if cast and not cast.fini then return end
        local a = c.action
        local lac = (a and a.lacet) or c.lacet

        local _, lg = Gueule(c, a and a.seq or seq, a and (CurTime() - a.t0) or 0)
        local t = { c = c, seq = seq, mode = "tenu", t = CurTime(), p_init = e:GetPos(), lacet = lg or (lac + 90) }
        TENUS[e] = t
        if seq ~= "projection" then

            e.ArkNibiReac = (e.ArkNibiReac or 0) + 1
            t.anim = { seq = "prise", t0 = CurTime(), v = 0 }
            AnimVictime(e, "prise", CurTime(), 0, t.lacet, 0.05)
        end
        c:Journal("PRISE %s : %s tenu(e) a la gueule", seq, e:IsPlayer() and e:Nick() or e:GetClass())
    end

    function D.TenirAtk03(c, a)
        for e, t in pairs(TENUS) do
            if t.c == c and t.mode == "tenu" and t.seq ~= "projection" and IsValid(e) then
                t.seq = "m1_4"
                t.anim = { seq = "prise", t0 = a.t0, v = 1 }
                AnimVictime(e, "prise", a.t0, 1, t.lacet, 0.05)
            end
        end
    end

    function D.Lacher(e, genre)
        local t = TENUS[e]
        if not t or t.mode ~= "tenu" or not IsValid(e) then return end
        local c = t.c
        local p0 = e:IsPlayer() and e:GetNW2Vector("ArkNibiTenuPos", e:GetPos()) or e:GetPos()
        local vers = IsValid(c.ply) and c.ply:GetPos() or nil
        local sol = Degager(e, p0, vers)
        local h = math.max(p0.z - sol.z, 0)
        t.mode, t.genre, t.p0, t.sol, t.t0 = "chute", genre, p0, sol, CurTime()
        t.d = genre == "slam" and 0.06 or math.Clamp(math.sqrt(2 * h / GRAV), 0.05, 2.5)
        if genre == "rise" then

            timer.Simple(0, function()
                if not IsValid(e) or TENUS[e] ~= t then return end
                e.ArkNibiReac = (e.ArkNibiReac or 0) + 1
                t.col3 = CurTime()
                AnimVictime(e, "col3", CurTime(), 1, t.lacet, 0.1)
            end)
        elseif genre == "dxn0" and e:IsPlayer() then
            E.Immobiliser(e, t.d + VDUREE.dxn0)
        end
        if c.Journal then c:Journal("LACHER %s %s : %.0f u de chute en %.2f s, sol %.0f %.0f %.0f", genre, e:IsPlayer() and e:Nick() or e:GetClass(), h, t.d, sol.x, sol.y, sol.z) end
    end
    function D.LacherTous(c, seq, genre)
        for e, t in pairs(TENUS) do if t.c == c and t.seq == seq then D.Lacher(e, genre) end end
    end
    local function Atterrir(e, t)
        Liberer(e)
        if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then return end
        if e:IsPlayer() then e:SetPos(t.sol) e:SetVelocity(-e:GetVelocity()) else e:SetPos(t.sol) end
        if t.genre == "slam" then return end

        local jeton = (e.ArkNibiReac or 0) + 1
        e.ArkNibiReac = jeton
        if e:IsPlayer() then E.Immobiliser(e, VDUREE.dxn0) end
        AnimVictime(e, "dxn0", CurTime(), 1, t.lacet, 0.1)
        timer.Simple(VDUREE.dxn0 + 0.05, function()
            if not IsValid(e) or e.ArkNibiReac ~= jeton then return end
            local s = e[E.PREFIXE .. "_Etat"]
            if s and s.anim and string.sub(tostring(s.anim.seq), 1, #VIC) == VIC then E.EtatAnim(e, nil, 0.1) end
        end)
    end
    hook.Add("Think", "ArkMatatabi_NibiTenus", function()
        if next(TENUS) == nil then return end
        local now = CurTime()
        for e, t in pairs(TENUS) do
            local c = t.c
            if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then
                Liberer(e)
            elseif t.mode == "chute" then
                local x = math.min((now - t.t0) / t.d, 1)
                local p = LerpVector(x, t.p0, t.sol)
                p.z = t.p0.z - (t.p0.z - t.sol.z) * x * x
                Poser(e, p)
                if t.col3 and not t.col3_tenu and now - t.col3 >= VDUREE.col3 - 0.05 and x < 1 then

                    t.col3_tenu = true
                    AnimVictime(e, "col3", now - 0.995 * VDUREE.col3 / 0.001, 0.001, t.lacet, 0.1)
                end
                if x >= 1 then Atterrir(e, t) end
            else
                local a = c and not c.fini and IsValid(c.ply) and c.action
                local ta = a and now - a.t0
                local ok = a and now - t.t < 3
                if ok and t.seq == "projection" then ok = a.seq == "projection" and ta < 30 / 30
                elseif ok then ok = (a.seq == "m1_3") or (a.seq == "m1_4" and ta < 17 / 30) end
                if not ok then
                    D.Lacher(e, (a and a.seq == "m1_4") and "rise" or (a and a.seq == "projection") and "slam" or "dxn0")
                else
                    local g, lg = Gueule(c, a.seq, ta)
                    if g then

                        if lg and math.abs(math.AngleDifference(lg, t.lacet)) > 12 and now - (t.lacT or 0) > 0.1 then
                            t.lacet, t.lacT = lg, now
                            if t.anim then AnimVictime(e, t.anim.seq, t.anim.t0, t.anim.v, t.lacet, 0.05) end
                        end
                        local img = (a.seq == "m1_4") and math.min(ta * 30, 14) or 0
                        local b = (t.seq == "projection") and Vector(0, 0, 40) or Bassin(img)
                        b:Rotate(Angle(0, t.lacet, 0))
                        Poser(e, LerpVector(math.min((now - t.t) / 0.1, 1), t.p_init, g - b))
                    end
                end
            end
        end
    end)
    hook.Add("PlayerDeath", "ArkMatatabi_NibiTenus", function(ply) if TENUS[ply] then Liberer(ply) end end)
    hook.Add("PlayerDisconnected", "ArkMatatabi_NibiTenus", function(ply) TENUS[ply] = nil end)

    -- LA SPHERE VA AU VISEUR : le trace part de la camera (E.FormeVue, loin derriere la bete), puis le tir va de la gueule
    -- au point touche. Pas d'ennemi cherche ni de route corrigee. Un point deja derriere la gueule : droit devant.
    local function Viser(c, depart)
        local ang = c.ply:EyeAngles()
        local avant = ang:Forward()
        local cam = E.FormeVue(c.ply, ang) or depart
        local tr = util.TraceLine({ start = cam, endpos = cam + avant * c.cfg.orbe_visee, filter = c.ply, mask = MASK_SHOT })
        local v = tr.HitPos - depart
        if v:Dot(avant) <= 0 then return avant end
        return v:GetNormalized()
    end
    local function EstPerso(e) return IsValid(e) and (e:IsPlayer() or e:IsNPC() or e:IsNextBot()) end

    local ORBE_DEPART = { 173.8, 47.2 }
    local function Orbe(cle) return ORBE[cle] .. string.format("_k%02d", math.Round((D.echelle or 1) * 10)) end
    function D.OrbeCharge(c, a)
        local k = D.echelle or 1
        local p = E.Forme.Point(c, ORBE_DEPART[1], ORBE_DEPART[2])
        c:Fx(Orbe("charge"), { pos = p, ang = Angle(0, a.lacet or c.lacet, 0), duree = 0.6, libre = true, cp1 = k })
    end
    function D.OrbeImpact(c, pos, cle)
        local S = E.Forme
        local cfg = c.cfg
        local k = D.echelle or 1
        local sol = S.Sol(pos, c.ply)
        if pos.z - sol.z > 160 * k then sol = pos end
        c:Fx(Orbe("impact"), { pos = sol, ang = angle_zero, duree = 3.5, libre = true, cp1 = k })
        S.SonPos(c, "s_exp2.wav", sol, 110)
        S.SonPos(c, "s_yatai2.wav", sol, 110)
        S.SonPos(c, "s_pl_se_hit_explosion_01.wav", sol, 110)
        local n = S.Zone(c, sol, cfg.orbe_zone, cfg.degats.orbe, cle, "sdg2")
        c:Journal("orbe impact zone r %.0f : %d cible(s)", cfg.orbe_zone * k, n)
        if ARK_POSTFX then ARK_POSTFX.Declencher("demon", sol, 3200, c.ply, { charge = 0.05, couleur = Color(70, 150, 255) }) end
    end
    function D.OrbeTir(c)
        local S = E.Forme
        local cfg = c.cfg
        local k = D.echelle or 1
        local depart = S.Point(c, ORBE_DEPART[1], ORBE_DEPART[2])
        local dir = Viser(c, depart)

        local cle = "orbe_" .. math.floor(CurTime() * 100)
        if ARK_POSTFX then ARK_POSTFX.Declencher("coup_geant", depart, 2200, c.ply) end
        local proj = E.Souris({
            lanceur = c.ply, pos = depart, dir = dir, vitesse = cfg.orbe_vitesse, gravite = 0,
            rayon = cfg.orbe_rayon * k, rayon_monde = 10, duree = 50 / 30, fx = Orbe("vol"), cp1 = k,
            corps = {},
            SurImpact = function(ent, pos, normale, touche)

                D.OrbeImpact(c, pos, cle)
            end,
        })
        if IsValid(proj) then
            c:Posseder(proj)
            for i = 0, 19 do
                timer.Simple(i / 30, function() if IsValid(proj) and not proj.Fini then S.Son(c, "s_lfe.wav", proj, 90) end end)
            end
        end
    end
end

hook.Add("SetupMove", "ArkMatatabi_NibiTenu", function(ply, mv)
    if SERVER and not TENU_LUA[ply] then return end
    if not ply:GetNW2Bool("ArkNibiTenu", false) then return end
    mv:SetOrigin(ply:GetNW2Vector("ArkNibiTenuPos", mv:GetOrigin()))
    mv:SetVelocity(vector_origin)
    mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK))))
end)
if CLIENT then

    E.PROXY_TENIR_FIN = E.PROXY_TENIR_FIN or {}
    E.PROXY_TENIR_FIN["arkaia_matatabi_nibivic_prise"] = 0.2

    local PFX_M, PFX_T, PFX_R = 0.03, 0.04, 0.25
    local pfx_t0, pfx_force = -100, 0
    local CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
                 ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
    local function Intensite()
        local t = CurTime() - pfx_t0
        if t < 0 or t >= PFX_M + PFX_T + PFX_R then return 0 end
        if t < PFX_M then return pfx_force * t / PFX_M end
        if t < PFX_M + PFX_T then return pfx_force end
        local x = 1 - (t - PFX_M - PFX_T) / PFX_R
        return pfx_force * x * x
    end
    D.CrocIntensite = Intensite
    hook.Add("RenderScreenspaceEffects", "ArkMatatabi_NibiCroc", function()
        local e = Intensite()
        if e <= 0.002 then return end
        CM["$pp_colour_addg"], CM["$pp_colour_addb"] = 0.012 * e, 0.05 * e
        CM["$pp_colour_brightness"] = -0.06 * e
        CM["$pp_colour_contrast"] = 1 + 0.18 * e
        CM["$pp_colour_colour"] = 1 - 0.25 * e
        CM["$pp_colour_mulg"], CM["$pp_colour_mulb"] = 0.02 * e, 0.10 * e
        DrawColorModify(CM)
        DrawBloom(0.72, 0.55 * e, 7, 7, 1, 1, 0.55, 0.75, 1)
    end)

    local CRI_ENV = { 0.80, 0.92, 0.89, 0.83, 0.89, 0.89, 0.75, 0.93, 1.00, 0.85, 0.89, 0.87, 0.68, 0.93, 0.95, 0.62, 0.58, 0.45, 0.37, 0.33, 0.24, 0.25, 0.29, 0.34, 0.38, 0.38, 0.32, 0.17, 0.09, 0.05, 0.02, 0.01, 0 }
    local cri_t0, cri_force, cri_ply = -100, 0, nil
    local function CriT() return CurTime() - cri_t0 end
    local function CriEnv()
        local t = CriT()
        if t < 0 or t >= 1.6 or cri_force <= 0 then return 0 end
        local f = t * 20
        local i = math.floor(f)
        return cri_force * Lerp(f - i, CRI_ENV[i + 1] or 0, CRI_ENV[i + 2] or 0)
    end
    D.CriEnv = CriEnv

    function D.FovVue(fov)
        local t = CriT()
        if t < 0 or t >= 0.30 or cri_force <= 0 then return fov end
        local x = t < 0.08 and t / 0.08 or 1 - (t - 0.08) / 0.22
        return fov + 4.5 * cri_force * x * x * (3 - 2 * x)
    end
    local CRI_CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
                     ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
    local MAT_G, MAT_H, MAT_B = Material("gui/gradient"), Material("gui/gradient_down"), Material("gui/gradient_up")
    hook.Add("RenderScreenspaceEffects", "ArkMatatabi_NibiCri", function()
        local r = CriEnv()
        if r <= 0.002 then return end
        CRI_CM["$pp_colour_contrast"] = 1 + 0.012 * r
        CRI_CM["$pp_colour_mulb"] = 0.03 * r
        DrawColorModify(CRI_CM)
        DrawBloom(0.90, 0.30 * r, 6, 6, 1, 1, 0.45, 0.70, 1)

        local w, h = ScrW(), ScrH()
        local bx, by = w * (0.10 + 0.10 * r), h * (0.12 + 0.12 * r)
        cam.Start2D()
        surface.SetDrawColor(3, 10, 28, 170 * r)
        surface.SetMaterial(MAT_G)
        surface.DrawTexturedRect(0, 0, bx, h)
        surface.DrawTexturedRectUV(w - bx, 0, bx, h, 1, 0, 0, 1)
        surface.SetMaterial(MAT_H)
        surface.DrawTexturedRect(0, 0, w, by)
        surface.SetMaterial(MAT_B)
        surface.DrawTexturedRect(0, h - by, w, by)
        cam.End2D()
    end)
    function D.SecousseVue(o, a)
        local e = Intensite()
        local r = CriEnv()
        if e <= 0.002 and r <= 0.002 then return o, a end
        local t = CurTime() - pfx_t0
        local tc = CriT()
        if r > 0.002 then a = a + Angle(0.70 * r * math.sin(tc * 61), 0.70 * r * math.cos(tc * 47), 0.30 * r * math.sin(tc * 37)) end
        if e <= 0.002 then return o, a end
        return o, a + Angle(0.45 * e * math.sin(t * 138), 0.45 * e * math.cos(t * 107), 0.25 * e * math.sin(t * 89))
    end

    local function Lisse(a, b, x) local u = math.Clamp((x - a) / (b - a), 0, 1) return u * u * (3 - 2 * u) end
    local CRI_DATA = ARK_MATATABI_NIBI_CRI
    local function PoidsCri(tau) return Lisse(0, 0.06, tau) * (1 - Lisse(1.55, 1.85, tau)) end
    local function QuatDe(M)
        local m00, m01, m02 = M:GetField(1, 1), M:GetField(1, 2), M:GetField(1, 3)
        local m10, m11, m12 = M:GetField(2, 1), M:GetField(2, 2), M:GetField(2, 3)
        local m20, m21, m22 = M:GetField(3, 1), M:GetField(3, 2), M:GetField(3, 3)
        local tr = m00 + m11 + m22
        if tr > 0 then
            local s = math.sqrt(tr + 1) * 2
            return 0.25 * s, (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s
        elseif m00 > m11 and m00 > m22 then
            local s = math.sqrt(1 + m00 - m11 - m22) * 2
            return (m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s
        elseif m11 > m22 then
            local s = math.sqrt(1 + m11 - m00 - m22) * 2
            return (m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s
        end
        local s = math.sqrt(1 + m22 - m00 - m11) * 2
        return (m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s
    end
    local ML, VT = Matrix(), Vector()
    local function CriListe(cs)
        if not CRI_DATA then return nil end
        local L = {}
        for _, e in ipairs(CRI_DATA.os) do
            local id, pid = cs:LookupBone(e[1]), cs:LookupBone(e[2])
            if id and pid then L[#L + 1] = { id = id, pid = pid, loc = CRI_DATA.loc[e[1]] } end
        end
        return L
    end
    function D.CriOs(cs, m)
        local tau = CurTime() - m.criT0
        local w = PoidsCri(tau)
        if w <= 0 then return end
        m.criListe = m.criListe or CriListe(cs)
        if not m.criListe then return end

        local x = tau * 15
        if x > 10 then local p = (x - 10) % 14 x = p < 7 and 10 - p or 3 + (p - 7) end
        local i0 = math.floor(x)
        local fr = x - i0
        local anciens, neufs = {}, {}
        for _, e in ipairs(m.criListe) do
            local cur = cs:GetBoneMatrix(e.id)
            local pv = anciens[e.pid] or cs:GetBoneMatrix(e.pid)
            if cur and pv then
                local inv = pv:GetInverse()
                if inv then
                    local pn = neufs[e.pid] or pv
                    local Lc = inv * cur
                    local Ln = Lc
                    if e.loc then
                        local a = e.loc[math.min(i0 + 1, #e.loc)]
                        local b = e.loc[math.min(i0 + 2, #e.loc)]
                        local sg = (a[1] * b[1] + a[2] * b[2] + a[3] * b[3] + a[4] * b[4]) < 0 and -1 or 1
                        local qw, qx, qy, qz = Lerp(fr, a[1], sg * b[1]), Lerp(fr, a[2], sg * b[2]), Lerp(fr, a[3], sg * b[3]), Lerp(fr, a[4], sg * b[4])
                        local cw, cx, cy, cz = QuatDe(Lc)
                        if cw * qw + cx * qx + cy * qy + cz * qz < 0 then qw, qx, qy, qz = -qw, -qx, -qy, -qz end
                        local ww, xx, yy, zz = Lerp(w, cw, qw), Lerp(w, cx, qx), Lerp(w, cy, qy), Lerp(w, cz, qz)
                        local n = math.sqrt(ww * ww + xx * xx + yy * yy + zz * zz)
                        ww, xx, yy, zz = ww / n, xx / n, yy / n, zz / n
                        ML:SetField(1, 1, 1 - 2 * (yy * yy + zz * zz)) ML:SetField(1, 2, 2 * (xx * yy - zz * ww)) ML:SetField(1, 3, 2 * (xx * zz + yy * ww))
                        ML:SetField(2, 1, 2 * (xx * yy + zz * ww)) ML:SetField(2, 2, 1 - 2 * (xx * xx + zz * zz)) ML:SetField(2, 3, 2 * (yy * zz - xx * ww))
                        ML:SetField(3, 1, 2 * (xx * zz - yy * ww)) ML:SetField(3, 2, 2 * (yy * zz + xx * ww)) ML:SetField(3, 3, 1 - 2 * (xx * xx + yy * yy))
                        local tc = Lc:GetTranslation()
                        VT.x, VT.y, VT.z = Lerp(w, tc.x, Lerp(fr, a[5], b[5])), Lerp(w, tc.y, Lerp(fr, a[6], b[6])), Lerp(w, tc.z, Lerp(fr, a[7], b[7]))
                        ML:SetTranslation(VT)
                        Ln = ML
                    end
                    local W = pn * Ln
                    cs:SetBoneMatrix(e.id, W)
                    anciens[e.id], neufs[e.id] = cur, W
                end
            end
        end
    end
    function D.CriSurModele(ply, m)
        if cri_ply == ply and CriT() >= 0 and CriT() < 1.9 then m.criT0 = cri_t0 else m.criT0 = nil end
    end
    net.Receive("ArkMatatabi_NibiCri", function()
        local p = net.ReadEntity()
        if not IsValid(p) then return end
        local moi = LocalPlayer()
        local d = IsValid(moi) and moi:GetPos():Distance(p:GetPos()) or 0
        cri_t0, cri_ply = CurTime(), p
        cri_force = (p == moi and 1) or (d <= 5000 and 1 - 0.6 * d / 5000) or 0
        hook.Run("ArkMatatabi_NibiCriPfx", cri_force)
    end)
    net.Receive("ArkMatatabi_NibiCroc", function()
        local p, force, pilote = net.ReadVector(), net.ReadFloat(), net.ReadBool()
        pfx_t0, pfx_force = CurTime(), force
        if not pilote then util.ScreenShake(p, 6 * force, 30, 0.3, 3000) end
        hook.Run("ArkMatatabi_NibiCrocPfx", force)
    end)
end

E.FormePilotable(D)

for _, n in pairs(ORBE) do PrecacheParticleSystem(n .. string.format("_k%02d", math.Round((D.echelle or 1) * 10))) end
PrecacheParticleSystem("arkaia_matatabi_nibi_flammes" .. string.format("_k%02d", math.Round((D.echelle or 1) * 10)))
for _, n in ipairs(CROC_FX) do PrecacheParticleSystem(n .. string.format("_k%02d", math.Round((D.echelle or 1) * 10))) end
for _, n in ipairs({ "_onde_fort", "_onde" }) do PrecacheParticleSystem("arkaia_matatabi_nibi_cri" .. n .. string.format("_k%02d", math.Round((D.echelle or 1) * 10))) end

