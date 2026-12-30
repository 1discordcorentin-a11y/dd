-- oink.industries
-- lua source: addons/[swep]_cod-tactical-insertion/lua/weapons/seal6-tac-insert/shared.lua

AddCSLuaFile( "shared.lua" )

SWEP.Author			= "Hoff"
SWEP.Instructions	= ""

SWEP.Category = "CoD Multiplayer"
SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true

SWEP.ViewModel			= "models/hoff/weapons/tac_insert/c_tac_insert.mdl"
SWEP.WorldModel			= "models/hoff/weapons/tac_insert/w_tac_insert.mdl"
SWEP.ViewModelFOV = 75

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo		= ""
SWEP.Primary.Delay = 0

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

SWEP.Weight				= 5
SWEP.AutoSwitchTo		= false
SWEP.AutoSwitchFrom		= false

SWEP.PrintName			= "Tactical Insertion"
SWEP.Slot				= 0
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false

SWEP.UseHands = true

SWEP.Next = CurTime()
SWEP.Primed = 0

SWEP.Offset = {
	Pos = {
		Up = -1,
		Right = 0,
		Forward = 2,
	},
	Ang = {
		Up = 45,
		Right = 180,
		Forward = 45,
	}
}

function SWEP:DrawWorldModel( )
	if !IsValid( self:GetOwner() ) then
		self:DrawModel( )
		return
	end

	local bone = self:GetOwner():LookupBone( "ValveBiped.Bip01_R_Hand" )
	if !bone then
		self:DrawModel( )
		return
	end

	local pos, ang = self:GetOwner():GetBonePosition( bone )
	pos = pos + ang:Right() * self.Offset.Pos.Right + ang:Forward() * self.Offset.Pos.Forward + ang:Up() * self.Offset.Pos.Up
	ang:RotateAroundAxis( ang:Right(), self.Offset.Ang.Right )
	ang:RotateAroundAxis( ang:Forward(), self.Offset.Ang.Forward )
	ang:RotateAroundAxis( ang:Up(), self.Offset.Ang.Up )

	self:SetRenderOrigin( pos )
	self:SetRenderAngles( ang )

	self:DrawModel()
end

function SWEP:Deploy()
	local owner = self:GetOwner()
	if IsValid(owner) then
		owner.Tacs = owner.Tacs or {}
	end

	self:SendWeaponAnim(ACT_VM_IDLE)
	self.Next = CurTime()
	self.Primed = 0
	return true
end

function SWEP:Initialize()
	self:SetWeaponHoldType("fist")
end

function SWEP:Equip(NewOwner)
end

function SWEP:Holster()
	self.Next = CurTime()
	self.Primed = 0
	return true
end

function SWEP:PrimaryAttack()
	if self:GetNWBool("clickclick") == true and self.Primed == 2 then
		return
	end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:Alive() then
		return
	end

	self:SetNWBool("clickclick", true)
	if self.Next < CurTime() and self.Primed == 0 then
		self.Next = CurTime() + self.Primary.Delay
		timer.Simple(0.35,function() if self:IsValid() then self:EmitSound("hoff/mpl/seal_tac_insert/clip.wav") end end)
		timer.Simple(0.7,function() if self:IsValid() then self:EmitSound("hoff/mpl/seal_tac_insert/beep.wav") end end)
		timer.Simple(0.95,function() if self:IsValid() then self:EmitSound("hoff/mpl/seal_tac_insert/beep.wav") end end)
		timer.Simple(1.2,function() if self:IsValid() then self:EmitSound("hoff/mpl/seal_tac_insert/flick_1.wav") end end)
		timer.Simple(1.3,function() if self:IsValid() then self:EmitSound("hoff/mpl/seal_tac_insert/flick_2.wav") end end)
		self:SendWeaponAnim(ACT_VM_PULLPIN)
		self.Primed = 1
	end
end


function SWEP:SecondaryAttack()
end

