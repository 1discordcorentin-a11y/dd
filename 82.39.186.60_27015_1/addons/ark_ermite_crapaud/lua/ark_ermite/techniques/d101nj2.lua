-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/ark_ermite/techniques/d101nj2.lua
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
local C = "d101nj2"
local PCF = "arkaia_ermite_d101nj2"
local U = 0.525
local NET = "ArkErm_D101NJ2"

local FX = {
    fumee_crapaud  = PCF .. "_fumee_crapaud",
    langue_muzzle  = PCF .. "_langue_muzzle",
    langue_touche  = PCF .. "_langue_touche",
    jet            = PCF .. "_jet",
    jet_touche     = PCF .. "_jet_touche",
    jet_touche_eau = PCF .. "_jet_touche_eau",
    jet_rate       = PCF .. "_jet_rate",
    chant_muzzle   = PCF .. "_chant_muzzle",
    chant_boucle   = PCF .. "_chant_boucle",
    chant_touche   = PCF .. "_chant_touche",
    confusion      = PCF .. "_confusion",
}
E.D101NJ2_FX = FX

local JET_CP_LONGUEUR = 3
local JET_LONGUEUR_MDL = 644.5

local JET_IMPACT_CADENCE = 0.2
E.D101NJ2_ONDE_AVANCE = 235 * U

local S = {

    crapauds = "apparition.wav",
    langue_depart = "d22nj1_start.wav", langue_touche = "d22nj1_hit.wav",
    jet_depart = "severingwave_start.wav", jet_eau = "d101nj2_watergun.wav",
    jet_touche = { "severingwave_hit_1.wav", "severingwave_hit_2.wav", "severingwave_hit_3.wav" },
    chant_depart = "d101nj2_attack.wav", chant_boucle = "d101nj2_loop.wav",
    chant_touche = "ninjaitem_paperstun_invocation_1.wav",
    chant_touche2 = "ninjaitem_paperstun_invocation_2.wav",
}
local sons = { S.crapauds, S.langue_depart, S.langue_touche, S.jet_depart, S.jet_eau, S.chant_depart, S.chant_boucle, S.chant_touche, S.chant_touche2 }
for _, s in ipairs(S.jet_touche) do sons[#sons + 1] = s end

local ANIM_SOL = "arkaia_ermite_" .. C .. "_start"
local ANIM_AIR = "arkaia_ermite_" .. C .. "_air_start"

local NW_CONFUS = "ArkErm_D101Confus"
local NW_LIE    = "ArkErm_D101Lie"

local BOUCHE_LAT, BOUCHE_AVANT, BOUCHE_BAS = 11, 4, 2
local function BoucheEstimee(ply, qui)
    local a = Angle(0, ply:EyeAngles().y, 0)
    local cote = (qui == "shima" and -1) or (qui == "fukasaku" and 1) or 0
    return ply:GetShootPos() + a:Right() * (cote * BOUCHE_LAT) + a:Forward() * BOUCHE_AVANT - Vector(0, 0, BOUCHE_BAS)
end

local function Tourner(dir, voulu, maxDeg)
    if voulu:LengthSqr() < 0.0001 then return dir end
    voulu = voulu:GetNormalized()
    local a = math.deg(math.acos(math.Clamp(dir:Dot(voulu), -1, 1)))
    if a < 0.01 then return voulu end
    local t = math.min(1, maxDeg / a)
    return (dir * (1 - t) + voulu * t):GetNormalized()
end

local function Vivant(e)
    if not IsValid(e) then return false end
    if e:IsPlayer() then return e:Alive() end
    return e:Health() > 0
end

local function Plafonne(c, e, dmg)
    local p = c.cfg.plafond
    if not p or not IsValid(e) then return dmg end
    c.cumulDegats = c.cumulDegats or {}
    return math.max(0, math.min(dmg, p - (c.cumulDegats[e] or 0)))
end
local function Cumuler(c, e, d)
    if not c.cfg.plafond or not IsValid(e) then return end
    c.cumulDegats = c.cumulDegats or {}
    c.cumulDegats[e] = (c.cumulDegats[e] or 0) + d
end

-- Au serveur, ces deux crochets passent a chaque commande de chaque joueur : seuls les joueurs touches y relisent
-- leur NW2. Chaque ecriture positive les inscrit ; ils sortent une fois l'effet fini depuis MARGE secondes (le temps
-- d'une commande suit la base de tic du joueur, qui peut reculer un peu).
local CONFUS = E._d101Confus or setmetatable({}, { __mode = "k" })
local LIES = E._d101Lies or setmetatable({}, { __mode = "k" })
E._d101Confus, E._d101Lies = CONFUS, LIES
local MARGE = 10
if SERVER then
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Float(NW_CONFUS, 0) > 0 then CONFUS[p] = true end
        if p:GetNW2Float(NW_LIE, 0) > 0 then LIES[p] = true end
    end
end

hook.Add("StartCommand", "ArkErm_D101NJ2_Confusion", function(ply, cmd)
    if SERVER and not CONFUS[ply] then return end
    local fin = ply:GetNW2Float(NW_CONFUS, 0)
    if fin > CurTime() then
        cmd:SetForwardMove(-cmd:GetForwardMove())
        cmd:SetSideMove(-cmd:GetSideMove())
    elseif SERVER and fin < CurTime() - MARGE then
        CONFUS[ply] = nil
    end
end)
hook.Add("SetupMove", "ArkErm_D101NJ2_Lien", function(ply, mv)
    if SERVER and not LIES[ply] then return end
    local fin = ply:GetNW2Float(NW_LIE, 0)
    if fin <= CurTime() then
        if SERVER and fin < CurTime() - MARGE then LIES[ply] = nil end
        return
    end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK))))
    local v = mv:GetVelocity()
    mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
end)

if SERVER then util.AddNetworkString(NET) end

