-- oink.industries
-- lua source: addons/ark_camera/lua/catmullromcams/stools/sh_linker.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local STool = {}

CatmullRomCams.SToolMethods.Linker = STool

STool.EntA = nil

local Hackz = {}

function STool.LeftClick(self, trace)
	if not self:ValidTrace(trace) then return end
	if CLIENT then return true end

	local ply   = self:GetOwner()
	local plyID = ply:UniqueID()

	if trace.Entity.UndoData.PID ~= plyID then return end

	if not Hackz[ply] then
		Hackz[ply] = trace.Entity.UndoData.Key

		self:SetStage(1)

		return true
	else
		local newkey        = trace.Entity.UndoData.Key
		if newkey == Hackz[ply] then return end   -- 20/12 : une piste reliee a elle-meme tournait en rond sans fin (GetPointData)

		local newcontroller = CatmullRomCams.Tracks[plyID][newkey][1]
		local newtrackcount = #CatmullRomCams.Tracks[plyID][newkey]

		local tbl_track     = {}

		for k, v in ipairs(CatmullRomCams.Tracks[plyID][Hackz[ply]]) do
			if k == 1 then
				v:SetNWBool("IsMasterController", false)
				v:SetNWEntity("ControllingPlayer", NULL)

				local last_cam = CatmullRomCams.Tracks[plyID][newkey][newtrackcount]
				last_cam:DeleteOnRemove(v)
				last_cam:SetNWEntity("ChildCamera", v)
			end

			v.UndoData.Key = newkey
			v.UndoData.TrackIndex = newtrackcount + k

			v:SetNWEntity("MasterController", newcontroller)

			tbl_track[newtrackcount + k] = v
		end

		CatmullRomCams.Tracks[plyID][Hackz[ply]] = {}

		table.Merge(CatmullRomCams.Tracks[plyID][Hackz[ply]], tbl_track)

		self:SetStage(0)
		Hackz[ply] = nil

		return true
	end
end

function STool.RightClick(self, trace)
	if not self:ValidTrace(trace) then return end
end

function STool.Reload(self, trace)
	if self:GetStage() == 1 then
		self:SetStage(0)

		Hackz[self:GetOwner()] = nil

		return true
	end
end

function STool.Think(self)
	if SERVER then return end
end

function STool.BuildCPanel(panel)
end

