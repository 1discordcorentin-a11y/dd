-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/weaponbases/sh_mw.lua
--[[ Adaptateur MW Base (mg_base).
     Reference : lua/weapons/mg_base/ (Firemodes[i].Name, systeme de flags,
     sous-canon sur Clip2/Ammo2). Inerte tant que MW Base n'est pas installe. ]]

if not LimuleLib or not LimuleLib.Weapons then return end

local Weapons = LimuleLib.Weapons

local BUSY_FLAGS = { "Reloading", "Holstering", "Drawing", "Meleeing", "Inspecting", "Customizing" }

Weapons.RegisterBase("mw", {
    Priority = 10,

    Detect = function(wep)
        return isfunction(wep.HasFlag)
            and istable(wep.Firemodes)
            and weapons.IsBasedOn(wep:GetClass(), "mg_base")
    end,

    GetClip = function(_, wep)
        return wep:Clip1()
    end,

    GetMaxClip = function(_, wep)
        -- Le round chambre compte dans l'affichage (comme le HUD natif MW).
        if wep.GetMaxClip1WithChamber then
            return wep:GetMaxClip1WithChamber()
        end

        return wep:GetMaxClip1()
    end,

    GetReserve = function(_, wep)
        return wep:Ammo1() or 0
    end,

    GetFireMode = function(_, wep)
        local modes = wep.Firemodes
        if not modes or not wep.GetFiremode then return "" end

        local mode = modes[wep:GetFiremode()]
        return mode and mode.Name or ""
    end,

    -- Sous-canon (lance-grenades) : present seulement si l'attachement est monte.
    GetSecondary = function(_, wep)
        if not wep.GetUnderbarrel or not wep:GetUnderbarrel() then return nil end

        local maxClip = wep.Secondary and wep.Secondary.ClipSize or -1

        return wep:Clip2() or 0, maxClip, wep:Ammo2() or 0
    end,

    IsSecondaryActive = function(_, wep)
        return wep:HasFlag("UsingUnderbarrel") == true
    end,

    -- Pas d'enrayage dans MW Base.
    IsJammed = function() return false end,

    IsBusy = function(_, wep)
        for _, flag in ipairs(BUSY_FLAGS) do
            if wep:HasFlag(flag) then return true end
        end

        return false
    end,
})

