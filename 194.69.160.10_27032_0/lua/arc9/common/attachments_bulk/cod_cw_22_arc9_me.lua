-- oink.industries
-- lua source: lua/arc9/common/attachments_bulk/cod_cw_22_arc9_me.lua
local ATT = {}
-------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - MW2022 Attachments"
ATT.PrintName = "Chef's Shank"
ATT.Icon = Material("entities/arc9_cod2019_tac_knife03_v0.png", "mips smooth")
ATT.Description = "The Chef's Shank blueprint was released in MW2 and Warzone 2 as part of the Bundle Thick Cuts."
ATT.SortOrder = 1
ATT.Model = "models/weapons/mw22/att_p33_me_tac_knife03_v0.mdl"
ATT.BoneMerge = true
ATT.Category = "cod2019_knife_models"
ARC9.LoadAttachment(ATT, "cod2022_chefs_shank")
-------------------------------------------------------------------------------
ATT = {}

ATT.MenuCategory = "ARC9 - BOCW Attachments"
ATT.PrintName = "Finishing Touch"
ATT.Icon = Material("entities/arc9_cod2019_knife_combat_switchblade.png", "mips smooth")
ATT.Description = "The Finishing Touch blueprint was released in Season 1 (BOCW) as part of the Bundle Zeyna Operator Bundle."
ATT.SortOrder = 2
ATT.Model = "models/weapons/bocw/att_t9_knife_combat_switchblade_view.mdl"
ATT.BoneMerge = true
ATT.Category = "cod2019_knife_models"
ARC9.LoadAttachment(ATT, "cod2023_switchblade")
-------------------------------------------------------------------------------

