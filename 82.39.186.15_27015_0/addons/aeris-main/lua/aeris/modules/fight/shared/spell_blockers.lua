-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/spell_blockers.lua
Aeris = Aeris or {}
Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.SpellBlockers = Aeris.Fight.SpellBlockers or {}

local OBB_INFLATE = Vector(8, 8, 8)
local SCAN_PADDING = 80
local SEARCH_DELAY = 0.05
local SEARCH_MARGIN = 130
local NEAR_TARGET_DIST_SQR = 100 * 100

local function GetBlockerOwner(ent)
	if not IsValid(ent) then return end

	local pOwner = ent:GetOwner()
	if IsValid(pOwner) then
		return pOwner
	end

	if IsValid(ent.AerisOwner) then
		return ent.AerisOwner
	end
end

local function GetSpellOwner(ent)
	if not IsValid(ent) then return end

	local pOwner = ent:GetOwner()
	if IsValid(pOwner) then
		return pOwner
	end

	if IsValid(ent.AerisOwner) then
		return ent.AerisOwner
	end
end

local function GetBlockerInflate(ent)
	local tInfo = Aeris.Fight.SpellBlockers[ent]
	if tInfo and isvector(tInfo.OBBInflate) then
		return tInfo.OBBInflate
	end

	return OBB_INFLATE
end

function Aeris.Fight.GetSpellBlockerOwner(ent)
	return GetBlockerOwner(ent)
end

function Aeris.Fight.RegisterSpellBlocker(ent, tInfo)
	if not IsValid(ent) then return end

	tInfo = tInfo or {}
	Aeris.Fight.SpellBlockers[ent] = {
		DamageMultiplier = tonumber(tInfo.DamageMultiplier) or 0,
		StopSpells = tInfo.StopSpells ~= false,
		OBBInflate = tInfo.OBBInflate or OBB_INFLATE
	}
end

function Aeris.Fight.UnregisterSpellBlocker(ent)
	local tBlockers = Aeris.Fight.SpellBlockers
	if not tBlockers then return end

	tBlockers[ent] = nil
end

function Aeris.Fight.SegmentCrossesSpellBlocker(ent, vStart, vEnd)
	if not IsValid(ent) then return false end

	local vDelta = vEnd - vStart
	if vDelta:LengthSqr() < 1 then
		return false
	end

	local vInflate = GetBlockerInflate(ent)
	local vHit = util.IntersectRayWithOBB(
		vStart,
		vDelta,
		ent:GetPos(),
		ent:GetAngles(),
		ent:OBBMins() - vInflate,
		ent:OBBMaxs() + vInflate
	)

	return vHit ~= nil
end

function Aeris.Fight.PointInsideSpellBlocker(ent, vPos)
	if not IsValid(ent) then return false end

	local vInflate = GetBlockerInflate(ent)
	local vLocal = ent:WorldToLocal(vPos)
	local vMins = ent:OBBMins() - vInflate
	local vMaxs = ent:OBBMaxs() + vInflate

	return vLocal.x >= vMins.x and vLocal.x <= vMaxs.x
		and vLocal.y >= vMins.y and vLocal.y <= vMaxs.y
		and vLocal.z >= vMins.z and vLocal.z <= vMaxs.z
end

function Aeris.Fight.IsEnemySpellForBlocker(entBlocker, ent)
	if not IsValid(ent) or ent == entBlocker then return false end
	if ent:IsWorld() or ent:IsPlayer() then return false end
	if Aeris.Fight.SpellBlockers[ent] then return false end
	if ent.AerisGardeLarge or ent.AerisRockWall then return false end
	if not isstring(ent.AerisAttackType) or ent.AerisAttackType == "" then return false end

	local pBlockerOwner = GetBlockerOwner(entBlocker)
	if not IsValid(pBlockerOwner) then return false end

	local pSpellOwner = GetSpellOwner(ent)
	if IsValid(pSpellOwner) and pSpellOwner == pBlockerOwner then return false end

	return true
end

function Aeris.Fight.DestroyEnemySpellOnBlocker(entBlocker, ent)
	if not IsValid(ent) then return end

	local pOwner = GetBlockerOwner(entBlocker)
	if IsValid(pOwner) then
		ent.AerisCrossedBlockerOwners = ent.AerisCrossedBlockerOwners or {}
		ent.AerisCrossedBlockerOwners[pOwner] = true
		ent.AerisCrossedGardeOwners = ent.AerisCrossedGardeOwners or {}
		ent.AerisCrossedGardeOwners[pOwner] = true
	end

	ent:Remove()
end

function Aeris.Fight.BlockEnemySpellTouch(entBlocker, ent)
	local tInfo = Aeris.Fight.SpellBlockers[entBlocker]
	if tInfo and tInfo.StopSpells == false then return end
	if not Aeris.Fight.IsEnemySpellForBlocker(entBlocker, ent) then return end

	Aeris.Fight.DestroyEnemySpellOnBlocker(entBlocker, ent)
end

function Aeris.Fight.BlockEnemySpellScan(entBlocker, ent)
	local tInfo = Aeris.Fight.SpellBlockers[entBlocker]
	if tInfo and tInfo.StopSpells == false then return end
	if not Aeris.Fight.IsEnemySpellForBlocker(entBlocker, ent) then return end

	local vPos = ent:WorldSpaceCenter()
	local vPrev = ent.AerisSpellBlockerPrevPos
	ent.AerisSpellBlockerPrevPos = vPos

	local bInside = Aeris.Fight.PointInsideSpellBlocker(entBlocker, vPos)
	if not vPrev then
		if bInside then
			Aeris.Fight.DestroyEnemySpellOnBlocker(entBlocker, ent)
		end

		return
	end

	local bWasInside = Aeris.Fight.PointInsideSpellBlocker(entBlocker, vPrev)
	local bEntered = bInside and not bWasInside
	local bStayingInside = bInside and bWasInside
	local bCrossed = Aeris.Fight.SegmentCrossesSpellBlocker(entBlocker, vPrev, vPos)
	if not bEntered and not bStayingInside and not bCrossed then return end

	Aeris.Fight.DestroyEnemySpellOnBlocker(entBlocker, ent)
