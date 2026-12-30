-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/techniques/chute_ecrasante.lua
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
local C = "chute_ecrasante"
local IMG_CRASH = 31

local TENUE = { i0 = 3, i1 = 12, w = 1.3, vmin = 3 }
TENUE.h = TENUE.w - (TENUE.i1 - TENUE.i0) / 30
TENUE.a = ((TENUE.i1 - TENUE.i0) - TENUE.w * TENUE.vmin) / (30 - TENUE.vmin)

local function ImageSkl2(ta)
    local tau = ta - TENUE.i0 / 30
    if tau <= 0 then return ta * 30 end
    local W, a, v, k = TENUE.w, TENUE.a, TENUE.vmin, 30 - TENUE.vmin
    if tau >= W then return TENUE.i1 + 30 * (tau - W) end
    if tau < a then return TENUE.i0 + 30 * tau - k / (2 * a) * tau * tau end
    local ua = TENUE.i0 + 30 * a - k * a / 2
    if tau < W - a then return ua + v * (tau - a) end
    local s = tau - (W - a)
    return ua + v * (W - 2 * a) + v * s + k / (2 * a) * s * s
end
E.ChuteImageSkl2 = ImageSkl2

local SEQ = {}
for k, v in pairs(ARK_MATATABI_NIBI_SEQ or {}) do SEQ[k] = v end
local DUREE_SKL2 = SEQ.skl2 and SEQ.skl2.duree or 1.8
if SEQ.skl2 then SEQ.skl2 = { images = SEQ.skl2.images, duree = DUREE_SKL2 + TENUE.h, boucle = false } end
local FX = {
    flammes = "arkaia_matatabi_assaut_chakra",

    sol = "arkaia_matatabi_chute_impact",
    roches = "arkaia_matatabi_chute_roches_k07",
    eclosion = "arkaia_matatabi_chute_eclosion",

    spectacle = "arkaia_matatabi_chute_spectacle",
    couronne = "arkaia_matatabi_chute_couronne",
    bloc = "arkaia_matatabi_chute_bloc",

    decollage = "arkaia_matatabi_chute_decollage",
    victime = "arkaia_matatabi_chute_victime",
}

local BLOC = { avance = 40, delai = 0.74 }
local COURONNE = { avance = 40 }

local VIC = "arkaia_matatabi_nibivic_"
local VDUREE = { sdg2 = 1.9667, dxn0 = 0.5333 }

local ROCHES = {}

local D = {
    code = C,
    nom = "Yugito : chute ecrasante (mini-Nibi)",
    modele = "models/slayn/arkaia/arkaia_matatabi/nibi/arkaia_matatabi_nibi.mdl",

    pcf = { "arkaia_matatabi_assaut_chakra", "arkaia_matatabi_griffe", "arkaia_matatabi_nibi_entree", "arkaia_matatabi_chute",
            "arkaia_matatabi_nibi_flammes" },
    fx = FX,

    sons = { "s_pl_se_throw_fire_00.wav", "s_pl_se_swing_large_01.wav", "s_pl_se_hit_explosion_01.wav",
             "s_pl_se_hit_fire_00.wav", "s_hit_s_p400.wav", "s_exp2.wav", "s_lfe.wav", "s_chute_roche_doton.wav", "s_cri_chute.wav" },
    seq = SEQ,
    trajets = ARK_MATATABI_NIBI_TRAJETS,

    echelle = 1.4,
    boite = { r = 56, h = 130 },
    bornes = { Vector(-560, -300, -80), Vector(260, 300, 560) },
    vue_h = 120, vitesse = 10, tourne = 0,
    fondu = { defaut = 0.1 },
    camera = { haut = 110, recul = 470, dessus = 110 },
    portee_visee = 900, cone_visee = 35,
    loco = { idle = "idle", course = "course", chute = "chute" },

    apparition = { seq = "skl2", t_lanceur = 0.42, decalage = 3 / 30, anim_lanceur = "arkaia_matatabi_souris_lancer", vitesse_lanceur = 0.65 },
    croissance = { duree = 0.35, echelle_min = 0.25 },
    retrait = { duree = 0.45, echelle_min = 0.15 },
    actions = {

        skl2 = { gel = true, elans = { { 12 / 30 + TENUE.h, 23 / 30 + TENUE.h, 1200, nil, 70 } },
                 evenements = { { IMG_CRASH / 30 + TENUE.h, function(c) E.FORMES[C].Crash(c) end } } },
    },
    sons_seq = {
        skl2 = { { 1 / 30, "s_pl_se_throw_fire_00.wav" }, { 4 / 30, "s_cri_chute.wav" }, { 12 / 30 + TENUE.h, "s_pl_se_swing_large_01.wav" } },
    },
    commun = {
        rayon = 181,
        recul = 900, haut = 340,

        recul_joueur = 195, haut_joueur = 300,
        etourdi = 1.4,
        pv = 600,
    },
    niveaux = {},
}

