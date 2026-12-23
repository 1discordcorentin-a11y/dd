-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_save.lua
if(!SERVER)then return end

function zrush_PublicEnts_Save(ply)
    if not file.Exists("zrush" , "DATA") then
		file.CreateDir("zrush")
	end
	if(zrush.config.Drill_Mode == 1)then

		local data = {}

	    for u ,j in pairs(ents.FindByClass("zrush_oilspot")) do
			table.insert(data, {class =j:GetClass(),pos = j:GetPos(), ang = j:GetAngles()})
		end

		file.Write("zrush/"..game.GetMap().."_OilSpots"..".txt", util.TableToJSON(data))
    	zrush.f.Notify( ply,"The OilSpots have been saved for the map "..game.GetMap().."!", 0 )
	elseif(zrush.config.Drill_Mode == 2)then
		local data = {}

		for u ,j in pairs(ents.FindByClass("zrush_oilspot_generator")) do
			table.insert(data, {class =j:GetClass(),pos = j:GetPos(), ang = j:GetAngles(), radius = j:GetSpawnRadius()})
		end

		file.Write("zrush/"..game.GetMap().."_OilSpotGenerators"..".txt", util.TableToJSON(data))
    	zrush.f.Notify( ply,"The OilSpot Generators have been saved for the map "..game.GetMap().."!", 0 )
	end


    local data = {}

    for u ,j in pairs(ents.FindByClass("zrush_fuelbuyer_npc")) do
    	table.insert(data, {class =j:GetClass(),pos = j:GetPos(), ang = j:GetAngles()})
    end

    file.Write("zrush/"..game.GetMap().."_FuelBuyerNpc"..".txt", util.TableToJSON(data))
    zrush.f.Notify( ply,"The FuelBuyers have been saved for the map "..game.GetMap().."!", 0 )
end

function zrush_PublicEnts_Load()
	if(zrush.config.Drill_Mode == 1)then
		local path = "zrush/"..game.GetMap().."_OilSpots"..".txt"
		if file.Exists(path , "DATA") then

			local data = file.Read(path, "DATA")
			data = util.JSONToTable(data)

			for k, v in pairs(data) do
				local ent = ents.Create(v.class)
				ent:SetPos(v.pos)
				ent:SetAngles(v.ang)
				ent:Spawn()

				local phys = ent:GetPhysicsObject()
				if (phys:IsValid()) then
					phys:Wake()
					phys:EnableMotion(false)
				end
			end

			print("[Zeros OilRush] Finished loading OilSpots entities.")
		else

			print("[Zeros OilRush] No map data found for OilSpots entities.")
		end
	elseif(zrush.config.Drill_Mode == 2)then
		local path = "zrush/"..game.GetMap().."_OilSpotGenerators"..".txt"
		if file.Exists(path , "DATA") then

			local data = file.Read(path, "DATA")
			data = util.JSONToTable(data)

			for k, v in pairs(data) do
				local ent = ents.Create(v.class)
				ent:SetPos(v.pos)
				ent:SetAngles(v.ang)
				ent:Spawn()
				ent:SetSpawnRadius(v.radius)

				local phys = ent:GetPhysicsObject()
				if (phys:IsValid()) then
					phys:Wake()
					phys:EnableMotion(false)
				end
			end

			print("[Zeros OilRush] Finished loading OilSpot Generator entities.")
		else

			print("[Zeros OilRush] No map data found for OilSpot Generator entities.")
		end
	end

    local path = "zrush/"..game.GetMap().."_FuelBuyerNpc"..".txt"
    if file.Exists(path , "DATA") then

        local data = file.Read(path, "DATA")
        data = util.JSONToTable(data)

        for k, v in pairs(data) do
            local ent = ents.Create(v.class)
            ent:SetPos(v.pos)
            ent:SetAngles(v.ang)
            ent:Spawn()
        end

        print("[Zeros OilRush] Finished loading FuelBuyer entities.")
    else

        print("[Zeros OilRush] No map data found for FuelBuyer entities.")
    end
end

hook.Add( "InitPostEntity", "zrush_PublicEnts_OnMapLoad", zrush_PublicEnts_Load)
hook.Add("PostCleanupMap", "zrush_PublicEnts_PostCleanUp", zrush_PublicEnts_Load)

concommand.Add( "zrush_saveents", function( ply, cmd, args )
	if zrush.f.IsAdmin(ply) then
		zrush_PublicEnts_Save(ply)
	else
		zrush.f.Notify( ply,"You do not have permission to perform this action, please contact an admin.", 1 )
	end
end )

hook.Add("PlayerSay", "zrush_HandleConCanCommands" , function(ply, text)
	if string.sub(string.lower(text), 1, 10) == "!savezrush" then
		if  zrush.f.IsAdmin(ply) then
			zrush_PublicEnts_Save(ply)
		else
		    zrush.f.Notify( ply,"You do not have permission to perform this action, please contact an admin.", 1 )
		end
	end
end)