end

function Aeris.Fight.ScanSpellBlocker(entBlocker)
	if not IsValid(entBlocker) then return end

	local nRadius = entBlocker:BoundingRadius() + SCAN_PADDING
	if nRadius < SCAN_PADDING then
		nRadius = SCAN_PADDING + 64
	end

	local tInfo = Aeris.Fight.SpellBlockers[entBlocker]
	if CurTime() >= (tInfo.NextSearch or 0) then
		tInfo.NextSearch = CurTime() + SEARCH_DELAY
		tInfo.NearSpells = {}
		for _, ent in ipairs(ents.FindInSphere(entBlocker:WorldSpaceCenter(), nRadius + SEARCH_MARGIN)) do
			if Aeris.Fight.IsEnemySpellForBlocker(entBlocker, ent) then table.insert(tInfo.NearSpells, ent) end
		end
	end

	for _, ent in ipairs(tInfo.NearSpells) do
		Aeris.Fight.BlockEnemySpellScan(entBlocker, ent)
	end
end

hook.Add("OnEntityCreated", "aeris/fight/watch-new-spells", function(ent)
	for _, tInfo in pairs(Aeris.Fight.SpellBlockers) do
		if tInfo.NearSpells then table.insert(tInfo.NearSpells, ent) end
	end
end)

function Aeris.Fight.DoesProjectileCrossEnemySpellBlocker(vStart, vEnd, pOwner)
	local tBlockers = Aeris.Fight.SpellBlockers
	if not tBlockers then return false end

	for entBlocker in pairs(tBlockers) do
		if not IsValid(entBlocker) then
			tBlockers[entBlocker] = nil
			continue
		end

		local pBlockerOwner = GetBlockerOwner(entBlocker)
		if not IsValid(pBlockerOwner) then continue end
		if IsValid(pOwner) and pBlockerOwner == pOwner then continue end
		if not Aeris.Fight.SegmentCrossesSpellBlocker(entBlocker, vStart, vEnd) then continue end

		return true
	end

	return false
end

local function ResolveDamagePath(eTarget, tDmg, pAttacker, eInflictor)
	local vEnd = eTarget:WorldSpaceCenter()
	local vStart

	if IsValid(pAttacker) and pAttacker ~= eTarget then
		vStart = pAttacker:EyePos()
	elseif IsValid(eInflictor) and not eInflictor:IsWorld() and eInflictor ~= eTarget then
		vStart = eInflictor:WorldSpaceCenter()
	else
		local vDmgPos = tDmg:GetDamagePosition()
		if vDmgPos and not vDmgPos:IsZero() and vDmgPos:DistToSqr(vEnd) > 1 then
			vStart = vDmgPos
		else
			return
		end
	end

	if IsValid(eInflictor)
		and not eInflictor:IsWorld()
		and eInflictor ~= eTarget
		and IsValid(pAttacker)
		and pAttacker ~= eTarget
	then
		local vInflictor = eInflictor:WorldSpaceCenter()
		if vInflictor:DistToSqr(vEnd) > NEAR_TARGET_DIST_SQR then
			vStart = vInflictor
		end
	end

	return vStart, vEnd
end

function Aeris.Fight.ApplySpellBlockerDamage(eTarget, tDmg, pAttacker, eInflictor)
	local tBlockers = Aeris.Fight.SpellBlockers
	if not tBlockers then return end

	local nBestMult
	local tCrossedOwners = IsValid(eInflictor) and (
		eInflictor.AerisCrossedBlockerOwners or eInflictor.AerisCrossedGardeOwners
	)

	if tCrossedOwners and tCrossedOwners[eTarget] then
		for entBlocker, tInfo in pairs(tBlockers) do
			if not IsValid(entBlocker) then
				tBlockers[entBlocker] = nil
				continue
			end

			if GetBlockerOwner(entBlocker) ~= eTarget then continue end

			local nMult = tInfo.DamageMultiplier or 0
			if not nBestMult or nMult < nBestMult then
				nBestMult = nMult
			end
		end

		if nBestMult then
			tDmg:SetDamage(tDmg:GetDamage() * nBestMult)
		end

		return
	end

	local vStart, vEnd = ResolveDamagePath(eTarget, tDmg, pAttacker, eInflictor)
	if not vStart then return end

	for entBlocker, tInfo in pairs(tBlockers) do
		if not IsValid(entBlocker) then
			tBlockers[entBlocker] = nil
			continue
		end

		if GetBlockerOwner(entBlocker) ~= eTarget then continue end
		if not Aeris.Fight.SegmentCrossesSpellBlocker(entBlocker, vStart, vEnd) then continue end

		local nMult = tInfo.DamageMultiplier or 0
		if not nBestMult or nMult < nBestMult then
			nBestMult = nMult
		end
	end

	if nBestMult then
		tDmg:SetDamage(tDmg:GetDamage() * nBestMult)
	end
end

function Aeris.Fight.ShouldStopSpellSegment(vStart, vEnd, pOwner)
	if Aeris.Fight.DoesProjectileCrossEnemySpellBlocker
		and Aeris.Fight.DoesProjectileCrossEnemySpellBlocker(vStart, vEnd, pOwner)
	then
		return true
	end

	return false
end

