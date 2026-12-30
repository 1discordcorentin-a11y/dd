-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/ark_kuchi/cl_moteur.lua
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

local E = ARK_KUCHI
local GESTE = GESTURE_SLOT_ATTACK_AND_RELOAD
local actifs = {}
E._FxClient = actifs

local suivisCamera = setmetatable({}, { __mode = "k" })
function E.SuiviCamera(p)
    if p and p:IsValid() then suivisCamera[p] = true p:SetControlPoint(7, EyePos()) end
    return p
end
hook.Add("PreRender", "ArkKuchi_CP7Camera", function()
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
timer.Create("ArkKuchi_PurgeArrets", 5, 0, function()
    local t = CurTime()
    for id, quand in pairs(arretesAvantCreation) do
        if t - quand > 2 then arretesAvantCreation[id] = nil end
    end
end)

local suivisOs = {}
local MAT = Matrix()
local function PoserSurOs(s)
    local ent = s.ent
    if not IsValid(ent) then return false end
    local support = E.CorpsVisible and E.CorpsVisible(ent)
    if not IsValid(support) then support = ent end
    local b = support:LookupBone(s.os)
    local m = b and support:GetBoneMatrix(b)
    if not m then return true end
    MAT:Set(m)
    local pos = MAT * s.decal
    s.p:SetControlPoint(0, pos)
    if not s.monde then s.p:SetControlPointOrientation(0, MAT:GetForward(), -MAT:GetRight(), MAT:GetUp()) end
    return true
end
hook.Add("PreRender", "ArkKuchi_FxOs", function()
    for id, s in pairs(suivisOs) do
        if not s.p:IsValid() or not PoserSurOs(s) then suivisOs[id] = nil end
    end
end)

-- 09/12 (FPS, pilote) : coupe-circuit propre a ce moteur (ark_moteurs_fx_loin, replique, cree par le sh_ark_*.lua)
-- en plus de celui des Natures V2 (ark_nv2_fx_loin, lu par V.FxTrier).
local cvLoin
local function TriLoin()
    cvLoin = cvLoin or GetConVar("ark_moteurs_fx_loin")
    return cvLoin ~= nil and cvLoin:GetBool()
end

local function Creer(id, nom, idx, attache, pos, ang, cp1, duree, essais, force)
    if arretesAvantCreation[id] then arretesAvantCreation[id] = nil return end
    -- 09/12 (FPS, pilote) : meme API que les Natures V2 (ark_nv2/cl_vue.lua, V.FxTrier). Effet pose au monde a plus de
    -- 3 000 u (vue ET joueur) et derriere la vue principale : court (<= 2 s) pas cree, long differe jusqu'a ce qu'il entre
    -- dans le champ. Effets attaches (a soi ou a un autre), proches, devant, sans duree : inchanges. force = creation differee.
    local VUE = ARK_NV2_VUE
    if idx == 0 and not force and VUE and VUE.FxTrier and TriLoin() and VUE.FxTrier("kuchi", id, nom, pos, ang, cp1, duree) then return end
    local ent = idx > 0 and Entity(idx) or NULL

    if idx > 0 and not IsValid(ent) then
        if essais < 30 then
            timer.Simple(0.03, function() Creer(id, nom, idx, attache, pos, ang, cp1, duree, essais + 1) end)
        end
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
    if duree > 0 then
        timer.Simple(duree, function() if actifs[id] == p then Eteindre(id) end end)
    end
end

-- 09/12 : effets longs differes par ark_nv2/cl_vue.lua (file revue 4 fois par seconde), crees ici avec leur duree restante.
if ARK_NV2_VUE and ARK_NV2_VUE.FxCreateur then
    ARK_NV2_VUE.FxCreateur("kuchi", function(id, nom, pos, ang, cp1, reste) Creer(id, nom, 0, "", pos, ang, cp1, reste, 0, true) end)
end

net.Receive(E.NET_FX, function()
    local op = net.ReadUInt(2)
    local id = net.ReadUInt(16)
    if op == 2 or op == 3 then
        local VUE = ARK_NV2_VUE
        if actifs[id] then
            Eteindre(id, op == 3)
        elseif not (VUE and VUE.FxRetirer and VUE.FxRetirer("kuchi", id)) then         -- 09/12 : en file (differe) -> retire
            arretesAvantCreation[id] = CurTime()
        end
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

net.Receive(E.NET_ANIM, function()
    local ply = net.ReadEntity()
    local seq = net.ReadString()
    local boucle = net.ReadBool()
    local vitesse = net.ReadFloat()
    if not IsValid(ply) then return end
    if seq == "" then ply:AnimResetGestureSlot(GESTE) return end
    local sid = ply:LookupSequence(seq)
    if not sid or sid < 0 then return end
    ply:AddVCDSequenceToGestureSlot(GESTE, sid, 0, not boucle)
    ply:AnimSetGestureWeight(GESTE, 1)
    if ply.SetLayerPlaybackRate then ply:SetLayerPlaybackRate(GESTE, vitesse) end
end)

hook.Add("EntityRemoved", "ArkKuchi_FxRetrait", function(ent)

    for id, p in pairs(actifs) do if not p:IsValid() then actifs[id] = nil end end
end)

E.PRECHARGE = E.PRECHARGE or {
    codes = { "kabuto_grand_serpent", "kabuto_pluie_crocs", "katsuyu", "tsunade_talon" },
    dossiers = { "models/slayn/arkaia/arkaia_kuchi/kabuto_grand_serpent/", "models/slayn/arkaia/arkaia_kuchi/kabuto_pluie_crocs/",
                 "models/slayn/arkaia/arkaia_kuchi/katsuyu/", "models/slayn/arkaia/arkaia_kuchi/katsuyu_modele/",
                 "models/slayn/arkaia/arkaia_kuchi/tsunade_talon/", "models/slayn/arkaia/arkaia_kuchi/katsuyu_geante/",
                 "models/slayn/arkaia/arkaia_kuchi/commun/", "models/slayn/arkaia/arkaia_kuchi/anims/",
                 "models/slayn/arkaia/arkaia_kuchi/jiraiya_crapaud_ecraseur/", "models/slayn/arkaia/arkaia_kuchi/gamabunta/",
                 "models/slayn/arkaia/arkaia_kuchi/d2/", "models/slayn/arkaia/arkaia_kuchi/d2/", "models/slayn/arkaia/arkaia_kuchi/d2/" },
}
local function ListePrecharge()
    local liste, vus = {}, {}
    local function Ajouter(x) if x and x ~= "" and not vus[x] then vus[x] = true liste[#liste + 1] = x end end
    for _, code in ipairs(E.PRECHARGE.codes) do
        local def = E.Techniques[code]
        for _, m in ipairs(def and def.modeles or {}) do Ajouter(m) end
    end
    for _, base in ipairs(E.PRECHARGE.dossiers) do
        for _, f in ipairs(file.Find(base .. "*.mdl", "GAME") or {}) do Ajouter(base .. f) end
    end
    return liste
end
local function Precharger()
    local cv = GetConVar("ark_ermite_prechargement")
    if cv and not cv:GetBool() then return end
    local liste, i = ListePrecharge(), 0
    if #liste == 0 then return end
    timer.Create("ArkKuchi_Prechargement", 0.1, #liste, function()
        i = i + 1
        local m = liste[i] and ClientsideModel(liste[i], RENDERGROUP_OPAQUE)
        if IsValid(m) then
            m:SetNoDraw(true)
            m:SetupBones()
            m:Remove()
        end
    end)
end
hook.Add("InitPostEntity", "ArkKuchi_Prechargement", function() timer.Simple(17, Precharger) end)