local D = E.CRAPAUDS_DUREES

local function Envoyer(c, op)
    local rf = RecipientFilter()
    rf:AddPVS(c.ply:GetPos())
    if not c.ply:IsBot() then rf:AddPlayer(c.ply) end
    net.Start(NET)
        net.WriteUInt(op, 3)
        net.WriteEntity(c.ply)
    return rf
end

local function Signal(c, op)
    if not IsValid(c.ply) then return end
    net.Send(Envoyer(c, op))
end

local function Occuper(c, qui)
    c.jeton[qui] = (c.jeton[qui] or 0) + 1
    c.occupe[qui] = true
    return c.jeton[qui]
end
local function Valide(c, qui, tok) return c.jeton[qui] == tok end
local function Liberer(c, qui, tok) if c.jeton[qui] == tok then c.occupe[qui] = false end end

local function PeutAgir(c, qui)
    if not c.crapauds or c.chantFait then return false end
    if qui and c.occupe[qui] then return false end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(c.ply, "jutsu") then return false end
    return true
end

local function Viser(c, qui, cone, portee)
    local cible = c:CibleVisee(cone, portee)
    local dir
    if IsValid(cible) then dir = (cible:WorldSpaceCenter() - BoucheEstimee(c.ply, qui)):GetNormalized() end
    return cible, dir or c.ply:GetAimVector()
end

local function PremierSurLigne(c, O, dir, L, r)
    local best, bestD
    for _, e in ipairs(c:Cibles(O + dir * (L * 0.5), L * 0.5 + r + 48)) do
        local v = e:WorldSpaceCenter() - O
        local d = v:Dot(dir)
        if d >= 0 and d <= L + 16 then
            local p = v - dir * d
            local mins, maxs = e:OBBMins(), e:OBBMaxs()
            local rt = math.max(maxs.x - mins.x, maxs.y - mins.y) * 0.5
            local ht = (maxs.z - mins.z) * 0.5
            if math.sqrt(p.x * p.x + p.y * p.y) <= r + rt and math.abs(p.z) <= r + ht and (not bestD or d < bestD) then
                best, bestD = e, d
            end
        end
    end
    return best, bestD
end

local function Lier(e, duree)
    if not IsValid(e) or duree <= 0 then return end
    if ARK_CC and ARK_CC.Add then return end
    e:SetNW2Float(NW_LIE, math.max(e:GetNW2Float(NW_LIE, 0), CurTime() + duree))
    LIES[e] = true
end

local VIC = "ArkErm_D101NJ2_Vic_"
local VIC_TOK = "ArkErm_D101Vic"

local function Natif(e, seq) local id = e:LookupSequence(seq) return id and id >= 0 end
local function Disponible(e, seq) return Natif(e, seq) or E.ANIMS_PROXY[seq] ~= nil end

local function AnimJoueur(e, seq, boucle)
    if not Natif(e, seq) and E.ANIMS_PROXY[seq] and E.EtatAnim then
        E.EtatAnim(e, { seq = seq, t0 = CurTime(), vitesse = 1, boucle = boucle and true or false, fin = 0.06, fout = 0.15, haut = false, reaction = true })
        e.ArkErmD101Proxy = true
        return
    end
    if ARK_ANIM and ARK_ANIM.Play then pcall(ARK_ANIM.Play, ARK_ANIM, e, seq, boucle, 1) return end
    net.Start(E.NET_ANIM)
        net.WriteEntity(e)
        net.WriteString(seq)
        net.WriteBool(boucle and true or false)
        net.WriteFloat(1)
    net.SendPVS(e:GetPos())
end

local function StopProxy(e, fout)
    if not e.ArkErmD101Proxy then return false end
    e.ArkErmD101Proxy = nil
    local s = e[E.PREFIXE .. "_Etat"]
    if s and s.anim and s.anim.reaction and E.EtatAnim then E.EtatAnim(e, nil, fout) end
    return true
end

local function AnimJoueurStop(e)
    if StopProxy(e, 0.2) then return end
    if ARK_ANIM and ARK_ANIM.Stop then pcall(ARK_ANIM.Stop, ARK_ANIM, e, true) return end
    net.Start(E.NET_ANIM)
        net.WriteEntity(e)
        net.WriteString("")
        net.WriteBool(false)
        net.WriteFloat(1)
    net.Broadcast()
end

local function DureeSeq(e, seq, defaut)
    if not Natif(e, seq) and E.ANIMS_PROXY[seq] then return E.ANIMS_PROXY[seq].duree end
    local id = e:LookupSequence(seq)
    if id and id >= 0 then
        local d = e:SequenceDuration(id)
        if d and d > 0 then return d end
    end
    return defaut
end

local function VicTimers(e, fn)
    local base = VIC .. e:EntIndex()
    for _, s in ipairs({ "_fin", "_conf", "_stop", "_fx" }) do fn(base .. s) end
end

local function ConfusionFx(e, duree)
    if not IsValid(e) then return end
    net.Start(NET)
        net.WriteUInt(7, 3)
        net.WriteEntity(e)
        net.WriteFloat(duree)
    net.SendPVS(e:GetPos())
end

local function Degager(e, duree)
    if duree > 0 and StopProxy(e, duree) then return end
    if ARK_ANIM and ARK_ANIM.Stop then
        if duree > 0 then pcall(ARK_ANIM.Stop, ARK_ANIM, e, false) end
        return
    end
    net.Start(NET)
        net.WriteUInt(6, 3)
        net.WriteEntity(e)
        net.WriteFloat(duree)
    net.SendPVS(e:GetPos())
end

local function FinLienLangue(e, cfg)
    if cfg.anim_langue_fin and cfg.anim_langue_fin ~= "" then AnimJoueur(e, cfg.anim_langue_fin, false)
    else Degager(e, cfg.degagement or 0.3) end
end

