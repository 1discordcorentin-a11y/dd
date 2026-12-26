-- oink.industries
-- lua source: addons/arc9_lbdh/lua/arc9/common/attachments_bulk/generic_flare_attachments.lua
local ATT = {}

ATT.PrintName = [[Red Flares]]
ATT.CompactName = "RED"
ATT.Description = [[Red Flares for flare guns, Used for signaling and illumination with a green hue]]
ATT.Icon = Material("entities/red_flare.png", "mips smooth")

ATT.SortOrder = 0

ATT.Category = {"cb_flare_types"}

ARC9.LoadAttachment(ATT, "cb_flare_red")

ATT = {}

ATT.PrintName = [[Green Flares]]
ATT.CompactName = "GREEN"
ATT.Description = [[Green Flares for flare guns, Used for signaling and illumination with a green hue]]
ATT.Icon = Material("entities/green_flare.png", "mips smooth")

ATT.SortOrder = 1

ATT.ShootEnt = "cb_signalflare_green"

ATT.Firemodes = {
    {
        Mode = 1,
        PrintName = "Signal"
    },
    {
        Mode = 1,
        PrintName = "Illumination",
        ShootEnt = "cb_illuminationflare_green",
        ShellModel = "models/weapons/arc9_doi/shells/36mm_illumination_shell.mdl"
    },
}

ATT.Category = {"cb_flare_types"}

ARC9.LoadAttachment(ATT, "cb_flare_green")

ATT = {}

ATT.PrintName = [[White Flares]]
ATT.CompactName = "WHITE"
ATT.Description = [[White Flares for flare guns, Used for signaling and illumination with a green hue]]
ATT.Icon = Material("entities/white_flare.png", "mips smooth")

ATT.SortOrder = 5

ATT.ShootEnt = "cb_signalflare_white"

ATT.Firemodes = {
    {
        Mode = 1,
        PrintName = "Signal"
    },
    {
        Mode = 1,
        PrintName = "Illumination",
        ShootEnt = "cb_illuminationflare_white",
        ShellModel = "models/weapons/arc9_doi/shells/36mm_illumination_shell.mdl"
    },
}

ATT.Category = {"cb_flare_types"}

ARC9.LoadAttachment(ATT, "cb_flare_white")

ATT = {}

ATT.PrintName = [[Yellow Flares]]
ATT.CompactName = "YELLOW"
ATT.Description = [[Yellow Flares for flare guns, Used for signaling and illumination with a green hue]]
ATT.Icon = Material("entities/yellow_flare.png", "mips smooth")

ATT.SortOrder = 3

ATT.ShootEnt = "cb_signalflare_yellow"

ATT.Firemodes = {
    {
        Mode = 1,
        PrintName = "Signal"
    },
    {
        Mode = 1,
        PrintName = "Illumination",
        ShootEnt = "cb_illuminationflare_yellow",
        ShellModel = "models/weapons/arc9_doi/shells/36mm_illumination_shell.mdl"
    },
}

ATT.Category = {"cb_flare_types"}

ARC9.LoadAttachment(ATT, "cb_flare_yellow")

ATT = {}

ATT.PrintName = [[Blue Flares]]
ATT.CompactName = "BLUE"
ATT.Description = [[Blue Flares for flare guns, Used for signaling and illumination with a green hue]]
ATT.Icon = Material("entities/blue_flare.png", "mips smooth")

ATT.SortOrder = 4

ATT.ShootEnt = "cb_signalflare_blue"

ATT.Firemodes = {
    {
        Mode = 1,
        PrintName = "Signal"
    },
    {
        Mode = 1,
        PrintName = "Illumination",
        ShootEnt = "cb_illuminationflare_blue",
        ShellModel = "models/weapons/arc9_doi/shells/36mm_illumination_shell.mdl"
    },
}

ATT.Category = {"cb_flare_types"}

ARC9.LoadAttachment(ATT, "cb_flare_blue")
