-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/realistic_woodcutter/client/cl_realistic_woodcutter_vehicle_vgui.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9efeb3dc5ac81d188e0890cb2434026a7617827b2d96b5efd47c5a16f35d3009

local RealisticWoodCutterImgui = include("realistic_woodcutter/client/cl_realistic_woodcutter_imgui.lua")
local RealisticWoodCutterMeta = FindMetaTable("Entity")

net.Receive("RealisticWoodCutter:UpdateVar",function()
   	local tbl = net.ReadTable() or {}
	local ent = tbl[3]
	if not IsValid(ent) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0f3c38179f2bd9ad3c91bae8a2a6598f969712fe2f0db196970997bb5358a1e2

	if not istable(ent.TableCustomVar) then ent.TableCustomVar = {} end

    ent.TableCustomVar[tbl[1]] = tbl[2]
 end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e8dd8885efe6b790978c0e0944fa3fe96ab9375af27d59454fb76ada65e7a8c6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e8dd8885efe6b790978c0e0944fa3fe96ab9375af27d59454fb76ada65e7a8c6

function RealisticWoodCutterMeta:GetRWCCustomVar(id)
    if !self.TableCustomVar then return 0 end 
    return self.TableCustomVar[id] or 0
end

hook.Add("PostDrawTranslucentRenderables", "Paint3D2DUIpdva", function(bDrawingSkybox, bDrawingDepth)	
	for k, v in pairs(ents.FindInSphere(LocalPlayer():GetPos(), 100)) do
		if v:IsVehicle() then
			if v:GetOwner() == LocalPlayer() or v:CPPIGetOwner() == LocalPlayer() && Realistic_Woodcutter.JobTable[team.GetName(LocalPlayer():Team())] then 
				if v:GetNWVector("rwc_vector") != Vector(0,0,0) then 
					if v:GetPos():Distance(LocalPlayer():GetPos()) < 2000 then
						if RealisticWoodCutterImgui.Start3D2D(v:LocalToWorld(v:GetNWVector("rwc_vector")), v:LocalToWorldAngles(v:GetNWVector("rwc_angle") + Angle(-90,-90,90)), 0.1, 200, 150) then
							surface.SetDrawColor(Realistic_Woodcutter.Colors["lightgrey"])
							surface.DrawRect(0, 0, 195, 75)				
							if RealisticWoodCutterImgui.xTextButton(Realistic_Woodcutter.GetSentence("takeObject"), "!Roboto@24", 10, 10, 175, 25) then
								net.Start("RealisticWoodCutter:VehicleProps")
								net.SendToServer()
							end
							
							if v:GetRWCCustomVar(4) > 0 then
								stock = v:GetRWCCustomVar(4)
								stock_max = v:GetRWCCustomVar(9)
							elseif v:GetRWCCustomVar(1) > 0 then
								stock = v:GetRWCCustomVar(1)
								stock_max = v:GetRWCCustomVar(6)
							elseif v:GetRWCCustomVar(2) > 0 then
								stock = v:GetRWCCustomVar(2)
								stock_max = v:GetRWCCustomVar(7)
							elseif v:GetRWCCustomVar(3) > 0 then
								stock = v:GetRWCCustomVar(3)
								stock_max = v:GetRWCCustomVar(8)
							elseif v:GetRWCCustomVar(5) > 0 then
								stock = v:GetRWCCustomVar(5)
								stock_max = v:GetRWCCustomVar(10)
							else
								stock = 0
								stock_max = 0
							end
							draw.SimpleText(Realistic_Woodcutter.GetSentence("stock").." "..stock.."/"..stock_max,"Trebuchet24",97.5,60,Realistic_Woodcutter.Colors["white"],TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
							RealisticWoodCutterImgui.End3D2D()
						end
					end 
				end
			end 
		end 
    end
end)

