-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_9446a2ab8097.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_armes/lua/","tfa/att/neon_rifle_ammo_counter.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Magazine display"
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Displays plasma levels in the tank"  }
ATTACHMENT.Icon = "entities/neon_rifle_display.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "AMMO"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["reserve_ammo"] = {
			["active"] = false
		},
		["reserve_ammo_alt"] = {
			["active"] = true
		}
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/r6s_h_barrel.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Heavy Barrel"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_att_br_heavy.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "HBRRL"

ATTACHMENT.WeaponTable = {
	["VElements"] = {	
		["Heavy Barrel"] = {
			["active"] = true
		}
	},
	["Primary"] = {
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/remington_870_barrel_long.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name        = "Long Barrel"
ATTACHMENT.ShortName   = "Long"

ATTACHMENT.Icon        = "entities/remington_870_barrel_long.png" 

ATTACHMENT.Description = { 
TFA.AttachmentColors["+"], "+10% Damage", "+10% Range", "-5% Spread", "-5% Aim Spread", "+2 Shells", "Decreases Recoil",
TFA.AttachmentColors["-"], "-15% Fire Rate", "-5% Move Speed", "-5% Aim Move Speed", "Increases Aim Time", "Decreases Spread Recovery" } 

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[2] = 1
	},
	
	["Bodygroups_W"] = {
		[1] = 1
	},
	
	["ViewModelBoneMods"] = {
		["b_wpn_muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, -3.1, 0), angle = Angle(0, 0, 0) },
		["A_Suppressor"] = { scale = Vector(0.9, 0.9, 0.9), pos = Vector(0, -3, 0), angle = Angle(0, 0, 0) },
	},
	
    ["WorldModelBoneMods"] = {
		["ATTACH_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, -3.2, 0), angle = Angle(0, 0, 0) },
	},

	["Primary"] = {
		["IronAccuracy"] = function(wep,stat) return stat * 0.95 end,
		["Spread"] = function(wep,stat) return stat * 0.95 end,
		["SpreadRecovery"] = function(wep,stat) return stat * 0.9 end,
		["RPM"] = function(wep,stat) return stat - 42 end,
		
		["Damage"] = function(wep,stat) return stat * 1.1 end,
		["Range"] = function(wep,stat) return stat * 1.1 end,
		["KickUp"] = function(wep,stat) return stat * 0.95 end,
		["KickDown"] = function(wep,stat) return stat * 0.95 end,
		["KickHorizontal"] = function(wep,stat) return stat * 0.95 end,
		
		["ClipSize"] = function(wep,stat) return stat + 2 end,
	},
	
	["MoveSpeed"] = function(wep,stat) return stat * 0.95 end,
	["IronSightsMoveSpeed"] = function(wep,stat) return stat * 0.95 end,
	["IronSightTime"] = function(wep, val) return val * 1.1 end,
}

function ATTACHMENT:Attach(wep)
	if not wep.IsFirstDeploy then
		wep:Unload()
	end
end

function ATTACHMENT:Attach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/remington_870_barrel_short.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name        = "Short Barrel"
ATTACHMENT.ShortName   = "Short"

ATTACHMENT.Icon        = "entities/remington_870_barrel_short.png" 

ATTACHMENT.Description = { 
TFA.AttachmentColors["+"], "+10% Fire Rate", "+5% Move Speed", "+5% Aim Move Speed", "Decreases Aim Time", "Increases Spread Recovery",  
TFA.AttachmentColors["-"], "-10% Damage", "-10% Range", "+10% Spread", "+5% Aim Spread", "-3 Shells", "Increases Recoil" }

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[2] = 2
	},
	
	["Bodygroups_W"] = {
		[1] = 2
	},
	
	["ViewModelBoneMods"] = {
		["b_wpn_muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 2.9, 0), angle = Angle(0, 0, 0) },
		["A_Suppressor"] = { scale = Vector(0.9, 1, 0.9), pos = Vector(0, 3.05, 0), angle = Angle(0, 0, 0) },
		["A_LaserFlashlight"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 90) },
	},
	
    ["WorldModelBoneMods"] = {
		["ATTACH_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 3.05, 0), angle = Angle(0, 0, 0) },
	},
	
	["Primary"] = {
		["IronAccuracy"] = function(wep,stat) return stat * 1.05 end,
		["Spread"] = function(wep,stat) return stat * 1.1 end,
		["SpreadRecovery"] = function(wep,stat) return stat * 1.15 end,
		["RPM"] = function(wep,stat) return stat + 28 end,
		
		["Damage"] = function(wep,stat) return stat * 0.9 end,
		["Range"] = function(wep,stat) return stat * 0.9 end,
		["KickUp"] = function(wep,stat) return stat * 1.05 end,
		["KickDown"] = function(wep,stat) return stat * 1.05 end,
		["KickHorizontal"] = function(wep,stat) return stat * 1.05 end,

		["ClipSize"] = function(wep,stat) return stat - 3 end,
	},
	
	["MoveSpeed"] = function(wep,stat) return stat * 1.05 end,
	["IronSightsMoveSpeed"] = function(wep,stat) return stat * 1.05 end,
	["IronSightTime"] = function(wep, val) return val * 0.9 end,
}

function ATTACHMENT:Attach(wep)
	if not wep.IsFirstDeploy then
		wep:Unload()
	end
end

function ATTACHMENT:Attach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/remington_870_foregrip.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Foregrip"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_att_grp.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "GRIP"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true
		}
	},
	["WElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true
		}
	},
	["Animations"] = {
		["draw"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_draw"
		},
		["draw_first"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_ready"
		},
		["draw_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_draw_empty"
		},
		["shoot1"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire"
		},
		["shoot1_last"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire_last"
		},
		["shoot1_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_dryfire"
		},
		["reload"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_reload"
		},
		["reload_empty"] = function(wep, val)
			val.type = TFA.Enum.ANIMATION_SEQ
			val.value = "foregrip_reload_empty"

			if wep:CheckVMSequence("foregrip_reloadempty") then
				val.value = "foregrip_reloadempty"
			end

			return val, true
		end,
		["reload_shotgun_start"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_start"
		},
		["reload_shotgun_finish"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_end"
		},
		["idle"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_idle"
		},
		["idle_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_empty_idle"
		},
		["holster"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster"
		},
		["holster_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster_empty"
		},
		["rof"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fireselect"
		},
		["rof_is"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_iron_fireselect"
		}
	},
	["Primary"] = {
	},
	["HoldType"] = function(wep,stat)
		return "smg", true
	end,
	["SprintAnimation"] = {
		["in"] = function(wep,val)
			if not wep.SprintAnimation["in"] then return end
			val = table.Copy(val) or {}
			if wep.SprintAnimation_Grip and wep.SprintAnimation_Grip["in"] then
				val["type"] = wep.SprintAnimation_Grip["in"].type
				if val.value then
					val["value"] = wep.SprintAnimation_Grip["in"].value or "sprint_in_grip"
				end
				if val.value_empty then
					val["value_empty"] = wep.SprintAnimation_Grip["in"].value_empty or "sprint_in_grip_empty"
				end
			else
				val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
				if val.value then
					val["value"] = "sprint_in_grip"
				end
				if val.value_empty then
					val["value_empty"] = "sprint_in_grip_empty"
				end
			end
			return val, true, false
		end,
		["loop"] = function(wep,val)
			if not wep.SprintAnimation.loop then return end
			val = table.Copy(val) or {}
			if wep.SprintAnimation_Grip and wep.SprintAnimation_Grip["loop"] then
				val["type"] = wep.SprintAnimation_Grip["loop"].type
				if val.value then
					val["value"] = wep.SprintAnimation_Grip["loop"].value or "sprint_loop_grip"
				end
				if val.value_empty then
					val["value_empty"] = wep.SprintAnimation_Grip["loop"].value_empty or "sprint_loop_grip_empty"
				end
			else
				val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
				if val.value then
					val["value"] = "sprint_loop_grip"
				end
				if val.value_empty then
					val["value_empty"] = "sprint_loop_grip_empty"
				end
			end
			return val, true, false
		end,
		["out"] = function(wep,val)
			if not wep.SprintAnimation.out then return end
			val = table.Copy(val) or {}
			if wep.SprintAnimation_Grip and wep.SprintAnimation_Grip["out"] then
				val["type"] = wep.SprintAnimation_Grip["out"].type
				if val.value then
					val["value"] = wep.SprintAnimation_Grip["out"].value or "sprint_out_grip"
				end
				if val.value_empty then
					val["value_empty"] = wep.SprintAnimation_Grip["out"].value_empty or "sprint_out_grip_empty"
				end
			else
				val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
				if val.value then
					val["value"] = "sprint_out_grip"
				end
				if val.value_empty then
					val["value_empty"] = "sprint_out_grip_empty"
				end
			end
			return val, true, false
		end
	},
	["IronAnimation"] = {
		["shoot"] = function(wep,val)
			if not wep.IronAnimation.shoot then return end
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
			if val.value then
				val["value"] = ACT_VM_PRIMARYATTACK_DEPLOYED_1
			end
			if val.value_last then
				val["value_last"] = ACT_VM_PRIMARYATTACK_DEPLOYED_2
			end
			if val.value_empty then
				val["value_empty"] = ACT_VM_PRIMARYATTACK_DEPLOYED_3
			end
			return val, true, false
		end
	},
	["PumpAction"] = function(wep,val)
		val = table.Copy(val) or {}
		val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
		if val.value then
			val["value"] = ACT_VM_PULLBACK_LOW
		end
		if val.value_is then
			val["value_is"] = ACT_VM_PULLBACK_HIGH
		end
		return val, true, false
	end
}

function ATTACHMENT:Attach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

function ATTACHMENT:Detach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/remington_870_nostock.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name        = "No Stock"
ATTACHMENT.ShortName   = "Stock"

ATTACHMENT.Icon        = "entities/remington_870_nostock.png" 

ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[3] = 1
	},
	
	["Bodygroups_W"] = {
		[2] = 1
	},
	
	["Primary"] = {
		
	},
	
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tactical_shit.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Tactical Style"
ATTACHMENT.ShortName = "Tactic"
ATTACHMENT.Icon = "entities/tactical.png"
ATTACHMENT.Description = {
	Color(50, 255, 50), "[+] VMPos = Vector(-2.35, -1, 0)",
	Color(50, 255, 50), "[+] VMAng = Vector(0, 0, -15) ",
}


ATTACHMENT.WeaponTable = {
}
	
function ATTACHMENT:Attach(wep)
	wep.VMPos = Vector(-2.35, -1, 0)    
	wep.VMAng = Vector(0, 0, -15) 
	wep.CrouchPos = Vector(-2.35, -1, -0.5)
	wep.CrouchAng = Vector(0, 0, -13)
end

function ATTACHMENT:Detach(wep)
	wep.VMPos = Vector(0, 0, 0)    
	wep.VMAng = Vector(0, 0, 0) 
	wep.CrouchPos = Vector(-2.35, 0, -1)
	wep.CrouchAng = Vector(0, 0, -12.5)
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tb_1.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Safety 1"
ATTACHMENT.ShortName = "Safety"
ATTACHMENT.Icon = "entities/tb1.png"
ATTACHMENT.Description = {
	Color(50, 255, 50), "[+] SafetyPos = Vector(0, -5, -5)",
	Color(50, 255, 50), "[+] SafetyAng = Vector(45, 0, 0)",
}


ATTACHMENT.WeaponTable = {
}
	
function ATTACHMENT:Attach(wep)
	wep.SafetyPos = Vector(0, -5, -5)    
	wep.SafetyAng = Vector(45, 0, 0)
end

function ATTACHMENT:Detach(wep)
	wep.SafetyPos = Vector(2.522, -1.721, -3.036) 
	wep.SafetyAng = Vector(-14.344, 35.99, -33.807)
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tb_2.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Safety 2"
ATTACHMENT.ShortName = "Safety"
ATTACHMENT.Icon = "entities/tb2.png"
ATTACHMENT.Description = {
	Color(50, 255, 50), "[+] SafetyPos = Vector(0, 0, 3) ",
	Color(50, 255, 50), "[+] SafetyAng = Vector(-25, 0, 0) ",
}


