-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/bo2_secserv.lua
player_manager.AddValidModel( "BO2 Secret Service Agent", "models/humangrunt/bo2/secserv_pm.mdl" )
player_manager.AddValidHands( "BO2 Secret Service Agent", "models/humangrunt/bo2/c_arms_fbi_sleeve.mdl", 0, "00000000" )

local Category = "Secret Service" 

local NPC = {   Name = "Secret Service Agent (Hostile)", 
                Class = "npc_combine_s",
                Model = "models/humangrunt/bo2/secserv_b.mdl", 
                Health = "50", 
                Weapons = {"weapon_shotgun","weapon_smg1","weapon_ar2"}, 
                Category = Category }
                               
list.Set( "NPC", "npc_bo2secserv_hostile", NPC )

local NPC = {   Name = "Secret Service Agent (Friendly)", 
                Class = "npc_citizen",
                Model = "models/humangrunt/bo2/secserv_g.mdl", 
                Health = "50", 
                KeyValues = { citizentype = 4 }, 
                Weapons = {"weapon_shotgun","weapon_smg1","weapon_ar2"}, 
                Category = Category }
                               
list.Set( "NPC", "npc_bo2secserv_friendly", NPC )

local bo2secserv_models = {"models/humangrunt/bo2/secserv_b.mdl","models/humangrunt/bo2/secserv_g.mdl"}	

hook.Add("PlayerSpawnedNPC","RandomBodyGroupbo2secserv",function(ply,npc)
if table.HasValue( bo2secserv_models, npc:GetModel() )	
then npc:SetBodygroup( 0, math.random(0,4) );
npc:SetBodygroup( 1, math.random(1,4) );
npc:SetBodygroup( 3, math.random(0,1) );
npc:SetBodygroup( 4,1)
npc:SetBodygroup( 5, math.random(0,1) );
npc:SetBodygroup( 6, math.random(0,2) );
npc:SetBodygroup( 7, math.random(0,2) );
npc:SetSkin(0)

if npc:GetBodygroup(1) == 2 then
npc:SetBodygroup(2,0)
npc:SetBodygroup(3,0)
npc:SetBodygroup(4,1)
end

if npc:GetBodygroup(1) == 1 then
npc:SetBodygroup( 2, math.random(0,1) );
npc:SetBodygroup(3,0)
npc:SetBodygroup(4,1)
end

if npc:GetBodygroup(1) == 1 && npc:GetBodygroup(2) == 0 then
npc:SetBodygroup( 3, math.random(0,1) );
end

if npc:GetBodygroup(1) == 3 then
npc:SetBodygroup(2,0)
npc:SetBodygroup(4,1)
npc:SetBodygroup( 3, math.random(0,2) );
end

if npc:GetBodygroup(1) == 4 then
npc:SetBodygroup(2,0)
npc:SetBodygroup(4,1)
npc:SetBodygroup( 1, math.random(4,5) );
end

if math.random(0,4) == 4 then
npc:SetBodygroup(2,0)
npc:SetBodygroup(3,0)
npc:SetBodygroup(4,0)
npc:SetBodygroup(5,0)
npc:SetBodygroup( 1, math.random(0,1) );
end

if npc:GetBodygroup(0) == 0 or npc:GetBodygroup(0) == 1 or npc:GetBodygroup(0) == 2 then
npc:SetSkin(0)
end
if npc:GetBodygroup(0) == 3 or npc:GetBodygroup(0) == 4  then
npc:SetSkin(1)
end

end
end)



















