-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_player.lua
if(!SERVER)then return end

-- Meta Tables
local ply = FindMetaTable("Player") // FIX: etait une globale 'ply' (polluait _G)

//////////////////////////

// This adds the drillhole id too the player
function ply:zrush_CreatedDrillHole(drillhole_entindex)
    self.zrush_ActiveDrillholes = self.zrush_ActiveDrillholes || {}
    table.insert(self.zrush_ActiveDrillholes,drillhole_entindex)
end

// Return active drillhole count
function ply:zrush_ReturnActiveDrillHoleCount()
    local activedrillholes = 0
    for k, v in pairs(ents.FindByClass( "zrush_drillhole" ) ) do
		if (IsValid(v) && zrush.f.GetOwnerID(v) == self:SteamID() && v.Closed == false) then
			activedrillholes = activedrillholes + 1
		end
	end
    return activedrillholes
end

// This adds the specific fuel do our inv
function ply:zrush_AddFuelBarrel(fID,fAmount)
    self.zrush_INV_FuelBarrels = self.zrush_INV_FuelBarrels || {}
    self.zrush_INV_FuelBarrels[fID] = self.zrush_INV_FuelBarrels[fID] || 0

    self.zrush_INV_FuelBarrels[fID] = self.zrush_INV_FuelBarrels[fID] + fAmount
end

// This removes the specific fuel from our inv
function ply:zrush_RemoveFuelBarrel(fID,fAmount)
    self.zrush_INV_FuelBarrels = self.zrush_INV_FuelBarrels || {}
    self.zrush_INV_FuelBarrels[fID] = self.zrush_INV_FuelBarrels[fID] || 0

    self.zrush_INV_FuelBarrels[fID] = self.zrush_INV_FuelBarrels[fID] - fAmount
end

// This gives us a table of all the fuel barrels the player has in his inv
function ply:zrush_GetFuelBarrels()
    self.zrush_INV_FuelBarrels = self.zrush_INV_FuelBarrels || {}

    return self.zrush_INV_FuelBarrels
end

// This returns true if we have fuel in our inv
function ply:zrush_HasFuelBarrels()
    self.zrush_INV_FuelBarrels = self.zrush_INV_FuelBarrels || {}
    local hasBarrels = false

    for k, v in pairs(self.zrush_INV_FuelBarrels) do
        if(v > 0)then
            hasBarrels = true
            break
        end
    end
    return hasBarrels
end


function ply:zrush_SoldFuelBarrel(fID,fAmount)
    self.zrush_SOLD_FuelBarrels = self.zrush_SOLD_FuelBarrels || {}
    self.zrush_SOLD_FuelBarrels[fID] = self.zrush_SOLD_FuelBarrels[fID] || 0

    self.zrush_SOLD_FuelBarrels[fID] = self.zrush_SOLD_FuelBarrels[fID] + fAmount
end

// This gives us a table of all the fuel barrels the player sold
function ply:zrush_GetFuelBarrelsSold()
    self.zrush_SOLD_FuelBarrels = self.zrush_SOLD_FuelBarrels || {}

    return self.zrush_SOLD_FuelBarrels
end

concommand.Add( "zrush_debug_GetFuelBarrels", function( ply, cmd, args )
	PrintTable(ply:zrush_GetFuelBarrels())
end )

concommand.Add( "zrush_debug_GetFuelBarrelsSold", function( ply, cmd, args )
	PrintTable(ply:zrush_GetFuelBarrelsSold())
end )



// Closes all ui stuff
local function zrush_CloseAllUI(ply)

    // This closes the machine UI
    net.Start("zrush_ForceCloseMachineUI_net")
	net.Send(ply)

    // This closes the npc buyer UI
    net.Start("zrush_CloseSellFuelUI_net")
	net.Send(ply)

    // This closes the barrel UI
    -- 26/09/2026 : le client lit l'index du baril (net.ReadFloat) ; ce message partait vide et plantait a chaque mort : on envoie le baril que ce joueur a ouvert
    for _, barrel in ipairs(ents.FindByClass("zrush_barrel*")) do
        if(barrel.IsInUse == ply)then
            net.Start("zrush_CloseFuelSplitUI_net")
            net.WriteFloat(barrel:EntIndex())
            net.Send(ply)
        end
    end

    // This closes the MachineCrate OptionBox UI
    net.Start("zrush_MachineCrateOB_Close_net")
    net.Send(ply)

    // This closes the MachineShop UI
    net.Start("zrush_MachineCrate_Close_net")
    net.Send(ply)
