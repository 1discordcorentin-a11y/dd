-- oink.industries
-- lua source: addons/arccw_uc_urban_renewal_2906702282/lua/arccw/shared/attachments/ur_ak_hg_dong.lua
att.PrintName = "\"Romanian Dong\" Integral Foregrip"
att.AbbrevName = "Dong Foregrip"
att.Icon = Material("entities/att/ur_ak/dong.png", "mips smooth")
att.Description = "Romanian lower handguard design, shaped into an integrated foregrip."
att.Slot = {"ur_ak_hg"}
att.Desc_Cons = {"uc.noubs"}
att.AutoStats = true

att.SortOrder = 16

att.Mult_Recoil = .82
att.Mult_SightTime = 1.12
att.Mult_MoveDispersion = 1.25

att.ActivateElements = {"barrel_dong"}
att.GivesFlags = {"ak_noubs"}

att.LHIK = true

att.ModelOffset = Vector(-23, -2.6, 3.8)
att.Model = "models/weapons/arccw/ak_lhik_dong.mdl"

att.Override_HoldtypeActive = "smg"
