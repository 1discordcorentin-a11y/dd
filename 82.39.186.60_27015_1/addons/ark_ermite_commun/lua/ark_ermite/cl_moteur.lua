-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/ark_ermite/cl_moteur.lua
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
local actifs = {}
E._FxClient = actifs

local suivisCamera = setmetatable({}, { __mode = "k" })
function E.SuiviCamera(p)
    if p and p:IsValid() then suivisCamera[p] = true p:SetControlPoint(7, EyePos()) end
    return p
end
hook.Add("PreRender", "ArkErm_CP7Camera", function()
    if next(suivisCamera) == nil then return end   -- 19/12/2026 : rien a suivre, pas d'EyePos (Vector) a chaque image
    local pos = EyePos()
    for p in pairs(suivisCamera) do
        if p:IsValid() then p:SetControlPoint(7, pos) else suivisCamera[p] = nil end
    end
end)

local function Eteindre(id, immediat)
    local p = actifs[id]
    actifs[id] = nil
    if p and p:IsValid() then
        if immediat then p:StopEmissionAndDestroyImmediately() else p:StopEmission() end
    end
end

local arretesAvantCreation = {}
timer.Create("ArkErm_PurgeArrets", 5, 0, function()
    local t = CurTime()
    for id, quand in pairs(arretesAvantCreation) do
        if t - quand > 2 then arretesAvantCreation[id] = nil end
    end
end)

local suivisOs = {}
local MAT_OS = Matrix()
local function PoserSurOs(s)
    local ent = s.ent
    if not IsValid(ent) then return false end
    local support = E.CorpsVisible and E.CorpsVisible(ent)
    if not IsValid(support) then support = ent end
    local b = support:LookupBone(s.os)
    local m = b and support:GetBoneMatrix(b)
    if not m then return true end
    MAT_OS:Set(m)
    s.p:SetControlPoint(0, MAT_OS * s.decal)
    if not s.monde then s.p:SetControlPointOrientation(0, MAT_OS:GetForward(), -MAT_OS:GetRight(), MAT_OS:GetUp()) end
    return true
end
hook.Add("PreRender", "ArkErm_FxOs", function()
    for id, s in pairs(suivisOs) do
        if not s.p:IsValid() or not PoserSurOs(s) then suivisOs[id] = nil end
    end
end)

local function Creer(id, nom, idx, attache, pos, ang, cp1, duree, essais)
    if arretesAvantCreation[id] then arretesAvantCreation[id] = nil return end
    local ent = idx > 0 and Entity(idx) or NULL

    if idx > 0 and not IsValid(ent) then
        if essais < 30 then
            timer.Simple(0.03, function() Creer(id, nom, idx, attache, pos, ang, cp1, duree, essais + 1) end)
        end
        return
    end

    if IsValid(ent) and ent.ArkFxApresApparition and ent:GetNoDraw() and essais < 100 then
        timer.Simple(0.03, function() Creer(id, nom, idx, attache, pos, ang, cp1, duree, essais + 1) end)
        return
    end

    local p
    local monde = string.sub(attache, 1, 4) == "osp:"
    if IsValid(ent) and (monde or string.sub(attache, 1, 3) == "os:") then
        p = CreateParticleSystemNoEntity(nom, ent:WorldSpaceCenter(), monde and angle_zero or ent:GetAngles())
        if p and p:IsValid() then
            suivisOs[id] = { p = p, ent = ent, os = string.sub(attache, monde and 5 or 4), decal = Vector(pos), monde = monde }
            PoserSurOs(suivisOs[id])
        end
    elseif IsValid(ent) and not ent:IsDormant() then

        local aid = attache ~= "" and ent:LookupAttachment(attache) or 0
        if aid and aid > 0 then
            p = CreateParticleSystem(ent, nom, PATTACH_POINT_FOLLOW, aid, vector_origin)
        else
            p = CreateParticleSystem(ent, nom, PATTACH_ABSORIGIN_FOLLOW, 0, vector_origin)
        end
    elseif idx == 0 then
        p = CreateParticleSystemNoEntity(nom, pos, ang)
    end
    if not (p and p:IsValid()) then return end
    p:SetControlPoint(1, Vector(cp1, 0, 0))
    E.SuiviCamera(p)
    Eteindre(id)
    actifs[id] = p

    local lt = E.LUEUR_TOUCHE and E.LUEUR_TOUCHE[nom]
    if lt and RDL and RDL.AjouterTouche then
        RDL.AjouterTouche("touche" .. id, IsValid(ent) and ent:WorldSpaceCenter() or pos, { p }, lt, lt.duree or 0.6)
    end
    if duree > 0 then
        timer.Simple(duree, function() if actifs[id] == p then Eteindre(id) end end)
    end
