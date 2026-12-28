-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/steel/blindage.lua
local ATTACK = {}

ATTACK.ID = "blindage"
ATTACK.Name = "Mur de Fer"
ATTACK.Description = "Un blindage temporaire qui augmente fortement la défense"
ATTACK.Type = "steel"
ATTACK.Icon = "aeris/attacks/steel/steel2.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1

ATTACK.Duration = 6
ATTACK.DefenseMultiplier = 1.5
ATTACK.Model = "models/aeris/combat/blindage/blindage.mdl"
ATTACK.Particle = "[10]_garp_bakuhatsu_add2"
ATTACK.ParticleDuration = 1.5
ATTACK.FadeIn = 0.2
ATTACK.Hold = 0.35
ATTACK.FadeOut = 0.25

local FX_MIN_SCALE = 0.01

util.PrecacheModel(ATTACK.Model)
PrecacheParticleSystem(ATTACK.Particle)

if SERVER then
	util.AddNetworkString("Aeris.Fight:Blindage")
end

local function SyncBlindageHUD(pPlayer, bActive, nDuration)
	if not SERVER or not IsValid(pPlayer) then return end

	net.Start("Aeris.Fight:Blindage")
		net.WriteBool(bActive)
		if bActive then
			net.WriteFloat(nDuration or ATTACK.Duration)
		end
	net.Send(pPlayer)
end

local function GetBuffTimerName(pPlayer)
	return "Aeris.Fight:Blindage:Buff:" .. pPlayer:EntIndex()
end

local function GetFXAnimTimer(ent)
	return "Aeris.Fight:Blindage:FXAnim:" .. ent:EntIndex()
end

local function GetFXLifeTimer(ent)
	return "Aeris.Fight:Blindage:FXLife:" .. ent:EntIndex()
end

local function ClearDefenseBoost(pPlayer)
	if not IsValid(pPlayer) then return end

	timer.Remove(GetBuffTimerName(pPlayer))
	pPlayer.AerisDefenseBoostMult = nil
	pPlayer.AerisDefenseBoostUntil = nil

	if pPlayer.AerisBlindageHudActive then
		pPlayer.AerisBlindageHudActive = nil
		SyncBlindageHUD(pPlayer, false)
	end
end

local function ApplyDefenseBoost(pPlayer)
	if not IsValid(pPlayer) then return end

	local sTimer = GetBuffTimerName(pPlayer)
	timer.Remove(sTimer)

	pPlayer.AerisDefenseBoostMult = ATTACK.DefenseMultiplier
	pPlayer.AerisDefenseBoostUntil = CurTime() + ATTACK.Duration
	pPlayer.AerisBlindageHudActive = true

	SyncBlindageHUD(pPlayer, true, ATTACK.Duration)

	timer.Create(sTimer, ATTACK.Duration, 1, function()
		ClearDefenseBoost(pPlayer)
	end)
end

local function GetModelCenter(ent)
	local vMins, vMaxs = ent:GetModelBounds()
	if not vMins or not vMaxs then
		return vector_origin
	end

	return (vMins + vMaxs) * 0.5
end

local function ApplyCenteredScale(ent, nScale, vCenter)
	nScale = math.max(nScale, FX_MIN_SCALE)
	ent:SetModelScale(nScale, 0)
	ent:SetLocalPos(vCenter * (1 - nScale))
	ent:SetLocalAngles(angle_zero)
end

local function AnimateCenteredScale(ent, nFrom, nTo, nDuration, vCenter, fnDone)
	if not IsValid(ent) then return end

	local sTimer = GetFXAnimTimer(ent)
	local nStart = CurTime()

	timer.Remove(sTimer)
	timer.Create(sTimer, 0, 0, function()
		if not IsValid(ent) then
			timer.Remove(sTimer)

			return
		end

		local nT = math.Clamp((CurTime() - nStart) / math.max(nDuration, 0.01), 0, 1)
		ApplyCenteredScale(ent, Lerp(nT, nFrom, nTo), vCenter)

		if nT < 1 then return end

		timer.Remove(sTimer)
		if fnDone then
			fnDone(ent)
		end
	end)
end

local function ClearBlindageVisuals(pPlayer)
	if not IsValid(pPlayer) then return end

	local entFX = pPlayer.AerisBlindageFX
	if IsValid(entFX) then
		timer.Remove(GetFXAnimTimer(entFX))
		timer.Remove(GetFXLifeTimer(entFX))
		entFX:Remove()
	end

	pPlayer.AerisBlindageFX = nil

	local entParticle = pPlayer.AerisBlindageParticle
	if IsValid(entParticle) then
		entParticle:Remove()
	end

	pPlayer.AerisBlindageParticle = nil