do
    local NIV = { { 125, 80, 260 }, { 131, 76, 286 }, { 137, 72, 312 }, { 144, 69, 338 }, { 150, 65, 364 } }
    for i, n in ipairs(NIV) do

        D.niveaux[i] = { chakra = n[1], recharge = n[2], duree = 1.7 + TENUE.h, plafond = n[3], degats = { crash = n[3] } }
    end
end

util.PrecacheModel("models/arkaia_mt/d2/rocher_rang_b_b_lower.mdl")
util.PrecacheModel("models/slayn/arkaia/arkaia_matatabi/anims/arkaia_matatabi_nibivic.mdl")

if CLIENT then

    function D.SurModeleClient(ply, m, cs, seq)
        if E.NibiDessiner and cs.RenderOverride ~= E.NibiDessiner then cs.RenderOverride = E.NibiDessiner end
        if seq == "skl2" then
            local ta = CurTime() - ply:GetNW2Float(E.FORME_NW.t0, 0)
            cs:SetCycle(math.Clamp(ImageSkl2(ta) / 30 / DUREE_SKL2, 0, 1))
        end
        if not m.nait and E.NibiVariante then E.NibiVariante(cs, nil, D.echelle) end
    end
    function D.SurRetraitClient(cs)
        if E.NibiVarianteFin then E.NibiVarianteFin(cs) end
    end
    function D.ConstruireOs(cs, m)
        if E.NibiConstruireOs then E.NibiConstruireOs(cs, m) end
    end
end