ATTACHMENT.WeaponTable = {
}
	
function ATTACHMENT:Attach(wep)
	wep.SafetyPos = Vector(0, 0, 3)  
	wep.SafetyAng = Vector(-25, 0, 0)
end

function ATTACHMENT:Detach(wep)
	wep.SafetyPos = Vector(2.522, -1.721, -3.036) 
	wep.SafetyAng = Vector(-14.344, 35.99, -33.807)
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tfa_ins2_skin_ak74_olive.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Olive Poly"
ATTACHMENT.Description = {
	Color(213, 255, 179), "- We're 100% OLIVE.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.ShortName = "OLIVE"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["basegrip"] = {
			material = "models/tfa_ins2_wpns/ak74olive/weapon_ak74_dm"
		},
		["foregrip"] = {
			material = "models/tfa_ins2_wpns/ak74olive/weapon_woodgrips2_dm"
		}
	},
	["WElements"] = {
		["basegrip"] = {
			material = "models/tfa_ins2_wpns/ak74olive/weapon_w_ak74_dm"
		}
	},
	["MaterialTable_V"] = {
		[1] = "models/tfa_ins2_wpns/ak74olive/weapon_ak74_dm"
	},
	["MaterialTable_W"] = {
		[1] = "models/tfa_ins2_wpns/ak74olive/weapon_w_ak74_dm"
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tfa_ins2_skin_ak74_plastic.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Green Plastic"
ATTACHMENT.Description = {
	Color(0, 100, 0), "- We're 100% GREEN.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.ShortName = "GREEN"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["basegrip"] = {
			material = "models/tfa_ins2_wpns/ak74plastic/weapon_ak74_dm"
		}
	},
	["WElements"] = {
		["basegrip"] = {
			material = "models/tfa_ins2_wpns/ak74plastic/weapon_w_ak74_dm"
		}
	},
	["MaterialTable_V"] = {
		[1] = "models/tfa_ins2_wpns/ak74plastic/weapon_ak74_dm"
	},
	["MaterialTable_W"] = {
		[1] = "models/tfa_ins2_wpns/ak74plastic/weapon_w_ak74_dm"
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tfa_ins2_skin_mp5k_battle.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Battle Hardened"
ATTACHMENT.Description = {
	Color(255, 255, 255), "- We're 100% BATTLE HARDENED.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.ShortName = "HARD"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "models/tfa_ins2_wpns/hkmp5kpdwbattle/weapon_mp5k_dm"
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tfa_ins2_skin_mp5k_chrome.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Chrome Finish"
ATTACHMENT.Description = {
	Color(255, 255, 255), "- We're 100% CHROME.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.ShortName = "CHROME"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "models/tfa_ins2_wpns/hkmp5kpdwchrome/weapon_mp5k_dm"
	},
	["MaterialTable_W"] = {
		[1] = "models/tfa_ins2_wpns/hkmp5kpdwchrome/weapon_w_mp5_dm"
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tfa_ins2_skin_mp5k_delta.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Delta"
ATTACHMENT.Description = {
	Color(255, 255, 255), "- We're 100% CHROME.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.ShortName = "CHROME"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["rail_sights"] = {
			material = "models/tfa_ins2_wpns/hkmp5kpdwdelta/a_modkit_02_dm"
		},
		["suppressor"] = {
			material = "models/tfa_ins2_wpns/hkmp5kpdwdelta/weapon_silencer_dm"
		}
	},
	["WElements"] = {
		["suppressor"] = {
			material = "models/tfa_ins2_wpns/hkmp5kpdwdelta/weapon_w_sil_dm"
		}
	},
	["MaterialTable_V"] = {
		[1] = "models/tfa_ins2_wpns/hkmp5kpdwdelta/weapon_mp5k_dm"
	},
	["MaterialTable_W"] = {
		[1] = "models/tfa_ins2_wpns/hkmp5kpdwdelta/weapon_w_mp5_dm"
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tfa_ins2_wpn_ak74izh_supp.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Suppressor"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Tir silencieux", TFA.AttachmentColors["="], "Ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_att_br_supp_ins.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "SUPP"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["suppressor"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["WElements"] = {
		["suppressor"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["Primary"] = {
		["Sound"] = function(wep,stat) return wep.Primary.SilencedSound or stat end
	},
	["MuzzleFlashEffect"] = "tfa_muzzleflash_silenced",
	["MuzzleAttachmentMod"] = function(wep,stat) return wep.MuzzleAttachmentSilenced or stat end,
	["Silenced"] = true,
}

function ATTACHMENT:Attach(wep)
	wep.Silenced = true
	wep:SetSilenced(wep.Silenced)
end

function ATTACHMENT:Detach(wep)
	wep.Silenced = false
	wep:SetSilenced(wep.Silenced)
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tfa_ins2_wpn_ak74izh_woodgrip.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Foregrip"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_att_grp_ak.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "GRIP"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true
		}
	},
	["WElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true
		}
	},
	["Animations"] = {
		["draw"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_draw"
		},
		["draw_first"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_ready"
		},
		["draw_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_draw_empty"
		},
		["shoot1"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire"
		},
		["shoot1_last"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire_last"
		},
		["shoot1_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_dryfire"
		},
		["reload"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_reload"
		},
		["reload_empty"] = function(wep, val)
			val.type = TFA.Enum.ANIMATION_SEQ
			val.value = "foregrip_reload_empty"

			if wep:CheckVMSequence("foregrip_reloadempty") then
				val.value = "foregrip_reloadempty"
			end

			return val, true
		end,
		["reload_shotgun_start"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_start"
		},
		["reload_shotgun_finish"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_end"
		},
		["idle"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_idle"
		},
		["idle_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_empty_idle"
		},
		["holster"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster"
		},
		["holster_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster_empty"
		},
		["rof"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fireselect"
		},
		["rof_is"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_iron_fireselect"
		}
	},
	["Primary"] = {
	},
	["HoldType"] = function(wep,stat)
		return "smg", true
	end,
	["SprintAnimation"] = {
		["loop"] = function(wep,val)
			if not wep.SprintAnimation.loop then return end
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if val.value then
				val["value"] = "foregrip_sprint"
			end
			if val.value_empty then
				val["value_empty"] = "foregrip_sprint_empty"
			end
			return val, true, false
		end
	},
	["IronAnimation"] = {
		["shoot"] = function(wep,val)
			if not wep.IronAnimation.shoot then return end
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
			if val.value then
				val["value"] = ACT_VM_PRIMARYATTACK_DEPLOYED_1
			end
			if val.value_last then
				val["value_last"] = ACT_VM_PRIMARYATTACK_DEPLOYED_2
			end
			if val.value_empty then
				val["value_empty"] = ACT_VM_PRIMARYATTACK_DEPLOYED_3
			end
			return val, true, false
		end
	},
	["PumpAction"] = function(wep,val)
		val = table.Copy(val) or {}
		val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
		if val.value then
			val["value"] = ACT_VM_PULLBACK_LOW
		end
		if val.value_is then
			val["value_is"] = ACT_VM_PULLBACK_HIGH
		end
		return val, true, false
	end
}

function ATTACHMENT:Attach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

function ATTACHMENT:Detach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tfa_ins2_wpn_ak74izh_woodgripblack.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Foregrip"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_att_grp_ak_black.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "GRIP"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true,
			material = "models/tfa_ins2_wpns/blackwoodgrip/w_woodgrip_2_dm"
		}
	},
	["WElements"] = {
		["basegrip"] = {
			["active"] = false
		},
		["foregrip"] = {
			["active"] = true,
			material = "models/tfa_ins2_wpns/blackwoodgrip/weapon_woodgrips2_dm"
		}
	},
	["Animations"] = {
		["draw"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_draw"
		},
		["draw_first"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_ready"
		},
		["shoot1"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire"
		},
		["shoot1_last"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fire_last"
		},
		["shoot1_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_dryfire"
		},
		["reload"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_reload"
		},
		["reload_empty"] = function(wep, val)
			val.type = TFA.Enum.ANIMATION_SEQ
			val.value = "foregrip_reload_empty"

			if wep:CheckVMSequence("foregrip_reloadempty") then
				val.value = "foregrip_reloadempty"
			end

			return val, true
		end,
		["reload_shotgun_start"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_start"
		},
		["reload_shotgun_finish"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ,
			["value"] = "foregrip_reload_end"
		},
		["idle"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_idle"
		},
		["idle_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_empty_idle"
		},
		["holster"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster"
		},
		["holster_empty"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_holster_empty"
		},
		["rof"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_fireselect"
		},
		["rof_is"] = {
			["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
			["value"] = "foregrip_iron_fireselect"
		}
	},
	["Primary"] = {
	},
	["HoldType"] = function(wep,stat)
		return "smg", true
	end,
	["SprintAnimation"] = {
		["loop"] = function(wep,val)
			if not wep.SprintAnimation.loop then return end
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_SEQ --Sequence or act
			if val.value then
				val["value"] = "foregrip_sprint"
			end
			if val.value_empty then
				val["value_empty"] = "foregrip_sprint_empty"
			end
			return val, true, false
		end
	},
	["IronAnimation"] = {
		["shoot"] = function(wep,val)
			if not wep.IronAnimation.shoot then return end
			val = table.Copy(val) or {}
			val["type"] = TFA.Enum.ANIMATION_ACT --Sequence or act
			if val.value then
				val["value"] = ACT_VM_PRIMARYATTACK_DEPLOYED_1
			end
			if val.value_empty then
				val["value_empty"] = ACT_VM_PRIMARYATTACK_DEPLOYED_3
			end
			return val, true, false
		end
	},
}

function ATTACHMENT:Attach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

function ATTACHMENT:Detach( wep )
	if TFA.Enum.ReadyStatus[wep:GetStatus()] then
		wep:ChooseIdleAnim()
		if game.SinglePlayer() then
			wep:CallOnClient("ChooseIdleAnim","")
		end
	end
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/tfa_ins2_wpn_steyrmp40_supp.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Suppressor"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Tir silencieux", TFA.AttachmentColors["="], "Ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_att_br_supp_ins.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "SUPP"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["suppressor"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["WElements"] = {
		["suppressor"] = {
			["active"] = true
		},
		["standard_barrel"] = {
			["active"] = false
		}
	},
	["Primary"] = {
		["Sound"] = function(wep,stat) return wep.Primary.SilencedSound or stat end
	},
	["MuzzleFlashEffect"] = "tfa_muzzleflash_silenced",
	["MuzzleAttachmentMod"] = function(wep,stat) return wep.MuzzleAttachmentSilenced or stat end,
	["Silenced"] = true,
}

function ATTACHMENT:Attach(wep)
	wep.Silenced = true
	wep:SetSilenced(wep.Silenced)
end

function ATTACHMENT:Detach(wep)
	wep.Silenced = false
	wep:SetSilenced(wep.Silenced)
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/warface_cheytac_m200_gorgona_skin.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name        = "Gorgona Skin"  -- skin name
ATTACHMENT.ShortName   = "Gorgon"        -- short name that displayed inside the icon

ATTACHMENT.Icon        = "entities/warface_cheytac_m200_gorgona_skin.png" 

ATTACHMENT.Description = {               -- skin description
	TFA.AttachmentColors["+"], "Gorgona skin from the warface battle pass gorgon.",
}

ATTACHMENT.WeaponTable = {

	MaterialTable = { -- materials that are present on both view- and worldmodel
	    [1] = "models/weapons/v_models/m200/bp09/sr08_bp09_a_diff",
	    [2] = "models/weapons/v_models/m200/bp09/sr08_bp09_b_diff",
	    [3] = "models/weapons/v_models/m200/set01/body_part2",
	    [4] = "models/weapons/v_models/m200/set01/extras_part1",
	    [5] = "models/weapons/v_models/m200/set01/fx_shell_col",
	    [6] = "models/weapons/v_models/m200/bp09/sr08_bp09_tp_diff",
	},
}

local function resetMatCache(att, wep)
	wep.MaterialCached = false
end

