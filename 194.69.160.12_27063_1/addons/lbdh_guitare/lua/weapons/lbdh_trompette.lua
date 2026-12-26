-- oink.industries
-- lua source: addons/lbdh_guitare/lua/weapons/lbdh_trompette.lua
-- Trompette LBDH. Modele repris de « GInstruments » (Workshop 3701598969, retire de Steam : son contenu est
-- livre par nos packs, sous models/w_trumpet.mdl, models/v_trumpet.mdl, materials/models/v_trumpet/).
-- Pas de MIDI ni de liste blanche d'URL comme l'addon d'origine : de vrais enregistrements (domaine public),
-- choisis dans la meme roue que la guitare (lbdh_guitare/cl_menu.lua), entendus par tous autour.
--   Clic gauche : jouer l'air retenu - Clic droit : la roue - R : arreter.
-- Le jeu et le reseau sont ceux de la guitare (LBDH_Guitare.SWEP, sh_guitare.lua) ; la pose en troisieme
-- personne est dans cl_pose.lua (PoserTrompette).

AddCSLuaFile()

local G = LBDH_Guitare
if not G or not G.SWEP then
	ErrorNoHalt("[lbdh_trompette] lbdh_guitare absent : trompette non chargee\n")
	return
end

for k, v in pairs(G.SWEP) do SWEP[k] = v end

SWEP.PrintName = "Trompette"
SWEP.Author = "LBDH"
SWEP.Instructions = "Clic gauche : jouer - Clic droit : choisir l'air - R : arrêter"
SWEP.Category = "LBDH"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 2
SWEP.SlotPos = 5
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/v_trumpet.mdl"
SWEP.WorldModel = "models/w_trumpet.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.HoldType = "normal"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Ammo = "none"
SWEP.Primary.Automatic = false
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Automatic = false

SWEP.LBDH_Guitare = true   -- reconnue par le reseau de la roue (sh_guitare.lua, ArmeDe)

-- Clic gauche : pas de geste d'attaque de la guitare, la vue 1re personne suit l'air (Think).
local Jouer = G.SWEP.PrimaryAttack
function SWEP:PrimaryAttack()
	Jouer(self)
end

-- Vue 1re personne : trompette levee pendant l'air (idle_active), un piston enfonce au rythme de l'air
-- (button1 a 3), trompette baissee sinon (idle). Seulement chez le porteur.
local Penser = G.SWEP.Think
function SWEP:Think()
	Penser(self)
	if SERVER then return end
	local owner = self:GetOwner()
	if owner ~= LocalPlayer() then return end
	local vm = owner:GetViewModel(0)
	if not IsValid(vm) or vm:GetModel() ~= self.ViewModel then return end

	local joue = CurTime() < self:GetNW2Float("lbdh_guitare_fin", 0)
	local now = CurTime()
	if joue then
		local m = G.Morceaux[self:GetNW2String("lbdh_guitare_air", "")]
		local pas = 1 / (((m and m.tempo) or 2) * 1.5)
		if (self.LBDH_TrProchain or 0) <= now then
			self.LBDH_TrProchain = now + pas * (0.75 + math.random() * 0.5)
			local seq = vm:LookupSequence("button" .. math.random(1, 3))
			if seq and seq >= 0 then
				vm:SendViewModelMatchingSequence(seq)
				vm:SetPlaybackRate(1)
			end
		end
		self.LBDH_TrJoue = true
	elseif self.LBDH_TrJoue then
		self.LBDH_TrJoue = false
		local seq = vm:LookupSequence("idle")
		if seq and seq >= 0 then vm:SendViewModelMatchingSequence(seq) end
	end
end

function SWEP:Deploy()
	self:SetHoldType("normal")
	self.LBDH_TrJoue = false
	self:SendWeaponAnim(ACT_VM_IDLE)
	return true
end

