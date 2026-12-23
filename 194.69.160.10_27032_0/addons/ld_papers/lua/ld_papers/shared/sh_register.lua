-- oink.industries
-- lua source: addons/ld_papers/lua/ld_papers/shared/sh_register.lua
-- LD_Papers · register themes / approvers / kinds on LD_Docs
LD_Papers = LD_Papers or {}

local function cfg()
	return LD_Papers.Config or {}
end

local function registerAll()
	if not LD_Docs or not LD_Docs.RegisterKind then return false end

	LD_Docs.RegisterTheme("actualite", {
		label = "Actualite",
		kinds = { "site_news" },
	})

	LD_Docs.RegisterTheme("general", {
		label = "General",
		kinds = { "xp_report" },
	})

	LD_Docs.RegisterApprover("news_moderator", {
		label = "Moderateur Actualites",
		match = function(ply, doc)
			return LD_Papers.HasJobCommand(ply, cfg().NewsApproverJobs)
		end,
	})

	LD_Docs.RegisterApprover("report_peer", {
		label = "Relecture pair",
		match = function(ply, doc)
			return LD_Papers.HasJobCommand(ply, cfg().ReportPeerJobs)
		end,
	})

	LD_Docs.RegisterApprover("report_supervisor", {
		label = "Superviseur rapports",
		match = function(ply, doc)
			return LD_Papers.HasJobCommand(ply, cfg().ReportSupervisorJobs)
		end,
	})

	LD_Docs.RegisterKind("site_news", {
		label = "Actualite site",
		feed = true,
		ownerField = true,
		sync = "request",
		canCreate = function(ply)
			return LD_Papers.HasJobCommand(ply, cfg().NewsCreatorJobs)
		end,
		canEdit = function(ply, doc)
			if LD_Docs.IsEditor(ply) then return true end
			if not doc then return LD_Papers.HasJobCommand(ply, cfg().NewsCreatorJobs) end
			local sid = ply:SteamID64() or ""
			if doc.owner == sid and (doc.status == "draft" or doc.status == "rejected") then
				return true
			end
			return false
		end,
		canRead = function(ply, doc)
			if LD_Docs.IsEditor(ply) then return true end
			if not doc then return true end
			if doc.status == "approved" then return true end
			local sid = ply:SteamID64() or ""
			if doc.owner == sid then return true end
			if doc.status == "pending" and LD_Papers.HasJobCommand(ply, cfg().NewsApproverJobs) then
				return true
			end
			return false
		end,
		canDelete = function(ply, doc)
			if LD_Docs.IsEditor(ply) then return true end
			if not doc then return false end
			return doc.owner == (ply:SteamID64() or "") and (doc.status == "draft" or doc.status == "rejected")
		end,
		workflow = {
			steps = {
				{ id = "review", label = "Validation", anyOf = { "news_moderator" } },
			},
		},
		template = function()
			local d = LD_Docs.NewDocument("site_news", "Nouvelle actualite")
			d.theme = "actualite"
			return d
		end,
	})

	LD_Docs.RegisterKind("xp_report", {
		label = "Rapport d'experience",
		ownerField = true,
		sync = "request",
		canCreate = function(ply)
			return LD_Papers.HasJobCommand(ply, cfg().ReportCreatorJobs)
		end,
		canEdit = function(ply, doc)
			if LD_Docs.IsEditor(ply) then return true end
			if not doc then return LD_Papers.HasJobCommand(ply, cfg().ReportCreatorJobs) end
			local sid = ply:SteamID64() or ""
			if doc.owner == sid and (doc.status == "draft" or doc.status == "rejected") then
				return true
			end
			return false
		end,
		canRead = function(ply, doc)
			if LD_Docs.IsEditor(ply) then return true end
			if not doc then return true end
			if doc.status == "approved" then return true end
			local sid = ply:SteamID64() or ""
			if doc.owner == sid then return true end
			if doc.status == "pending" then
				if LD_Papers.HasJobCommand(ply, cfg().ReportPeerJobs) then return true end
				if LD_Papers.HasJobCommand(ply, cfg().ReportSupervisorJobs) then return true end
			end
			return false
		end,
		canDelete = function(ply, doc)
			if LD_Docs.IsEditor(ply) then return true end
			if not doc then return false end
			return doc.owner == (ply:SteamID64() or "") and (doc.status == "draft" or doc.status == "rejected")
		end,
		workflow = {
			steps = {
				{ id = "peer", label = "Relecture pair", anyOf = { "report_peer", "report_supervisor" } },
				{ id = "publish", label = "Publication", anyOf = { "report_supervisor" } },
			},
		},
		template = function()
			local d = LD_Docs.NewDocument("xp_report", "Rapport d'experience")
			d.theme = "general"
			d.blocks = {
				LD_Docs.NewBlock("heading", { text = "Rapport d'experience", level = 1 }),
				LD_Docs.NewBlock("meta", { key = "sujet", value = "" }),
				LD_Docs.NewBlock("paragraph", { text = "" }),
			}
			return d
		end,
	})

	return true
end

function LD_Papers.EnsureRegistered()
	if LD_Papers._registered then return true end
	if registerAll() then
		LD_Papers._registered = true
		return true
	end
	return false
end

hook.Add("InitPostEntity", "LD_Papers.Register", function()
	LD_Papers.EnsureRegistered()
end)

-- Early attempt (LD_Docs loads alphabetically before ld_papers)
timer.Simple(0, function()
	LD_Papers.EnsureRegistered()
end)

