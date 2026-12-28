-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-inventory.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Aeris")

command.new("giveitem")
    :SetPermission("giveitem", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("text", {
        hint = "classname",
        check = function(input)
            return Aeris and Aeris.Items and Aeris.Items[input] ~= nil
        end,
    })
    :AddArg("number", {
        hint = "count",
        optional = true,
        default = 1,
        min = 1,
        max = 10000,
        round = true,
    })

    :Help("Donne un item à un joueur.")

    :OnExecute(function(ply, targets, sClass, iCount)
        local target = targets[1]
        if not IsValid(target) then return end

        iCount = iCount or 1

        if not Aeris.Inventory or not Aeris.Inventory.AddItem then
            return ply:sam_send_message("Système inventaire indisponible.")
        end

        local tDef = Aeris.Items[sClass]
        local sName = tDef and tDef.name or sClass

        if not Aeris.Inventory:AddItem(target, sClass, iCount) then
            return ply:sam_send_message("Impossible d'ajouter l'item (perso non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a donné {V}x {V_3} à {T}.", {
            A = ply,
            T = targets,
            V = iCount,
            V_2 = sClass,
            V_3 = sName,
        })
    end)
:End()

command.new("removeitem")
    :SetPermission("removeitem", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("text", {
        hint = "classname",
        check = function(input)
            return Aeris and Aeris.Items and Aeris.Items[input] ~= nil
        end,
    })
    :AddArg("number", {
        hint = "count",
        optional = true,
        default = 1,
        min = 1,
        max = 10000,
        round = true,
    })

    :Help("Retire un item à un joueur.")

    :OnExecute(function(ply, targets, sClass, iCount)
        local target = targets[1]
        if not IsValid(target) then return end

        iCount = iCount or 1

        if not Aeris.Inventory or not Aeris.Inventory.RemoveClass then
            return ply:sam_send_message("Système inventaire indisponible.")
        end

        local tDef = Aeris.Items[sClass]
        local sName = tDef and tDef.name or sClass

        if not Aeris.Inventory:RemoveClass(target, sClass, iCount) then
            return ply:sam_send_message("Impossible de retirer l'item (quantité insuffisante ou perso non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a retiré {V}x {V_3} à {T}.", {
            A = ply,
            T = targets,
            V = iCount,
            V_2 = sClass,
            V_3 = sName,
        })
    end)
:End()

command.new("lookinventory")
	:SetPermission("lookinventory", "moderateur")

	:AddArg("player", {single_target = true})

	:Help("Affiche l'inventaire d'un joueur, en lecture seule (staff).")

	:OnExecute(function(ply, targets)
		local target = targets[1]
		if not IsValid(ply) or not IsValid(target) then return end

		if not Aeris.Inventory:SendLook(ply, target) then
			ply:sam_send_message("Inventaire indisponible (réservé au staff, ou perso non chargé).")
		end
	end)
:End()