if SERVER then
    function D.SurDebut(c)

        c:Fx(FX.flammes, { ent = c.ply, pos = vector_origin, duree = 0.8, libre = true })

        c:Apres(0.1, function(cc)
            local p = cc.ply:GetPos()
            cc:Fx(FX.decollage, { pos = p + Vector(0, 0, 2), ang = Angle(0, cc.lacet, 0), duree = 1.2, libre = true })
            if ARK_POSTFX and ARK_POSTFX.Declencher then ARK_POSTFX.Declencher("coup_geant", p, 1600, nil, { force = 0.5, couleur = Color(70, 150, 255) }) end
        end)
    end
    function D.SurApparition(c)
        c.pilote = false

        c:Fx(FX.eclosion, { pos = c.ply:GetPos() + Vector(0, 0, 90), ang = Angle(0, c.lacet, 0), duree = 0.8, libre = true })
    end
    local F = {}

    function F.Victime(c, e, sol)
        if not IsValid(e) then return end
        local joueur = e:IsPlayer()
        if joueur and not e:Alive() then return end
        if not joueur and not (e:IsNPC() or e:IsNextBot()) then return end
        local cast = e[E.PREFIXE]
        if cast and not cast.fini then return end
        local jeton = (e.ArkChuteReac or 0) + 1
        e.ArkChuteReac = jeton
        local v = e:GetPos() - sol
        v.z = 0
        local lacet = v:LengthSqr() > 1 and (-v):Angle().y or nil
        local a = { seq = VIC .. "sdg2", t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.05, fout = 0.03, haut = false, lacet = lacet }

        E.EtatAnim(e, a)
        if c and c.Journal then c:Journal("VICTIME %s : sdg2 + dxn0 (%s)", joueur and e:Nick() or e:GetClass(), joueur and "joueur" or "pnj") end
        timer.Simple(VDUREE.sdg2, function()
            if IsValid(e) and e.ArkChuteReac == jeton and (not e:IsPlayer() or e:Alive()) then
                E.EtatAnim(e, { seq = VIC .. "dxn0", t0 = CurTime(), vitesse = 1, boucle = false, fin = 0, fout = 0.1, haut = false, lacet = lacet })
            end
        end)
        timer.Simple(VDUREE.sdg2 + VDUREE.dxn0 + 0.05, function()
            if not IsValid(e) or e.ArkChuteReac ~= jeton then return end
            local s = e[E.PREFIXE .. "_Etat"]
            if s and s.anim and string.sub(tostring(s.anim.seq), 1, #VIC) == VIC then E.EtatAnim(e, nil, 0.1) end
        end)
    end
    local function SolSous(p, ply)
        local tr = util.TraceLine({ start = p + Vector(0, 0, 80), endpos = p - Vector(0, 0, 300), filter = player.GetAll(),
                                    mask = MASK_PLAYERSOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or Vector(p.x, p.y, ply:GetPos().z)
    end
    function F.Crash(c)
        local ply, cfg = c.ply, c.cfg
        local yaw = Angle(0, (c.action and c.action.lacet) or c.lacet, 0)
        local p = E.Forme.Point(c, 55, 0)
        local sol = SolSous(p, ply)
        c:Fx(FX.sol, { pos = sol + Vector(0, 0, 2), ang = yaw, duree = 2.0, libre = true })
        c:Fx(FX.spectacle, { pos = sol + Vector(0, 0, 2), ang = yaw, duree = 3.0, libre = true })
        local fw = yaw:Forward()
        E.FxLibre(FX.couronne, SolSous(sol + fw * COURONNE.avance, ply) + Vector(0, 0, 2), yaw, 2.0, 1)
        local pb = SolSous(sol + fw * BLOC.avance, ply) + Vector(0, 0, 2)
        timer.Simple(BLOC.delai, function()

            E.FxLibre(FX.bloc, pb, yaw, 2.2, (yaw.y + 90) % 360)
            if IsValid(c.ply) then c:SonPos("s_chute_roche_doton.wav", pb, 98) end
        end)
        for _, r in ipairs(ROCHES) do
            local a = Angle(0, yaw.y + r[1], 0)
            local pr = sol + a:Forward() * r[2] + Vector(0, 0, 8)
            timer.Simple(r[3], function() E.FxLibre(FX.roches, pr, a, 2.0, 1) end)
        end

        c:SonPos("s_exp2.wav", sol, 105)
        c:SonPos("s_pl_se_hit_explosion_01.wav", sol, 100)
        c:SonPos("s_lfe.wav", sol, 100)
        c:SonPos("s_pl_se_hit_fire_00.wav", sol, 92)

        if ARK_POSTFX and ARK_POSTFX.Declencher then ARK_POSTFX.Declencher("atterrissage_geant", sol, 1600, nil, { force = 0.9, couleur = Color(70, 150, 255) }) end
        local n = 0

        for _, e in ipairs(c:Cibles(sol + Vector(0, 0, 40), cfg.rayon)) do
            local j = e:IsPlayer()
            if c:Toucher(e, { degats = cfg.degats.crash, cle = "crash", recul = j and cfg.recul_joueur or cfg.recul,
                              haut = j and cfg.haut_joueur or cfg.haut, depuis = sol, recul_entier = true }) then
                n = n + 1

                c:Fx(FX.victime, { pos = e:WorldSpaceCenter(), ang = yaw, duree = 1.0, libre = true })
                c:SonPos("s_hit_s_p400.wav", e:WorldSpaceCenter(), 90)
                F.Victime(c, e, sol)
                local function Etourdir()
                    if not (IsValid(e) and (not e:IsPlayer() or e:Alive())) then return end
                    if e:IsPlayer() and ARK_CC and ARK_CC.Add then ARK_CC.Add(e, "stun", c.jid, cfg.etourdi, ply)
                    elseif E.Immobiliser then E.Immobiliser(e, cfg.etourdi) end
                end

                if j and E.QuandAuSol then E.QuandAuSol(c, e, 2 * cfg.haut_joueur / 600, Etourdir) else timer.Simple(0.45, Etourdir) end
            end
        end
        c:Journal("CHUTE_ECRASANTE crash rayon %d cibles %d au sol %.0f %.0f %.0f", cfg.rayon, n, sol.x, sol.y, sol.z)
        c:Apres(0.42, function(cc) cc:Fin("fin de la chute", true) end)
    end
    D.__fonctions = F
end

E.FormePilotable(D)

PrecacheParticleSystem("arkaia_matatabi_nibi_flammes_k" .. string.format("%02d", math.Round(D.echelle * 10)))
if SERVER then

    for k, f in pairs(D.__fonctions) do E.FORMES[C][k] = f end
end

