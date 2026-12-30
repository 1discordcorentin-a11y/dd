-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/ascension.lua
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
local C = "ascension"
local EU = 0.453
local M = "arkaia_hirai_minato_m1_"
local P = "arkaia_minato_asc_"
local P0, K1 = "S_PL_SE_hit_punch_00", "S_PL_SE_hit_kick_01"
local B_ = "arkaia_m_beaten_"
local THROW, SW_S = "S_PL_SE_throw_katana_00", "S_PL_SE_swing_small_00"
local FX_COUP = "arkaia_minato_hirai_coup_fort"
local FX_SOL, FX_TRAINEE, FX_TRAINEE_FIN = "arkaia_minato_asc_sol", "arkaia_minato_asc_trainee", "arkaia_minato_asc_trainee_fin"
local FX_DOTON = "arkaia_minato_asc_doton"
local PCF_ASC = "particles/arkaia_minato_asc_fx.pcf"
local MDL_ANIMS = "models/slayn/arkaia/arkaia_minato/anims/arkaia_minato_anims.mdl"
local NET_VOL = "ArkMin_AscVol"
game.AddParticles("particles/arkaia_minato_hirai_impacts.pcf")
game.AddParticles(PCF_ASC)
game.AddParticles("particles/arkaia_minato_asc_doton.pcf")
for _, s in ipairs({ FX_COUP, FX_SOL, FX_TRAINEE, FX_TRAINEE_FIN, FX_DOTON }) do ARK_AA.PrecacheSysteme(s) end

local DUREES = {
    [P .. "pin0"] = 1.9667, [P .. "dmg1"] = 0.4667, [P .. "dga0"] = 0.3000, [P .. "dga2"] = 0.6333, [P .. "fal0"] = 0.3000,
    [P .. "fal1"] = 0.3000, [P .. "col0"] = 0.9667, [P .. "col4"] = 0.9667, [P .. "kno0"] = 1.6333, [P .. "dwn1"] = 0.8667,
    [P .. "dxn0"] = 0.5333, [P .. "dxn1"] = 0.8000, [P .. "col1"] = 1.3000, [P .. "ddg0"] = 0.4667,
    [P .. "m_saisie"] = 0.5667, [P .. "v_saisie"] = 0.5667,
}
E.ASC_DUREES = DUREES

local CFG = {
    portee = 400 * EU, cone = 45, contact = 100 * EU, contact_saisie = 40,
    -- saisie a distance : teleportation au contact, meme portee que l'eclair dans le dos
    portee_tp = 2500 * EU, cone_tp = 20,
    hauteur = 1000, hauteur_min = 50,
    rate_saisie = 1.6, t_coup = 0.12,

    bonds = { { 0.12, 60, 30 }, { 0.24, -20, -75 }, { 0.36, 55, 40 }, { 0.48, -45, -60 }, { 0.60, 50, 55 }, { 0.72, -60, -35 },
              { 0.84, 40, 45 }, { 1.0, -80, 0 } },
    lat_bas = 0.7,
    t_vol = 0.15, t_vol_sommet = 0.30,
    t_suspens = 0.04,
    t_touche = 0.11, rate = 2.0,
    passes = {
        { M .. "2fou_cmb05d", 0.10, SW_S, P0 },
        { M .. "2fou_cmb03d", 0.0, SW_S, "S_PL_SE_hit_kick_00" },
        { M .. "2fou_cmb04d", 0.08, THROW, "S_PL_SE_hit_punch_01" },
    },
    cotes = { 90, -90, 180 },
    echelle_flash = 0.6, rem_duree = 0.28,
    degats_coup = 20, degats_final = 140,
    t_dessus = 0.08, t_poing = 0.10, rate_plongeon = 1.7,

    t_charge = 0.34, rate_charge = 0.55, onde_air = 0.32, onde_sol = 1.0, doton_echelle = 1.5, rebond = 46,
    postfx_force = 0.85, postfx_couleur = Color(255, 228, 70), rate_ecrase = 1.0,

    onde_rayon = 320, onde_degats = 60, poing_ventre = Vector(-15, 11, 27), tenue_poing = 0.10, t_pose = 0.16,

    retard_vue = 1.0,
    dessus = { -60, 0, 180 },
    recul_sol = 90,
    v_chute_moy = 2100, t_chute_min = 0.12, t_chute_max = 0.5,
    v_tenue = P .. "dmg1", v_air = P .. "dga2", v_chute = P .. "fal0", v_ecrase = P .. "col0", v_sol = P .. "kno0", v_releve = P .. "dxn0",
    rate_sol = 1.4, v3_kno = 0.62, v3_releve = 1.10,
    -- secondes apres l'impact au sol ou Minato est rendu au joueur (sa
    -- reception prend au plus tenue_poing + t_pose = 0,27 s)
    t_liberation = 0.35,
    recharge_rate = 5,

    cam_lacet = -37, cam_lacet_b = 20, cam_dist = 220, cam_dist_max = 600, cam_haut = 40,
    cam_haut_sommet = 300, cam_marge_sommet = -40, cam_dist_sommet = 260, cam_lacet_sol = 50,

    cam_sol_vise = 160, cam_sol_dist = 330, cam_sol_haut = -95, cam_sol_coupe = 0.66,
}
E.ASC_CFG = CFG

