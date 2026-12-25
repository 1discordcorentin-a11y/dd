-- oink.industries
-- lua source: lua/entities/sent_xdecf_vending/shared.lua
ENT.PrintName 		= "#xdecf.E8"
ENT.Category 		= "#xdecf.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_OPAQUE
if SERVER then
	ENT.Coined 		= nil
end

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "No1")
	self:NetworkVar("Float", 1, "No2")
	self:NetworkVar("Float", 2, "Dispense")
end
function ENT:PhysicsCollide(dat, phy)
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound(dat.Speed > 300 and "Metal_Barrel.ImpactHard" or "Metal_Barrel.ImpactSoft")
	end
end
function ENT:Think()
	if CLIENT then return true end
	local now = CurTime()
	self:NextThink(now + 0.1)
	if self:GetDispense() > 0 and self:GetDispense() <= now then local act = self.Coined
		if IsValid(act) and act:IsPlayer() and act:CheckLimit("sents") then
			local pp2, aa2 = LocalToWorld(Vector(14, -12, -30), Angle(0, 0, 90), self:WorldSpaceCenter(), self:GetAngles())
			if util.IsInWorld(pp2) then
				local ent = ents.Create("sent_xdecf_can")
				ent:SetPos(pp2)
				ent:SetAngles(aa2)
				ent:Spawn() ent:Activate()
				ent:SetCreator(act) act:AddCount("sents", ent)
				hook.Run("PlayerSpawnedSENT", act, ent)
				undo.Create("#xdecf.E7")
				undo.AddEntity(ent)
				undo.SetPlayer(act)
				undo.Finish()
				ent:GetPhysicsObject():AddVelocity(self:GetForward()*32 + self:GetUp()*32)
				ent:EmitSound("xdecf.Dispense")
			else self:EmitSound("eli_lab.al_buttonPunch") end
		else self:EmitSound("eli_lab.al_buttonPunch") end
		self:SetDispense(0) self.Coined = nil
	end
	return true
end

if SERVER then return end

local COL_RED, COL_GREEN, COL_BOX = Color(255, 0, 0, 192), Color(0, 255, 0, 192), Color(0, 0, 0, 192)
local OFS_LIGHT, OFS_CHECK, ANG_SIGN = Vector(13.5, 18.3, 0.9), Vector(13.5, -12, -30), Angle(0, 90, 90)
local TXT_E8, TXT_W, TXT_H
local SIGN = { pos = { 0, -150 }, font = "xdecf_Font2", xalign = TEXT_ALIGN_CENTER, yalign = TEXT_ALIGN_CENTER, color = color_white }

function ENT:Draw() local now = CurTime()
	self:DrawModel()
	if halo.RenderedEntity() == self then return end
	local wsc, ang = self:WorldSpaceCenter(), self:GetAngles()
	local pp = LocalToWorld(OFS_LIGHT, angle_zero, wsc, ang)
	if (self.CLCheck or 0) <= now then
		self.CLCheck = now + 0.5
		self.CLLim = LocalPlayer():CheckLimit("sents")
		self.CLInWorld = xdecf_InWorld(LocalToWorld(OFS_CHECK, angle_zero, wsc, ang))
	end
	render.SetMaterial(xdecf_mats["light"])
	if self:GetNo1() <= now then
		render.DrawSprite(pp + self:GetRight()*2.6, 8, 8, not self.CLLim and COL_RED or COL_GREEN)
	end
	if self:GetNo2() <= now then
		render.DrawSprite(pp, 8, 8, not self.CLInWorld and COL_RED or COL_GREEN)
	end
	if not TXT_E8 then
		TXT_E8 = language.GetPhrase("xdecf.E8")
		surface.SetFont("xdecf_Font2")
		TXT_W, TXT_H = surface.GetTextSize(TXT_E8)
		SIGN.text = TXT_E8
	end
	local xx, yy = TXT_W, TXT_H
	cam.Start3D2D(wsc + self:GetForward()*13 + self:GetUp()*25, self:LocalToWorldAngles(ANG_SIGN), 0.05)
		draw.RoundedBox(0, -xx/2 - 8, -yy/2 - 150 - 8, xx + 16, yy + 16, COL_BOX)
		draw.TextShadow(SIGN, 1, 255)
	cam.End3D2D()
end