function SWEP:DeployShield()
	self.Primed = 3
	if !SERVER then
		return
	end
	timer.Simple(0.4,function()
		if not IsValid(self) then
			return
		end

		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:IsValid() or not owner:Alive() then
			return
		end

		owner.Tacs = owner.Tacs or {}
		for k, v in pairs(owner.Tacs) do
			timer.Simple(0.01 * k, function()
				if IsValid(self) and IsValid(v) then
					v:Remove()
					if IsValid(owner) then
						table.RemoveByValue(owner.Tacs, v)
					end
				end
			end)
		end

		local ent = ents.Create("cod-tac-insert")
		if not IsValid(ent) then
			return
		end

		ent:SetPos(owner:GetPos())
		local trace = util.TraceLine({
			start = owner:GetPos(),
			endpos = owner:GetPos() + Vector(0, 0, -75),
			filter = function(TraceEnt)
				if !IsValid(TraceEnt) then
					return false
				end
				if TraceEnt:GetClass() == "player" or TraceEnt:GetClass() == "seal6-tac-insert" then
					return false
				end
				return true
			end
		})

		if trace.Hit then
			ent:SetPos(trace.HitPos)
		end

		ent:Spawn()
		ent.TacOwner = owner
		ent.Owner = owner
		ent:SetNWString("TacOwner", owner:Nick())
		ent:SetNWString("OwnerID", owner:SteamID())
		ent:SetAngles(Angle(owner:GetAngles().x, owner:GetAngles().y, owner:GetAngles().z) + Angle(0,-90,0))
		owner.Tacs[#owner.Tacs + 1] = ent

		local TacAllowUndo = GetConVar("Tac_AllowUndo")
		if TacAllowUndo and TacAllowUndo:GetInt() > 0 then
			undo.Create("Tactical Insertion")
			undo.AddEntity(ent)
			undo.SetPlayer(owner)
			undo.AddFunction(function(UndoFunc)
				local UndoEnt = UndoFunc.Entities[1]
				if IsValid(UndoEnt) and IsValid(UndoFunc.Owner) then
					table.RemoveByValue(UndoFunc.Owner.Tacs, UndoEnt)
				else
					return false
				end
			end)
			undo.Finish()
		end

		owner:AddCount("sents", ent)
		owner:AddCount("my_props", ent)
		owner:AddCleanup("sents", ent)
		owner:AddCleanup("my_props", ent)
	end)

	timer.Simple(0.5,function()
		if not IsValid(self) then
			return
		end

		local owner = self:GetOwner()
		if not IsValid(owner) then
			return
		end

		self:SetNWBool("clickclick", false)
		local TacInfinite = GetConVar("Tac_Infinite")
		if TacInfinite and TacInfinite:GetInt() < 1 then
			owner:StripWeapon("seal6-tac-insert")
		else
			timer.Simple(0.5,function()
				if IsValid(self) then
					self.Primed = 0
					self:SendWeaponAnim(ACT_VM_IDLE)
				end
			end)
		end
	end)
end

function SWEP:SetNext()
	if self.Next < CurTime() + 0.5 then
		return
	end
	self.Next = CurTime()
end

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then
		return
	end

	if self.Next < CurTime() then
		if self.Primed == 1 and !owner:KeyDown(IN_ATTACK) then
			self.Primed = 2
			self:SetNext()
		elseif self.Primed == 2 and CurTime() > self.Next + 1.3 then
			self.Primed = 0
			self:DeployShield()
			self:SendWeaponAnim(ACT_VM_THROW)
			owner:SetAnimation(PLAYER_ATTACK1)
		end
	end
end

function SWEP:SecondaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1.1)
	self:SetNextSecondaryFire(CurTime() + 1.2)
end

function SWEP:ShouldDropOnDie()
	return false
end

if CLIENT then

	surface.CreateFont( "Arialf", { font = "Arial", antialias = true, size = 35 } )

	function SWEP:DrawHUD()
		if self:GetNWBool("clickclick") == true then
			return
		end

		local y = ScrH() / 2.7

		surface.SetDrawColor(255, 255, 255, 255)
		draw.DrawText("Press LMB To Deploy", "Arialf", ScrW() / 2, y - 65, Color(255, 255, 255, 255),TEXT_ALIGN_CENTER)
	end
end