local function PosVol(v, s)
    local a, b = v.a, v.b
    local h, z
    if v.m == 2 then
        h = 0.4 * s + 0.6 * s * s
        z = h
    else
        local u = 1 - s
        h = 1 - u * u
        z = 1 - u * u * u
    end
    return Vector(a.x + (b.x - a.x) * h, a.y + (b.y - a.y) * h, a.z + (b.z - a.z) * z)
end
E.AscPosVol = PosVol

local VMAX = 3400
hook.Add("Move", "ArkMin_AscVol", function(ply, mv)
    local v = ply.ArkMin_AscVol
    if not v then return end
    local t = CurTime()
    if t > v.fin then ply.ArkMin_AscVol = nil return end
    local dt = FrameTime()
    if dt <= 0 then dt = engine.TickInterval() end
    local s = math.Clamp((t + dt - v.t0) / v.d, 0, 1)
    local vel = (PosVol(v, s) - mv:GetOrigin()) / dt
    if vel:LengthSqr() > VMAX * VMAX then vel:Normalize() vel:Mul(VMAX) end
    mv:SetVelocity(vel)
end)

if CLIENT then
    net.Receive(NET_VOL, function()
        local a, b, t0, d, m, fin = net.ReadVector(), net.ReadVector(), net.ReadFloat(), net.ReadFloat(), net.ReadUInt(2), net.ReadFloat()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        ply.ArkMin_AscVol = d > 0 and { a = a, b = b, t0 = t0, d = d, m = m, fin = fin } or nil
    end)

end

local function Enregistrer()
    if not (ARK_AA and ARK_AA.Config) then return false end
    local K = ARK_AA.Config
    K.MODELES_ANIM = K.MODELES_ANIM or {}

    if not table.HasValue(K.MODELES_ANIM, MDL_ANIMS) then table.insert(K.MODELES_ANIM, MDL_ANIMS) end
    ARK_AA.DureeSeq = ARK_AA.DureeSeq or {}
    for k, v in pairs(DUREES) do ARK_AA.DureeSeq[k] = v end
    if CLIENT and K.FX_PCF_DISPO then
        K.MINATO_SENKO = K.MINATO_SENKO or {}
        for _, s in ipairs({ FX_SOL, FX_TRAINEE, FX_TRAINEE_FIN, FX_COUP }) do
            K.FX_PCF_DISPO[s] = true
            K.MINATO_SENKO[s] = true
        end
    end
    return true
end
Enregistrer()

hook.Add("Initialize", "ArkMin_AscEnreg", function() Enregistrer() end)
hook.Add("InitPostEntity", "ArkMin_AscEnreg", function() Enregistrer() end)

local Lancer
if SERVER then
util.AddNetworkString(NET_VOL)

local POSE, SUIT_POS = 0, 2
local CENTRE = 88 * EU
local function FxAA(sys, mode, suivi, wpos, wang, duree)
    if util.NetworkStringToID("ark_aa_fxn") == 0 then return E.FxLibre(sys, wpos, wang, duree, 1) end
    local lpos = mode ~= POSE and IsValid(suivi) and (wpos - (suivi:GetPos() + Vector(0, 0, CENTRE))) or Vector(0, 0, 0)
    net.Start("ark_aa_fxn")
        net.WriteString(sys)
        net.WriteString("")
        net.WriteUInt(mode, 2)
        net.WriteEntity(mode ~= POSE and suivi or NULL)
        net.WriteVector(lpos)
        net.WriteAngle(wang)
        net.WriteVector(wpos)
        net.WriteAngle(wang)
        net.WriteFloat(duree or 1.5)
    local rf = RecipientFilter()
    rf:AddPVS(wpos)
    if IsValid(suivi) then rf:AddPVS(suivi:WorldSpaceCenter()) end
    net.Send(rf)
end

hook.Add("EntityTakeDamage", "ArkMin_Ascension", function(cible, dmg)
    if not cible:IsPlayer() then return end

    if (cible.ArkMin_AscInvul or 0) > CurTime() and dmg:GetAttacker() ~= cible then
        dmg:SetDamage(0)
        dmg:SetDamageForce(Vector(0, 0, 0))
    end
end)
hook.Add("GetFallDamage", "ArkMin_Ascension", function(ply)
    if (ply.ArkMin_AscChute or 0) > CurTime() then return 0 end
end)

local volsPnj = {}
hook.Add("Tick", "ArkMin_AscVolPnj", function()
    if next(volsPnj) == nil then return end
    local t = CurTime()
    for e, v in pairs(volsPnj) do
        if not IsValid(e) or e.ArkMin_AscVol ~= v or t > v.fin then volsPnj[e] = nil
        else e:SetPos(PosVol(v, math.Clamp((t - v.t0) / v.d, 0, 1))) end
    end
end)

local function Vol(ent, a, b, d, mode, tenir)
    if not IsValid(ent) then return end
    local t0 = CurTime()
    local v = { a = Vector(a), b = Vector(b), t0 = t0, d = math.max(d, 0.01), m = mode or 1 }
    v.fin = t0 + v.d + (tenir or 0)
    ent.ArkMin_AscVol = v
    if ent.ArkAA_Mv then ARK_AA.Elan(ent, Vector(0, 0, 0), 0) end
    if ent:IsPlayer() then
        if not ent:IsBot() then
            net.Start(NET_VOL)
                net.WriteVector(v.a) net.WriteVector(v.b) net.WriteFloat(t0) net.WriteFloat(v.d) net.WriteUInt(v.m, 2) net.WriteFloat(v.fin)
            net.Send(ent)
        end
    else
        volsPnj[ent] = v
    end
