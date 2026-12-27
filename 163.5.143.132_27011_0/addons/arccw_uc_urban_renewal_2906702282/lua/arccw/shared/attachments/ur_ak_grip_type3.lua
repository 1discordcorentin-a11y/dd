-- oink.industries
-- lua source: addons/arccw_uc_urban_renewal_2906702282/lua/arccw/shared/attachments/ur_ak_grip_type3.lua
att.PrintName = "Vintage Grip"
att.Icon = Material("entities/att/ur_ak/grip_3.png", "mips smooth")
att.Description = "Original pistol grip with a rougher, heavier shape."
att.AutoStats = true
att.Slot = {"ur_ak_grip"}


att.Mult_Recoil = 0.95
att.Mult_SightTime = 1.05

att.ActivateElements = {"grip_akm"}
