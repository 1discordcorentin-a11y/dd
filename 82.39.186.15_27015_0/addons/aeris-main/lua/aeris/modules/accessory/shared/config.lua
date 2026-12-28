-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/accessory/shared/config.lua
Aeris.ACC.Config = Aeris.ACC.Config or {}

Aeris.ACC.Config.MaxAccessories = 5
Aeris.ACC.Config.MaxPosOffset = 50
Aeris.ACC.Config.MaxSizeOffset = 2

Aeris.ACC.Config.Bones = {
    [1] = {
        name = "Tête",
        bone = "ValveBiped.Bip01_Head1",
    },
    [2] = {
        name = "Épaule droite",
        bone = "ValveBiped.Bip01_R_Clavicle",
    },
    [3] = {
        name = "Épaule gauche",
        bone = "ValveBiped.Bip01_L_Clavicle",
    },
    [4] = {
        name = "Poitrine",
        bone = "ValveBiped.Bip01_Spine2",
    },
    [5] = {
        name = "Main droite",
        bone = "ValveBiped.Bip01_R_Hand",
    },
    [6] = {
        name = "Main gauche",
        bone = "ValveBiped.Bip01_L_Hand",
    },
    [7] = {
        name = "Hanche droite",
        bone = "ValveBiped.Bip01_R_Thigh",
    },
    [8] = {
        name = "Hanche gauche",
        bone = "ValveBiped.Bip01_L_Thigh",
    },
    [9] = {
        name = "Pied droit",
        bone = "ValveBiped.Bip01_R_Foot",
    },
    [10] = {
        name = "Pied gauche",
        bone = "ValveBiped.Bip01_L_Foot",
    },
}

function Aeris.ACC:GetBoneIndex(sBoneName)
    for i, tBone in ipairs(Aeris.ACC.Config.Bones) do
        if tBone.bone == sBoneName then
            return i
        end
    end
    return 1
end

