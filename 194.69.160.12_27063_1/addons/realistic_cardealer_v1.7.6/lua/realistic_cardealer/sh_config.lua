-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/realistic_cardealer/sh_config.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

RCD = RCD or {}

--[[ Which rank can have access to the admin configuration ]]
RCD.AdminRank = {
    ["superadmin"] = true,
    ["developpeur"] = false, -- 11/11 : gestion réservée aux superadmins
    ["super_admin"] = false,
    ["admin"] = false,
}

--[[ LBDH (11/11) : couleurs des fenêtres d'origine, sons d'accident et monnaies retirés avec ces fonctions ]]

RCD.UnitConvertion = {
    ["mph"] = 0.0568182, -- [[ Unit convertion to the mph ]]
    ["kmh"] = 0.09144, -- [[ Unit convertion to the kmh ]]
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199064426337

--[[
    [vehicleId] = function(ply, vehcTable, vehicleId) -- If you put a star for the vehicleId all vehicle will be impacted 
        return false
    end
]]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 604b044c7f69daab27a82bc45be0a3d494288bfb313b3bae852ea58f220fa7bb

RCD.CustomCheck = {
    -- ["*"] = function(ply, vehcTable, vehicleId) 
    --     vehicleId = tonumber(vehicleId)

    --     if MRS && isfunction(MRS.GetNWdata) then
    --         local group = MRS.GetNWdata(ply, "Group")
    --         local rank = MRS.GetNWdata(ply, "Rank")
    
    --         if not MRS.Ranks or not MRS.Ranks[group] or not MRS.Ranks[group].ranks then return end
    
    --         local rank_tbl = MRS.Ranks[group].ranks[rank]
    --         local name = rank_tbl["name"]

    --         local rankAccepted = {
    --             ["Officier"] = true,
    --             ["Recruit"] = false,
    --         }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199064426337
    
    --         return rankAccepted[name]
    --     end
    -- end,
    -- [1] = function(ply, vehcTable, vehicleId)

    -- end,
}

--[[ LBDH (28/10) : le poste suffit. Pas d'achat : un vehicule que le poste et le rang du joueur ont le droit
     d'utiliser se sort directement du parc (menu cl_parc.lua, sortie sv_dealer.lua RCDSpawnVehicle). ]]
RCD.PosteSuffit = true

