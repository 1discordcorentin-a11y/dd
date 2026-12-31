-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/realistic_woodcutter/client/cl_realistic_woodcutter_npccardealer.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/

function Realistic_Woodcutter.CarDealer(bool, Table)
	if IsValid(RWCFrame) then return end
	if #Table == 0 then return end 
	if Realistic_Woodcutter.JobTable[team.GetName(LocalPlayer():Team())] then  
		local id = 1 
		local ply = LocalPlayer()
		RWCFrame = vgui.Create("DFrame")
		RWCFrame:SetSize(ScrW()*0.40,ScrH()*0.45)
		RWCFrame:Center()
		RWCFrame:ShowCloseButton(false)
		RWCFrame:SetDraggable(false)
		RWCFrame:SetTitle(" ")
		RWCFrame:MakePopup()
		RWCFrame:SlideDown(0.7)
		RWCFrame.Paint = function(s,w,h)
			draw.RoundedBox(0, ScrW()*0, ScrH()*0, w, h, Realistic_Woodcutter.Colors["lightblue"])
			draw.RoundedBox(0,ScrW()*0,ScrH()*0,w,ScrH()*0.06,Realistic_Woodcutter.Colors["darkblueopac"])
			draw.SimpleText(Realistic_Woodcutter.TextTopCarDealer,"rwc_font_5",RWCFrame:GetWide()/2,ScrH()*0.03,Realistic_Woodcutter.Colors["white"],TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
			draw.RoundedBox(0,ScrW()*0,ScrH()*0.06,w,ScrH()*0.0023,Realistic_Woodcutter.Colors["gray"])
		end	

		local ButtonCLose = vgui.Create("DButton", RWCFrame)
		ButtonCLose:SetSize(ScrW()*0.020, ScrH()*0.03)
		ButtonCLose:SetPos(RWCFrame:GetWide()*0.93, ScrH()*0.0139)
		ButtonCLose:SetText(" X") 
		ButtonCLose:SetFont("rwc_font_6")
		ButtonCLose:SetTextColor( Realistic_Woodcutter.Colors["white"] )
		ButtonCLose.DoClick = function()
			RWCFrame:SlideUp(0.7)
			timer.Simple(0.7, function()
				RWCFrame:Remove()
			end)
		end 
		ButtonCLose.Paint = function() end 

		local ButtonLeft = vgui.Create("DButton", RWCFrame)
		ButtonLeft:SetSize(ScrW()*0.020, ScrH()*0.03)
		ButtonLeft:SetPos(RWCFrame:GetWide()*0.03,ScrH()*0.2) 
		ButtonLeft:SetText("◄") 
		ButtonLeft:SetFont("rwc_font_6")
		ButtonLeft:SetTextColor( Realistic_Woodcutter.Colors["white"] )
		ButtonLeft.Paint = function() end 
		ButtonLeft.DoClick = function()
			if id != 1 then 
				id = id - 1 
				RWCCarModel:SetModel( Table[id]["Models"] )
			else 
				id = #Table
				RWCCarModel:SetModel( Table[id]["Models"] )
			end 
		end 

		local ButtonRight = vgui.Create("DButton", RWCFrame)
		ButtonRight:SetSize(ScrW()*0.020, ScrH()*0.03)
		ButtonRight:SetPos(RWCFrame:GetWide()*0.92,ScrH()*0.2) 
		ButtonRight:SetText("►") 
		ButtonRight:SetFont("rwc_font_6")
		ButtonRight:SetTextColor( Realistic_Woodcutter.Colors["white"] )
		ButtonRight.Paint = function() end 
		ButtonRight.DoClick = function()
			if id != #Table then 
				id = id + 1 
				RWCCarModel:SetModel( Table[id]["Models"] )
			else 
				id = 1
				RWCCarModel:SetModel( Table[id]["Models"] )
			end 
		end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

		RWCCarModel = vgui.Create( "SpawnIcon", RWCFrame )
		RWCCarModel:SetPos( ScrW()*0.01, ScrH()*0.05 )
		RWCCarModel:SetSize( ScrH()*0.7, ScrH()*0.4 )
		RWCCarModel:SetModel( Table[id]["Models"] )
		function RWCCarModel:LayoutEntity( ent ) end
		RWCCarModel:SetMouseInputEnabled( false )
		RWCCarModel:SetKeyboardInputEnabled( false )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2bef59bf271ad439f6d10fdd3ba4fbf5cc86100b1c28143249d6036495fee7e4

		local RWCNpcButton = vgui.Create("DButton", RWCFrame)
		RWCNpcButton:SetSize(ScrW()*0.397,ScrH()*0.065)
		RWCNpcButton:SetPos( ScrW()*0.002, ScrH()*0.38)
		RWCNpcButton:SetText("")
		RWCNpcButton.DoClick = function()
			surface.PlaySound( "UI/buttonclick.wav" )
			net.Start("RealisticWoodCutter:CarDealer")
				net.WriteString(Table[id]["Models"])
			net.SendToServer()
			RWCFrame:SlideUp(0.7)
			timer.Simple(0.7, function()
				RWCFrame:Remove()
			end)
		end
		local rwc_text 
		if bool == true then
			rwc_text = Realistic_Woodcutter.GetSentence("returnVehicle")
		else
			rwc_text = Realistic_Woodcutter.GetSentence("exitVehicle")
		end
		RWCNpcButton.Paint = function(self,w,h)
			if self:IsHovered() then		
				draw.RoundedBox(0,2,2,w-4,h-4,Realistic_Woodcutter.Colors["darkblueopac"])
				surface.SetDrawColor(Realistic_Woodcutter.Colors["darkblue"])
				surface.DrawOutlinedRect( 0, 0, w,h )
			else
				draw.RoundedBox(0,2,2,w-4,h-4,Realistic_Woodcutter.Colors["darkblue"])
				surface.SetDrawColor(Realistic_Woodcutter.Colors["darkblue"])
				surface.DrawOutlinedRect( 0, 0, w,h )
			end 
			draw.SimpleText(rwc_text,"rwc_font_2",RWCNpcButton:GetWide()/2,h/2,Realistic_Woodcutter.Colors["white"],TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
		end
	end 
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0f3c38179f2bd9ad3c91bae8a2a6598f969712fe2f0db196970997bb5358a1e2

net.Receive("RealisticWoodCutter:CarDealer",function()
	local bool = net.ReadBool() or nil 
	local Table = net.ReadTable() or {}
	Realistic_Woodcutter.CarDealer(bool,Table)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f5f5b42427a9a50ef59365c4f6369509f32b4a22486400a9c1a6b2a3cc71e0f6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

