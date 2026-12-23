-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/arc9/common/attachments_bulk/gsr_uni_perks.lua

local ATT = {}









local sharedcode = {
	Description = "This is unlocalized!",
	SortOrder = 0,
	MenuCategory = "ARC9 - CSGO Attachments",
	Category = "go_perk",
	Free = true,
}



ATT = {}

ATT.PrintName = "Rapid Reload"

ATT.ReloadTimeMult = 0.7
ATT.DropMagazineTimeMult = 0.7

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_fastreload.png", "mips smooth")

ARC9.LoadAttachment(ATT, "csgo_perk_fastreload")

ATT = {}

ATT.PrintName = "Surgical Shot"

ATT.HeadshotDamageMult = 3

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_headshot.png", "mips smooth")

ARC9.LoadAttachment(ATT, "csgo_perk_headshot")




















































ATT = {}

ATT.PrintName = "Dexterity"

ATT.CycleTimeMult = 0.7

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_bolt.png", "mips smooth")

ATT.Category = "go_perk_bolt"
ATT.ActivateElements = {"perk_bolt"}

ARC9.LoadAttachment(ATT, "csgo_perk_bolt")

ATT = {}

ATT.PrintName = "Enhanced Burst"

ATT.RunawayBurst = true
ATT.PostBurstDelay = 0.25
ATT.RPMMult = 1.33

ATT.FiremodesOverride = {
    {
        Mode = 3,
    },
}

table.Merge(ATT, sharedcode)
ATT.Category = "go_perk_burst"

ATT.Icon = Material("entities/attachs/go_perk_burst.png", "mips smooth")

ATT.ActivateElements = {"perk_burst"}
ATT.ExcludeElements = {"slide_raffica"}

ARC9.LoadAttachment(ATT, "csgo_perk_burst")

ATT = {}

ATT.PrintName = "Gung Ho"

ATT.ShootWhileSprint = true
ATT.SpreadMultMove = 0.3


table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_cowboy.png", "mips smooth")

ARC9.LoadAttachment(ATT, "csgo_perk_cowboy")

ATT = {}

ATT.PrintName = "Deep Sea"

ATT.CanFireUnderwater = true

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_diver.png", "mips smooth")

ARC9.LoadAttachment(ATT, "csgo_perk_diver")

ATT = {}

ATT.PrintName = "Speed Melee"

ATT.BashSpeedMult = 1.4

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_speed_melee.png", "mips smooth")
ATT.Category = { "go_perk_melee", "go_perk" }

ARC9.LoadAttachment(ATT, "csgo_perk_melee_lounge")



ATT = {}

ATT.PrintName = "Last One Out"

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_last.png", "mips smooth")

ATT.DamageMinMultEmpty = 1.5
ATT.DamageMaxMultEmpty = 1.5

ARC9.LoadAttachment(ATT, "csgo_perk_last")

ATT = {}

ATT.PrintName = "Lightweight Frame"

ATT.SpeedMultSights = 1.33

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_light.png", "mips smooth")

ARC9.LoadAttachment(ATT, "csgo_perk_light")

ATT = {}

ATT.PrintName = "Quickdraw"

ATT.AimDownSightsTimeMult = 0.6

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_quickdraw.png", "mips smooth")

ARC9.LoadAttachment(ATT, "csgo_perk_quickdraw")

ATT = {}

ATT.PrintName = "Rapid Fire"

ATT.RPMMult = 1.33

table.Merge(ATT, sharedcode)

ATT.Icon = Material("entities/attachs/go_perk_rapidfire.png", "mips smooth")

ARC9.LoadAttachment(ATT, "csgo_perk_rapidfire")






