ATTACHMENT.Attach = resetMatCache
ATTACHMENT.Detach = resetMatCache

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/att/warface_cheytac_m200_railed.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name        = "Railed handguard"
ATTACHMENT.ShortName   = "Railed"

ATTACHMENT.Icon        = "entities/warface_cheytac_m200_railed.png" 

ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Permet d'ajouter un laser", TFA.AttachmentColors["="], "Ne change pas les stats" }

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[2] = 1
	},
	
	["Bodygroups_W"] = {
		[2] = 1
	},
	
	["Primary"] = {
	},
	
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/warface_cheytac_m200_short_barrel.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name        = "Short Barrel"
ATTACHMENT.ShortName   = "Short"

ATTACHMENT.Icon        = "entities/warface_cheytac_m200_short_barrel.png" 

ATTACHMENT.Description = { 
TFA.AttachmentColors["+"], "+10% Move Speed", "+10% Aim Move Speed", "Increases Fire Rate", "Decreases Aim Time", "Increases Spread Recovery",  
TFA.AttachmentColors["-"], "-20% Damage", "-20% Range", "+5% Spread", "+5% Aim Spread",
}

ATTACHMENT.WeaponTable = {

	["Bodygroups_V"] = {
		[1] = 1
	},
	
	["Bodygroups_W"] = {
		[1] = 1
	},
	
	["ViewModelBoneMods"] = {
		["A_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, -6), angle = Angle(0, 0, 0) },
		["A_Suppressor"] = { scale = Vector(1.07, 1.07, 1.07), pos = Vector(0, 0, -5), angle = Angle(0, 0, 0) },
    },
	
    ["WorldModelBoneMods"] = {
		["ATTACH_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(-6.3, 0.1, -0.3), angle = Angle(0, 0, 0) },
	},
	
	["Primary"] = {
		["IronAccuracy"] = function(wep,stat) return stat * 1.05 end,
		["Spread"] = function(wep,stat) return stat * 1.1 end,
		["SpreadRecovery"] = function(wep,stat) return stat * 1.15 end,
		
		["Damage"] = function(wep,stat) return stat * 0.80 end,
		["Range"] = function(wep,stat) return stat * 0.80 end,
	    ["RPM"] = function(wep,stat) return stat + 7 end,
	},
	
	["MoveSpeed"] = function(wep,stat) return stat * 1.1 end,
	["IronSightsMoveSpeed"] = function(wep,stat) return stat * 1.1 end,
	["IronSightTime"] = function(wep, val) return val * 0.9 end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/warface_cheytac_m200_tactical_black_skin.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name        = "Tactical Black"  -- skin name
ATTACHMENT.ShortName   = "Black"           -- short name that displayed inside the icon

ATTACHMENT.Icon        = "entities/warface_cheytac_m200_tactical_black_skin.png" 

ATTACHMENT.Description = {                 -- skin description
	TFA.AttachmentColors["+"], "Tactical black camo for true soldiers.",
}

ATTACHMENT.WeaponTable = {

	MaterialTable = { -- materials that are present on both view- and worldmodel
     	[1] = "models/weapons/v_models/m200/set01/sr08_a_set01_diff",
    	[2] = "models/weapons/v_models/m200/set01/sr08_b_set01_diff",
    	[3] = "models/weapons/v_models/m200/set01/body_part2",
    	[4] = "models/weapons/v_models/m200/set01/extras_part1",
    	[5] = "models/weapons/v_models/m200/set01/fx_shell_col",
    	[6] = "models/weapons/v_models/m200/set01/sr08_set01_tp_diff",
	},
}

local function resetMatCache(att, wep)
	wep.MaterialCached = false
end

ATTACHMENT.Attach = resetMatCache
ATTACHMENT.Detach = resetMatCache

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/att/x400.lua",[=[
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "X400 tactical flashlight"
ATTACHMENT.Description = { 
TFA.AttachmentColors["+"], "50% lower base spread"
}
ATTACHMENT.Icon = "entities/eft_x400.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "X400"

ATTACHMENT.WeaponTable = {
	["Bodygroups_V"] = {
        [2] =  1
    },
	["Primary"] = {
		["Spread"] = function(wep,stat) return math.max( stat * 0.5, stat - 0.01 ) end
	},
	["LaserSightAttachment"] = function(wep,stat) return wep.LaserSightModAttachment end,
	["LaserSightAttachmentWorld"] = function(wep,stat) return wep.LaserSightModAttachmentWorld or wep.LaserSightModAttachment end,
	["FlashlightAttachment"] = 1,
	["FlashlightDistance"] = 12 * 140,
	["FlashlightBrightness"] = 9.5,
	["FlashlightFOV"] = 55,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end]=])
A("addons/sunseteasy_armes/lua/","tfa/attbatch/ins2_attachments_base.lua",[=[
if not TFA_ATTACHMENT_ISUPDATING then TFAUpdateAttachments(false) return end

TFA.Attachments.RegisterFromTable("ins2_br_heavy", {
	Name = CLIENT and "#insurgency_weapon_upgrade_heavybarrel" or "Heavy Barrel",
	Description = { TFA.AttachmentColors["="], "Apparence uniquement : ne change pas les stats" },
	Icon = "entities/ins2_att_br_heavy.png",
	ShortName = "HBR",

	WeaponTable = {
		Primary = {
		},
	}
})
TFA.Attachments.RegisterFromTable("ins2_br_supp", {
	Name = CLIENT and "#insurgency_weapon_upgrade_silencer" or "Suppressor",
	Description = { TFA.AttachmentColors["+"], "Tir silencieux", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_att_br_supp.png",
	ShortName = "SUPP",

	WeaponTable = {
		VElements = {
			suppressor = { active = true },
			standard_barrel = { active = false },
		},
		WElements = {
			suppressor = { active = true },
			standard_barrel = { active = false },
		},
		Primary = {
			Sound = function(wep,stat) return wep.Primary.SilencedSound or stat end
		},
		MuzzleFlashEffect = "tfa_muzzleflash_silenced",
		MuzzleAttachmentMod = function(wep,stat) return wep.MuzzleAttachmentSilenced or stat end,
		Silenced = true,
	},

	Attach = function(self, wep)
		wep.Silenced = true
		wep:SetSilenced(wep.Silenced)
	end,

	Detach = function(self, wep)
		wep.Silenced = false
		wep:SetSilenced(wep.Silenced)
	end
})

TFA.Attachments.RegisterFromTable("ins2_fg_gp25", {
	Base = "ins2_gl_base",
	Name = CLIENT and "#insurgency_weapon_gp25_he" or "GP-25",
	Icon = "entities/ins2_att_gp25.png",

	DefaultModel = "models/weapons/tfa_ins2/upgrades/a_projectile_gp25.mdl"
})
TFA.Attachments.RegisterFromTable("ins2_fg_m203", {
	Base = "ins2_gl_base",
	Name = CLIENT and "#insurgency_weapon_m203_he" or "M203",
	Icon = "entities/ins2_att_m203.png",

	DefaultModel = "models/weapons/tfa_ins2/upgrades/a_projectile_m203.mdl"
})

local function reloadAnimFunc(suffix, basePrefix)
	return function(wep, _val)
		local val = table.Copy(_val)
		if val.type == TFA.Enum.ANIMATION_SEQ then
			val.value = val.value .. "_" .. suffix
		else
			val.type = TFA.Enum.ANIMATION_SEQ
			val.value = (basePrefix or "base_reload") .. "_" .. suffix
		end
		return (wep:CheckVMSequence(val.value) and val or _val), true, true
	end
end

TFA.Attachments.RegisterFromTable("ins2_mag_ext_base", {
	Name = "INS2 Extended Mag Base",
	WeaponTable = {
		VElements = { mag = { active = false } },
		WElements = { mag = { active = false } },
	},
	Attach = function(self, wep)
		if not wep:GetIsFirstDeploy() then
			wep:Unload()
		end
	end,
	Detach = function(self, wep)
		wep:Unload()
	end,
})

TFA.Attachments.RegisterFromTable("ins2_mag_drum_75rd", {
	Base = "ins2_mag_ext_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_magazine_drum" or "Drum Magazine",
	Description = {
		TFA.AttachmentColors["+"], "Increases magazine capacity to 75 rounds."
	},
	Icon = "entities/ins2_att_mag_drum_75rd.png",
	ShortName = "DRUM",

	WeaponTable = {
		VElements = { mag_drum = { active = true } },
		WElements = { mag_drum = { active = true } },
		Animations = {
			reload = reloadAnimFunc("drum", "base_reload"),
			reload_empty = reloadAnimFunc("drum", "base_reload_empty"),
		},
		Primary = {
			ClipSize = function(wep, val)
				return wep.Primary.ClipSize_Drum or 75
			end,
		},
	}
})
TFA.Attachments.RegisterFromTable("ins2_mag_ext_carbine_30rd", {
	Base = "ins2_mag_ext_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_magazine_extended" or "Extended Magazine",
	Description = {
		TFA.AttachmentColors["+"], "Increases magazine capacity to 30 rounds."
	},
	Icon = "entities/ins2_att_mag_ext_carbine_30rd.png",
	ShortName = "MAG+",

	WeaponTable = {
		VElements = { mag_ext = { active = true } },
		WElements = { mag_ext = { active = true } },
		Animations = {
			reload = reloadAnimFunc("ext", "base_reload"),
			reload_empty = reloadAnimFunc("ext", "base_reload_empty"),
		},
		Primary = {
			ClipSize = function(wep, val)
				return wep.Primary.ClipSize_ExtCarbine or 30
			end,
		},
	}
})
TFA.Attachments.RegisterFromTable("ins2_mag_ext_pistol", {
	Base = "ins2_mag_ext_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_magazine_extended" or "Extended Magazine",
	Description = {
		TFA.AttachmentColors["+"], "Increases magazine capacity to 15 rounds.",
	},
	Icon = "entities/ins2_att_mag_ext_pistol.png",
	ShortName = "MAG+",

	WeaponTable = {
		VElements = { mag_ext = { active = true } },
		WElements = { mag_ext = { active = true } },
		Animations = {
			reload = reloadAnimFunc("extmag", "base_reload"),
			reload_empty = reloadAnimFunc("extmag", "base_reload_empty"),
		},
		Primary = {
			ClipSize = function(wep, val)
				return wep.Primary.ClipSize_ExtPistol or 15
			end,
		},
	}
})
TFA.Attachments.RegisterFromTable("ins2_mag_ext_rifle_30rd", {
	Base = "ins2_mag_ext_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_magazine_extended" or "Extended Magazine",
	Description = {
		TFA.AttachmentColors["+"], "Increases magazine capacity to 30 rounds."
	},
	Icon = "entities/ins2_att_mag_ext_rifle_30rd.png",
	ShortName = "MAG+",

	WeaponTable = {
		VElements = { mag_ext = { active = true } },
		WElements = { mag_ext = { active = true } },
		Animations = {
			reload = reloadAnimFunc("ext", "base_reload"),
			reload_empty = reloadAnimFunc("ext", "base_reload_empty"),
		},
		Primary = {
			ClipSize = function(wep, val)
				return wep.Primary.ClipSize_ExtRifle or 30
			end,
		},
	}
})
TFA.Attachments.RegisterFromTable("ins2_mag_speedloader", {
	Name = CLIENT and "#insurgency_weapon_upgrade_speedloader" or "Speed Loader",
	Description = {
		TFA.AttachmentColors["+"], "#insurgency_weapon_upgrade_speedloader_desc"
	},
	Icon = "entities/ins2_att_mag_speedloader.png",
	ShortName = "LOAD+",

	WeaponTable = {
		VElements = { speedloader = { active = true } },
		Shotgun = false,
		Animations = {
			reload = reloadAnimFunc("speed", "base_reload"),
			reload_shotgun_start = { type = 0, value = 0 },
			reload_shotgun_start_is = { type = 0, value = 0 },
			reload_shotgun_finish = { type = 0, value = 0 },
			reload_shotgun_finish_is = { type = 0, value = 0 },
		},
	}
})
TFA.Attachments.RegisterFromTable("ins2_ub_flashlight", {
	Name = CLIENT and "#insurgency_weapon_upgrade_flashlight" or "Flashlight",
	Description = {
		"#insurgency_weapon_upgrade_flashlight_desc"
	},
	Icon = "entities/ins2_att_ub_flashlight.png",
	ShortName = "FLASH",

	WeaponTable = {
		VElements = { flashlight = { active = true } },
		WElements = { flashlight = { active = true } },
		FlashlightAttachmentName = "Laser",
		Flashlight_VElement = "flashlight",
		FlashlightAttachmentWorld = 1,

		FlashlightSoundToggleOn = Sound("TFA_INS2.FlashlightOn"),
		FlashlightSoundToggleOff = Sound("TFA_INS2.FlashlightOff")
	},

	Attach = function(self, wep)
		local owner = wep:GetOwner()

		if SERVER and IsValid(owner) and owner:IsPlayer() and owner:FlashlightIsOn() then
			owner:Flashlight(false)
		end
	end,

	Detach = function(self, wep)
		if wep:GetFlashlightEnabled() then
			wep:ToggleFlashlight(false)
		end
	end
})
TFA.Attachments.RegisterFromTable("ins2_ub_laser", {
	Name = CLIENT and "#insurgency_weapon_upgrade_lasersight" or "Laser",
	Description = { TFA.AttachmentColors["+"], "Pointeur laser", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_att_ub_laser.png",
	ShortName = "LASR",

	WeaponTable = {
		VElements = {
			laser = { active = true },
			laser_beam = { active = true },
		},
		WElements = {
			laser = { active = true },
			laser_beam = { active = true },
		},
		Primary = {
		},
		LaserSightAttachment = function(wep,stat) return wep.LaserSightModAttachment end,
		LaserSightAttachmentWorld = function(wep,stat) return wep.LaserSightModAttachmentWorld or wep.LaserSightModAttachment end
	},
	Attach = function(self, wep)
		local elem = wep:GetStatRaw("VElements.laser_beam")
		if elem then
			elem.translucent = true
		end
	end
})]=])
A("addons/sunseteasy_armes/lua/","tfa/attbatch/ins2_attachments_sights.lua",[=[
if not TFA_ATTACHMENT_ISUPDATING then TFAUpdateAttachments(false) return end

-- scopes (rt/ins2_scope_base)
TFA.Attachments.RegisterFromTable("ins2_si_2xrds", {
	Base = "ins2_scope_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_2xaimpoint" or "Aimpoint CompM2 2X",
	Description = { TFA.AttachmentColors["="], "Zoom x2", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_si_2xrds.png",
	ShortName = "2XRDS",
	WeaponTable = {
		VElements = {
			scope_2xrds = { active = true, ins2_sightanim_idle = "4x_idle", ins2_sightanim_iron = "4x_zoom" },
		},
		WElements = {
			scope_2xrds = { active = true },
		},
		Secondary = {
			ScopeZoom = function( wep, val ) return 2 end
		},
		INS2_SightVElement = "scope_2xrds",
		INS2_SightSuffix = "2XRDS"
	}
})
TFA.Attachments.RegisterFromTable("ins2_si_c79", {
	Base = "ins2_scope_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_elcan" or "C79 Elcan",
	Description = { TFA.AttachmentColors["="], "Zoom x3,4", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_si_c79.png",
	ShortName = "C79",
	WeaponTable = {
		VElements = {
			scope_c79 = { active = true, ins2_sightanim_idle = "elcan_idle", ins2_sightanim_iron = "elcan_zoom" },
		},
		WElements = {
			scope_c79 = { active = true },
		},
		Secondary = {
			ScopeZoom = function( wep, val ) return 3.4 end
		},
		INS2_SightVElement = "scope_c79",
		INS2_SightSuffix = "C79"
	}
})
TFA.Attachments.RegisterFromTable("ins2_si_mosin", {
	Base = "ins2_scope_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_scope_mosin" or "7X Scope",
	Description = { TFA.AttachmentColors["="], "Zoom x7", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_si_mosin.png",
	ShortName = "MOSN",
	WeaponTable = {
		VElements = {
			scope_mosin = { active = true, ins2_sightanim_idle = "scope_idle", ins2_sightanim_iron = "scope_zoom" },
		},
		WElements = {
			scope_mosin = { active = true },
		},
		Secondary = {
			ScopeZoom = function(wep, val) return 7 end
		},
		INS2_SightVElement = "scope_mosin",
		INS2_SightSuffix = "Mosin"
	}
})
TFA.Attachments.RegisterFromTable("ins2_si_mx4", {
	Base = "ins2_scope_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_scope_m40a1" or "MX4 Scope",
	Description = { TFA.AttachmentColors["="], "Zoom x8,7", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_si_mx4.png",
	ShortName = "MX4",
	WeaponTable = {
		VElements = {
			scope_mx4 = { active = true, ins2_sightanim_idle = "scope_idle", ins2_sightanim_iron = "scope_zoom" },
		},
		WElements = {
			scope_mx4 = { active = true },
		},
		Secondary = {
			ScopeZoom = function(wep, val) return 8.7 end
		},
		INS2_SightVElement = "scope_mx4",
		INS2_SightSuffix = "MX4"
	}
})
TFA.Attachments.RegisterFromTable("ins2_si_po4x", {
	Base = "ins2_scope_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_po4x24" or "PO 4x24P",
	Description = { TFA.AttachmentColors["="], "Zoom x4", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_si_po4x.png",
	ShortName = "PO4X",
	WeaponTable = {
		VElements = {
			scope_po4x = { active = true, ins2_sightanim_idle = "po_idle", ins2_sightanim_iron = "po_zoom" },
		},
		WElements = {
			scope_po4x = { active = true },
		},
		Secondary = {
			ScopeZoom = function( wep, val ) return 4 end
		},
		INS2_SightVElement = "scope_po4x",
		INS2_SightSuffix = "PO4X"
	}
})

-- sights
TFA.Attachments.RegisterFromTable("ins2_si_base", {
	Name = "INS2 Sight Base",
	WeaponTable = {
		VElements = {
			rail_sights = { active = true },
			sights_folded = { active = false },
		},
		WElements = {
			rail_sights = { active = true },
			sights_folded = { active = false },
		}
	}
})

TFA.Attachments.RegisterFromTable("ins2_si_folded", {
	Base = "ins2_si_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_flipsights" or "Folded Sights",
	Description = { TFA.AttachmentColors["+"], "Easier to aim", TFA.AttachmentColors["-"], "5% higher zoom time" },
	Icon = "entities/ins2_att_fsi.png",
	ShortName = "FSI",

	WeaponTable = {
		VElements = { sights_folded = { active = true } },
		WElements = { sights_folded = { active = true } },
		IronSightsPos = function( wep, val ) return wep.IronSightsPos_Folded or val end,
		IronSightsAng = function( wep, val ) return wep.IronSightsAng_Folded or val end,
		IronSightTime = function( wep, val ) return val * 1.05 end
	}
})
TFA.Attachments.RegisterFromTable("ins2_si_eotech", {
	Base = "ins2_si_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_holographic" or "EOTech 552",
	Description = { TFA.AttachmentColors["="], "Zoom un peu plus fort (+5 %)", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_si_eotech.png",
	ShortName = "EOTECH",

	WeaponTable = {
		VElements = {
			sight_eotech = { active = true, ins2_sightanim_idle = "idle", ins2_sightanim_iron = "zoom", },
			sight_eotech_lens = { active = true },
		},
		WElements = {
			sight_eotech = { active = true },
			sight_eotech_lens = { active = true },
		},
		IronSightsPos = function( wep, val ) return wep.IronSightsPos_EOTech or val end,
		IronSightsAng = function( wep, val ) return wep.IronSightsAng_EOTech or val end,
		Secondary = {
			IronFOV = function( wep, val ) return wep.Secondary.IronFOV_EOTech or val * 0.95 end
		},
		INS2_SightVElement = "sight_eotech",
	}
})
TFA.Attachments.RegisterFromTable("ins2_si_kobra", {
	Base = "ins2_si_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_kobra" or "Kobra Reflex Sight",
	Description = { TFA.AttachmentColors["="], "Zoom un peu plus fort (+5 %)", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_si_kobra.png",
	ShortName = "KOBRA",

	WeaponTable = {
		VElements = {
			sight_kobra = { active = true, ins2_sightanim_idle = "idle", ins2_sightanim_iron = "zoom" },
			sight_kobra_lens = { active = true },
		},
		WElements = {
			sight_kobra = { active = true },
			sight_kobra_lens = { active = true },
		},
		IronSightsPos = function( wep, val ) return wep.IronSightsPos_Kobra or val end,
		IronSightsAng = function( wep, val ) return wep.IronSightsAng_Kobra or val end,
		Secondary = {
			IronFOV = function( wep, val ) return wep.Secondary.IronFOV_Kobra or val * 0.95 end
		},
		INS2_SightVElement = "sight_kobra",
	}
})
TFA.Attachments.RegisterFromTable("ins2_si_rds", {
	Base = "ins2_si_base",
	Name = CLIENT and "#insurgency_weapon_upgrade_aimpoint" or "Aimpoint CompM2",
	Description = { TFA.AttachmentColors["="], "Zoom un peu plus fort (+10 %)", TFA.AttachmentColors["="], "Ne change pas les stats" },
	Icon = "entities/ins2_si_rds.png",
	ShortName = "RDS",

	WeaponTable = {
		VElements = {
			sight_rds = { active = true, ins2_sightanim_idle = "4x_idle", ins2_sightanim_iron = "4x_zoom" },
			sight_rds_lens = { active = true },
		},
		WElements = {
			sight_rds = { active = true },
			sight_rds_lens = { active = true },
		},
		IronSightsPos = function( wep, val ) return wep.IronSightsPos_RDS or val end,
		IronSightsAng = function( wep, val ) return wep.IronSightsAng_RDS or val end,
		Secondary = {
			IronFOV = function( wep, val ) return wep.Secondary.IronFOV_RDS or val * 0.9 end
		},
		INS2_SightVElement = "sight_rds",
	}
})]=])
A("addons/sunseteasy_armes/lua/","tfa/external/akm_noel.lua",[=[
-- AKM "Noel" : sons de l'AKM INS2 ([TF][AT] AKM), copies dans sound/weapons/akm_noel/
local path = "weapons/akm_noel/"
local pref = "TFA_NOEL_AKM"

-- tirs (memes reglages que l'AKM d'origine)
local function AjouterTir(nom, fichier, niveau)
	sound.Add({name = pref .. "." .. nom, channel = CHAN_WEAPON, level = niveau, pitch = 100, sound = ")" .. path .. fichier})
end

AjouterTir("FireLoop", "ak12_loop5.wav", 140)
AjouterTir("FireLoop_Tail", "ak12_tail2.wav", 140)
AjouterTir("Semi", "ak12_semi.wav", 140)

AjouterTir("FireLoop_Silenced", "ak12_silenced.wav", 120)
AjouterTir("FireLoop_Silenced_Tail", "ak12_silenced_loop.wav", 120)
AjouterTir("Semi_Silenced", "ak12_silenced_semi.wav", 120)

-- manipulation : les animations du modele (c_akm_noel.mdl) appellent les noms TFA_INS2.AKM.*,
-- enregistres ici seulement si l'AKM d'origine ne les a pas deja definis
local manip = {
	Boltback = "handling/ak74_boltback.wav",
	Boltrelease = "handling/ak74_boltrelease.wav",
	Empty = "handling/ak74_empty.wav",
	MagRelease = "handling/ak74_magrelease.wav",
	Magin = "handling/ak74_magin.wav",
	Magout = "handling/ak74_magout.wav",
	MagoutRattle = "handling/ak74_magout_rattle.wav",
	ROF = {"handling/ak74_fireselect_1.wav", "handling/ak74_fireselect_2.wav"},
	Rattle = "handling/ak74_rattle.wav",
}

for nom, fichier in pairs(manip) do
	local snd

	if istable(fichier) then
		snd = {}

		for i = 1, #fichier do
			snd[i] = path .. fichier[i]
		end
	else
		snd = path .. fichier
	end

	TFA.AddWeaponSound(pref .. "." .. nom, snd)

	if not sound.GetProperties("TFA_INS2.AKM." .. nom) then
		TFA.AddWeaponSound("TFA_INS2.AKM." .. nom, snd)
	end
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/external/asval_noel.lua",[=[
-- AS VAL "Noel" : sons (repris de la ARX-160) et icone de frag
local path = "weapons/asval_noel/"
local pref = "TFA_NOEL_ASVAL"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", path .. "weap_arx_fire.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "weap_arx_silenced.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Empty", path .. "weap_dryfire_rifle.wav")
TFA.AddWeaponSound(pref .. ".Draw", path .. "wpfoly_arx_draw.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "wpfoly_arx_reload_chamber.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "wpfoly_arx_reload_clipout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "wpfoly_arx_reload_clipin.wav")
TFA.AddWeaponSound(pref .. ".Hit", path .. "wpfoly_arx_reload_end.wav")
TFA.AddWeaponSound(pref .. ".ROF", path .. "wpfoly_arx_reload_lift.wav")
]=])
A("addons/sunseteasy_armes/lua/","tfa/external/cl_ins2_glkeyhint.lua",[=[
hook.Add("TFA_PopulateKeyBindHints", "INS2_GL_Hint", function(wep, keys)
    if wep:IsAttached("ins2_fg_gp25") or wep:IsAttached("ins2_fg_m203") then
        table.insert(keys, {
            label = language.GetPhrase("tfa.hint.keys.grenadelauncher"),
            keys = {wep:GetKeyBind({"+use", "+attack"})}
        })
    end
end)

list.Set("ContentCategoryIcons", "TFA Insurgency", "icon16/tfa/ins2.png")
list.Set("ContentCategoryIcons", "TFA Day of Infamy", "icon16/tfa/doi.png")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/cl_ins2_pmhands.lua",[=[
TFA.INS2 = TFA.INS2 or {}

local rigmdl = "models/weapons/tfa_ins2/c_ins2_pmhands.mdl"

local function CleanINS2ProxyHands()
	local HandsEnt = TFA.INS2.HandsEnt

	if IsValid(HandsEnt) then
		HandsEnt:RemoveEffects(EF_BONEMERGE)
		HandsEnt:RemoveEffects(EF_BONEMERGE_FASTCULL)
		HandsEnt:SetParent(NULL)

		HandsEnt:Remove()
	end
end

local function tryParentHands(Hands, ViewModel, Player, Weapon) -- hey look no more drawmodel
	if not IsValid(ViewModel) or not IsValid(Weapon) or not Weapon.IsTFAWeapon then
		CleanINS2ProxyHands()

		return
	end

	if not IsValid(Hands) then return end -- Hi Gmod Can Hands ????

	if ViewModel:LookupBone("R ForeTwist") and not ViewModel:LookupBone("ValveBiped.Bip01_R_Hand") then -- assuming we are ins2 only skeleton
		local HandsEnt = TFA.INS2.HandsEnt

		if not IsValid(HandsEnt) then
			TFA.INS2.HandsEnt = ClientsideModel(rigmdl)
			TFA.INS2.HandsEnt:SetNoDraw(true)

			HandsEnt = TFA.INS2.HandsEnt
		end

		HandsEnt:SetParent(ViewModel)
		HandsEnt:SetPos(ViewModel:GetPos())
		HandsEnt:SetAngles(ViewModel:GetAngles())

		if not HandsEnt:IsEffectActive(EF_BONEMERGE) then
			HandsEnt:AddEffects(EF_BONEMERGE)
			HandsEnt:AddEffects(EF_BONEMERGE_FASTCULL)
		end

		Hands:SetParent(HandsEnt)
	else
		CleanINS2ProxyHands()
	end
end

hook.Add("PreDrawPlayerHands", "TFA_INS2_HandsWhatTheFuck", tryParentHands)

hook.Add("VManipVMEntity", "TFA_INS2_VManipCompat", function(ply, wep)
	local HandsEnt = TFA.INS2.HandsEnt

	if IsValid(HandsEnt) then
		return HandsEnt
	end
end)]=])
A("addons/sunseteasy_armes/lua/","tfa/external/cl_ins2_sightanims.lua",[=[
TFA.INS2 = TFA.INS2 or {}

-- SUNSET PERF 22/12/2026 : l'accessoire et ses deux animations (repos, visee) sont gardes tant que les stats de l'arme n'ont pas
-- change ; avant, 5 stats et 2 recherches d'animation par image, plus un calcul complet de la visee (wep:IronSights()). Une arme sans viseur anime ne coute plus qu'une comparaison.
local GetTable = FindMetaTable("Entity").GetTable

local function Reglages(wep, wep2, s, t)
	s.gen, s.fin, s.element = wep2.SunsetStatsL, t + 0.5, nil

	local nom = wep2.GetStatL(wep, "INS2_SightVElement")
	if not nom then return end

	local chemin = "ViewModelElements." .. nom
	if not wep2.GetStatL(wep, chemin) then return end

	local repos, visee = wep2.GetStatL(wep, chemin .. ".ins2_sightanim_idle"), wep2.GetStatL(wep, chemin .. ".ins2_sightanim_iron")
	local elements = wep2.GetStatRawL(wep, "ViewModelElements")

	if repos and visee and elements then
		s.element, s.repos, s.visee = elements[nom], repos, visee
	end
end

local function AnimateSight(wep)
	local wep2 = GetTable(wep)
	local s, t = wep2.SunsetViseurAnime, RealTime()

	if not s then
		s = {}
		wep2.SunsetViseurAnime = s
	end

	if s.gen ~= wep2.SunsetStatsL or t >= s.fin then
		Reglages(wep, wep2, s, t)
	end

	local element = s.element
	if not element then return end

	local ent = element.curmodel
	if not IsValid(ent) then return end

	if s.ent ~= ent or s.nomRepos ~= s.repos or s.nomVisee ~= s.visee then
		s.ent, s.nomRepos, s.nomVisee = ent, s.repos, s.visee
		s.seqRepos, s.seqVisee = ent:LookupSequence(s.repos), ent:LookupSequence(s.visee)
	end

	if s.seqRepos == -1 or s.seqVisee == -1 then return end

	-- la premiere valeur de wep:IronSights() : le bouton de visee tenu, meme pendant une course ou un rearmement
	local visee = wep2.GetIronSightsRaw(wep)

	if TFA.Enum.ReloadStatus[wep2.GetStatus(wep)] and wep2.GetStatL(wep, "IronSightsReloadLock") then
		visee = wep2.GetIronSightsOldFinal(wep)
	end

	local seq = visee and s.seqVisee or s.seqRepos

	if ent:GetSequence() ~= seq then
		ent:ResetSequence(seq)
	end

	ent:FrameAdvance()
end

TFA.INS2.AnimateSight = AnimateSight

hook.Add("PostDrawViewModel", "TFA_INS2_AnimateSights", function(vm, ply, wep)
	if not IsValid(wep) or not GetTable(wep).IsTFAWeapon then return end

	AnimateSight(wep)
end)

--[[
	To use these animations on your sight, you need to add "ins2_sightanim_idle" and "ins2_sightanim_iron" sequence names to your VElement and add its name to the "INS2_SightVElement" value in WeaponTable.
	
	Example WeaponTable:
	ATTACHMENT.WeaponTable = {
		["ViewModelElements"] = {
			["sight_eotech"] = {
				["active"] = true,
				["ins2_sightanim_idle"] = "idle", -- sight idle animation (unscoped)
				["ins2_sightanim_iron"] = "zoom", -- sight zoom animation - starts playing right when player aims down sights
			},
		},
		["INS2_SightVElement"] = "sight_eotech", -- the name of the VElement
	}
]]]=])
A("addons/sunseteasy_armes/lua/","tfa/external/custom_ranger.lua",[=[
local path = "weapons/tfa_custom/ranger/"
local pref = "TFA_CUSTOM_RANGER"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", {path .. "12g-1.wav", path .. "12g-2.wav", path .. "12g-3.wav"}, true, ")")

TFA.AddWeaponSound(pref .. ".Draw", path .. "uni_weapon_draw_05.wav")
TFA.AddWeaponSound(pref .. ".Holster", path .. "uni_pistol_holster_04.wav")

TFA.AddWeaponSound(pref .. ".Open", path .. "700N-Open.wav")
TFA.AddWeaponSound(pref .. ".Eject", path .. "700N-Eject.wav")
TFA.AddWeaponSound(pref .. ".Shell1", path .. "700N-Shell1.wav")
TFA.AddWeaponSound(pref .. ".Shell2", path .. "700N-Shell2.wav")
TFA.AddWeaponSound(pref .. ".Close", path .. "700N-Close.wav")

TFA.AddWeaponSound(pref .. ".Inspect", path .. "uni_lean_out_04.wav")

TFA.AddWeaponSound(pref .. ".IronIn", path .. "uni_lean_in_01.wav")
TFA.AddWeaponSound(pref .. ".IronOut", path .. "uni_lean_out_04.wav")

--TFA.AddWeaponSound(pref .. ".", path .. ".wav")

if killicon and killicon.Add then
	killicon.Add("tfa_custom_ranger", "vgui/killicons/tfa_custom_ranger", hudcolor)
end
]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_arx160.lua",[=[
local path = "weapons/tfa_ins2/arx160/"
local pref = "TFA_INS2.ARX160"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", path .. "weap_arx_fire.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "weap_arx_silenced.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Empty", path .. "weap_dryfire_rifle.wav")
TFA.AddWeaponSound(pref .. ".Draw", path .. "wpfoly_arx_draw.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "wpfoly_arx_reload_chamber.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "wpfoly_arx_reload_clipout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "wpfoly_arx_reload_clipin.wav")
TFA.AddWeaponSound(pref .. ".Hit", path .. "wpfoly_arx_reload_end.wav")
TFA.AddWeaponSound(pref .. ".ROF", path .. "wpfoly_arx_reload_lift.wav")

if killicon and killicon.Add then
	killicon.Add("tfa_ins2_arx160", "vgui/killicons/tfa_ins2_arx160", hudcolor)
end]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_cz805.lua",[=[
local path = "weapons/tfa_ins2/cz805/"
local pref = "TFA_INS2.CZ805"
local hudcolor = Color(255, 80, 0, 191)

sound.Add({
	name = pref .. ".1",
	channel = CHAN_WEAPON,
	level = 140,
	sound = {
		")" .. path .. "fire-1.wav",
		")" .. path .. "fire-2.wav",
		")" .. path .. "fire-3.wav"
	}
})
sound.Add({
	name = pref .. ".2",
	channel = CHAN_WEAPON,
	level = 90,
	sound = ")" .. path .. "fire-sil.wav"
})

TFA.AddWeaponSound(pref .. ".Empty", path .. "empty.wav")
TFA.AddWeaponSound(pref .. ".Boltback", path .. "boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "boltforward.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "magout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "magin.wav")
TFA.AddWeaponSound(pref .. ".Hit", path .. "maghit.wav")
TFA.AddWeaponSound(pref .. ".ROF", path .. "fireselect.wav")

if killicon and killicon.Add then
	killicon.Add("tfa_ins2_cz805", "vgui/killicons/tfa_ins2_cz805", hudcolor)
end]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_deagle.lua",[=[
local path = "weapons/tfa_ins2/deagle/"
local pref = "TFA_INS2.DEAGLE"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", path .. "de_single.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "de_single_silenced.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Boltback", path .. "handling/deagle_boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "handling/deagle_boltrelease.wav")
TFA.AddWeaponSound(pref .. ".Boltslap", path .. "handling/deagle_boltslap.wav")
TFA.AddWeaponSound(pref .. ".Boltbackslap", path .. "handling/deagle_boltbackslap.wav")
TFA.AddWeaponSound(pref .. ".Empty", path .. "handling/deagle_empty.wav")
TFA.AddWeaponSound(pref .. ".Magrelease", path .. "handling/deagle_magrelease.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "handling/deagle_magout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "handling/deagle_magin.wav")
TFA.AddWeaponSound(pref .. ".MagHit", path .. "handling/deagle_maghit.wav")

if killicon and killicon.Add then
	killicon.Add("tfa_ins2_deagle", "vgui/killicons/tfa_ins2_deagle", hudcolor)
end]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_default_sight_offsets.lua",[=[
TFA.INS2 = TFA.INS2 or {}
TFA.INS2.SightShadowOffsets = TFA.INS2.SightShadowOffsets or {}
TFA.INS2.SightShadowOffsets["models/weapons/tfa_ins2/upgrades/a_optic_m40.mdl"] = {0, -0.035}
TFA.INS2.SightShadowOffsets["models/weapons/tfa_ins2/upgrades/a_optic_m40_m.mdl"] = {0.15, -0.035}
TFA.INS2.SightShadowOffsets["models/weapons/tfa_ins2/upgrades/a_optic_m40_l.mdl"] = {0.3, -0.035}
TFA.INS2.SightShadowOffsets["models/weapons/tfa_ins2/upgrades/a_optic_m40_xl.mdl"] = {0.3, -0.035}

TFA.INS2.SightShadowOffsets["models/weapons/tfa_ins2/upgrades/a_optic_mosin.mdl"] = {0, 0.1}
TFA.INS2.SightShadowOffsets["models/weapons/tfa_ins2/upgrades/a_optic_mosin_m.mdl"] = {0, 0.1}
TFA.INS2.SightShadowOffsets["models/weapons/tfa_ins2/upgrades/a_optic_mosin_l.mdl"] = {0, 0.115}]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_eftm4a1.lua",[=[
local path = "weapons/tfa_ins2/eftm4a1/"
local pref = "TFA_INS2.EFTM4A1"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddFireSound(pref .. ".1", path .. "m4a1_fp.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "m4a1_suppressed_fp.wav", false, ")")

TFA.AddFireSound(pref .. ".LOOP.1", path .. "m4_fire_outdoor_loop.wav", false, ")")
TFA.AddFireSound(pref .. ".LOOP.2", path .. "m4_fire_silenced_loop.wav", false, ")")
TFA.AddFireSound(pref .. ".LOOP.TAIL.1", path .. "m4_fire_outdoor_loop_tail.wav", false, ")")
TFA.AddFireSound(pref .. ".LOOP.TAIL.2", path .. "m4_fire_silenced_loop_tail.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Empty", path .. "m4a1_empty.wav")
TFA.AddWeaponSound(pref .. ".Boltback", path .. "m4a1_boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "m4a1_boltrelease.wav")
TFA.AddWeaponSound(pref .. ".Magrelease", path .. "m4a1_magrelease.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "m4a1_magout.wav")
TFA.AddWeaponSound(pref .. ".Magouttac", path .. "m4a1_magouttac.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "m4a1_magin.wav")
TFA.AddWeaponSound(pref .. ".Magintac", path .. "m4a1_magintac.wav")
TFA.AddWeaponSound(pref .. ".Hit", path .. "m4a1_hit.wav")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_knives.lua",[=[
local path = "weapons/tfa_ins2/melee_doi/"
local pref = "TFA_INS2.MELEE"
local hudcolor = Color(255, 80, 0, 191)

TFA.AddWeaponSound(pref .. ".Swing", {path .. "weapon_melee_01.wav", path .. "weapon_melee_02.wav", path .. "weapon_melee_03.wav", path .. "weapon_melee_04.wav", path .. "weapon_melee_05.wav", path .. "weapon_melee_06.wav"})
TFA.AddWeaponSound(pref .. ".HitFlesh", {path .. "weapon_melee_hitflesh_01.wav", path .. "weapon_melee_hitflesh_02.wav", path .. "weapon_melee_hitflesh_03.wav", path .. "weapon_melee_hitflesh_04.wav"}, false, ")")
TFA.AddWeaponSound(pref .. ".HitWorld", {path .. "weapon_melee_hitworld_01.wav", path .. "weapon_melee_hitworld_02.wav"}, false, ")")

if killicon and killicon.Add then
	killicon.Add("tfa_ins2_kabar", "vgui/killicons/tfa_ins2_kabar", hudcolor)
	killicon.Add("tfa_ins2_gurkha", "vgui/killicons/tfa_ins2_gurkha", hudcolor)
end]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_matproxy.lua",[=[
if not matproxy then return end

matproxy.Add({
	name = "TFA_INS2_Scope", -- renamed proxy to avoid breaking SOME SIMILAR MOD on SOME BASE
	init = function(self, mat, values)
		self.RTMaterial = Material("!tfa_rtmaterial")
	end,
	bind = function(self, mat, ent)
		if not self.RTMaterial then
			self.RTMaterial = Material("!tfa_rtmaterial")
		end
		mat:SetTexture("$basetexture", self.RTMaterial:GetTexture("$basetexture"))
	end
})

matproxy.Add({
	name = "TFA_INS2_IronsightVectorResult",
	init = function(self, mat, values)
		self.resultVar = values.resultvar
		self.ResultDefault = Vector(values.resultdefault) -- original overreflective value
		self.ResultZoomed = Vector(values.resultzoomed) * .25
	end,
	bind = function(self, mat, ent)
		local ply = LocalPlayer()
		if IsValid(ply) then
			local wep = ply:GetActiveWeapon()
			if IsValid(wep) and wep.CLIronSightsProgress then
				local newVector = LerpVector(math.Clamp(wep.CLIronSightsProgress, 0, 1), self.ResultDefault, self.ResultZoomed)
				mat:SetVector(self.resultVar, newVector)
			end
		end
	end
})

--[[matproxy.Add({
	name = "ScopeGeometry",
	init = function(self, mat, val)
		self.textureScrollVar = val.texturescrollvar

		self.scopeGeometry = val.scopegeometry
		self.scopeGeometryZoomed = val.scopegeometryzoomed

		self.textureScale = Vector(val.texturescale, val.texturescale, val.texturescale)
		self.textureScaleZoomed = Vector(val.texturescalezoomed, val.texturescalezoomed, val.texturescalezoomed)

		self.parallaxAngleX = val.parallaxanglex
		self.parallaxAngleY = val.parallaxangley

		self.parallaxExponent = val.parallaxexponent
	end,
	bind = function(self, mat, ent)
		local matrix = mat:GetMatrix(self.textureScrollVar)
		local ply = LocalPlayer()
		if matrix and IsValid(ply) then
			local wep = ply:GetActiveWeapon()
			if IsValid(wep) and wep.CLIronSightsProgress then
				local newScale = LerpVector(wep.CLIronSightsProgress, self.textureScale, self.textureScaleZoomed)
				matrix:SetScale(newScale)
				mat:SetMatrix(self.textureScrollVar, matrix)
			end
		end
	end
})]] -- soon i'll figure this out]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_sights_patcher.lua",[=[
TFA.INS2 = TFA.INS2 or {}
TFA.INS2.SightReplacements = TFA.INS2.SightReplacements or {}

local SightReplacements = TFA.INS2.SightReplacements
SightReplacements.Atts = SightReplacements.Atts or {}

hook.Add("TFAAttachmentsLoaded", "INS2PatchNewSights", function()
	table.Empty(SightReplacements.Atts)

	local path = "tfa/ins2_sights/"
	local files, _ = file.Find(path .. "*.lua", "LUA")

	for _, fname in ipairs(files) do
		local SIGHT = {}
	
		local _ENV = {
			SIGHT = SIGHT
		}
	
		setmetatable(_ENV, {
			__index = _G,
			__newindex = function(self, k, v)
				_G[k] = v
			end
		})

		if SERVER then AddCSLuaFile(path .. fname) end

		local id = fname:lower():Replace(".lua", "")

		local sight = CompileFile(path .. fname)
		setfenv(sight, _ENV)
		ProtectedCall(sight)

		if not SIGHT.Base then
			ErrorNoHalt("[TFA INS2] [!] Sight '" .. fname .. "' does not have base attachment ID set\n")
			continue
		end

		if not TFA.Attachments.Atts[SIGHT.Base] then
			ErrorNoHalt("[TFA INS2] [!] Sight '" .. fname .. "' attempts to inherit invalid " .. SIGHT.Base .. " attachment\n")
			continue
		end

		if not SIGHT.BaseElement then
			ErrorNoHalt("[TFA INS2] [!] Sight '" .. fname .. "' must contain base element name (SIGHT.BaseElement)\n")
			continue
		end

		if not SIGHT.ReplacementElement then
			ErrorNoHalt("[TFA INS2] [!] Sight '" .. fname .. "' must contain replacement element name (SIGHT.ReplacementElement)\n")
			continue
		end

		if SIGHT.ReticleData then
			if not SIGHT.ReticleData.material then ErrorNoHalt("[TFA INS2] [!] Sight '" .. fname .. "': 'material' value missing from reticle data\n") SIGHT.ReticleData = nil continue end
			if not SIGHT.ReticleData.dist then ErrorNoHalt("[TFA INS2] [!] Sight '" .. fname .. "': 'dist' value missing from reticle data\n") SIGHT.ReticleData = nil continue end
			if not SIGHT.ReticleData.size then ErrorNoHalt("[TFA INS2] [!] Sight '" .. fname .. "': 'size' value missing from reticle data\n") SIGHT.ReticleData = nil continue end
			if not SIGHT.ReticleData.bone then ErrorNoHalt("[TFA INS2] [!] Sight '" .. fname .. "': 'bone' value missing from reticle data\n") SIGHT.ReticleData = nil continue end
		end

		local ATTACHMENT = table.Copy(TFA.Attachments.Atts[SIGHT.Base])

		ATTACHMENT.ID = id
		ATTACHMENT.Name = SIGHT.Name or ATTACHMENT.Name
		ATTACHMENT.Icon = SIGHT.Icon or ATTACHMENT.Icon
		ATTACHMENT.ShortName = SIGHT.ShortName or ATTACHMENT.ShortName

		local WeaponTable = ATTACHMENT.WeaponTable
		if not WeaponTable then
			ErrorNoHalt(fname .. " inherits attachment with no stats table")
			continue
		end

		local vel, wel = "VElements", "WElements"
		if ATTACHMENT.TFADataVersion and ATTACHMENT.TFADataVersion >= 1 then
			vel, wel = "ViewModelElements", "WorldModelElements"
		end

		local baseName, replName = SIGHT.BaseElement, SIGHT.ReplacementElement

		local VElements = WeaponTable[vel]
		if VElements and VElements[baseName] then
			VElements[replName] = table.Copy(VElements[baseName])
			VElements[baseName] = nil

			if VElements[baseName .. "_lens"] then
				WeaponTable.INS2_SightVElement = replName

				VElements[replName .. "_lens"] = table.Copy(VElements[baseName .. "_lens"])
				VElements[baseName .. "_lens"] = nil
			end
		end

		local WElements = WeaponTable[wel]
		if WElements and WElements[baseName] then
			WElements[replName] = table.Copy(WElements[baseName])
			WElements[baseName] = nil
		end

		TFA.Attachments.Register(id, ATTACHMENT)

		SightReplacements.Atts[SIGHT.Base] = SightReplacements.Atts[SIGHT.Base] or {}
		SightReplacements.Atts[SIGHT.Base][id] = SIGHT
	end
end)

function SightReplacements:PatchAttachment(wep, attTable, attName, attIndex)
	for id, r in pairs(self.Atts[attName] or {}) do
		local vel, wel = "VElements", "WElements"
		if wep.TFADataVersion and wep.TFADataVersion >= 1 then
			vel, wel = "ViewModelElements", "WorldModelElements"
		end

		if r.BaseElement and r.ReplacementElement then
			local baseName, replName = r.BaseElement, r.ReplacementElement

			if r.VElement and wep[vel] then
				local VElements = wep[vel]

				if VElements[baseName] then
					local t = table.Copy(VElements[baseName])

					if not t.model:find(r.VElement[1]) then continue end -- кастомная модель? ПОШЁЛ НАХУЙ
					t.model = t.model:Replace(r.VElement[1], r.VElement[2])
					VElements[replName] = t

					local Reticle

					if CLIENT then
						if r.ReticleData then
							TFA.INS2.AddHoloSightType(replName, r.ReticleData.material, r.ReticleData.dist, r.ReticleData.size, r.ReticleData.bone)
						end

						Reticle = TFA.INS2.GetHoloSightReticle(replName) or TFA.INS2.GetHoloSightReticle(baseName, replName)
					end

					VElements[replName .. "_lens"] = Reticle
				end
			end
		
			if r.WElement and wep[wel] then
				local WElements = wep[wel] or {}
		
				if WElements[baseName] then
					local t = table.Copy(WElements[baseName])
					t.model = t.model:Replace(r.WElement[1], r.WElement[2])
					WElements[replName] = t
				end
			end

			if not table.HasValue(attTable, id) then
				table.insert(attTable, attIndex, id)
			end
		end
	end
end

hook.Add("PreRegisterSWEP", "TFA_INS2_PatchSights", function(SWEP, ClassName)
	if not SWEP.Attachments and not (SWEP.VElements or SWEP.ViewModelElements) then return end

	for k, v in pairs(SWEP.Attachments or {}) do
		local selN

		if v.sel then
			if isnumber(v.sel) and v.sel >= 0 then
				selN = v.atts[v.sel]
			elseif isstring(v.sel) then
				selN = v.sel
			end
		end

		for l, b in pairs(v.atts or {}) do
			if SightReplacements.Atts[b] then
				SightReplacements:PatchAttachment(SWEP, v.atts, b, l)
			end
		end

		if selN then
			for n, m in pairs(v.atts) do
				if m == selN then
					v.sel = n
				end
			end
		end
	end
end)]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_sounds.lua",[=[
TFA.INS2 = TFA.INS2 or {}
local pref, path

-- Universal
pref, path = "TFA_INS2.", "weapons/ins2/uni/"
TFA.AddWeaponSound(pref .. "PistolDraw", {path .. "uni_pistol_draw_01.wav", path .. "uni_pistol_draw_02.wav", path .. "uni_pistol_draw_03.wav" } ) --, "weapons/ins2/uni/bash1.wav"})
TFA.AddWeaponSound(pref .. "PistolHolster", path .. "uni_pistol_holster.wav")
TFA.AddWeaponSound(pref .. "Draw", {path .. "uni_weapon_draw_01.wav", path .. "uni_weapon_draw_02.wav", path .. "uni_weapon_draw_03.wav" } ) --, "weapons/ins2/uni/bash1.wav"})
TFA.AddWeaponSound(pref .. "Holster", path .. "uni_weapon_holster.wav")

TFA.AddWeaponSound(pref .. "IronIn", {path .. "uni_ads_in_01.wav", path .. "uni_ads_in_02.wav", path .. "uni_ads_in_03.wav", path .. "uni_ads_in_04.wav", path .. "uni_ads_in_05.wav", path .. "uni_ads_in_06.wav" } )
TFA.AddWeaponSound(pref .. "IronOut", path .. "uni_ads_out_01.wav")
TFA.AddWeaponSound(pref .. "LeanIn", {path .. "uni_lean_in_01.wav", path .. "uni_lean_in_02.wav", path .. "uni_lean_in_03.wav", path .. "uni_lean_in_04.wav" } )

TFA.AddWeaponSound(pref .. "GLBeginReload", {path .. "uni_gl_beginreload_01.wav", path .. "uni_gl_beginreload_02.wav", path .. "uni_gl_beginreload_03.wav" } )

TFA.AddSound(pref .. "BipodSwivel", CHAN_STATIC, 0.35, 75, 100, {path .. "uni_bipod_swivel_01.wav", path .. "uni_bipod_swivel_02.wav", path .. "uni_bipod_swivel_03.wav", path .. "uni_bipod_swivel_04.wav", path .. "uni_bipod_swivel_05.wav"})

-- Flashlight
path = "weapons/ins2/player/"
TFA.AddSound(pref .. "FlashlightOn", CHAN_ITEM, 0.2, 75, 100, path .. "flashlight_on.wav")
TFA.AddSound(pref .. "FlashlightOff", CHAN_ITEM, 0.2, 75, 100, path .. "flashlight_off.wav")

-- GP30
pref, path = "TFA_INS2_GP30.", "weapons/ins2/gp30/"
TFA.AddFireSound(pref .. "1", path .. "gp30_fp.wav", true, ")" )
TFA.AddWeaponSound(pref .. "Deselect", path .. "handling/gp30_deselect.wav" )
TFA.AddWeaponSound(pref .. "Select", path .. "handling/gp30_select.wav" )
TFA.AddWeaponSound(pref .. "GrenadeIn", { path .. "handling/gp30_insertgrenade_01.wav", path .. "handling/gp30_insertgrenade_02.wav" } )
TFA.AddWeaponSound(pref .. "GrenadeInClick", path .. "handling/gp30_insertgrenade_click.wav" )
TFA.AddWeaponSound(pref .. "Empty", path .. "handling/gp30_empty.wav" )

-- M203
pref, path = "TFA_INS2_M203.", "weapons/ins2/m203/"
TFA.AddFireSound(pref .. "1", path .. "m203_fp.wav", true, ")")
TFA.AddWeaponSound(pref .. "Deselect", path .. "handling/m203_deselect.wav")
TFA.AddWeaponSound(pref .. "Select", path .. "handling/m203_select.wav")
TFA.AddWeaponSound(pref .. "Empty", path .. "handling/m203_empty.wav")
TFA.AddWeaponSound(pref .. "GrenadeIn", {path .. "handling/m203_insertgrenade_01.wav", path .. "handling/m203_insertgrenade_02.wav"})
TFA.AddWeaponSound(pref .. "CloseBarrel", path .. "handling/m203_closebarrel.wav")
TFA.AddWeaponSound(pref .. "OpenBarrel", path .. "handling/m203_openbarrel.wav")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/ins2_spas12_bri.lua",[=[
local path = "weapons/tfa_ins2/spas12/"

TFA.AddFireSound("TFA_INS2_SPAS12.1", path .. "fire.wav", true, ")" )
TFA.AddFireSound("TFA_INS2_SPAS12.2", path .. "m590_suppressed_fp.wav", true, ")" )
TFA.AddWeaponSound("TFA_INS2_SPAS12.Draw", { path .. "uni_weapon_draw_01.wav", path .. "uni_weapon_draw_02.wav", path .. "uni_weapon_draw_03.wav" } ) --, path .. "bash1.wav"})
TFA.AddWeaponSound("TFA_INS2_SPAS12.Holster", path .. "uni_weapon_holster.wav")
TFA.AddWeaponSound("TFA_INS2_SPAS12.Boltback", path .. "PumpBack.wav")
TFA.AddWeaponSound("TFA_INS2_SPAS12.Boltrelease", path .. "PumpForward.wav")
TFA.AddWeaponSound("TFA_INS2_SPAS12.ShellInsert", { path .. "insertshell-1.wav", path .. "insertshell-2.wav", path .. "insertshell-3.wav" } )
TFA.AddWeaponSound("TFA_INS2_SPAS12.ShellInsertSingle", { path .. "insertshell-1.wav", path .. "insertshell-2.wav", path .. "insertshell-3.wav" } )
TFA.AddWeaponSound("TFA_INS2_SPAS12.Empty", path .. "m590_empty.wav")

TFA.AddWeaponSound("TFA_INS2_SPAS12.IronIn", {path .. "uni_ads_in_01.wav", path .. "uni_ads_in_02.wav", path .. "uni_ads_in_03.wav", path .. "uni_ads_in_04.wav", path .. "uni_ads_in_05.wav", path .. "uni_ads_in_06.wav" } )
TFA.AddWeaponSound("TFA_INS2_SPAS12.IronOut", path .. "uni_ads_out_01.wav")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_cod_accuracy_international_l115a3.lua",[=[
local path = "weapons/l115a3/"
local pref = "TFA_CUSTOMS.L115A3"

TFA.AddFireSound(pref .. ".Fire", path .. "fire.wav", true, ")")
TFA.AddFireSound( pref .. ".Fire_Suppressed", { path .. "fire_suppressed.wav" })

TFA.AddWeaponSound( pref .. ".Draw", path .. "deploy.wav")

TFA.AddWeaponSound( pref .. ".Boltback", path .. "boltpull.wav" )
TFA.AddWeaponSound( pref .. ".Boltrelease", path .. "boltpush.wav" )
TFA.AddWeaponSound( pref .. ".Boltup", path .. "boltup.wav" )
TFA.AddWeaponSound( pref .. ".Boltdown", path .. "boltdown.wav" )

TFA.AddWeaponSound( pref .. ".Cloth", path .. "cloth.wav" )

--TFA.AddWeaponSound( pref .. ".Magrelease", path .. "magout.wav" )
TFA.AddWeaponSound( pref .. ".Magout", path .. "magout_2.wav" )
TFA.AddWeaponSound( pref .. ".Magin1", path .. "magin_5.wav" )
--TFA.AddWeaponSound( pref .. ".Magin2", path .. "magin_.wav" )]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_eft_glock17.lua",[=[
local path = "weapons/glock/"
local pref = "TFA_EFT.GLOCK17"

TFA.AddFireSound(pref .. ".1", path .. "glock17_close.wav", false, ")")
TFA.AddFireSound(pref .. ".2", path .. "glock17_close_silenced.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Empty", "weapons/glock/ak74_trigger_hammer.wav")
TFA.AddWeaponSound(pref .. ".Boltback", "weapons/glock/fiveseven_slider_in_fast.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", "weapons/glock/fiveseven_slider_out_fast.wav")
TFA.AddWeaponSound(pref .. ".Magout", "weapons/glock/fiveseven_mag_out.wav")
TFA.AddWeaponSound(pref .. ".Magin", "weapons/glock/fiveseven_mag_in.wav")
TFA.AddWeaponSound(pref .. ".Maghit", "weapons/glock/fiveseven_mag_rattle.wav")
TFA.AddWeaponSound(pref .. ".Firemode", "weapons/glock/fiveseven_mag_releasebutton.wav")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_ins2_ak103.lua",[=[
local path = "/weapons/ak103/"
local pref = "TFA_INS2.AK103"

TFA.AddFireSound(pref .. ".Fire", {path .. "fire.wav"}, true, ")")
TFA.AddFireSound(pref .. ".Fire_Suppressed", {path .. "fire_suppressed.wav"})

TFA.AddWeaponSound(pref .. ".Empty", path .. "empty.wav")

TFA.AddWeaponSound(pref .. ".Magout", path .. "magout.wav")
TFA.AddWeaponSound(pref .. ".MagoutRattle", path .. "MagoutRattle.wav")
TFA.AddWeaponSound(pref .. ".Magrelease", path .. "magrelease.wav")

TFA.AddWeaponSound(pref .. ".Magin", path .. "magin.wav")
TFA.AddWeaponSound(pref .. ".Rattle", path .. "Rattle.wav")

TFA.AddWeaponSound(pref .. ".Boltback", path .. "boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "boltrelease.wav")

TFA.AddWeaponSound(pref .. ".ROF", path .. "rof.wav")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_ins2_remington_m24_sws.lua",[=[
local path = "weapons/m24sws/"
local pref = "TFA_INS2.M24SWS"

TFA.AddFireSound(pref .. ".Fire", path .. "m24_shoot_default.wav", true, ")")
TFA.AddFireSound( pref .. ".Fire_Suppressed", { path .. "m24_shoot_suppressed.wav" })

TFA.AddWeaponSound( pref .. ".Boltback", path .. "m24_bolt_back.wav" )
TFA.AddWeaponSound( pref .. ".Boltrelease", path .. "m24_boltrelease.wav" )
TFA.AddWeaponSound( pref .. ".Boltforward", path .. "m24_bolt_forward.wav" )
TFA.AddWeaponSound( pref .. ".Boltlatch", path .. "m24_bolt_up.wav" )
TFA.AddWeaponSound( pref .. ".Roundin", { path .. "m24_bulletin_1.wav", path .. "m24_bulletin_2.wav", path .. "m24_bulletin_3.wav", path .. "m24_bulletin_4.wav" } )
TFA.AddWeaponSound( pref .. ".Empty", path .. "m24_empty.wav")
TFA.AddWeaponSound( pref .. ".Draw", path .. "m24_deploy.wav")
]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_ins2_remington_m870.lua",[=[
local path = "/weapons/remington_870/"
local pref = "TFA_INS2.Remington_870"

TFA.AddFireSound(pref .. ".Fire", {path .. "870_shoot_1.wav", path .. "870_shoot_2.wav", path .. "870_shoot_3.wav"}, true, ")")
TFA.AddFireSound(pref .. ".Fire_Suppressed", {path .. "870_suppressed_1.wav", path .. "870_suppressed_2.wav", path .. "870_suppressed_3.wav"})

TFA.AddWeaponSound(pref .. ".Draw", path .. "870_draw.wav")

TFA.AddWeaponSound(pref .. ".Boltback", path .. "870_pumpback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "870_pumpforward.wav")
TFA.AddWeaponSound(pref .. ".Empty", path .. "870_empty.wav")
TFA.AddWeaponSound(pref .. ".ShellInsert", {path .. "870_insertshell_1.wav", path .. "870_insertshell_2.wav", path .. "870_insertshell_3.wav"})
TFA.AddWeaponSound(pref .. ".ShellInsertSingle", {path .. "870_shell_in_1.wav", path .. "870_shell_in_2.wav", path .. "870_shell_in_3.wav"})

--[[
TFA.AddFireSound(pref .. ".Fire", {path .. "m870_1.wav"})

sound.Add({
name = "M870_ECHO_OUTDOORS",
channel = CHAN_WEAPON,
volume = 1.0,
level = 1000,
pitch = { 95, 105 },
sound = {"/weapons/remington_870/m870_open_echo.wav"}
})

sound.Add({
name = "M870_ECHO_INDOORS",
channel = CHAN_WEAPON,
volume = 1.0,
level = 1000,
pitch = { 100 },
sound = {"/weapons/remington_870/m870_indoor_echo.wav"}
})
--]]
]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_ins2_scar_h_ssr.lua",[=[
local path = "/weapons/scar_ssr/"
local pref = "TFA_INS2.SCAR_SSR"

TFA.AddFireSound(pref .. ".Fire", path .. "fire.wav", true, ")")
TFA.AddFireSound(pref .. ".Fire_Suppressed", path .. "fire_suppressed.wav", false, ")")

TFA.AddWeaponSound(pref .. ".Boltback", path .. "boltback.wav")
TFA.AddWeaponSound(pref .. ".Bolttake", path .. "bolttake.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "boltrelease.wav")
TFA.AddWeaponSound(pref .. ".Boltslap", path .. "boltback.wav")
TFA.AddWeaponSound(pref .. ".Empty", path .. "empty.wav")
TFA.AddWeaponSound(pref .. ".Magrelease", path .. "magrelease.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "magout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "magin.wav")
TFA.AddWeaponSound(pref .. ".Rattle", path .. "rattle.wav")
TFA.AddWeaponSound(pref .. ".ROF", path .. "fireselect.wav")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_ins2_warface_amp_dsr1_nikke_d_sounds.lua",[=[
local hudcolor = Color(255, 80, 0, 191)
local path = "weapons/warface_amp_dsr1/"
local pref = "TFA_INS2.Warface_AMP_DSR1"


TFA.AddFireSound("TFA_INS2.nikke_d_fp.1", "weapons/warface_amp_dsr1/dsr1_d_fp2_l2.wav", true, ")" )


sound.Add( {
    name = "TFA_INS2.nikke_d_sp.1",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 75,
	pitch = { 100 },
    sound = "weapons/warface_amp_dsr1/dsr1_d_suppressed_fp.wav"
} )

TFA.AddWeaponSound( pref .. ".BoltRelease", path .. "dsr1_boltforward.wav" )
TFA.AddWeaponSound( pref .. ".Boltback", path .. "dsr1_boltback.wav" )
TFA.AddWeaponSound( pref .. ".Boltforward", path .. "dsr1_boltup.wav" )
TFA.AddWeaponSound( pref .. ".BoltLatch", path .. "dsr1_boltdown.wav" )

TFA.AddWeaponSound( pref .. ".Magrelease", path .. "dsr1_magrelease.wav" )
TFA.AddWeaponSound( pref .. ".Magout", path .. "dsr1_clipout.wav" )
TFA.AddWeaponSound( pref .. ".Magin", path .. "dsr1_clipin.wav" )

TFA.AddWeaponSound( pref .. ".Empty", path .. "dsr1_empty.wav" )


if killicon and killicon.Add then
	killicon.Add("tfa_ins2_warface_amp_dsr1_nikke_d", "vgui/killicons/tfa_ins2_warface_amp_dsr1", hudcolor)
end]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_ins2_warface_cheytac_m200.lua",[=[
local path = "weapons/cheytac_m200/"
local pref = "TFA_INS2.Warface_Cheytac_M200"

TFA.AddFireSound(pref .. ".Fire", {path .. "m200_shoot.wav" }, true, ")")
TFA.AddFireSound( pref .. ".Fire_Suppressed", { path .. "m200_suppressed.wav" })

TFA.AddWeaponSound( pref .. ".draw", path .. "m200_draw.wav" )

TFA.AddWeaponSound( pref .. ".BoltRelease", path .. "m200_boltforward.wav" )
TFA.AddWeaponSound( pref .. ".Boltback", path .. "m200_boltback.wav" )
TFA.AddWeaponSound( pref .. ".Boltforward", path .. "m200_boltup.wav" )
TFA.AddWeaponSound( pref .. ".BoltLatch", path .. "m200_boltdown.wav" )

TFA.AddWeaponSound( pref .. ".Magrelease", path .. "m200_magrelease.wav" )
TFA.AddWeaponSound( pref .. ".Magout", path .. "m200_clipout.wav" )
TFA.AddWeaponSound( pref .. ".Magin", path .. "m200_clipin.wav" )

TFA.AddWeaponSound( pref .. ".Empty", path .. "m200_empty.wav" )]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_ins2_wpns_ak74_firesounds.lua",[=[

--------------
--[ AC-552 ]--
--------------
TFA.AddFireSound("TFA_INS2_AK74IZH.Fire", "tfa_ins2_wpns/TFA_INS2_AK74IZH/Fire.wav", true, ")")
TFA.AddFireSound("TFA_INS2_AK74IZH.Silenced", "tfa_ins2_wpns/TFA_INS2_AK74IZH/Silenced.wav", false, ")")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_ins2_wpns_mp5k_firesounds.lua",[=[

TFA.AddFireSound("TFA_INS2_HKMP5KPDW.Fire", "tfa_ins2_wpns/TFA_INS2_HKMP5KPDW/Fire.wav", true, ")")
TFA.AddFireSound("TFA_INS2_HKMP5KPDW.Silenced", "tfa_ins2_wpns/TFA_INS2_HKMP5KPDW/Silenced.wav", false, ")")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_ins2_wpns_steyrmp40_firesounds.lua",[=[

--------------
--[ AC-552 ]--
--------------
TFA.AddFireSound("TFA_INS2_STEYRMP40.Fire", "tfa_ins2_wpns/TFA_INS2_STEYRMP40/Fire.wav", true, ")")
TFA.AddFireSound("TFA_INS2_STEYRMP40.Silenced", "tfa_ins2_wpns/TFA_INS2_STEYRMP40/Silenced.wav", false, ")")]=])
A("addons/sunseteasy_armes/lua/","tfa/external/tfa_nmrih_hooks.lua",[=[
TFA.AddStatus( "NMRIH_MELEE_SWING" )
TFA.AddStatus( "NMRIH_MELEE_CHARGE_START" )
TFA.AddStatus( "NMRIH_MELEE_CHARGE_LOOP" )
TFA.AddStatus( "NMRIH_MELEE_CHARGE_END" )
TFA.AddStatus( "NMRIH_MELEE_MOTOR_START" )
TFA.AddStatus( "NMRIH_MELEE_MOTOR_LOOP" )
TFA.AddStatus( "NMRIH_MELEE_MOTOR_ATTACK" )
TFA.AddStatus( "NMRIH_MELEE_MOTOR_END" )

local swing_threshold = 0.3

hook.Remove("KeyPress","TFANMRIH_M") -- la fonction etait vide

local function M_RELEASE(plyv, key)
	if key ~= IN_ATTACK then return end -- les autres touches ne faisaient rien
	local wep = plyv:GetActiveWeapon()
	if not ( IsValid(wep) and wep.TFA_NMRIH_MELEE  ) then return end
	if wep:GetStatus() == TFA.Enum.STATUS_IDLE then
		if key == IN_ATTACK and CurTime() <= ( plyv.LastNMRIMSwing or CurTime() ) + swing_threshold then
			plyv.LastNMRIMSwing = nil
			plyv.HasTFANMRIMSwing = false
			plyv:GetActiveWeapon():PrimaryAttack( true, false )
		end
	elseif wep:GetStatus() == TFA.Enum.STATUS_NMRIH_MELEE_CHARGING then
		--wep:SwingHard()
	end
end

hook.Add("KeyRelease","TFANMRIH_M",M_RELEASE)

local function M_TIME(plyv)
	-- SUNSET PERF 21/12/2026 : ne sert que pendant une attaque (avant : l'arme de chaque joueur lue a chaque tick)
	if not plyv:KeyDown(IN_ATTACK) then return end
	local wep = plyv:GetActiveWeapon()
	if not ( IsValid(wep) and wep.TFA_NMRIH_MELEE and wep:GetStatus() == TFA.Enum.STATUS_IDLE ) then return end
	if plyv.HasTFANMRIMSwing then return end
	if plyv:KeyDown(IN_ATTACK) then
		if plyv.LastNMRIMSwing == nil then
			plyv.HasTFANMRIMSwing = false
			plyv.LastNMRIMSwing = CurTime()
		elseif CurTime() > ( plyv.LastNMRIMSwing or CurTime() ) + swing_threshold and IsValid(wep) and wep.IsTFAWeapon then
			plyv.HasTFANMRIMSwing = true
			plyv:GetActiveWeapon():PrimaryAttack( true, true )
			plyv.LastNMRIMSwing = CurTime()
		end
	end
end

hook.Add("PlayerTick","TFANMRIH_M",M_TIME)

local function M_SPAWN(plyv)
	plyv.LastNMRIMSwing = nil
	plyv.HasTFANMRIMSwing = false
end

hook.Add("PlayerSpawn","TFANMRIH_M",M_SPAWN)]=])
A("addons/sunseteasy_armes/lua/","tfa/external/usp_noel.lua",[=[
-- USP "Noel" : sons de l'USP Match ([TFA][AT] USP Match), copies dans sound/weapons/usp_noel/
local path = "weapons/usp_noel/"
local pref = "TFA_NOEL_USP"

-- tirs
local function AjouterTir(nom, fichier, niveau)
	sound.Add({name = pref .. "." .. nom, channel = CHAN_WEAPON, level = niveau, pitch = 100, sound = ")" .. path .. fichier})
end
AjouterTir("Pew", "m45_fp.wav", 140)
AjouterTir("Pew_Silenced", "m45_suppressed_fp.wav", 120)

-- manipulation : noms appeles par les animations du modele (c_usp_noel.mdl), enregistres ici
-- seulement si l'addon USP d'origine (ou une autre arme FML) ne les a pas deja definis
local manip = {
	["Weapon_MP9_FML.Out"] = "tmp_out.wav",
	["Weapon_MP9_FML.Out2"] = "tmp_out2.wav",
	["Weapon_MP9_FML.In"] = "tmp_clipin1.wav",
	["Weapon_MP9_FML.In1"] = "tmp_clipin1.wav",
	["Weapon_MP9_FML.In2"] = "tmp_clipin2.wav",
	["Weapon_MP9_FML.Lift"] = "tmp_cliplift.wav",
	["Weapon_MP9_FML.Bolt1"] = "tmp_bolt1.wav",
	["Weapon_MP9_FML.Bolt2"] = "tmp_bolt2.wav",
	["Weapon_MP9_FML.Draw"] = "tmp_deploy.wav",
	["M4A1.Draw"] = "tmp_deploy.wav",
	["Weapon_G36C_FML.Handle"] = "tmp_cliplift.wav"
}
for nom, fichier in pairs(manip) do
	if not sound.GetProperties(nom) then TFA.AddWeaponSound(nom, path .. fichier) end
end
]=])