local function VictimeReaction(e, cfg, lien, confusion)
    if not (IsValid(e) and e:IsPlayer() and e:Alive()) then return end
    local tok = (e[VIC_TOK] or 0) + 1
    e[VIC_TOK] = tok

    local s = e[E.PREFIXE .. "_Etat"]
    if s and s.anim then E.EtatAnim(e, nil, 0.1) end
    local function Etape(nom, t, fn)
        timer.Create(nom, math.max(0, t), 1, function()
            if IsValid(e) and e[VIC_TOK] == tok and e:Alive() then fn() end
        end)
    end
    local base = VIC .. e:EntIndex()
    VicTimers(e, timer.Remove)
    if e.ArkErmD101Fx then e.ArkErmD101Fx = nil ConfusionFx(e, 0) end
    Degager(e, 0)
    AnimJoueur(e, cfg.anim_lien, true)
    if confusion <= 0 then
        Etape(base .. "_fin", lien, function() FinLienLangue(e, cfg) end)
        return tok
    end
    Etape(base .. "_fin", lien, function() AnimJoueur(e, cfg.anim_lien_fin, false) end)

    Etape(base .. "_fx", lien, function() e.ArkErmD101Fx = true ConfusionFx(e, confusion) end)
    local conf
    if confusion > 0 then
        for _, seq in ipairs(cfg.anim_confusion or {}) do
            if Disponible(e, seq) then conf = seq break end
        end
    end
    if conf then
        local tFin = lien + DureeSeq(e, cfg.anim_lien_fin, 0.6)
        if tFin < lien + confusion then
            Etape(base .. "_conf", tFin, function() AnimJoueur(e, conf, true) end)
            Etape(base .. "_stop", lien + confusion, function() AnimJoueurStop(e) end)
        end
    end
    return tok
end

local function VictimeLacher(e, cfg, tok)
    if not IsValid(e) or e[VIC_TOK] ~= tok then return end
    e[VIC_TOK] = tok + 1
    VicTimers(e, timer.Remove)
    if e:Alive() then FinLienLangue(e, cfg) end
end

local function VictimeOublier(e, geste)
    if not IsValid(e) or not e[VIC_TOK] then return end
    e[VIC_TOK] = e[VIC_TOK] + 1
    VicTimers(e, timer.Remove)
    if e.ArkErmD101Fx then e.ArkErmD101Fx = nil ConfusionFx(e, 0) end
    e:SetNW2Float(NW_CONFUS, 0)
    e:SetNW2Float(NW_LIE, 0)
    if geste then AnimJoueurStop(e) end
end
hook.Add("PlayerDeath", "ArkErm_D101NJ2_Victime", function(e) VictimeOublier(e, false) end)
hook.Add("PlayerSilentDeath", "ArkErm_D101NJ2_Victime", function(e) VictimeOublier(e, false) end)
hook.Add("PlayerSpawn", "ArkErm_D101NJ2_Victime", function(e) VictimeOublier(e, true) end)
hook.Add("PlayerDisconnected", "ArkErm_D101NJ2_Victime", function(e) VictimeOublier(e, false) end)

local function Muzzle(c, qui, nom, cible, dir)
    local rf = Envoyer(c, 1)
        net.WriteUInt(qui, 2)
        net.WriteString(nom)
        net.WriteEntity(IsValid(cible) and cible or NULL)
        net.WriteVector(dir)
    net.Send(rf)
end

local function LangueFin(c, etat)
    if etat.fini then return end
    etat.fini = true
    if c.langueEtat == etat then c.langueEtat = nil end
    if etat.lie and IsValid(etat.cible) then etat.cible:SetNW2Float(NW_LIE, 0) end
    Signal(c, 5)
    if not Valide(c, "shima", etat.tok) then return end

    c:Langue(false)
    c:CrapaudSeq("shima", "langue_fin", false, 1)
    c:Apres(D.shima.langue_fin, function(cc) Liberer(cc, "shima", etat.tok) end)
end

local function LangueTouche(c, etat)
    if etat.fini or c.langueEtat ~= etat then return end
    local ply, cfg, e = c.ply, c.cfg, etat.cible

    if not Vivant(e) or e:WorldSpaceCenter():Distance(BoucheEstimee(ply, "shima")) > cfg.langue_longueur + 64 then
        LangueFin(c, etat)
        return
    end
    local p = e:WorldSpaceCenter()
    local dL = Plafonne(c, e, cfg.langue_degats)
    if c:Toucher(e, { degats = dL, cle = "langue" .. etat.tok, recul = cfg.recul, haut = cfg.haut, stun = cfg.langue_lien }) then
        Cumuler(c, e, dL)
        c:SonPos(S.langue_touche, p)
        if not (ARK_CC and ARK_CC.Add) then etat.lie = true end
        Lier(e, cfg.langue_lien)
        etat.vic = VictimeReaction(e, cfg, cfg.langue_lien, 0)

        if cfg.langue_tirer > 0 and (e:IsPlayer() or e:IsNPC()) then
            local d = ply:GetPos() - e:GetPos() d.z = 0
            if d:LengthSqr() > 1 then e:SetVelocity(d:GetNormalized() * cfg.langue_tirer / cfg.langue_lien - e:GetVelocity()) end
        end

        local rf = Envoyer(c, 4)
            net.WriteEntity(e)
            net.WriteFloat(cfg.langue_lien)
        net.Send(rf)
    end
    c:Apres(cfg.langue_lien, function(cc) LangueFin(cc, etat) end)
end