Aeris.ACC.Config.Accessories = {
	["beach_hat"] = {
		name = "Chapeau de plage",
		model = "models/aeris/accessoire/beach_hat/beach_hat.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["active_bag"] = {
		name = "Sac actif",
		model = "models/aeris/accessoire/active_bag/active_bag.mdl"
	},
	["athletics_cap"] = {
		name = "Casquette athlétique",
		model = "models/aeris/accessoire/athletics_cap/athletics_cap.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["casual_hat"] = {
		name = "Chapeau décontracté",
		model = "models/aeris/accessoire/casual_hat/casual_hat.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["chapeau"] = {
		name = "Chapeau",
		model = "models/aeris/accessoire/chapeau/chapeau.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["corbeau_glass"] = {
		name = "Lunettes Corbeau",
		model = "models/aeris/accessoire/corbeau_glass/corbeau_glass.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["joliflor"] = {
		name = "Joliflor",
		model = "models/aeris/swsh/joliflor.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["kommoo_cap"] = {
		name = "Casquette Kommo-o",
		model = "models/aeris/accessoire/kommoo_cap/kommoo_cap.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["leather_backpack"] = {
		name = "Sac à dos en cuir",
		model = "models/aeris/accessoire/leather_backpack/leather_backpack.mdl"
	},
	["lurantis_cap"] = {
		name = "Casquette Lurantis",
		model = "models/aeris/accessoire/lurantis_cap/lurantis_cap.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["messenger_bag"] = {
		name = "Sac messager",
		model = "models/aeris/accessoire/messenger_bag/messenger_bag.mdl"
	},
	["noel_hat_2"] = {
		name = "Bonnet de Noël",
		model = "models/aeris/accessoire/noel_hat_2/noel_hat_2.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["nurse_joy_cap"] = {
		name = "Casquette Infirmière Joy",
		model = "models/aeris/accessoire/nurse_joy_cap/nurse_joy_cap.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["nylon_backpack"] = {
		name = "Sac à dos nylon",
		model = "models/aeris/accessoire/nylon_backpack/nylon_backpack.mdl"
	},
	["nylon_shoulder_bag"] = {
		name = "Sac bandoulière nylon",
		model = "models/aeris/accessoire/nylon_shoulder_bag/nylon_shoulder_bag.mdl"
	},
	["pikachapeau"] = {
		name = "Pikachapeau",
		model = "models/aeris/accessoire/pikachapeau/pikachapeau.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["ruffled_shoulder_bag"] = {
		name = "Sac bandoulière à volants",
		model = "models/aeris/accessoire/ruffled_shoulder_bag/ruffled_shoulder_bag.mdl"
	},
	["satchel_bag"] = {
		name = "Sacoche",
		model = "models/aeris/accessoire/satchel_bag/satchel_bag.mdl"
	},
	["scout_pack"] = {
		name = "Sac scout",
		model = "models/aeris/accessoire/scout_pack/scout_pack.mdl"
	},
	["sports_cap"] = {
		name = "Casquette de sport",
		model = "models/aeris/accessoire/sports_cap/sports_cap.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["sporty_backpack"] = {
		name = "Sac à dos sport",
		model = "models/aeris/accessoire/sporty_backpack/sporty_backpack.mdl"
	},
	["sporty_bag"] = {
		name = "Sac sport",
		model = "models/aeris/accessoire/sporty_bag/sporty_bag.mdl"
	},
	["streets_cap"] = {
		name = "Casquette street",
		model = "models/aeris/accessoire/streets_cap/streets_cap.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["triby_hat"] = {
		name = "Chapeau trilby",
		model = "models/aeris/accessoire/triby_hat/triby_hat.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["vacation_bag"] = {
		name = "Sac de vacances",
		model = "models/aeris/accessoire/vacation_bag/vacation_bag.mdl"
	},
	["vacation_hat"] = {
		name = "Chapeau de vacances",
		model = "models/aeris/accessoire/vacation_hat/vacation_hat.mdl",
		base_config = {
			bone = "ValveBiped.Bip01_Head1"
		}
	},
	["lys_chaine_pourpre"] = {
		name = "Chaîne pourpre",
		model = "models/aeris/accessoire/chaine_pourpre/chaine_pourpre.mdl"
	},
	["doll_azurill"] = {
		name = "Poupée Azurill",
		model = "models/aeris/accessoire/doll_azurill/doll_azurill.mdl"
	},
	["doll_hericendre"] = {
		name = "Poupée Héricendre",
		model = "models/aeris/accessoire/doll_hericendre/doll_hericendre.mdl"
	},
	["doll_mutyuu"] = {
		name = "Poupée Smoochum",
		model = "models/aeris/accessoire/doll_mutyuu/doll_mutyuu.mdl"
	},
	["doll_pika"] = {
		name = "Poupée Pikachu",
		model = "models/aeris/accessoire/doll_pika/doll_pika.mdl"
	},
	["doll_rondoudou"] = {
		name = "Poupée Rondoudou",
		model = "models/aeris/accessoire/doll_rondoudou/doll_rondoudou.mdl"
	},
	["doll_ronflex"] = {
		name = "Poupée Ronflex",
		model = "models/aeris/accessoire/doll_ronflex/doll_ronflex.mdl"
	},
	["doll_skitty"] = {
		name = "Poupée Skitty",
		model = "models/aeris/accessoire/doll_skitty/doll_skitty.mdl"
	},
	["doll_tortank"] = {
		name = "Poupée Tortank",
		model = "models/aeris/accessoire/doll_tortank/doll_tortank.mdl"
	},
	["doll_dracofeu"] = {
		name = "Poupée Dracaufeu",
		model = "models/aeris/accessoire/doll_dracofeu/doll_dracofeu.mdl"
	}
}

Aeris.ACC.Config.BagAccessories = {
	active_bag = true,
	leather_backpack = true,
	messenger_bag = true,
	nylon_backpack = true,
	nylon_shoulder_bag = true,
	ruffled_shoulder_bag = true,
	satchel_bag = true,
	scout_pack = true,
	sporty_backpack = true,
	sporty_bag = true,
	vacation_bag = true,
}

Aeris.ACC.Config.Belt = {
	radius = 1.5,
	outside = 0.6,
	height = 0.18,
	angles = {30, -30, 54, -54, 78},
	distance = 800,
}

Aeris.ACC.Config.InventoryBag = {
	model = "models/aeris/accessoire/leather_backpack/leather_backpack.mdl",
	skin = 4,
	bone = "ValveBiped.Bip01_Spine2",
	ang = Angle(-90, 180, 0),
	shape = {back = 5, strap = -2.9, top = 23},
	width = 0.145,
	height = 0.078,
	shoulder = 0.62,
	maxDepth = 1.4,
	maxBack = 2.3,
	models = {
		["models/aeris/dresseur/custom/zinnia.mdl"] = {pos = Vector(-10, -3, 0), scale = Vector(0.75, 0.75, 0.75)}
	}
}

