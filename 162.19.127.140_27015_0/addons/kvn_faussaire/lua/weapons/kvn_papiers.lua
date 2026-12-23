-- oink.industries
-- lua source: addons/kvn_faussaire/lua/weapons/kvn_papiers.lua




AddCSLuaFile()

SWEP.PrintName = "Papiers d'identité"
SWEP.Author = "Kaven RP"
SWEP.Slot = 1
SWEP.SlotPos = 3
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_bugbait.mdl"
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	if SERVER then
		local ply = self:GetOwner()
		if IsValid(ply) and KvnFx and KvnFx.MontrerCarte then KvnFx.MontrerCarte(ply) end
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)
	if CLIENT and IsFirstTimePredicted() then self.Regarder = not self.Regarder self.RegarderA = RealTime() end
end

function SWEP:Reload()
end

if SERVER then return end



local CARTE_L, CARTE_H, EP = 85.6 / 25.4, 54 / 25.4, 0.03
local DECALAGE = Vector(0, -1.0, 0)
local BAS = { o = Vector(3.0, -4.4, 20), a = Angle(-10, -4, 14) }
local HAUT = { o = Vector(0, 0.2, 9.5), a = Angle(0, 0, 0) }
local matDos = CreateMaterial("kvn_fx_carte_dos", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1 })

local function quad(m, x0, y0, x1, y1, z, u1, v1, dos)
	local a, b, c, d = m * Vector(x0, y1, z), m * Vector(x1, y1, z), m * Vector(x1, y0, z), m * Vector(x0, y0, z)
	mesh.Begin(MATERIAL_QUADS, 1)
		if dos then
			mesh.Position(b) mesh.TexCoord(0, u1, 0) mesh.Color(226, 232, 242, 255) mesh.AdvanceVertex()
			mesh.Position(a) mesh.TexCoord(0, 0, 0) mesh.Color(226, 232, 242, 255) mesh.AdvanceVertex()
			mesh.Position(d) mesh.TexCoord(0, 0, v1) mesh.Color(236, 226, 234, 255) mesh.AdvanceVertex()
			mesh.Position(c) mesh.TexCoord(0, u1, v1) mesh.Color(236, 226, 234, 255) mesh.AdvanceVertex()
		else
			mesh.Position(a) mesh.TexCoord(0, 0, 0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
			mesh.Position(b) mesh.TexCoord(0, u1, 0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
			mesh.Position(c) mesh.TexCoord(0, u1, v1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
			mesh.Position(d) mesh.TexCoord(0, 0, v1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
		end
	mesh.End()
end


local function dessinerCarte(m, carte)
	m = m * Matrix({ { 1, 0, 0, DECALAGE.x }, { 0, 1, 0, DECALAGE.y }, { 0, 0, 1, DECALAGE.z }, { 0, 0, 0, 1 } })
	local l, h = CARTE_L / 2, CARTE_H / 2
	render.SetMaterial(matDos)
	quad(m, -l, -h, l, h, -EP / 2, 1, 1, true)
	if carte then
		render.SetMaterial(carte.mat)
		quad(m, -l, -h, l, h, EP / 2, carte.u1, carte.v1)
	else
		render.SetMaterial(matDos)
		quad(m, -l, -h, l, h, EP / 2, 1, 1, true)
	end
end

function SWEP:Deploy()
	self.Regarder, self.t, self.RegarderA = false, 0, nil
	return true
end

function SWEP:Holster()
	if KvnTel and KvnTel.Tenir then KvnTel.Tenir.Relacher() end
	return true
end

function SWEP:OnRemove()
	if KvnTel and KvnTel.Tenir and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then KvnTel.Tenir.Relacher() end
end

function SWEP:Think()
	local but = self.Regarder and 1 or 0
	self.t = math.Approach(self.t or 0, but, FrameTime() / 0.3)
end

function SWEP:GetViewModelPosition(pos, ang)
	if not (KvnTel and KvnTel.Tenir) then return pos, ang end
	local t = self.t or 0
	return KvnTel.Tenir.Position(pos, ang, t * t * (3 - 2 * t), BAS, HAUT)
end

function SWEP:PreDrawViewModel(vm)
	if KvnTel and KvnTel.Tenir then KvnTel.Tenir.Doigts(vm) end
end

function SWEP:PostDrawViewModel(vm)
	if not (KvnTel and KvnTel.Tenir) then return end
	local m = KvnTel.Tenir.Matrice(vm)
	if m then dessinerCarte(m, KvnFx.MaCarte) end
	KvnTel.Tenir.DessinerMains()
end

function SWEP:DrawWorldModel() end


hook.Add("PostPlayerDraw", "KvnFx_PapiersEnMain", function(ply)
	local arme = ply:GetActiveWeapon()
	if not IsValid(arme) or arme:GetClass() ~= "kvn_papiers" or not (KvnTel and KvnTel.Tenir) then return end
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
	local m = KvnTel.Tenir.MatriceMonde(ply)
	if m then dessinerCarte(m, ply == LocalPlayer() and KvnFx.MaCarte or nil) end
end)

function SWEP:DrawWorldModelTranslucent() end

surface.CreateFont("KvnFx.AidePapiers", { font = "Kaven Texte Moyen", size = math.max(14, math.floor(ScrH() / 1080 * 17)), weight = 400, antialias = true, extended = true })
function SWEP:DrawHUD()
	local txt = self.Regarder and "Clic droit : baisser la carte" or "Clic gauche : montrer à la personne en face      Clic droit : lire la carte"
	draw.SimpleTextOutlined(txt, "KvnFx.AidePapiers", ScrW() / 2, ScrH() - 74, Color(244, 247, 243, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(7, 17, 21, 170))
end