local function LangueSortie(c, tok, cible, dir)
    if not Valide(c, "shima", tok) then return end
    local ply, cfg = c.ply, c.cfg
    local O = BoucheEstimee(ply, "shima")
    if Vivant(cible) then dir = (cible:WorldSpaceCenter() - O):GetNormalized() end
    local L = cfg.langue_longueur
    local mur = util.TraceLine({ start = O, endpos = O + dir * L, filter = ply, mask = MASK_SOLID_BRUSHONLY })
    L = L * mur.Fraction
    local e, d = PremierSurLigne(c, O, dir, L, cfg.langue_rayon)
    local etat = { tok = tok, cible = e }
    c.langueEtat = etat
    if e then

        c:Langue(e)
        c:Apres(d / cfg.langue_vitesse, function(cc) LangueTouche(cc, etat) end)
        c:Journal("langue : cible a %.0f u", d)
    else
        c:Langue(O + dir * L)
        c:Apres(cfg.langue_vie, function(cc) LangueFin(cc, etat) end)
        c:Journal("langue : rien (%.0f u)", L)
    end
end

local function Langue(c)
    local cfg, t = c.cfg, CurTime()
    if not PeutAgir(c, "shima") or t < (c.prochain.shima or 0) then return end
    c.prochain.shima = t + cfg.langue_delai
    local tok = Occuper(c, "shima")
    local cible, dir = Viser(c, "shima", cfg.cone, cfg.langue_longueur)

    c:CrapaudSeq("shima", "langue_debut", false, 1)
    c:Apres(cfg.t_langue_muzzle, function(cc) if Valide(cc, "shima", tok) then Muzzle(cc, 1, FX.langue_muzzle, cible, dir) end end)
    c:Apres(cfg.t_langue_son, function(cc) if Valide(cc, "shima", tok) then cc:Son(S.langue_depart) end end)
    c:Apres(cfg.t_langue_spawn, function(cc) LangueSortie(cc, tok, cible, dir) end)
    c:Apres(D.shima.langue_debut, function(cc)
        if Valide(cc, "shima", tok) and cc.langueEtat and cc.langueEtat.tok == tok and not cc.langueEtat.fini then
            cc:CrapaudSeq("shima", "langue_boucle", true, 1)
        end
    end)
end

local function ArreterLangue(c)
    local etat = c.langueEtat
    if not etat then return end
    etat.fini = true
    c.langueEtat = nil
    if etat.lie and IsValid(etat.cible) then etat.cible:SetNW2Float(NW_LIE, 0) end
    if etat.vic then VictimeLacher(etat.cible, c.cfg, etat.vic) end
    Signal(c, 5)
    c:Langue(false)
end

local function ArreterJet(c)
    local j = c.jetEtat
    if not j then return end
    c.jetEtat = nil
    Signal(c, 3)
    return j
end

local function JetFin(c, j)
    if c.jetEtat ~= j then return end
    ArreterJet(c)
    if not Valide(c, "fukasaku", j.tok) then return end
    c:CrapaudSeq("fukasaku", "jet_eau_fin", false, 1)
    c:Apres(D.fukasaku.jet_eau_fin, function(cc) Liberer(cc, "fukasaku", j.tok) end)
end

