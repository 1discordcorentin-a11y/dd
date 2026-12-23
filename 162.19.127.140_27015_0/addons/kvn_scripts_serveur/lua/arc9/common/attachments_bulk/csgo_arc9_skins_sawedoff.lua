-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/arc9/common/attachments_bulk/csgo_arc9_skins_sawedoff.lua
if not GSR_AE_Part2_Installed then return end

local ATT = {}






ATT = {}
local name = "black_sand"

ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "<MISSINGLOC>"
ATT.Description = ""
ATT.Icon = Material("csgoskins/Icons/sawedoff_" .. name .. ".png", "mips smooth")

ATT.SortOrder = 0
ATT.Free = true

ATT.Folder = "CS:GO Skins/" .. ARC9:GetPhrase("moka_csgo_skin_rarity_3")

ATT.Category = {"go_skins_sawnoff"}

ATT.SubMaterial0 = "csgoskins/custom/sawedoff_" .. name
ATT.SubMaterial1 = "csgoskins/custom/sawedoff_" .. name

ARC9.LoadAttachment(ATT, "moka_csgo_skin_sawedoff_" .. name)

ATT = {}
local name = "devourer"

ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "<MISSINGLOC>"
ATT.Description = ""
ATT.Icon = Material("csgoskins/Icons/sawedoff_" .. name .. ".png", "mips smooth")

ATT.SortOrder = 0
ATT.Free = true

ATT.Folder = "CS:GO Skins/" .. ARC9:GetPhrase("moka_csgo_skin_rarity_5")

ATT.Category = {"go_skins_sawnoff"}

ATT.SubMaterial0 = "csgoskins/custom/sawedoff_" .. name
ATT.SubMaterial1 = "csgoskins/custom/sawedoff_" .. name

ARC9.LoadAttachment(ATT, "moka_csgo_skin_sawedoff_" .. name)

ATT = {}
local name = "kisslove"

ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "<MISSINGLOC>"
ATT.Description = ""
ATT.Icon = Material("csgoskins/Icons/sawedoff_" .. name .. ".png", "mips smooth")

ATT.SortOrder = 0
ATT.Free = true

ATT.Folder = "CS:GO Skins/" .. ARC9:GetPhrase("moka_csgo_skin_rarity_5")

ATT.Category = {"go_skins_sawnoff"}

ATT.SubMaterial0 = "csgoskins/custom/sawedoff_" .. name
ATT.SubMaterial1 = "csgoskins/custom/sawedoff_" .. name

ARC9.LoadAttachment(ATT, "moka_csgo_skin_sawedoff_" .. name)

ATT = {}
local name = "fubar"

ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "<MISSINGLOC>"
ATT.Description = ""
ATT.Icon = Material("csgoskins/Icons/sawedoff_" .. name .. ".png", "mips smooth")

ATT.SortOrder = 0
ATT.Free = true

ATT.Folder = "CS:GO Skins/" .. ARC9:GetPhrase("moka_csgo_skin_rarity_3")

ATT.Category = {"go_skins_sawnoff"}

ATT.SubMaterial0 = "csgoskins/gunsmith/sawedoff_" .. name
ATT.SubMaterial1 = "csgoskins/gunsmith/sawedoff_" .. name

ARC9.LoadAttachment(ATT, "moka_csgo_skin_sawedoff_" .. name)


