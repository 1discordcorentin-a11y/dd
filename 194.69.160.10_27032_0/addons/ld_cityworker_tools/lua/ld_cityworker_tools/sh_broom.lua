-- oink.industries
-- lua source: addons/ld_cityworker_tools/lua/ld_cityworker_tools/sh_broom.lua
local model = "models/props_c17/pushbroom.mdl"

-- Fournit le balai du Concierge si aucun addon monté ne déclare déjà sa classe.
local function registerBroom()
    if weapons.GetStored("broom") then return end

    local broom = {
        Base = "weapon_base",
        PrintName = "Balai",
        Spawnable = false,
        DrawAmmo = false,
        DrawCrosshair = true,
        ViewModel = model,
        WorldModel = model,
        Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" },
        Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" },
    }

    ---@param self Weapon
    function broom.Initialize(self)
        self:SetHoldType("melee2")
    end

    ---@param self Weapon
    function broom.PrimaryAttack(self)
        self:SetNextPrimaryFire(CurTime() + 0.4)
    end

    function broom:SecondaryAttack() end
    function broom:Reload() end

    if CLIENT then
        -- Place le modèle du balai dans la vue et le fait osciller pendant le balayage.
        ---@param self Weapon
        ---@param pos Vector
        ---@param ang Angle
        function broom.GetViewModelPosition(self, pos, ang)
            local owner = self:GetOwner()
            local sweep = 0
            if IsValid(owner) and owner:KeyDown(IN_ATTACK) then sweep = math.sin(CurTime() * 15) end
            pos = pos + ang:Forward() * 28 + ang:Right() * (9 + sweep * 5) - ang:Up() * 20
            ang:RotateAroundAxis(ang:Right(), 35)
            return pos, ang
        end
    end

    weapons.Register(broom, "broom")
end

hook.Add("InitPostEntity", "LDCityWorkerTools.FallbackBroom", registerBroom)