end

local function SpawnBlindageVisuals(pPlayer)
	ClearBlindageVisuals(pPlayer)

	local ent = ents.Create("prop_dynamic")
	if not IsValid(ent) then return end

	ent:SetModel(ATTACK.Model)
	ent:SetPos(pPlayer:GetPos())
	ent:SetAngles(Angle(0, pPlayer:EyeAngles().y, 0))
	ent:Spawn()
	ent:SetSolid(SOLID_NONE)
	ent:SetMoveType(MOVETYPE_NONE)
	ent:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	ent:DrawShadow(false)
	ent:SetParent(pPlayer)

	local vCenter = GetModelCenter(ent)
	ApplyCenteredScale(ent, FX_MIN_SCALE, vCenter)

	pPlayer.AerisBlindageFX = ent

	AnimateCenteredScale(ent, FX_MIN_SCALE, 1, ATTACK.FadeIn, vCenter)

	timer.Create(GetFXLifeTimer(ent), ATTACK.FadeIn + ATTACK.Hold, 1, function()
		if not IsValid(ent) then return end

		AnimateCenteredScale(ent, 1, FX_MIN_SCALE, ATTACK.FadeOut, vCenter, function(entDone)
			if IsValid(entDone) then
				entDone:Remove()
			end

			if IsValid(pPlayer) and pPlayer.AerisBlindageFX == entDone then
				pPlayer.AerisBlindageFX = nil
			end
		end)
	end)

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(pPlayer:GetPos())
	entParticle:SetAngles(angle_zero)
	entParticle:SetParent(pPlayer)
	entParticle:SetLocalPos(vector_origin)
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	pPlayer.AerisBlindageParticle = entParticle
	SafeRemoveEntityDelayed(entParticle, ATTACK.ParticleDuration)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.BlindageCast, true, 0.75, math.random(92, 100))

	ApplyDefenseBoost(pPlayer)
	SpawnBlindageVisuals(pPlayer)
end

hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:Blindage", function(pVictim)
	ClearDefenseBoost(pVictim)
	ClearBlindageVisuals(pVictim)
end)

hook.Add("PlayerDisconnected", "Aeris.Fight:Blindage", function(pPlayer)
	ClearDefenseBoost(pPlayer)
	ClearBlindageVisuals(pPlayer)
end)

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local tBlindageHUD

	hook.Remove("PostDrawOpaqueRenderables", "Aeris.Fight:BlindageFX")
	hook.Remove("PostDrawTranslucentRenderables", "Aeris.Fight:BlindageFX")
	hook.Remove("Think", "Aeris.Fight:BlindageFX")
	hook.Remove("EntityRemoved", "Aeris.Fight:BlindageFX")

	net.Receive("Aeris.Fight:Blindage", function()
		if not net.ReadBool() then
			tBlindageHUD = nil

			return
		end

		tBlindageHUD = {
			start = CurTime(),
			duration = net.ReadFloat()
		}
	end)

	hook.Add("HUDPaint", "Aeris.Fight:Blindage", function()
		if not Aeris.HUD.ShouldDraw() then return end
		if not tBlindageHUD then return end

		local RNDX = Argon and Argon.RNDX
		if not RNDX then return end

		local nElapsed = CurTime() - tBlindageHUD.start
		local nDuration = tBlindageHUD.duration
		if nElapsed >= nDuration then
			tBlindageHUD = nil

			return
		end

		local nLeft = nDuration - nElapsed
		local nFrac = math.Clamp(nLeft / nDuration, 0, 1)

		local mMat = Argon:Material("aeris/fight/effect_bar_hud.png")
		local iW, iH = RY(614), RY(22)
		local iX = ScrW() / 2 - iW / 2
		local iY = ScrH() - RY(100) - iH

		RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(0, 0, 0, 255 * 0.77), mMat)

		if nFrac > 0 then
			Argon:StencilMask(function()
				RNDX.Draw(0, iX, iY, iW * nFrac, iH, color_white)
			end, function()
				RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(81, 137, 155), mMat)
			end)
		end

		draw.SimpleText(
			"Temps restant : " .. ATTACK.Name,
			Aeris:Font(22, "Medium"),
			iX,
			iY - RY(8),
			color_white,
			TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM
		)
		draw.SimpleText(
			string.format("%.1fs", nLeft),
			Aeris:Font(22, "Medium"),
			iX + iW,
			iY - RY(8),
			color_white,
			TEXT_ALIGN_RIGHT,
			TEXT_ALIGN_BOTTOM
		)
	end)
end