end
local function FinVol(ent)
    if not IsValid(ent) or not ent.ArkMin_AscVol then return end
    ent.ArkMin_AscVol = nil
    volsPnj[ent] = nil
    if ent:IsPlayer() and not ent:IsBot() then
        net.Start(NET_VOL)
            net.WriteVector(Vector(0, 0, 0)) net.WriteVector(Vector(0, 0, 0)) net.WriteFloat(0) net.WriteFloat(0) net.WriteUInt(0, 2) net.WriteFloat(0)
        net.Send(ent)
    end
end

local function Tenir(ent, pos, duree) Vol(ent, pos, pos, 0.01, 1, duree or 1.5) end

local function Visible(e, v)
    if not IsValid(e) then return end
    e:SetNoDraw(not v)
    local a = e:IsPlayer() and e:GetActiveWeapon()
    if IsValid(a) then a:SetNoDraw(not v) end
end

local function Hauteur(e, pieds, voulu, filtre)
    local mins, maxs = e:OBBMins(), e:OBBMaxs()
    local tr = util.TraceHull({ start = pieds + Vector(0, 0, 2), endpos = pieds + Vector(0, 0, voulu), mins = mins, maxs = maxs,
        mask = MASK_PLAYERSOLID, filter = filtre })
    if tr.StartSolid then return 0 end
    return math.max(0, (tr.HitPos.z - pieds.z) - 4)
end

local function CoqueLibre(e, pos, filtre)
    local mins, maxs = e:OBBMins(), e:OBBMaxs()
    local tr = util.TraceHull({ start = pos, endpos = pos, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID, filter = filtre })
    return not tr.StartSolid
end

local function Libre(e, a, b, filtre)
    local mins, maxs = e:OBBMins(), e:OBBMaxs()
    local up = Vector(0, 0, 2)
    local tr = util.TraceHull({ start = a + up, endpos = b + up, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID, filter = filtre })
    return not tr.StartSolid and tr.Fraction >= 1
end

local function SolSous(e, pos, bas, filtre)
    local mins, maxs = e:OBBMins(), e:OBBMaxs()
    local tr = util.TraceHull({ start = pos + Vector(0, 0, 2), endpos = pos - Vector(0, 0, bas), mins = mins, maxs = maxs,
        mask = MASK_PLAYERSOLID, filter = filtre })
    if tr.StartSolid or not tr.Hit then return nil end
    return tr.HitPos + Vector(0, 0, 1)
end

local function Dbg(s) hook.Run(E.PREFIXE .. "_Debug", s) end
local function Son(ent, nom, vol) if ARK_AA.EmettreSon then ARK_AA.EmettreSon(ent, "ark_aa/" .. nom .. ".wav", 100, vol or 0.5) end end

local function AnimM(c, seq, rate, off, boucle, fin, fout)
    ARK_AA.JouerAnim(c.ply, seq, rate, off or 0, boucle, fin, fout)
    c.anim = { seq = seq, rate = rate, off = off or 0, t0 = CurTime() }
end

local function Coup(c, cible, degats, cle, typ, reaction, son, rate)
    if not IsValid(cible) or not cible:Alive() then return end
    ARK_AA.Arreter(cible)
    c:Toucher(cible, { degats = degats, cle = cle, depuis = c.ply:GetPos() })

    if E.ImpactCoup then pcall(E.ImpactCoup, cible, cible:WorldSpaceCenter(), typ or "coup", c.ply) elseif son then Son(cible, son, 0.5) end
    if reaction and cible:Alive() then ARK_AA.JouerAnim(cible, reaction, rate or 1.3, 0, false, 0.04, 0.1) end
end

local function FaceA(cible, ply)
    if not (IsValid(cible) and cible:IsPlayer() and IsValid(ply)) then return end
    local d = ply:GetPos() - cible:GetPos()
    d.z = 0
    if d:LengthSqr() > 1 then cible:SetEyeAngles(Angle(0, d:Angle().y, 0)) end
end

local function Tp(c, dest, vise, sansRemanent)
    local ply = c.ply
    local depart = ply:GetPos()
    local a = c.anim
    if a and not sansRemanent and E.Remanent then
        E.Remanent(ply, depart, ply:EyeAngles().y, a.seq, a.rate, a.off + (CurTime() - a.t0) * a.rate, CFG.rem_duree)
    end
    for _, s in ipairs({ "S_PL_SE_shunshin_02", "S_dash", "Minato_Jump_Vanish" }) do E.SonM1(ply, s) end
    E.FlashM1(c, "depart", depart, ply:EyeAngles().y, CFG.echelle_flash)
    Visible(ply, false)
    ply:AddEffects(EF_NOINTERP)
    ply:SetPos(dest)
    ply:SetLocalVelocity(Vector(0, 0, 0))
    local an = (vise - (dest + Vector(0, 0, CENTRE))):Angle()
    ply:SetEyeAngles(Angle(math.Clamp(math.NormalizeAngle(an.p), -89, 89), an.y, 0))
    hook.Run(E.PREFIXE .. "_Warp", ply, depart, dest)
    c:Apres(0.02, function(c2) E.FlashM1(c2, "arrivee", ply:GetPos(), ply:EyeAngles().y, CFG.echelle_flash) end)
    c:Apres(0.05, function() if IsValid(ply) then Visible(ply, true) ply:RemoveEffects(EF_NOINTERP) end end)
end

