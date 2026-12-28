-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fire/disque_de_feu.lua
local ATTACK = {}

ATTACK.ID = "disque_de_feu"
ATTACK.Name = "Roue de feu"
ATTACK.Description = "Un disque de feu rotatif qui brûle les ennemis sur sa trajectoire"
ATTACK.Type = "fire"
ATTACK.Icon = "aeris/attacks/fire/fire2.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 4
ATTACK.Radius = 75
ATTACK.Duration = 5
ATTACK.TickInterval = 0.5
ATTACK.BurnDamage = 2
ATTACK.BurnTime = 7
ATTACK.BurnTickInterval = 0.5
ATTACK.Particle = "[2]_fire_disk"

if SERVER then
	util.AddNetworkString("Aeris.Fight:DisqueDeFeu")
end

local function SyncDiskHUD(pPlayer, bActive, nDuration)
	if not SERVER or not IsValid(pPlayer) then return end

	net.Start("Aeris.Fight:DisqueDeFeu")
		net.WriteBool(bActive)
		if bActive then
			net.WriteFloat(nDuration or ATTACK.Duration)
		end
	net.Send(pPlayer)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_fist")

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(pPlayer:GetPos())
	entParticle:SetAngles(Angle(0, 0, 0))
	entParticle:SetParent(pPlayer)
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	local sTimer = "Aeris.Fight:DisqueDeFeu:" .. pPlayer:SteamID64()
	local nEndTime = CurTime() + ATTACK.Duration
	local tHitPlayers = {}
	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.FireBreathLoop, true, 0.65, 105)

	timer.Remove(sTimer)
	SyncDiskHUD(pPlayer, true, ATTACK.Duration)
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.FireCast, true, 0.95, math.random(96, 104))

	local function StopDisk()
		timer.Remove(sTimer)
		Aeris.Fight.StopLoopSound(sndLoop)

		if IsValid(entParticle) then
			entParticle:Remove()
		end

		if IsValid(pPlayer) then
			SyncDiskHUD(pPlayer, false)
		end
	end

	local function TickDisk()
		if not IsValid(pPlayer) or not pPlayer:Alive() or not IsValid(entParticle) or CurTime() >= nEndTime then
			StopDisk()

			return
		end

		local vPos = pPlayer:GetPos()

		for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.Radius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end

			local dmg = DamageInfo()
			dmg:SetDamage(ATTACK.Damage)
			dmg:SetAttacker(pPlayer)
			dmg:SetInflictor(entParticle)
			dmg:SetDamageType(DAMAGE_ORANGE)
			dmg:SetDamagePosition(ent:GetPos())
			ent:TakeDamageInfo(dmg)
			Aeris.Fight.PlaySound(ent, Aeris.Fight.Sounds.FireHit, true, math.Rand(0.7, 0.95), math.random(95, 110))

			if not tHitPlayers[ent] then
				tHitPlayers[ent] = true
				Aeris.Fight.Status.ApplyBurn(
					ent,
					ATTACK.BurnTime,
					pPlayer,
					entParticle,
					ATTACK.BurnDamage,
					ATTACK.BurnTickInterval,
					false
				)
			end
		end
	end

	TickDisk()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickDisk)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
	local tDiskHUD

	net.Receive("Aeris.Fight:DisqueDeFeu", function()
		if not net.ReadBool() then
			tDiskHUD = nil

			return
		end

		tDiskHUD = {
			start = CurTime(),
			duration = net.ReadFloat(),
		}
	end)

	hook.Add("HUDPaint", "Aeris.Fight:DisqueDeFeu", function()
		if not Aeris.HUD.ShouldDraw() then return end
		if not tDiskHUD then return end

		local RNDX = Argon and Argon.RNDX
		if not RNDX then return end

		local nElapsed = CurTime() - tDiskHUD.start
		local nDuration = tDiskHUD.duration
		if nElapsed >= nDuration then
			tDiskHUD = nil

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
				RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(255, 120, 40), mMat)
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

