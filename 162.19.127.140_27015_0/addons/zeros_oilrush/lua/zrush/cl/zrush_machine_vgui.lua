-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/cl/zrush_machine_vgui.lua
if !CLIENT then return end

util.PrecacheSound("zrush/zrush_ui_hover.wav")
util.PrecacheSound("zrush/zrush_command.wav")

local wMod = ScrW() / 1920
local hMod = ScrH() / 1080

local zrush_MachineMenu = {}
local zrush_Main = {}

local ButtonIcon = Material("materials/zerochain/zrush/ui/zrush_button.png", "smooth")
local squareIcon = Material("materials/zerochain/zrush/ui/zrush_square.png", "smooth")
local shadowcircleIcon = Material("materials/zerochain/zrush/ui/zrush_shadow_circle.png", "smooth")
local glamcircleIcon = Material("materials/zerochain/zrush/ui/zrush_glam_circle.png", "smooth")
local circleeIcon = Material("materials/zerochain/zrush/ui/zrush_circle.png", "smooth")
local Button02Icon = Material("materials/zerochain/zrush/ui/zrush_button02.png", "smooth")

local FuelItemSelect = Material("materials/zerochain/zrush/ui/ui_fuel_item_selection.png", "smooth")

local ActionButtonIcon = Material("materials/zerochain/zrush/ui/ui_action_button.png", "smooth")
local ActionButton_Snow_Icon = Material("materials/zerochain/zrush/ui/zrush_cooldown_icon.png", "smooth")
local ActionButton_start_Icon = Material("materials/zerochain/zrush/ui/zrush_start_icon.png", "smooth")
local ActionButton_stop_Icon = Material("materials/zerochain/zrush/ui/zrush_stop_icon.png", "smooth")
local ActionButton_disamble_Icon = Material("materials/zerochain/zrush/ui/zrush_dissamble_icon.png", "smooth")
local ActionButton_Hover_Icon = Material("materials/zerochain/zrush/ui/ui_action_button_hover.png", "smooth")
local ActionButton_Shine_Icon = Material("materials/zerochain/zrush/ui/ui_action_button_shine.png", "smooth")

local Ability_speed_Icon = Material("materials/zerochain/zrush/ui/zrush_module_speed.png", "smooth")
local Ability_production_Icon = Material("materials/zerochain/zrush/ui/zrush_module_production.png", "smooth")
local Ability_antijam_Icon = Material("materials/zerochain/zrush/ui/zrush_module_antijam.png", "smooth")
local Ability_cooling_Icon = Material("materials/zerochain/zrush/ui/zrush_module_cooling.png", "smooth")
local Ability_morepipes_Icon = Material("materials/zerochain/zrush/ui/zrush_module_morepipes.png", "smooth")
local Ability_refine_Icon = Material("materials/zerochain/zrush/ui/zrush_module_refining.png", "smooth")

local Ability_CircleSelection_Icon = Material("materials/zerochain/zrush/ui/ui_circle_selection.png", "smooth")

local ModuleShop_ItemLocked_Icon = Material("materials/zerochain/zrush/ui/ui_moduleshop_item_locked.png", "smooth")
local ModuleShop_Item_Icon = Material("materials/zerochain/zrush/ui/ui_moduleshop_item.png", "smooth")

local MachinePanel_main = Material("materials/zerochain/zrush/ui/ui_machine_panel_main.png", "smooth")
local MachinePanel_moduleshop = Material("materials/zerochain/zrush/ui/ui_machine_panel_moduleshop.png", "smooth")

local fuelIcon = Material("materials/zerochain/zrush/ui/ui_barrel_icon.png")

/////////// General
// This Updates the machine UI
local function zrush_UpdateUI(UpdateShop)

	local ent = Entity(LocalPlayer().zrush_MachineIndex)
	local HasChaosEvent = false
	local machineID = ent.MachineID

	// Here we check if the Machine that sends the UI Update Message has a Chaos Event
	if( machineID == "Drill" )then

		HasChaosEvent = ent:GetJammed()
	elseif( machineID == "Burner" )then

		HasChaosEvent = ent:GetOverHeat()
	elseif( machineID == "Pump" )then

		HasChaosEvent = ent:GetJammed()
	elseif( machineID == "Refinery" )then

		HasChaosEvent = ent:GetOverHeat()
	end

	LocalPlayer().zrush_HasChaosEvent = HasChaosEvent

	if(UpdateShop || LocalPlayer().zrush_HasChaosEvent)then
		if(IsValid(LAST_SELECTED))then
			LAST_SELECTED:SetVisible(true)
		end

		local owner =  zrush.f.GetOwner(ent)
		if(IsValid(zrush_Main.Title))then
			zrush_Main.Title:SetText(owner:Nick().."´s "..zrush.language.MachineCrate[machineID])
		end
		zrush_SELECTED_MODULE = nil
		//zrush_SELECTED_FUEL = nil

		if(ent:GetClass() == "zrush_refinery")then
			zrush_SELECTED_FUEL = ent:GetFuelTypeID()
		end

		zrush_ShopMenu.ModuleName:SetText("")
		zrush_ShopMenu.ModulePrice:SetText("")
		zrush_ShopMenu.ModuleType:SetText("")
		zrush_ShopMenu.ModuleBoostAllowed:SetText("")
		zrush_ShopMenu.ModuleDesc:SetText("")

		zrush_ShopMenu.purchase:SetVisible( false )
		zrush_ShopMenu.Sell:SetVisible( false )

		local ItemList = zrush_ItemGenerator()
		if (zrush_SELECTED_MODULE && ItemList && table.Count(ItemList) > 0 ) then

			if(!zrush.config.EquipmentSharing)then
				if(zrush.f.IsOwner(LocalPlayer(),ent))then
					zrush_ShopMenu.purchase:SetVisible( true )
					zrush_ShopMenu.Sell:SetVisible( true )
				end
			else
				zrush_ShopMenu.purchase:SetVisible( true )
				zrush_ShopMenu.Sell:SetVisible( true )
			end
		end
		
		zrush_MachineActions(zrush_MachineMenu_panel)
		zrush_InstalledModulesUI(zrush_MachineMenu_panel)
		zrush_ShopItemsUI(zrush_ShopMenu.Panel)
		zrush_RefineryFuelType(zrush_MachineMenu_panel)
	end

	zrush_MachineStats(zrush_MachineMenu_panel)
end
// This Opens or Creates the machine UI
local function zrush_OpenUI()
	if IsValid(zrush_MachineMenu_panel) then
		zrush_MachineMenu_panel:SetVisible(true)
		zrush_UpdateUI(true)
	else
		zrush_MachineMenu_panel = vgui.Create( "zrush_vgui_MachineMenu" )
	end
end
// This closes the machine UI
local function zrush_CloseUI()

	if IsValid(zrush_MachineMenu_panel) then

		if(IsValid(LAST_SELECTED))then

			LAST_SELECTED:SetVisible(false)
		end

		if(zrush.config.Debug)then
			zrush_MachineMenu_panel:Remove()
		else
			zrush_MachineMenu_panel:SetVisible(false)
		end

	end
end
///////////



/////////// Init
// Initialize
function zrush_MachineMenu:Init()
	self:SetSize( 1200*wMod, 750*hMod )
	self:Center()
	self:MakePopup()

	local machine = Entity(LocalPlayer().zrush_MachineIndex)
	local ownerID = zrush.f.GetOwnerID(machine)
	local owner =  player.GetBySteamID(ownerID):Nick()

	if(machine:GetClass() == "zrush_refinery")then
		zrush_SELECTED_FUEL = machine:GetFuelTypeID()
	end

	zrush_Main.Panel = vgui.Create( "Panel", self )
	zrush_Main.Panel:SetPos( 0*wMod, 0*hMod  )
	zrush_Main.Panel:SetSize( 700*wMod, 750*hMod )
	zrush_Main.Panel.Paint = function( self, w, h )
		surface.SetDrawColor( 80, 80, 80, 255 )
		surface.SetMaterial(MachinePanel_main)
		surface.DrawTexturedRect( 0, 0, w, h )
		if zrush_Main.Panel:IsHovered() then
			if(LocalPlayer().zrush_LastHoverdElement ~= zrush_Main.Panel)then
				LocalPlayer().zrush_LastHoverdElement = zrush_Main.Panel
			end
		end
	end

	zrush_Main.Title = vgui.Create( "DLabel", self )
	zrush_Main.Title:SetPos( 15*wMod, -30*hMod )
	zrush_Main.Title:SetSize( 600*wMod, 125*hMod )
	zrush_Main.Title:SetFont( "zrush_vgui_font01" )
	zrush_Main.Title:SetText(owner.."´s "..zrush.language.MachineCrate[machine.MachineID])
	zrush_Main.Title:SetColor(Color(255,255,255,255))

	zrush_Main.close = vgui.Create( "DButton", self )
	zrush_Main.close:SetText("")
	zrush_Main.close:SetPos( 635*wMod, 15*hMod  )
	zrush_Main.close:SetSize( 50*wMod, 50*hMod )
	zrush_Main.close.DoClick = function()
		zrush_CloseUI()
	end
	zrush_Main.close.Paint = function( self, w, h )
		if zrush_Main.close:IsHovered() then
			surface.SetDrawColor( 255, 160, 160, 255 )
		else
			surface.SetDrawColor( 255, 125, 125, 255 )
		end
		surface.SetMaterial( Button02Icon )
		surface.DrawTexturedRect( 0, 0, w, h )

		surface.SetFont( "zrush_vgui_font03" )
		surface.SetTextColor( 255, 255, 255, 255 )
		surface.SetTextPos( 17*wMod, 11*hMod )
		surface.DrawText( "X" )
	end

	local HasChaosEvent = false
	local machineID = machine.MachineID

	// Here we check if the Machine that sends the UI Update Message has a Chaos Event
	if( machineID == "Drill" )then

		HasChaosEvent = machine:GetJammed()
	elseif( machineID == "Burner" )then

		HasChaosEvent = machine:GetOverHeat()
	elseif( machineID == "Pump" )then

		HasChaosEvent = machine:GetJammed()
	elseif( machineID == "Refinery" )then

		HasChaosEvent = machine:GetOverHeat()
	end

	LocalPlayer().zrush_HasChaosEvent =  HasChaosEvent


	zrush_MachineStats(self)
	zrush_RefineryFuelType(self)
	zrush_MachineActions(self)

	zrush_MachineModuleShop(self)
	zrush_InstalledModulesUI(self)
