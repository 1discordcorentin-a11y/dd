-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_scene_arc9.lua
--[[ Scène 3D : support des armes ARC9 (base arc9_weapon_base). Module de cl_scene.lua, actif seulement si ARC9 est
     installé (sinon il ne reconnaît aucune arme et ne coûte rien).

     Ce qu'il fait pour SetWeapon / CopyFrom :
       - le vrai modèle en main : ARC9 (MirrorVMWM) dessine son modèle de vue sur la main droite avec WorldModelOffset,
         son WorldModel n'est qu'un modèle simplifié ;
       - la posture en sécurité (opts.safe) : HoldTypeHolstered, sinon HoldTypeSprint (« passive ») ;
       - le TPIK : les mains et les bras du perso se posent sur l'arme (opts.tpik = false pour ne pas le faire) ;
       - la prise en main (opts.intro) : l'animation « ready » d'ARC9, celle de la première sortie de l'arme.
     Lu dans arc9_weapon_base (cl_model.lua, cl_tpik.lua, sh_util.lua). Les accessoires d'ARC9 (viseurs,
     silencieux...) ne sont pas dessinés : seulement le modèle de base. ]]--

local UI = Limule.UI
local Scene = UI.Scene
if not Scene or not Scene.RegisterWeaponBase then return end
local log = Limule.Log("limule")
local clamp = math.Clamp

-- === Arme -> modèle, posture, placement ====================================================

-- Séquence « idle » d'une arme ARC9 (son tableau Animations peut la renommer).
local function arc9Idle(t)
    local ae = istable(t.Animations) and t.Animations.idle
    local src = istable(ae) and ae.Source
    if istable(src) then src = src[1] end
    return (isstring(src) or isnumber(src)) and src or "idle"
end

