-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/cl_moteur.lua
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
local GESTE = GESTURE_SLOT_ATTACK_AND_RELOAD
local actifs = {}
E._FxClient = actifs

local suivisCamera = setmetatable({}, { __mode = "k" })
function E.SuiviCamera(p)
    if p and p:IsValid() then suivisCamera[p] = true p:SetControlPoint(7, EyePos()) end
    return p
end
hook.Add("PreRender", "ArkMin_CP7Camera", function()
    if next(suivisCamera) == nil then return end   -- 19/12/2026 : rien a suivre, pas d'EyePos (Vector) a chaque image
    local pos = EyePos()
    for p in pairs(suivisCamera) do
        if p:IsValid() then p:SetControlPoint(7, pos) else suivisCamera[p] = nil end
    end
end)

local arretes = {}
local function Eteindre(id, immediat)
    local p = actifs[id] or (immediat and arretes[id]) or nil
    actifs[id] = nil
    if immediat then arretes[id] = nil end
    if p and p:IsValid() then
        if immediat then p:StopEmissionAndDestroyImmediately() else p:StopEmission() arretes[id] = p
            timer.Simple(3, function() if arretes[id] == p then arretes[id] = nil end end) end
    end
end

local arretesAvantCreation = {}
timer.Create("ArkMin_PurgeArrets", 5, 0, function()
    local t = CurTime()
    for id, quand in pairs(arretesAvantCreation) do
        if t - quand > 2 then arretesAvantCreation[id] = nil end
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

    local p

    if IsValid(ent) and string.sub(attache, 1, 3) == "os:" then
        local corps = (E.CorpsVisible and E.CorpsVisible(ent)) or ent
        corps:SetupBones()
        local b = corps:LookupBone(string.sub(attache, 4))
        local m = b and corps:GetBoneMatrix(b)
        local pp = m and m:GetTranslation() or ent:WorldSpaceCenter()
        p = CreateParticleSystemNoEntity(nom, pp + pos, Angle(0, (ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y) + ang.y, 0))
        ent = NULL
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

    if ang and ang.r and ang.r ~= 0 then p:SetControlPoint(6, Vector(ang.r, 0, 0)) end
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

local function Arreter(op, id)
    if actifs[id] or (op == 3 and arretes[id]) then Eteindre(id, op == 3) else arretesAvantCreation[id] = CurTime() end
end

net.Receive(E.NET_FX, function()
    local op = net.ReadUInt(2)
    local id = net.ReadUInt(16)
    -- Op 0 : un lot d'arrets envoye en un seul message (sv_moteur, EnvoyerArrets) ;
    -- `id` porte alors leur nombre.
    if op == 0 then
        for _ = 1, id do
            local o = net.ReadUInt(2)
            local i = net.ReadUInt(16)
            Arreter(o, i)
        end
        return
    end
    if op == 2 or op == 3 then
        Arreter(op, id)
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

    if E.TPVitesse and string.find(nom, "minato_senko_", 1, true) then E.TPVitesse(nom, pos) end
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

hook.Add("EntityRemoved", "ArkMin_FxRetrait", function(ent)

    for id, p in pairs(actifs) do if not p:IsValid() then actifs[id] = nil end end
end)

E.PRECHARGE = E.PRECHARGE or {

    dossiers = { "models/slayn/arkaia/arkaia_minato/anims/", "models/slayn/arkaia/arkaia_minato/minato_hirai_trainees/",
                 "models/slayn/arkaia/arkaia_minato/minato_asc_fx/" },

    sons_aa = { "S_PL_SE_shunshin_02", "S_dash", "Minato_Jump_Vanish", "S_PL_SE_swing_small_00", "S_PL_SE_swing_midium_00",
                "S_PL_SE_throw_katana_00", "S_PL_SE_break_rock_00", "S_PL_SE_hit_final_00" },
    sons_kunai = { "s_pl_se_throw_kunai_00.wav", "s_kunai_swing.wav", "s_kunai_hitwall.wav", "s_kunai_hit.wav", "s_kunai_hit2.wav" },
}
local cvPrecharge = CreateClientConVar("ark_minato_prechargement", "1", true, false, "Precharge les modeles et sons des techniques Minato a l'arrivee en jeu", 0, 1)
local function ListePrecharge()
    local liste, vus = {}, {}
    local function Ajouter(t, x) if isstring(x) and x ~= "" and not vus[x] then vus[x] = true liste[#liste + 1] = { t, x } end end
    Ajouter("m", E.PROXY_MODELE)
    local K = E.KUNAI_HIRAI
    if K then Ajouter("m", K.modele) Ajouter("m", K.modele_commun) end
    if ARK_AA then Ajouter("m", ARK_AA.MODELE_MINATO) Ajouter("m", ARK_AA.MODELE_MINATO_POSES) end
    for _, d in ipairs(E.PRECHARGE.dossiers) do
        for _, f in ipairs(file.Find(d .. "*.mdl", "GAME") or {}) do Ajouter("m", d .. f) end
    end
    for _, s in ipairs(E.PRECHARGE.sons_aa) do Ajouter("s", "ark_aa/" .. s .. ".wav") end
    for _, s in ipairs(E.PRECHARGE.sons_kunai) do Ajouter("s", E.CheminSon("csk_eventail", s)) end
    for _, l in pairs(E.SONS_FRAPPE or {}) do
        for _, s in ipairs(l) do Ajouter("s", s) end
    end
    return liste
end
local function Precharger()
    if not cvPrecharge:GetBool() then return end
    local liste, i = ListePrecharge(), 0
    timer.Create("ArkMin_Prechargement", 0.1, #liste, function()
        i = i + 1
        local r = liste[i]
        if not r then return end
        if r[1] == "m" then
            local m = ClientsideModel(r[2], RENDERGROUP_OTHER)
            if IsValid(m) then
                m:SetNoDraw(true)
                m:SetupBones()
                m:Remove()
            end
        else

            util.PrecacheSound(r[2])
            if SoundDuration then SoundDuration(r[2]) end
        end
    end)
end
hook.Add("InitPostEntity", "ArkMin_Prechargement", function() timer.Simple(5, Precharger) end)

