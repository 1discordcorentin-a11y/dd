-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/agents_pon.lua
player_manager.AddValidModel( "Agent Smith PoN", 		"models/tchaek/agents_pon/agent_smith_pon_pm.mdl" );
list.Set( "PlayerOptionsModel", "Agent Smith PoN", 		"models/tchaek/agents_pon/agent_smith_pon_pm.mdl" );
player_manager.AddValidHands( "Agent Smith PoN", 		"models/tchaek/agents_pon/smith_arms.mdl", 0, "00000000" )

player_manager.AddValidModel( "Agent Brown PoN", 		"models/tchaek/agents_pon/agent_brown_pon_pm.mdl" );
list.Set( "PlayerOptionsModel", "Agent Brown PoN", 		"models/tchaek/agents_pon/agent_brown_pon_pm.mdl" );
player_manager.AddValidHands( "Agent Brown PoN", 		"models/tchaek/agents_pon/agents_arms.mdl", 0, "00000000" )

player_manager.AddValidModel( "Agent Jones PoN", 		"models/tchaek/agents_pon/agent_jones_pon_pm.mdl" );
list.Set( "PlayerOptionsModel", "Agent Jones PoN", 		"models/tchaek/agents_pon/agent_jones_pon_pm.mdl" );
player_manager.AddValidHands( "Agent Jones PoN", 		"models/tchaek/agents_pon/agents_arms.mdl", 0, "00000000" )

player_manager.AddValidModel( "Agent Johnson PoN", 		"models/tchaek/agents_pon/agent_johnson_pon_pm.mdl" );
list.Set( "PlayerOptionsModel", "Agent Johnson PoN", 	"models/tchaek/agents_pon/agent_johnson_pon_pm.mdl" );
player_manager.AddValidHands( "Agent Johnson PoN", 		"models/tchaek/agents_pon/agents_arms.mdl", 0, "00000000" )

player_manager.AddValidModel( "Agent Jackson PoN", 		"models/tchaek/agents_pon/agent_jackson_pon_pm.mdl" );
list.Set( "PlayerOptionsModel", "Agent Jackson PoN", 	"models/tchaek/agents_pon/agent_jackson_pon_pm.mdl" );
player_manager.AddValidHands( "Agent Jackson PoN", 		"models/tchaek/agents_pon/agents_arms.mdl", 0, "00000000" )

player_manager.AddValidModel( "Agent Thompson PoN", 	"models/tchaek/agents_pon/agent_thompson_pon_pm.mdl" );
list.Set( "PlayerOptionsModel", "Agent Thompson PoN", 	"models/tchaek/agents_pon/agent_thompson_pon_pm.mdl" );
player_manager.AddValidHands( "Agent Thompson PoN", 	"models/tchaek/agents_pon/agents_arms.mdl", 0, "00000000" )

player_manager.AddValidModel( "Agent White PoN", 		"models/tchaek/agents_pon/agent_white_pon_pm.mdl" );
list.Set( "PlayerOptionsModel", "Agent White PoN", 		"models/tchaek/agents_pon/agent_white_pon_pm.mdl" );
player_manager.AddValidHands( "Agent White PoN", 		"models/tchaek/agents_pon/white_arms.mdl", 0, "00000000" )

player_manager.AddValidModel( "MegaSmith PoN", 			"models/tchaek/agents_pon/smithy_pon_pm.mdl" );
list.Set( "PlayerOptionsModel", "MegaSmith PoN", 		"models/tchaek/agents_pon/smithy_pon_pm.mdl" );
player_manager.AddValidHands( "MegaSmith PoN", 			"models/tchaek/agents_pon/smithy_arms.mdl", 0, "00000000" )

