-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/arc9/common/attachments_bulk/csgo_arc9_skins_nova.lua
if not GSR_AE_Part2_Installed then return end

local ATT = {}






ATT = {}
local name = "sci_fi"

ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "Exo"
ATT.Description = ""
ATT.Icon = Material("csgoskins/Icons/nova_" .. name .. ".png", "mips smooth")

ATT.SortOrder = 0
ATT.Free = true

ATT.Folder = "CS:GO Skins/" .. ARC9:GetPhrase("moka_csgo_skin_rarity_3")

ATT.Category = {"go_skins_nova"}

ATT.SubMaterial0 = "csgoskins/antiqued/nova_" .. name
ATT.SubMaterial1 = "csgoskins/antiqued/nova_" .. name

ARC9.LoadAttachment(ATT, "moka_csgo_skin_nova_" .. name)



ATT = {}
local name = "walnut"

ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "Walnut"
ATT.Description = ""
ATT.Icon = Material("csgoskins/Icons/nova_" .. name .. ".png", "mips smooth")

ATT.SortOrder = 0
ATT.Free = true

ATT.Folder = "CS:GO Skins/" .. ARC9:GetPhrase("moka_csgo_skin_rarity_1")

ATT.Category = {"go_skins_nova"}

ATT.SubMaterial0 = "csgoskins/custom/nova_" .. name
ATT.SubMaterial1 = "csgoskins/custom/nova_" .. name

ARC9.LoadAttachment(ATT, "moka_csgo_skin_nova_" .. name)

ATT = {}
local name = "antique"

ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "Antique"
ATT.Description = ""
ATT.Icon = Material("csgoskins/Icons/nova_" .. name .. ".png", "mips smooth")

ATT.SortOrder = 0
ATT.Free = true

ATT.Folder = "CS:GO Skins/" .. ARC9:GetPhrase("moka_csgo_skin_rarity_5")

ATT.Category = {"go_skins_nova"}

ATT.SubMaterial0 = "csgoskins/custom/nova_" .. name
ATT.SubMaterial1 = "csgoskins/custom/nova_" .. name

ARC9.LoadAttachment(ATT, "moka_csgo_skin_nova_" .. name)

ATT = {}
local name = "ranger"

ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "Ranger"
ATT.Description = ""
ATT.Icon = Material("csgoskins/Icons/nova_" .. name .. ".png", "mips smooth")

ATT.SortOrder = 0
ATT.Free = true

ATT.Folder = "CS:GO Skins/" .. ARC9:GetPhrase("moka_csgo_skin_rarity_3")

ATT.Category = {"go_skins_nova"}

ATT.SubMaterial0 = "csgoskins/custom/nova_" .. name
ATT.SubMaterial1 = "csgoskins/custom/nova_" .. name

ARC9.LoadAttachment(ATT, "moka_csgo_skin_nova_" .. name)


