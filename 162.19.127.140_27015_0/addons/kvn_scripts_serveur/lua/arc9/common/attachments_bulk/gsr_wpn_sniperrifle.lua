-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/arc9/common/attachments_bulk/gsr_wpn_sniperrifle.lua

local ATT = {}









local sharedcode = {
	Description = "This is unlocalized!",
	SortOrder = 0,
	MenuCategory = "ARC9 - CSGO Attachments",
}



ATT = {}

ATT.PrintName = "Bull Barrel"

ATT.AimDownSightsTimeMult = 0.975
ATT.SprintToFireTimeMult = 0.975

ATT.RangeMinMult = 0.85
ATT.RangeMaxMult = 0.85
ATT.PhysBulletMuzzleVelocityMult = 0.825

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_awp_barrel_bull.png", "mips smooth")
ATT.Category = "go_awp_barrel"

ATT.Element = {
    AttPosMods = {
        [3] = { Pos = Vector(0, -3.4, 28.3) },
	}
}

ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-8, -5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-8, 0, 0) end

ARC9.LoadAttachment(ATT, "csgo_awp_barrel_bull")

ATT = {}

ATT.PrintName = "Short Barrel"

ATT.AimDownSightsTimeMult = 0.95
ATT.SprintToFireTimeMult = 0.95

ATT.RangeMinMult = 0.6
ATT.RangeMaxMult = 0.6
ATT.PhysBulletMuzzleVelocityMult = 0.75

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_awp_barrel_short.png", "mips smooth")
ATT.Category = "go_awp_barrel"

ATT.Element = {
    AttPosMods = {
        [3] = { Pos = Vector(0, -3.4, 21.4) },
	}
}

ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-8.5, -5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-8.5, 0, 0) end

ARC9.LoadAttachment(ATT, "csgo_awp_barrel_short")

ATT = {}

ATT.PrintName = "Factory Barrel"

ATT.AimDownSightsTimeMult = 0.975
ATT.SprintToFireTimeMult = 0.975

ATT.RangeMinMult = 0.8
ATT.RangeMaxMult = 0.8
ATT.PhysBulletMuzzleVelocityMult = 0.85

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_awp_barrel_long.png", "mips smooth")
ATT.Category = "go_awp_barrel"

ATT.Element = {
    AttPosMods = {
        [3] = { Pos = Vector(0, -3.4, 29.4) },
	}
}

