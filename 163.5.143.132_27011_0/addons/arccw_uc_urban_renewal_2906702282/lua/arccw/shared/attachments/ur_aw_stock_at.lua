-- oink.industries
-- lua source: addons/arccw_uc_urban_renewal_2906702282/lua/arccw/shared/attachments/ur_aw_stock_at.lua
att.PrintName = "Tactical Stock"
att.Description = "Variant folding stock with a pistol grip design. Lighter and perhaps more comfortable, but not as sturdy."
att.Icon = Material("entities/att/ur_aw/stock_at.png", "mips smooth")
att.Slot = {"ur_aw_stock"}
att.AutoStats = true

att.SortOrder = 3

att.Mult_SightTime = .85
att.Mult_Sway = 1.25
att.Mult_Recoil = 1.1

att.ActivateElements = {"stock_at"}
att.GivesFlags = {"pistolgrip"}
