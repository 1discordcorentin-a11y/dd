-- oink.industries
-- lua source: addons/ark_minato/lua/ark_aa/cl_ark_aa_fx.lua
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

local C = ARK_AA.Config
local actifs = {}
local MAX, DISTANCE = 12, 1500
local CENTRE = 88 * C.ECHELLE

local function Jouer(p, pos, dir, sol)
    if #actifs >= MAX then return end
    local ok, fx = pcall(CreateParticleSystemNoEntity, p[1], pos, sol and Angle(0, 0, 0) or dir:Angle())
    if not ok or not IsValid(fx) then return end
    fx:SetControlPoint(1, pos + dir * 35)
    actifs[#actifs + 1] = {fx = fx, fin = CurTime() + p[2]}
end

local function JouerGenre(g, pos, dir)
    if dir:LengthSqr() < 0.001 then dir = Vector(1, 0, 0) end
    dir:Normalize()
    if g.tous then
        for _, p in ipairs(g.tous) do Jouer(p, pos, dir, g.sol) end
    else
        Jouer(g.choix[math.random(#g.choix)], pos, dir, g.sol)
    end
end

local function Proche(pos)
    local vue = LocalPlayer()
    return IsValid(vue) and vue:EyePos():DistToSqr(pos) <= DISTANCE * DISTANCE
end

net.Receive("ark_aa_fx", function()
    local genre, pos, dir = net.ReadString(), net.ReadVector(), net.ReadVector()
    local g = C.PARTICULES[genre]
    if g and Proche(pos) then JouerGenre(g, pos, dir) end
end)

net.Receive("ark_aa_secousse", function()
    local amplitude, frequence, duree = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    local ply = LocalPlayer()
    if IsValid(ply) then util.ScreenShake(ply:GetPos(), amplitude, frequence, duree, 5000, true) end
end)

local ANCRE = "models/hunter/blocks/cube025x025x025.mdl"
local SON_MIN, SON_MAX = 400 * C.ECHELLE, 3600 * C.ECHELLE
local NIVEAU_PLAT = 140
local sons = {}
ARK_AA.SonsActifs = sons
local vue = {}
hook.Add("RenderScene", "ArkAA_Vue", function(o) vue.o, vue.t = o, CurTime() end)

local function Auditeur()
    if ARK_NT and ARK_NT.VueRendue then return (ARK_NT.VueRendue()) end
    if vue.o and CurTime() - vue.t < 0.5 then return vue.o end
    local p = LocalPlayer()
    return IsValid(p) and p:EyePos() or Vector(0, 0, 0)
end

local function GainSon(pos)
    local d = pos:Distance(Auditeur())
    if d <= SON_MIN then return 1 end
    return math.Clamp(1 - (d - SON_MIN) / SON_MAX, 0, 1)
end

local STEREO = {Dans_le_vent_1 = true, Dans_le_vent_2 = true, Dans_le_vent_3 = true, Dans_le_vent_4 = true,
                taijutsu_impact_7 = true, taijutsu_impact_9 = true, EM_Fire_IMPACT_Punch_02 = true}
local GAIN_SORTIE = 0.794
local function SonNatures(ent, s, pitch, vol)
    if not (ARK_NT and ARK_NT.CL_Son and ARK_NT.Acteur_GMod and ARK_NT.Assets and ARK_NT.Assets.SONS) then return false end
    local nom = s:match("^ark_aa/(.+)%.wav$")
    local acteur = nom and ARK_NT.Acteur_GMod(ent)
    if not acteur then return false end
    local A = ARK_NT.Assets
    local cle = "ark_aa__" .. nom
    if not A.SONS[cle] then
        A.SONS[cle] = s
        A.SONS_VOIES = A.SONS_VOIES or {}
        if STEREO[nom] and file.Exists("sound/ark_aa/voies/" .. nom .. "__vg.wav", "GAME") then
            A.SONS_VOIES[s] = {"ark_aa/voies/" .. nom .. "__vg.wav", "ark_aa/voies/" .. nom .. "__vd.wav"}
        end
    end
    local ok, err = pcall(ARK_NT.CL_Son, acteur, "arkaia-game::" .. cle, {nVolume = vol, nPitch = pitch / 100})
    if not ok then MsgN("[ark_aa] son par le runtime des natures en échec : " .. tostring(err)) return false end
    return true
end

local reserveAncres = {}
local function PrendreAncre()
    while #reserveAncres > 0 do
        local a = table.remove(reserveAncres)
        if IsValid(a) then return a end
    end
    local a = ClientsideModel(ANCRE, RENDERGROUP_OTHER)
    if IsValid(a) then a:SetNoDraw(true) end
    return a
end
local function RendreAncre(a)
    if not IsValid(a) then return end
    if #reserveAncres < 24 then reserveAncres[#reserveAncres + 1] = a else a:Remove() end
end
hook.Add("InitPostEntity", "ArkAA_Ancres", function() timer.Simple(4, function() RendreAncre(PrendreAncre()) end) end)

net.Receive("ark_aa_son", function()
    local ent, s, pitch, vol = net.ReadEntity(), net.ReadString(), net.ReadUInt(8), net.ReadFloat()
    if not IsValid(ent) then return end
    local pos = ent:WorldSpaceCenter()
    local g = GainSon(pos)
    hook.Run("ArkAA_SonJoue", ent, s, pitch, vol, g)
    if SonNatures(ent, s, pitch, vol) then return end
    vol = vol * GAIN_SORTIE
    if g <= 0 then return end
    local a = PrendreAncre()
    if not IsValid(a) then return end
    a:SetPos(pos)
    local patch = CreateSound(a, s)
    if not patch then RendreAncre(a) return end
    patch:SetSoundLevel(NIVEAU_PLAT)
    patch:PlayEx(vol * g, pitch)
    local duree = SoundDuration and SoundDuration(s) or 0
    sons[#sons + 1] = {ent = ent, ancre = a, patch = patch, vol = vol,
                       fin = CurTime() + math.min(math.max(duree, 0.1) * 100 / math.max(pitch, 1), 5) + 0.5}
end)

hook.Add("Think", "ArkAA_Sons", function()
    local t = CurTime()
    for i = #sons, 1, -1 do
        local s = sons[i]
        if t > s.fin or not s.patch:IsPlaying() then
            s.patch:Stop()
            RendreAncre(s.ancre)
            table.remove(sons, i)
        else
            if IsValid(s.ent) and IsValid(s.ancre) then s.ancre:SetPos(s.ent:WorldSpaceCenter()) end
            if IsValid(s.ancre) then s.patch:ChangeVolume(s.vol * GainSon(s.ancre:GetPos()), 0) end
        end
    end
end)

local pcf = {}
ARK_AA.FxPcf = pcf
local TRAINE = 4
local SUIT, SUIT_POS = 1, 2

local function Lacet(ent)
    return ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y
end

local function Pose(a)
    local o = a.suivi:GetPos() + Vector(0, 0, CENTRE)
    if a.mode == SUIT then return LocalToWorld(a.lpos, a.lang, o, Angle(0, Lacet(a.suivi), 0)) end
    return o + a.lpos, a.wang
end

local function Orienter(fx, ang)
    fx:SetControlPointOrientation(0, ang:Forward(), ang:Right(), ang:Up())
end

local function Repli(repli, mode, wpos, wang)
    local g = repli ~= "" and C.PARTICULES[repli]
    if g then JouerGenre(g, wpos, mode == SUIT_POS and -wang:Forward() or wang:Forward()) end
end

net.Receive("ark_aa_fxn", function()
    local systeme, repli, mode = net.ReadString(), net.ReadString(), net.ReadUInt(2)
    local suivi = net.ReadEntity()
    local lpos, lang = net.ReadVector(), net.ReadAngle()
    local wpos, wang = net.ReadVector(), net.ReadAngle()
    local duree = net.ReadFloat()
    if not Proche(wpos) then return end
    if not C.FX_PCF_DISPO[systeme] then return Repli(repli, mode, wpos, wang) end
    if #pcf >= (C.FX_PCF_MAX or 24) then return end
    local a = {mode = mode, lpos = lpos, lang = lang, wang = wang}
    if mode ~= 0 and IsValid(suivi) then a.suivi = suivi end
    local pos, ang = wpos, wang
    if a.suivi then pos, ang = Pose(a) end
    local ok, fx = pcall(CreateParticleSystemNoEntity, systeme, pos, ang)
    if not ok or not IsValid(fx) then

        C.FX_PCF_DISPO[systeme] = nil
        MsgN("[ark_aa] VFX pcf : système " .. systeme .. " introuvable, repli sur les particules Expert")
        return Repli(repli, mode, wpos, wang)
    end

    if C.MINATO_SENKO and C.MINATO_SENKO[systeme] then
        fx:SetControlPoint(1, Vector(C.MINATO_SENKO_CP1 or 1, 0, 0))
    end

    if ARK_MINATO and ARK_MINATO.TPVitesse and C.MINATO_SENKO and C.MINATO_SENKO[systeme] then ARK_MINATO.TPVitesse(systeme, pos) end
    local t = CurTime()
    a.fx, a.fin, a.limite = fx, t + math.max(duree, 0), t + math.max(duree, 0) + TRAINE
    pcf[#pcf + 1] = a
end)

hook.Add("Think", "ArkAA_Particules", function()
    local t = CurTime()
    for i = #actifs, 1, -1 do
        local a = actifs[i]
        if not IsValid(a.fx) or t >= a.fin then
            if IsValid(a.fx) then a.fx:StopEmission(false, true) end
            table.remove(actifs, i)
        end
    end
    for i = #pcf, 1, -1 do
        local a = pcf[i]
        local fx = a.fx
        if not IsValid(fx) or t >= a.limite or (a.arrete and fx:IsFinished()) then
            if IsValid(fx) then fx:StopEmissionAndDestroyImmediately() end
            table.remove(pcf, i)
        else
            if a.suivi then
                if IsValid(a.suivi) then
                    local pos, ang = Pose(a)
                    fx:SetControlPoint(0, pos)
                    Orienter(fx, ang)
                else
                    a.suivi = nil
                end
            end

            if not a.arrete and t >= a.fin then
                fx:StopEmission(false, false)
                a.arrete = true
            end
        end
    end
end)

