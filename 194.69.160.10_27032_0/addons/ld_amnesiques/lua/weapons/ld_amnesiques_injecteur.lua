-- oink.industries
-- lua source: addons/ld_amnesiques/lua/weapons/ld_amnesiques_injecteur.lua
if SERVER then AddCSLuaFile() end
SWEP.Base = "ld_amnesiques_base"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "LockDown — Protocoles amnésiques"
SWEP.PrintName = "Injecteur amnésique"
SWEP.Author = "LockDown · seringue de Bounis"
SWEP.ViewModel = "models/weapons/c_medkit.mdl"
SWEP.WorldModel = "models/e7/gmod/renderhub/items/syringe/syringe_blood.mdl"
SWEP.HoldType = "slam"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false

if CLIENT then
    -- Progression normalisée du piston pendant l’administration.
    function SWEP:InjectProgress()
        local remaining = self:GetInjectEnd() - CurTime()
        if remaining <= 0 then return 0 end
        return 1 - math.Clamp(remaining / LDAmnesiques.InjectTime, 0, 1)
    end
    local liquidMats = {}

    local function liquidMaterial(sub, id)
        local key = "ld_amnesiques_liquid_" .. id
        if liquidMats[key] then return key end

        local c = sub.color

        -- White base, not the original texture: $color2 multiplies the base
        -- texture, and the model's is a saturated red blood. Starting from
        -- white, the catalogue colour comes out exactly as defined.
        CreateMaterial(key, "VertexLitGeneric", {
            ["$basetexture"] = "models/debug/debugwhite",
            ["$bumpmap"]     = "models/e7/renderhub/items/syringe/syringe_liquid_n",
            ["$halflambert"] = "1",
            ["$phong"]       = "1",
            ["$color2"]      = string.format("[%.3f %.3f %.3f]",
                                             c.r / 255, c.g / 255, c.b / 255),
        })
        liquidMats[key] = true
        return key
    end

    --- Index of the liquid sub-material, looked up by its name: the material
    -- order is not guaranteed, no index is hard-coded.
    --
    -- Only a conclusive result is cached: on the first frame, the model has
    -- just been created and its material list may still be empty.
    local function liquidSlot(ent)
        if ent.medLiquidSlot ~= nil then return ent.medLiquidSlot end

        local mats = ent:GetMaterials()
        if not mats or #mats == 0 then return -1 end

        for i, mat in ipairs(mats) do
            if string.find(string.lower(mat), "liquid", 1, true) then
                ent.medLiquidSlot = i - 1   -- GetMaterials 1-based, SetSubMaterial 0-based
                return ent.medLiquidSlot
            end
        end

        -- Known list with no liquid: the cache is reliable.
        ent.medLiquidSlot = -1
        return -1
    end

    function SWEP:TintLiquid(ent)
        local sub = LDAmnesiques.Protocols[self:GetProtocol()]
        if not IsValid(ent) then return end

        local slot = liquidSlot(ent)
        if slot < 0 then return end

        -- We only reapply the material if the substance changed: no need to
        -- redo the call every frame.
        if ent.medTintedWith == self:GetProtocol() then return end
        if not sub then
            ent:SetSubMaterial(slot, nil)
            ent.medTintedWith = self:GetProtocol()
            return
        end

        ent:SetSubMaterial(slot, "!" .. liquidMaterial(sub, self:GetProtocol()))
        ent.medTintedWith = self:GetProtocol()
    end

    ---------------------------------------------------------------------
    -- Plunger animation
    ---------------------------------------------------------------------

    function SWEP:AnimatePlunger(ent)
        if not IsValid(ent) then return end

        local p = self:InjectProgress()
        -- Non-linear travel: sharp start, slowing end.
        local eased = 1 - math.pow(1 - p, 3)

        -- The plunger goes down: pure translation.
        local bone = ent:LookupBone("syringe_plunger")
        if bone then
            ent:ManipulateBonePosition(bone, Vector(
                0,
                0,
                -1.35) * eased)
        end

        -- The liquid goes down on its own axis (Y), which is not the plunger's
        -- (Z) — see the bone listing above.
        local liquid = ent:LookupBone("syringe_liquid")
        if liquid then
            ent:ManipulateBonePosition(liquid, Vector(
                -1.35,
                0,
                0) * eased)
        end
    end

    ---------------------------------------------------------------------
    -- Drawing the syringe, anchored to the hand
    ---------------------------------------------------------------------

    local HAND_BONES = {
        "ValveBiped.Bip01_R_Hand",
        "ValveBiped.Bip01_R_Forearm",   -- fallback if the hand is missing
    }

    local function handBone(ent)
        for _, name in ipairs(HAND_BONES) do
            local b = ent:LookupBone(name)
            if b then return b end
        end
        return nil
    end

    --- Reused clientside model: creating one per frame would be ruinous.
    function SWEP:SyringeModel()
        if not IsValid(self.medModel) then
            self.medModel = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
            if IsValid(self.medModel) then
                self.medModel:SetNoDraw(true)   -- drawn by hand only
            end
        end
        return self.medModel
    end

    --- Draws the syringe anchored to `carrier`'s hand.
    function SWEP:DrawSyringeOn(carrier, pos, ang, scale)
        if not IsValid(carrier) then return end

        local bone = handBone(carrier)
        if not bone then return end

        local m = carrier:GetBoneMatrix(bone)
        if not m then return end

        local mdl = self:SyringeModel()
        if not IsValid(mdl) then return end

        local bp, ba = m:GetTranslation(), m:GetAngles()

        bp = bp + ba:Forward() * pos.x + ba:Right() * pos.y + ba:Up() * pos.z
        ba:RotateAroundAxis(ba:Up(),      ang.y)
        ba:RotateAroundAxis(ba:Right(),   ang.p)
        ba:RotateAroundAxis(ba:Forward(), ang.r)

        mdl:SetPos(bp)
        mdl:SetAngles(ba)

        -- The bone manipulations must be set before SetupBones, which freezes
        -- the pose for the current frame; otherwise the animation lags one
        -- frame behind.
        self:AnimatePlunger(mdl)
        self:TintLiquid(mdl)

        mdl:SetupBones()

        if scale and math.abs(scale - 1) > 0.001 then
            local mat = Matrix()
            mat:Scale(Vector(scale, scale, scale))
            mdl:EnableMatrix("RenderMultiply", mat)
        else
            mdl:DisableMatrix("RenderMultiply")
        end

        mdl:DrawModel()
    end

    -- Hide borrowed viewmodel and hands completely so only the syringe is visible.
    function SWEP:PreDrawViewModel(vm)
        render.SetBlend(0)
    end

    function SWEP:PostDrawViewModel(vm)
        render.SetBlend(1)
        self:DrawSyringeOn(vm,
            Vector(1.6, 0.4, -0.6),
            Angle(-95, 0, 95),
            1)
    end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()

        -- Weapon on the ground: normal rendering, at its own position.
        if not IsValid(owner) then
            self:AnimatePlunger(self)
            self:TintLiquid(self)
            self:DrawModel()
            return
        end

        -- Carried: we do NOT draw the weapon's model (it would sit at the
        -- player's origin — the syringe "on the ground") but a copy pinned to
        -- the hand.
        self:DrawSyringeOn(owner,
            Vector(2.4, 1.1, -0.3),
            Angle(-100, 0, 90),
            1)
    end


    function SWEP:OnRemove()
        if IsValid(self.medModel) then self.medModel:Remove() end
    end
end

