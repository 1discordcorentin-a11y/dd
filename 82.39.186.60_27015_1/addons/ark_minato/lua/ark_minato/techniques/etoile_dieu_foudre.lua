-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/etoile_dieu_foudre.lua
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

local E = ARK_MINATO
local C = "etoile_dieu_foudre"
local EU = 0.453
local M = "arkaia_hirai_minato_m1_"
local B = "arkaia_m_beaten_"
local CFG = {

    rayon = 600 * EU, marge = 60, t0 = 0.06, periode = 0.18, t_touche = 0.10, degats = 40, ordre = { 0, 2, 4, 1, 3, 0 },
    echelle_flash = 0.45, echelle_retour = 0.8, rate = 1.7, centre = 88 * EU, rem_duree = 0.20, haut_rayon = 48,

    t_fermeture = 0.24, onde = 0.62, duree = 1.85, postfx_force = 1.0,
    -- l'etoile se referme sur un vrai etourdissement (retour du 27/10/2026 :
    -- « ne stun pas » -- chaque passage ne tenait la cible que 0,48 s)
    stun_duration = 1.0,
    passes = { { M .. "2fou_cmb05d", 0.10 }, { M .. "2fou_cmb03d", 0.0 }, { M .. "2fou_cmb04d", 0.08 } },
    reactions = { B .. "stagger_belly", B .. "left_head", B .. "upfront_head", B .. "right", B .. "stagger_belly" },
}
E.ETOILE_CFG = CFG

local Lancer
if SERVER then
local function Visible(e, v)
    if not IsValid(e) then return end
    e:SetNoDraw(not v)
    local a = e:GetActiveWeapon()
    if IsValid(a) then a:SetNoDraw(not v) end
end
local function Dbg(s) hook.Run(E.PREFIXE .. "_Debug", s) end
local function Sol(pos, filtre)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, 300), mask = MASK_PLAYERSOLID_BRUSHONLY, filter = filtre })
    if tr.Hit and not tr.StartSolid then return tr.HitPos end
    return pos
end

local function Tp(c, dest, lacet, ech, ech_arr)
    local ply = c.ply
    local depart = ply:GetPos()

    local a = c.anim
    if a and E.Remanent then E.Remanent(ply, depart, ply:EyeAngles().y, a.seq, a.rate, a.off + (CurTime() - a.t0) * a.rate, CFG.rem_duree) end
    for _, s in ipairs({ "S_PL_SE_shunshin_02", "S_dash", "Minato_Jump_Vanish" }) do E.SonM1(ply, s) end
    E.FlashM1(c, "depart", depart, ply:EyeAngles().y, ech or CFG.echelle_flash)
    Visible(ply, false)
    ply:AddEffects(EF_NOINTERP)
    ply:SetPos(dest)
    ply:SetLocalVelocity(Vector(0, 0, 0))
    ply:SetEyeAngles(Angle(0, lacet, 0))
    hook.Run(E.PREFIXE .. "_Warp", ply, depart, dest)
    c:Apres(0.02, function(c2) E.FlashM1(c2, "arrivee", ply:GetPos(), ply:EyeAngles().y, ech_arr or ech or CFG.echelle_flash) end)
    c:Apres(0.05, function() if IsValid(ply) then Visible(ply, true) ply:RemoveEffects(EF_NOINTERP) end end)
end