local function Ecart(dir) return 34 / math.max(math.abs(dir.x), math.abs(dir.y), 0.7) end

local function PlaceAir(c, base, y)
    local ply, cible = c.ply, c.cible
    local filtre = { ply, cible }
    for _, dr in ipairs({ 0, 14, 30 }) do
        for _, da in ipairs({ 0, 30, -30, 60, -60, 100, -100, 140, -140, 180 }) do
            local f = Angle(0, y + da, 0):Forward()
            local p = base + f * (math.max(CFG.contact, Ecart(f)) + dr) + Vector(0, 0, 1)
            if CoqueLibre(ply, p, filtre) then return p end
        end
    end
    local f = Angle(0, y, 0):Forward()
    return base + f * math.max(CFG.contact, Ecart(f)) + Vector(0, 0, 1)
end

local function Trajet(c)
    local ply, cible = c.ply, c.cible
    local filtre = { ply, cible }
    local av = Angle(0, c.axe, 0)
    local f, r = av:Forward(), av:Right()
    local lat = c.h >= 150 and 1 or CFG.lat_bas
    local Q = { Vector(c.h0v) }
    for k, b in ipairs(CFG.bonds) do
        local A = Q[k]
        local z = c.h0v.z + c.h * b[1]
        local B
        for _, s in ipairs({ 1, 0.6, 0.3, 0 }) do
            local p = A + (f * b[2] + r * b[3]) * (s * lat)
            p.z = z
            if c.h <= 0 then p = SolSous(cible, p + Vector(0, 0, 30), 90, filtre) or p end
            local coin = Vector(A.x, A.y, p.z)
            if Libre(cible, A, coin, filtre) and Libre(cible, coin, p, filtre) then B = p break end
        end
        Q[k + 1] = B or Vector(A)
    end
    return Q
end

-- Debout sur la tete d'un joueur, le moteur dit « au sol » : la reception ne
-- replacait pas Minato, qui finissait perche sur sa cible (retour du 27/10/2026).
local function SurUnJoueur(ply)
    local g = ply:GetGroundEntity()
    return IsValid(g) and g:IsPlayer()
end

