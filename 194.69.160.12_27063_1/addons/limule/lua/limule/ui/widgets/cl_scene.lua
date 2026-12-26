-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_scene.lua
--[[ Scène 3D (LimuleUIScene) : plusieurs modèles éclairés dans un panneau, pour l'aperçu d'un personnage (menu F4)
     ou d'un article (boutique). Va plus loin que DModelPanel : plusieurs objets, accessoires collés aux os, arme en
     main avec la vraie posture GMod (holdtype), copie de la pose d'un joueur (une fois ou en direct), os qu'on bouge
     en douceur, regard qui suit la souris, caméra orbitale avec inertie, fonds (uni, dégradé, image, flou du jeu),
     lumières qui suivent la caméra, sol et ombre douce, contour couleur d'accent au survol.

       local scene = vgui.Create("LimuleUIScene", parent)
       scene:UsePreset("portrait")
       local perso = scene:AddPlayer("perso", LocalPlayer(), { live = true })   -- modèle, couleurs, arme, posture du joueur
       scene:FocusOn("perso")

       local p = scene:AddModel("perso2", "models/player/kleiner.mdl", { pos = Vector(0, 40, 0) })
       p:SetWeapon("weapon_ar2")                 -- arme en main + posture ar2
       p:SetStance("ar2", "crouch")              -- accroupi, arme en main
       p:SetBone("ValveBiped.Bip01_Head1", { ang = Angle(0, 0, 25) }, 0.3)
       p:LookAt("mouse")

     Pas d'éditeur : tout se règle par le code. La scène se sauvegarde en table (scene:SaveScene / scene:LoadScene).
     Les modèles sont des ClientsideModel invisibles dans le monde, dessinés à la main dans le panneau, et supprimés
     à la fermeture du panneau (plus un filet toutes les 5 s pour ceux d'un panneau disparu sans OnRemove). ]]--

local UI = Limule.UI
local log = Limule.Log("limule")

UI.Scene = UI.Scene or {}
local Scene = UI.Scene
Scene.Poses = Scene.Poses or {}
Scene.Presets = Scene.Presets or {}

local abs, min, max, clamp = math.abs, math.min, math.max, math.Clamp
local rad, deg = math.rad, math.deg

-- === Petits outils =========================================================

local function toVec(v, def)
    if isvector(v) then return Vector(v.x, v.y, v.z) end
    if istable(v) then return Vector(v.x or v[1] or 0, v.y or v[2] or 0, v.z or v[3] or 0) end
    if isnumber(v) then return Vector(v, v, v) end
    if def then return Vector(def.x, def.y, def.z) end
    return Vector(0, 0, 0)
end

local function toAng(a, def)
    if isangle(a) then return Angle(a.p, a.y, a.r) end
    if istable(a) then return Angle(a.p or a[1] or 0, a.y or a[2] or 0, a.r or a[3] or 0) end
    if def then return Angle(def.p, def.y, def.r) end
    return Angle(0, 0, 0)
end

local function toColor(c)
    if istable(c) and c.r then return Color(c.r, c.g, c.b, c.a or 255) end
    if istable(c) and c[1] then return Color(c[1], c[2], c[3], c[4] or 255) end
end

local function vecT(v) return { v.x, v.y, v.z } end
local function angT(a) return { a.p, a.y, a.r } end
local function colT(c) return { c.r, c.g, c.b, c.a or 255 } end

-- « accent » ou nil = la couleur du thème, relue à chaque image (elle suit UI.SetAccent).
local function themed(c, fallback)
    if c == "accent" then return UI.Colors.Accent end
    if istable(c) and c.r then return c end
    return fallback
end

local function lerpExp(cur, target, speed, dt)
    return cur + (target - cur) * (1 - math.exp(-speed * dt))
end

-- === Postures d'arme (holdtype) ============================================
--[[ Même table que weapon_base de GMod (ActivityTranslate) : un holdtype donne l'activité « debout », les autres
     s'en déduisent par décalage. Les gestes (tir, rechargement) sont des calques : pas une posture, donc absents. ]]--
Scene.HoldTypes = {
    normal = "ACT_HL2MP_IDLE", pistol = "ACT_HL2MP_IDLE_PISTOL", smg = "ACT_HL2MP_IDLE_SMG1",
    grenade = "ACT_HL2MP_IDLE_GRENADE", ar2 = "ACT_HL2MP_IDLE_AR2", shotgun = "ACT_HL2MP_IDLE_SHOTGUN",
    rpg = "ACT_HL2MP_IDLE_RPG", physgun = "ACT_HL2MP_IDLE_PHYSGUN", crossbow = "ACT_HL2MP_IDLE_CROSSBOW",
    melee = "ACT_HL2MP_IDLE_MELEE", slam = "ACT_HL2MP_IDLE_SLAM", fist = "ACT_HL2MP_IDLE_FIST",
    melee2 = "ACT_HL2MP_IDLE_MELEE2", passive = "ACT_HL2MP_IDLE_PASSIVE", knife = "ACT_HL2MP_IDLE_KNIFE",
    duel = "ACT_HL2MP_IDLE_DUEL", camera = "ACT_HL2MP_IDLE_CAMERA", magic = "ACT_HL2MP_IDLE_MAGIC",
    revolver = "ACT_HL2MP_IDLE_REVOLVER",
}
Scene.Actions = { idle = 0, walk = 1, run = 2, crouch = 3, crouchwalk = 4, jump = 7, swim = 9 }
-- Séquences par nom, si le modèle n'a pas les activités (vieux modèles) : idle_ar2, cwalk_pistol...
local SEQ_PREFIX = { idle = "idle_", walk = "walk_", run = "run_", crouch = "cidle_", crouchwalk = "cwalk_",
    jump = "jump_", swim = "swimming_" }
local SEQ_SUFFIX = { normal = "all_01", smg = "smg1" }
local MOVING = { walk = true, run = true, crouchwalk = true, swim = true }

-- Armes de HL2 (moteur, pas de table SWEP) : modèle tenu et holdtype.
Scene.EngineWeapons = {
    weapon_pistol = { "models/weapons/w_pistol.mdl", "pistol" },
    weapon_357 = { "models/weapons/w_357.mdl", "revolver" },
    weapon_smg1 = { "models/weapons/w_smg1.mdl", "smg" },
    weapon_ar2 = { "models/weapons/w_irifle.mdl", "ar2" },
    weapon_shotgun = { "models/weapons/w_shotgun.mdl", "shotgun" },
    weapon_crossbow = { "models/weapons/w_crossbow.mdl", "crossbow" },
    weapon_rpg = { "models/weapons/w_rocket_launcher.mdl", "rpg" },
    weapon_crowbar = { "models/weapons/w_crowbar.mdl", "melee" },
    weapon_stunstick = { "models/weapons/w_stunbaton.mdl", "melee" },
    weapon_frag = { "models/weapons/w_grenade.mdl", "grenade" },
    weapon_slam = { "models/weapons/w_slam.mdl", "slam" },
    weapon_physcannon = { "models/weapons/w_physics.mdl", "physgun" },
    weapon_bugbait = { "models/weapons/w_bugbait.mdl", "grenade" },
}

--[[ Bases d'armes qui dessinent elles-mêmes leur modèle (ARC9 : cl_scene_arc9.lua). Une base se déclare avec
       Scene.RegisterWeaponBase("arc9", {
           Info = function(w, safe) ... end,  -- arme (entité ou table SWEP) -> nil si pas la sienne, sinon
                                              -- { model, hold, place = { bone, pos, ang, scale, axes, sequence, rig } }
           Prepare = function(obj, child) ... end,     -- (option) avant le dessin, à chaque image, si place.rig
           Bones = function(obj, ent, rig) ... end,    -- (option) dans BuildBonePositions du perso, avec obj.rig
       })
     Scene.PlaceAxes[nom] = function(child, pos, ang) -> pos, ang : façon de lire le décalage place.pos / place.ang. ]]--
Scene.WeaponBases = Scene.WeaponBases or {}
Scene.WeaponBaseOrder = Scene.WeaponBaseOrder or {}
Scene.PlaceAxes = Scene.PlaceAxes or {}

function Scene.RegisterWeaponBase(name, def)
    if not isstring(name) or not istable(def) or not isfunction(def.Info) then
        error("RegisterWeaponBase: name and { Info = function } expected", 2)
    end
    if not Scene.WeaponBases[name] then Scene.WeaponBaseOrder[#Scene.WeaponBaseOrder + 1] = name end
    def.name = name
    Scene.WeaponBases[name] = def
    return def
end

--[[ Prise en main d'une arme (SetWeapon avec opts.intro), ou son rangement (kind = "holster", OBJ:Holster) : ce
     que sa base en dit (def.Intro(swep, kind)), sinon nil.
     { seq = séquence du modèle de l'arme, time = durée (sinon celle de la séquence), mult = vitesse,
       hold = holdtype arme levée, events = { { t = secondes, s = son ou liste, v = volume, p = hauteur }, ... } } ]]--
function Scene.WeaponIntro(w, base, kind)
    local def = Scene.WeaponBases[base or ""]
    if not def or not isfunction(def.Intro) then return end
    local t = w
    if isstring(w) then t = weapons and weapons.Get and weapons.Get(w) end
    if t == nil then return end
    local ok, intro = pcall(def.Intro, t, kind or "ready")
    if ok and istable(intro) and (isstring(intro.seq) or isnumber(intro.seq)) then return intro end
end

-- Ce qu'une base d'armes déclarée dit de cette arme (entité ou table SWEP), sinon nil.
local function baseInfo(w, safe)
    for _, name in ipairs(Scene.WeaponBaseOrder) do
        local ok, info = pcall(Scene.WeaponBases[name].Info, w, safe)
        if not ok then
            log.debug("scene: weapon base %s failed: %s", name, tostring(info))
        elseif istable(info) then
            if istable(info.place) then info.place.base = name end
            return info
        end
    end
end

--[[ Arme (entité, classe ou chemin .mdl) -> modèle tenu, holdtype, placement (nil = bonemerge ; sinon
     { bone, pos, ang, scale, axes }). safe = posture « en sécurité » (bases qui en ont une, comme ARC9). ]]--
function Scene.WeaponInfo(w, safe)
    if not isstring(w) and IsValid(w) then
        local mdl = w:GetModel()
        if (not mdl or mdl == "") and w.WorldModel then mdl = w.WorldModel end
        local hold = w.GetHoldType and w:GetHoldType() or w.HoldType
        if not hold or hold == "" then
            local known = w.GetClass and Scene.EngineWeapons[w:GetClass()]
            hold = known and known[2]
        end
        local a = baseInfo(w, safe)
        if a then
            mdl = a.model or mdl
            hold = a.hold or hold
        end
        return mdl, (hold and hold ~= "") and hold or nil, a and a.place
    end
    if not isstring(w) or w == "" then return end
    if string.EndsWith(string.lower(w), ".mdl") then return w end
    local known = Scene.EngineWeapons[w]
    if known then return known[1], known[2] end
    local sw = weapons and weapons.Get and weapons.Get(w)
    if sw then
        local a = baseInfo(sw, safe)
        local mdl, hold = sw.WorldModel, sw.HoldType
        if a then mdl, hold = a.model or mdl, a.hold or hold end
        if mdl == "" then mdl = nil end
        return mdl, hold, a and a.place
    end
end

-- Séquence d'une posture pour ce modèle (-1 si rien ne va).
local function stanceSequence(ent, hold, action)
    local base = _G[Scene.HoldTypes[hold] or Scene.HoldTypes.normal]
    local off = Scene.Actions[action] or 0
    if isnumber(base) then
        local seq = ent:SelectWeightedSequence(base + off)
        if seq and seq > 0 then return seq end
    end
    local name = (SEQ_PREFIX[action] or "idle_") .. (SEQ_SUFFIX[hold] or hold)
    local seq = ent:LookupSequence(name)
    if seq and seq > 0 then return seq end
    return ent:LookupSequence("idle_all_01")
end

--[[ Poses enregistrées : nom -> { [os] = { ang = Angle, pos = Vector, scale = nombre ou Vector } }.
     Limule.UI.Scene.RegisterPose("salut", { ["ValveBiped.Bip01_R_UpperArm"] = { ang = Angle(0, -80, 0) } }) ]]--
function Scene.RegisterPose(name, bones)
    if not isstring(name) or not istable(bones) then error("RegisterPose: name and bones table expected", 2) end
    Scene.Poses[name] = bones
    return bones
end

function Scene.RegisterPreset(name, fn)
    if not isstring(name) or not isfunction(fn) then error("RegisterPreset: name and function expected", 2) end
    Scene.Presets[name] = fn
end

--[[ GetPoseParameter côté client rend la valeur ramenée entre 0 et 1 (le serveur, la vraie). On la remet dans sa
     plage pour SetPoseParameter. À repasser à false si un essai en jeu montre des valeurs déjà réelles. ]]--
Scene.PoseParamNormalized = true

-- === Modèles suivis (filet de sécurité) ====================================

local owned = {}
local function track(ent, pnl) owned[ent] = pnl end
local function untrack(ent)
    owned[ent] = nil
    if IsValid(ent) then ent:Remove() end
end

timer.Create("Limule.UI.Scene.GC", 5, 0, function()
    for ent, pnl in pairs(owned) do
        if not IsValid(ent) then owned[ent] = nil
        elseif not IsValid(pnl) then untrack(ent) end
    end
end)

-- === Objet de la scène =====================================================

local OBJ = {}
OBJ.__index = OBJ
Scene.ObjectMeta = OBJ

local PCOL_DEFAULT = Vector(0.24, 0.34, 0.41)

local function newObj(scene, id, parent)
    return setmetatable({
        scene = scene, id = id, parent = parent, children = {}, childById = {},
        pos = Vector(0, 0, 0), ang = Angle(0, 0, 0), scale = 1, skin = 0, bodygroups = {}, sub = {},
        color = Color(255, 255, 255), alpha = 1, fade = 0, visible = true, pickable = parent == nil,
        rate = 1, bones = {}, boneIds = {}, pp = {}, hoverK = 0,
    }, OBJ)
end

function OBJ:Entity() return self.ent end
function OBJ:GetID() return self.id end
function OBJ:IsValid() return self.removed ~= true end

function OBJ:SetModel(model)
    model = tostring(model or "")
    if model == self.model and IsValid(self.ent) then return self end
    self.model = model
    if IsValid(self.ent) then untrack(self.ent) end
    self.ent, self.boneIds = nil, {}
    if model == "" then return self end
    -- util.IsValidModel répond non côté client tant que le modèle n'est pas chargé : on regarde le fichier.
    if file and file.Exists and not file.Exists(model, "GAME") then
        log.warn("scene: model %s is missing on this client", model)
    end
    util.PrecacheModel(model)
    local ent = ClientsideModel(model, RENDERGROUP_OTHER)
    if not IsValid(ent) then
        log.warn("scene: ClientsideModel(%s) failed", model)
        return self
    end
    ent:SetNoDraw(true)
    ent:DrawShadow(false)
    ent:SetIK(false)
    ent:SetPos(self.pos)
    ent:SetAngles(self.ang)
    -- Proxy PlayerColor des modèles de joueur : il lit ent:GetPlayerColor().
    local obj = self
    ent.GetPlayerColor = function() return obj.playerColor or PCOL_DEFAULT end
    self.ent = ent
    track(ent, self.scene)
    self:Refresh()
    if self.parent then self:LinkToParent() end
    for _, c in ipairs(self.children) do c:LinkToParent() end
    return self
end

-- Remet l'état (skin, groupes, matériaux, taille, animation, os) sur l'entité, après un changement de modèle.
function OBJ:Refresh()
    local ent = self.ent
    if not IsValid(ent) then return self end
    ent:SetSkin(self.skin or 0)
    for k, v in pairs(self.bodygroups) do
        local id = isnumber(k) and k or ent:FindBodygroupByName(k)
        if id and id >= 0 then ent:SetBodygroup(id, v) end
    end
    ent:SetMaterial(self.material or "")
    for i, m in pairs(self.sub) do ent:SetSubMaterial(i, m) end
    ent:SetModelScale(self.scale, 0)
    if self.anim then self:ApplyAnim() end
    for _, b in pairs(self.bones) do b.dirty = true end
    for name, v in pairs(self.pp) do ent:SetPoseParameter(name, v) end
    return self
end

function OBJ:SetPos(v) self.pos = toVec(v) if IsValid(self.ent) and not self.parent then self.ent:SetPos(self.pos) end return self end
function OBJ:SetAngles(a) self.ang = toAng(a) if IsValid(self.ent) and not self.parent then self.ent:SetAngles(self.ang) end return self end
function OBJ:GetPos() return self.pos end
function OBJ:GetAngles() return self.ang end
function OBJ:SetScale(s) self.scale = tonumber(s) or 1 if IsValid(self.ent) then self.ent:SetModelScale(self.scale, 0) end return self end
function OBJ:SetSkin(s) self.skin = tonumber(s) or 0 if IsValid(self.ent) then self.ent:SetSkin(self.skin) end return self end
function OBJ:SetColor(c) self.color = toColor(c) or Color(255, 255, 255) return self end
function OBJ:SetAlpha(a) self.alpha = clamp(tonumber(a) or 1, 0, 1) return self end
function OBJ:SetVisible(b) self.visible = b ~= false return self end
function OBJ:SetPickable(b) self.pickable = b ~= false return self end
function OBJ:SetMaterial(m) self.material = m or "" if IsValid(self.ent) then self.ent:SetMaterial(self.material) end return self end
function OBJ:SetSubMaterial(i, m)
    self.sub[i] = m or ""
    if IsValid(self.ent) then self.ent:SetSubMaterial(i, self.sub[i]) end
    return self
end

-- Couleur joueur : Vector 0-1 (comme ply:GetPlayerColor) ou Color.
function OBJ:SetPlayerColor(c)
    if istable(c) and c.r then c = Vector(c.r / 255, c.g / 255, c.b / 255) end
    self.playerColor = isvector(c) and Vector(c.x, c.y, c.z) or nil
    return self
end

-- Groupe par id ou par nom.
function OBJ:SetBodygroup(k, v)
    self.bodygroups[k] = tonumber(v) or 0
    local ent = self.ent
    if IsValid(ent) then
        local id = isnumber(k) and k or ent:FindBodygroupByName(k)
        if id and id >= 0 then ent:SetBodygroup(id, self.bodygroups[k]) end
    end
    return self
end

-- Tous les groupes : chaîne "0102..." (un chiffre par groupe, comme DModelPanel) ou table { [id ou nom] = valeur }.
function OBJ:SetBodygroups(t)
    if isstring(t) then
        for i = 1, #t do self:SetBodygroup(i - 1, tonumber(t:sub(i, i), 36) or 0) end
    elseif istable(t) then
        for k, v in pairs(t) do self:SetBodygroup(tonumber(k) or k, v) end
    end
    return self
end

-- --- Animation --------------------------------------------------------------

function OBJ:ApplyAnim()
    local ent, a = self.ent, self.anim
    if not IsValid(ent) or not a then return end
    local seq
    if a.kind == "seq" then
        seq = isnumber(a.seq) and a.seq or ent:LookupSequence(a.seq)
    elseif a.kind == "act" then
        seq = ent:SelectWeightedSequence(a.act)
    elseif a.kind == "stance" then
        seq = stanceSequence(ent, a.hold, a.action)
        local moving = MOVING[a.action] and 1 or 0
        self.pp.move_x, self.pp.move_y = moving, 0
        ent:SetPoseParameter("move_x", moving)
        ent:SetPoseParameter("move_y", 0)
    end
    if seq and seq >= 0 then
        ent:ResetSequence(seq)
        ent:SetCycle(a.cycle or 0)
        self.seqId = seq
    else
        log.debug("scene: no sequence for %s on %s", tostring(a.seq or a.act or a.hold), tostring(self.model))
    end
end

--[[ Séquence par nom ou numéro. opts.loop (oui par défaut), opts.rate (vitesse), opts.cycle (départ 0-1),
     opts.then_ = séquence à reprendre ensuite (Play le fait pour toi). ]]--
function OBJ:SetSequence(seq, opts)
    opts = opts or {}
    self.copy = nil
    self.anim = { kind = "seq", seq = seq, loop = opts.loop ~= false, cycle = opts.cycle }
    if opts.rate then self.rate = opts.rate end
    self:ApplyAnim()
    return self
end

function OBJ:SetActivity(act, opts)
    opts = opts or {}
    self.copy = nil
    self.anim = { kind = "act", act = act, loop = opts.loop ~= false, cycle = opts.cycle }
    self:ApplyAnim()
    return self
end

--[[ Vraie posture d'un joueur GMod : holdtype (« ar2 », « pistol », « melee »... voir Scene.HoldTypes) et action
     (idle, walk, run, crouch, crouchwalk, jump, swim). Ce que fait le jeu quand un joueur tient l'arme. ]]--
function OBJ:SetStance(hold, action)
    hold = Scene.HoldTypes[hold] and hold or "normal"
    action = Scene.Actions[action] and action or "idle"
    self.copy = nil
    local prev = self.anim
    self.anim = { kind = "stance", hold = hold, action = action, loop = true,
        fromWeapon = prev and prev.kind == "stance" and prev.fromWeapon }
    self:ApplyAnim()
    return self
end

function OBJ:GetStance()
    local a = self.anim
    if a and a.kind == "stance" then return a.hold, a.action end
end

-- Joue une séquence une fois, puis reprend l'animation d'avant (un salut, un geste de la boutique).
function OBJ:Play(seq, opts)
    local back, copy = self.anim, self.copy
    self:SetSequence(seq, { loop = false, rate = opts and opts.rate })
    self.anim.after, self.anim.afterCopy = back or { kind = "none" }, copy
    return self
end

function OBJ:SetRate(r) self.rate = tonumber(r) or 1 return self end
function OBJ:SetCycle(c) if IsValid(self.ent) then self.ent:SetCycle(c) end return self end
function OBJ:Pause(b) self.paused = b ~= false return self end

function OBJ:SetPoseParam(name, v)
    self.pp[name] = v
    if IsValid(self.ent) then self.ent:SetPoseParameter(name, v) end
    return self
end

-- --- Os ---------------------------------------------------------------------

function OBJ:BoneId(name)
    if isnumber(name) then return name end
    local ent = self.ent
    if not IsValid(ent) then return end
    local id = self.boneIds[name]
    if id == nil then
        id = ent:LookupBone(name) or false
        self.boneIds[name] = id
    end
    return id or nil
end

local ANG0, VEC0, VEC1 = Angle(0, 0, 0), Vector(0, 0, 0), Vector(1, 1, 1)

--[[ Bouge un os : spec = { ang = Angle (rotation ajoutée), pos = Vector (décalage), scale = nombre ou Vector },
     en `time` secondes (0 = tout de suite), courbe douce. Un champ absent garde sa valeur. ]]--
function OBJ:SetBone(name, spec, time)
    spec = spec or {}
    local b = self.bones[name]
    if not b then
        b = { a = Angle(0, 0, 0), p = Vector(0, 0, 0), s = Vector(1, 1, 1) }
        b.ta, b.tp, b.ts = Angle(0, 0, 0), Vector(0, 0, 0), Vector(1, 1, 1)
        self.bones[name] = b
    end
    b.fa, b.fp, b.fs = Angle(b.a.p, b.a.y, b.a.r), Vector(b.p.x, b.p.y, b.p.z), Vector(b.s.x, b.s.y, b.s.z)
    if spec.ang then b.ta = toAng(spec.ang) end
    if spec.pos then b.tp = toVec(spec.pos) end
    if spec.scale then b.ts = toVec(spec.scale) end
    b.t0, b.dur, b.dirty = RealTime(), tonumber(time) or 0, true
    if b.dur <= 0 then b.a, b.p, b.s = b.ta, b.tp, b.ts end
    return self
end

function OBJ:GetBone(name)
    local b = self.bones[name]
    if b then return b.ta, b.tp, b.ts end
end

-- Tous les os à leur place d'origine, en `time` secondes.
function OBJ:ResetBones(time)
    for name in pairs(self.bones) do self:SetBone(name, { ang = ANG0, pos = VEC0, scale = VEC1 }, time) end
    self.resetting = true
    return self
end

--[[ Pose enregistrée (nom) ou table { [os] = spec }. weight 0-1 dose la pose ; opts.keep garde les autres os
     tels quels (sinon ils reviennent à zéro). ]]--
function OBJ:ApplyPose(pose, time, weight, opts)
    if isstring(pose) then pose = Scene.Poses[pose] end
    if not istable(pose) then return self end
    weight = tonumber(weight) or 1
    if not (opts and opts.keep) then
        for name in pairs(self.bones) do
            if not pose[name] then self:SetBone(name, { ang = ANG0, pos = VEC0, scale = VEC1 }, time) end
        end
    end
    for name, spec in pairs(pose) do
        local s = isnumber(spec.scale) and Vector(spec.scale, spec.scale, spec.scale) or (spec.scale and toVec(spec.scale))
        self:SetBone(name, {
            ang = spec.ang and toAng(spec.ang) * weight or ANG0,
            pos = spec.pos and toVec(spec.pos) * weight or VEC0,
            scale = s and LerpVector(weight, VEC1, s) or VEC1,
        }, time)
    end
    return self
end

-- Position et angle d'un os dans la scène (nil si l'os n'existe pas).
function OBJ:GetBonePos(name)
    local ent = self.ent
    local id = self:BoneId(name)
    if not IsValid(ent) or not id then return end
    ent:SetupBones()
    local m = ent:GetBoneMatrix(id)
    if m then return m:GetTranslation(), m:GetAngles() end
    return ent:GetBonePosition(id)
end

local function smooth(t) return t * t * (3 - 2 * t) end

function OBJ:ThinkBones(now)
    local ent = self.ent
    local done = true
    for name, b in pairs(self.bones) do
        if b.dur and b.dur > 0 then
            local t = clamp((now - b.t0) / b.dur, 0, 1)
            local k = smooth(t)
            b.a = LerpAngle(k, b.fa, b.ta)
            b.p = LerpVector(k, b.fp, b.tp)
            b.s = LerpVector(k, b.fs, b.ts)
            b.dirty = true
            if t >= 1 then b.dur = 0 else done = false end
        end
        if b.dirty then
            local id = self:BoneId(name)
            if id then
                ent:ManipulateBoneAngles(id, b.a)
                ent:ManipulateBonePosition(id, b.p)
                ent:ManipulateBoneScale(id, b.s)
            end
            b.dirty = false
        end
    end
    if self.resetting and done then
        self.bones, self.resetting = {}, nil
    end
end

-- --- Regard -----------------------------------------------------------------

-- "mouse" (suit la souris), "camera", un Vector de la scène, ou false. opts.speed (8), opts.max (1 = toute la plage).
function OBJ:LookAt(target, opts)
    self.look = target or nil
    self.lookSpeed = opts and opts.speed or 8
    self.lookMax = opts and opts.max or 1
    if not target and IsValid(self.ent) then
        self.lookYaw, self.lookPitch = 0, 0
        self.ent:SetPoseParameter("head_yaw", self.pp.head_yaw or 0)
        self.ent:SetPoseParameter("head_pitch", self.pp.head_pitch or 0)
    end
    return self
end

local function ppClamp(ent, name, v, k)
    local id = ent:LookupPoseParameter(name)
    if not id or id < 0 then return nil end
    local mn, mx = ent:GetPoseParameterRange(id)
    if mn and mx then return clamp(v, mn * k, mx * k) end
    return v
end

function OBJ:ThinkLook(dt, scene)
    local ent, look = self.ent, self.look
    local tgt
    if look == "mouse" then tgt = scene.mouseTarget
    elseif look == "camera" then tgt = scene.camPos
    elseif isvector(look) then tgt = look end
    if not tgt then return end
    local eyes = ent:LookupAttachment("eyes")
    local from
    if eyes and eyes > 0 then
        local at = ent:GetAttachment(eyes)
        from = at and at.Pos
    end
    from = from or (self.pos + Vector(0, 0, 64 * self.scale))
    local lp = WorldToLocal(tgt, ANG0, from, self.ang)
    local yaw = deg(math.atan2(lp.y, lp.x))
    local pitch = -deg(math.atan2(lp.z, math.sqrt(lp.x * lp.x + lp.y * lp.y)))
    local k = self.lookMax or 1
    yaw = ppClamp(ent, "head_yaw", yaw, k) or 0
    pitch = ppClamp(ent, "head_pitch", pitch, k) or 0
    self.lookYaw = lerpExp(self.lookYaw or 0, yaw, self.lookSpeed or 8, dt)
    self.lookPitch = lerpExp(self.lookPitch or 0, pitch, self.lookSpeed or 8, dt)
    ent:SetPoseParameter("head_yaw", self.lookYaw)
    ent:SetPoseParameter("head_pitch", self.lookPitch)
    ent:SetEyeTarget(tgt)
end

-- --- Accessoires (enfants) ----------------------------------------------------

--[[ Accessoire collé au modèle. Par défaut bonemerge (le modèle suit les os du même nom : armes, vêtements faits
     pour les modèles de joueur). Sinon opts.bone = "ValveBiped.Bip01_Head1" ou opts.attachment = "eyes",
     avec opts.pos / opts.ang en décalage local (chapeaux, props). Autres champs : comme AddModel (skin, scale...). ]]--
function OBJ:Attach(id, model, opts)
    opts = opts or {}
    if self.childById[id] then self:Detach(id) end
    local c = newObj(self.scene, id, self)
    c.bone, c.attachment = opts.bone, opts.attachment
    c.merge = opts.merge ~= false and not opts.bone and not opts.attachment
    c.offPos, c.offAng = toVec(opts.pos), toAng(opts.ang)
    c.axes = opts.axes
    c.base = opts.base
    c.rig = istable(opts.rig) and opts.rig or nil
    c.pickable = false
    c.fade = self.fade
    c:SetModel(model)
    c:Apply(opts, true)
    self.children[#self.children + 1] = c
    self.childById[id] = c
    return c
end

function OBJ:Detach(id)
    local c = self.childById[id]
    if not c then return self end
    c:Destroy()
    self.childById[id] = nil
    for i, k in ipairs(self.children) do if k == c then table.remove(self.children, i) break end end
    return self
end

function OBJ:GetChild(id) return self.childById[id] end

function OBJ:LinkToParent()
    local e, pe = self.ent, self.parent and self.parent.ent
    if not IsValid(e) or not IsValid(pe) then return end
    if self.merge then
        e:SetParent(pe)
        e:AddEffects(EF_BONEMERGE)
        if EF_BONEMERGE_FASTCULL then e:AddEffects(EF_BONEMERGE_FASTCULL) end
    end
end

-- Repère du joueur recopié : sa position, et l'orientation de son corps (pas de ses yeux).
local function srcFrame(src)
    local a = src.GetRenderAngles and src:GetRenderAngles() or src:GetAngles()
    return src:GetPos(), Angle(0, a.y, 0)
end
Scene.SourceFrame = srcFrame

-- Holdtype affiché : celui de la posture, sinon celui de l'arme recopiée ou donnée.
function OBJ:CurrentHold()
    local a = self.anim
    if a and a.kind == "stance" then return a.hold end
    local w = self.copy and self.copyWep
    if IsValid(w) and w.GetHoldType then return w:GetHoldType() end
    return self.weapon and self.weapon.hold
end

-- Rappel d'os de l'entité (posé une fois) : copie des os d'un joueur, puis TPIK du pantin.
function OBJ:HookBones()
    local ent = self.ent
    if not IsValid(ent) or ent.limuleBonesCb then return end
    local obj = self
    ent.limuleBonesCb = ent:AddCallback("BuildBonePositions", function(e, n) obj:BonesCb(e, n) end) or true
end

function OBJ:BonesCb(ent, n)
    if self.copy then self:CopyBonesCb(ent, n) end
    local r = self.rig
    if r and not self.rigSkip and r.def and r.def.Bones then
        local ok, err = pcall(r.def.Bones, self, ent, r)
        if not ok then log.debug("scene: %s bones failed: %s", tostring(r.def.name), tostring(err)) end
    end
end

-- Avant le dessin (dans Think) : la base de l'arme pose son modèle et prépare les os du perso (TPIK d'ARC9).
function OBJ:PrepareRig()
    self.rig = nil
    local w = self.childById.weapon
    if not w then return end
    w.fixedPos, w.fixedAng = nil, nil
    local def = w.rig and w.base and Scene.WeaponBases[w.base]
    -- Coupé dans la config de LimuleLib (Scène 3D > Mains sur l'arme) : l'arme reste à son décalage normal.
    if def and Limule.LibConfig and Limule.LibConfig.SceneTPIK == false then def = nil end
    if not def or not def.Prepare or not w.visible or not IsValid(w.ent) or not IsValid(self.ent) then return end
    if not self.ent.limuleBonesCb then self:HookBones() end
    local ok, err = pcall(def.Prepare, self, w)
    if not ok then
        self.rig, self.rigSkip = nil, false
        log.debug("scene: %s prepare failed: %s", def.name, tostring(err))
    end
end

-- Os du perso recalculés sans le rappel de la base d'arme (pour lire la pose de l'animation seule).
function OBJ:SetupBonesRaw()
    local ent = self.ent
    self.rigSkip = true
    ent:InvalidateBoneCache()
    ent:SetupBones()
    self.rigSkip = false
end

-- Accessoire posé sur un os ou un point d'attache : placé à chaque image, après le dessin du parent (os à jour).
function OBJ:PlaceOnParent()
    local pe, e = self.parent.ent, self.ent
    local p, a
    -- Posée par la base de l'arme (PrepareRig).
    if self.fixedPos then
        e:SetPos(self.fixedPos)
        e:SetAngles(self.fixedAng)
        return
    end
    if self.attachment then
        local id = pe:LookupAttachment(self.attachment)
        local at = id and id > 0 and pe:GetAttachment(id)
        if at then p, a = at.Pos, at.Ang end
    else
        local id = self.parent:BoneId(self.bone)
        local m = id and pe:GetBoneMatrix(id)
        if m then p, a = m:GetTranslation(), m:GetAngles() end
    end
    if not p then p, a = self.parent.pos, self.parent.ang end
    local axes = self.axes and Scene.PlaceAxes[self.axes]
    if axes then
        p, a = axes(self, p, a)
    else
        p, a = LocalToWorld(self.offPos, self.offAng, p, a)
    end
    e:SetPos(p)
    e:SetAngles(a)
end

--[[ Arme en main : entité arme, classe (« weapon_ar2 », une SWEP) ou chemin .mdl. Met le modèle de l'arme en
     bonemerge et la posture de son holdtype (opts.holdtype pour forcer, opts.stance = false pour ne pas toucher à
     l'animation, opts.action = "crouch"...). Les bases d'armes qui dessinent elles-mêmes leur modèle avec un
     décalage (TFA, ArcCW...) : opts.bone = "ValveBiped.Bip01_R_Hand" + opts.pos / opts.ang. false enlève l'arme.
     Arme ARC9 : son vrai modèle en main, et son TPIK (mains et bras du perso sur l'arme) ; opts.tpik = false
     pour garder les mains de l'animation, opts.safe = true pour la posture en sécurité.
     opts.intro = true : la prise en main de l'arme, une fois (ARC9 : son animation « ready », celle de la première
     sortie, sinon « draw »), dans la posture demandée ; opts.introRaised = true pour la jouer arme levée (holdtype
     de l'arme), puis la posture demandée d'un coup ; opts.introSounds = volume de ses sons (0 à 1, muets par
     défaut). Sans animation connue pour cette arme, rien ne change. ]]--
function OBJ:SetWeapon(w, opts)
    opts = opts or {}
    self.intro = nil
    if not w then
        self:Detach("weapon")
        self.weapon = nil
        local a = self.anim
        if a and a.kind == "stance" and a.fromWeapon then self:SetStance("normal", a.action) end
        return self
    end
    local mdl, hold, place = Scene.WeaponInfo(w, opts.safe)
    hold = opts.holdtype or hold or "pistol"
    if mdl and mdl ~= "" then
        local ao = opts
        if place and not opts.bone and not opts.attachment then
            ao = table.Copy(opts)
            ao.bone, ao.pos, ao.ang, ao.axes = place.bone, place.pos, place.ang, place.axes
            ao.scale = ao.scale or place.scale
            ao.sequence = ao.sequence or place.sequence
            ao.base = place.base
            if opts.tpik ~= false then ao.rig = place.rig end
        end
        self:Attach("weapon", mdl, ao)
    else
        self:Detach("weapon")
        log.debug("scene: no world model for weapon %s", tostring(w))
    end
    self.weapon = { spec = isstring(w) and w or mdl, holdtype = opts.holdtype, bone = opts.bone,
        pos = opts.pos, ang = opts.ang, safe = opts.safe, ent = not isstring(w) and w or nil, hold = hold,
        tpik = opts.tpik == false and false or nil }
    if opts.intro and place and place.base then
        local intro = Scene.WeaponIntro(w, place.base)
        if intro then
            intro.final, intro.t0, intro.next = hold, RealTime(), 1
            intro.volume = clamp(tonumber(opts.introSounds) or 0, 0, 1)
            self.intro = intro
            if opts.introRaised and not opts.holdtype and intro.hold then hold = intro.hold end
        end
    end
    if opts.stance ~= false then
        local cur = self.anim
        self:SetStance(hold, opts.action or (cur and cur.kind == "stance" and cur.action) or "idle")
        self.anim.fromWeapon = true
    end
    return self
end

function OBJ:GetWeapon() return self.childById.weapon end

--[[ Range l'arme tenue : son animation de rangement si sa base en a une (ARC9 : « holster »), arme levée, puis
     plus d'arme et posture mains vides. opts.sounds = volume de ses sons (0 à 1, muets par défaut) ;
     opts.done(obj) appelé une fois l'arme rangée (tout de suite sans animation ou sans arme). ]]--
function OBJ:Holster(opts)
    opts = opts or {}
    local w = self.weapon
    local function finish()
        self:SetWeapon(false)
        local a = self.anim
        if not (a and a.kind == "stance" and a.hold == "normal") then self:SetStance("normal", "idle") end
        if isfunction(opts.done) then
            local ok, err = pcall(opts.done, self)
            if not ok then log.error("scene: Holster done: %s", tostring(err)) end
        end
    end
    local child = self.childById.weapon
    local base = child and child.base
    local intro = w and base and Scene.WeaponIntro(w.ent or w.spec, base, "holster")
    if not intro then finish() return self end
    intro.t0, intro.next = RealTime(), 1
    intro.volume = clamp(tonumber(opts.sounds) or 0, 0, 1)
    intro.onEnd = finish
    self.intro = intro
    if intro.hold and w.hold ~= intro.hold then
        self:SetStance(intro.hold, "idle")
        self.anim.fromWeapon = true
    end
    return self
end

-- --- Copie d'un joueur (ou d'une entité animée) -------------------------------

function OBJ:CopyPose(src)
    local ent = self.ent
    if not IsValid(ent) or not IsValid(src) then return end
    local seq = src:GetSequence()
    if seq and seq >= 0 and ent:GetSequence() ~= seq then ent:ResetSequence(seq) end
    ent:SetCycle(src:GetCycle() or 0)
    local norm = Scene.PoseParamNormalized
    for i = 0, (src:GetNumPoseParameters() or 0) - 1 do
        local name = src:GetPoseParameterName(i)
        if name and name ~= "" then
            local v = src:GetPoseParameter(name) or 0
            if norm then
                local mn, mx = src:GetPoseParameterRange(i)
                if mn and mx then v = mn + v * (mx - mn) end
            end
            ent:SetPoseParameter(name, v)
        end
    end
end

function OBJ:CopyLooks(src)
    self:SetSkin(src:GetSkin())
    for _, bg in ipairs(src:GetBodyGroups() or {}) do self:SetBodygroup(bg.id, src:GetBodygroup(bg.id)) end
    if src.GetPlayerColor then self:SetPlayerColor(src:GetPlayerColor()) end
    self:SetMaterial(src:GetMaterial())
    for i = 0, #(src:GetMaterials() or {}) - 1 do
        local m = src:GetSubMaterial(i)
        if m and m ~= "" then self:SetSubMaterial(i, m) elseif self.sub[i] then self:SetSubMaterial(i, "") end
    end
end

--[[ Recopie un joueur : modèle, skin, groupes, couleur joueur, matériaux, arme active et sa posture, et la pose
     exacte du moment (séquence, avancement, paramètres : visée, tête, déplacement). opts.live = true : suit le
     joueur à chaque image (il s'accroupit, change d'arme, le perso du menu aussi). opts.weapon = false : sans
     l'arme ; opts.pose = false : garde l'animation de la scène.
     En direct, opts.bones recopie aussi tous les os tels que le jeu vient de les dessiner : gestes en calque
     (tir, rechargement), TPIK d'ARC9, manipulations d'autres addons. "auto" (par défaut) : oui, sauf pour toi
     en vue à la première personne (ton modèle n'est alors pas dessiné, ses os peuvent dater) ; true : toujours ;
     false : jamais (posture principale seulement). Une arme ARC9 est alors posée sous la main recopiée. ]]--
function OBJ:CopyFrom(src, opts)
    opts = opts or {}
    if not IsValid(src) then return self end
    self:SetModel(src:GetModel())
    self:CopyLooks(src)
    if opts.weapon ~= false and src.GetActiveWeapon then
        local wep = src:GetActiveWeapon()
        self:CopyWeapon(wep)
    end
    if opts.pose ~= false then
        self:CopyPose(src)
        -- Une fois copié, on continue la même séquence en boucle.
        self.anim = { kind = "seq", seq = src:GetSequence(), loop = true, cycle = src:GetCycle() }
    end
    local bones = opts.bones
    if bones == nil then bones = "auto" end
    self.copy = opts.live and { src = src, weapon = opts.weapon ~= false, pose = opts.pose ~= false, next = 0,
        bones = bones } or nil
    if self.copy and bones then self:HookBones() end
    return self
end

function OBJ:CopyWeapon(wep)
    if IsValid(wep) then
        self:SetWeapon(wep, { stance = false, safe = wep.GetSafe and wep:GetSafe() })
        local child = self.childById.weapon
        if child then child.mirror = wep end
    else
        self:SetWeapon(false)
    end
    self.copyWep, self.copyWepModel = wep, IsValid(wep) and wep:GetModel() or nil
end

-- Faut-il recopier les os à cette image ? (voir CopyFrom, opts.bones)
function OBJ:UseCopiedBones()
    local c = self.copy
    if not c or not c.bones or not IsValid(c.src) then return false end
    if c.bones ~= "auto" then return true end
    local src = c.src
    if src == LocalPlayer() and not src:ShouldDrawLocalPlayer() then return false end
    return true
end

--[[ Os du joueur tels que le jeu les a laissés (après le TPIK d'ARC9 et le reste) : on les lit sans refaire
     SetupBones, qui les recalculerait sans ces retouches, puis on les replace dans la scène. ]]--
function OBJ:CopyBonesCb(ent, n)
    if not self:UseCopiedBones() then return end
    local src = self.copy.src
    if src:GetModel() ~= self.model then return end
    local sp, sa = srcFrame(src)
    local mats = self.boneMats or {}
    self.boneMats = mats
    for i = 0, math.min(n, src:GetBoneCount() or 0) - 1 do
        local m = src:GetBoneMatrix(i)
        if m then
            local lp, la = WorldToLocal(m:GetTranslation(), m:GetAngles(), sp, sa)
            local wp, wa = LocalToWorld(lp, la, self.pos, self.ang)
            local nm = mats[i]
            if not nm then nm = Matrix() mats[i] = nm end
            nm:Identity()
            nm:SetTranslation(wp)
            nm:SetAngles(wa)
            local sc = m:GetScale()
            if sc then nm:Scale(sc) end
            -- Un os hors du masque de ce passage refuse (« Bone is unwriteable ») : on le laisse, sans erreur.
            pcall(ent.SetBoneMatrix, ent, i, nm)
        end
    end
end

function OBJ:ThinkCopy(now)
    local c = self.copy
    local src = c.src
    if not IsValid(src) then self.copy = nil return end
    if src:GetModel() ~= self.model then
        self:CopyFrom(src, { live = true, weapon = c.weapon, pose = c.pose, bones = c.bones })
        return
    end
    if c.weapon and src.GetActiveWeapon then
        local wep = src:GetActiveWeapon()
        local wmdl = IsValid(wep) and wep:GetModel() or nil
        if wep ~= self.copyWep or wmdl ~= self.copyWepModel then self:CopyWeapon(wep) end
    end
    if c.pose then self:CopyPose(src) end
    -- Skin, groupes et couleurs ne changent pas souvent : deux fois par seconde.
    if now >= c.next then
        c.next = now + 0.5
        self:CopyLooks(src)
    end
end

-- --- Réglages en bloc (AddModel, Attach, LoadScene) ---------------------------------------

function OBJ:Apply(o, isChild)
    if not istable(o) then return self end
    if not isChild then
        if o.pos then self:SetPos(o.pos) end
        if o.ang then self:SetAngles(o.ang) end
    end
    if o.scale then self:SetScale(o.scale) end
    if o.skin then self:SetSkin(o.skin) end
    if o.bodygroups then self:SetBodygroups(o.bodygroups) end
    if o.color then self:SetColor(o.color) end
    if o.alpha then self:SetAlpha(o.alpha) end
    if o.playerColor then self:SetPlayerColor(toVec(o.playerColor)) end
    if o.material then self:SetMaterial(o.material) end
    if o.sub then for i, m in pairs(o.sub) do self:SetSubMaterial(tonumber(i) or i, m) end end
    if o.pickable ~= nil then self:SetPickable(o.pickable) end
    if o.visible ~= nil then self:SetVisible(o.visible) end
    if o.rate then self:SetRate(o.rate) end
    if o.stance then
        local s = istable(o.stance) and o.stance or { o.stance }
        self:SetStance(s.hold or s[1], s.action or s[2])
    end
    if o.sequence then self:SetSequence(o.sequence, { loop = o.loop }) end
    if o.weapon then
        -- Avec une posture donnée (o.stance), l'arme ne la remplace pas par celle de son holdtype.
        local w = o.weapon
        local wo = {}
        if istable(w) then
            wo.holdtype, wo.bone, wo.safe, wo.tpik = w.holdtype, w.bone, w.safe, w.tpik
            wo.pos, wo.ang = w.pos and toVec(w.pos), w.ang and toAng(w.ang)
            w = w.spec or w[1]
        end
        if o.stance then wo.stance = false end
        self:SetWeapon(w, wo)
    end
    if o.pose then self:ApplyPose(o.pose, 0) end
    if o.bones then
        for name, spec in pairs(o.bones) do
            self:SetBone(tonumber(name) or name, { ang = spec.ang and toAng(spec.ang), pos = spec.pos and toVec(spec.pos),
                scale = spec.scale and toVec(spec.scale) }, 0)
        end
    end
    if o.poseParams then for k, v in pairs(o.poseParams) do self:SetPoseParam(k, v) end end
    if o.look ~= nil then self:LookAt(o.look) end
    if o.children then
        for _, c in ipairs(o.children) do
            if c.id ~= "weapon" then self:Attach(c.id, c.model, c) end
        end
    end
    if o.OnClick then self.OnClick = o.OnClick end
    if o.OnHover then self.OnHover = o.OnHover end
    return self
end

-- Ce qui suffit pour refaire l'objet (Apply), en types simples (pour util.TableToJSON ou le réseau).
function OBJ:Save()
    local t = { id = self.id, model = self.model, scale = self.scale ~= 1 and self.scale or nil,
        skin = self.skin ~= 0 and self.skin or nil, color = colT(self.color), alpha = self.alpha ~= 1 and self.alpha or nil,
        material = self.material ~= "" and self.material or nil, pickable = self.pickable, visible = self.visible }
    if not self.parent then t.pos, t.ang = vecT(self.pos), angT(self.ang)
    else
        t.bone, t.attachment, t.merge = self.bone, self.attachment, self.merge
        t.axes = self.axes
        t.pos, t.ang = vecT(self.offPos), angT(self.offAng)
    end
    if next(self.bodygroups) then t.bodygroups = table.Copy(self.bodygroups) end
    if next(self.sub) then t.sub = table.Copy(self.sub) end
    if self.playerColor then t.playerColor = vecT(self.playerColor) end
    local a = self.anim
    if a and a.kind == "stance" then t.stance = { a.hold, a.action }
    elseif a and a.kind == "seq" then
        local seq = a.seq
        if isnumber(seq) and IsValid(self.ent) then seq = self.ent:GetSequenceName(seq) end
        t.sequence, t.loop = seq, a.loop
    end
    if self.rate ~= 1 then t.rate = self.rate end
    if self.weapon then
        local w = self.weapon
        t.weapon = { spec = w.spec, holdtype = w.holdtype, bone = w.bone, safe = w.safe, tpik = w.tpik,
            pos = w.pos and vecT(toVec(w.pos)), ang = w.ang and angT(toAng(w.ang)) }
    end
    if next(self.bones) then
        t.bones = {}
        for name, b in pairs(self.bones) do
            t.bones[name] = { ang = angT(b.ta), pos = vecT(b.tp), scale = vecT(b.ts) }
        end
    end
    if self.look and not isvector(self.look) then t.look = self.look end
    if #self.children > 0 then
        t.children = {}
        for _, c in ipairs(self.children) do
            if c.id ~= "weapon" then t.children[#t.children + 1] = c:Save() end
        end
    end
    return t
end

-- --- Image par image ------------------------------------------------------------

function OBJ:Think(dt, now, scene)
    local ent = self.ent
    if not IsValid(ent) then return end
    -- Arrondi à 1 en fin de course : sans ça, le fondu traîne des secondes à 0,999 (dessin transparent).
    self.fade = self.fade > 0.99 and 1 or lerpExp(self.fade, 1, 14, dt)
    self.hoverK = lerpExp(self.hoverK, scene.hover == self and 1 or 0, 16, dt)
    if self.copy then
        self:ThinkCopy(now)
    elseif self.anim and not self.paused and not scene.paused then
        ent:FrameAdvance(dt * self.rate)
        local a = self.anim
        if ent:GetCycle() >= 0.999 then
            if a.after then
                self.anim, self.copy = a.after, a.afterCopy
                if self.anim.kind == "none" then self.anim = nil else self:ApplyAnim() end
            elseif a.loop then
                ent:SetCycle(0)
            end
        end
    end
    if next(self.bones) then self:ThinkBones(now) end
    if self.look then self:ThinkLook(dt, scene) end
    for _, c in ipairs(self.children) do
        if IsValid(c.ent) then
            c.fade = self.fade
            if next(c.bones) then c:ThinkBones(now) end
        end
    end
    if self.intro then self:ThinkIntro() end
    ent:InvalidateBoneCache()
    if self.childById.weapon or self.rig then self:PrepareRig() end
end

-- Prise en main en cours : la séquence de l'arme avance (les mains du perso la suivent par le TPIK), ses sons
-- partent à leur heure, puis l'arme revient à son repos et le perso à la posture demandée.
function OBJ:ThinkIntro()
    local it, w = self.intro, self.childById.weapon
    local we = w and w.ent
    if not IsValid(we) then self.intro = nil return end
    if not it.seqId then
        it.seqId = isnumber(it.seq) and it.seq or we:LookupSequence(it.seq)
        if not it.seqId or it.seqId < 0 then
            self.intro = nil
            self:EndIntro(it, w)
            return
        end
        it.dur = (tonumber(it.time) or we:SequenceDuration(it.seqId) or 0) * (tonumber(it.mult) or 1)
        if it.dur <= 0.05 then
            self.intro = nil
            self:EndIntro(it, w)
            return
        end
        we:ResetSequence(it.seqId)
    end
    local t = RealTime() - it.t0
    we:SetCycle(clamp(t / it.dur, 0, 1))
    local ev = istable(it.events) and it.events
    while ev and ev[it.next] do
        local e = ev[it.next]
        local at = (tonumber(e.t) or 0) * (tonumber(it.mult) or 1)
        if at > t then break end
        it.next = it.next + 1
        local snd = e.s
        if istable(snd) then snd = snd[math.random(#snd)] end
        local ply = LocalPlayer()
        if it.volume > 0 and isstring(snd) and snd ~= "" and IsValid(ply) then
            ply:EmitSound(snd, tonumber(e.l) or 75, tonumber(e.p) or 100, it.volume * (tonumber(e.v) or 1), CHAN_STATIC)
        end
    end
    if t >= it.dur then
        self.intro = nil
        self:EndIntro(it, w)
    end
end

function OBJ:EndIntro(it, w)
    if it.onEnd then it.onEnd() return end
    if w and IsValid(w.ent) then w:ApplyAnim() end
    local a = self.anim
    if it.final and a and a.kind == "stance" and a.fromWeapon and a.hold ~= it.final then
        self:SetStance(it.final, a.action)
        self.anim.fromWeapon = true
    end
end

-- Dessin (lumières déjà posées par la scène). blend = opacité du panneau.
-- À demi transparent (fondu, SetAlpha) : d'abord une passe de profondeur, couleurs coupées. Sans elle, le modèle se
-- voit à travers lui-même (mains à travers le torse, intérieur du casque) ; avec, seul le devant se mélange au fond,
-- comme un calque qui apparaît. À 99 % et plus, dessin opaque : un modèle presque opaque mais dessiné transparent
-- montrait son intérieur, en noir, à la fin des fondus.
local function opacity(a)
    return a >= 0.99 and 1 or a
end

function OBJ:Draw(blend)
    local ent = self.ent
    if not self.visible or not IsValid(ent) then return end
    local a = self.alpha * self.fade * blend
    if a <= 0.003 then return end
    local c = self.color
    local own = opacity(a * (c.a or 255) / 255)
    render.SetLightingOrigin(self.pos)
    if own < 1 then
        render.SetBlend(1)
        render.OverrideColorWriteEnable(true, false)
        if render.OverrideAlphaWriteEnable then render.OverrideAlphaWriteEnable(true, false) end
        ent:DrawModel()
        for _, ch in ipairs(self.children) do ch:DrawChild(1) end
        render.OverrideColorWriteEnable(false, false)
        if render.OverrideAlphaWriteEnable then render.OverrideAlphaWriteEnable(false, false) end
    end
    render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
    render.SetBlend(own)
    ent:DrawModel()
    for _, ch in ipairs(self.children) do ch:DrawChild(opacity(a)) end
end

function OBJ:DrawChild(a)
    local e = self.ent
    if not self.visible or not IsValid(e) then return end
    if not self.merge then self:PlaceOnParent() end
    local c = self.color
    render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
    render.SetBlend(opacity(a * self.alpha * (c.a or 255) / 255))
    e:DrawModel()
end

-- Silhouette seule (contour) : pas de couleur, l'état du stencil fait tout.
function OBJ:DrawShape()
    local ent = self.ent
    if not self.visible or not IsValid(ent) then return end
    ent:DrawModel()
    for _, ch in ipairs(self.children) do
        if ch.visible and IsValid(ch.ent) then ch.ent:DrawModel() end
    end
end

function OBJ:Destroy()
    for _, c in ipairs(self.children) do c:Destroy() end
    self.children, self.childById = {}, {}
    if IsValid(self.ent) then untrack(self.ent) end
    self.ent, self.removed = nil, true
end

-- Boîte de l'objet dans la scène : centre, rayon de la sphère qui l'entoure, mins/maxs locaux (taille appliquée).
function OBJ:Bounds()
    local ent = self.ent
    if not IsValid(ent) then return self.pos, 16, Vector(-8, -8, 0), Vector(8, 8, 16) end
    local mins, maxs = ent:GetRenderBounds()
    if not mins then mins, maxs = ent:GetModelBounds() end
    mins, maxs = mins * self.scale, maxs * self.scale
    local center = LocalToWorld((mins + maxs) * 0.5, ANG0, self.pos, self.ang)
    return center, (maxs - mins):Length() * 0.5, mins, maxs
end

-- === Panneau ==================================================================

local SCENE = {}

local DEFAULT_LIGHTS = {
    { yaw = 40, pitch = 35, color = Color(255, 250, 244), intensity = 1 },        -- principale, devant à gauche
    { yaw = -65, pitch = 5, color = Color(196, 210, 226), intensity = 0.38 },     -- d'appoint, à droite
    { yaw = 180, pitch = 25, color = "accent", intensity = 0.65 },                -- de contre, couleur d'accent
}

function SCENE:Init()
    self.objs, self.list = {}, {}
    self.cam = { target = Vector(0, 0, 36), yaw = 180, pitch = 4, dist = 110, fov = 40 }
    self.cur = { target = Vector(0, 0, 36), yaw = 180, pitch = 4, dist = 110, fov = 40 }
    self.limits = { pitch = { -40, 70 }, dist = { 8, 2000 }, pan = 60 }
    self.controls = { rotate = true, zoom = true, pan = false }
    self.autoRotate, self.lastInput, self.vel = 0, 0, 0
    self.bg = { kind = "color" }
    self.floor = { shadow = 0.5 }
    self.ambient = Color(34, 37, 41)
    self.lights = table.Copy(DEFAULT_LIGHTS)
    self.outline = "accent"
    self.camPos = Vector(0, 0, 0)
    self:SetMouseInputEnabled(true)
end

function SCENE:OnRemove()
    for _, o in ipairs(self.list) do o:Destroy() end
    self.objs, self.list = {}, {}
end

-- --- Objets ---------------------------------------------------------------------

-- Ajoute (ou remplace le modèle de) l'objet id. Pas « Add » : Panel:Add existe déjà (panneau enfant).
-- opts : pos, ang, scale, skin, bodygroups, color, alpha,
-- playerColor, material, sub, stance, sequence, weapon, pose, bones, look, pickable, children, OnClick, OnHover.
function SCENE:AddModel(id, model, opts)
    id = id or (#self.list + 1)
    local o = self.objs[id]
    if not o then
        o = newObj(self, id)
        self.objs[id] = o
        self.list[#self.list + 1] = o
    end
    if opts and opts.pos then o.pos = toVec(opts.pos) end
    if opts and opts.ang then o.ang = toAng(opts.ang) end
    o:SetModel(model)
    o:Apply(opts)
    return o
end

-- Un joueur tel qu'il est (CopyFrom) : opts.live, opts.weapon, opts.pose, plus les champs de AddModel.
function SCENE:AddPlayer(id, ply, opts)
    opts = opts or {}
    local o = self:AddModel(id, IsValid(ply) and ply:GetModel() or "models/player/kleiner.mdl", opts)
    if IsValid(ply) then o:CopyFrom(ply, opts) end
    return o
end

function SCENE:GetObject(id) return self.objs[id] end
function SCENE:Objects() return self.list end

function SCENE:RemoveObject(id)
    local o = self.objs[id]
    if not o then return self end
    o:Destroy()
    self.objs[id] = nil
    for i, k in ipairs(self.list) do if k == o then table.remove(self.list, i) break end end
    if self.hover == o then self.hover = nil end
    return self
end

function SCENE:ClearObjects()
    for _, o in ipairs(self.list) do o:Destroy() end
    self.objs, self.list, self.hover = {}, {}, nil
    return self
end

-- --- Caméra ---------------------------------------------------------------------

function SCENE:ClampCam(c)
    local L = self.limits
    c.pitch = clamp(c.pitch, L.pitch[1], L.pitch[2])
    c.dist = clamp(c.dist, L.dist[1], L.dist[2])
    if L.yaw then
        local d = math.AngleDifference(c.yaw, L.yaw[3] or 180)
        c.yaw = (L.yaw[3] or 180) + clamp(d, L.yaw[1], L.yaw[2])
    end
end

--[[ spec = { target = Vector, yaw, pitch, dist, fov } (champs absents gardés). instant = sans glisser.
     yaw 180 = de face pour un modèle tourné vers +X (les modèles de joueur) ; pitch > 0 = vu d'au-dessus. ]]--
function SCENE:SetCamera(spec, instant)
    local c = self.cam
    if spec.target then c.target = toVec(spec.target) end
    if spec.yaw then c.yaw = spec.yaw end
    if spec.pitch then c.pitch = spec.pitch end
    if spec.dist then c.dist = spec.dist end
    if spec.fov then c.fov = spec.fov end
    self:ClampCam(c)
    if instant then
        local u = self.cur
        u.target, u.yaw, u.pitch, u.dist, u.fov = Vector(c.target.x, c.target.y, c.target.z), c.yaw, c.pitch, c.dist, c.fov
    end
    return self
end

function SCENE:GetCamera()
    local c = self.cam
    return { target = Vector(c.target.x, c.target.y, c.target.z), yaw = c.yaw, pitch = c.pitch, dist = c.dist, fov = c.fov }
end

-- Position et angle de la caméra à cette image.
function SCENE:CameraPos()
    local u, fx = self.cur, self.fx
    if fx and (fx.p ~= 0 or fx.y ~= 0 or fx.k ~= 0) then
        local a = Angle(u.pitch + fx.p, u.yaw + fx.y, 0)
        return u.target - Angle(u.pitch, u.yaw, 0):Forward() * (u.dist * (1 - fx.k)), a
    end
    local a = Angle(u.pitch, u.yaw, 0)
    return u.target - a:Forward() * u.dist, a
end

-- limits = { pitch = { min, max }, dist = { min, max }, yaw = { -gauche, +droite, centre }, pan = rayon }
function SCENE:SetLimits(l)
    for k, v in pairs(l or {}) do self.limits[k] = v end
    self:ClampCam(self.cam)
    return self
end

-- controls = { rotate = bouton gauche, zoom = molette, pan = bouton droit ou du milieu }
function SCENE:SetControls(c)
    for k, v in pairs(c or {}) do self.controls[k] = v end
    return self
end

-- Tourne tout seul (degrés par seconde) quand personne ne touche la scène depuis 2,5 s ; 0 = non.
function SCENE:SetAutoRotate(speed) self.autoRotate = tonumber(speed) or 0 return self end
function SCENE:SetPaused(b) self.paused = b ~= false return self end

-- Demi-angles de vue (tangentes), mesurés au premier dessin ; avant, calculés.
function SCENE:TanHalf()
    local w, h = self:GetSize()
    local c = self.calib
    if c and c.w == w and c.h == h and c.fov == self.cur.fov then return c.th, c.tv end
    local th = math.tan(rad(self.cur.fov / 2))
    return th, th * h / max(w, 1)
end

--[[ Cadre un objet (tout entier, ou opts.bone = un os : la tête, le buste), en gardant l'angle de vue sauf
     opts.yaw / opts.pitch. opts.padding (1,05) : marge ; opts.radius : taille à montrer autour de l'os ;
     opts.fit = "height" : la hauteur du modèle remplit le cadre (personnage debout dans un panneau haut ; sans ça,
     c'est la sphère qui l'englobe, bras et marges du rendu compris, qui doit rentrer, et il paraît petit) ;
     opts.fov ; opts.instant. Refait tout seul quand le panneau change de taille, tant qu'on n'a pas zoomé. ]]--
function SCENE:FocusOn(id, opts)
    opts = opts or {}
    self.focus = { id = id, opts = opts }
    self.userMoved = false
    self:ApplyFocus(opts.instant)
    return self
end

-- Cadrage d'un objet (voir FocusOn) sans rien changer : { target, dist, yaw, pitch, fov }, ou nil sans objet.
function SCENE:FramingOf(id, opts)
    opts = opts or {}
    local o = id and self.objs[id] or self.list[1]
    if not o then return end
    local center, radius = o:Bounds()
    local halfH, halfW
    if opts.fit == "height" and not opts.bone and IsValid(o.ent) then
        -- Boîte du modèle (pas celle du rendu, plus large) : la vraie taille d'un personnage debout.
        local mins, maxs = o.ent:GetModelBounds()
        if mins then
            mins, maxs = mins * o.scale, maxs * o.scale
            center = LocalToWorld((mins + maxs) * 0.5, ANG0, o.pos, o.ang)
            halfH = (maxs.z - mins.z) * 0.5
            halfW = max(maxs.x - mins.x, maxs.y - mins.y) * 0.5
        end
    end
    if opts.bone then
        local p = o:GetBonePos(opts.bone)
        if p then center = p end
        radius = opts.radius or radius * 0.3
    elseif opts.radius then
        radius = opts.radius
    end
    if opts.offset then center = center + toVec(opts.offset) end
    local th, tv = self:TanHalf()
    if opts.fov and opts.fov ~= self.cur.fov then
        local r = math.tan(rad(opts.fov / 2)) / math.tan(rad(self.cur.fov / 2))
        th, tv = th * r, tv * r
    end
    local dist
    if halfH then
        -- La hauteur remplit le cadre ; on recule seulement si la largeur du modèle ne rentre plus.
        dist = max(halfH / tv, halfW / th) * (opts.padding or 1.05)
    else
        local half = math.atan(min(th, tv))
        dist = radius / math.sin(half) * (opts.padding or 1.05)
    end
    return { target = center, dist = dist, yaw = opts.yaw, pitch = opts.pitch, fov = opts.fov }
end

-- Le point cadré devient le centre du déplacement (limits.pan), et le recul permis suit le cadrage.
function SCENE:SetHome(spec)
    self.home = spec.target
    if spec.dist and spec.dist > self.limits.dist[2] then self.limits.dist[2] = spec.dist * 1.5 end
end

function SCENE:ApplyFocus(instant)
    local f = self.focus
    if not f then return end
    local spec = self:FramingOf(f.id, f.opts)
    if not spec then return end
    if spec.fov then self.cam.fov = spec.fov self.cur.fov = spec.fov end
    self:SetHome(spec)
    self:SetCamera(spec, instant or f.first == nil)
    f.first = false
end

function SCENE:PerformLayout(w, h)
    if self.focus and not self.userMoved and (w ~= self.lastW or h ~= self.lastH) then
        self.lastW, self.lastH = w, h
        self:ApplyFocus(true)
    end
end

-- Plans enregistrés : scene:AddShot("tete", { target, yaw, pitch, dist }) puis scene:GoTo("tete").
function SCENE:AddShot(name, spec) self.shots = self.shots or {} self.shots[name] = spec return self end
function SCENE:GoTo(name, instant)
    local s = self.shots and self.shots[name]
    if s then
        if s.focus then self:FocusOn(s.focus, s) else self:SetCamera(s, instant) end
    end
    return self
end

-- --- Animations de caméra -------------------------------------------------------

--[[ Ce que fait la souris pendant une animation (opts.input de MoveCamera, Orbit, PlayPath) :
       "stop" (par défaut) : le joueur tourne, zoome ou déplace la caméra, l'animation s'arrête ;
       "lock" : la souris ne bouge plus la caméra jusqu'à la fin (les clics sur les objets marchent toujours) ;
       "free" : les deux à la fois. ]]--
local CAM_ANIMS = { "camAnim", "orbit", "path" }

local function easeOf(e)
    if isfunction(e) then return e end
    return UI.Ease[e or "inOut"] or UI.Ease.inOut
end

local function camCopy(c)
    return { target = Vector(c.target.x, c.target.y, c.target.z), yaw = c.yaw, pitch = c.pitch, dist = c.dist, fov = c.fov }
end

-- Plan (nom d'AddShot) ou spec -> cadrage complet { target, yaw, pitch, dist, fov } à partir de la caméra actuelle.
function SCENE:ResolveShot(spec)
    if isstring(spec) then spec = self.shots and self.shots[spec] end
    if not istable(spec) then return end
    local to = camCopy(self.cam)
    if spec.focus ~= nil then
        local fr = self:FramingOf(spec.focus ~= true and spec.focus or nil, spec)
        if fr then
            self:SetHome(fr)
            to.target, to.dist = fr.target, fr.dist
        end
    end
    if spec.target then to.target = toVec(spec.target) end
    for _, k in ipairs({ "yaw", "pitch", "dist", "fov" }) do if spec[k] then to[k] = spec[k] end end
    self:ClampCam(to)
    return to
end

local function startMove(self, to, opts)
    self.camAnim = { from = camCopy(self.cur), to = to, t0 = RealTime(), time = max(tonumber(opts.time) or 0.8, 0.01),
        ease = easeOf(opts.ease), spin = tonumber(opts.spin) or 0, input = opts.input, onDone = opts.onDone }
    self.focus = nil
end

--[[ Va à un cadrage en `opts.time` secondes (0,8) avec une courbe (opts.ease : "inOut" par défaut, "out", "linear",
     "back", ou une fonction t -> t). spec : comme SetCamera, un nom de plan (AddShot), ou { focus = id, bone... }
     comme FocusOn. opts.spin : tours en plus, en degrés (360 = un tour complet en chemin). opts.onDone(scene).
     Remplace l'animation de caméra en cours. ]]--
function SCENE:MoveCamera(spec, opts)
    opts = opts or {}
    local to = self:ResolveShot(spec)
    if not to then return self end
    self.orbit, self.path = nil, nil
    startMove(self, to, opts)
    return self
end

--[[ Tourne autour du sujet : opts.speed degrés par seconde (20 ; négatif = dans l'autre sens), opts.pitch et opts.dist
     = un nombre, ou { min, max } pour monter et descendre doucement sur opts.period secondes (8). opts.time : durée,
     sans fin par défaut. opts.resume (en mode "stop") : au lieu de s'arrêter quand le joueur touche, reprend
     `resume` secondes après qu'il a lâché. opts.onDone(scene) à la fin de opts.time. ]]--
function SCENE:Orbit(opts)
    opts = opts or {}
    self.camAnim, self.path = nil, nil
    self.orbit = { speed = tonumber(opts.speed) or 20, pitch = opts.pitch, dist = opts.dist, period = max(tonumber(opts.period) or 8, 0.5),
        time = tonumber(opts.time), resume = tonumber(opts.resume), input = opts.input, onDone = opts.onDone, el = 0 }
    self.focus = nil
    return self
end

--[[ Enchaîne des plans : shots = { "tete", { focus = "perso", bone = "ValveBiped.Bip01_Head1", time = 1.2, hold = 2 },
     { yaw = 220, dist = 140 }, ... }. Chaque plan : un nom (AddShot) ou une spec de MoveCamera, avec time (durée du
     trajet), hold (pause une fois arrivé), ease, spin. opts : time, hold (1,5), ease par défaut, loop, input,
     onDone(scene) (sans loop). ]]--
function SCENE:PlayPath(shots, opts)
    opts = opts or {}
    if not istable(shots) or #shots == 0 then return self end
    self.camAnim, self.orbit = nil, nil
    self.path = { shots = shots, i = 0, opts = opts, input = opts.input, onDone = opts.onDone }
    self.focus = nil
    return self
end

-- Arrête MoveCamera, Orbit et PlayPath : la caméra reste où elle est.
function SCENE:StopCamera()
    self.camAnim, self.orbit, self.path = nil, nil, nil
    local u = self.cur
    self:SetCamera({ target = u.target, yaw = u.yaw, pitch = u.pitch, dist = u.dist, fov = u.fov })
    return self
end

function SCENE:IsCameraAnimating() return (self.camAnim or self.orbit or self.path) ~= nil end

-- Une animation empêche-t-elle la souris de bouger la caméra ?
function SCENE:CameraLocked()
    for _, k in ipairs(CAM_ANIMS) do
        local a = self[k]
        if a and a.input == "lock" then return true end
    end
    return false
end

-- Le joueur a bougé la caméra : les animations en mode "stop" s'arrêtent (une orbite avec resume se met en pause).
function SCENE:CameraTouched()
    for _, k in ipairs(CAM_ANIMS) do
        local a = self[k]
        if a and (a.input or "stop") == "stop" then
            if k == "orbit" and a.resume then a.touched = true else self[k] = nil end
        end
    end
end

-- Petit tremblement : strength en degrés (1,5), sur time secondes (0,4), qui s'éteint.
function SCENE:Shake(strength, time)
    self.shake = { s = tonumber(strength) or 1.5, time = max(tonumber(time) or 0.4, 0.01), t0 = RealTime() }
    return self
end

-- Zoom bref aller-retour (un clic, un achat) : amount = part de la distance (0,08 = 8 % plus près), sur time secondes (0,25).
function SCENE:Punch(amount, time)
    self.punch = { a = tonumber(amount) or 0.08, time = max(tonumber(time) or 0.25, 0.01), t0 = RealTime() }
    return self
end

function SCENE:ThinkMove(now)
    local a = self.camAnim
    local t = clamp((now - a.t0) / a.time, 0, 1)
    local k = a.ease(t)
    local f, to, c, u = a.from, a.to, self.cam, self.cur
    c.target = LerpVector(k, f.target, to.target)
    c.yaw = f.yaw + (math.AngleDifference(to.yaw, f.yaw) + a.spin) * k
    c.pitch = Lerp(k, f.pitch, to.pitch)
    c.dist = Lerp(k, f.dist, to.dist)
    c.fov = Lerp(k, f.fov, to.fov)
    u.target, u.yaw, u.pitch, u.dist, u.fov = Vector(c.target.x, c.target.y, c.target.z), c.yaw, c.pitch, c.dist, c.fov
    if t >= 1 then
        self.camAnim = nil
        if a.onDone then a.onDone(self) end
    end
end

local function swing(v, s)
    if istable(v) then return Lerp((s + 1) / 2, v[1], v[2]) end
    return tonumber(v)
end

function SCENE:ThinkOrbit(now)
    local o, c = self.orbit, self.cam
    -- Temps réel écoulé (pas RealFrameTime) : la durée et la vitesse tiennent même si le panneau saute des images.
    local dt = clamp(now - (o.last or now), 0, 0.1)
    o.last = now
    if o.touched then
        if self.press or now - self.lastInput < o.resume then return end
        o.touched = false
    end
    o.el = o.el + dt
    c.yaw = c.yaw + o.speed * dt
    local ph = o.el / o.period * 2 * math.pi
    c.pitch = swing(o.pitch, math.sin(ph)) or c.pitch
    c.dist = swing(o.dist, math.cos(ph)) or c.dist
    self:ClampCam(c)
    if o.time and o.el >= o.time then
        self.orbit = nil
        if o.onDone then o.onDone(self) end
    end
end

function SCENE:ThinkPath(now)
    local p = self.path
    if self.camAnim then return end
    if p.wait then
        if now < p.wait then return end
        p.wait = nil
    end
    p.i = p.i + 1
    if p.i > #p.shots then
        if not p.opts.loop then
            self.path = nil
            if p.onDone then p.onDone(self) end
            return
        end
        p.i = 1
    end
    local shot, o = p.shots[p.i], p.opts
    local spec = isstring(shot) and self.shots and self.shots[shot] or shot
    local to = self:ResolveShot(spec)
    if not to then p.wait = now return end
    local hold = istable(spec) and spec.hold or o.hold or 1.5
    startMove(self, to, { time = istable(spec) and spec.time or o.time, ease = istable(spec) and spec.ease or o.ease,
        spin = istable(spec) and spec.spin, input = p.input,
        onDone = function(s) if s.path == p then p.wait = RealTime() + hold end end })
end

-- Décalages du tremblement et du zoom bref à cette image (dans CameraPos : le survol les suit aussi).
function SCENE:ThinkFX(now)
    local fx = self.fx or {}
    self.fx = fx
    fx.p, fx.y, fx.k = 0, 0, 0
    local sh = self.shake
    if sh then
        local t = (now - sh.t0) / sh.time
        if t >= 1 then self.shake = nil else
            local env = (1 - t) * (1 - t) * sh.s
            fx.p = math.sin(now * 47) * env
            fx.y = math.sin(now * 31 + 1.3) * env
        end
    end
    local pu = self.punch
    if pu then
        local t = (now - pu.t0) / pu.time
        if t >= 1 then self.punch = nil else fx.k = pu.a * math.sin(math.pi * t) end
    end
end

-- --- Fond, sol, lumières, contour ----------------------------------------------------

--[[ Fond :
       { color = Color }                       uni (par défaut : Surface1 du thème)
       { gradient = { haut, bas } }            dégradé vertical opaque
       { material = "chemin.png" ou IMaterial } image qui couvre le panneau (recadrée, proportions gardées)
       { blur = 4, tint = Color }              flou du jeu derrière, voile par-dessus (Bg du thème à 150)
       "none"                                  transparent (le parent se voit derrière)
     Plus, avec color ou gradient : glow = "accent" ou Color, glowStrength (0,14), glowSize (0,55), glowY (0,55) :
     une lueur ronde derrière le modèle, qui fond dans le fond. ]]--
function SCENE:SetBackground(spec)
    if spec == "none" or spec == false then self.bg = { kind = "none" } return self end
    spec = istable(spec) and spec or {}
    local bg = { color = spec.color, glow = spec.glow, glowStrength = spec.glowStrength, glowSize = spec.glowSize,
        glowY = spec.glowY, tint = spec.tint }
    if spec.blur then bg.kind, bg.blur = "blur", tonumber(spec.blur) or 4
    elseif spec.material then
        bg.kind = "material"
        bg.mat = isstring(spec.material) and Material(spec.material, "smooth mips") or spec.material
        bg.matPath = isstring(spec.material) and spec.material or nil
    elseif spec.gradient then bg.kind, bg.gradient = "gradient", spec.gradient
    else bg.kind = "color" end
    self.bg = bg
    return self
end

-- floor = { shadow = 0-1 (0 = aucune), color = Color ou "accent" (disque de sol qui fond au bord), size, z }
function SCENE:SetFloor(spec)
    self.floor = istable(spec) and spec or {}
    return self
end

-- Lumière ambiante, et jusqu'à 6 lumières { yaw, pitch, color (Color ou "accent"), intensity, world }.
-- yaw / pitch : depuis la caméra (0, 0 = la lumière vient de la caméra), sauf world = true (angles de la scène).
function SCENE:SetAmbient(c) self.ambient = toColor(c) or self.ambient return self end
function SCENE:SetLights(list)
    self.lights = istable(list) and list or {}
    return self
end
function SCENE:ResetLights() self.lights = table.Copy(DEFAULT_LIGHTS) return self end

-- Contour au survol d'un objet cliquable : "accent" (par défaut), une Color, ou false. width en px 1080p (2).
-- always = true : contour même sans OnClick (un objet qu'on montre, pas qu'on achète).
function SCENE:SetOutline(c, width, always)
    self.outline, self.outlineW, self.outlineAlways = c, width, always == true
    return self
end
-- Coins arrondis : rayon en px d'écran (UI.R() par défaut).
function SCENE:SetRadius(r) self.radius = r return self end

function SCENE:UsePreset(name)
    local fn = Scene.Presets[name]
    if fn then fn(self) else log.warn("scene: unknown preset %s", tostring(name)) end
    return self
end

-- --- Souris -------------------------------------------------------------------------

function SCENE:OnMousePressed(code)
    local mx, my = gui.MouseX(), gui.MouseY()
    self.press = { code = code, x = mx, y = my, lx = mx, ly = my, moved = false }
    self.vel = 0
    self:MouseCapture(true)
end

function SCENE:OnMouseReleased(code)
    self:MouseCapture(false)
    local p = self.press
    self.press = nil
    self.lastInput = RealTime()
    if not p or p.moved then return end
    local o = self.hover
    if o then
        local handled = false
        if o.OnClick then o:OnClick(code) handled = true end
        if self.OnObjectClick then self:OnObjectClick(o, code) handled = true end
        if handled then UI.Sound("click") end
    end
end

function SCENE:OnMouseWheeled(delta)
    if not self.controls.zoom or self:CameraLocked() then return false end
    self:CameraTouched()
    self.cam.dist = self.cam.dist * (0.88 ^ delta)
    self:ClampCam(self.cam)
    self.userMoved, self.lastInput = true, RealTime()
    return true
end

function SCENE:ThinkInput(dt, now)
    local p = self.press
    local c = self.cam
    if p then
        if not input.IsMouseDown(p.code) then self:OnMouseReleased(p.code) return end
        local mx, my = gui.MouseX(), gui.MouseY()
        local dx, dy = mx - p.lx, my - p.ly
        p.lx, p.ly = mx, my
        if abs(mx - p.x) + abs(my - p.y) > 3 then p.moved = true end
        if p.moved and (dx ~= 0 or dy ~= 0) and self:CameraLocked() then
            self.lastInput = now
        elseif p.moved and (dx ~= 0 or dy ~= 0) then
            self.lastInput = now
            if (p.code == MOUSE_LEFT and self.controls.rotate) or (p.code ~= MOUSE_LEFT and self.controls.pan) then
                self:CameraTouched()
            end
            if p.code == MOUSE_LEFT and self.controls.rotate then
                c.yaw = c.yaw - dx * 0.45
                c.pitch = c.pitch + dy * 0.3
                self.vel = lerpExp(self.vel, -dx * 0.45 / max(dt, 0.001), 20, dt)
            elseif self.controls.pan then
                local _, a = self:CameraPos()
                local k = c.dist * 0.0018
                c.target = c.target - a:Right() * (dx * k) + a:Up() * (dy * k)
                -- Pas plus loin que limits.pan du point cadré.
                local home, L = self.home, self.limits.pan
                if home and L then
                    local off = c.target - home
                    if off:Length() > L then c.target = home + off:GetNormalized() * L end
                end
                self.userMoved = true
            end
            self:ClampCam(c)
        elseif p.moved then
            self.vel = lerpExp(self.vel, 0, 20, dt)
        end
    else
        -- Inertie, puis rotation automatique.
        if self.camAnim or self.orbit or self.path then
            self.vel = 0
        elseif abs(self.vel) > 0.5 then
            c.yaw = c.yaw + self.vel * dt
            self.vel = self.vel * math.exp(-4 * dt)
            self:ClampCam(c)
        elseif self.autoRotate ~= 0 and now - self.lastInput > 2.5 then
            c.yaw = c.yaw + self.autoRotate * dt
            self:ClampCam(c)
        end
    end
end

function SCENE:ThinkCamera(dt)
    local now = RealTime()
    if self.path then self:ThinkPath(now) end
    if self.orbit then self:ThinkOrbit(now) end
    self:ThinkFX(now)
    if self.camAnim then
        self:ThinkMove(now)
        self.camPos = self:CameraPos()
        return
    end
    local c, u = self.cam, self.cur
    local k = 1 - math.exp(-12 * dt)
    u.yaw = u.yaw + math.AngleDifference(c.yaw, u.yaw) * k
    u.pitch = u.pitch + (c.pitch - u.pitch) * k
    u.dist = u.dist + (c.dist - u.dist) * k
    u.fov = u.fov + (c.fov - u.fov) * k
    u.target = LerpVector(k, u.target, c.target)
    self.camPos = self:CameraPos()
end

-- Rayon de la caméra vers le point (lx, ly) du panneau.
function SCENE:RayAt(lx, ly)
    local w, h = self:GetSize()
    local pos, a = self:CameraPos()
    local th, tv = self:TanHalf()
    local dir = a:Forward() + a:Right() * ((2 * lx / max(w, 1) - 1) * th) + a:Up() * ((1 - 2 * ly / max(h, 1)) * tv)
    dir:Normalize()
    return pos, dir
end

-- Objet sous le point (lx, ly) du panneau : le plus proche dont la boîte croise le rayon.
function SCENE:PickAt(lx, ly)
    local pos, dir = self:RayAt(lx, ly)
    local best, bestD
    for _, o in ipairs(self.list) do
        if o.pickable and o.visible and IsValid(o.ent) then
            local _, _, mins, maxs = o:Bounds()
            local hit = util.IntersectRayWithOBB(pos, dir * 50000, o.pos, o.ang, mins, maxs)
            if hit then
                local d = hit:DistToSqr(pos)
                if not bestD or d < bestD then best, bestD = o, d end
            end
        end
    end
    return best
end

function SCENE:ThinkHover()
    local over = self:IsHovered() or (self.press ~= nil)
    local lx, ly = self:CursorPos()
    local w, h = self:GetSize()
    if over then
        local pos, dir = self:RayAt(lx, ly)
        self.mouseTarget = pos + dir * self.cur.dist
    else
        self.mouseTarget = self.camPos
    end
    local o = (over and not (self.press and self.press.moved)) and self:PickAt(lx, ly) or nil
    if over and self.press then o = self.hover end
    if o ~= self.hover then
        local prev = self.hover
        self.hover = o
        if prev and prev.OnHover then prev:OnHover(false) end
        if o and o.OnHover then o:OnHover(true) end
        if self.OnObjectHover then self:OnObjectHover(o, prev) end
        local clickable = o and (o.OnClick or self.OnObjectClick)
        self:SetCursor(clickable and "hand" or "arrow")
    end
    if lx < 0 or ly < 0 or lx > w or ly > h then self.mouseTarget = self.camPos end
end

function SCENE:Think()
    local now = RealTime()
    local dt = min(RealFrameTime(), 0.1)
    self:ThinkInput(dt, now)
    self:ThinkCamera(dt)
    if not self:IsVisible() then return end
    self:ThinkHover()
    for _, o in ipairs(self.list) do o:Think(dt, now, self) end
end

-- --- Dessin ---------------------------------------------------------------------------

-- Dégradé vertical opaque en bandes unies (comme UI.HGradient : pas de texture à l'alpha mal mélangé).
local vgradCache, vgradCount = {}, 0
local function vGradient(w, h, c1, c2)
    local key = h .. ":" .. c1.r .. "," .. c1.g .. "," .. c1.b .. ":" .. c2.r .. "," .. c2.g .. "," .. c2.b
    local segs = vgradCache[key]
    if not segs then
        segs = {}
        local last
        for py = 0, h - 1 do
            local t = h > 1 and py / (h - 1) or 0
            local r = math.Round(c1.r + (c2.r - c1.r) * t)
            local g = math.Round(c1.g + (c2.g - c1.g) * t)
            local b = math.Round(c1.b + (c2.b - c1.b) * t)
            local id = r * 65536 + g * 256 + b
            if id ~= last then segs[#segs + 1] = { y = py, r = r, g = g, b = b } last = id end
        end
        for i, s in ipairs(segs) do s.h = (segs[i + 1] and segs[i + 1].y or h) - s.y end
        vgradCount = vgradCount + 1
        if vgradCount > 200 then vgradCache, vgradCount = {}, 0 end
        vgradCache[key] = segs
    end
    for _, s in ipairs(segs) do
        surface.SetDrawColor(s.r, s.g, s.b, 255)
        surface.DrawRect(0, s.y, w, s.h)
    end
end


function SCENE:PaintGlow(w, h, base)
    local bg = self.bg
    local col = themed(bg.glow, nil)
    local P = Limule.Paint
    if not col or not P or self.noGlow then return end
    self.glowA = self.glowA or Color(0, 0, 0)
    self.glowB = self.glowB or Color(0, 0, 0)
    self.glowPair = self.glowPair or {}
    -- Paliers d'opacité : Paint garde un maillage par paire de couleurs.
    local a = math.min(255, math.Round(UI.PanelAlpha(self) * 8) * 32)
    UI.UnGM(self.glowA, UI.Mix(base, col, bg.glowStrength or 0.14))
    UI.UnGM(self.glowB, base)
    self.glowA.a, self.glowB.a = a, a
    self.glowPair[1], self.glowPair[2] = self.glowA, self.glowB
    local r = max(w, h) * (bg.glowSize or 0.55)
    P.startVGUI()
    local ok, err = pcall(P.circles.drawCircle, w / 2, h * (bg.glowY or 0.55), r, r, self.glowPair, 48)
    P.endVGUI()
    if not ok then
        self.noGlow = true
        log.warn("scene glow failed: %s", tostring(err))
    end
end

function SCENE:PaintBackground(w, h, sx, sy)
    local bg, C = self.bg, UI.Colors
    local kind = bg.kind
    if kind == "none" then return end
    if kind == "blur" then
        UI.DrawBlur(self, bg.blur)
        local t = bg.tint or UI.Alpha(C.Bg, 150)
        surface.SetDrawColor(t.r, t.g, t.b, t.a or 255)
        surface.DrawRect(0, 0, w, h)
        return
    end
    local base = themed(bg.color, C.Surface1)
    if kind == "gradient" then
        local g = bg.gradient
        local c1 = themed(g[1], C.Surface2)
        local c2 = themed(g[2], C.Bg)
        vGradient(w, h, c1, c2)
        base = c2
    else
        surface.SetDrawColor(base.r, base.g, base.b, 255)
        surface.DrawRect(0, 0, w, h)
    end
    if kind == "material" and bg.mat and not bg.mat:IsError() then
        local tw, th = bg.mat:Width(), bg.mat:Height()
        local u0, v0, u1, v1 = 0, 0, 1, 1
        if tw > 0 and th > 0 then
            local ra, rp = tw / th, w / max(h, 1)
            if ra > rp then
                local cut = (1 - rp / ra) / 2
                u0, u1 = cut, 1 - cut
            else
                local cut = (1 - ra / rp) / 2
                v0, v1 = cut, 1 - cut
            end
        end
        surface.SetMaterial(bg.mat)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectUV(0, 0, w, h, u0, v0, u1, v1)
        draw.NoTexture()
        return
    end
    self:PaintGlow(w, h, base)
end

-- Disque en dégradé au sol (ombre, sol) : un maillage, du centre opaque au bord transparent.
local floorMat = CreateMaterial("limule_scene_floor", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1,
})
local RADIAL_SEGS = 32
local radialPts = {}
for i = 0, RADIAL_SEGS do
    local a = rad(i * 360 / RADIAL_SEGS)
    radialPts[i] = { math.cos(a), math.sin(a) }
end

local function radial(center, rx, ry, col, alpha)
    if alpha <= 0 then return end
    render.SetMaterial(floorMat)
    mesh.Begin(MATERIAL_TRIANGLES, RADIAL_SEGS)
    local r, g, b = col.r, col.g, col.b
    local cx, cy, cz = center.x, center.y, center.z
    for i = 0, RADIAL_SEGS - 1 do
        local p0, p1 = radialPts[i], radialPts[i + 1]
        mesh.Position(Vector(cx, cy, cz)) mesh.Color(r, g, b, alpha) mesh.AdvanceVertex()
        mesh.Position(Vector(cx + p0[1] * rx, cy + p0[2] * ry, cz)) mesh.Color(r, g, b, 0) mesh.AdvanceVertex()
        mesh.Position(Vector(cx + p1[1] * rx, cy + p1[2] * ry, cz)) mesh.Color(r, g, b, 0) mesh.AdvanceVertex()
    end
    mesh.End()
end

local SHADOW = Color(0, 0, 0)

function SCENE:PaintFloor(blend)
    local f = self.floor
    if not f then return end
    local z = f.z
    if not z then
        for _, o in ipairs(self.list) do if o.visible then z = z and min(z, o.pos.z) or o.pos.z end end
        z = z or 0
    end
    render.OverrideDepthEnable(true, false)
    local col = themed(f.color, nil)
    if col then
        local c = self.home or Vector(0, 0, 0)
        local size = f.size or 120
        radial(Vector(c.x, c.y, z + 0.05), size, size, col, (col.a or 255) * blend)
    end
    local s = tonumber(f.shadow) or 0
    if s > 0 then
        for _, o in ipairs(self.list) do
            if o.visible and IsValid(o.ent) then
                local _, _, mins, maxs = o:Bounds()
                local rx = max(maxs.x - mins.x, maxs.y - mins.y) * 0.62
                radial(Vector(o.pos.x, o.pos.y, z + 0.1), rx, rx, SHADOW, 255 * s * o.fade * o.alpha * blend)
            end
        end
    end
    render.OverrideDepthEnable(false, false)
end

-- Les 6 faces du cube de lumière (+X, -X, +Y, -Y, +Z, -Z), comme render.SetModelLighting.
local AXES = { [0] = Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local cube = {}
for i = 0, 5 do cube[i] = { 0, 0, 0 } end

function SCENE:SetupLights(camAng)
    local amb = self.ambient
    local ar, ag, ab = amb.r / 255, amb.g / 255, amb.b / 255
    render.ResetModelLighting(ar, ag, ab)
    for i = 0, 5 do cube[i][1], cube[i][2], cube[i][3] = ar, ag, ab end
    for _, L in ipairs(self.lights) do
        local col = themed(L.color, nil) or Color(255, 255, 255)
        local dir
        if L.world then dir = Angle(-(L.pitch or 0), L.yaw or 0, 0):Forward()
        else dir = Angle(-camAng.p - (L.pitch or 0), camAng.y + 180 + (L.yaw or 0), 0):Forward() end
        local k = (L.intensity or 1) / 255
        for i = 0, 5 do
            local d = dir:Dot(AXES[i])
            if d > 0 then
                local q = cube[i]
                q[1], q[2], q[3] = q[1] + col.r * k * d, q[2] + col.g * k * d, q[3] + col.b * k * d
            end
        end
    end
    for i = 0, 5 do render.SetModelLighting(i, cube[i][1], cube[i][2], cube[i][3]) end
end

-- Partie visible du panneau à l'écran (les parents coupent : zone qui défile...), pour le scissor du rendu 3D.
local function visibleRect(pnl)
    local x0, y0 = pnl:LocalToScreen(0, 0)
    local x1, y1 = pnl:LocalToScreen(pnl:GetWide(), pnl:GetTall())
    local p = pnl:GetParent()
    while IsValid(p) do
        local px0, py0 = p:LocalToScreen(0, 0)
        local px1, py1 = p:LocalToScreen(p:GetWide(), p:GetTall())
        x0, y0, x1, y1 = max(x0, px0), max(y0, py0), min(x1, px1), min(y1, py1)
        p = p:GetParent()
    end
    return x0, y0, x1, y1
end

local OUTLINE_DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 0.71, 0.71 }, { -0.71, 0.71 }, { 0.71, -0.71 }, { -0.71, -0.71 } }

--[[ Contour de l'objet survolé, sans toucher au modèle : sa silhouette décalée de quelques px dans 8 directions
     marque un bit du stencil (bit 2), la silhouette à sa place l'efface, puis on peint ce qui reste. Le bit 1
     reste celui de UI.MaskBegin (coins arrondis). ]]--
function SCENE:PaintOutline(w, h, sx, sy, camPos, camAng, fov)
    local o = self.hover
    if not o or not self.outline or o.hoverK < 0.02 or not IsValid(o.ent) then return end
    if not (o.OnClick or self.OnObjectClick or self.outlineAlways) then return end
    local col = themed(self.outline, UI.Colors.Accent)
    local t = max(1, UI.S(self.outlineW or 2))
    render.SetStencilWriteMask(2)
    render.SetStencilTestMask(1)
    render.SetStencilReferenceValue(3)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.OverrideColorWriteEnable(true, false)
    render.OverrideDepthEnable(true, false)
    for _, d in ipairs(OUTLINE_DIRS) do
        cam.Start3D(camPos, camAng, fov, sx + math.Round(d[1] * t), sy + math.Round(d[2] * t), w, h, 2, 20000)
        cam.IgnoreZ(true)
        o:DrawShape()
        cam.IgnoreZ(false)
        cam.End3D()
    end
    render.SetStencilReferenceValue(1)
    cam.Start3D(camPos, camAng, fov, sx, sy, w, h, 2, 20000)
    cam.IgnoreZ(true)
    o:DrawShape()
    cam.IgnoreZ(false)
    cam.End3D()
    render.OverrideDepthEnable(false, false)
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilTestMask(3)
    render.SetStencilReferenceValue(3)
    render.SetStencilPassOperation(STENCIL_KEEP)
    surface.SetDrawColor(col.r, col.g, col.b, 255 * o.hoverK * UI.PanelAlpha(self))
    surface.DrawRect(0, 0, w, h)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
end

-- Mesure l'angle de vue réel (premier dessin, puis à chaque changement de taille ou de fov) : le survol et le
-- cadrage suivent ainsi exactement ce que GMod dessine.
function SCENE:Calibrate(w, h, camPos, camAng, fov)
    local c = self.calib
    if c and c.w == w and c.h == h and c.fov == fov then return end
    local f, r, u = camAng:Forward(), camAng:Right(), camAng:Up()
    local mid = (camPos + f * 100):ToScreen()
    local px = (camPos + f * 100 + r * 10):ToScreen()
    local py = (camPos + f * 100 + u * 10):ToScreen()
    local th0 = math.tan(rad(fov / 2))
    local tv0 = th0 * h / max(w, 1)
    local th, tv = th0, tv0
    local nx = (px.x - mid.x) / (w / 2)
    local ny = (mid.y - py.y) / (h / 2)
    if nx > 0 and ny > 0 then
        local mh, mv = 0.1 / nx, 0.1 / ny
        if mh > th0 * 0.4 and mh < th0 * 2.5 and mv > tv0 * 0.4 and mv < tv0 * 2.5 then th, tv = mh, mv end
    end
    local first = c == nil
    self.calib = { w = w, h = h, fov = fov, th = th, tv = tv }
    if first and self.focus and not self.userMoved and (abs(th - th0) > 0.01 or abs(tv - tv0) > 0.01) then
        self.refocus = true
    end
end

function SCENE:Paint3D(w, h, sx, sy, camPos, camAng, fov, blend)
    local x0, y0, x1, y1 = visibleRect(self)
    if x1 <= x0 or y1 <= y0 then return end
    render.SetScissorRect(x0, y0, x1, y1, true)
    cam.Start3D(camPos, camAng, fov, sx, sy, w, h, 2, 20000)
    self.in3D = true
    self:Calibrate(w, h, camPos, camAng, fov)
    render.SuppressEngineLighting(true)
    self:PaintFloor(blend)
    self:SetupLights(camAng)
    -- Opaques d'abord, puis les transparents (alpha < 1), pour qu'ils se mélangent à ce qui est derrière.
    for _, o in ipairs(self.list) do if o.alpha * o.fade >= 0.99 then o:Draw(blend) end end
    for _, o in ipairs(self.list) do if o.alpha * o.fade < 0.99 then o:Draw(blend) end end
    if self.PostDrawScene then self:PostDrawScene(camPos, camAng) end
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    render.SuppressEngineLighting(false)
    cam.End3D()
    self.in3D = false
    self:PaintOutline(w, h, sx, sy, camPos, camAng, fov)
    render.SetScissorRect(0, 0, 0, 0, false)
end

local function trace(err) return debug.traceback(tostring(err), 2) end

function SCENE:Paint(w, h)
    local sx, sy = self:LocalToScreen(0, 0)
    local camPos, camAng = self:CameraPos()
    local fov = self.cur.fov
    local blend = UI.PanelAlpha(self)
    render.ClearDepth()
    UI.MaskBegin(0, 0, w, h, self.radius or UI.R())
    self:PaintBackground(w, h, sx, sy)
    if not self.broken then
        local ok, err = xpcall(self.Paint3D, trace, self, w, h, sx, sy, camPos, camAng, fov, blend)
        if not ok then
            -- Un rendu cassé ne doit pas laisser la caméra 3D ouverte ni l'éclairage du monde coupé.
            self.broken = true
            if self.in3D then cam.End3D() self.in3D = false end
            render.SuppressEngineLighting(false)
            render.OverrideDepthEnable(false, false)
            render.OverrideColorWriteEnable(false, false)
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)
            render.SetScissorRect(0, 0, 0, 0, false)
            log.error("scene: 3D paint failed, drawing stopped for this panel: %s", tostring(err))
        end
    end
    UI.MaskEnd()
    if self.refocus then
        self.refocus = nil
        self:ApplyFocus(true)
    end
end

-- --- Sauvegarde ---------------------------------------------------------------------

function SCENE:SaveScene()
    local c = self.cam
    local t = { v = 1, cam = { target = vecT(c.target), yaw = c.yaw, pitch = c.pitch, dist = c.dist, fov = c.fov },
        floor = table.Copy(self.floor), ambient = colT(self.ambient), objects = {} }
    local bg = self.bg
    local b = { glow = bg.glow, glowStrength = bg.glowStrength, glowSize = bg.glowSize, glowY = bg.glowY }
    if bg.kind == "none" then b = "none"
    elseif bg.kind == "blur" then b.blur = bg.blur
    elseif bg.kind == "material" then b.material = bg.matPath
    elseif bg.kind == "gradient" then b.gradient = { bg.gradient[1], bg.gradient[2] } end
    if istable(b) and istable(bg.color) then b.color = colT(bg.color) elseif istable(b) then b.color = bg.color end
    t.bg = b
    t.lights = {}
    for i, L in ipairs(self.lights) do
        t.lights[i] = { yaw = L.yaw, pitch = L.pitch, intensity = L.intensity, world = L.world,
            color = istable(L.color) and colT(L.color) or L.color }
    end
    for _, o in ipairs(self.list) do t.objects[#t.objects + 1] = o:Save() end
    return t
end

local function colorsIn(t)
    if not istable(t) then return t end
    if t[1] and isnumber(t[1]) and #t >= 3 then return toColor(t) end
    return t
end

function SCENE:LoadScene(t)
    if not istable(t) then return self end
    self:ClearObjects()
    if t.cam then
        self:SetCamera({ target = toVec(t.cam.target), yaw = t.cam.yaw, pitch = t.cam.pitch, dist = t.cam.dist, fov = t.cam.fov }, true)
    end
    if t.bg then
        local b = t.bg
        if istable(b) then
            b = table.Copy(b)
            b.color = colorsIn(b.color)
            b.glow = colorsIn(b.glow)
            if b.gradient then b.gradient = { colorsIn(b.gradient[1]), colorsIn(b.gradient[2]) } end
        end
        self:SetBackground(b)
    end
    if t.floor then
        local f = table.Copy(t.floor)
        f.color = colorsIn(f.color)
        self:SetFloor(f)
    end
    if t.ambient then self:SetAmbient(t.ambient) end
    if t.lights then
        local list = {}
        for i, L in ipairs(t.lights) do
            list[i] = { yaw = L.yaw, pitch = L.pitch, intensity = L.intensity, world = L.world, color = colorsIn(L.color) }
        end
        self:SetLights(list)
    end
    for _, o in ipairs(t.objects or {}) do
        local opts = table.Copy(o)
        opts.color = colorsIn(o.color)
        self:AddModel(o.id, o.model, opts)
    end
    return self
end

vgui.Register("LimuleUIScene", SCENE, "Panel")

-- === Préréglages ==================================================================

-- Personnage (menu F4) : on le tourne à la souris et on zoome un peu, lueur d'accent derrière, ombre au sol.
Scene.RegisterPreset("portrait", function(s)
    s:SetControls({ rotate = true, zoom = true, pan = false })
    s:SetLimits({ pitch = { -15, 35 } })
    s:SetBackground({ glow = "accent" })
    s:SetFloor({ shadow = 0.55 })
    s:SetAutoRotate(0)
    s:ResetLights()
end)

-- Article de boutique : tourne tout seul, pas de zoom.
Scene.RegisterPreset("vitrine", function(s)
    s:SetControls({ rotate = true, zoom = false, pan = false })
    s:SetLimits({ pitch = { -10, 45 } })
    s:SetBackground({ gradient = { nil, nil }, glow = "accent", glowStrength = 0.1 })
    s:SetFloor({ shadow = 0.45 })
    s:SetAutoRotate(22)
    s:SetCamera({ pitch = 14 })
    s:ResetLights()
end)

-- Plusieurs objets qu'on regarde de loin (une équipe, un décor) : déplacement au bouton droit en plus.
Scene.RegisterPreset("decor", function(s)
    s:SetControls({ rotate = true, zoom = true, pan = true })
    s:SetLimits({ pitch = { -5, 75 }, pan = 400 })
    s:SetBackground({ gradient = { nil, nil } })
    s:SetFloor({ shadow = 0.5, color = "accent", size = 220 })
    s:SetAutoRotate(0)
    s:ResetLights()
end)

