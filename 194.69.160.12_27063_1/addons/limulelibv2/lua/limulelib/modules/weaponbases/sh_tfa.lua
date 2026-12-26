-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/weaponbases/sh_tfa.lua
--[[ Adaptateur TFA Base.
     Reference : wep.IsTFAWeapon, GetFireModeName, GetStatL, GLDeployed.
     Inerte tant que TFA n'est pas installe. ]]

if not LimuleLib or not LimuleLib.Weapons then return end

local Weapons = LimuleLib.Weapons

Weapons.RegisterBase("tfa", {
    Priority = 10,

    Detect = function(wep)
        return wep.IsTFAWeapon == true
    end,

    GetClip = function(_, wep)
        local maxClip = wep:GetMaxClip1()
        if maxClip <= 0 then
            local ammoType = wep:GetPrimaryAmmoType()
            local owner = wep:GetOwner()
            if ammoType ~= -1 and IsValid(owner) then
                return owner:GetAmmoCount(ammoType)
            end
        end

        return wep:Clip1()
    end,

    GetMaxClip = function(_, wep)
        local maxClip = wep:GetMaxClip1()
        if maxClip > 0 then return maxClip end

        local ammoType = wep:GetPrimaryAmmoType()
        if ammoType == -1 then return maxClip end

        return (wep.GetMaxAmmo and wep:GetMaxAmmo())
            or (wep.GetStatL and wep:GetStatL("Primary.DefaultClip"))
            or -1
    end,

    GetReserve = function(_, wep, ply)
        local ammoType = wep:GetPrimaryAmmoType()
        if ammoType == -1 or not IsValid(ply) then return 0 end
        -- Sans chargeur, la reserve est deja affichee comme chargeur.
        if wep:GetMaxClip1() <= 0 then return 0 end

        return ply:GetAmmoCount(ammoType)
    end,

    GetFireMode = function(_, wep)
        if not wep.GetFireModeName then return "" end
        return wep:GetFireModeName() or ""
    end,

    GetSecondary = function(_, wep, ply)
        if not wep.GetStatL then return nil end

        local ammoType = wep:GetStatL("Secondary.Ammo")
        if not ammoType or ammoType == "" or ammoType == "none" or ammoType == 0 then return nil end
        if wep:GetStatL("IsAkimbo") then return nil end

        local reserve = IsValid(ply) and ply:GetAmmoCount(ammoType) or 0

        return (wep.Clip2 and wep:Clip2()) or 0, wep:GetStatL("Secondary.ClipSize") or -1, reserve
    end,

    -- Lance-grenades deploye, ou mode de tir qui bascule sur la secondaire.
    IsSecondaryActive = function(_, wep)
        if wep.GLDeployed then return wep:GLDeployed() == true end

        local mode = wep.GetFireModeName and wep:GetFireModeName() or ""
        if mode == "" then return false end

        mode = string.lower(mode)
        return string.find(mode, "frag") ~= nil
            or string.find(mode, "grenade") ~= nil
            or string.find(mode, "m203") ~= nil
            or string.find(mode, "gl") ~= nil
            or string.find(mode, "rifle") ~= nil
            or string.find(mode, "shot") ~= nil
            or string.find(mode, "bolt") ~= nil
    end,

    IsJammed = function(_, wep)
        return wep.GetJammed ~= nil and wep:GetJammed() == true
    end,

    IsBusy = function(_, wep)
        if not wep.GetStatus then return false end
        local status = wep:GetStatus()
        return status ~= nil and status ~= 0
    end,

    -- Pas de bipied ni de surete exposes par TFA : les champs restent faux.
})

