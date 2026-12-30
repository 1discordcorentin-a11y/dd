-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/cl_moteur.lua
-- Saiken (Arkaia) : effets clients (PCF uniquement, aucun dessin en Lua).

local E = ARK_SAIKEN
local GESTE = GESTURE_SLOT_ATTACK_AND_RELOAD
local actifs = {}          -- id -> CNewParticleEffect
E._FxClient = actifs       -- lecture seule (banc de test)

-- CP7 = position de la camera, mise a jour a chaque image : les PCF generes par port_cascade.py
-- s'en servent pour le fondu de proximite (UE le fait seul ; sans lui, voile plein ecran quand la
-- camera traverse une grande couche). Donnee seulement, aucun dessin en Lua.
local suivisCamera = setmetatable({}, { __mode = "k" })
function E.SuiviCamera(p)
    if p and p:IsValid() then suivisCamera[p] = true p:SetControlPoint(7, EyePos()) end
    return p
end
hook.Add("PreRender", "ArkSaiken_CP7Camera", function()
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

-- Arret recu avant que l'effet n'existe ici (entite pas encore arrivee) :
-- memorise 2 s, purge periodique (les arrets d'effets hors PVS arrivent aussi).
local arretesAvantCreation = {}
timer.Create("ArkSaiken_PurgeArrets", 5, 0, function()
    local t = CurTime()
    for id, quand in pairs(arretesAvantCreation) do
        if t - quand > 2 then arretesAvantCreation[id] = nil end
    end
end)

-- Effets qui suivent un OS du corps affiche (corps proxy si le joueur joue une anim
-- Storm, sinon le joueur) : attache "os:<nom d'os>" ; pos = decalage dans le repere
-- de l'os. "osp:<nom d'os>" = position de l'os seulement, orientation monde (fumees, bouffees). Le Lua ne fait que poser CP0 (position + orientation) a chaque image.
local suivisOs = {}        -- id -> { p, ent, os, decal }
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
hook.Add("PreRender", "ArkSaiken_FxOs", function()
    for id, s in pairs(suivisOs) do
        if s.tardif then
            if not s.p:IsValid() or not IsValid(s.ent) then suivisOs[id] = nil end
        elseif not s.p:IsValid() or not PoserSurOs(s) then suivisOs[id] = nil end
    end
end)
-- 25/10 (q1 Assaut) : attache "osv:<os>" = comme "osp:" (position de l'os, orientation monde) mais posee APRES le dessin des
-- modeles opaques : les os du corps proxy (rappel BuildBonePositions, SetupBones dans son RenderOverride) n'ont pas de matrice
-- valide en PreRender -> CP0 restait au point de creation (pieds du vrai joueur, au sol) pendant le bond de l'Assaut (banc
-- 20261025_213945_e1). Ajout seul : "os:" et "osp:" inchanges (souris, Nibi).
hook.Add("PreDrawTranslucentRenderables", "ArkSaiken_FxOsTardif", function(profondeur, ciel)
    if ciel then return end
    for id, s in pairs(suivisOs) do
        if s.tardif then
            if not s.p:IsValid() then
                suivisOs[id] = nil
            else
                local ent = s.ent
                local support = IsValid(ent) and E.CorpsVisible and E.CorpsVisible(ent)
                if IsValid(support) then
                    local b = support:LookupBone(s.os)
                    if b and not support:GetBoneMatrix(b) then support:SetupBones() end
                end
                if not PoserSurOs(s) then suivisOs[id] = nil end
            end
        end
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
    if idx == 0 and not force and VUE and VUE.FxTrier and TriLoin() and VUE.FxTrier("saiken", id, nom, pos, ang, cp1, duree) then return end
    local ent = idx > 0 and Entity(idx) or NULL
    -- Entite pas encore arrivee chez ce client (creee au meme tick que le
    -- message) : on reessaie quelques images, jusqu'a ~1 s.
    if idx > 0 and not IsValid(ent) then
        if essais < 30 then
            timer.Simple(0.03, function() Creer(id, nom, idx, attache, pos, ang, cp1, duree, essais + 1) end)
        end
        return
    end

    local p
    local tardif = string.sub(attache, 1, 4) == "osv:"
    local monde = tardif or string.sub(attache, 1, 4) == "osp:"
    if IsValid(ent) and (monde or string.sub(attache, 1, 3) == "os:") then
        p = CreateParticleSystemNoEntity(nom, ent:WorldSpaceCenter(), monde and angle_zero or ent:GetAngles())
        if p and p:IsValid() then
            suivisOs[id] = { p = p, ent = ent, os = string.sub(attache, monde and 5 or 4), decal = Vector(pos), monde = monde,
                             tardif = tardif or nil }
            PoserSurOs(suivisOs[id])
        end
    elseif IsValid(ent) and not ent:IsDormant() then
        -- CreateParticleSystem : seule forme qui suit vraiment l'attache animee
        -- (Entity:CreateParticleEffect laisse CP0 a l'origine, mesure en jeu).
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
    ARK_NV2_VUE.FxCreateur("saiken", function(id, nom, pos, ang, cp1, reste) Creer(id, nom, 0, "", pos, ang, cp1, reste, 0, true) end)
end

net.Receive(E.NET_FX, function()
    local op = net.ReadUInt(2)
    local id = net.ReadUInt(16)
    if op == 2 or op == 3 then
        local VUE = ARK_NV2_VUE
        if actifs[id] then
            Eteindre(id, op == 3)
        elseif not (VUE and VUE.FxRetirer and VUE.FxRetirer("saiken", id)) then         -- 09/12 : en file (differe) -> retire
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

-- Repli d'animation hors framework (meme slot de geste que ARK_ANIM).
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

hook.Add("EntityRemoved", "ArkSaiken_FxRetrait", function(ent)
    -- les effets attaches meurent avec leur entite ; on purge la table
    for id, p in pairs(actifs) do if not p:IsValid() then actifs[id] = nil end end
end)