if CLIENT then

	local function Viewmodel( vm, ply, weapon )
	if CLIENT then
		if LocalPlayer():GetModel() == "models/tchaek/agents_pon/agent_smith_pon_pm.mdl" then
			skin = LocalPlayer():GetSkin()
			local hands = LocalPlayer():GetHands()
			if ( weapon.UseHands || !weapon:IsScripted() ) then
				if ( IsValid( hands ) ) then
					hands:DrawModel()
					hands:SetSkin(skin)
					end
				end
			end
		end
	end
	hook.Add( "PostDrawViewModel", "agent_smith_pon_viewmodel", Viewmodel )
end

if CLIENT then

	local function Viewmodel( vm, ply, weapon )
	if CLIENT then
		if LocalPlayer():GetModel() == "models/tchaek/agents_pon/smithy_pon_pm.mdl" then
			arms = LocalPlayer():GetBodygroup(10)
			arms2 = LocalPlayer():GetBodygroup(11)
			local hands = LocalPlayer():GetHands()
			if ( weapon.UseHands || !weapon:IsScripted() ) then
				if ( IsValid( hands ) ) then
					hands:DrawModel()
					hands:SetBodygroup(1,arms)
					hands:SetBodygroup(2,arms2)
					end
				end
			end
		end
	end
	hook.Add( "PostDrawViewModel", "smithy_pon_viewmodel", Viewmodel )
end


list.Set("NPC", "npc_agent_smith_pon", {
	Name = "Agent Smith (Path of Neo)",
		 Class = "npc_citizen",
		 Model = "models/tchaek/agents_pon/agent_smith_pon_pm.mdl",
		 KeyValues = {citizentype = 4},
		 Category = "The Matrix: Path of Neo"
})

list.Set("NPC", "npc_agent_brown_pon", {
	Name = "Agent Brown (Path of Neo)",
		 Class = "npc_citizen",
		 Model = "models/tchaek/agents_pon/agent_brown_pon_pm.mdl",
		 KeyValues = {citizentype = 4},
		 Category = "The Matrix: Path of Neo"
})

list.Set("NPC", "npc_agent_jones_pon", {
	Name = "Agent Jones (Path of Neo)",
		 Class = "npc_citizen",
		 Model = "models/tchaek/agents_pon/agent_jones_pon_pm.mdl",
		 KeyValues = {citizentype = 4},
		 Category = "The Matrix: Path of Neo"
})

list.Set("NPC", "npc_agent_johnson_pon", {
	Name = "Agent Johnson (Path of Neo)",
		 Class = "npc_citizen",
		 Model = "models/tchaek/agents_pon/agent_johnson_pon_pm.mdl",
		 KeyValues = {citizentype = 4},
		 Category = "The Matrix: Path of Neo"
})

list.Set("NPC", "npc_agent_jackson_pon", {
	Name = "Agent Jackson (Path of Neo)",
		 Class = "npc_citizen",
		 Model = "models/tchaek/agents_pon/agent_jackson_pon_pm.mdl",
		 KeyValues = {citizentype = 4},
		 Category = "The Matrix: Path of Neo"
})

list.Set("NPC", "npc_agent_thompson_pon", {
	Name = "Agent Thompson (Path of Neo)",
		 Class = "npc_citizen",
		 Model = "models/tchaek/agents_pon/agent_thompson_pon_pm.mdl",
		 KeyValues = {citizentype = 4},
		 Category = "The Matrix: Path of Neo"
})

list.Set("NPC", "npc_agent_white_pon", {
	Name = "Agent White (Path of Neo)",
		 Class = "npc_citizen",
		 Model = "models/tchaek/agents_pon/agent_white_pon_pm.mdl",
		 KeyValues = {citizentype = 4},
		 Category = "The Matrix: Path of Neo"
})

list.Set("NPC", "npc_smithy_pon", {
	Name = "MegaSmith (Path of Neo)",
		 Class = "npc_citizen",
		 Model = "models/tchaek/agents_pon/smithy_pon_pm.mdl",
		 KeyValues = {citizentype = 4},
		 Category = "The Matrix: Path of Neo"
})