function Lancer(ctx)
    local ply = ctx.ply
    if not (ARK_AA and ARK_AA.JouerAnim and E.FlashM1) then ctx:Fin("ARK_AA absent") return end
    local centre = ply:GetPos()
    local y0 = ply:EyeAngles().y
    ctx.lacet0 = y0
    local filtre = { ply }

    local S = {}
    local mins, maxs = ply:GetHull()
    for k = 0, 4 do
        local dir = Angle(0, y0 + k * 72, 0):Forward()
        local tr = util.TraceHull({ start = centre + Vector(0, 0, 18), endpos = centre + Vector(0, 0, 18) + dir * CFG.rayon, mins = mins, maxs = maxs,
            mask = MASK_PLAYERSOLID, filter = filtre })
        S[k] = Sol(tr.HitPos, filtre) + Vector(0, 0, 2)
    end
    local H = Vector(0, 0, CFG.haut_rayon)
    ARK_AA.JouerAnim(ply, M .. "2fou_cmb04d", 1.2, 0.08, false, 0.05, 0.05)
    ctx.anim = { seq = M .. "2fou_cmb04d", rate = 1.2, off = 0.08, t0 = CurTime() }
    ply.ArkMin_EtoileInvul = CurTime() + CFG.duree
    local n = #CFG.ordre
    for i, k in ipairs(CFG.ordre) do
        ctx:Apres(CFG.t0 + (i - 1) * CFG.periode, function(c)
            if not IsValid(ply) then return end
            local b = S[k]

            local v = centre - b
            v.z = 0
            Tp(c, b, v:LengthSqr() > 1 and v:Angle().y or y0)

            if i > 1 and E.RFB_Rayon then E.RFB_Rayon(S[CFG.ordre[i - 1]] + H, b + H) end
            local p = CFG.passes[((i - 1) % #CFG.passes) + 1]
            ARK_AA.JouerAnim(ply, p[1], CFG.rate, p[2], false, 0.04, 0.04)
            c.anim = { seq = p[1], rate = CFG.rate, off = p[2], t0 = CurTime() }
            if i == 1 then return end
            local h = i - 1
            c:Apres(CFG.t_touche - 0.06, function() E.SonM1(ply, "S_PL_SE_swing_small_00") end)

            c:Apres(CFG.t_touche, function(c2)
                local nb = 0
                for _, cible in ipairs(c2:Cibles(centre, CFG.rayon + CFG.marge)) do
                    ARK_AA.Arreter(cible)
                    -- PETIT STUN A CHAQUE PASSAGE (retour du 29/10/2026) : sonnee
                    -- (ni coup ni technique) ET clouee sur place -- elle ne sort
                    -- plus de l'etoile en marchant. Un « root » sans animation : les
                    -- reactions aux coups restent visibles ; le vrai etourdissement
                    -- tombe a la fermeture.
                    ARK_AA.Etourdir(cible, CFG.periode + 0.3)
                    ARK_AA.Etourdir(cible, CFG.periode + 0.3, ply, "root")
                    if c2:Toucher(cible, { degats = c2.cfg.degats or CFG.degats, cle = "etoile_" .. h, depuis = ply:GetPos() }) then nb = nb + 1 end
                    if cible:Alive() then ARK_AA.JouerAnim(cible, CFG.reactions[h], 1, 0, false, 0.06, 0.2) end
                    if E.ImpactCoup then pcall(E.ImpactCoup, cible, cible:WorldSpaceCenter(), "kunai", ply) end
                end
                Dbg(string.format("ETOILE branche %d : %d ennemi(s) touche(s)", h, nb))
            end)
        end)
    end

    ctx:Apres(CFG.t0 + (n - 1) * CFG.periode + CFG.t_fermeture, function(c)
        if not IsValid(ply) then return end
        Tp(c, centre + Vector(0, 0, 2), y0, CFG.echelle_flash, CFG.echelle_retour)
        ARK_AA.JouerAnim(ply, M .. "3mnt_cma03e", 1.3, 0, false, 0.05, 0.25)
        if E.RFB_Rayon then
            for i = 2, n do E.RFB_Rayon(S[CFG.ordre[i - 1]] + H, S[CFG.ordre[i]] + H, true) end
        end
        if E.RFB_Onde then E.RFB_Onde(Sol(centre, filtre), CFG.onde, y0) end
        if ARK_POSTFX and ARK_POSTFX.Declencher then
            ARK_POSTFX.Declencher("coup_geant", centre, 1800, ply, { force = CFG.postfx_force })
        end
        local stun = tonumber(c.cfg.stun_duration) or CFG.stun_duration
        for _, cible in ipairs(c:Cibles(centre, CFG.rayon + CFG.marge)) do
            if cible:Alive() then
                -- etourdie : le jeu joue sa propre pose ; sinon (immunite...) le recul
                if not (stun > 0 and ARK_AA.Etourdir(cible, stun, ply, "stun")) then
                    ARK_AA.JouerAnim(cible, B .. "stagger_belly", 1, 0, false, 0.05, 0.25)
                end
            end
        end
        Dbg("ETOILE fermeture : retour au centre, impulsion des 5 rayons")
    end)
    ctx:Apres(CFG.duree, function(c) c:Fin("fini", true) end)
end

hook.Add("EntityTakeDamage", "ArkMin_Etoile", function(cible, dmg)
    if not cible:IsPlayer() or (cible.ArkMin_EtoileInvul or 0) <= CurTime() then return end
    if dmg:GetAttacker() == cible then return end
    dmg:SetDamage(0)
end)
end

E.Definir(C, {
    nom = "Étoile du Dieu de la Foudre",
    instructions = "Clic gauche : étoile Hiraishin autour de toi (6 m) : 5 branches de lumière, chaque ennemi de la zone est frappé à chaque branche, retour au centre",
    gel = true,
    duree_max = 3,
    commun = {},

    niveaux = { [1] = { chakra = 90, recharge = 50 } },
    Lancer = Lancer,
    Nettoyer = function(ctx, motif)
        local ply = ctx.ply
        if IsValid(ply) then
            ply:SetNoDraw(false)
            ply:RemoveEffects(EF_NOINTERP)
            ply.ArkMin_EtoileInvul = nil
        end
    end,
})

