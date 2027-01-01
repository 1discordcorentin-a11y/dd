-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/vgui/ch_mining_menu.lua
CH_Mining.Colors = CH_Mining.Colors or {}
CH_Mining.Materials = CH_Mining.Materials or {}

CH_Mining.ScrW = ScrW()
CH_Mining.ScrH = ScrH()

--[[
	Cache materials
--]]
CH_Mining.Materials.CheckmarkIcon = Material( "materials/craphead_scripts/mining/gui/checkmark.png", "noclamp smooth" )
CH_Mining.Materials.CloseIcon = Material( "materials/craphead_scripts/mining/gui/close.png", "noclamp smooth" )
CH_Mining.Materials.BackIcon = Material( "materials/craphead_scripts/mining/gui/arrowbtn.png", "noclamp smooth" )
CH_Mining.Materials.CrosshairIcon = Material( "materials/craphead_scripts/mining/hud/crosshair.png", "noclamp smooth" )
CH_Mining.Materials.AutoFillIcon = Material( "materials/craphead_scripts/mining/gui/autofill.png", "noclamp smooth" )
CH_Mining.Materials.WavingHand = Material( "materials/craphead_scripts/mining/gui/waving_hand.png", "noclamp smooth" )

CH_Mining.Materials.ArrowUpIcon = Material( "materials/craphead_scripts/mining/gui/increase.png", "noclamp smooth" )
CH_Mining.Materials.ArrowDownIcon = Material( "materials/craphead_scripts/mining/gui/decrease.png", "noclamp smooth" )
CH_Mining.Materials.ArrowExchangeIcon = Material( "materials/craphead_scripts/mining/gui/arrow_exchange.png", "noclamp smooth" )

CH_Mining.Materials.MenuDashboard = Material( "materials/craphead_scripts/mining/gui/dashboard.png", "noclamp smooth" )
CH_Mining.Materials.MenuInventory = Material( "materials/craphead_scripts/mining/gui/inventory.png", "noclamp smooth" )
CH_Mining.Materials.MenuSkills = Material( "materials/craphead_scripts/mining/gui/skills.png", "noclamp smooth" )
CH_Mining.Materials.MenuCrafting = Material( "materials/craphead_scripts/mining/gui/crafting.png", "noclamp smooth" )
CH_Mining.Materials.MenuLeaderboard = Material( "materials/craphead_scripts/mining/gui/leaderboard.png", "noclamp smooth" )
CH_Mining.Materials.MenuTransactions = Material( "materials/craphead_scripts/mining/gui/transactions.png", "noclamp smooth" )
CH_Mining.Materials.MenuStats = Material( "materials/craphead_scripts/mining/gui/stats.png", "noclamp smooth" )
CH_Mining.Materials.MenuOptions = Material( "materials/craphead_scripts/mining/gui/options.png", "noclamp smooth" )

CH_Mining.Materials.Diamond = Material( "materials/craphead_scripts/mining/hud/diamond.png", "noclamp smooth" )
CH_Mining.Materials.StripesBG = Material( "materials/craphead_scripts/mining/gui/bg_stripes.png", "noclamp smooth" )
CH_Mining.Materials.SkillsInfo = Material( "materials/craphead_scripts/mining/gui/skills/info.png", "noclamp smooth" )

CH_Mining.Materials.SkillsPlus = Material( "materials/craphead_scripts/mining/gui/skills/plus.png", "noclamp smooth" )
CH_Mining.Materials.SkillsMinus = Material( "materials/craphead_scripts/mining/gui/skills/minus.png", "noclamp smooth" )

CH_Mining.Materials.CraftingInspect = Material( "materials/craphead_scripts/mining/gui/crafting/inspect.png", "noclamp smooth" )
CH_Mining.Materials.CraftingCost = Material( "materials/craphead_scripts/mining/gui/crafting/dollar.png", "noclamp smooth" )

CH_Mining.Materials.LeaderboardFirst = Material( "materials/craphead_scripts/mining/gui/leaderboards/first.png", "noclamp smooth" )
CH_Mining.Materials.LeaderboardSecond = Material( "materials/craphead_scripts/mining/gui/leaderboards/second.png", "noclamp smooth" )
CH_Mining.Materials.LeaderboardThird = Material( "materials/craphead_scripts/mining/gui/leaderboards/third.png", "noclamp smooth" )

--[[
	Cache colors
--]]
CH_Mining.Colors.GrayBG = Color( 30, 30, 30, 255 )
CH_Mining.Colors.GrayFront = Color( 22, 22, 22, 255 )
CH_Mining.Colors.GrayAlpha = Color( 22, 22, 22, 225 )

CH_Mining.Colors.Green = Color( 52, 178, 52, 255 )
CH_Mining.Colors.Red = Color( 201, 29, 29, 255 )
CH_Mining.Colors.WhiteAlpha = Color( 255, 255, 255, 5 )
CH_Mining.Colors.WhiteAlpha2 = Color( 255, 255, 255, 100 )
CH_Mining.Colors.GMSBlue = Color( 52, 152, 219, 255 )

--[[
	Net message to show mining menu
	-- 76561198300513464
--]]
net.Receive( "CH_Mining_Net_ShowMiningMenu", function( len, ply )
	CH_Mining.DashboardMenu()
end )