end

hook.Add("PostPlayerDeath", "zrush_PostPlayerDeath" , function(ply, text)
    zrush_CloseAllUI(ply)
end)

hook.Add("PlayerSilentDeath", "zrush_PlayerSilentDeath" , function(ply, text)
    zrush_CloseAllUI(ply)
end)

hook.Add("PlayerDeath", "zrush_PlayerDeath", function( victim, inflictor, attacker )
    if(zrush.config.player.DropFuelOnDeath)then
        zrush_PlayerDeath( victim, inflictor, attacker )
    end
end)



hook.Add("PlayerSay", "zrush_DropFuelCommand" , function(ply, text)
	if string.sub(string.lower(text), 1, 9) == "!dropfuel" then
        if(ply:zrush_HasFuelBarrels())then
            zrush_PlayerDropFuel(ply)
        else
            zrush.f.Notify( ply, zrush.language.Inv["InvEmpty"], 1 )
        end
	end
end)

hook.Add("PlayerSay", "zrush_ReturnFuelInfoCommand" , function(ply, text)
	if string.sub(string.lower(text), 1, 8) == "!fuelinv" then
        if(ply:zrush_HasFuelBarrels())then
            local fueltabl = ply:zrush_GetFuelBarrels()
            local sortedTable = {}

            for k, v in pairs(fueltabl) do
                if(v > 0)then
                    local info = "| "..zrush.Fuel[k].name..": "..math.Round(v).." |"
                    table.insert(sortedTable,info)
                end
            end

            sortedTable = table.concat( sortedTable, " " )
            zrush.f.Notify( ply, sortedTable, 0 )
            zrush.f.Notify( ply, zrush.language.Inv["FuelInv"], 3 )

        else
            zrush.f.Notify( ply, zrush.language.Inv["InvEmpty"], 1 )
        end
	end
end)

function zrush_PlayerDeath( victim, inflictor, attacker )
    zrush_PlayerDropFuel(victim)
end

local function spawn_FuelBarrel(pos,fuelId,amount,ply)
    local ent = ents.Create("zrush_barrel")
    ent:SetAngles( Angle(0,0,0) )
    ent:SetPos( pos )
    ent:Spawn()
    ent:Activate()
    ent:SetFuelTypeID(fuelId)
    ent:SetFuel(amount)
    ent:UpdateVisual()
    zrush.f.SetOwnerID(ent, ply)
    return ent
end
function zrush_PlayerDropFuel(ply)
    if(IsValid(ply))then
        local fuelBarrels = ply:zrush_GetFuelBarrels()
        for k, v in pairs(fuelBarrels) do

            // Do we have fuel in this id?
            if(v > 0)then

                // Do we have more fuel of this type in the inv as the max capacity of a barrel can hold?
                if(v > zrush.config.Machine["Barrel"].Storage)then
                    local totalFuel = v
                    local barrelCount = totalFuel / zrush.config.Machine["Barrel"].Storage
                    local fullBarrelCount =  math.floor(barrelCount)

                    // This spawns the full barrels
                    for i=1,fullBarrelCount do
                        spawn_FuelBarrel((ply:GetPos() + ply:GetForward()*50 + ply:GetUp()*25*i),k, zrush.config.Machine["Barrel"].Storage,ply)
                        ply:zrush_RemoveFuelBarrel(k, zrush.config.Machine["Barrel"].Storage)
                    end

                    local restamount = totalFuel - (fullBarrelCount * zrush.config.Machine["Barrel"].Storage)
                    if(restamount > 0)then
                        // This spawns the rest amount in a barrel
                        spawn_FuelBarrel((ply:GetPos() + ply:GetForward()*50 + ply:GetUp()*25),k, restamount,ply)
                        ply:zrush_RemoveFuelBarrel(k, restamount)
                    end
                else

                    spawn_FuelBarrel((ply:GetPos() + ply:GetForward()*50 + ply:GetUp()*25),k, v,ply)
                    ply:zrush_RemoveFuelBarrel(k, v)
                end
            end
        end
    end
end

