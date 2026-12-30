-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/techniques/saiken.lua
-- Utakata : forme complete de SAIKEN, PILOTABLE (eveil 3utkawa, modele 3sknbod1) - kit Saiken, rang S.
-- Demande de Toshi (25/11/2026) : « on vas commencée par la transformation Seiken en 1er je veux m1 saut et 1 coup spé ».
--   clic gauche x4 : M1 = balayage des queues (ATK00) -> coup de tete + crachat (ATK01) -> gros crachat (ATK02) -> souffle (ATK03)
--   Espace : saut (jmp0 / dow0 / lan0), ecrasement a l'atterrissage ; clic droit ou E : SPECIAL = souffle corrosif (SKL01)
--   R deux fois : retour humain (Arkaia 06/12/2026, comme le Susanoo parfait ; avant : Maj + E). Images et boites de touche = prm 3utkprm_awa (D:\ss_saiken\sources\donnees).
local E = ARK_SAIKEN
local C = "saiken"
local KE = 8.0 / 4.5                     -- les effets et portees ont ete regles a l'echelle 4,5
local KU = 0.4524                        -- cm Storm -> u (45,24 u/m)

local D = {
    code = C,
    nom = "Utakata : forme de Saiken (pilotable)",
    modele = "models/slayn/arkaia/arkaia_saiken/saiken/arkaia_saiken_saiken.mdl",
    pcf = {}, fx = {},
    sons = { "s_swing_grand.wav", "s_swing.wav", "s_hit.wav", "s_boum.wav", "s_grave.wav", "s_souffle.wav", "s_eau.wav", "s_eau_choc.wav" },
    seq = { idle = { images = 101, duree = 3.333 }, course = { images = 31, duree = 1.0 }, saut_dep = { images = 20, duree = 0.633 }, saut_vol = { images = 20, duree = 0.633 },
            chute = { images = 19, duree = 0.6 }, atterrissage = { images = 15, duree = 0.467 }, m1_1 = { images = 20, duree = 0.633 }, m1_2 = { images = 55, duree = 1.80 / 1.45 },
            m1_3 = { images = 55, duree = 1.80 / 1.40 }, m1_4 = { images = 50, duree = 1.633 / 1.25 }, loin = { images = 46, duree = 1.5 }, contre = { images = 50, duree = 1.633 },
            spe_charge = { images = 10, duree = 0.30 }, spe_charge_l = { images = 25, duree = 0.80 }, spe_1 = { images = 38, duree = 1.233 }, spe_2 = { images = 33, duree = 1.067 },
            entree = { images = 18, duree = 0.567 }, fin = { images = 20, duree = 0.633 }, degat = { images = 14, duree = 0.433 }, degat1 = { images = 28, duree = 0.9 } },
    segment = { 1, 1 },
    boite = { r = 46, h = 140 },
    boite_max = { r = 210, h = 520 },
    echelle = 8.0,                       -- 25/11 « immense, la taille de Matatabi » : tete ~1 090 u (= sommet du Nibi x7, 1 085 u), queues ~1 700 u
    bornes = { Vector(-200, -200, -40), Vector(200, 200, 280) },
    vue_h = 120,
    vitesse = 300, tourne = 260,
    fondu = { defaut = 0.14, m1_2 = 0.10, m1_3 = 0.10, spe_1 = 0.06 },
    camera = { haut = 100, recul = 400, dessus = 60 },
    portee_visee = 420, cone_visee = 55,
    loco = { idle = "idle", course = "course", chute = "chute", atterrissage = "atterrissage", pas = { 8 / 30 }, son_pas = "s_eau_choc.wav", niveau_pas = 75, volume_pas = 0.45 },
    -- 06/12 (Slayn) : « les bruits des pas de saiken sont trop rapprochés et sont trop forts aussi dans les oreilles » : une frappe
    -- par foulée (1 s) au lieu de deux, 75 dB au lieu de 82, volume 0,45 ; les petits pas du joueur caché sont coupés (cadre)
    apparition = { seq = "entree", t_lanceur = 1.20 },
    substitut = { entree = "idle" },
    -- il grandit DANS la bulle (jamais plus gros qu'elle) et jaillit d'un coup quand elle creve (ressort)
    croissance = { duree = 0.95, echelle_min = 0.04, f = function(ply, age)
        local K = ARK_SAIKEN and ARK_SAIKEN.K
        local t0 = K and K.BULLE_T and K.BULLE_T[ply]
        if not t0 then return end
        local t = CurTime() - t0
        if t > 3.2 then if age < 1 then return end return 1, true end
        if t < 2.15 then local u = math.Clamp((t - 0.5) / 1.6, 0, 1) return 0.04 + 0.40 * u * u * (3 - 2 * u) end
        local tp = t - 2.15
        return 1 - 0.56 * math.exp(-tp * 9) * math.cos(tp * 13)
    end },
    retrait = { duree = 0.5, echelle_min = 0.1 },
    sauts = { sur_place = "saut", avant = "saut", recharge = 1.6 },
    combo = { "m1_1" },
    combo_suite = { m1_1 = "m1_2", m1_2 = "m1_3", m1_3 = "m1_4" },
    techniques = { secondaire = "spe", special = "orbe" },           -- 25/11 : clic droit = gaz, E = ORBE DEMONIAQUE
    recharges = { spe = 9, orbe = 14 },
    actions = {
        entree = { gel = true },
        -- ATK00 : les queues balaient devant ; img 6-8 ; spheres a 280 / 220 et 200 cm
        m1_1 = { action = 11 / 30, gel = true, elans = { { 0, 4 / 30, 90, nil, 60 } },
                 boites = { { 6 / 30, 9 / 30, reaction = "balaye", centres = { { 280 * KU, 40 * KU, "m1_1", 80 * KU }, { 220 * KU, 40 * KU, "m1_1", 80 * KU }, { 200 * KU, 20 * KU, "m1_1", 120 * KU }, { 110 * KU, 20 * KU, "m1_1", 120 * KU } } } },
                 evenements = { { 5 / 30, function(c, a) E.SkEvt("queue", c.ply, c.ply:GetPos(), Angle(0, a.lacet or c.lacet, 0):Forward(), 0) end } } },
        -- ATK01 : se cabre puis abat la tete ; img 17 : touche + crachat (attach_fire00)
        m1_2 = { action = 25 / 30 / 1.45, gel = true, elans = { { 0, 9 / 30 / 1.45, 110, nil, 80 } },
                 boites = { { 17 / 30 / 1.45, 20 / 30 / 1.45, reaction = "tete", centres = { { 250 * KU, 120 * KU, "m1_2", 120 * KU }, { 150 * KU, 120 * KU, "m1_2", 120 * KU } } } },
                 evenements = { { 17 / 30 / 1.45, function(c, a) E.FORMES[C].Tete(c, a) end } } },
        -- ATK02 : se redresse et crache plus fort ; img 24
        m1_3 = { action = 34 / 30 / 1.40, gel = true, elans = { { 18 / 30 / 1.40, 24 / 30 / 1.40, 90, nil, 80 } },
                 boites = { { 24 / 30 / 1.40, 27 / 30 / 1.40, reaction = "tete", centres = { { 270 * KU, 120 * KU, "m1_3", 120 * KU }, { 170 * KU, 120 * KU, "m1_3", 120 * KU } } } },
                 evenements = { { 24 / 30 / 1.40, function(c, a) E.FORMES[C].Crachat(c, a, 2.0) end } } },
        -- ATK03 : le ventre gonfle puis il souffle ; img 20 (attach_fire02) : onde de bave tout autour devant
        m1_4 = { action = 40 / 30 / 1.25, gel = true, evenements = { { 8 / 30 / 1.25, function(c, a) E.SkEvt("aspire", c.ply, c.ply:GetPos(), Angle(0, a.lacet or c.lacet, 0):Forward(), 0.36) end },
                                                              { 20 / 30 / 1.25, function(c, a) E.FORMES[C].Tsunami(c, a) end } } },
        -- SPECIAL : SKL01 (chg_s 10 img puis s1) : il se dresse, plonge et souffle le gaz corrosif (img 13 -> 27 de s1)
        spe = { anim = "spe_charge", gel = true, suite = "spe_tir", evenements = { { 0, function(c, a) E.SkEvt("aspire", c.ply, c.ply:GetPos(), Angle(0, a.lacet or c.lacet, 0):Forward(), 0.72) end } } },
        spe_tir = { anim = "spe_1", gel = true, evenements = { { 13 / 30, function(c, a) E.FORMES[C].Gaz(c, a) end } } },
        -- SAUT : jmp0 (appui img 3-9)
        -- ORBE DEMONIAQUE (E) : chg_s + chg_l (1,1 s) puis s2 ; tir img 12
        orbe = { anim = "spe_charge", gel = true, suite = "orbe_l", evenements = { { 0, function(c, a) E.FORMES[C].OrbeCharge(c, a) end } } },
        orbe_l = { anim = "spe_charge_l", gel = true, suite = "orbe_tir" },
        orbe_tir = { anim = "spe_2", gel = true, evenements = { { 12 / 30, function(c, a) E.FORMES[C].Orbe(c, a) end } } },
        saut = { anim = "saut_dep", elan = { 0.18, 0.42, 95, 900 }, evenements = { { 0.16, function(c) c.enSaut = true E.SkEvt("saut", c.ply, c.ply:GetPos(), Vector(0, 0, 1), 0) end } } },
    },
    sons_seq = {
        m1_1 = { { 2 / 30, "s_swing_grand.wav" }, { 6 / 30, "s_eau_choc.wav" } }, m1_2 = { { 1 / 30, "s_swing_grand.wav" } }, m1_3 = { { 10 / 30, "s_swing_grand.wav" }, { 17 / 30, "s_eau.wav" } },
        m1_4 = { { 6 / 30, "s_swing.wav" }, { 16 / 30, "s_boum.wav" } }, orbe = { { 0, "s_grave.wav" }, { 4 / 30, "s_souffle.wav" } }, orbe_l = { { 0, "s_grave.wav" }, { 12 / 30, "s_souffle.wav" } }, orbe_tir = { { 2 / 30, "s_grave.wav" } }, spe = { { 0, "s_grave.wav" } }, spe_tir = { { 10 / 30, "s_souffle.wav" }, { 13 / 30, "s_boum.wav" } },
        saut = { { 0.12, "s_eau_choc.wav" }, { 0.16, "s_swing_grand.wav" } },
    },
    commun = { rayon_segment = 70, pv = 1400 },
    niveaux = {},
}
do
    local BASE = { m1_1 = 52, m1_2 = 48, m1_3 = 48, m1_4 = 60, orbe = 170, crachat = 30, flaque = 6, onde = 60, gaz = 12, saut = 60 }
    local NIV = { { 160, 120, 450 }, { 167, 115, 495 }, { 175, 110, 540 }, { 182, 105, 585 }, { 190, 100, 630 } }
    for i, n in ipairs(NIV) do
        local dg = {}
        for cle, v in pairs(BASE) do dg[cle] = math.Round(v * (1 + 0.1 * (i - 1))) end
        D.niveaux[i] = { chakra = n[1], recharge = n[2], duree = 40, plafond = 0, degats = dg }
    end
end

if SERVER then
    util.AddNetworkString("ArkSaiken_Evt")
    function E.SkEvt(nom, e, pos, dir, val, val2)
        net.Start("ArkSaiken_Evt")
        net.WriteString(nom)
        net.WriteEntity(e)
        net.WriteVector(pos or Vector())
        dir = dir or Vector()
        net.WriteFloat(dir.x) net.WriteFloat(dir.y) net.WriteFloat(dir.z)
        net.WriteFloat(val or 0)
        net.WriteFloat(val2 or 0)
        net.Broadcast()
    end
    local S = E.Forme
    local Z = Vector(0, 0, 1)
    local function SonPos(wav, pos, niv, pi)
        local ch = E.CheminSon(C, wav)
        E.SonPortee(ch, nil, pos, niv or 100, pi or 100, 1, D.echelle)    -- 06/12 nuit : a tous ceux a portee (sv_moteur.lua)
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), ch, "jouer")
        hook.Run("ArkErm_Son", game.GetWorld(), ch, "jouer", 0)
    end
    local function Pousser(e, v)
        if e:IsPlayer() then e:SetVelocity(v - e:GetVelocity()) elseif e.SetVelocity then e:SetVelocity(v) end
        if e:IsPlayer() and e.SetNWFloat then e:SetNWFloat("ArkSaikenVol", CurTime() + 1.5) end
    end
    -- reactions des victimes (sans les anims du kit) : poussee + geste
    D.Reaction = function(c, e, r)
        local v = e:GetPos() - c.ply:GetPos()
        v.z = 0
        if v:LengthSqr() < 1 then v = c.ply:GetForward() end
        v:Normalize()
        if r == "balaye" then
            local l = Angle(0, (c.action and c.action.lacet) or c.lacet, 0):Right()
            Pousser(e, l * -980 + v * 520 + Z * 420)
        elseif r == "tete" then Pousser(e, v * 420 + Z * 340)
        elseif r == "onde" then Pousser(e, v * 1350 + Z * 560)
        elseif r == "ecrase" then Pousser(e, v * 1050 + Z * 640)
        elseif r == "gaz" then Pousser(e, e:GetVelocity() * 0.4 + v * 60) end
    end
    D.SurTouche = function(c, e, seq, k, dir)
        E.SkEvt("coup", e, e:WorldSpaceCenter(), dir, seq == "m1_1" and 1 or 1.2)
        SonPos("s_hit.wav", e:WorldSpaceCenter(), 100, 92)
    end
    local COUL = Color(206, 196, 255)
    local function PFX(nom, pos, rayon, ent, o) if ARK_POSTFX and ARK_POSTFX.Declencher then pcall(ARK_POSTFX.Declencher, nom, pos, rayon, ent, o) end end
    D.SurDebut = function(c)
        local pos = c.ply:GetPos()
        E.SkEvt("bulle", c.ply, pos, Vector(1, 0, 0), 620 * KE)
        PFX("demon", pos + Z * 200, 5200, nil, { charge = 2.15, couleur = COUL, force = 0.8 })
        SonPos("s_eau.wav", pos + Z * 60, 100, 70)
        timer.Simple(0.35, function() if IsValid(c.ply) then SonPos("s_grave.wav", pos + Z * 60, 105, 84) SonPos("s_eau.wav", pos + Z * 60, 100, 56) end end)
        timer.Simple(1.10, function() if IsValid(c.ply) then SonPos("s_grave.wav", pos + Z * 60, 105, 100) SonPos("s_eau.wav", pos + Z * 60, 102, 84) end end)
        timer.Simple(2.15, function()
            if not IsValid(c.ply) or not c:Actif() then return end
            SonPos("s_boum.wav", pos + Z * 60, 125, 78)
            SonPos("s_eau_choc.wav", pos + Z * 60, 122, 62)
            SonPos("s_eau_choc.wav", pos + Z * 60, 118, 84)
            PFX("atterrissage_geant", pos, 5200, nil, { force = 0.7, couleur = COUL })
            -- tsunami de bave : pousse tous ceux qui sont autour
            for _, e in ipairs(c:Cibles(pos + Z * 160, 1500)) do
                local v = e:GetPos() - pos
                v.z = 0
                if v:LengthSqr() < 1 then v = c.ply:GetForward() end
                v:Normalize()
                Pousser(e, v * 1500 + Z * 620)
                S.Frapper(c, e, c.cfg.degats.saut, "entree", nil)
                hook.Run("ArkErm_Debug", "saiken entree pousse " .. (e:IsPlayer() and e:Nick() or "?"))
            end
        end)
        timer.Simple(2.45, function() if IsValid(c.ply) then SonPos("s_eau_choc.wav", pos + Z * 60, 112, 56) end end)
    end
    D.SurApparition = function(c) c.ply:SetGravity(3.4) end           -- lourd : saut court et qui ecrase
    D.SurFin = function(c, pos) c.ply:SetGravity(1) E.SkEvt("fin", c.ply, pos, Vector(1, 0, 0), 420 * KE) SonPos("s_eau_choc.wav", pos, 100, 90) end
    -- atterrissage du saut : ecrasement
    D.SurPas = function(c, t)
        local sol = c.ply:IsOnGround()
        if c.enSaut and not sol then c.enAir = true end
        if c.enAir and sol then
            c.enSaut, c.enAir = nil, nil
            local pos = c.ply:GetPos()
            E.SkEvt("atterri", c.ply, pos, Z, 1150)
            PFX("atterrissage_geant", pos, 5000, nil, { force = 0.8, couleur = COUL })
            SonPos("s_boum.wav", pos, 110, 82)
            SonPos("s_eau_choc.wav", pos, 108, 76)
            for _, e in ipairs(c:Cibles(pos + Z * 120, 1250)) do
                if S.Frapper(c, e, c.cfg.degats.saut, "saut_" .. math.floor(t * 10), "ecrase") then
                    c:Journal("touche saut %s", e:IsPlayer() and e:Nick() or "?")
                    hook.Run("ArkErm_Debug", "saiken saut touche " .. (e:IsPlayer() and e:Nick() or "?"))
                end
            end
        end
    end
    local function Cible(c, a, portee, defaut)
        local f = Angle(0, a.lacet or c.lacet, 0):Forward()
        local o = c.ply:GetPos()
        local m, best
        for _, e in ipairs(c:Cibles(o + Z * 120, portee)) do
            local v = e:GetPos() - o
            v.z = 0
            local d = v:Length()
            if d > 150 and v:Dot(f) / d > 0.6 and (not best or d < best) then m, best = e, d end
        end
        return m and m:GetPos() or o + f * defaut
    end
    local id = 0
    -- crachat d'acide : balistique, flaque qui ronge 4 s
    function D.Crachat(c, a, k)
        local bouche = S.Point(c, 96, 62)
        local but = Cible(c, a, 1500 * KE, 900 * KE)
        local dir = but - c.ply:GetPos()
        dir.z = 0
        dir:Normalize()
        local n = 1
        for i = 1, n do
            local b = but + dir * ((i - 1) * 190 * KE) + Angle(0, dir:Angle().y, 0):Right() * ((i - 2) * (n > 1 and 130 * KE or 0))
            b = S.Sol(b)
            local T = 0.50 + 0.07 * i
            local g = 1500 * KE
            local v = (b - bouche) / T + Z * (0.5 * g * T)
            id = id + 1
            E.SkEvt("crachat", c.ply, bouche, v, T, 1.0 + 0.5 * (k - 1) * 1.6)
            local R = (k > 1.5 and 360 or 180) * KE
            c:Apres(T, function(cc)
                E.SkEvt("flaque", cc.ply, b, v:GetNormalized(), R)
                SonPos("s_eau_choc.wav", b, 100, 92 + 6 * i)
                for _, e in ipairs(cc:Cibles(b + Z * 50, R * 0.9)) do
                    if S.Frapper(cc, e, cc.cfg.degats.crachat, "crachat_" .. id .. "_" .. i, "tete") then
                        hook.Run("ArkErm_Debug", "saiken crachat touche " .. (e:IsPlayer() and e:Nick() or "?"))
                    end
                end
            end)
            for j = 1, 7 do
                c:Apres(T + 0.5 * j, function(cc)
                    for _, e in ipairs(cc:Cibles(b + Z * 40, R * 0.75)) do
                        if e:IsOnGround() and S.Frapper(cc, e, cc.cfg.degats.flaque, "flaque_" .. id .. "_" .. i .. "_" .. j, "gaz") then
                            E.SkEvt("ronge", e, e:GetPos(), Z, 1)
                        end
                    end
                end)
            end
        end
    end
    -- ATK03 : onde de bave devant lui (cone de 70 deg, 780 u)
    function D.Onde(c, a)
        local f = Angle(0, a.lacet or c.lacet, 0):Forward()
        local o = c.ply:GetPos()
        E.SkEvt("onde", c.ply, o, f, 820 * KE)
        PFX("coup_geant", o + f * 400, 4200, nil, { force = 0.9 })
        SonPos("s_eau_choc.wav", o + f * 200, 108, 80)
        for _, e in ipairs(c:Cibles(o + Z * 160, 860 * KE)) do
            local v = e:GetPos() - o
            v.z = 0
            if v:Length() < 260 * KE or v:GetNormalized():Dot(f) > 0.55 then
                if S.Frapper(c, e, c.cfg.degats.m1_4, "onde_" .. math.floor(a.t0 * 100), "onde") then
                    hook.Run("ArkErm_Debug", "saiken onde touche " .. (e:IsPlayer() and e:Nick() or "?"))
                end
            end
        end
    end
    -- M1-2 : la tete ecrase le sol, 900 u devant
    function D.Tete(c, a)
        local f = Angle(0, a.lacet or c.lacet, 0):Forward()
        local p = S.Sol(c.ply:GetPos() + f * 900)
        E.SkEvt("tete", c.ply, p, f, 520)
        PFX("coup_geant", p, 4200, nil, { force = 0.8 })
        SonPos("s_boum.wav", p, 118, 86)
        SonPos("s_eau_choc.wav", p, 112, 78)
        for _, e in ipairs(c:Cibles(p + Z * 60, 620)) do
            if S.Frapper(c, e, c.cfg.degats.m1_2, "tete_" .. math.floor(a.t0 * 100), "ecrase") then
                hook.Run("ArkErm_Debug", "saiken tete touche " .. (e:IsPlayer() and e:Nick() or "?"))
            end
        end
    end
    -- M1-4 : raz de maree : front de bave qui avance (3 400 u, cone de ~75 deg)
    function D.Tsunami(c, a)
        local f = Angle(0, a.lacet or c.lacet, 0):Forward()
        local o = c.ply:GetPos()
        local LEN, VIT = 3400, 2300
        E.SkEvt("tsunami", c.ply, o, f, LEN, VIT)
        PFX("coup_geant", o + f * 600, 5200, nil, { force = 1.0 })
        SonPos("s_eau_choc.wav", o + f * 300, 118, 66)
        SonPos("s_eau.wav", o + f * 300, 116, 54)
        local t0, id2 = CurTime(), math.floor(a.t0 * 100)
        c:Repeter(0.06, function(cc)
            local x = 380 + VIT * (CurTime() - t0)
            if x > LEN + 200 then return end
            for _, e in ipairs(cc:Cibles(o + f * x + Z * 200, 1700)) do
                local v = e:GetPos() - o
                v.z = 0
                local d = v:Length()
                if d > x - 420 and d < x + 160 and v:Dot(f) / math.max(d, 1) > 0.72 then
                    if S.Frapper(cc, e, cc.cfg.degats.m1_4, "tsu_" .. id2, nil) then hook.Run("ArkErm_Debug", "saiken tsunami touche " .. (e:IsPlayer() and e:Nick() or "?")) end
                    Pousser(e, f * 1500 + Z * 340)
                end
            end
        end)
    end
    -- ORBE DEMONIAQUE : charge (1,5 s) devant la gueule, tir droit vers la cible, explosion de 1 500 u
    local ORB_T, ORB_R, ORB_V = 1.5, 1500, 5200
    function D.OrbeCharge(c, a)
        local o = c.ply:GetPos()
        E.SkEvt("orbe_charge", c.ply, o, Angle(0, a.lacet or c.lacet, 0):Forward(), ORB_T)
        SonPos("s_grave.wav", o + Z * 500, 118, 70)
        for k = 1, 4 do c:Apres(0.28 * k, function(cc) SonPos("s_souffle.wav", cc.ply:GetPos() + Z * 600, 112, 70 + 14 * k) end) end
    end
    function D.Orbe(c, a)
        local f = Angle(0, a.lacet or c.lacet, 0):Forward()
        local p0 = c.ply:GetPos() + f * 1150 + Z * 860
        -- cible la plus proche DEVANT a plus de 1 700 u (l'explosion fait 1 500 u), sinon 3 400 u devant
        local o, but, md = c.ply:GetPos(), nil, nil
        for _, e in ipairs(c:Cibles(o + Z * 200, 5600)) do
            local v = e:GetPos() - o
            v.z = 0
            local d = v:Length()
            if d > 1700 and v:Dot(f) / d > 0.6 and (not md or d < md) then but, md = e:GetPos(), d end
        end
        but = but or (o + f * 3400)
        but = S.Sol(but) + Z * 40
        local tr = util.TraceLine({ start = p0, endpos = but, mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit then but = tr.HitPos end
        local d = but - p0
        local T = math.max(d:Length() / ORB_V, 0.12)
        E.SkEvt("orbe_vol", c.ply, p0, d:GetNormalized() * ORB_V, T)
        PFX("coup_geant", p0, 6000, nil, { force = 1.4 })
        SonPos("s_boum.wav", p0, 125, 74)
        SonPos("s_swing_grand.wav", p0, 122, 56)
        id = id + 1
        local cle = "orbe_" .. id
        c:Apres(T, function(cc)
            E.SkEvt("orbe_impact", cc.ply, but, Z, ORB_R)
            PFX("demon", but + Z * 200, 7000, nil, { force = 1.0, couleur = Color(150, 138, 255) })
            SonPos("s_boum.wav", but + Z * 60, 130, 52)
            SonPos("s_boum.wav", but + Z * 60, 128, 68)
            SonPos("s_grave.wav", but + Z * 60, 128, 60)
            for _, e in ipairs(cc:Cibles(but + Z * 100, ORB_R)) do
                local v = e:GetPos() - but
                v.z = 0
                if v:LengthSqr() < 1 then v = f end
                v:Normalize()
                if S.Frapper(cc, e, cc.cfg.degats.orbe, cle, nil) then hook.Run("ArkErm_Debug", "saiken orbe touche " .. (e:IsPlayer() and e:Nick() or "?")) end
                Pousser(e, v * 1700 + Z * 900)
            end
        end)
    end
    -- SPECIAL : souffle corrosif qui rampe (2 700 u, s'elargit), nuage 4,5 s : ronge et ralentit
    function D.Gaz(c, a)
        local f = Angle(0, a.lacet or c.lacet, 0):Forward()
        local o = c.ply:GetPos() + f * 320 * KE
        local LEN, VIT = 2700 * KE, 1750 * KE
        PFX("atterrissage_geant", o, 5200, nil, { force = 0.6, couleur = Color(205, 240, 150) })
        E.SkEvt("gaz", c.ply, o, f, LEN, VIT)
        local r = Vector(f.y, -f.x, 0)
        local t0 = CurTime()
        local n = 0
        c:Repeter(0.22, function(cc)
            local t = CurTime() - t0
            if t > 5.6 then return end
            n = n + 1
            for _, e in ipairs(cc:Cibles(o + f * math.min(LEN * 0.5, VIT * t * 0.5) + Z * 60, LEN)) do
                local v = e:GetPos() - o
                local x, y = v:Dot(f), math.abs(v:Dot(r))
                local W = (170 + 520 * math.Clamp(x / LEN, 0, 1) ^ 0.8) * KE
                local tx = t - math.max(x, 0) / VIT
                if x > -120 and x < LEN and y < W and tx > 0 and tx < 4.2 and math.abs(v.z) < 420 * KE then
                    if tx < 0.24 then Pousser(e, f * 720 + Z * 180) end
                    if S.Frapper(cc, e, cc.cfg.degats.gaz, "gaz_" .. math.floor(t0 * 10) .. "_" .. n, "gaz") then
                        E.SkEvt("ronge", e, e:GetPos(), Z, 1)
                        if n % 3 == 1 then hook.Run("ArkErm_Debug", "saiken gaz ronge " .. (e:IsPlayer() and e:Nick() or "?")) end
                    end
                    if e.SetNWFloat then e:SetNWFloat("ArkSaikenGaz", CurTime() + 0.5) end
                    if E.Ralentir then E.Ralentir(e, "saiken_gaz", 0.45, 0.5) end      -- Arkaia : couche de vitesse du core
                end
            end
        end)
    end
    -- dans le gaz : ralenti (sans le module de vitesse d'Arkaia, en local). Arkaia : ARK_ApplySlow (E.Ralentir) s'il existe.
    hook.Add("SetupMove", "ArkSaiken_Gaz", function(p, mv)
        if ARK_ApplySlow then return end
        if p:GetNWFloat("ArkSaikenGaz", 0) > CurTime() then
            mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * 0.45)
            mv:SetMaxSpeed(mv:GetMaxSpeed() * 0.45)
        end
    end)
    hook.Add("GetFallDamage", "ArkSaiken", function(p)
        if p:GetNWFloat("ArkSaikenVol", 0) > CurTime() - 2 then return 0 end
        local c = p[E.PREFIXE]
        if c and c.pilote then return 0 end
    end)
end

if CLIENT then
    D.SurModeleClient = function(ply, m, cs) local K = ARK_SAIKEN.K if K and K.Gelee then K.Gelee(ply, m, cs) end end
end
E.FormePilotable(D)

