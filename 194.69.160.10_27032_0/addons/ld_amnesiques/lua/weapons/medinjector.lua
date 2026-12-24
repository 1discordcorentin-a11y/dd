-- oink.industries
-- lua source: addons/ld_amnesiques/lua/weapons/medinjector.lua
--[[---------------------------------------------------------------------------
    medinjector — Medical syringe

    Reload: opens the substance selection menu.
    Left click: injects the aimed target (short range).
    Right click: injects yourself.

    MODEL PLACEMENT
    The Workshop prop exposes neither animation nor attachment: it can
    therefore serve neither as a viewmodel (it would stay frozen) nor as a
    worldmodel (it would sit at the player's origin, hence the syringe "stuck
    to the ground"). So we borrow an animated hands viewmodel from the base
    game, make it invisible, and draw the syringe over it, anchored to the
    right hand bone.

    The offsets are driven by ConVars so they can be tuned by eye in game;
    `medinjector_dump` spits back the found values, ready to paste here.
-----------------------------------------------------------------------------]]

AddCSLuaFile()

SWEP.PrintName = "Medical Syringe"
SWEP.Author    = "Bounis"
SWEP.Purpose   = "Inject a substance into yourself or a nearby target."
SWEP.Category  = "Bounis"

SWEP.Spawnable     = true
SWEP.AdminOnly     = false
SWEP.Slot          = 1
SWEP.SlotPos       = 3
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = true

-- Borrowed viewmodel: animated hands. The syringe is added over it.
SWEP.ViewModel    = "models/weapons/c_medkit.mdl"
SWEP.WorldModel   = "models/e7/gmod/renderhub/items/syringe/syringe_blood.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands     = false
SWEP.HoldType     = "slam"

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- Plunger travel, in the bone's local units.
SWEP.PlungerTravel = Vector(0, 0, -1.35)

---------------------------------------------------------------------------
-- Networking
---------------------------------------------------------------------------

if SERVER then
    util.AddNetworkString("MedInjector.Select")
    util.AddNetworkString("MedInjector.OpenMenu")

    net.Receive("MedInjector.Select", function(_, ply)
        local idx = net.ReadUInt(8)
        local dur = net.ReadFloat()
        local sub = MedInjector.GetByIndex(idx)
        if not sub then return end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "medinjector" then return end

        if not MedInjector.CanUse(ply, sub) then
            ply:ChatPrint("[Syringe] This substance is not available to you.")
            return
        end

        -- Duration coming from the menu: clamped here too, the client is never
        -- taken at its word.
        if dur >= 0 then
            dur = math.Clamp(dur, MedInjector.Config.DurationMin,
                                  MedInjector.Config.DurationMax)
        else
            dur = -1
        end

        wep:SetSelected(idx)
        wep:SetDuration(dur)

        ply:ChatPrint("[Syringe] " .. sub.name .. " — "
            .. (dur < 0 and "permanent" or (math.Round(dur) .. " s")))
    end)
else
    net.Receive("MedInjector.OpenMenu", function()
        if MedInjector.OpenMenu then MedInjector.OpenMenu() end
    end)
end

---------------------------------------------------------------------------
-- Network variables
---------------------------------------------------------------------------

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Selected")      -- index in MedInjector.Order
    self:NetworkVar("Float", 0, "InjectEnd")   -- end of the injection animation
    self:NetworkVar("Float", 1, "Duration")    -- chosen duration; -1 = permanent
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if SERVER and self:GetSelected() == 0 then
        -- Index 1 = Antidote: the default substance must be the most harmless
        -- of the catalogue, never a hostile one.
        self:SetSelected(1)

        local sub = MedInjector.GetByIndex(1)
        self:SetDuration(sub and sub.duration or 0)
    end
end

---------------------------------------------------------------------------
-- Selection
---------------------------------------------------------------------------

function SWEP:Reload()
    -- Reload is called repeatedly while the key is held down.
    if (self.NextMenu or 0) > CurTime() then return end
    self.NextMenu = CurTime() + 0.4

    if SERVER then
        net.Start("MedInjector.OpenMenu")
        net.Send(self:GetOwner())
    end
end

--- Substance currently loaded.
function SWEP:GetSubstance()
    return MedInjector.GetByIndex(self:GetSelected())
end

---------------------------------------------------------------------------
-- Injection
---------------------------------------------------------------------------

--- Common flow shared by both attacks.
-- @param target Player target of the injection
function SWEP:DoInject(target)
    local ply = self:GetOwner()
    if not IsValid(ply) or not IsValid(target) then return end

    local sub = self:GetSubstance()
    if not sub then return end

    local dur = MedInjector.Config.InjectTime
    self:SetInjectEnd(CurTime() + dur)
    self:SetNextPrimaryFire(CurTime() + dur + MedInjector.Config.Cooldown)
    self:SetNextSecondaryFire(CurTime() + dur + MedInjector.Config.Cooldown)

    ply:SetAnimation(PLAYER_ATTACK1)
    self:EmitSound(MedInjector.Config.SoundInject, 65, 100, 0.7)

    if SERVER then
        -- The effect only fires once the plunger is fully pushed down: the
        -- gesture must be seen before the consequence lands.
        local chosen = self:GetDuration()

        timer.Simple(dur, function()
            if not IsValid(self) or not IsValid(target) or not target:Alive() then return end
            MedInjector.Apply(target, sub.id, ply, chosen)

            if target ~= ply then
                target:ChatPrint("[Syringe] You were injected with: " .. sub.name)
                ply:ChatPrint("[Syringe] " .. sub.name .. " injected into " .. target:Nick() .. ".")
            end
        end)
    end
end

function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    local tr = util.TraceLine({
        start  = ply:EyePos(),
        endpos = ply:EyePos() + ply:GetAimVector() * MedInjector.Config.InjectRange,
        filter = ply,
        mask   = MASK_SHOT,
    })

    local ent = tr.Entity
    if not IsValid(ent) or not ent:IsPlayer() then
        if SERVER then ply:ChatPrint("[Syringe] No target in range.") end
        self:SetNextPrimaryFire(CurTime() + 0.4)
        return
    end

    self:DoInject(ent)
end

function SWEP:SecondaryAttack()
    if not MedInjector.Config.AllowSelfInject then return end
    self:DoInject(self:GetOwner())
end

---------------------------------------------------------------------------
-- Rendering
---------------------------------------------------------------------------

--- Progress of the ongoing injection, from 0 to 1.
function SWEP:InjectProgress()
    local endT = self:GetInjectEnd()
    if endT <= 0 then return 0 end

    local dur = MedInjector.Config.InjectTime
    local p = 1 - math.Clamp((endT - CurTime()) / dur, 0, 1)
    return (p >= 1) and 0 or p   -- back to the up position once finished
end

if CLIENT then

    ---------------------------------------------------------------------
    -- Placement tuning (ConVars)
    --
    -- Tune by eye in game, then `medinjector_dump` to freeze the values.
    ---------------------------------------------------------------------

    local CV = {}

    --- Creates a client setting.
    -- @param save true = value kept from one session to the next.
    --
    -- A saved ConVar ignores any new default value set in the code. Only the
    -- visual placement, tuned by eye by the user, is therefore kept; the
    -- travel axes follow the code.
    local function cv(name, default, save)
        CV[name] = CreateClientConVar("medinjector_" .. name,
                                      tostring(default), save == true, false)
    end

    -- Visual placement: kept, because tuned by eye by the user.
    cv("vm_x",  1.6, true);  cv("vm_y",  0.4, true); cv("vm_z", -0.6, true)
    cv("vm_p", -95, true);   cv("vm_yw", 0, true);   cv("vm_r",  95, true)
    cv("vm_scale", 1.0, true)
    cv("wm_x",  2.4, true);  cv("wm_y",  1.1, true); cv("wm_z", -0.3, true)
    cv("wm_p", -100, true);  cv("wm_yw", 0, true);   cv("wm_r",  90, true)
    cv("wm_scale", 1.0, true)

    -- Liquid and plunger travel, tunable live. The model is not oriented like
    -- a weapon: impossible to guess the right axis without seeing it.
    -- The plunger and the liquid do not share the same local orientation:
    --   syringe_plunger  goes down on Z
    --   syringe_liquid   goes down on X  (root bone, independent of the plunger)
    --
    -- Same amplitude for both, so the level stays flush with the plunger head
    -- throughout the travel.
    local COURSE = 1.35

    cv("liq_x", -COURSE); cv("liq_y", 0);   cv("liq_z", 0)
    cv("piston_x", 0);    cv("piston_y", 0); cv("piston_z", -COURSE)

    concommand.Add("medinjector_mats", function()
        local ply = LocalPlayer()
        local wep = IsValid(ply) and ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "medinjector" then
            MsgN("Take out the syringe first.")
            return
        end

        local mdl = wep.medModel
        if not IsValid(mdl) then MsgN("Model not created yet.") return end

        MsgN("--- syringe model materials ---")
        local mats = mdl:GetMaterials()
        if not mats or #mats == 0 then
            MsgN("  (EMPTY list — the model is not loaded)")
        else
            for i, m in ipairs(mats) do
                local mark = string.find(string.lower(m), "liquid", 1, true)
                          and "   <== LIQUID" or ""
                MsgN(string.format("  [slot %d] %s%s", i - 1, m, mark))
            end
        end
        MsgN("chosen slot: " .. tostring(mdl.medLiquidSlot))
        MsgN("applied tint: " .. tostring(mdl.medTintedWith))

        MsgN("--- bones ---")
        for i = 0, mdl:GetBoneCount() - 1 do
            MsgN(string.format("  [%d] %s", i, mdl:GetBoneName(i) or "?"))
        end
    end, nil, "Diagnostic: materials and bones of the syringe model.")

    concommand.Add("medinjector_dump", function()
        MsgN("-- To paste into lua/weapons/medinjector.lua --")
        MsgN(string.format("VIEW  pos Vector(%.2f, %.2f, %.2f)  ang Angle(%.1f, %.1f, %.1f)  scale %.2f",
            CV.vm_x:GetFloat(), CV.vm_y:GetFloat(), CV.vm_z:GetFloat(),
            CV.vm_p:GetFloat(), CV.vm_yw:GetFloat(), CV.vm_r:GetFloat(), CV.vm_scale:GetFloat()))
        MsgN(string.format("WORLD pos Vector(%.2f, %.2f, %.2f)  ang Angle(%.1f, %.1f, %.1f)  scale %.2f",
            CV.wm_x:GetFloat(), CV.wm_y:GetFloat(), CV.wm_z:GetFloat(),
            CV.wm_p:GetFloat(), CV.wm_yw:GetFloat(), CV.wm_r:GetFloat(), CV.wm_scale:GetFloat()))
    end, nil, "Shows the current syringe placement, ready to paste.")

    ---------------------------------------------------------------------
    -- Liquid tint
    --
    -- The original material (VertexlitGeneric) does not expose $color, and a
    -- render modulation would tint the WHOLE model — glass and steel included
    -- — on top of bleeding onto objects drawn afterwards. So we generate one
    -- material per substance, applied to the liquid sub-material only.
    ---------------------------------------------------------------------

    local liquidMats = {}

    local function liquidMaterial(sub)
        local key = "medinjector_liquid_" .. sub.id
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
        local sub = self:GetSubstance()
        if not sub or not IsValid(ent) then return end

        local slot = liquidSlot(ent)
        if slot < 0 then return end

        -- We only reapply the material if the substance changed: no need to
        -- redo the call every frame.
        if ent.medTintedWith == sub.id then return end

        ent:SetSubMaterial(slot, "!" .. liquidMaterial(sub))
        ent.medTintedWith = sub.id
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
        local bone = ent:LookupBone(MedInjector.Config.BonePlunger)
        if bone then
            ent:ManipulateBonePosition(bone, Vector(
                CV.piston_x:GetFloat(),
                CV.piston_y:GetFloat(),
                CV.piston_z:GetFloat()) * eased)
        end

        -- The liquid goes down on its own axis (Y), which is not the plunger's
        -- (Z) — see the bone listing above.
        local liquid = ent:LookupBone(MedInjector.Config.BoneLiquid)
        if liquid then
            ent:ManipulateBonePosition(liquid, Vector(
                CV.liq_x:GetFloat(),
                CV.liq_y:GetFloat(),
                CV.liq_z:GetFloat()) * eased)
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
            self.medModel = ClientsideModel(MedInjector.Config.ModelFull, RENDERGROUP_OPAQUE)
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

    --- Restores the borrowed viewmodel's appearance: it is shared with the
    -- other weapons, leaving it altered would spoil them.
    function SWEP:RestoreBorrowedViewModel()
        local owner = self:GetOwner()
        if not IsValid(owner) then return end

        local vm = owner:GetViewModel()
        if IsValid(vm) then
            vm:SetMaterial("")
            vm:SetColor(Color(255, 255, 255, 255))
            vm:SetRenderMode(RENDERMODE_NORMAL)
            render.SetBlend(1)
        end
    end

    -- Hide borrowed viewmodel and hands completely so only the syringe is visible.
    function SWEP:PreDrawViewModel(vm)
        render.SetBlend(0)
    end

    function SWEP:PostDrawViewModel(vm)
        render.SetBlend(1)
        self:DrawSyringeOn(vm,
            Vector(CV.vm_x:GetFloat(), CV.vm_y:GetFloat(), CV.vm_z:GetFloat()),
            Angle(CV.vm_p:GetFloat(), CV.vm_yw:GetFloat(), CV.vm_r:GetFloat()),
            CV.vm_scale:GetFloat())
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
            Vector(CV.wm_x:GetFloat(), CV.wm_y:GetFloat(), CV.wm_z:GetFloat()),
            Angle(CV.wm_p:GetFloat(), CV.wm_yw:GetFloat(), CV.wm_r:GetFloat()),
            CV.wm_scale:GetFloat())
    end

    --- Discreet reminder of the loaded substance, below the crosshair.
    function SWEP:DrawHUD()
        local sub = self:GetSubstance()
        if not sub then return end

        local w, h = ScrW(), ScrH()
        surface.SetFont("MedInjector.Item")

        local label = sub.name
        local tw = surface.GetTextSize(label)

        surface.SetDrawColor(sub.color)
        surface.DrawRect(w * 0.5 - tw * 0.5 - 12, h * 0.5 + 40, 3, 20)

        surface.SetTextColor(250, 250, 250, 220)
        surface.SetTextPos(w * 0.5 - tw * 0.5, h * 0.5 + 42)
        surface.DrawText(label)
    end

    function SWEP:OnRemove()
        if IsValid(self.medModel) then self.medModel:Remove() end
        self:RestoreBorrowedViewModel()
    end

end

function SWEP:Deploy()
    if CLIENT and MedInjector.CloseMenu then MedInjector.CloseMenu() end
    return true
end

function SWEP:Holster()
    if CLIENT then
        if MedInjector.CloseMenu then MedInjector.CloseMenu() end
        self:RestoreBorrowedViewModel()
    end
    return true
end