end

net.Receive(E.NET_FX, function()
    local op = net.ReadUInt(2)
    local id = net.ReadUInt(16)
    if op == 2 or op == 3 then
        if actifs[id] then Eteindre(id, op == 3) else arretesAvantCreation[id] = CurTime() end
        return
    end
    local nom = net.ReadString()
    local idx = net.ReadUInt(16)
    local attache = net.ReadString()
    local pos = net.ReadVector()
    local ang = net.ReadAngle()
    local cp1 = net.ReadFloat()
    local duree = net.ReadFloat()
    Creer(id, nom, idx, attache, pos, ang, cp1, duree, 0)
end)

-- GESTES NATIFS FONDUS. Deux emplacements de geste alternes, libres de tout autre systeme : le geste
-- suivant monte pendant que le precedent s'eteint (fondu enchaine), entree 0,12 s, sortie 0,18 s, sortie
-- anticipee sur la duree du geste. L'ancien emplacement unique (celui du systeme d'animation du serveur)
-- coupait net a l'entree comme a la sortie, et les deux systemes s'y ecrasaient l'un l'autre.
local SLOTS = { GESTURE_SLOT_VCD, GESTURE_SLOT_SWIM }
local FONDU_ENTREE, FONDU_SORTIE = 0.12, 0.18
local gestes = {}

net.Receive(E.NET_ANIM, function()
    local ply = net.ReadEntity()
    local seq = net.ReadString()
    local boucle = net.ReadBool()
    local vitesse = math.max(net.ReadFloat(), 0.01)
    if not IsValid(ply) then return end
    local g = gestes[ply]
    if seq == "" then
        if g then g[1].cible, g[2].cible, g[1].fin, g[2].fin = 0, 0, nil, nil end
        return
    end
    local sid = ply:LookupSequence(seq)
    if not sid or sid < 0 then return end
    if not g then
        g = { { w = 0, cible = 0 }, { w = 0, cible = 0 }, actuel = 2 }
        gestes[ply] = g
    end
    local ancien = g[g.actuel]
    ancien.cible, ancien.fin = 0, nil
    local i = g.actuel == 1 and 2 or 1
    local s = g[i]
    ply:AddVCDSequenceToGestureSlot(SLOTS[i], sid, 0, false)
    if ply.SetLayerPlaybackRate then ply:SetLayerPlaybackRate(SLOTS[i], vitesse) end
    ply:AnimSetGestureWeight(SLOTS[i], 0)
    s.w, s.cible = 0, 1
    s.fin = not boucle and (CurTime() + ply:SequenceDuration(sid) / vitesse - FONDU_SORTIE) or nil
    g.actuel = i
end)

hook.Add("Think", "ArkErm_Gestes", function()
    if next(gestes) == nil then return end
    local t, dt = CurTime(), FrameTime()
    for ply, g in pairs(gestes) do
        if not IsValid(ply) then
            gestes[ply] = nil
        else
            local vivant = false
            for i = 1, 2 do
                local s = g[i]
                if s.fin and t >= s.fin then s.cible, s.fin = 0, nil end
                if s.w ~= s.cible then
                    if s.cible > s.w then s.w = math.min(s.cible, s.w + dt / FONDU_ENTREE)
                    else s.w = math.max(s.cible, s.w - dt / FONDU_SORTIE) end
                    if s.w <= 0 then ply:AnimResetGestureSlot(SLOTS[i]) else ply:AnimSetGestureWeight(SLOTS[i], s.w) end
                end
                if s.w > 0 or s.cible > 0 then vivant = true end
            end
            if not vivant then gestes[ply] = nil end
        end
    end
end)

hook.Add("EntityRemoved", "ArkErm_FxRetrait", function(ent)

    for id, p in pairs(actifs) do if not p:IsValid() then actifs[id] = nil end end
end)