end
// Paint
function zrush_MachineMenu:Paint( w, h )
	surface.SetDrawColor( 70, 70, 70,0 )
	surface.SetMaterial(squareIcon)
	surface.DrawTexturedRect( 0, 0, w, h )
end
///////////



/////////// Stats
local function BuildStatTable(machine,machineID)
	local statTable = {}

	local SpeedBoost
	local ProductionBoost
	local AntiJamBoost
	local ExtraPipes
	local RefineBoost
	local CoolingBoost

	local statTable = {}

	if(machineID == "Drill" )then

		SpeedBoost = machine:GetSpeedBoost()
		if(SpeedBoost > 0)then SpeedBoost = " (-"..math.Round(zrush.config.Machine[machineID].Speed*SpeedBoost,2).."s)" else SpeedBoost = "" end

		ExtraPipes = machine:GetExtraPipes()
		if(ExtraPipes > 0)then ExtraPipes = " (+"..ExtraPipes..")" else ExtraPipes = "" end

		AntiJamBoost = machine:GetAntiJamBoost()
		local chaoeseventBoost = 0
		chaoeseventBoost = machine:GetHole():GetChaosEventBoost()
		if(AntiJamBoost > 0)then AntiJamBoost = " (-"..math.Round((zrush.config.Machine[machineID].JamChance + chaoeseventBoost ) * AntiJamBoost,2).."%)" else AntiJamBoost = "" end

		aHole = machine:GetHole()

		statTable[1] = {stat = zrush.language.VGUI["TimeprePipe"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"SpeedBoost",machine).."s"..SpeedBoost}
		statTable[2] = {stat = zrush.language.VGUI["PipesinQueue"], statVal = "("..machine:GetPipes().."/"..zrush.f.zrush_ReturnBoostValue(machineID,"ExtraPipes",machine)..")"..ExtraPipes}
		statTable[3] = {stat = zrush.language.VGUI["NeededPipes"], statVal = "("..(aHole:GetNeededPipes() - aHole:GetPipes())..")"}
		statTable[4] = {stat = zrush.language.VGUI["JamChance"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"AntiJamBoost",machine).."%"..AntiJamBoost}
	elseif(machineID == "Burner")then

		SpeedBoost = machine:GetSpeedBoost()
		if(SpeedBoost > 0)then SpeedBoost = " (-"..math.Round(zrush.config.Machine[machineID].Speed*SpeedBoost,2).."s)" else SpeedBoost = "" end

		ProductionBoost = machine:GetProductionBoost()
		if(ProductionBoost > 0)then ProductionBoost = " (+"..math.Round(zrush.config.Machine[machineID].Amount*ProductionBoost,2)..")" else ProductionBoost = "" end

		CoolingBoost = machine:GetCoolingBoost()
		local chaoeseventBoost = 0
		chaoeseventBoost = machine:GetHole():GetChaosEventBoost()
		if(CoolingBoost > 0)then CoolingBoost = " (-"..math.Round((zrush.config.Machine[machineID].OverHeat_Chance + chaoeseventBoost) * CoolingBoost,2).."%)" else CoolingBoost = "" end

		aHole = machine:GetHole()

		statTable[1] = {stat = zrush.language.VGUI["Speed"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"SpeedBoost",machine).."s"..SpeedBoost}
		statTable[2] = {stat = zrush.language.VGUI["BurnAmount"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"ProductionBoost",machine)..ProductionBoost}
		statTable[3] = {stat = zrush.language.VGUI["RemainingGas"], statVal = math.Clamp(math.Round(aHole:GetGas(),2),0,9999999)}
		statTable[4] = {stat = zrush.language.VGUI["OverHeatChance"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"CoolingBoost",machine).."%"..CoolingBoost}
	elseif(machineID == "Pump")then

		SpeedBoost = machine:GetSpeedBoost()
		if(SpeedBoost > 0)then SpeedBoost = " (-"..math.Round(zrush.config.Machine[machineID].Speed*SpeedBoost,2).."s)" else SpeedBoost = "" end

		ProductionBoost = machine:GetProductionBoost()
		if(ProductionBoost > 0)then ProductionBoost = " (+"..math.Round(zrush.config.Machine[machineID].Amount*ProductionBoost,2)..")" else ProductionBoost = "" end

		AntiJamBoost = machine:GetAntiJamBoost()
		local chaoeseventBoost = 0
		chaoeseventBoost = machine:GetHole():GetChaosEventBoost()
		if(AntiJamBoost > 0)then AntiJamBoost = " (-"..math.Round((zrush.config.Machine[machineID].JamChance + chaoeseventBoost) * AntiJamBoost,2).."%)" else AntiJamBoost = "" end

		aHole = machine:GetHole()
		local oilBarrel = machine:GetBarrel()
		local oil = zrush.language.VGUI["NA"]
		if(IsValid(oilBarrel))then oil = math.Round( math.Clamp(oilBarrel:GetOil(),0,9999999), 2) end

		statTable[1] = {stat = zrush.language.VGUI["Speed"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"SpeedBoost",machine).."s"..SpeedBoost}
		statTable[2] = {stat = zrush.language.VGUI["PumpAmount"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"ProductionBoost",machine)..ProductionBoost}
		statTable[3] = {stat = zrush.language.VGUI["BarrelOIL"], statVal = oil}
		statTable[4] = {stat = zrush.language.VGUI["RemainingOil"], statVal = math.Round(math.Clamp(aHole:GetOilAmount(),0,9999999),2)..zrush.config.UoM}
		statTable[5] = {stat = zrush.language.VGUI["JamChance"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"AntiJamBoost",machine).."%"..AntiJamBoost}
	elseif(machineID == "Refinery")then

		SpeedBoost = machine:GetSpeedBoost()
		if(SpeedBoost > 0)then
			SpeedBoost = " (-"..math.Round(zrush.config.Machine[machineID].Speed * SpeedBoost,2).."s)"
		else
			SpeedBoost = ""
		end

		ProductionBoost = machine:GetProductionBoost()
		if(ProductionBoost > 0)then
			ProductionBoost = " (+"..math.Round(zrush.config.Machine[machineID].Amount * ProductionBoost,2)..zrush.config.UoM ..")"
		else
			ProductionBoost = ""
		end

		RefineBoost = machine:GetRefineBoost()
		if(RefineBoost > 0)then
			RefineBoost = " (+"..math.Round(((zrush.f.zrush_ReturnBoostValue(machineID,"ProductionBoost",machine) * RefineBoost)/10),2)..zrush.config.UoM..")"
		else
			RefineBoost = ""
		end

		CoolingBoost = machine:GetCoolingBoost()
		if(CoolingBoost > 0)then
			CoolingBoost = " (-"..math.Round(zrush.config.Machine[machineID].OverHeat_Chance * CoolingBoost,2).."%)"
		else
			CoolingBoost = ""
		end

		local oilBarrel = machine:GetInputBarrel()
		local oil = zrush.language.VGUI["NA"]
		local fuelBarrel = machine:GetOutputBarrel()
		local fuel = zrush.language.VGUI["NA"]

		if(IsValid(oilBarrel))then oil = math.Round( math.Clamp(oilBarrel:GetOil(),0,9999999),1)..zrush.config.UoM  end
		if(IsValid(fuelBarrel))then fuel = math.Round( math.Clamp(fuelBarrel:GetFuel(),0,9999999),1)..zrush.config.UoM  end

		statTable[1] = {stat = zrush.language.VGUI["Fuel"], statVal = zrush.Fuel[machine:GetFuelTypeID()].name}
		statTable[2] = {stat = zrush.language.VGUI["Speed"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"SpeedBoost",machine).."s"..SpeedBoost}
		statTable[3] = {stat = zrush.language.VGUI["RefineAmount"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"ProductionBoost",machine)..zrush.config.UoM ..ProductionBoost}
		statTable[4] = {stat = zrush.language.VGUI["RefineOutput"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"ProductionBoost",machine) * zrush.f.zrush_ReturnBoostValue(machineID,"RefineBoost",machine)..zrush.config.UoM..RefineBoost}
		statTable[5] = {stat = zrush.language.VGUI["OverHeatChance"], statVal = zrush.f.zrush_ReturnBoostValue(machineID,"CoolingBoost",machine).."%"..CoolingBoost}
		statTable[6] = {stat = zrush.language.VGUI["BarrelOIL"], statVal = oil}
		statTable[7] = {stat = zrush.language.VGUI["BarrelFuel"], statVal = fuel}
	end

	return statTable
end

