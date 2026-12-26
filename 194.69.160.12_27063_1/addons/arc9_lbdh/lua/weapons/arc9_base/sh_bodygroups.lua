-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_base/sh_bodygroups.lua
local v0 = Vector(0, 0, 0)
local v1 = Vector(1, 1, 1)

local swepGetProcessedValue = SWEP.GetProcessedValue

-- LBDH (22/10) : pieces de rechargement du modele « mains » (lame-chargeur et ses
-- cartouches, cartouche de rechargement, balles du menu). Au repos elles sont garees
-- hors champ a 40-130 u de l'arme (K98_Stripper_Clip_1 a 41 u) ; sur le modele monde
-- (3e personne, MirrorVMWM) elles tombaient au sol autour du soldat : lames pleines a
-- ses pieds. Masquees en permanence sur le modele monde (le rechargement en 3e personne
-- ne les ramene pas a la main). Meme liste que lbdh_weapon_holster (armes rangees).
local PIECES_RECHARGEMENT = {
    "stripper", "reload_round", "round_blank", "menu_?rounds", "menu_bullets",
    "^clip_gl$", "^gl_round$", "^clip_%d+_rounds$",
}

local function PiecesRechargement(mdl)
    -- Une liste vide n'est jamais definitive : a la creation du WM, le modele a deja ses
    -- os mais pas encore leurs noms, et la liste vide calculee a ce moment restait pour
    -- toujours (constate en solo le 22/10 : 0 os trouve au lieu de 10). On la refait
    -- chaque seconde tant qu'elle est vide ; une liste trouvee est gardee.
    local liste = mdl.LBDH_PiecesRech
    if liste and (#liste > 0 or CurTime() < (mdl.LBDH_PiecesRechT or 0)) then return liste end

    local n = mdl:GetBoneCount() or 0
    if n <= 0 then return nil end

    local cachees = {}
    liste = {}
    for i = 0, n - 1 do
        local nom = string.lower(mdl:GetBoneName(i) or "")
        local parent = mdl:GetBoneParent(i)
        local piece = parent and parent >= 0 and cachees[parent]

        if !piece then
            for _, motif in ipairs(PIECES_RECHARGEMENT) do
                if string.find(nom, motif) then piece = true break end
            end
        end

        if piece then
            cachees[i] = true
            liste[#liste + 1] = i
        end
    end

    -- liste retenue par modele (le WM est recree quand le modele change)
    mdl.LBDH_PiecesRech = liste
    mdl.LBDH_PiecesRechT = CurTime() + 1
    return liste
end

-- partage avec cl_drawmodel.lua (masquage juste avant le dessin, apres le TPIK)
function SWEP:LBDH_PiecesRechargement(mdl)
    return PiecesRechargement(mdl)
end

local function CacherPiecesRechargement(mdl)
    for _, i in ipairs(PiecesRechargement(mdl) or {}) do
        mdl:ManipulateBoneScale(i, v0)
    end
end

function SWEP:DoBodygroups(wm, cm)
    wm = wm or cm
    local owner = self:GetOwner()
    local validowner = IsValid(owner)
    local isnpc = (validowner and owner:IsNPC()) or self:ShouldLOD() > 0

    if !wm and !validowner then return end

    local mdl = wm and self:GetWM() or self:GetVM()
    if cm then mdl = self.CModel[1] end

    if !IsValid(mdl) then return end

    mdl:SetSkin(self.DefaultSkin)
    mdl:SetBodyGroups(self.DefaultBodygroups or "")

    for _, ele in ipairs(self:GetAttachmentElements()) do
        for _, j in pairs(ele.Bodygroups or {}) do
            if !istable(j) then continue end

            local id = j[1]
            if !isnumber(id) then continue end

            mdl:SetBodygroup(id, j[2] or 0)
        end

        if ele.Skin then mdl:SetSkin(ele.Skin)  end
    end

    if !isnpc then
        for i = 0, mdl:GetBoneCount() do
            mdl:ManipulateBoneScale(i, v1)
        end
        
        local swepDt = self.dt
        local amt = swepDt.Reloading and swepDt.LoadedRounds or self:Clip1()
        local bbg = self.BulletBodygroups

        if bbg then
            for c, bgs in ipairs(bbg) do
                if amt < c and istable(bgs) then
                    mdl:SetBodygroup(bgs[1], bgs[2])
                    break
                end
            end
        end

        local stbg = self.SoundTableBodygroups
        if stbg then
            for i, k in pairs(stbg) do
                mdl:SetBodygroup(i, k)
            end
        end

        if CLIENT then
            local poseParams = self.SoundTablePoseParams
            for i = 0, mdl:GetNumPoseParameters() - 1 do
                mdl:SetPoseParameter(i, 0)
                local name = mdl:GetPoseParameterName(i)

                if poseParams and poseParams[name] then
                    mdl:SetPoseParameter(i, poseParams[name])
                end
            end
        end

        local hidebones = self:GetHiddenBones(wm)

        for bone, enabled in pairs(hidebones or {}) do
            if !enabled then continue end

            local boneid = isnumber(bone) and bone or mdl:LookupBone(bone)
            if boneid then mdl:ManipulateBoneScale(boneid, v0) end
        end


        local bulletbones = swepGetProcessedValue(self, "BulletBones", true)

        if bulletbones then
            local loaded = swepGetProcessedValue(self, "BottomlessClip", true) and self:Ammo1() or swepDt.LoadedRounds - (self.BulletBonesSub1 and 1 or 0)

            for i, bone in ipairs(bulletbones) do
                local bones = istable(bone) and bone or {bone}
                if i > loaded then
                    for _, bone2 in ipairs(bones) do
                        local boneid = isnumber(bone2) and bone2 or mdl:LookupBone(bone2)
                        if boneid then
                            mdl:ManipulateBoneScale(boneid, v0)
                        end
                    end
                end
            end
        end


        local stripperbones = swepGetProcessedValue(self, "StripperClipBones", true)

        if stripperbones then
            local loadingIntoClip = self:GetLoadingIntoClip()
            for i, bone in ipairs(stripperbones) do
                local bones = istable(bone) and bone or {bone}
                if i > loadingIntoClip then
                    for _, bone2 in ipairs(bones) do
                        local boneid = isnumber(bone2) and bone2 or mdl:LookupBone(bone2)
                        if boneid then
                            mdl:ManipulateBoneScale(boneid, v0)
                        end
                    end
                end
            end
        end

        -- pas sur le modele du menu de personnalisation (cm) : ses balles de menu y sont voulues.
        -- Masquees AUSSI pendant le rechargement (22/10, 2e retour) : en 3e personne le modele
        -- monde ne ramene pas la lame a la main, elle restait au sol le temps du rechargement.
        if wm and !cm then CacherPiecesRechargement(mdl) end
    else
        local hidebones = self:GetHiddenBones(wm)

        for bone, enabled in pairs(hidebones or {}) do
            if !enabled then continue end

            local boneid = isnumber(bone) and bone or mdl:LookupBone(bone)
            if boneid then mdl:ManipulateBoneScale(boneid, v0) end
        end

        if wm and !cm then CacherPiecesRechargement(mdl) end
    end

    mdl.CustomCamoTexture = swepGetProcessedValue(self, "CustomCamoTexture", true)
    mdl.CustomCamoScale = swepGetProcessedValue(self, "CustomCamoScale", true)
    mdl.CustomBlendFactor = swepGetProcessedValue(self, "CustomBlendFactor", true)

    self:RunHook("Hook_ModifyBodygroups", {model = mdl, elements = self:GetElements()})

    if CLIENT and not isnpc then
        for pp, ppv in pairs(self:GetReloadPoseParameterTable(wm)) do
            if !pp then continue end
            mdl:SetPoseParameter(pp, ppv)
        end
    end
end

function SWEP:GetReloadPoseParameterTable(wm)
    local pptables = swepGetProcessedValue(self, "ReloadPoseParameterTables", true)
    local index = self:GetPoseParameterIndex()
    local pps = {}

    if index ~= 0 then
        for pp, ppv in pairs(pptables and pptables[index] or {}) do
            pps[pp] = ppv
        end
    end

    return pps
end

function SWEP:GetHiddenBones(wm)
    local hidefp = swepGetProcessedValue(self, "ReloadHideBonesFirstPerson", true)
    local hide = self.CustomizeDelta > 0 or wm or hidefp
    local hidebones = swepGetProcessedValue(self, "HideBones", true)
    local reloadhidebones = swepGetProcessedValue(self, "ReloadHideBoneTables", true)
    local bones = {}

    if self:GetReloading() then
        hide = false
    end

    local index = self:GetHideBoneIndex()
    if index ~= 0 and ((hidefp and not wm) or (reloadhidebones and self:ShouldTPIK() and wm)) then
        for _, bone in ipairs(reloadhidebones[index] or {}) do
            bones[bone] = true
        end
    elseif hidebones and hide then
        for _, bone in ipairs(hidebones) do
            bones[bone] = true
        end
    end

    return self:RunHook("Hook_HideBones", bones) or bones
end

-- function SWEP:GetElements()
--     return {}
-- end