ATT.CustomizePosHook = function(wep, vec) return vec + Vector(-7.5, -5, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(-7.5, 0, 0) end

ARC9.LoadAttachment(ATT, "csgo_awp_barrel_factory")

ATT = {}

ATT.PrintName = "Adjustable Stock"

ATT.AimDownSightsTimeMult = 1.025
ATT.SwayMultSights = 0.85

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/awp_stock_folding.png", "mips smooth")
ATT.Category = "go_stock_awp"

ARC9.LoadAttachment(ATT, "csgo_awp_stock_folding")

ATT = {}

ATT.PrintName = "Obrez Stock"

ATT.AimDownSightsTimeMult = 0.9
ATT.SpeedMult = 1.1

ATT.RecoilMult = 1.25
ATT.VisualRecoilMult = 1.25
ATT.SwayMultSights = 2

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_awp_stock_obrez.png", "mips smooth")
ATT.Category = "go_stock_awp"

ATT.CustomizePosHook = function(wep, vec) return vec + Vector(6, -6, 0) end
ATT.CustomizeRotateAnchorHook = function(wep, vec) return vec + Vector(6, 0, 0) end

ARC9.LoadAttachment(ATT, "csgo_awp_stock_obrez")

ATT = {}

ATT.PrintName = "15-Round .338 Lapua Magnum Magazine"

ATT.ClipSizeAdd = 5

ATT.CustomCons = {	[ ARC9:GetPhrase("Autostat.ReloadTime") ] = "+10%"	}
ATT.AimDownSightsTimeMult = 1.05
ATT.SprintToFireTimeMult = 1.025
ATT.SpeedMult = 0.975

ATT.DropMagazineTimeAddEmpty = 0.65

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_awp_mag_15.png", "mips smooth")
ATT.Category = "go_awp_mag"

ATT.Hook_TranslateAnimation = function(wep, anim)
    return anim .. "_long"
end

ARC9.LoadAttachment(ATT, "csgo_awp_mag_15")

ATT = {}

ATT.PrintName = "5-Round .338 Lapua Magnum Magazine"

ATT.ClipSizeAdd = -5

ATT.CustomPros = {	[ ARC9:GetPhrase("Autostat.ReloadTime") ] = "-10%"	}
ATT.AimDownSightsTimeMult = 0.975
ATT.SprintToFireTimeMult = 0.95



table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_awp_mag_5.png", "mips smooth")
ATT.Category = "go_awp_mag"

ATT.Hook_TranslateAnimation = function(wep, anim)
    return anim .. "_5"
end

ARC9.LoadAttachment(ATT, "csgo_awp_mag_5")

ATT = {}

ATT.PrintName = "Iron Sights"

table.Merge(ATT, sharedcode)

ATT.Category = "csgo_sights_awp"

ATT.Sights = {
    {
        Pos = Vector(0.025, 9, -0.85),
        Ang = Angle(0, -0, 0),
        Magnification = 1.15,
        ViewModelFOV = 60,
        IgnoreExtra = false
    },
}

ARC9.LoadAttachment(ATT, "csgo_awp_sight_iron")

ATT = {}

ATT.PrintName = "Skeleton Stock"

ATT.AimDownSightsTimeMult = 0.975

ATT.RecoilMult = 1.05

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_awp_stock_skeleton.png", "mips smooth")
ATT.Category = "go_stock_awp"

ARC9.LoadAttachment(ATT, "go_stock_awp_lc10")








local g3autostats = {

	MuzzleParticleOverride = "weapon_muzzle_flash_assaultrifle",

	Firemodes = {
		{
			Mode = -1,
		},
		{
			Mode = 1,
		}
	},

	Hook_TranslateAnimation = function (self, anim)
		local attached = self:GetElements()

		if anim == "reload" or anim == "reload_empty" or anim == "fire" or anim == "ready" then
			return anim .. "_alt"
		end










	end,

	SpreadAddHipFire = -0.05,
	NoAimAssist = false,

}











ATT = {}

ATT.PrintName = "Mk 17 Barrel"

ATT.AimDownSightsTimeMult = 0.975
ATT.SprintToFireTimeMult = 0.975

ATT.SpreadMultRecoil = 1.1
ATT.RangeMinMult = 0.875
ATT.RangeMaxMult = 0.875
ATT.PhysBulletMuzzleVelocityMult = 0.9

table.Merge(ATT, sharedcode)
ATT.SortOrder = -10

ATT.Icon = Material("entities/attachs/go_scar_barrel_short.png", "mips smooth")
ATT.Category = "go_scar20_barrel"

ATT.Element = {
    AttPosMods = {
		[3] = { Pos = Vector(0.05, -4.52, 19.75) },

        [6] = { Pos = Vector(-0.8, -4.6, 11) },
	}
}

ATT.CustomizePos = Vector(21.5, 45, 6)
ATT.CustomizeRotateAnchor = Vector(21.5, -5, -4)

ARC9.LoadAttachment(ATT, "csgo_scar20_barrel_factory")

ATT = {}

ATT.PrintName = "CQC Barrel"

ATT.AimDownSightsTimeMult = 0.95
ATT.SprintToFireTimeMult = 0.95

ATT.SpreadMultRecoil = 1.125
ATT.RangeMinMult = 0.8
ATT.RangeMaxMult = 0.8
ATT.PhysBulletMuzzleVelocityMult = 0.8

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_scar_barrel_short.png", "mips smooth")
ATT.Category = "go_scar20_barrel"

ATT.Element = {
    AttPosMods = {
		[3] = { Pos = Vector(0.05, -4.52, 15.65) },

        [6] = { Pos = Vector(-0.8, -4.6, 11) },
	}
}

ATT.CustomizePos = Vector(19, 45, 6)
ATT.CustomizeRotateAnchor = Vector(19, -5, -4)

ARC9.LoadAttachment(ATT, "csgo_scar20_barrel_short")

ATT = {}

ATT.PrintName = "PDW Barrel"

ATT.AimDownSightsTimeMult = 0.925
ATT.SprintToFireTimeMult = 0.9
ATT.SpeedMult = 1.05

ATT.RecoilMult = 1.15
ATT.SpreadMultRecoil = 1.3
ATT.RangeMinMult = 0.66
ATT.RangeMaxMult = 0.66
ATT.PhysBulletMuzzleVelocityMult = 0.66

table.Merge(ATT, sharedcode)

ATT.ExcludeElements = {"ubgl"}

ATT.Icon = Material("entities/attachs/go_scar_barrel_stub.png", "mips smooth")
ATT.Category = "go_scar20_barrel"

ATT.Model = "models/weapons/csgo/atts/holdstyle/hold_mk18.mdl"
ATT.ModelOffset = Vector(-1, -0.5, -2.75)
ATT.ModelAngleOffset = Angle(0, 0, 0)

ATT.LHIK_Priority = 5
ATT.LHIK = true

ATT.Element = {
    AttPosMods = {
		[3] = { Pos = Vector(0.05, -4.52, 12.15) },
		[4] = { Pos = Vector(0, -3.6, 9) },
        [6] = { Pos = Vector(-0.8, -4.6, 9) },
	}
}

ATT.CustomizePos = Vector(17, 45, 6)
ATT.CustomizeRotateAnchor = Vector(17, -5, -4)

ARC9.LoadAttachment(ATT, "csgo_scar20_barrel_stub")

ATT = {}

ATT.PrintName = "30-Round 7.62×51mm Magazine"

ATT.ClipSizeAdd = 10

ATT.ReloadTimeMult = 1.1
ATT.AimDownSightsTimeMult = 1.025
ATT.SprintToFireTimeMult = 1.025
ATT.SpeedMult = 0.975

ATT.DropMagazineTimeMult = 1.1

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_scar_mag_30.png", "mips smooth")
ATT.Category = "go_scar20_mag"

ARC9.LoadAttachment(ATT, "csgo_scar20_mag_30")

ATT = {}

ATT.PrintName = "Alternative View (SCAR-20)"

table.Merge(ATT, sharedcode)

ATT.Category = "go_scar20_view"
ATT.Free = true

ATT.ActivePos = Vector(-1.5, -2, 0.5)
ATT.ActiveAng = Angle(1, 0, 0)







ARC9.LoadAttachment(ATT, "csgo_scar20_view")


local scar20autostats = {
	SortOrder = 20,
	MuzzleParticleOverride = "weapon_muzzle_flash_assaultrifle",

	Firemodes = {
		{
			Mode = -1,
		},
		{
			Mode = 1,
		}
	},

	SpreadAddHipFire = -0.05,
	NoAimAssist = false,
	
	RPMAdd = 360,


	RecoilPerShot = 0.25,
	
	DamageMinAdd = -15,
	DamageMaxAdd = -40,
	RangeMinMult = 0.4,
	RangeMaxMult = 0.66,
	SpreadAddRecoil = 0.01,
	
	ShootSound = "CSGO.G3SG1.Fire_Auto",
	FirstShootSound = "CSGO.G3SG1.Fire_Auto_First",
	FirstShootSoundSilenced = "CSGO.G3SG1.Silenced_Fire_Auto_First",
	ShootSoundSilenced = "CSGO.G3SG1.Silenced_Fire_Auto",
	DistantShootSound = "CSGO.g3sg1.Distance_Fire",

}

ATT = {}

ATT.PrintName = "20-Round 7.62×51mm Magazine (Automatic)"

table.Merge(ATT, sharedcode)

table.Merge(ATT, scar20autostats)

ATT.Icon = Material("entities/attachs/go_scar_mag_30.png", "mips smooth")
ATT.Category = "go_scar20_mag"

ARC9.LoadAttachment(ATT, "csgo_scar20_mag_20_auto")

ATT = {}

ATT.PrintName = "30-Round 7.62×51mm Magazine (Automatic)"

ATT.ClipSizeAdd = 10

ATT.ReloadTimeMult = 1.1
ATT.AimDownSightsTimeMult = 1.025
ATT.SprintToFireTimeMult = 1.025
ATT.SpeedMult = 0.975

ATT.DropMagazineTimeMult = 1.1

table.Merge(ATT, sharedcode)

table.Merge(ATT, scar20autostats)

ATT.Icon = Material("entities/attachs/go_scar_mag_30.png", "mips smooth")
ATT.Category = "go_scar20_mag"

ARC9.LoadAttachment(ATT, "csgo_scar20_mag_30_auto")





ATT = {}

ATT.PrintName = "Elite Barrel"

ATT.RangeMinMult = 1.2
ATT.RangeMaxMult = 1.2
ATT.PhysBulletMuzzleVelocityMult = 1.1

ATT.AimDownSightsTimeMult = 1.05
ATT.SprintToFireTimeMult = 1.05
ATT.SpeedMult = 0.975

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_scout_barrel_long.png", "mips smooth")
ATT.Category = "go_scout_barrel"

ATT.Element = {
    AttPosMods = {
        [3] = { Pos = Vector(0.15, -3.3, 30.5) },
	}
}

ARC9.LoadAttachment(ATT, "csgo_scout_barrel_long")

ATT = {}

ATT.PrintName = "Survival Barrel"

ATT.AimDownSightsTimeMult = 0.95
ATT.SprintToFireTimeMult = 0.95
ATT.SpeedMult = 1.025

ATT.SpreadMultRecoil = 1.15
ATT.RangeMinMult = 0.875
ATT.RangeMaxMult = 0.875
ATT.PhysBulletMuzzleVelocityMult = 0.85

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_scout_barrel_short.png", "mips smooth")
ATT.Category = "go_scout_barrel"

ATT.Element = {
    AttPosMods = {
        [3] = { Pos = Vector(0.15, -3.3, 22.75) },
	}
}

ARC9.LoadAttachment(ATT, "csgo_scout_barrel_short")

ATT = {}

ATT.PrintName = "10-Round 7.62×51mm Magazine"

ATT.ClipSizeAdd = 5

ATT.ReloadTimeMult = 1.15
ATT.AimDownSightsTimeMult = 1.025
ATT.SprintToFireTimeMult = 1.025

ATT.DropMagazineTimeMult = 1.15

table.Merge(ATT, sharedcode)


ATT.Category = "go_scout_mag"

ATT.Hook_TranslateAnimation = function (self, anim)
    local attached = self:GetElements()

   if anim == "reload" or anim == "reload_empty" then 
        return anim .. "_long"
    end

end

ARC9.LoadAttachment(ATT, "csgo_scout_mag_10")






