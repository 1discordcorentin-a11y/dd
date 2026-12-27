-- oink.industries
-- lua source: addons/arccw_uc_commons_attachments_2640556672/lua/arccw/shared/attachments/uc_stock_pistol.lua
att.PrintName = "FAB Defense Collapsible Tactical Stock"
att.AbbrevName = "Pistol Stock"
att.Icon = Material("entities/att/acwatt_uc_stock_pistol.png", "mips smooth")
att.Description = "Mitigates the recoil disadvantage typical of most pistols, but extends the weapon's profile substantially.\n\nYou probably shouldn't let the feds know you have this."
att.Slot = "go_stock_pistol_bt"
att.AutoStats = true

att.Model = "models/weapons/arccw/atts/stock_fab.mdl"

att.Mult_Recoil = .70
att.Mult_RecoilSide = .5
att.Mult_Sway = .5
att.Mult_SightTime = 1.3
att.Mult_DrawTime = 1.4
att.Add_BarrelLength = 20