local function arc9Info(t, safe)
    -- Coupé dans la config de LimuleLib (Scène 3D > Armes ARC9) : modèle simplifié, comme une SWEP ordinaire.
    if Limule.LibConfig and Limule.LibConfig.SceneARC9 == false then return end
    -- Entité arme (userdata) ou table SWEP (weapons.Get).
    if t == nil or (not istable(t) and not IsValid(t)) or not t.ARC9 then return end
    local info = {}
    if t.MirrorVMWM then
        local o = t.WorldModelOffset or {}
        info.model = t.WorldModelMirror or t.ViewModel
        info.place = { bone = "ValveBiped.Bip01_R_Hand", pos = o.Pos or Vector(0, 0, 0), ang = o.Ang or Angle(-5, 0, 180),
            scale = o.Scale, axes = "arc9", sequence = arc9Idle(t) }
        -- TPIK (comme cl_tpik.lua d'ARC9) : l'arme est posée avec son décalage TPIK, puis les mains du perso
        -- vont sur celles du modèle de l'arme et les bras suivent.
        if not t.NoTPIK then
            info.place.rig = { pos = o.TPIKPos or o.Pos or Vector(0, 0, 0), ang = o.TPIKAng or o.Ang or Angle(-5, 0, 180),
                spine4 = t.TPIKParentToSpine4 and true or nil, active = (not t.NoTPIKVMPos) and t.ActivePos or nil,
                holster = o.TPIKHolsterOffset, noLeft = (t.TPIKnolefthand or t.NotAWeapon) and true or nil,
                forceLeft = t.TPIKforcelefthand and true or nil,
                solve = isfunction(t.Solve2PartIK) and t.Solve2PartIK or nil }
        end
    end
    if safe then info.hold = t.HoldTypeHolstered or t.HoldTypeSprint or "passive" end
    return info
end

-- Comme ARC9 : décalage le long des axes de l'os (y = droite), puis rotations r, p, y autour de ces axes.
local function arc9Offset(p, a, o, r)
    local f, rt, up = a:Forward(), a:Right(), a:Up()
    p = p + f * o.x + rt * o.y + up * o.z
    a = Angle(a.p, a.y, a.r)
    a:RotateAroundAxis(f, r.r)
    a:RotateAroundAxis(rt, r.p)
    a:RotateAroundAxis(up, r.y)
    return p, a
end

-- === TPIK ===================================================================================
--[[ Repris de cl_tpik.lua d'ARC9 : l'arme est posée sur la main droite (ou le haut du torse) avec son décalage
     TPIK, son modèle joue son animation, puis les mains et les doigts du perso prennent la place de ceux du
     modèle de l'arme et les deux bras sont résolus (IK à deux segments). Sans main gauche pour les holdtypes
     à une main (pistol, normal, slam, magic), comme ARC9. ]]--
local BIP = "ValveBiped.Bip01_"
local FINGERS = { "Finger4", "Finger41", "Finger42", "Finger3", "Finger31", "Finger32", "Finger2", "Finger21",
    "Finger22", "Finger1", "Finger11", "Finger12", "Finger0", "Finger01", "Finger02" }
local TPIK_BOTH, TPIK_RIGHT = {}, { BIP .. "R_Wrist", BIP .. "R_Ulna", BIP .. "R_Hand" }
for _, side in ipairs({ "L_", "R_" }) do
    TPIK_BOTH[#TPIK_BOTH + 1] = BIP .. side .. "Hand"
    for _, f in ipairs(FINGERS) do TPIK_BOTH[#TPIK_BOTH + 1] = BIP .. side .. f end
end
for _, f in ipairs(FINGERS) do TPIK_RIGHT[#TPIK_RIGHT + 1] = BIP .. "R_" .. f end
local ONE_HAND = { slam = true, magic = true, pistol = true, normal = true }

-- Décalages d'ARC9 selon la posture (jeu d'animations par défaut).
Scene.TPIKOffsets = { passive = Vector(-8, -1, -3), normal = Vector(-8, -1, 0), crouch = Vector(-3, 0, 2) }

-- SWEP:Solve2PartIK d'ARC9 (sh_util.lua), pour quand l'arme ne la donne pas : coude, poignet, angles des deux os.
local function solve2PartIK(_, start_p, end_p, length0, length1, sign, angs)
    local length2 = (start_p - end_p):Length()
    local cos0 = clamp((length2 * length2 + length0 * length0 - length1 * length1) / (2 * length2 * length0), -1, 1)
    local angle0 = -math.deg(math.acos(cos0))
    local cos1 = clamp((length1 * length1 + length0 * length0 - length2 * length2) / (2 * length1 * length0), -1, 1)
    local angle1 = -math.deg(math.acos(cos1))
    local diff = end_p - start_p
    diff:Normalize()
    local angle2 = math.deg(math.atan2(-math.sqrt(diff.x * diff.x + diff.y * diff.y), diff.z)) - 90
    local angle3 = math.NormalizeAngle(-math.deg(math.atan2(diff.x, diff.y)) - 90)
    local axis = Vector(diff.x, diff.y, diff.z)
    local diffa2 = 90 + (sign > 0 and -30 or 30)
    local torsoright = angs.y + 120 * sign
    local j0 = Angle(angle0 + angle2, angle3, 0)
    j0:RotateAroundAxis(j0:Forward(), diffa2)
    j0:RotateAroundAxis(axis, angle3 - torsoright)
    local j1 = Angle(angle0 + angle2 + 180 + angle1, angle3, 0)
    j1:RotateAroundAxis(j1:Forward(), diffa2)
    j1:RotateAroundAxis(axis, angle3 - torsoright)
    local elbow = start_p + j0:Forward() * length0
    return elbow, elbow + j1:Forward() * length1, j0, j1
end

-- Os enfants (tous niveaux) d'un os, sans la branche de stop. Gardé par modèle.
local childCache = {}
local function descendants(ent, bone, stop)
    local key = (ent:GetModel() or "") .. ":" .. bone .. ":" .. tostring(stop)
    local list = childCache[key]
    if list then return list end
    list = {}
    local function walk(b, depth)
        if depth > 32 then return end
        for _, c in ipairs(ent:GetChildBones(b) or {}) do
            if c ~= stop then
                list[#list + 1] = c
                walk(c, depth + 1)
            end
        end
    end
    walk(bone, 0)
    childCache[key] = list
    return list
end

-- Comme bone_apply_matrix d'ARC9 : l'os prend la matrice, ses enfants suivent le même déplacement.
local function moveBone(ent, bone, nm, stop)
    local old = ent:GetBoneMatrix(bone)
    local inv = old and old:GetInverse()
    if not inv then return end
    local t = nm * inv
    for _, c in ipairs(descendants(ent, bone, stop)) do
        local m = ent:GetBoneMatrix(c)
        if m then pcall(ent.SetBoneMatrix, ent, c, t * m) end
    end
    pcall(ent.SetBoneMatrix, ent, bone, nm)
end

--[[ Avant le dessin (dans Think) : pose l'arme ARC9 et relève les os de ses mains. Deux cas :
     - os recopiés d'un joueur qui a déjà son TPIK : ses mains tiennent l'arme, on pose l'arme sous la main droite ;
     - sinon (pantin, ou toi en première personne) : l'arme va à son décalage TPIK et BonesCb y amène les mains. ]]--
local function prepare(self, w)
    local ent, we, tp = self.ent, w.ent, w.rig
    local wep = IsValid(w.mirror) and w.mirror or nil
    -- Animation de l'arme : celle de l'arme recopiée (tir, rechargement), sinon son idle.
    if wep and wep.GetSequenceIndex then
        local ok, seq = pcall(wep.GetSequenceIndex, wep)
        if ok and isnumber(seq) and seq >= 0 then
            if we:GetSequence() ~= seq then we:SetSequence(seq) end
            local okc, cyc = pcall(wep.GetSequenceCycle, wep)
            if okc and isnumber(cyc) then we:SetCycle(cyc) end
        end
    end
    self:SetupBonesRaw()
    if self:UseCopiedBones() then
        local ok, should = false, false
        if wep and wep.ShouldTPIK then ok, should = pcall(wep.ShouldTPIK, wep) end
        if not ok or not should then return end
        local hid, gid = self:BoneId(BIP .. "R_Hand"), we:LookupBone(BIP .. "R_Hand")
        local hm = hid and ent:GetBoneMatrix(hid)
        if not hm or not gid then return end
        we:SetPos(Vector(0, 0, 0))
        we:SetAngles(Angle(0, 0, 0))
        we:InvalidateBoneCache()
        we:SetupBones()
        local gm = we:GetBoneMatrix(gid)
        if not gm then return end
        local lp, la = WorldToLocal(Vector(0, 0, 0), Angle(0, 0, 0), gm:GetTranslation(), gm:GetAngles())
        w.fixedPos, w.fixedAng = LocalToWorld(lp, la, hm:GetTranslation(), hm:GetAngles())
        we:SetPos(w.fixedPos)
        we:SetAngles(w.fixedAng)
        we:InvalidateBoneCache()
        return
    end
    local base = self:BoneId(BIP .. (tp.spine4 and "Spine4" or "R_Hand"))
    local bm = base and ent:GetBoneMatrix(base)
    if not bm then return end
    local hold = self:CurrentHold() or "ar2"
    local off = Scene.TPIKOffsets
    local pos, ang = Vector(tp.pos.x, tp.pos.y, tp.pos.z), Angle(tp.ang.p, tp.ang.y, tp.ang.r)
    if hold == "passive" or hold == "normal" then
        pos = pos + off[hold]
        if isvector(tp.holster) then pos = pos + tp.holster end
    end
    local act = self.anim and self.anim.action
    if (act == "crouch" or act == "crouchwalk") and not self.copy then
        local k = (hold == "revolver" and -2) or ((hold == "ar2" or hold == "smg") and -1) or 1
        pos = pos + off.crouch * k
    elseif self.copy and IsValid(self.copy.src) and self.copy.src.Crouching and self.copy.src:Crouching() then
        local k = (hold == "revolver" and -2) or ((hold == "ar2" or hold == "smg") and -1) or 1
        pos = pos + off.crouch * k
    end
    if isvector(tp.active) then pos = pos - Vector(-tp.active.y, tp.active.x, tp.active.z) end
    pos = pos * (w.scale or 1)
    local gp, ga = arc9Offset(bm:GetTranslation(), bm:GetAngles(), pos, ang)
    w.fixedPos, w.fixedAng = gp, ga
    we:SetPos(gp)
    we:SetAngles(ga)
    we:InvalidateBoneCache()
    we:SetupBones()
    local noLeft = not tp.forceLeft and (tp.noLeft or ONE_HAND[hold])
    if noLeft and wep and wep.GetReloading then
        local ok, r = pcall(wep.GetReloading, wep)
        if ok and r then noLeft = false end
    end
    local mats = {}
    for _, name in ipairs(noLeft and TPIK_RIGHT or TPIK_BOTH) do
        local gid, did = we:LookupBone(name), self:BoneId(name)
        local m = gid and did and we:GetBoneMatrix(gid)
        if m then mats[#mats + 1] = { did, m:GetTranslation(), m:GetAngles() } end
    end
    if #mats == 0 then return end
    -- Les bras se plient selon la direction du regard (le corps pour passive / normal), comme ARC9.
    local yaw = self.ang.y
    local src = self.copy and self.copy.src
    if IsValid(src) and src.EyeAngles and hold ~= "passive" and hold ~= "normal" then
        local _, sa = Scene.SourceFrame(src)
        yaw = yaw + math.NormalizeAngle(src:EyeAngles().y - sa.y)
    end
    self.rig = { def = Scene.WeaponBases.arc9, mats = mats, noLeft = noLeft and true or nil, yaw = yaw, solve = tp.solve }
    ent:InvalidateBoneCache()
end

-- Dans BuildBonePositions : mains et doigts sur ceux de l'arme, puis les bras.
local solveArm
local function bones(self, ent, r)
    local spine = self:BoneId(BIP .. "Spine4")
    local sm = spine and ent:GetBoneMatrix(spine)
    if not sm then return end
    local c = sm:GetTranslation()
    local lim = 38 * self.scale
    for _, b in ipairs(r.mats) do
        local m = ent:GetBoneMatrix(b[1])
        if m then
            local p = b[2]
            m:SetTranslation(Vector(clamp(p.x, c.x - lim, c.x + lim), clamp(p.y, c.y - lim, c.y + lim), clamp(p.z, c.z - lim, c.z + lim)))
            m:SetAngles(b[3])
            pcall(ent.SetBoneMatrix, ent, b[1], m)
        end
    end
    local fore = self:BoneId(BIP .. "L_Forearm")
    if self.tpikLenModel ~= self.model then
        local l = fore and ent.BoneLength and ent:BoneLength(fore)
        self.tpikLen, self.tpikLenModel = (l and l > 0) and l or 12, self.model
    end
    local len = self.tpikLen * self.scale
    solveArm(self, ent, r, "R_", -1.3, len)
    if not r.noLeft then solveArm(self, ent, r, "L_", 1, len) end
end

function solveArm(self, ent, r, side, sign, len)
    local ui, fi, hi = self:BoneId(BIP .. side .. "UpperArm"), self:BoneId(BIP .. side .. "Forearm"), self:BoneId(BIP .. side .. "Hand")
    if not ui or not fi or not hi then return end
    local um, fm, hm = ent:GetBoneMatrix(ui), ent:GetBoneMatrix(fi), ent:GetBoneMatrix(hi)
    if not um or not fm or not hm then return end
    local ok, elbow, wrist, ua, fa = pcall(r.solve or solve2PartIK, nil, um:GetTranslation(), hm:GetTranslation(),
        len, len, sign, Angle(0, r.yaw or 0, 0))
    if not ok or not isvector(elbow) or not isvector(wrist) then
        if not ok then log.debug("scene: TPIK solve failed: %s", tostring(elbow)) end
        return
    end
    um:SetAngles(ua)
    fm:SetTranslation(elbow)
    fm:SetAngles(fa)
    hm:SetTranslation(wrist)
    moveBone(ent, ui, um, fi)
    moveBone(ent, fi, fm, hi)
    moveBone(ent, hi, hm)
end

Scene.ARC9Info = arc9Info

-- ARC9 multiplie le décalage par la taille du modèle (WorldModelOffset.Scale).
Scene.PlaceAxes.arc9 = function(c, p, a)
    return arc9Offset(p, a, c.offPos * (c.scale or 1), c.offAng)
end

--[[ Prise en main (SetWeapon avec opts.intro) : comme le premier déploiement d'ARC9 (sh_deploy.lua), l'animation
     « ready » si l'arme en a une, sinon « draw », à la vitesse DeployTime × Mult, avec ses sons (EventTable). Jouée
     sur le modèle de vue que la scène met en main : le TPIK y pose les mains du perso. ]]--
local function arc9Intro(t, kind)
    if not t.ARC9 or not t.MirrorVMWM or not istable(t.Animations) then return end
    local a
    if kind == "holster" then a = t.Animations.holster else a = t.Animations.ready or t.Animations.draw end
    if not istable(a) then return end
    local src = a.Source
    if istable(src) then src = src[1] end
    if not isstring(src) and not isnumber(src) then return end
    local events = a.EventTable or a.SoundTable
    local list
    if istable(events) then
        list = {}
        for _, e in pairs(events) do
            if istable(e) and tonumber(e.t) and e.s then list[#list + 1] = e end
        end
        table.sort(list, function(x, y) return tonumber(x.t) < tonumber(y.t) end)
    end
    return { seq = src, time = tonumber(a.Time), mult = (tonumber(t.DeployTime) or 1) * (tonumber(a.Mult) or 1),
        hold = isstring(t.HoldType) and t.HoldType ~= "" and t.HoldType or "ar2", events = list }
end

Scene.RegisterWeaponBase("arc9", { Info = arc9Info, Prepare = prepare, Bones = bones, Intro = arc9Intro })