// This creates our Machien statistic panel
function zrush_MachineStats(parent)
	if(zrush_Stats && IsValid(zrush_Stats.Panel))then
		zrush_Stats.Panel:Remove()
	end

	zrush_Stats = {}

	local machine = Entity(LocalPlayer().zrush_MachineIndex)
	local machineID = machine.MachineID

	local aHole
	local cState
	local stateMessage

	local statTable = BuildStatTable(machine,machineID)
	local statPanelWith = 700
	local statOffset = 315

	if(machineID == "Drill" )then

		aHole = machine:GetHole()
		cState = machine:GetState()
		stateMessage = zrush.language.VGUI.DrillTower[cState]

	elseif(machineID == "Burner")then

		aHole = machine:GetHole()
		cState = machine:GetState()
		stateMessage = zrush.language.VGUI.Burner[cState]

	elseif(machineID == "Pump")then

		aHole = machine:GetHole()
		cState = machine:GetState()
		stateMessage = zrush.language.VGUI.Pump[cState]

	elseif(machineID == "Refinery")then

		cState = machine:GetState()
		stateMessage = zrush.language.VGUI.Refinery[cState]

		statPanelWith = 425
		statOffset = 100
	end

	zrush_Stats.Panel = vgui.Create( "Panel", parent )
	zrush_Stats.Panel:SetPos( 0*wMod, 75*hMod  )
	zrush_Stats.Panel:SetSize(  statPanelWith*wMod, 300*hMod  )
	zrush_Stats.Panel.Paint = function( self, w, h )
		surface.SetDrawColor( 0, 0, 0, 0 )
		surface.SetMaterial(squareIcon)
		surface.DrawTexturedRect( 0, 0, w, h )
		if zrush_Stats.Panel:IsHovered() then
			if(LocalPlayer().zrush_LastHoverdElement ~= zrush_Stats.Panel)then
				LocalPlayer().zrush_LastHoverdElement = zrush_Stats.Panel
			end
		end
	end

	zrush_Stats.Status = vgui.Create( "DLabel", zrush_Stats.Panel )
	zrush_Stats.Status:SetPos( 25*wMod, 10*hMod )
	zrush_Stats.Status:SetSize( 600*wMod, 300*hMod )
	zrush_Stats.Status:SetFont( "zrush_vgui_font03" )
	zrush_Stats.Status:SetColor(Color(255,255,255))
	zrush_Stats.Status:SetText(zrush.language.VGUI["Status"])
	zrush_Stats.Status:SetAutoStretchVertical(true)
	zrush_Stats.Status:SetAutoDelete(true)

	zrush_Stats.StatusValue = vgui.Create( "DLabel", zrush_Stats.Panel )
	zrush_Stats.StatusValue:SetPos( (statOffset-100)*wMod, 15*hMod )
	zrush_Stats.StatusValue:SetSize( 400*wMod, 300*hMod )
	zrush_Stats.StatusValue:SetFont( "zrush_vgui_font05" )
	zrush_Stats.StatusValue:SetColor(Color(255, 125, 0, 255))
	zrush_Stats.StatusValue:SetText( tostring(stateMessage)  )
	zrush_Stats.StatusValue:SetAutoStretchVertical(true)
	zrush_Stats.StatusValue:SetAutoDelete(true)
	zrush_Stats.StatusValue:SetContentAlignment( 6 )
	//zrush_Stats.StatusValue:SetWrap( true )

	zrush_Stats.StatusLine = vgui.Create( "Panel", zrush_Stats.Panel )
	zrush_Stats.StatusLine:SetPos( 0*wMod, 45*hMod )
	zrush_Stats.StatusLine:SetSize(  zrush_Stats.Panel:GetWide(), 3*hMod  )
	zrush_Stats.StatusLine.Paint = function( self, w, h )
		surface.SetDrawColor( 255, 255, 255, 25 )
		surface.SetMaterial(squareIcon)
		surface.DrawTexturedRect( 0, 0, w, h )
	end

	for i = 1,table.Count(statTable) do
		zrush_Stats[i] = {}

		zrush_Stats[i].name = vgui.Create( "DLabel", zrush_Stats.Panel )
		zrush_Stats[i].name:SetPos( 25*wMod, (25+(33*i))*hMod )
		zrush_Stats[i].name:SetSize( 550*wMod, 300*hMod )
		zrush_Stats[i].name:SetFont( "zrush_vgui_font02" )
		zrush_Stats[i].name:SetColor(Color(200,200,200))
		zrush_Stats[i].name:SetText( statTable[i].stat )
		zrush_Stats[i].name:SetAutoStretchVertical(true)
		zrush_Stats[i].name:SetAutoDelete( true )
		zrush_Stats[i].name:SetContentAlignment( 4 )

		zrush_Stats[i].value = vgui.Create( "DLabel", zrush_Stats.Panel )
		zrush_Stats[i].value:SetPos( statOffset*wMod, (25+(33*i))*hMod )
		zrush_Stats[i].value:SetSize( 300*wMod, 300*hMod )
		zrush_Stats[i].value:SetFont( "zrush_vgui_font02" )
		zrush_Stats[i].value:SetColor(Color(255, 125, 0, 255))
		zrush_Stats[i].value:SetText( statTable[i].statVal )
		zrush_Stats[i].value:SetAutoStretchVertical(true)
		zrush_Stats[i].value:SetAutoDelete( true )
		zrush_Stats[i].value:SetContentAlignment( 6 )

		zrush_Stats[i].line = vgui.Create( "Panel", zrush_Stats.Panel )
		zrush_Stats[i].line:SetPos(0*wMod, (51+(33*i))*hMod   )
		zrush_Stats[i].line:SetSize(  zrush_Stats.Panel:GetWide(), 3*hMod  )
		zrush_Stats[i].line.Paint = function( self, w, h )
			surface.SetDrawColor( 255, 255, 255, 5 )
			surface.SetMaterial(squareIcon)
			surface.DrawTexturedRect( 0, 0, w, h )
		end
	end
end
///////////



