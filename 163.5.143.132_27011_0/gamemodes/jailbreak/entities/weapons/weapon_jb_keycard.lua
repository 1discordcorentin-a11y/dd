-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_keycard.lua
-- Guard keycard. Left click on a red or yellow door, up close, to open it (see JailBreak:CanKeycardOpen).
-- No compiled model: the card is a small 3D mesh built here (front + back), textured with
-- materials/jailbreak/keycard.png (front on the top half, back on the bottom half).
AddCSLuaFile()

if SERVER then
	resource.AddFile("materials/jailbreak/keycard.png")
end

SWEP.PrintName = "Keycard"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_arms.mdl" -- hidden, the card is drawn by DrawHUD
SWEP.WorldModel = "models/hunter/plates/plate.mdl" -- hidden, the card is drawn by DrawWorldModel
SWEP.UseHands = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("pistol")
end

function SWEP:Reload() end
function SWEP:SecondaryAttack() end

local REACH = 80 -- units from the eyes: you have to be at the door

-- Left click on a red or yellow door, up close: it opens. Elsewhere it just swipes the card.
function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.6)
	if CLIENT and IsFirstTimePredicted() then self.SwipeStart = CurTime() end
	if CLIENT then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local tr = util.TraceLine({
		start = owner:GetShootPos(),
		endpos = owner:GetShootPos() + owner:GetAimVector() * REACH,
		filter = owner,
	})
	local door = tr.Entity
	if IsValid(door) and door.JBDoor then door = door.JBDoor end -- second leaf of a double door
	if not IsValid(door) or not door.ForceOpen then
		self:EmitSound("buttons/button16.wav", 60, 110)
		return
	end

	if JailBreak:CanKeycardOpen(door.type) then
		if not door.open then
			door:ForceOpen()
			hook.Run("JailBreak:DoorCarded", owner, door) -- logs
		end
		self:EmitSound("buttons/button3.wav", 65, 110)
	else
		self:EmitSound("buttons/button10.wav", 65)
	end
end

if SERVER then return end

-- Card mesh --------------------------------------------------------------------------------
local W, H, T = 4.5, 2.84, 0.03 -- real card ratio (85.6 x 54 mm), in units
local MAT = Material("jailbreak/keycard.png", "smooth mips alphatest nocull")
local cardMesh

local function BuildMesh()
	local w, h = W / 2, H / 2
	local verts = {}
	local function quad(x, n, back)
		-- corners in the card plane: y = width (left to right), z = height (bottom to top)
		local c = { { -w, -h }, { w, -h }, { w, h }, { -w, h } }
		local function v(i)
			local y, z = c[i][1], c[i][2]
			local u = back and (w - y) / W or (y + w) / W
			local vv = (h - z) / H * 0.5 + (back and 0.5 or 0)
			return { pos = Vector(x, y, z), normal = Vector(n, 0, 0), u = u, v = vv }
		end
		table.insert(verts, v(1)) table.insert(verts, v(2)) table.insert(verts, v(3))
		table.insert(verts, v(1)) table.insert(verts, v(3)) table.insert(verts, v(4))
	end
	quad(T, 1, false)
	quad(-T, -1, true)
	cardMesh = Mesh()
	cardMesh:BuildFromTriangles(verts)
end

-- Draws the card with its front (+x) along ang:Forward()
local function DrawCard(pos, ang, scale)
	if not cardMesh then BuildMesh() end
	local m = Matrix()
	m:SetTranslation(pos)
	m:SetAngles(ang)
	m:SetScale(Vector(scale, scale, scale))
	cam.PushModelMatrix(m)
		render.SetMaterial(MAT)
		cardMesh:Draw()
	cam.PopModelMatrix()
end

-- First person: no hands model, the card is drawn in front of the camera ----------------------
function SWEP:PreDrawViewModel() return true end

function SWEP:DrawHUD()
	local eye, ea = EyePos(), EyeAngles()
	local owner = self:GetOwner()
	local speed = IsValid(owner) and math.min(owner:GetVelocity():Length2D() / 200, 1) or 0
	local t = CurTime()

	-- idle sway + walk bob
	local bobX = math.sin(t * 1.3) * 0.05 + math.sin(t * 8) * 0.12 * speed
	local bobY = math.cos(t * 1.6) * 0.06 + math.abs(math.cos(t * 8)) * 0.15 * speed

	-- swipe: the card goes toward the center of the screen and comes back
	local s = 0
	if self.SwipeStart then
		local f = (t - self.SwipeStart) / 0.5
		if f < 1 then s = math.sin(f * math.pi) else self.SwipeStart = nil end
	end

	local pos = eye + ea:Forward() * (11 + s * 2) + ea:Right() * (4.6 - s * 3 + bobX) - ea:Up() * (3.6 - s * 1.2 + bobY)
	local ang = Angle(ea.p, ea.y, ea.r)
	ang:RotateAroundAxis(ang:Up(), 180)       -- front faces the camera
	ang:RotateAroundAxis(ang:Up(), -18 + s * 14)  -- turned a little toward the center
	ang:RotateAroundAxis(ang:Forward(), 6 - s * 6) -- slight tilt

	cam.Start3D(eye, ea, 62)
		render.ClearDepth()
		DrawCard(pos, ang, 0.62)
	cam.End3D()
end

-- Third person / on the floor ----------------------------------------------------------------
function SWEP:DrawWorldModel()
	local owner = self:GetOwner()
	if IsValid(owner) then
		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		if bone then
			local m = owner:GetBoneMatrix(bone)
			if m then
				local pos, ang = m:GetTranslation(), m:GetAngles()
				pos = pos + ang:Forward() * 4 + ang:Right() * 1.5 + ang:Up() * -1
				ang:RotateAroundAxis(ang:Forward(), 90)
				DrawCard(pos, ang, 1)
				return
			end
		end
	end
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Right(), 90) -- lying flat
	DrawCard(self:GetPos() + Vector(0, 0, 1), ang, 1)
end