local function JetDepart(c, tok, cible, dir)
    if not Valide(c, "fukasaku", tok) then return end
    local ply, cfg = c.ply, c.cfg
    local j = { tok = tok, t0 = CurTime(), dernier = CurTime(), dir = Vector(dir), cible = cible, n = {}, pro = {} }
    c.jetEtat = j
    local rf = Envoyer(c, 2)
        net.WriteEntity(IsValid(cible) and cible or NULL)
        net.WriteVector(dir)
        net.WriteFloat(cfg.jet_longueur)
        net.WriteFloat(cfg.jet_vitesse)
        net.WriteFloat(cfg.jet_rot)
        net.WriteFloat(cfg.jet_vie)
    net.Send(rf)
    c:Repeter(0.05, function(cc)
        if cc.jetEtat ~= j then return end
        local t = CurTime()
        local age = t - j.t0
        if age >= cfg.jet_vie then JetFin(cc, j) return end
        local dt = t - j.dernier
        j.dernier = t
        local O = BoucheEstimee(ply, "fukasaku")
        local voulu = Vivant(j.cible) and (j.cible:WorldSpaceCenter() - O) or ply:GetAimVector()
        j.dir = Tourner(j.dir, voulu, cfg.jet_rot * dt)
        local L = math.min(cfg.jet_longueur, cfg.jet_vitesse * age)
        local mur = util.TraceLine({ start = O, endpos = O + j.dir * L, filter = ply, mask = MASK_SOLID_BRUSHONLY })
        L = L * mur.Fraction

        local e = PremierSurLigne(cc, O, j.dir, L, cfg.jet_rayon)
        if not e then return end
        local n = j.n[e] or 0
        if n >= cfg.jet_touches or t < (j.pro[e] or 0) then return end
        j.n[e] = n + 1
        j.pro[e] = t + cfg.jet_intervalle
        local dJ = Plafonne(cc, e, cfg.jet_degats)
        if cc:Toucher(e, { degats = dJ, cle = "jet" .. tok .. "_" .. (n + 1), recul = cfg.recul, haut = cfg.haut }) then
            Cumuler(cc, e, dJ)
            cc:SonPos(S.jet_touche[math.random(#S.jet_touche)], e:WorldSpaceCenter())
        end

        if j.n[e] >= cfg.jet_touches then JetFin(cc, j) end
    end)
end

local function Jet(c)
    local cfg, t = c.cfg, CurTime()
    if not PeutAgir(c, "fukasaku") or t < (c.prochain.fukasaku or 0) then return end
    c.prochain.fukasaku = t + cfg.jet_delai
    local tok = Occuper(c, "fukasaku")
    local cible, dir = Viser(c, "fukasaku", cfg.cone, cfg.jet_longueur)
    c:CrapaudSeq("fukasaku", "jet_eau_debut", false, 1)
    c:Apres(cfg.t_jet_son, function(cc) if Valide(cc, "fukasaku", tok) then cc:Son(S.jet_depart) end end)
    c:Apres(cfg.t_jet_eau, function(cc) if Valide(cc, "fukasaku", tok) then cc:Son(S.jet_eau) end end)
    c:Apres(cfg.t_jet_spawn, function(cc) JetDepart(cc, tok, cible, dir) end)
    c:Apres(D.fukasaku.jet_eau_debut, function(cc)
        if Valide(cc, "fukasaku", tok) and cc.jetEtat and cc.jetEtat.tok == tok then cc:CrapaudSeq("fukasaku", "jet_eau_boucle", true, 1) end
    end)
end

local function OndeTouche(c, ent, e)
    if not c:Actif() then return end
    local cfg = c.cfg
    local p = e:WorldSpaceCenter()
    local dC = Plafonne(c, e, cfg.chant_degats)
    if not c:Toucher(e, { degats = dC, cle = "chant", recul = cfg.recul, haut = cfg.haut, stun = cfg.chant_lien }) then return end
    Cumuler(c, e, dC)
    Lier(e, cfg.chant_lien)

    -- La confusion est un controle : le mode staff et les immunites aux
    -- controles la refusent, comme ARK_CC.Add refuse deja le lien.
    local insensible = e:IsPlayer() and (e:GetNWBool("ARK_InStaffMode", false)
        or (ARK_IsCCImmune and ARK_IsCCImmune(e)))
    if Vivant(e) and not insensible then
        local total = cfg.chant_lien + cfg.confusion
        e:SetNW2Float(NW_CONFUS, math.max(e:GetNW2Float(NW_CONFUS, 0), CurTime() + total))
        CONFUS[e] = true

        VictimeReaction(e, cfg, cfg.chant_lien, cfg.confusion)
    end
    local v = ent.V or ent:GetForward()
    c:Fx(FX.chant_touche, { pos = p, ang = v:Angle(), duree = 2, libre = true })
    c:SonPos(S.chant_touche, p)
    c:SonPos(S.chant_touche2, p)
    return true
end

local function OndeFin(c, tokS, tokF)
    if not c:Actif() then return end
    c.onde = nil
    c:StopBoucle("chant", 0.5)
    local fin = 0
    if Valide(c, "shima", tokS) then c:CrapaudSeq("shima", "chant_fin", false, 1) fin = D.shima.chant_fin end
    if Valide(c, "fukasaku", tokF) then c:CrapaudSeq("fukasaku", "chant_fin", false, 1) fin = math.max(fin, D.fukasaku.chant_fin) end

    c:Apres(fin, function(cc) cc:Fin("chant termine", true) end)
end

local function LancerOnde(c, tokS, tokF, cible, dir)
    if not (Valide(c, "shima", tokS) and Valide(c, "fukasaku", tokF)) then return end
    local ply, cfg = c.ply, c.cfg
    local pos = BoucheEstimee(ply, "")
    if Vivant(cible) then dir = (cible:WorldSpaceCenter() - pos):GetNormalized() end
    local o = ents.Create("ark_ermite_d101nj2_onde")
    if not IsValid(o) then OndeFin(c, tokS, tokF) return end
    o.Opts = {
        lanceur = ply, dir = dir, vitesse = cfg.chant_vitesse, guidage = cfg.chant_guidage, cible = Vivant(cible) and cible or nil,
        vie = cfg.chant_vie, rayon = cfg.chant_rayon, fin = cfg.chant_fin,
        Cibles = function(centre, r) return c:Cibles(centre, r) end,
        SurTouche = function(ent, e) return OndeTouche(c, ent, e) end,
        SurFin = function(ent) OndeFin(c, tokS, tokF) end,
    }
    o:SetPos(pos)
    o:SetAngles(dir:Angle())
    o:SetOwner(ply)
    o:Spawn()
    o:Activate()
    c:Posseder(o)
    c.onde = o
    c:SonPos(S.chant_depart, pos)
    c:Boucle("chant", S.chant_boucle, o)
    c:Journal("onde lancee%s", IsValid(cible) and " (guidee)" or "")
end

local function Chant(c)
    local cfg = c.cfg
    if c.chantFait or not c.crapauds then return end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(c.ply, "jutsu") then return end
    c.chantFait = true
    c.saisie = nil

    ArreterLangue(c)
    ArreterJet(c)
    local tokS, tokF = Occuper(c, "shima"), Occuper(c, "fukasaku")
    local cible, dir = Viser(c, "", cfg.cone, cfg.chant_vitesse * cfg.chant_vie)

    c:CrapaudSeq("shima", "chant_debut", false, 1)
    c:CrapaudSeq("fukasaku", "chant_debut", false, 1)
    c:Apres(cfg.t_chant_muzzle, function(cc)
        if Valide(cc, "shima", tokS) then Muzzle(cc, 3, FX.chant_muzzle, cible, dir) end
    end)
    c:Apres(cfg.t_chant_spawn, function(cc) LancerOnde(cc, tokS, tokF, cible, dir) end)
    c:Apres(D.shima.chant_debut, function(cc) if Valide(cc, "shima", tokS) and IsValid(cc.onde) then cc:CrapaudSeq("shima", "chant_boucle", true, 1) end end)
    c:Apres(D.fukasaku.chant_debut, function(cc) if Valide(cc, "fukasaku", tokF) and IsValid(cc.onde) then cc:CrapaudSeq("fukasaku", "chant_boucle", true, 1) end end)
end

E.Definir(C, {
    nom = "Senpô : Chant des grenouilles",
    pcf = PCF,
    systemes = { FX.fumee_crapaud, FX.langue_muzzle, FX.langue_touche, FX.jet, FX.jet_touche, FX.jet_touche_eau, FX.jet_rate,
                 FX.chant_muzzle, FX.chant_boucle, FX.chant_touche, FX.confusion },
    sons = sons,
    fin_arme = true,
    ignore_cc = true,
    duree_max = 23,
    commun = {
        duree_tache = 15,
        simultane = 0.1,
        t_verrou = 0.894, t_verrou_air = 0.5,
        cone = 10,

        t_langue_muzzle = 0.340, t_langue_son = 0.341, t_langue_spawn = 0.512,
        langue_longueur = 2000 * U, langue_vitesse = 9000 * U, langue_vie = 0.5, langue_lien = 1,
        langue_rayon = 16,
        langue_degats = 80,
        langue_delai = 2,
        langue_tirer = 0,

        t_jet_son = 0.373, t_jet_eau = 0.383, t_jet_spawn = 0.457,
        jet_longueur = 3000 * U, jet_vitesse = 8000 * U, jet_rayon = 100 * U, jet_rot = 20, jet_vie = 2,
        jet_touches = 3, jet_degats = 30,
        jet_intervalle = 0.5,
        jet_delai = 2,

        t_chant_muzzle = 0.416, t_chant_spawn = 0.512,
        chant_vitesse = 1000 * U, chant_guidage = 2000 * U, chant_rayon = 300 * U, chant_vie = 5, chant_fin = 1,
        chant_degats = 130,
        plafond = 300,
        chant_lien = 2.5,
        confusion = 4,

        anim_lien = "arkaia_m_beaten_bind_loop",
        anim_lien_fin = "arkaia_m_beaten_electricshock_end",

        degagement = 0.3, anim_langue_fin = "",

        anim_confusion = { "arkaia_kb_mha3_dm040_dmgstun", "arkaia_m_beaten_stagger_belly" },

        recul = 0, haut = 0,
    },

    niveaux = {
        [1] = { chakra = 125, recharge = 80 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local enLAir = not ply:IsOnGround()
        ctx:Anim(enLAir and ANIM_AIR or ANIM_SOL, false, 1)
        ctx:Verrouiller(enLAir and cfg.t_verrou_air or cfg.t_verrou)
        ctx.jeton, ctx.occupe, ctx.prochain = {}, {}, {}

        ctx:Crapauds(true, FX.fumee_crapaud, 1)
        ctx:Son(S.crapauds)

        ctx:Apres(cfg.duree_tache, function(c)
            if c.chantFait then return end
            c:Fin("fin de la tache", true)
        end)
    end,

    -- PLUS DE CLICS CAPTES (27/10/2026, Slayn) : ils etaient retires de la commande du joueur pendant
    -- 15 s, et avec eux le coup de poing et la barre de jutsus (qui lance au clic droit). Les crapauds
    -- se commandent par le menu des touches (fin du fichier) ; les clics restent au combat.
    -- `remplacable` : une autre technique d'ermite lancee pendant le chant le termine au lieu d'etre
    -- refusee (sub_ermite_crapaud.lua / sub_ermite_limace.lua, CastEnCours).
    remplacable = true,

    Action = function(ctx, quoi)
        if quoi == "chant" then Chant(ctx) return end
        if quoi ~= "primaire" and quoi ~= "secondaire" then return end
        local t = CurTime()
        local att = ctx.saisie
        if att and att.quoi ~= quoi and t - att.t <= ctx.cfg.simultane then
            ctx.saisie = nil
            Chant(ctx)
            return
        end
        local s = { quoi = quoi, t = t }
        ctx.saisie = s
        ctx:Apres(ctx.cfg.simultane, function(c)
            if c.saisie ~= s then return end
            c.saisie = nil
            if quoi == "primaire" then Langue(c) else Jet(c) end
        end)
    end,

    Nettoyer = function(ctx, motif)
        ArreterJet(ctx)
        ArreterLangue(ctx)
        if ctx.crapauds then
            ctx:Crapauds(false, FX.fumee_crapaud, 1)
            ctx:Son(S.crapauds)
        end
        local ply = ctx.ply
        if IsValid(ply) then
            if ctx.jid and ARK_SetJutsuCooldown and not tostring(ctx.jid):find("^ermite_") then
                ARK_SetJutsuCooldown(ply, ctx.jid, E.Nombre(ctx.cfg.recharge, 80))
            else
                local cle = ply:SteamID64() .. "_" .. C
                local fin = E.Recharges[cle]
                if fin and fin > CurTime() then E.Recharges[cle] = CurTime() + E.Nombre(ctx.cfg.recharge, 45) end
            end
        end
    end,
})

do
    local SW = weapons.GetStored("weapon_ark_ermite_" .. C)
    if SW then
        SW.Instructions = "Clic gauche : crapauds (15 s). Langue, jet d'eau et chant : menu des touches (boutons lateraux de la souris par defaut). R : chant combine."
        function SW:Reload()
            if not SERVER then return end
            local ow = self:GetOwner()
            local c = IsValid(ow) and ow[E.PREFIXE]
            if c and c.code == C and not c.fini and c.def.Action then c.def.Action(c, "chant") end
        end
    end
end

if CLIENT then
    local function Systeme(nom, pos, ang)
        local p = CreateParticleSystemNoEntity(nom, pos, ang or angle_zero)
        if not (p and p:IsValid()) then return end
        p:SetControlPoint(1, Vector(1, 0, 0))
        if E.SuiviCamera then E.SuiviCamera(p) end
        return p
    end

    local function Orienter(p, cp, dir)
        local a = dir:Angle()
        p:SetControlPointOrientation(cp, a:Forward(), a:Right(), a:Up())
    end

    local function Bouche(ply, qui)
        local m = E._CrapaudsModeles and E._CrapaudsModeles[ply]
        local cr = m and m[qui]
        if IsValid(cr) and CurTime() - (cr.ArkErmVu or 0) <= 0.5 then
            local id = cr:LookupAttachment("bouche")
            if id and id > 0 then
                local a = cr:GetAttachment(id)
                if a then return a.Pos end
            end
        end
        return BoucheEstimee(ply, qui)
    end

    local function PointCible(e)
        local b = e:LookupBone("ValveBiped.Bip01_Spine2") or e:LookupBone("ValveBiped.Bip01_Spine")
        local p = b and e:GetBonePosition(b)
        if p and p:DistToSqr(e:WorldSpaceCenter()) < 3600 then return p end
        return e:WorldSpaceCenter()
    end

    local jets = {}
    local prises = {}
    local fondus = {}
    local GESTE_VIC = GESTURE_SLOT_ATTACK_AND_RELOAD
    local confus = {}

    local function CorpsDessine(e)
        return (E.CorpsVisible and E.CorpsVisible(e)) or e
    end

    local function FinConfusion(e)
        local c = confus[e]
        confus[e] = nil
        if c and c.p and c.p:IsValid() then c.p:StopEmissionAndDestroyImmediately() end
    end

    local function PoserConfusion(e, c)
        if c.p and c.p:IsValid() then c.p:StopEmissionAndDestroyImmediately() end
        local corps = CorpsDessine(e)
        c.corps = corps
        local aid = corps:LookupAttachment("eyes")
        local p
        if aid and aid > 0 then
            p = CreateParticleSystem(corps, FX.confusion, PATTACH_POINT_FOLLOW, aid, vector_origin)
        else
            p = CreateParticleSystem(corps, FX.confusion, PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 72))
        end
        if p and p:IsValid() then
            p:SetControlPoint(1, Vector(1, 0, 0))
            if E.SuiviCamera then E.SuiviCamera(p) end
        end
        c.p = p or false
    end

    local function FinJet(ply)
        local j = jets[ply]
        jets[ply] = nil
        if not j then return end

        if j.p and j.p:IsValid() then j.p:StopEmissionAndDestroyImmediately() end

    end

    local function FinPrise(ply)
        local pr = prises[ply]
        prises[ply] = nil
        if pr and pr.p and pr.p:IsValid() then pr.p:StopEmissionAndDestroyImmediately() end
    end

    local BOUT = { sol = FX.jet_touche, corps = FX.jet_touche, eau = FX.jet_touche_eau, rate = FX.jet_rate }

    hook.Add("PreRender", "ArkErm_D101NJ2", function()
        local t = CurTime()
        for ply, j in pairs(jets) do
            if not IsValid(ply) or ply:IsDormant() or t > j.fin then
                FinJet(ply)
            else
                local O = Bouche(ply, "fukasaku")
                local dt = math.Clamp(t - j.dernier, 0, 0.1)
                j.dernier = t
                local voulu = Vivant(j.cible) and (PointCible(j.cible) - O) or ply:GetAimVector()
                j.dir = Tourner(j.dir, voulu, j.rot * dt)
                local L = math.min(j.longueur, j.vitesse * (t - j.t0))
                local tr = util.TraceLine({ start = O, endpos = O + j.dir * L, filter = ply, mask = bit.bor(MASK_SHOT, CONTENTS_WATER, CONTENTS_SLIME) })
                local bout = tr.HitPos
                local quoi
                if tr.Hit then
                    if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then quoi = "corps"
                    elseif bit.band(util.PointContents(bout + j.dir), bit.bor(CONTENTS_WATER, CONTENTS_SLIME)) ~= 0 then quoi = "eau"
                    else quoi = "sol" end
                elseif L >= j.longueur - 1 then
                    quoi = "rate"
                end

                local longueur = Vector(O:Distance(bout) / JET_LONGUEUR_MDL, 0, 0)
                if j.p == nil then
                    j.p = Systeme(FX.jet, O, j.dir:Angle()) or false
                    if j.p then j.p:SetControlPoint(JET_CP_LONGUEUR, longueur) end
                end
                if j.p and j.p:IsValid() then
                    j.p:SetControlPoint(0, O)
                    Orienter(j.p, 0, j.dir)
                    j.p:SetControlPoint(JET_CP_LONGUEUR, longueur)
                end

                if quoi and (quoi ~= j.quoi or t >= (j.prochainImpact or 0)) then
                    local pi = Systeme(BOUT[quoi], bout, j.dir:Angle())
                    if pi then timer.Simple(1, function() if pi:IsValid() then pi:StopEmission() end end) end
                    j.prochainImpact = t + JET_IMPACT_CADENCE
                end
                j.quoi = quoi
            end
        end
        for ply, pr in pairs(prises) do
            if not IsValid(ply) or t > pr.fin or not IsValid(pr.cible) or not (pr.p and pr.p:IsValid()) then
                FinPrise(ply)
            else
                local p = PointCible(pr.cible)
                pr.p:SetControlPoint(0, p)
                local d = p - Bouche(ply, "shima")
                if d:LengthSqr() > 1 then Orienter(pr.p, 0, d:GetNormalized()) end
            end
        end
        for e, f in pairs(fondus) do
            if not IsValid(e) then
                fondus[e] = nil
            else
                local k = (t - f.t0) / f.d
                if k >= 1 then
                    fondus[e] = nil
                    e:AnimResetGestureSlot(GESTE_VIC)
                else
                    e:AnimSetGestureWeight(GESTE_VIC, 1 - k)
                end
            end
        end
        for e, c in pairs(confus) do
            if not IsValid(e) or e:IsDormant() or t >= c.fin or (e:IsPlayer() and not e:Alive()) then
                FinConfusion(e)
            elseif CorpsDessine(e) ~= c.corps then
                PoserConfusion(e, c)
            end
        end
    end)

    net.Receive(NET, function()
        local op = net.ReadUInt(3)
        local ply = net.ReadEntity()
        if op == 1 then
            local qui, nom, cible, dir = net.ReadUInt(2), net.ReadString(), net.ReadEntity(), net.ReadVector()
            if not IsValid(ply) or ply:IsDormant() then return end
            for i, nomCr in ipairs({ "shima", "fukasaku" }) do
                if bit.band(qui, i) ~= 0 then
                    local pos = Bouche(ply, nomCr)
                    local d = (IsValid(cible) and not cible:IsDormant()) and (PointCible(cible) - pos) or dir
                    if d:LengthSqr() < 0.01 then d = dir end
                    local p = Systeme(nom, pos, d:Angle())
                    if p then timer.Simple(3, function() if p:IsValid() then p:StopEmission() end end) end
                end
            end
        elseif op == 2 then
            local cible, dir = net.ReadEntity(), net.ReadVector()
            local longueur, vitesse, rot, vie = net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
            if not IsValid(ply) then return end
            FinJet(ply)
            local t = CurTime()
            jets[ply] = { t0 = t, dernier = t, fin = t + vie + 0.2, dir = dir, cible = IsValid(cible) and cible or nil,
                          longueur = longueur, vitesse = vitesse, rot = rot }
        elseif op == 3 then
            if IsValid(ply) then FinJet(ply) end
        elseif op == 4 then
            local cible, duree = net.ReadEntity(), net.ReadFloat()
            if not IsValid(ply) or not IsValid(cible) or cible:IsDormant() then return end
            FinPrise(ply)
            local pos = PointCible(cible)
            local d = pos - Bouche(ply, "shima")
            local p = Systeme(FX.langue_touche, pos, d:LengthSqr() > 1 and d:Angle() or angle_zero)
            if p then prises[ply] = { p = p, cible = cible, fin = CurTime() + duree } end
        elseif op == 5 then
            if IsValid(ply) then FinPrise(ply) end
        elseif op == 6 then

            local duree = net.ReadFloat()
            if not IsValid(ply) then return end
            -- fondus enchaines (ark_anims/cl_fondu.lua) : le geste de la victime
            -- n'est plus dans ATTACK_AND_RELOAD, on efface son canal
            local canal = ARK_FONDU and ARK_FONDU.Actif() and ARK_FONDU.canaux and ARK_FONDU.canaux.anim
            if canal then
                fondus[ply] = nil
                if duree > 0 then canal:Arreter(ply, duree) end
                return
            end
            if duree <= 0 then fondus[ply] = nil else fondus[ply] = { t0 = CurTime(), d = duree } end
        elseif op == 7 then

            local duree = net.ReadFloat()
            FinConfusion(ply)
            if duree <= 0 or not IsValid(ply) or ply:IsDormant() then return end
            local c = { fin = CurTime() + duree }
            confus[ply] = c
            PoserConfusion(ply, c)
        end
    end)

    hook.Add("EntityRemoved", "ArkErm_D101NJ2", function(ent)
        if jets[ent] then FinJet(ent) end
        if prises[ent] then FinPrise(ent) end
        if confus[ent] then FinConfusion(ent) end
        fondus[ent] = nil
    end)
end

if SERVER then AddCSLuaFile("ark_ermite/cl_rdl_rendu.lua") elseif not RDL then include("ark_ermite/cl_rdl_rendu.lua") end
E.LUEUR_TOUCHE = E.LUEUR_TOUCHE or {}
E.LUEUR_TOUCHE["arkaia_ermite_d101nj2_chant_touche"] = {
    rim = { couleur = Vector(1, 1, 1), boost = 0, exposant = 2 },
    bruit = { couleur = Vector(1, 1, 1), alpha = 0, echelle = 1, vitesse = 0 },
    lueur = { intensite = 1.6, serre = 0.3, moyen = 0.5, large = 0.8, seuil = false, coque = 0 },
    duree = 1.2,
}

-- TOUCHES DU CHANT (27/10/2026, Slayn : « qu'elle puisse se battre et en meme temps utiliser ses
-- crapauds »). Trois actions du menu des touches, qui passent par des commandes console ; appuyer
-- langue et jet ensemble lance toujours le chant combine (Action, fenetre `simultane`).
if SERVER then
    local ACTIONS = { ark_crapauds_langue = "primaire", ark_crapauds_jet = "secondaire", ark_crapauds_chant = "chant" }
    for cmd, quoi in pairs(ACTIONS) do
        concommand.Add(cmd, function(ply)
            if not IsValid(ply) then return end
            local t = CurTime()
            if (ply.ArkCrapaudsCmd or 0) > t then return end
            ply.ArkCrapaudsCmd = t + 0.1
            if ARK_CC and ARK_CC.LanceurTenu and ARK_CC.LanceurTenu(ply) then return end   -- 20/12 : etourdi ou pris au Hakke
            local c = ply[E.PREFIXE]
            if c and c.code == C and not c.fini and c.def.Action then c.def.Action(c, quoi) end
        end)
    end
end

if CLIENT then
    local TOUCHES = {
        { id = "crapauds_langue", name = "Chant des grenouilles : langue de Shima",      default = "mouse4", cmd = "ark_crapauds_langue" },
        { id = "crapauds_jet",    name = "Chant des grenouilles : jet d'eau de Fukasaku", default = "mouse5", cmd = "ark_crapauds_jet" },
        { id = "crapauds_chant",  name = "Chant des grenouilles : chant combiné",         default = "",       cmd = "ark_crapauds_chant" },
    }
    local function Declarer()
        if not (ARK_KEYBINDINGS and istable(ARK_KEYBINDINGS.Binds)) then return false end
        for _, t in ipairs(TOUCHES) do
            local deja = false
            for _, b in ipairs(ARK_KEYBINDINGS.Binds) do
                if b.id == t.id then deja = true break end
            end
            if not deja then table.insert(ARK_KEYBINDINGS.Binds, t) end
        end
        hook.Run("ARK_KeybindsChanged")
        return true
    end
    -- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
    if not Declarer() then hook.Add("InitPostEntity", "ArkErm_D101NJ2_Touches", function() Declarer() end) end
end
-- FIN TOUCHES DU CHANT