/////////// Fuel Type Slection
// This creates our Machien statistic panel
function zrush_RefineryFuelType(parent)

	local machine = Entity(LocalPlayer().zrush_MachineIndex)
	local machineID = machine.MachineID

	if(machineID == "Refinery")then

		if(zrush_FuelSelection && IsValid(zrush_FuelSelection.Panel))then
			zrush_FuelSelection.Panel:Remove()
		end

		if(zrush_FuelItems && IsValid(zrush_FuelItems.list))then
			zrush_FuelItems.list:Remove()
		end

		zrush_FuelSelection = {}

		zrush_FuelSelection.Panel = vgui.Create( "Panel", parent )
		zrush_FuelSelection.Panel:SetPos( 450*wMod, 75*hMod  )
		zrush_FuelSelection.Panel:SetSize( 250*wMod, 300*hMod )
		zrush_FuelSelection.Panel:SetContentAlignment( 7 )
		zrush_FuelSelection.Panel.Paint = function( self, w, h )
			surface.SetDrawColor( 0, 0, 0, 0 )
			surface.SetMaterial(squareIcon)
			surface.DrawTexturedRect( 0, 0, w, h )
		end

		zrush_FuelSelection.scrollpanel = vgui.Create( "DScrollPanel", zrush_FuelSelection.Panel )
		zrush_FuelSelection.scrollpanel:DockMargin(0*wMod,0*hMod,15*wMod,0*hMod)
		zrush_FuelSelection.scrollpanel:Dock(FILL)
		zrush_FuelSelection.scrollpanel:SetAutoDelete( true )
		zrush_FuelSelection.scrollpanel:GetVBar().Paint = function() return true end
		zrush_FuelSelection.scrollpanel:GetVBar().btnUp.Paint = function() return true end
		zrush_FuelSelection.scrollpanel:GetVBar().btnDown.Paint = function() return true end
		zrush_FuelSelection.scrollpanel.Paint = function( self, w, h )
			surface.SetDrawColor( 0, 0, 0, 0 )
			surface.SetMaterial( squareIcon )
			surface.DrawTexturedRect( 0, 0, w-(20*wMod), h )
		end


		// Here we create the Fuel items that can be selected or select the new fuel item if they allready exist

		zrush_FuelItems = {}

		zrush_FuelItems.list = vgui.Create( "DIconLayout", zrush_FuelSelection.scrollpanel)
		zrush_FuelItems.list:SetSize( 220*wMod, 200*hMod )
		zrush_FuelItems.list:SetPos( 0*wMod, 18*hMod )
		zrush_FuelItems.list:SetSpaceY( 6 )
		zrush_FuelItems.list:SetAutoDelete( true )

		for k, v in pairs(zrush.Fuel) do

			zrush_FuelItems[v.id] = zrush_FuelItems.list:Add("DPanel")
			zrush_FuelItems[v.id]:SetSize( zrush_FuelItems.list:GetWide(), 55*hMod )
			zrush_FuelItems[v.id]:SetAutoDelete( true )
			zrush_FuelItems[v.id].Paint = function( self, w, h )
				if zrush_FuelItems[v.id]:IsHovered() then
					if(LocalPlayer().zrush_LastHoverdElement ~= v.id)then
						LocalPlayer().zrush_LastHoverdElement = v.id
						surface.PlaySound("zrush/zrush_ui_hover.wav")
					end
				end
				surface.SetDrawColor( 0,0,0,0 )
				surface.SetMaterial( squareIcon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end

			zrush_FuelItems[v.id].SelectionBG = vgui.Create( "DImage", zrush_FuelItems[v.id] )
			zrush_FuelItems[v.id].SelectionBG:SetPos( 0*wMod, 0*hMod )
			zrush_FuelItems[v.id].SelectionBG:SetSize( zrush_FuelItems.list:GetWide()-5*wMod, 50*hMod)
			zrush_FuelItems[v.id].SelectionBG:SetVisible(true)
			zrush_FuelItems[v.id].SelectionBG:SetAutoDelete(true)
			zrush_FuelItems[v.id].SelectionBG.Paint = function( self, w, h )
				if( v.id == zrush_SELECTED_FUEL )then
					surface.SetDrawColor(Color(255, 125, 0, 255))
				else
					surface.SetDrawColor(70,255,70,0)
				end

				surface.SetMaterial( FuelItemSelect )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end

			zrush_FuelItems[v.id].button = vgui.Create( "DButton", zrush_FuelItems[v.id])
			zrush_FuelItems[v.id].button:SetPos( 5*wMod, 5*hMod )
			zrush_FuelItems[v.id].button:SetSize( zrush_FuelItems.list:GetWide()-15*wMod, 40*hMod )
			zrush_FuelItems[v.id].button:SetText("")
			zrush_FuelItems[v.id].button:SetAutoDelete(true)
			zrush_FuelItems[v.id].button.Paint = function( self, w, h )
				local panelcolor = Color(0,0,0,255)

				if( v.id == zrush_SELECTED_FUEL )then

					surface.SetDrawColor( panelcolor.r, panelcolor.g, panelcolor.b ,panelcolor.a)
				else

					if (zrush_FuelItems[v.id].button:IsHovered()) then
						if(LocalPlayer().zrush_LastHoverdElement ~= v.id)then
							LocalPlayer().zrush_LastHoverdElement = v.id
							surface.PlaySound("zrush/zrush_ui_hover.wav")
						end
						surface.SetDrawColor( panelcolor.r, panelcolor.g, panelcolor.b ,panelcolor.a)
					else
						surface.SetDrawColor( panelcolor.r, panelcolor.g, panelcolor.b ,panelcolor.a*0.4)
					end
				end

				surface.SetMaterial( squareIcon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end
			zrush_FuelItems[v.id].button.DoClick = function()

				if(!zrush.config.EquipmentSharing)then
					if(!zrush.f.IsOwner(LocalPlayer(),machine))then
						net.Start("zrush_ChangeFuel_net")
						net.WriteFloat(LocalPlayer().zrush_MachineIndex)
						net.WriteInt(zrush_SELECTED_FUEL,16)
						net.SendToServer()
						return
					end
				end

				zrush_MachineModuleShop_DeselectItem()
				zrush_SELECTED_FUEL = v.id
				if zrush_SELECTED_FUEL then
					net.Start("zrush_ChangeFuel_net")
					net.WriteFloat(LocalPlayer().zrush_MachineIndex)
					net.WriteInt(zrush_SELECTED_FUEL,16)
					net.SendToServer()

					timer.Simple(0.1,function()
						zrush_MachineStats(zrush_MachineMenu_panel)
						zrush_RefineryFuelType(zrush_MachineMenu_panel)

						for i, w in pairs(zrush_FuelItems) do
							if(i ~= zrush_SELECTED_FUEL)then
								if(IsValid(w.FuelName))then
									w.FuelName:SetColor(Color(255,255,255,125))
								end
							end
						end
					end)
				end
				surface.PlaySound("zrush/zrush_command.wav")
			end

			zrush_FuelItems[v.id].FuelName = vgui.Create( "DLabel", zrush_FuelItems[v.id].button )
			zrush_FuelItems[v.id].FuelName:SetPos( 5*wMod, 10*hMod )
			zrush_FuelItems[v.id].FuelName:SetSize( 300*wMod, 125*hMod )
			zrush_FuelItems[v.id].FuelName:SetFont( "zrush_vgui_fuelitem" )
			zrush_FuelItems[v.id].FuelName:SetText(v.name)
			if(zrush_SELECTED_FUEL == v.id)then
				zrush_FuelItems[v.id].FuelName:SetColor(Color(255,255,255,255))
			else
				zrush_FuelItems[v.id].FuelName:SetColor(Color(255,255,255,125))
			end
			zrush_FuelItems[v.id].FuelName:SetAutoDelete(true)
			zrush_FuelItems[v.id].FuelName:SetContentAlignment( 7 )

			zrush_FuelItems[v.id].ImageBG = vgui.Create( "DImage", zrush_FuelItems[v.id].button )
			zrush_FuelItems[v.id].ImageBG:SetPos( 172*wMod, 2.5*hMod )
			zrush_FuelItems[v.id].ImageBG:SetSize( 35*wMod, 35*hMod )
			zrush_FuelItems[v.id].ImageBG:SetAutoDelete(true)
			zrush_FuelItems[v.id].ImageBG.Paint = function( self, w, h )
				local panelcolor =  v.color
				if( v.id == zrush_SELECTED_FUEL )then
					surface.SetDrawColor( panelcolor.r, panelcolor.g, panelcolor.b ,panelcolor.a*0.75)
				else
					surface.SetDrawColor( panelcolor.r, panelcolor.g, panelcolor.b ,panelcolor.a*0.05)
				end

				surface.SetMaterial( fuelIcon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end
		end

	else

		if(zrush_FuelSelection && IsValid(zrush_FuelSelection.Panel))then
			zrush_FuelSelection.Panel:Remove()
		end
	end
end
///////////



/////////// Installed Modules
// This creates our Installed Module Panel
function zrush_InstalledModulesUI(parent)


	if(zrush_Modules && IsValid(zrush_Modules.Locked))then
		zrush_Modules.Locked:Remove()
	end

	if(zrush_Modules && IsValid(zrush_Modules.LockedTitle))then
		zrush_Modules.LockedTitle:Remove()
	end

	if(zrush_Modules && IsValid(zrush_Modules.Panel))then
		zrush_Modules.Panel:Remove()
	end

	zrush_Modules = {}
	zrush_ModulesItem = {}

	zrush_Modules.Panel = vgui.Create( "Panel", parent )
	zrush_Modules.Panel:SetPos( 0*wMod, 400*hMod  )
	zrush_Modules.Panel:SetSize(  700*wMod, 150*hMod  )
	zrush_Modules.Panel.Paint = function( self, w, h )
		surface.SetDrawColor( 0, 0, 0, 0 )
		surface.SetMaterial(squareIcon)
		surface.DrawTexturedRect( 0, 0, w, h )
		if zrush_Modules.Panel:IsHovered() then
			if(LocalPlayer().zrush_LastHoverdElement ~= zrush_Modules.Panel)then
				LocalPlayer().zrush_LastHoverdElement = zrush_Modules.Panel
			end
		end
	end
	zrush_Modules.Panel:SetAutoDelete( true )

	local ent = Entity(LocalPlayer().zrush_MachineIndex)

	local installedModules = LocalPlayer().zrush_InstalledModules

	if (installedModules ~= nil && table.Count(installedModules) > 0) then
		for i = 1,table.Count(installedModules) do

			local mData = zrush.f.zrush_FindModuleDataByID( installedModules[i] )

			zrush_ModulesItem[i] = vgui.Create( "Panel", zrush_Modules.Panel )
			zrush_ModulesItem[i]:SetPos( (40+(120*(i-1)))*wMod, 25*hMod  )
			zrush_ModulesItem[i]:SetSize( 100*wMod, 100*hMod )
			zrush_ModulesItem[i]:SetAutoDelete( true )
			zrush_ModulesItem[i].Paint = function( self, w, h )
				surface.SetDrawColor(0,0,0,0)
				surface.SetMaterial( squareIcon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end


			zrush_ModulesItem[i].ImageBG = vgui.Create( "DImage", zrush_ModulesItem[i] )
			zrush_ModulesItem[i].ImageBG:SetPos( 3*wMod, 2.4*hMod )
			zrush_ModulesItem[i].ImageBG:SetSize( 97*wMod, 97*hMod )
			zrush_ModulesItem[i].ImageBG:SetAutoDelete( true )
			zrush_ModulesItem[i].ImageBG.Paint = function( self, w, h )
				surface.SetDrawColor(70,255,70)
				surface.SetMaterial( Ability_CircleSelection_Icon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end
			zrush_ModulesItem[i].ImageBG:SetVisible(false)

			local mType = mData.Type
			local mIcon = Ability_speed_Icon

			local mAmount = "nil"
			local mAmountInfo = "nil"
			local mAmountInfoShort = "nil"
			if(mType == "ExtraPipes")then
				mAmount = mData.BoostAmount
				mAmountInfo = zrush.language.VGUI["ExtraPipes"]..mAmount
				mAmountInfoShort = "+"..mAmount
			else
				mAmount = 100*mData.BoostAmount
				mAmountInfo = zrush.language.VGUI["BoostAmount"]..mAmount.."%"
				mAmountInfoShort= "+"..mAmount.."%"
			end


			zrush_ModulesItem[i].button = vgui.Create( "DButton", zrush_ModulesItem[i] )
			zrush_ModulesItem[i].button:SetPos( 0*wMod, 0*hMod )
			zrush_ModulesItem[i].button:SetSize(  zrush_ModulesItem[i].Panel:GetWide(), 100*hMod )
			zrush_ModulesItem[i].button:SetText("")
			zrush_ModulesItem[i].button:SetAutoDelete( true )
			zrush_ModulesItem[i].button.Paint = function( self, w, h )
				if zrush_ModulesItem[i].button:IsHovered() then
					surface.SetDrawColor( 110, 110, 110, 255 )
				else
					surface.SetDrawColor( 70, 70, 70, 255 )
				end
				surface.SetMaterial( circleeIcon )
				surface.DrawTexturedRect( 0, 0, w, h )
			end
			zrush_ModulesItem[i].button.DoClick = function()
				zrush_SELECTED_MODULE = installedModules[i]

				if(IsValid(LAST_SELECTED))then
					LAST_SELECTED:SetVisible(false)
				end

				LAST_SELECTED = zrush_ModulesItem[i].ImageBG
				LAST_SELECTED:SetVisible(true)

				surface.PlaySound("zrush/zrush_command.wav")

				if(!zrush.config.EquipmentSharing)then
					if(zrush.f.IsOwner(LocalPlayer(),ent))then
						//zrush_ShopMenu.purchase:SetEnabled( false )
						zrush_ShopMenu.purchase:SetVisible( false )

						//zrush_ShopMenu.Sell:SetEnabled( true )
						zrush_ShopMenu.Sell:SetVisible( true )
					end
				else
					//zrush_ShopMenu.purchase:SetEnabled( false )
					zrush_ShopMenu.purchase:SetVisible( false )

					//zrush_ShopMenu.Sell:SetEnabled( true )
					zrush_ShopMenu.Sell:SetVisible( true )
				end

				zrush_ShopMenu.ModuleName:SetText(mData.Name)
				zrush_ShopMenu.ModulePrice:SetText(zrush.config.Currency..tostring((mData.Price*zrush.config.SellValue)))
				zrush_ShopMenu.ModuleType:SetText(zrush.language.VGUI[mType].."  | "..mAmountInfoShort)

				local allowed = table.concat( mData.AllowedRank, " | ", 1, table.Count(mData.AllowedRank) )
				zrush_ShopMenu.ModuleBoostAllowed:SetText(allowed)

				zrush_ShopMenu.ModuleDesc:SetText(mData.Desc)
			end
			if(LocalPlayer().zrush_HasChaosEvent)then
				zrush_ModulesItem[i].button:SetEnabled(false)
			end


			if(mType == "SpeedBoost")then
				mIcon = Ability_speed_Icon
			elseif(mType == "ProductionBoost")then
				mIcon = Ability_production_Icon
			elseif(mType == "AntiJamBoost")then
				mIcon = Ability_antijam_Icon
			elseif(mType == "CoolingBoost")then
				mIcon = Ability_cooling_Icon
			elseif(mType == "ExtraPipes")then
				mIcon = Ability_morepipes_Icon
			elseif(mType == "RefineBoost")then
				mIcon = Ability_refine_Icon
			end

			zrush_ModulesItem[i].Image = vgui.Create( "DImage", zrush_ModulesItem[i] )
			zrush_ModulesItem[i].Image:SetPos( 20*wMod, 20*hMod )
			zrush_ModulesItem[i].Image:SetSize( 60*wMod, 60*hMod )
			zrush_ModulesItem[i].Image:SetAutoDelete( true )
			zrush_ModulesItem[i].Image.Paint = function( self, w, h )
				surface.SetDrawColor( mData.ModuleColor )
				surface.SetMaterial( mIcon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end

			zrush_ModulesItem[i].Title = vgui.Create( "DLabel", zrush_ModulesItem[i] )
			zrush_ModulesItem[i].Title:SetPos( 0*wMod, 0*hMod )
			zrush_ModulesItem[i].Title:SetSize( 100*wMod, 100*hMod )
			zrush_ModulesItem[i].Title:SetFont( "zrush_vgui_font06" )
			zrush_ModulesItem[i].Title:SetColor(Color(255,255,255))
			zrush_ModulesItem[i].Title:SetText( mAmountInfoShort)
			zrush_ModulesItem[i].Title:SetAutoDelete( true )
			zrush_ModulesItem[i].Title:SetContentAlignment(5)

			zrush_ModulesItem[i].ImageFG = vgui.Create( "DImage", zrush_ModulesItem[i] )
			zrush_ModulesItem[i].ImageFG:SetPos( 7*wMod, 7*hMod )
			zrush_ModulesItem[i].ImageFG:SetSize( 87*wMod, 87*hMod )
			zrush_ModulesItem[i].ImageFG:SetAutoDelete( true )
			zrush_ModulesItem[i].ImageFG.Paint = function( self, w, h )
				surface.SetDrawColor(255,255,255,15)
				surface.SetMaterial( glamcircleIcon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end
		end
	end

	// This creates the Background Panel for the sockets
	for i = 1,zrush.config.Machine[ent.MachineID].Module_Sockets do
		local key = "modulebg"..i
		zrush_ModulesItem[key] = vgui.Create( "DImage", zrush_Modules.Panel )
		zrush_ModulesItem[key]:SetPos( (40+(120*(i-1)))*wMod, 25*hMod  )
		zrush_ModulesItem[key]:SetSize( 100*wMod, 100*hMod )
		zrush_ModulesItem[key]:SetAutoDelete( true )
		zrush_ModulesItem[key].Paint = function( self, w, h )
			surface.SetDrawColor(0,0,0,255)
			surface.SetMaterial( shadowcircleIcon )
			surface.DrawTexturedRect( 0, 0, w, h  )
		end
	end


	if(LocalPlayer().zrush_HasChaosEvent == true)then

		zrush_Modules.Locked = vgui.Create( "Panel", parent )
		zrush_Modules.Locked:SetPos(0*wMod, 400*hMod )
		zrush_Modules.Locked:SetSize( 700*wMod, 150*hMod)
		zrush_Modules.Locked:SetAutoDelete( true )
		zrush_Modules.Locked.Paint = function( self, w, h )
			surface.SetDrawColor( 0, 0, 0, 225 )
			surface.SetMaterial(squareIcon)
			surface.DrawTexturedRect( 0, 0, w, h )
		end

		zrush_Modules.LockedTitle = vgui.Create( "DLabel",zrush_Modules.Locked )
		zrush_Modules.LockedTitle:SetPos(0*wMod, 60*hMod  )
		zrush_Modules.LockedTitle:SetSize( 700*wMod, 300*hMod )
		zrush_Modules.LockedTitle:SetFont( "zrush_vgui_font03" )
		zrush_Modules.LockedTitle:SetColor(Color(255,75,75))
		zrush_Modules.LockedTitle:SetText( zrush.language.VGUI["FixMachinefirst"] )
		zrush_Modules.LockedTitle:SetAutoStretchVertical(true)
		zrush_Modules.LockedTitle:SetContentAlignment( 5 )
		zrush_Modules.LockedTitle:SetAutoDelete( true )
	end
end
///////////



/////////// Actions
// This creates our Action Panel
function zrush_MachineActions(parent)
	if(zrush_Actions && IsValid(zrush_Actions.Panel))then
		zrush_Actions.Panel:Remove()
	end

	zrush_Actions = {}

	zrush_Actions.Panel = vgui.Create( "Panel", parent )
	zrush_Actions.Panel:SetPos( 0*wMod, 575*hMod  )
	zrush_Actions.Panel:SetSize(  700*wMod, 175*hMod  )
	zrush_Actions.Panel.Paint = function( self, w, h )
		surface.SetDrawColor( 0, 0, 0, 0 )
		surface.SetMaterial(squareIcon)
		surface.DrawTexturedRect( 0, 0, w, h )
		if zrush_Actions.Panel:IsHovered() then
			if(LocalPlayer().zrush_LastHoverdElement ~= zrush_Actions.Panel)then
				LocalPlayer().zrush_LastHoverdElement = zrush_Actions.Panel
			end
		end
	end

	zrush_Actions.Title = vgui.Create( "DLabel", zrush_Actions.Panel )
	zrush_Actions.Title:SetPos( 32*wMod, 10*hMod )
	zrush_Actions.Title:SetSize( 310*wMod, 300*hMod )
	zrush_Actions.Title:SetFont( "zrush_vgui_font03" )
	zrush_Actions.Title:SetColor(Color(255,255,255))
	zrush_Actions.Title:SetText( zrush.language.VGUI["Actions"] )
	zrush_Actions.Title:SetAutoStretchVertical(true)
	zrush_Actions.Title:SetAutoDelete( true )


	local machine = Entity(LocalPlayer().zrush_MachineIndex)
	local machineID = machine.MachineID

	local actionsTable =  zrush_MachineActions_CreateActionTable(machineID,machine)

	for i = 1,table.Count(actionsTable) do

		zrush_Actions[i] = vgui.Create( "DButton", zrush_Actions.Panel )
		zrush_Actions[i]:SetText("")
		zrush_Actions[i]:SetPos( ((125*i) - 95 )*wMod, 50*hMod  )
		zrush_Actions[i]:SetSize( 100*wMod, 100*hMod )
		zrush_Actions[i]:SetAutoDelete( true )
		//zrush_Actions[i]:SetContentAlignment(5)
		local buttonColor = actionsTable[i][3]

		zrush_Actions[i]:SetColor( buttonColor )
		zrush_Actions[i].DoClick = function()
			net.Start("zrush_PerformAction_net")
			net.WriteFloat(LocalPlayer().zrush_MachineIndex)
			net.WriteInt( actionsTable[i][2],16)
			net.SendToServer()
		end
		zrush_Actions[i].Paint = function( self, w, h )

			surface.SetDrawColor(buttonColor)
			surface.SetMaterial( ActionButtonIcon )
			surface.DrawTexturedRect( 0, 0, w, h )

			if zrush_Actions[i]:IsHovered() then

				surface.SetDrawColor(Color(75,255,75,255))
				surface.SetMaterial( ActionButton_Hover_Icon )
				surface.DrawTexturedRect( 0, 0, w, h )

				if(LocalPlayer().zrush_LastHoverdElement ~= i)then
					LocalPlayer().zrush_LastHoverdElement = i
					surface.PlaySound("zrush/zrush_ui_hover.wav")
				end
			end

			surface.SetFont( "zrush_vgui_font04" )
			surface.SetTextColor( 255, 255, 255, 255 )
			surface.SetTextPos( 5*wMod, 80*hMod )
			surface.DrawText(actionsTable[i][1])

			surface.SetDrawColor(255,255,255,25)
			surface.SetMaterial( ActionButton_Shine_Icon )
			surface.DrawTexturedRect( 0, 0, w, h )
		end

		zrush_Actions[i].ImageIcon = vgui.Create( "DImage", zrush_Actions[i] )
		zrush_Actions[i].ImageIcon:SetPos( 0*wMod, 0*hMod )
		zrush_Actions[i].ImageIcon:SetSize( 100*wMod, 100*hMod )
		zrush_Actions[i].ImageIcon:SetAutoDelete( true )
		zrush_Actions[i].ImageIcon:SetContentAlignment( 5 )
		zrush_Actions[i].ImageIcon.Paint = function( self, w, h )
			surface.SetDrawColor(Color(buttonColor.r*0.8,buttonColor.g*0.8,buttonColor.b*0.8,buttonColor.a))
			surface.SetMaterial( actionsTable[i][4] )
			surface.DrawTexturedRect( 0, 0, w, h  )
		end
	end
end
// This creates our Button Table depending on the state of the machine
function zrush_MachineActions_CreateActionTable(machineID,machine)
	local actionsTable = {}

	if( machineID == "Drill" )then

		if(machine:GetJammed())then
			table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Repair"],2))
		else
			if(machine:GetIsRunning())then
				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Stop"],5))
			else
				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Disassemble"],1))

				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Start"],4))
			end
		end

	elseif( machineID == "Burner" )then

		if(machine:GetOverHeat())then
			table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["CoolDown"],3))
		else
			if(machine:GetIsRunning())then
				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Disassemble"],1))

			else
				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Disassemble"],1))
			end
		end

	elseif( machineID == "Pump" )then

		if(machine:GetJammed())then
			table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Repair"],2))
		else
			if(machine:GetIsRunning())then
				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Stop"],5))
			else
				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Disassemble"],1))

				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Start"],4))
			end
		end

	elseif( machineID == "Refinery" )then

		if(machine:GetOverHeat())then
			table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["CoolDown"],3))
		else
			if(machine:GetIsRunning())then
				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Stop"],5))
			else
				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Disassemble"],1))

				table.insert(actionsTable,zrush_MachineActions_AddActionButton(zrush.language.VGUI["Start"],4))
			end
		end
	end
	return actionsTable
end
// This creates a Button element
function zrush_MachineActions_AddActionButton(name,btype)
	local col = Color(0,0,0)
	if(btype == 1)then
		col = Color(253,119,72)
		icon = ActionButton_disamble_Icon
	elseif(btype == 2)then
		col = Color(255,228,98)
		icon = ActionButton_disamble_Icon
	elseif(btype == 3)then
		col = Color(11,179,215)
		icon = ActionButton_Snow_Icon
	elseif(btype == 4)then
		col = Color(2,189,158)
		icon = ActionButton_start_Icon
	elseif(btype == 5)then
		col = Color(255,88,88)
		icon = ActionButton_stop_Icon
	end

	local button = {}
	button = {
		[1] = name,
		[2] = btype,
		[3] = col,
		[4] = icon;
	}
	return button
end
///////////



/////////// Shop Menu
// This deselects the current item and hides the module info and buttons
function zrush_MachineModuleShop_DeselectItem()
	//zrush_ShopMenu.purchase:SetEnabled( false )
	zrush_ShopMenu.purchase:SetVisible( false )

	//zrush_ShopMenu.Sell:SetEnabled( false )
	zrush_ShopMenu.Sell:SetVisible( false )

	if(IsValid(LAST_SELECTED))then
		LAST_SELECTED:SetVisible(false)
	end
	surface.PlaySound("zrush/zrush_command.wav")

	zrush_ShopMenu.ModuleName:SetText(" ")
	zrush_ShopMenu.ModulePrice:SetText(" ")
	zrush_ShopMenu.ModuleType:SetText(" ")
	zrush_ShopMenu.ModuleBoostAllowed:SetText(" ")
	zrush_ShopMenu.ModuleDesc:SetText(" ")
end

// This Creats our Module Shop Panel
function zrush_MachineModuleShop( parent )
	zrush_ShopMenu = {}

	// The Base Shop UI
	zrush_ShopMenu.BGPanel = vgui.Create( "Panel", parent )
	zrush_ShopMenu.BGPanel:SetPos( 725*wMod, 0*hMod  )
	zrush_ShopMenu.BGPanel:SetSize( 475*wMod, 750*hMod )
	zrush_ShopMenu.BGPanel.Paint = function( self, w, h )
		surface.SetDrawColor( 80, 80, 80, 255 )
		surface.SetMaterial(MachinePanel_moduleshop)
		surface.DrawTexturedRect( 0, 0, w, h )
		if zrush_ShopMenu.BGPanel:IsHovered() then
			if(LocalPlayer().zrush_LastHoverdElement ~= zrush_ShopMenu.BGPanel)then
				LocalPlayer().zrush_LastHoverdElement = zrush_ShopMenu.BGPanel
			end
		end
	end

	zrush_ShopMenu.Title = vgui.Create( "DLabel", zrush_ShopMenu.BGPanel )
	zrush_ShopMenu.Title:SetPos( 15*wMod, 10*hMod )
	zrush_ShopMenu.Title:SetSize( 500*wMod, 300*hMod )
	zrush_ShopMenu.Title:SetFont( "zrush_vgui_font01" )
	zrush_ShopMenu.Title:SetColor(Color(255,255,255))
	zrush_ShopMenu.Title:SetText( zrush.language.VGUI["ModuleShop"] )
	zrush_ShopMenu.Title:SetAutoStretchVertical(true)

	zrush_ShopMenu.Panel = vgui.Create( "Panel", zrush_ShopMenu.BGPanel )
	zrush_ShopMenu.Panel:SetPos( 0*wMod, 75*hMod  )
	zrush_ShopMenu.Panel:SetSize( 475*wMod, 475*hMod )
	zrush_ShopMenu.Panel.Paint = function( self, w, h )
		surface.SetDrawColor( 0, 0, 0, 0 )
		surface.SetMaterial(squareIcon)
		surface.DrawTexturedRect( 0, 0, w, h )
	end

	// This creates our shop items
	zrush_ShopItemsUI(zrush_ShopMenu.Panel)

	// The Module Info
	zrush_ShopMenu.InfoPanel = vgui.Create( "Panel", zrush_ShopMenu.BGPanel )
	zrush_ShopMenu.InfoPanel:SetPos( 0*wMod, 575*hMod  )
	zrush_ShopMenu.InfoPanel:SetSize( 475*wMod, 200*hMod )
	zrush_ShopMenu.InfoPanel.Paint = function( self, w, h )
		surface.SetDrawColor( 0, 0, 0, 0 )
		surface.SetMaterial(squareIcon)
		surface.DrawTexturedRect( 0, 0, w, h )
	end

	zrush_ShopMenu.ModuleName = vgui.Create( "DLabel",zrush_ShopMenu.InfoPanel)
	zrush_ShopMenu.ModuleName:SetPos( 15*wMod, 0*hMod )
	zrush_ShopMenu.ModuleName:SetSize( 500*wMod, 125*hMod )
	zrush_ShopMenu.ModuleName:SetFont( "zrush_vgui_font02" )
	zrush_ShopMenu.ModuleName:SetText("")
	zrush_ShopMenu.ModuleName:SetColor(Color(255,255,255,255))
	zrush_ShopMenu.ModuleName:SetContentAlignment( 7 )

	zrush_ShopMenu.ModulePrice = vgui.Create( "DLabel",zrush_ShopMenu.InfoPanel)
	zrush_ShopMenu.ModulePrice:SetPos( 0*wMod, 0*hMod )
	zrush_ShopMenu.ModulePrice:SetSize( 425*wMod, 125*hMod )
	zrush_ShopMenu.ModulePrice:SetFont( "zrush_vgui_font06" )
	zrush_ShopMenu.ModulePrice:SetText("")
	zrush_ShopMenu.ModulePrice:SetColor(Color(125,255,125,255))
	zrush_ShopMenu.ModulePrice:SetContentAlignment( 9 )

	zrush_ShopMenu.ModuleType = vgui.Create( "DLabel",zrush_ShopMenu.InfoPanel)
	zrush_ShopMenu.ModuleType:SetPos( 15*wMod, -25*hMod )
	zrush_ShopMenu.ModuleType:SetSize( 500*wMod, 125*hMod )
	zrush_ShopMenu.ModuleType:SetFont( "zrush_vgui_font04" )
	zrush_ShopMenu.ModuleType:SetText("")
	zrush_ShopMenu.ModuleType:SetColor(Color(255,255,255,255))
	zrush_ShopMenu.ModuleType:SetContentAlignment( 4 )

	zrush_ShopMenu.ModuleBoostAllowed = vgui.Create( "DLabel",zrush_ShopMenu.InfoPanel)
	zrush_ShopMenu.ModuleBoostAllowed:SetPos( 15*wMod, -5*hMod )
	zrush_ShopMenu.ModuleBoostAllowed:SetSize( 500*wMod, 125*hMod )
	zrush_ShopMenu.ModuleBoostAllowed:SetFont( "zrush_vgui_font04" )
	zrush_ShopMenu.ModuleBoostAllowed:SetText("")
	zrush_ShopMenu.ModuleBoostAllowed:SetColor(Color(255,125,125,255))
	zrush_ShopMenu.ModuleBoostAllowed:SetContentAlignment( 4 )

	zrush_ShopMenu.ModuleDesc = vgui.Create( "DLabel", zrush_ShopMenu.InfoPanel )
	zrush_ShopMenu.ModuleDesc:SetPos( 15*wMod, 65*hMod )
	zrush_ShopMenu.ModuleDesc:SetSize( 450*wMod, 300*hMod )
	zrush_ShopMenu.ModuleDesc:SetFont( "zrush_vgui_font04" )
	zrush_ShopMenu.ModuleDesc:SetText("")
	zrush_ShopMenu.ModuleDesc:SetColor(Color(255,255,255,255))
	zrush_ShopMenu.ModuleDesc:SetContentAlignment( 7 )
	zrush_ShopMenu.ModuleDesc:SetWrap( true )

	zrush_ShopMenu.purchase = vgui.Create( "DButton", zrush_ShopMenu.InfoPanel  )
	zrush_ShopMenu.purchase:SetText( "" )
	zrush_ShopMenu.purchase:SetPos( 60*wMod, 115*hMod )
	zrush_ShopMenu.purchase:SetSize( 150*wMod, 40*hMod  )
	//zrush_ShopMenu.purchase:SetEnabled( false )
	zrush_ShopMenu.purchase:SetVisible( false )
	zrush_ShopMenu.purchase.DoClick = function()

		local machine = Entity(LocalPlayer().zrush_MachineIndex)

		if(!zrush.config.EquipmentSharing)then
			if(!zrush.f.IsOwner(LocalPlayer(),machine))then
				return
			end
		end

		if zrush_SELECTED_MODULE then
			net.Start("zrush_PurchaseModule_net")
			net.WriteFloat(LocalPlayer().zrush_MachineIndex)
			net.WriteInt(zrush_SELECTED_MODULE,16)
			net.SendToServer()
		end
	end
	zrush_ShopMenu.purchase.Paint = function( self, w, h )
		if(zrush_ShopMenu.purchase:IsEnabled())then
			if zrush_ShopMenu.purchase:IsHovered() then
				surface.SetDrawColor( 125, 255, 125, 255 )
			else
				surface.SetDrawColor( 125, 200, 125, 255 )
			end
		else
			surface.SetDrawColor( 60, 75, 60, 255 )
		end
		surface.SetMaterial( ButtonIcon )
		surface.DrawTexturedRect( 0, 0, w, h )

		surface.SetFont( "zrush_vgui_font03" )
		surface.SetTextColor( 255, 255, 255, 255 )
		surface.SetTextPos( 15*wMod, 7*hMod )
		surface.DrawText( zrush.language.VGUI["Purchase"] )
	end

	zrush_ShopMenu.Sell = vgui.Create( "DButton", zrush_ShopMenu.InfoPanel  )
	zrush_ShopMenu.Sell:SetText( "" )
	zrush_ShopMenu.Sell:SetPos( 250*wMod, 115*hMod )
	zrush_ShopMenu.Sell:SetSize( 150*wMod, 40*hMod  )
	//zrush_ShopMenu.Sell:SetEnabled( false )
	zrush_ShopMenu.Sell:SetVisible( false )
	zrush_ShopMenu.Sell.DoClick = function()
		local machine = Entity(LocalPlayer().zrush_MachineIndex)

		if(!zrush.config.EquipmentSharing)then
			if(!zrush.f.IsOwner(LocalPlayer(),machine))then
				return
			end
		end

		if zrush_SELECTED_MODULE then
			net.Start("zrush_SellModule_net")
			net.WriteFloat(LocalPlayer().zrush_MachineIndex)
			net.WriteInt(zrush_SELECTED_MODULE,16)
			net.SendToServer()
		end
	end
	zrush_ShopMenu.Sell.Paint = function( self, w, h )

		if(zrush_ShopMenu.Sell:IsEnabled())then
			if zrush_ShopMenu.Sell:IsHovered() then
				surface.SetDrawColor( 255, 125, 125, 255 )
			else
				surface.SetDrawColor( 200, 125, 125, 255 )
			end
		else
			surface.SetDrawColor( 75, 60, 60, 255 )
		end
		surface.SetMaterial( ButtonIcon )
		surface.DrawTexturedRect( 0, 0, w, h )

		surface.SetFont( "zrush_vgui_font03" )
		surface.SetTextColor( 255, 255, 255, 255 )
		surface.SetTextPos( 5*wMod, 7*hMod )
		surface.DrawText( zrush.language.VGUI["Sell"] )
	end
end

// This generates a table with all the items that the user can buy
function zrush_ItemGenerator()
	local machineType = Entity(LocalPlayer().zrush_MachineIndex).MachineID
	local ItemTable = {}

	for k, v in pairs(zrush.AbilityModules) do
		//local UserHasAllowedRank
		local MachineHasAllowedType
		local NotInstalled = true
		local ModuleType_AllreadyInstalled = false

		// Does this module work for the current machine?
		if(table.Count(v.AllowedMachines) > 0)then
			for a, b in pairs(v.AllowedMachines) do
				if (b == machineType) then
					MachineHasAllowedType = true
					break
				end
			end
		end

		// Is this Module allready installed?
		local installedModules = LocalPlayer().zrush_InstalledModules
		for i, o in pairs(installedModules) do
			if(o == v.id)then
				NotInstalled = false
				break
			end
		end

		// Is this type allready installed?
		for i, o in pairs(installedModules) do
			if(zrush.AbilityModules[o+1].Type == v.Type)then
				ModuleType_AllreadyInstalled = true
				break
			end
		end

		if(/*UserHasAllowedRank && */MachineHasAllowedType && NotInstalled && !ModuleType_AllreadyInstalled)then
			table.insert(ItemTable,v)
		end
	end
	return ItemTable
end

// This creates our shop items
function zrush_ShopItemsUI(parent)

	if(zrush_ShopItems && IsValid(zrush_ShopItems.Locked))then
		zrush_ShopItems.Locked:Remove()
	end

	if(zrush_ShopItems && IsValid(zrush_ShopItems.LockedTitle))then
		zrush_ShopItems.LockedTitle:Remove()
	end

	if(zrush_ShopMenu && IsValid(zrush_ShopMenu.scrollpanel))then
		zrush_ShopMenu.scrollpanel:Remove()
	end

	zrush_ShopMenu.scrollpanel = vgui.Create( "DScrollPanel", parent )
	zrush_ShopMenu.scrollpanel:DockMargin(0*wMod,0*hMod,15*wMod,0*hMod)
	zrush_ShopMenu.scrollpanel:Dock(FILL)
	zrush_ShopMenu.scrollpanel:GetVBar().Paint = function() return true end
	zrush_ShopMenu.scrollpanel:GetVBar().btnUp.Paint = function() return true end
	zrush_ShopMenu.scrollpanel:GetVBar().btnDown.Paint = function() return true end
	zrush_ShopMenu.scrollpanel.Paint = function( self, w, h )
		surface.SetDrawColor( 0, 0, 0, 0 )
		surface.SetMaterial( squareIcon )
		surface.DrawTexturedRect( 0, 0, w, h )
	end

	if(zrush_ShopItems && IsValid(zrush_ShopItems.list))then
		zrush_ShopItems.list:Remove()
	end

	if(zrush_ShopMenu && IsValid(zrush_ShopMenu.SocketsFullTitle))then
		//zrush_ShopMenu.SocketsFullTitle:SetVisible(false)
		zrush_ShopMenu.SocketsFullTitle:Remove()
	end

	zrush_ShopItems = {}

	zrush_ShopItems.list = vgui.Create( "DIconLayout", zrush_ShopMenu.scrollpanel)
	zrush_ShopItems.list:SetSize( 450*wMod, 200*hMod )
	zrush_ShopItems.list:SetPos( 0*wMod, 18*hMod )
	zrush_ShopItems.list:SetSpaceY( 10 )
	zrush_ShopItems.list:SetAutoDelete( true )

	local ItemList = zrush_ItemGenerator()
	local plyRank = LocalPlayer():GetUserGroup()

	if ( ItemList ~= nil  && table.Count(ItemList) > 0 ) then
		for k, v in pairs(ItemList) do

			// Does the player have the correct Rank do buy thsi module?
			local UserHasAllowedRank = false
			if(table.Count(v.AllowedRank) > 0)then
				for a, b in pairs(v.AllowedRank) do
					if (b == plyRank) then
						UserHasAllowedRank = true
						break
					end
				end
			else
				UserHasAllowedRank = true
			end

			zrush_ShopItems[v.id] = zrush_ShopItems.list:Add("DPanel")
			zrush_ShopItems[v.id]:SetSize( zrush_ShopItems.list:GetWide(), 125*hMod )
			zrush_ShopItems[v.id]:SetAutoDelete( true )
			zrush_ShopItems[v.id].Paint = function( self, w, h )
				local panelcolor = Color(25,25,25,255)

				if (IsValid(zrush_ShopItems[v.id].button) && zrush_ShopItems[v.id].button:IsHovered()) then
					if(LocalPlayer().zrush_LastHoverdElement ~= v.id)then
						LocalPlayer().zrush_LastHoverdElement = v.id
						surface.PlaySound("zrush/zrush_ui_hover.wav")
					end
					surface.SetDrawColor( panelcolor.r, panelcolor.g, panelcolor.b ,panelcolor.a)
				else
					surface.SetDrawColor( panelcolor.r, panelcolor.g, panelcolor.b ,panelcolor.a*0.5)
				end

				surface.SetMaterial( ModuleShop_Item_Icon )
				surface.DrawTexturedRect( 15*wMod, 0, w-20, h  )
			end

			zrush_ShopItems[v.id].SelectionBG = vgui.Create( "DImage", zrush_ShopItems[v.id] )
			zrush_ShopItems[v.id].SelectionBG:SetPos(  28.795*wMod, 7*hMod)
			zrush_ShopItems[v.id].SelectionBG:SetSize( 113*wMod, 113*hMod )
			zrush_ShopItems[v.id].SelectionBG:SetVisible(false)
			zrush_ShopItems[v.id].SelectionBG:SetAutoDelete(true)
			zrush_ShopItems[v.id].SelectionBG:SetContentAlignment( 5 )
			zrush_ShopItems[v.id].SelectionBG.Paint = function( self, w, h )
				surface.SetDrawColor(70,255,70)
				surface.SetMaterial( Ability_CircleSelection_Icon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end

			zrush_ShopItems[v.id].ImageBG = vgui.Create( "DImage", zrush_ShopItems[v.id] )
			zrush_ShopItems[v.id].ImageBG:SetPos( 24*wMod, 3*hMod )
			zrush_ShopItems[v.id].ImageBG:SetSize( 120*wMod, 120*hMod )
			zrush_ShopItems[v.id].ImageBG:SetAutoDelete(true)
			zrush_ShopItems[v.id].ImageBG.Paint = function( self, w, h )
				surface.SetDrawColor(75,75,75)
				surface.SetMaterial( circleeIcon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end

			local mType = v.Type
			local mIcon = Ability_speed_Icon
			if(mType == "SpeedBoost")then
				mIcon = Ability_speed_Icon
			elseif(mType == "ProductionBoost")then
				mIcon = Ability_production_Icon
			elseif(mType == "AntiJamBoost")then
				mIcon = Ability_antijam_Icon
			elseif(mType == "CoolingBoost")then
				mIcon = Ability_cooling_Icon
			elseif(mType == "ExtraPipes")then
				mIcon = Ability_morepipes_Icon
			elseif(mType == "RefineBoost")then
				mIcon = Ability_refine_Icon
			end

			zrush_ShopItems[v.id].ImageType = vgui.Create( "DImage", zrush_ShopItems[v.id].ImageBG  )
			zrush_ShopItems[v.id].ImageType:SetPos( 21*wMod, 21*hMod )
			zrush_ShopItems[v.id].ImageType:SetSize( 80*wMod, 80*hMod )
			zrush_ShopItems[v.id].ImageType:SetAutoDelete(true)
			zrush_ShopItems[v.id].ImageType.Paint = function( self, w, h )
				surface.SetDrawColor(v.ModuleColor)
				surface.SetMaterial(mIcon)
				surface.DrawTexturedRect( 0, 0, w, h  )
			end


			local mAmount = "nil"
			local mAmountInfo = "nil"
			local mAmountInfoShort = "nil"

			if(mType == "ExtraPipes")then
				mAmount = v.BoostAmount
				mAmountInfo = zrush.language.VGUI["ExtraPipes"]..mAmount
				mAmountInfoShort = "+"..mAmount
			else
				mAmount = 100*v.BoostAmount
				mAmountInfo = zrush.language.VGUI["BoostAmount"]..mAmount.."%"
				mAmountInfoShort= "+"..mAmount.."%"
			end

			zrush_ShopItems[v.id].button = vgui.Create( "DButton", zrush_ShopItems[v.id])
			zrush_ShopItems[v.id].button:SetPos( 0*wMod, 0*hMod )
			zrush_ShopItems[v.id].button:SetSize( zrush_ShopItems.list:GetWide(), 125*hMod )
			zrush_ShopItems[v.id].button:SetText("")
			zrush_ShopItems[v.id].button:SetAutoDelete(true)
			zrush_ShopItems[v.id].button.Paint = function( self, w, h )
			end
			zrush_ShopItems[v.id].button.DoClick = function()
				local machine = Entity(LocalPlayer().zrush_MachineIndex)

				zrush_MachineModuleShop_DeselectItem()

				zrush_SELECTED_MODULE = v.id

				if(!zrush.config.EquipmentSharing)then
					if(zrush.f.IsOwner(LocalPlayer(),machine))then
						//zrush_ShopMenu.purchase:SetEnabled( true )
						zrush_ShopMenu.purchase:SetVisible( true )
					end
				else
					//zrush_ShopMenu.purchase:SetEnabled( true )
					zrush_ShopMenu.purchase:SetVisible( true )
				end


				LAST_SELECTED = zrush_ShopItems[v.id].SelectionBG
				LAST_SELECTED:SetVisible(true)

				zrush_ShopMenu.ModuleName:SetText(v.Name)
				zrush_ShopMenu.ModulePrice:SetText(zrush.config.Currency..tostring(v.Price))
				zrush_ShopMenu.ModuleType:SetText(zrush.language.VGUI[mType].."  | "..mAmountInfoShort)

				local allowed = table.concat( v.AllowedRank, " | ", 1, table.Count(v.AllowedRank) )
				zrush_ShopMenu.ModuleBoostAllowed:SetText(allowed)

				zrush_ShopMenu.ModuleDesc:SetText(v.Desc)



				/*
				zrush_ShopMenu.ModuleName:SetText(v.Name)
				zrush_ShopMenu.ModulePrice:SetText(tostring(v.Price)..zrush.config.Currency)
				zrush_ShopMenu.ModuleType:SetText(zrush.language.VGUI[v.Type].." | "..(100 * v.BoostAmount).."%")
				zrush_ShopMenu.ModuleType:SetText(zrush.language.VGUI[v.Type].."  | "..mAmountInfoShort)

				local allowed = table.concat( v.AllowedRank, " | ", 1, table.Count(v.AllowedRank) )
				zrush_ShopMenu.ModuleBoostAllowed:SetText(allowed)

				zrush_ShopMenu.ModuleDesc:SetText(v.Desc)
				*/
			end
			if(LocalPlayer().zrush_HasChaosEvent /*|| UserHasAllowedRank == false*/)then
				zrush_ShopItems[v.id].button:SetEnabled(false)
			end

			zrush_ShopItems[v.id].ModuleName = vgui.Create( "DLabel", zrush_ShopItems[v.id].button )
			zrush_ShopItems[v.id].ModuleName:SetPos( 150*wMod, -30*hMod )
			zrush_ShopItems[v.id].ModuleName:SetSize( 300*wMod, 125*hMod )
			zrush_ShopItems[v.id].ModuleName:SetFont( "zrush_vgui_font04" )
			zrush_ShopItems[v.id].ModuleName:SetText(v.Name)
			zrush_ShopItems[v.id].ModuleName:SetColor(Color(255,255,255,255))
			zrush_ShopItems[v.id].ModuleName:SetAutoDelete(true)

			zrush_ShopItems[v.id].ModulePrice = vgui.Create( "DLabel",zrush_ShopItems[v.id].button)
			zrush_ShopItems[v.id].ModulePrice:SetPos( 125*wMod, -30*hMod )
			zrush_ShopItems[v.id].ModulePrice:SetSize( 300*wMod, 125*hMod )
			zrush_ShopItems[v.id].ModulePrice:SetFont( "zrush_vgui_font06" )
			zrush_ShopItems[v.id].ModulePrice:SetText(zrush.config.Currency..tostring(v.Price))
			zrush_ShopItems[v.id].ModulePrice:SetColor(Color(125,255,125,255))
			zrush_ShopItems[v.id].ModulePrice:SetContentAlignment( 6 )
			zrush_ShopItems[v.id].ModulePrice:SetAutoDelete(true)

			zrush_ShopItems[v.id].ImageFG = vgui.Create( "DImage",zrush_ShopItems[v.id].button)
			zrush_ShopItems[v.id].ImageFG:SetPos( 33*wMod, 12*hMod )
			zrush_ShopItems[v.id].ImageFG:SetSize( 104*wMod, 104*hMod )
			zrush_ShopItems[v.id].ImageFG:SetAutoDelete( true )
			zrush_ShopItems[v.id].ImageFG.Paint = function( self, w, h )
				surface.SetDrawColor(255,255,255,25)
				surface.SetMaterial( glamcircleIcon )
				surface.DrawTexturedRect( 0, 0, w, h  )
			end

			if(UserHasAllowedRank == false)then
				zrush_ShopItems[v.id].RankLocked = vgui.Create( "DButton", zrush_ShopItems[v.id])
				zrush_ShopItems[v.id].RankLocked:SetPos( 145*wMod, 40*hMod )
				zrush_ShopItems[v.id].RankLocked:SetSize( 250, 80*hMod )
				zrush_ShopItems[v.id].RankLocked:SetText("")
				zrush_ShopItems[v.id].RankLocked:SetAutoDelete(true)
				zrush_ShopItems[v.id].RankLocked.Paint = function( self, w, h )
					surface.SetDrawColor(75,75,75,200)
					surface.SetMaterial( ModuleShop_ItemLocked_Icon )
					surface.DrawTexturedRect( 0, 0, w, h  )
				end
				zrush_ShopItems[v.id].RankLockedTitle = vgui.Create( "DLabel",zrush_ShopItems[v.id])
				zrush_ShopItems[v.id].RankLockedTitle:SetPos( 100*wMod, 17*hMod )
				zrush_ShopItems[v.id].RankLockedTitle:SetSize( zrush_ShopItems[v.id]:GetWide(), 125*hMod )
				zrush_ShopItems[v.id].RankLockedTitle:SetFont( "zrush_vgui_font03" )
				zrush_ShopItems[v.id].RankLockedTitle:SetText(zrush.language.VGUI["Locked"])
				zrush_ShopItems[v.id].RankLockedTitle:SetColor(Color(255,75,75,255))
				zrush_ShopItems[v.id].RankLockedTitle:SetContentAlignment( 5 )
				zrush_ShopItems[v.id].RankLockedTitle:SetAutoDelete(true)
			end
		end
	else
		if(zrush_ShopMenu && IsValid(zrush_ShopMenu.SocketsFullTitle))then
			zrush_ShopMenu.SocketsFullTitle:SetVisible(true)
		else
			zrush_ShopMenu.SocketsFullTitle = vgui.Create( "DLabel",parent )
			zrush_ShopMenu.SocketsFullTitle:SetPos(10*wMod, 170*hMod  )
			zrush_ShopMenu.SocketsFullTitle:SetSize( 600*wMod, 500*hMod )
			zrush_ShopMenu.SocketsFullTitle:SetFont( "zrush_vgui_font07" )
			zrush_ShopMenu.SocketsFullTitle:SetColor(Color(160,160,160,25))
			zrush_ShopMenu.SocketsFullTitle:SetText(zrush.language.VGUI["NonSocketfound"])
			zrush_ShopMenu.SocketsFullTitle:SetAutoStretchVertical(true)
			zrush_ShopMenu.SocketsFullTitle:SetContentAlignment( 4 )
			zrush_ShopMenu.SocketsFullTitle:SetAutoDelete( true )
		end

		if(IsValid(zrush_ShopMenu.purchase))then
			//zrush_ShopMenu.purchase:SetEnabled( false )
			zrush_ShopMenu.purchase:SetVisible( false )
		end

		if(IsValid(zrush_ShopMenu.Sell))then
			//zrush_ShopMenu.Sell:SetEnabled( false )
			zrush_ShopMenu.Sell:SetVisible( false )
		end
	end

	if(LocalPlayer().zrush_HasChaosEvent == true)then

		zrush_ShopItems.Locked = vgui.Create( "Panel", parent )
		zrush_ShopItems.Locked:SetPos(0*wMod, 0*hMod )
		zrush_ShopItems.Locked:SetSize( 475*wMod, 500*hMod )
		zrush_ShopItems.Locked:SetAutoDelete( true )
		zrush_ShopItems.Locked.Paint = function( self, w, h )
			surface.SetDrawColor( 0, 0, 0, 225 )
			surface.SetMaterial(squareIcon)
			surface.DrawTexturedRect( 0, 0, w, h )
		end

		local ent = Entity(LocalPlayer().zrush_MachineIndex)

		zrush_ShopItems.LockedTitle = vgui.Create( "DLabel",parent )
		zrush_ShopItems.LockedTitle:SetPos(0*wMod, 150*hMod  )
		zrush_ShopItems.LockedTitle:SetSize( 475*wMod, 300*hMod )
		zrush_ShopItems.LockedTitle:SetFont( "zrush_vgui_font03" )
		zrush_ShopItems.LockedTitle:SetColor(Color(255,75,75))
		zrush_ShopItems.LockedTitle:SetText( zrush.language.VGUI["FixMachinefirst"] )
		zrush_ShopItems.LockedTitle:SetAutoStretchVertical(true)
		zrush_ShopItems.LockedTitle:SetContentAlignment( 5 )
		zrush_ShopItems.LockedTitle:SetAutoDelete( true )
	end
end
///////////


vgui.Register( "zrush_vgui_MachineMenu", zrush_MachineMenu, "Panel" )

// This opens the machine ui for a user
net.Receive( "zrush_OpenMachineUI_net", function( len )
	LocalPlayer().zrush_MachineIndex = net.ReadFloat()
	LocalPlayer().zrush_InstalledModules =  net.ReadTable()
	zrush_OpenUI()
end)

// This updates the ui if the machine does a action
net.Receive( "zrush_UpdateMachineUI_net", function( len )
	local callerIndex = net.ReadFloat()
	local callerTable =  net.ReadTable()
	local caller_UpdateShop = net.ReadBool()

	if ( IsValid(zrush_MachineMenu_panel) && zrush_MachineMenu_panel:IsVisible()) then

		if(callerIndex == LocalPlayer().zrush_MachineIndex)then
			LocalPlayer().zrush_MachineIndex = callerIndex
			LocalPlayer().zrush_InstalledModules =  callerTable

			zrush_UpdateUI(caller_UpdateShop)
		end
	end
end)

// This updates the UI when the users does a action
net.Receive( "zrush_TransactionComplete_net", function( len )
	local callerIndex = net.ReadFloat()
	local callerTable =  net.ReadTable()

	if ( IsValid(zrush_MachineMenu_panel) && zrush_MachineMenu_panel:IsVisible()) then

		if(callerIndex == LocalPlayer().zrush_MachineIndex)then
			LocalPlayer().zrush_MachineIndex = callerIndex
			LocalPlayer().zrush_InstalledModules =  callerTable

			zrush_UpdateUI(true)
		end
	end
end)

// Gets called if a users wants do close the ui
net.Receive( "zrush_CloseMachineUI_net", function( len )
	local callerIndex = net.ReadFloat()
	if(callerIndex == LocalPlayer().zrush_MachineIndex)then
		zrush_CloseUI()
	end
end)

// Gets called if a users wants do close the ui
net.Receive( "zrush_ForceCloseMachineUI_net", function( len )
	zrush_CloseUI()
end)