E.PRECHARGE = E.PRECHARGE or {
    codes = { "jiraiyaoilbombs", "d101nj1", "kuchiyose", "d101nj2", "gamabunta",
              "snakestrike", "summonsnake", "aoda_geant", "summonslug", "katsuyu_geante" },
    dossiers = { "anims", "d101", "d101nj1", "d101nj2", "gamabunta", "gmbsuiton", "jiraiyaoilbombs", "kuchiyose",
                 "snakestrike", "multiplesnake", "summonsnake", "aoda_geant", "summonslug", "katsuyu_geante" },
}
local cvPrecharge = CreateClientConVar("ark_ermite_prechargement", "1", true, false, "Precharge les modeles et effets des techniques Ermite a l'arrivee en jeu", 0, 1)
local function ListePrecharge()
    local liste, vus = {}, {}
    local function Ajouter(t, x) if x and x ~= "" and not vus[x] then vus[x] = true liste[#liste + 1] = { t, x } end end
    for _, d in ipairs(E.PRECHARGE.dossiers) do
        local base = "models/slayn/arkaia/arkaia_ermite_01/" .. d .. "/"
        for _, f in ipairs(file.Find(base .. "*.mdl", "GAME") or {}) do Ajouter("m", base .. f) end
    end
    for _, code in ipairs(E.PRECHARGE.codes) do
        local def = E.Techniques[code]
        local D = E.INVOC_PILOTABLES and E.INVOC_PILOTABLES[code]
        for _, m in ipairs(def and def.modeles or {}) do Ajouter("m", m) end
        if D then Ajouter("m", D.modele) end

    end

    if E.CAVALIER_MODELE then Ajouter("m", E.CAVALIER_MODELE) end
    for _, code in ipairs(E.PRECHARGE.codes) do
        local D = E.INVOC_PILOTABLES and E.INVOC_PILOTABLES[code]
        if D then
            if E.CAVALIER_POSES and E.CAVALIER_POSES[code] then Ajouter("c", code) end
            for _, s in SortedPairs(D.fx or {}) do Ajouter("p", s) end
            local ap = D.sons_seq and D.apparition and D.sons_seq[D.apparition.seq]
            for _, x in ipairs(ap or {}) do Ajouter("s", E.CheminSon(D.dossier_sons or code, x[2])) end
            if D.apparition and D.apparition.son then Ajouter("s", E.CheminSon(D.dossier_sons or code, D.apparition.son)) end
        end
    end
    if ARK_POSTFX then Ajouter("x", "postfx") end
    return liste
end
local function PrechargerCalibration(code, essais)
    if not E.CavalierPrecalibrer or E.CavalierPrecalibrer(code) or essais >= 30 then return end
    timer.Simple(0.1, function() PrechargerCalibration(code, essais + 1) end)
end
local function Precharger()
    if not cvPrecharge:GetBool() then return end
    local liste, i = ListePrecharge(), 0

    timer.Simple(#liste * 0.1 + 0.5, function() if RDL and RDL.Prechauffer then RDL.Prechauffer() end end)
    timer.Create("ArkErm_Prechargement", 0.1, #liste, function()
        i = i + 1
        local r = liste[i]
        local lp = LocalPlayer()
        if not r or not IsValid(lp) then return end
        if r[1] == "m" then
            local m = ClientsideModel(r[2], RENDERGROUP_OPAQUE)
            if IsValid(m) then
                m:SetNoDraw(true)
                m:SetupBones()
                m:Remove()
            end
        elseif r[1] == "c" then
            PrechargerCalibration(r[2], 0)
        elseif r[1] == "s" then
            util.PrecacheSound(r[2])
        elseif r[1] == "x" then

            local P = ARK_POSTFX
            if P and P.Declencher then pcall(P.Declencher, "grande_invocation", lp:GetPos() - Vector(0, 0, 20000), 1, NULL, {}) end
        else
            local p = CreateParticleSystemNoEntity(r[2], lp:GetPos() - Vector(0, 0, 4000), angle_zero)
            if p and p:IsValid() then
                timer.Simple(0, function() if p:IsValid() then p:StopEmissionAndDestroyImmediately() end end)
            end
        end
    end)
end
hook.Add("InitPostEntity", "ArkErm_Prechargement", function() timer.Simple(5, Precharger) end)

