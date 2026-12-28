-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-shop.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Aeris")

command.new("adddiamonds")
    :SetPermission("adddiamonds", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 1000000,
        round = true,
    })

    :Help("Ajoute des diamants à un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Shop or not Aeris.Shop.AddDiamonds then
            return ply:sam_send_message("Système boutique indisponible.")
        end

        if not Aeris.Shop:AddDiamonds(target, iAmount) then
            return ply:sam_send_message("Impossible d'ajouter des diamants.")
        end

        sam.player.send_message(nil, "{A} a ajouté {V} diamant(s) à {T}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("removediamonds")
    :SetPermission("removediamonds", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 1000000,
        round = true,
    })

    :Help("Retire des diamants à un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Shop or not Aeris.Shop.RemoveDiamonds then
            return ply:sam_send_message("Système boutique indisponible.")
        end

        Aeris.Shop:RemoveDiamonds(target, iAmount, function(bOk)
            if not bOk then
                return ply:sam_send_message("Impossible de retirer des diamants (solde insuffisant ?).")
            end

            sam.player.send_message(nil, "{A} a retiré {V} diamant(s) à {T}.", {
                A = ply,
                T = targets,
                V = iAmount,
            })
        end)
    end)
:End()

command.new("setdiamonds")
    :SetPermission("setdiamonds", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 0,
        max = 1000000,
        round = true,
    })

    :Help("Définit les diamants d'un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Shop or not Aeris.Shop.SetDiamonds then
            return ply:sam_send_message("Système boutique indisponible.")
        end

        if not Aeris.Shop:SetDiamonds(target, iAmount) then
            return ply:sam_send_message("Impossible de définir les diamants.")
        end

        sam.player.send_message(nil, "{A} a défini les diamants de {T} à {V}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("givealldiamonds")
	:SetPermission("givealldiamonds", "superadmin")

	:AddArg("number", {
		hint = "amount",
		min = 1,
		max = 1000000,
		round = true
	})

	:Help("Donne des diamants à tous les joueurs connectés.")

	:OnExecute(function(ply, iAmount)
		if not Aeris.Shop or not Aeris.Shop.AddDiamonds then
			return ply:sam_send_message("Système boutique indisponible.")
		end

		local iCount = 0
		for _, target in player.Iterator() do
			if target:IsBot() then continue end

			if Aeris.Shop:AddDiamonds(target, iAmount) then
				iCount = iCount + 1
			end
		end

		sam.player.send_message(nil, "{A} a donné {V} diamant(s) à {V_2} joueur(s).", {
			A = ply,
			V = iAmount,
			V_2 = iCount
		})
	end)
:End()