local function Ecraser(c)
    local ply, cible = c.ply, c.cible
    if c.ecrase or not IsValid(cible) or not IsValid(ply) then return end
    c.ecrase = true
    local filtre = { ply, cible }
    local lacet = ply:EyeAngles().y
    if cible:IsPlayer() then cible:SetEyeAngles(Angle(0, lacet, 0)) end
    local pv, pa = cible:GetPos(), ply:GetPos()
    local bas = math.max(pv.z - c.h0v.z, 0) + 300
    local G = SolSous(cible, pv, bas, filtre) or Vector(c.h0v.x, c.h0v.y, c.h0v.z + 1)
    local hv = math.max(pv.z - G.z, 0)
    local tv = hv > 4 and math.Clamp(hv / CFG.v_chute_moy, CFG.t_chute_min, CFG.t_chute_max) or 0

    local fa = Angle(0, c.axe, 0):Forward()
    local arr = G - fa * math.max(CFG.recul_sol, Ecart(fa))
    local Gm = SolSous(ply, Vector(arr.x, arr.y, math.max(pa.z, G.z + 40)), bas + 200, filtre)
    if not Gm or not CoqueLibre(ply, Gm, filtre) then Gm = nil end
    ARK_AA.Etourdir(cible, tv + 2.0)

    local R = (tv > 0.02 and E.RetardClient) and E.RetardClient() * CFG.retard_vue or 0
    local dec = pa - pv
    if tv > 0.02 then
        Vol(cible, pv, G, tv, 2, 0.4)
        Tenir(ply, pa, R + 0.02)
        c:Apres(R, function()
            if not IsValid(ply) then return end
            Vol(ply, pa, G + dec, tv, 2, CFG.tenue_poing + 0.1)
            FxAA(FX_TRAINEE, SUIT_POS, ply, pa, Angle(0, lacet, 0), tv + 0.3)
        end)

        if c.h >= 150 and E.CameraCine and ply:IsPlayer() then
            c:Apres(tv * CFG.cam_sol_coupe, function(c2)
                E.CameraCine(ply, G + Vector(0, 0, CFG.cam_sol_vise), Angle(0, c2.axe + CFG.cam_lacet_sol, 0):Forward(), tv + R + 1.6,
                    CFG.cam_sol_dist, CFG.cam_sol_haut)
            end)
        end
    end
    Dbg(string.format("ASC chute a deux : cible %.0f u, Minato %.0f u, %.2f s (retard client %.2f s)", hv, math.max(pa.z - G.z, 0), tv, R))
    c:Apres(tv, function()
        if not IsValid(cible) then return end
        FinVol(cible)
        ARK_AA.Gravite(cible, 1)
        ARK_AA.Arreter(cible)
        if cible:GetPos().z - G.z > 6 and CoqueLibre(cible, G, filtre) then cible:SetPos(G) cible:SetLocalVelocity(Vector(0, 0, 0)) end
    end)
    c:Apres(tv + R, function(c2)
        if not IsValid(cible) then return end
        local sol = Vector(G.x, G.y, G.z - 1)

        Coup(c2, cible, c2.cfg.degats_final or CFG.degats_final, "asc_final", "final", nil, K1)
        if cible:Alive() then
            ARK_AA.JouerAnim(cible, CFG.v_ecrase, CFG.rate_ecrase, 0, false, 0.04, 0.12)

            if CFG.rebond > 0 and CoqueLibre(cible, G + Vector(0, 0, CFG.rebond), filtre) then
                Vol(cible, G, G + Vector(0, 0, CFG.rebond), 0.14, 1, 0)
                c2:Apres(0.14, function()
                    if IsValid(cible) then Vol(cible, G + Vector(0, 0, CFG.rebond), G, 0.16, 2, 0.04) end
                end)
            end
        end

        local nb = 0
        for _, e in ipairs(c2:Cibles(sol + Vector(0, 0, 40), CFG.onde_rayon)) do
            if e ~= cible and e ~= ply then
                ARK_AA.Arreter(e)
                if c2:Toucher(e, { degats = c2.cfg.onde_degats or CFG.onde_degats, cle = "asc_onde", depuis = sol }) then nb = nb + 1 end
                if e:Alive() then ARK_AA.JouerAnim(e, B_ .. "stagger_belly", 1, 0, false, 0.05, 0.25) end
                if E.ImpactCoup then pcall(E.ImpactCoup, e, e:WorldSpaceCenter(), "coup", ply) end
            end
        end
        if nb > 0 then Dbg(string.format("ASC onde de choc : %d ennemi(s) autour touche(s)", nb)) end
        local function Reception()
            if not IsValid(ply) or c2.recu then return end
            c2.recu = true
            FinVol(ply)
            if c2.groupe0 then ply:SetCollisionGroup(c2.groupe0) c2.groupe0 = nil end
            if not ply:OnGround() or SurUnJoueur(ply) then
                local base = Gm or Vector(arr.x, arr.y, sol.z + 2)
                if CoqueLibre(ply, base, filtre) then ply:SetPos(base) ply:SetLocalVelocity(Vector(0, 0, 0))
                elseif E.ArriveeSure then local s = E.ArriveeSure(ply, base, Vector(0, 0, 1), 24) if s then ply:SetPos(s) end end
                Dbg("ASC Minato pose au sol (reception en l'air)")
            end
            AnimM(c2, M .. "3mnt_cma03e", CFG.rate_sol, 0, false, 0.05, 0.2)
            ARK_AA.Gravite(ply, 1)
            ARK_AA.Arreter(ply)
            FxAA(FX_TRAINEE_FIN, POSE, nil, ply:GetPos(), Angle(0, lacet, 0), 0.8)
        end
        if (ply:OnGround() and not SurUnJoueur(ply)) or tv <= 0.02 then Reception() else
            c2:Apres(CFG.tenue_poing, function(c3)
                if not IsValid(ply) or c3.recu then return end
                local base = Gm or Vector(arr.x, arr.y, sol.z + 2)
                Vol(ply, ply:GetPos(), base, CFG.t_pose, 2, 0.05)
                c3:Apres(CFG.t_pose + 0.01, function() Reception() end)
            end)
        end
        FxAA(FX_SOL, POSE, nil, sol, Angle(0, lacet, 0), 2.0)

        E.FxLibre(FX_DOTON, sol + Vector(0, 0, 2), Angle(0, lacet, 0), 4.0, CFG.doton_echelle)
        if E.RFB_Onde then E.RFB_Onde(sol, CFG.onde_sol, lacet) end
        Son(cible, "S_PL_SE_break_rock_00", 0.75)
        if ARK_POSTFX and ARK_POSTFX.Declencher then
            ARK_POSTFX.Declencher("atterrissage_geant", sol, 2600, ply, { force = CFG.postfx_force, couleur = CFG.postfx_couleur })
        else
            util.ScreenShake(sol, 8, 22, 0.6, 900)
        end
        Dbg(string.format("ASC_T impact %.3f", CurTime() - c2.t0))
        Dbg(string.format("ASC impact au sol (xy depart %.1f u)", (Vector(cible:GetPos().x, cible:GetPos().y, 0) - Vector(c2.h0v.x, c2.h0v.y, 0)):Length()))
    end)
    tv = tv + R
    -- MINATO EST LIBRE DES QU'IL TOUCHE LE SOL (retour du 29/10/2026 : « une
    -- securite me bloque, le PvP n'est pas fluide »). La technique durait
    -- jusqu'a ce que la victime se releve, ~1,5 s apres l'impact, lanceur gele
    -- et toute autre technique refusee. La suite de la victime (au sol, puis
    -- relevee) se joue desormais sur des minuteurs a elle.
    local function SuiteVictime(delai, fn)
        timer.Simple(delai, function() if IsValid(cible) and cible:Alive() then fn() end end)
    end
    SuiteVictime(tv + CFG.v3_kno, function() ARK_AA.JouerAnim(cible, CFG.v_sol, 1, 0, true, 0.08, 0.1) end)
    SuiteVictime(tv + CFG.v3_releve, function() ARK_AA.JouerAnim(cible, CFG.v_releve, CFG.rate_sol, 0, false, 0.08, 0.2) end)
    timer.Simple(tv + CFG.v3_releve + DUREES[CFG.v_releve] / CFG.rate_sol + 0.03, function()
        if not IsValid(cible) then return end
        FinVol(cible)
        ARK_AA.Gravite(cible, 1)
        local p = cible:GetPos()
        Dbg(string.format("ASC cible reposee : ecart au depart %.1f u (xy) sol=%s", (Vector(p.x, p.y, 0) - Vector(c.h0v.x, c.h0v.y, 0)):Length(),
            tostring(cible:OnGround())))
    end)
    c:Apres(tv + CFG.t_liberation, function(c2)
        Dbg(string.format("ASC_T liberation %.3f", CurTime() - c2.t0))
        if IsValid(ply) then FinVol(ply) ARK_AA.Gravite(ply, 1) end
        if c2.groupe0 and IsValid(ply) then ply:SetCollisionGroup(c2.groupe0) c2.groupe0 = nil end
        if IsValid(ply) and not CoqueLibre(ply, ply:GetPos(), { ply }) then
            local s = E.ArriveeSure and E.ArriveeSure(ply, ply:GetPos(), Vector(0, 0, 1), 24)
            if s then ply:SetPos(s) end
            Dbg("ASC Minato decoince -> " .. tostring(s))
        end
        -- dernier filet : toujours perche sur un joueur -> pose au sol, derriere la cible
        if IsValid(ply) and SurUnJoueur(ply) then
            local base = Gm or Vector(arr.x, arr.y, G.z + 2)
            if CoqueLibre(ply, base, { ply, cible }) then ply:SetPos(base)
            elseif E.ArriveeSure then local s = E.ArriveeSure(ply, base, Vector(0, 0, 1), 24) if s then ply:SetPos(s) end end
            ply:SetLocalVelocity(Vector(0, 0, 0))
            Dbg("ASC Minato descendu de la tete de la cible")
        end
        if E.CameraCineFin and IsValid(ply) then E.CameraCineFin(ply) end
        c2:Fin("fini", true)
    end)
end

local function Final(c)
    local ply, cible = c.ply, c.cible
    if not IsValid(cible) or not cible:Alive() then c:Fin("cible perdue") return end
    local filtre = { ply, cible }
    local av = Angle(0, c.axe, 0)
    local pv = c.Q[#c.Q]

    local fa = av:Forward()
    local pv_ = CFG.poing_ventre
    local pa = c.h >= 150 and (pv + fa * pv_.x + av:Right() * pv_.y + Vector(0, 0, pv_.z)) or (pv - fa * Ecart(fa))

    if c.h >= 150 then c.groupe0 = c.groupe0 or ply:GetCollisionGroup() ply:SetCollisionGroup(COLLISION_GROUP_WEAPON) end
    local mins, maxs = ply:OBBMins(), ply:OBBMaxs()
    local tra = util.TraceHull({ start = pv + Vector(0, 0, 4), endpos = pa, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = filtre })
    pa = tra.HitPos
    ARK_AA.Gravite(ply, c.h > 0 and 0 or 1)
    Tp(c, pa, pv + Vector(0, 0, CENTRE))

    AnimM(c, M .. "3mnt_cma03s", CFG.rate_charge, 0.12, false, 0.03, 0.05)
    if E.RFB_Poing then E.RFB_Poing(ply, CFG.t_poing + CFG.t_charge + 0.06) end
    if c.h > 0 then Tenir(ply, pa, CFG.t_poing + CFG.t_charge + 0.5) end
    c:Apres(CFG.t_poing + CFG.t_charge, function(c2)
        if not IsValid(cible) then return end
        Dbg(string.format("ASC_T poing %.3f", CurTime() - c2.t0))
        AnimM(c2, M .. "3mnt_cma03l", 1, 0, true, 0.04, 0.05)
        E.SonM1(ply, SW_S)
        if E.ImpactCoup then pcall(E.ImpactCoup, cible, cible:WorldSpaceCenter(), "final", ply) else Son(cible, "S_PL_SE_hit_punch_01", 0.5) end

        if E.RFB_Onde then E.RFB_Onde(cible:WorldSpaceCenter() - Vector(0, 0, 6), CFG.onde_air, c2.axe) end
        if ARK_POSTFX and ARK_POSTFX.Declencher then
            ARK_POSTFX.Declencher("coup_geant", cible:WorldSpaceCenter(), 2200, ply, { force = 0.7 })
        end
        if cible:Alive() then ARK_AA.JouerAnim(cible, CFG.v_chute, 1, 0, true, 0.05, 0.08) end
        Ecraser(c2)
    end)
end

local function Frapper(c, k)
    local ply, cible = c.ply, c.cible
    if not IsValid(cible) or not cible:Alive() then c:Fin("cible perdue") return end
    local dvol = k == #CFG.bonds and CFG.t_vol_sommet or CFG.t_vol
    if k == 1 then
        Coup(c, cible, c.cfg.degats_coup or CFG.degats_coup, "asc_sol", "coup", CFG.v_tenue, P0, 1.3)
    else
        Coup(c, cible, c.cfg.degats_coup or CFG.degats_coup, "asc_air_" .. k, "kunai", CFG.v_air, CFG.passes[(k - 2) % #CFG.passes + 1][4], 2.0)
    end
    if not cible:Alive() then return end
    FaceA(cible, ply)
    local A, B = cible:GetPos(), c.Q[k + 1]
    if c.h > 0 then ARK_AA.Gravite(cible, 0) end
    if k == 1 and c.h > 0 and cible:IsPlayer() then cible:SetPos(A + Vector(0, 0, 2)) A = A + Vector(0, 0, 2) end
    Vol(cible, A, B, dvol, 1, 3)
    Dbg(string.format("ASC coup %d : bond vers +%.0f u (hauteur), %.0f u de cote, %.2f s", k, B.z - c.h0v.z,
        Vector(B.x - A.x, B.y - A.y, 0):Length(), dvol))
end

local function Passe(c, k)
    local ply, cible = c.ply, c.cible
    if not IsValid(cible) or not cible:Alive() then c:Fin("cible perdue") return end
    local Pk, Pn = c.Q[k], c.Q[k + 1]
    local d = Pn - Pk
    d.z = 0
    local y = d:LengthSqr() > 400 and (d:Angle().y + 180) or (c.axe + CFG.cotes[(k - 2) % #CFG.cotes + 1])
    local dest = PlaceAir(c, Pk, y)
    Tp(c, dest, Pk + Vector(0, 0, CENTRE))
    if c.h > 0 then Tenir(ply, dest, CFG.t_vol + 0.4) end
    local p = CFG.passes[(k - 2) % #CFG.passes + 1]
    AnimM(c, p[1], CFG.rate, math.max(0, p[2]), false, 0.06, 0.06)
    c:Apres(math.max(CFG.t_touche - 0.06, 0.02), function() E.SonM1(ply, p[3]) end)
    Dbg(string.format("ASC TP %d : Minato a %.0f u du point d'arrivee (cible encore a %.0f u)", k, dest:Distance(Pk), cible:GetPos():Distance(Pk)))
end

function Lancer(ctx)
    local ply = ctx.ply
    if not (ARK_AA and ARK_AA.JouerAnim and E.FlashM1) then ctx:Fin("ARK_AA absent") return end
    Enregistrer()
    local cible = ctx:CibleVisee(CFG.cone, CFG.portee + 30)
    if IsValid(cible) and cible:GetPos():Distance(ply:GetPos()) > CFG.portee + 30 then cible = nil end
    -- DE LOIN, COMME L'ECLAIR DANS LE DOS (retour du 29/10/2026) : une cible
    -- visee jusqu'a `portee_tp` -> Minato se teleporte a son contact, puis la
    -- saisit comme de pres.
    if not IsValid(cible) then
        local loin = ctx:CibleVisee(CFG.cone_tp, CFG.portee_tp)
        if IsValid(loin) and loin:Alive() then
            local d0 = loin:GetPos() - ply:GetPos()
            d0.z = 0
            d0:Normalize()
            local p1 = loin:GetPos() - d0 * math.max(CFG.contact_saisie, Ecart(d0))
            if not CoqueLibre(ply, p1, { ply, loin }) then
                p1 = E.ArriveeSure and E.ArriveeSure(ply, p1, Vector(0, 0, 1), 24) or nil
            end
            if p1 then
                Tp(ctx, p1, loin:GetPos() + Vector(0, 0, CENTRE))
                cible = loin
                Dbg(string.format("ASC saisie a distance : teleportation au contact (%.0f u)", ply:GetPos():Distance(loin:GetPos())))
            end
        end
    end
    if not IsValid(cible) then

        ARK_AA.JouerAnim(ply, M .. "2fou_cmb00d", 1, 0, false, 0.05, 0.1)
        E.SonM1(ply, THROW)
        E.SonM1(ply, "S_dash")
        ARK_AA.Elan(ply, Angle(0, ply:EyeAngles().y, 0):Forward() * 1500, 0.15)
        ctx:RechargeCourte(CFG.recharge_rate)
        Dbg("ASC saisie ratee")
        ctx:Apres(0.6, function(c) c:Fin("rate", true) end)
        return
    end
    ctx.t0 = CurTime()
    local function T(nom) Dbg(string.format("ASC_T %s %.3f", nom, CurTime() - ctx.t0)) end
    T("saisie")
    ctx.cible = cible
    local d = cible:GetPos() - ply:GetPos()
    d.z = 0
    local dist = d:Length()
    d:Normalize()
    ctx.axe = d:Angle().y

    local cs = math.max(CFG.contact_saisie, Ecart(d))
    if dist > cs + 2 then
        local p0, p1 = ply:GetPos(), cible:GetPos() - d * cs
        p1.z = p0.z
        for i = 1, 3 do
            ctx:Apres(0.03 * i, function()
                if not IsValid(ply) then return end
                local mins, maxs = ply:OBBMins(), ply:OBBMaxs()
                local tr = util.TraceHull({ start = ply:GetPos(), endpos = LerpVector(i / 3, p0, p1), mins = mins, maxs = maxs,
                    mask = MASK_PLAYERSOLID, filter = { ply, cible } })
                ply:SetPos(tr.HitPos)
            end)
        end
    end
    ply:SetEyeAngles(Angle(0, ctx.axe, 0))

    local filtre = { ply, cible }
    local h = math.min(Hauteur(cible, cible:GetPos(), CFG.hauteur, filtre), Hauteur(ply, cible:GetPos(), CFG.hauteur, filtre))
    if h < CFG.hauteur_min then h = 0 end
    ctx.h = h
    ctx.h0v = cible:GetPos()
    ctx.Q = Trajet(ctx)
    local l = {}
    for k = 2, #ctx.Q do l[#l + 1] = string.format("(%+.0f %+.0f %+.0f)", ctx.Q[k].x - ctx.h0v.x, ctx.Q[k].y - ctx.h0v.y, ctx.Q[k].z - ctx.h0v.z) end
    Dbg(string.format("ASC hauteur libre %.0f u (voulu %.0f)%s ; trajet %s", h, CFG.hauteur, h == 0 and " -> version au sol" or "", table.concat(l, " ")))

    local TC = { CFG.t_coup }
    for k = 2, #CFG.bonds do TC[k] = TC[k - 1] + CFG.t_vol + CFG.t_suspens end
    local t_sommet = TC[#CFG.bonds] + CFG.t_vol_sommet
    local t_dessus = t_sommet - CFG.t_dessus
    local t_fin = t_dessus + CFG.t_poing + CFG.t_charge + CFG.t_chute_max + 0.1 + CFG.v3_releve + DUREES[CFG.v_releve] / CFG.rate_sol
    ARK_AA.Etourdir(cible, t_fin + 0.3)
    ply.ArkMin_AscInvul = CurTime() + t_dessus + CFG.t_poing + CFG.t_charge + CFG.t_chute_max + 0.2
    ply.ArkMin_AscChute, cible.ArkMin_AscChute = CurTime() + t_fin + 0.6, CurTime() + t_fin + 0.6

    local Q = ctx.Q

    local function Plan(c, a, b, lacet, haut, marge, dmin)
        if not (E.CameraCine and IsValid(c.ply) and c.ply:IsPlayer()) then return end
        local mn, mx = Vector(Q[a]), Vector(Q[a])
        for k = a, b do
            local p = Q[k]
            mn.x, mn.y, mn.z = math.min(mn.x, p.x), math.min(mn.y, p.y), math.min(mn.z, p.z)
            mx.x, mx.y, mx.z = math.max(mx.x, p.x), math.max(mx.y, p.y), math.max(mx.z, p.z)
        end
        local centre = (mn + mx) * 0.5 + Vector(0, 0, marge or 20)

        local e = mx - mn
        local dist = math.Clamp(math.max(dmin or CFG.cam_dist, (e.z * 0.5 + 90) / 0.6, (math.max(e.x, e.y) * 0.5 + 80) / 0.95),
            dmin or CFG.cam_dist, CFG.cam_dist_max)
        E.CameraCine(c.ply, centre, Angle(0, c.axe + lacet, 0):Forward(), t_fin + 0.2 - (CurTime() - c.t0), dist, haut)
    end
    if h >= 150 then

        Plan(ctx, 1, 2, CFG.cam_lacet, CFG.cam_haut, 83, 320)
        for k = 3, #CFG.bonds, 2 do
            ctx:Apres(TC[k] - CFG.t_touche, function(c)
                local lacet = (k - 1) % 4 == 2 and CFG.cam_lacet_b or CFG.cam_lacet

                if k + 2 > #CFG.bonds then Plan(c, k - 1, #Q, lacet, CFG.cam_haut, 36, 460)
                else Plan(c, k - 1, k + 1, lacet, CFG.cam_haut, 83, 420) end
            end)
        end

        ctx:Apres(t_dessus, function(c) Plan(c, #Q, #Q, CFG.cam_lacet, CFG.cam_haut_sommet, CFG.cam_marge_sommet, CFG.cam_dist_sommet) end)
    else
        Plan(ctx, 1, #Q, CFG.cam_lacet, CFG.cam_haut)
    end
    AnimM(ctx, M .. "2fou_cmb00d", CFG.rate_saisie, 0, false, 0.05, 0.1)
    E.SonM1(ply, THROW)

    ctx:Apres(TC[1], function(c)
        T("coup")
        c.h0a = ply:GetPos()
        Frapper(c, 1)
    end)

    for k = 2, #CFG.bonds do
        ctx:Apres(TC[k] - CFG.t_touche, function(c)
            if k == 2 and c.h > 0 then ARK_AA.Gravite(ply, 0) end
            T("tp" .. (k - 1))
            Passe(c, k)
        end)
        ctx:Apres(TC[k], function(c) T("coup" .. k) Frapper(c, k) end)
    end
    ctx:Apres(t_dessus, function(c) T("dessus") Final(c) end)
end
end

E.Definir(C, {
    nom = "Ascension du Dieu de la Foudre",
    instructions = "Clic gauche : coup au sol sur une cible proche (4 m, ou visée jusqu'à 25 m : téléportation à son contact), téléportations autour d'elle qui l'envoient de plus en plus haut, coup de poing de chakra au sommet, explosion au sol",
    gel = true,
    duree_max = 5.0,
    commun = {},

    niveaux = { [1] = { chakra = 125, recharge = 80 } },
    Lancer = Lancer,
    Nettoyer = function(ctx, motif)
        local ply, cible = ctx.ply, ctx.cible
        if motif ~= "fini" and motif ~= "rate" then

            for _, e in ipairs({ ply, cible }) do
                if IsValid(e) then
                    e:SetNoDraw(false)
                    e:RemoveEffects(EF_NOINTERP)
                    ARK_AA.Gravite(e, 1)
                    e.ArkMin_AscChute = CurTime() + 3
                    if e.ArkMin_AscVol then
                        e.ArkMin_AscVol = nil
                        if e:IsPlayer() and not e:IsBot() then
                            net.Start(NET_VOL)
                                net.WriteVector(Vector(0, 0, 0)) net.WriteVector(Vector(0, 0, 0)) net.WriteFloat(0) net.WriteFloat(0) net.WriteUInt(0, 2) net.WriteFloat(0)
                            net.Send(e)
                        end
                    end
                end
            end
            if IsValid(ply) then
                if ctx.groupe0 then ply:SetCollisionGroup(ctx.groupe0) ctx.groupe0 = nil end
                ply.ArkMin_AscInvul = nil
                if E.CameraCineFin then E.CameraCineFin(ply) end
            end
        end
    end,
})

