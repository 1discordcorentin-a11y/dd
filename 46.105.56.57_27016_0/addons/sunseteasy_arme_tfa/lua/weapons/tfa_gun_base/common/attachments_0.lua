-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/common/attachments.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

local ATT_DIMENSION
local ATT_MAX_SCREEN_RATIO = 1 / 3
local tableCopy = table.Copy

SWEP.Attachments = {} --[MDL_ATTACHMENT] = = { offset = { 0, 0 }, atts = { "sample_attachment_1", "sample_attachment_2" }, sel = 1, order = 1 } --offset will move the offset the display from the weapon attachment when using CW2.0 style attachment display --atts is a table containing the visible attachments --sel allows you to have an attachment pre-selected, and is used internally by the base to show which attachment is selected in each category. --order is the order it will appear in the TFA style attachment menu
SWEP.AttachmentCache = {} --["att_name"] = true
SWEP.AttachmentTableCache = {}
SWEP.AttachmentCount = 0
SWEP.AttachmentDependencies = {} --{["si_acog"] = {"bg_rail"}}
SWEP.AttachmentExclusions = {} --{ ["si_iron"] = {"bg_heatshield"} }
SWEP.AttachmentTableOverride = {}

local att_enabled_cv = GetConVar("sv_tfa_attachments_enabled")

function SWEP:RemoveUnusedAttachments()
	local self2 = GetTable(self)
	for k, v in pairs(self2.Attachments) do
		if v.atts then
			local t = {}
			local i = 1

			for _, b in pairs(v.atts) do
				if TFA.Attachments.Atts[b] then
					t[i] = b
					i = i + 1
				end
			end

			v.atts = tableCopy(t)
		end

		if #v.atts <= 0 then
			self2.Attachments[k] = nil
		end
	end
end

local function select_function_table(target)
	-- idk
	local found_table

	for i_index, base_value in pairs(target) do
		if istable(base_value) then
			found_table = base_value
		end
	end

	if not found_table then
		found_table = {}
		table.insert(target, found_table)
	end

	return found_table
end

local function get(path, target)
	if #path == 1 then
		return target[path[1]]
	end

	local _target = target[path[1]]

	if _target == nil then
		target[path[1]] = {}
		_target = target[path[1]]
	end

	for i = 2, #path do
		if not istable(_target) then
			return
		end

		if _target[path[i]] == nil then _target[path[i]] = {} end

		if istable(_target[path[i]]) and _target[path[i]].functionTable and i ~= #path then
			_target = select_function_table(_target[path[i]])
		else
			_target = _target[path[i]]
		end
	end

	return _target
end

local function set(path, target, value)
	if #path == 1 then
		target[path[1]] = value
		return value
	end

	local _target = target[path[1]]

	if _target == nil then
		target[path[1]] = {}
		_target = target[path[1]]
	end

	for i = 2, #path - 1 do
		if not istable(_target) then
			return value
		end

		if _target[path[i]] == nil then _target[path[i]] = {} end

		if _target[path[i]].functionTable then
			_target = select_function_table(_target[path[i]])
		else
			_target = _target[path[i]]
		end
	end

	if istable(_target) then
		if istable(_target[path[#path]]) and _target[path[#path]].functionTable then
			table.insert(select_function_table(_target[path[#path]]), value)
		else
			_target[path[#path]] = value
		end
	end

	return value
end

local function CloneTableRecursive(source, target, root, source_version, target_version)
	for index, value in pairs(source) do
		local _root = root == "" and index or (root .. "." .. index)

		-- merge two tables
		if istable(value) then
			local baseTable = get(TFA.GetStatPath(_root, source_version, target_version), target)

			-- target is a function table
			if istable(baseTable) and baseTable.functionTable then
				local found_table

				for i_index, base_value in pairs(baseTable) do
					if istable(base_value) then
						found_table = base_value
					end
				end

				if not found_table then
					found_table = {}
					table.insert(baseTable, 1, found_table)
				end

				CloneTableRecursive(value, target, _root, source_version, target_version)
			-- target is a regular table
			else
				if not istable(baseTable) then
					set(TFA.GetStatPath(_root, source_version, target_version), target, {})
				end

				CloneTableRecursive(value, target, _root, source_version, target_version)
			end
		-- final value is determined by function
		elseif isfunction(value) then
			local temp
			local get_path = TFA.GetStatPath(_root, source_version, target_version)
			local get_table = get(get_path, target)

			if get_table ~= nil and not istable(get_table) then
				temp = get_table
			end

			local get_value = not istable(get_table) and set(get_path, target, {}) or get_table

			-- mark this table as function based
			get_value.functionTable = true

			if temp ~= nil then
				-- insert variable that was there before
				table.insert(get_value, temp)
			end

			-- insert function
			table.insert(get_value, value)
		-- final value is a scalar
		else
			local get_table = get(TFA.GetStatPath(_root, source_version, target_version), target)

			if istable(get_table) and get_table.functionTable then
				table.insert(get_table, 1, value)
			else
				set(TFA.GetStatPath(_root, source_version, target_version), target, value)
			end
		end
	end
end

function SWEP:BuildAttachmentCache()
	local self2 = GetTable(self)
	self2.AttachmentCount = 0

	for k, v in pairs(self2.Attachments) do
		if v.atts then
			for l, b in pairs(v.atts) do
				self2.AttachmentCount = self2.AttachmentCount + 1
				self2.AttachmentCache[b] = (v.sel == l) and k or false
			end
		end
	end

	table.Empty(self2.AttachmentTableCache)

	for attName, sel in pairs(self2.AttachmentCache) do
		if not sel then goto CONTINUE end
		if not TFA.Attachments.Atts[attName] then goto CONTINUE end

		local srctbl = TFA.Attachments.Atts[attName].WeaponTable

		if istable(srctbl) then
			CloneTableRecursive(srctbl, self2.AttachmentTableCache, "", TFA.Attachments.Atts[attName].TFADataVersion or 0, self2.TFADataVersion or 0)
		end

		if istable(self2.AttachmentTableOverride[attName]) then
			CloneTableRecursive(self2.AttachmentTableOverride[attName], self2.AttachmentTableCache, "", self2.TFADataVersion or 0, self2.TFADataVersion or 0)
		end

		::CONTINUE::
	end

	self2.ClearStatCache(self)
	self2.ClearMaterialCache(self)

	if CLIENT then
		self2.ResetKeyBindHintAlpha(self, true)
	end
end

function SWEP:IsAttached(attn)
	return isnumber(self.AttachmentCache[attn])
end

local tc

function SWEP:CanAttach(attn, detaching)
	local retVal

	if detaching then
		retVal = hook.Run("TFA_PreCanDetach", self, attn)
	else
		retVal = hook.Run("TFA_PreCanAttach", self, attn)
	end

	if retVal ~= nil then return retVal end

	local self2 = GetTable(self)

	if not self2.HasBuiltMutualExclusions then
		tc = tableCopy(self2.AttachmentExclusions)

		for k, v in pairs(tc) do
			if k ~= "BaseClass" then
				for _, b in pairs(v) do
					self2.AttachmentExclusions[b] = self2.AttachmentExclusions[b] or {}

					if not table.HasValue(self2.AttachmentExclusions[b]) then
						self2.AttachmentExclusions[b][#self2.AttachmentExclusions[b] + 1] = k
					end
				end
			end
		end

		self2.HasBuiltMutualExclusions = true
	end

	if att_enabled_cv and not att_enabled_cv:GetBool() then return false end

	if self2.AttachmentExclusions[attn] then
		for _, v in pairs(self2.AttachmentExclusions[attn]) do
			if not detaching and self2.IsAttached(self, v) then
				return false
			end
		end
	end

	if not detaching and self2.AttachmentDependencies[attn] then
		local t = self2.AttachmentDependencies[attn]

		if isstring(t) then
			if t ~= "BaseClass" and not self2.IsAttached(self, t) then return false end
		elseif istable(t) then
			t.type = t.type or "OR"

			if t.type == "AND" then
				for k, v in pairs(self2.AttachmentDependencies[attn]) do
					if k ~= "BaseClass" and k ~= "type" and not self2.IsAttached(self, v) then return false end
				end
			else
				local cnt = 0

				for k, v in pairs(self2.AttachmentDependencies[attn]) do
					if k ~= "BaseClass" and k ~= "type" and self2.IsAttached(self, v) then
						cnt = cnt + 1
					end
				end

				if cnt == 0 then return false end
			end
		end
	end

	local atTable = TFA.Attachments.Atts[attn]

	if atTable then
		if detaching then
			if atTable.CanDetach and not atTable.CanDetach(self) then return false end
		else
			if not atTable:CanAttach(self) then return false end
		end
	end

	local retVal2

	if detaching then
		retVal2 = hook.Run("TFA_CanDetach", self, attn)
	else
		retVal2 = hook.Run("TFA_CanAttach", self, attn)
	end

	if retVal2 ~= nil then return retVal2 end
	return true
end

local ATTACHMENT_SORTING_DEPENDENCIES = false

function SWEP:ForceAttachmentReqs(attn)
	local self2 = GetTable(self)
	if not ATTACHMENT_SORTING_DEPENDENCIES then
		ATTACHMENT_SORTING_DEPENDENCIES = true
		local related = {}

		for k, v in pairs(self2.AttachmentDependencies) do
			if istable(v) then
				for _, b in pairs(v) do
					if k == attn then
						related[b] = true
					elseif b == attn then
						related[k] = true
					end
				end
			elseif isstring(v) then
				if k == attn then
					related[v] = true
				elseif v == attn then
					related[k] = true
				end
			end
		end

		for k, v in pairs(self2.AttachmentExclusions) do
			if istable(v) then
				for _, b in pairs(v) do
					if k == attn then
						related[b] = true
					elseif b == attn then
						related[k] = true
					end
				end
			elseif isstring(v) then
				if k == attn then
					related[v] = true
				elseif v == attn then
					related[k] = true
				end
			end
		end

		for k, v in pairs(self2.AttachmentCache) do
			if v and related[k] and not self2.CanAttach(self, k) then
				self2.SetTFAAttachment(self, v, 0, true, true)
			end
		end

		ATTACHMENT_SORTING_DEPENDENCIES = false
	end
end

do
	local self3, att_neue, att_old

	local function attach()
		att_neue:Attach(self3)
	end

	local function detach()
		att_old:Detach(self3)
	end

	function SWEP:SetTFAAttachment(cat, id, nw, force)
		self3 = self
		local self2 = GetTable(self)

		if not self2.Attachments[cat] then return false end

		if isstring(id) then
			if id == "" then
				id = -1
			else
				id = table.KeyFromValue(self2.Attachments[cat].atts, id)
				if not id then return false end
			end
		end

		if id <= 0 and self2.Attachments[cat].default and type(self2.Attachments[cat].default) == "string" and self2.Attachments[cat].default ~= "" then
			return self2.SetTFAAttachment(self, cat, self2.Attachments[cat].default, nw, force)
		end

		local attn = self2.Attachments[cat].atts[id] or ""
		local attn_old = self2.Attachments[cat].atts[self2.Attachments[cat].sel or -1] or ""
		if SERVER and id > 0 and not (force or self2.CanAttach(self, attn)) then return false end
		if SERVER and id <= 0 and not (force or self2.CanAttach(self, attn_old, true)) then return false end

		if id ~= self2.Attachments[cat].sel then
			att_old = TFA.Attachments.Atts[self2.Attachments[cat].atts[self2.Attachments[cat].sel] or -1]
			local detach_status = att_old == nil

			if att_old then
				detach_status = ProtectedCall(detach)

				if detach_status then
					hook.Run("TFA_Attachment_Detached", self, attn_old, att_old, cat, id, force)
				end
			end

			att_neue = TFA.Attachments.Atts[self2.Attachments[cat].atts[id] or -1]
			local attach_status = att_neue == nil

			if detach_status then
				if att_neue then
					attach_status = ProtectedCall(attach)

					if attach_status then
						hook.Run("TFA_Attachment_Attached", self, attn, att_neue, cat, id, force)
					end
				end
			end

			if detach_status and attach_status then
				if id > 0 then
					self2.Attachments[cat].sel = id
				else
					self2.Attachments[cat].sel = nil
				end
			end
		end

		self2.BuildAttachmentCache(self)
		self2.ForceAttachmentReqs(self, (id > 0) and attn or attn_old)

		if nw then
			if SERVER then
				TFA.Attachments.NetworkAttachmentToPVS(self, cat, attn, nw)
			else
				TFA.Attachments.RequestAttachment(self, cat, attn)
			end
		end

		return true
	end
end

function SWEP:Attach(attname, force)
	if not attname or not IsValid(self) then return false end
	local self2 = GetTable(self)
	if self2.AttachmentCache[attname] == nil then return false end

	for cat, tbl in pairs(self2.Attachments) do
		local atts = tbl.atts

		for id, att in ipairs(atts) do
			if att == attname then return self2.SetTFAAttachment(self, cat, id, true, force) end
		end
	end

	return false
end

function SWEP:Detach(attname, force)
	if not attname or not IsValid(self) then return false end
	local self2 = GetTable(self)
	local cat = self2.AttachmentCache[attname]
	if not cat then return false end

	return self2.SetTFAAttachment(self, cat, 0, true, force)
end

function SWEP:RandomizeAttachments(force)
	local self2 = GetTable(self)
	for key, slot in pairs(self2.AttachmentCache) do
		if slot then
			self2.Detach(self, key)
		end
	end

	for category, def in pairs(self2.Attachments) do
		if istable(def) and istable(def.atts) and #def.atts > 0 then
			if math.random() > 0.3 then
				local randkey = math.random(1, #def.atts)
				self2.SetTFAAttachment(self, category, randkey, true, force)
			end
		end
	end
end

local attachments_sorted_alphabetically = GetConVar("sv_tfa_attachments_alphabetical")

function SWEP:InitAttachments()
	local self2 = GetTable(self)
	if self2.HasInitAttachments then return end
	hook.Run("TFA_PreInitAttachments", self)
	self2.HasInitAttachments = true

	for k, v in pairs(self2.Attachments) do
		if type(k) == "string" then
			local tatt = self2.VMIV(self) and self2.OwnerViewModel:LookupAttachment(k) or ENTITY.LookupAttachment(self, k)

			if tatt > 0 then
				self2.Attachments[tatt] = v
			end

			self2.Attachments[k] = nil
		elseif (not attachments_sorted_alphabetically) and attachments_sorted_alphabetically:GetBool() then
			local sval = v.atts[v.sel]

			table.sort(v.atts, function(a, b)
				local aname = ""
				local bname = ""
				local att_a = TFA.Attachments.Atts[a]

				if att_a then
					aname = att_a.Name or a
				end

				local att_b = TFA.Attachments.Atts[b]

				if att_b then
					bname = att_b.Name or b
				end

				return aname < bname
			end)

			if sval then
				v.sel = table.KeyFromValue(v.atts, sval) or v.sel
			end
		end
	end

	for k, v in pairs(self2.Attachments) do
		if v.sel then
			local vsel = v.sel
			v.sel = nil

			if type(vsel) == "string" then
				vsel = table.KeyFromValue(v.atts, vsel) or tonumber(vsel)

				if not vsel then goto CONTINUE end
			end

			timer.Simple(0, function()
				if IsValid(self) and self.SetTFAAttachment then
					self:SetTFAAttachment(k, vsel, false)
				end
			end)
		end

		::CONTINUE::
	end

	hook.Run("TFA_PostInitAttachments", self)
	self2.RemoveUnusedAttachments(self)
	self2.BuildAttachmentCache(self)
	hook.Run("TFA_FinalInitAttachments", self)

	self2.RestoreAttachments(self)
end

local cv_persist_enable = GetConVar("cl_tfa_attachments_persist_enabled")

-- SUNSET CUSTOM 25/09/2026 : accessoires payants et perdus a la mort
-- (tfa_sunset_accessoires.lua) : plus de sauvegarde ni de remise automatique,
-- sinon chaque arme recue redemanderait (et ferait payer) les accessoires.
local sunset_accessoires_payants = true

function SWEP:SaveAttachments()
	if sunset_accessoires_payants then return end
	if not CLIENT or not cv_persist_enable:GetBool() then return end

	TFA.SetSavedAttachments(self)
end

function SWEP:RestoreAttachments()
	if sunset_accessoires_payants then return end
	if not CLIENT or not cv_persist_enable:GetBool() then return end

	for cat, id in pairs(TFA.GetSavedAttachments(self) or {}) do
		self:SetTFAAttachment(cat, id, true, true)
	end
end

function SWEP:GenerateVGUIAttachmentTable()
	local self2 = GetTable(self)
	self2.VGUIAttachments = {}
	local keyz = table.GetKeys(self2.Attachments)
	table.RemoveByValue(keyz, "BaseClass")

	table.sort(keyz, function(a, b)
		--A and B are keys
		local v1 = self.Attachments[a]
		local v2 = self.Attachments[b]

		if v1 and v2 and (v1.order or v2.order) then
			return (v1.order or a) < (v2.order or b)
		else
			return a < b
		end
	end)

	for _, k in ipairs(keyz) do
		local v = self2.Attachments[k]

		if not v.hidden then
			local aTbl = tableCopy(v)

			aTbl.cat = k
			aTbl.offset = nil
			aTbl.order = nil

			table.insert(self2.VGUIAttachments, aTbl)
		end
	end

	ATT_DIMENSION = math.Round(TFA.ScaleH(TFA.Attachments.IconSize))
	local max_row_atts = math.floor(ScrW() * ATT_MAX_SCREEN_RATIO / ATT_DIMENSION)
	local i = 1

	while true do
		local v = self2.VGUIAttachments[i]
		if not v then break end
		i = i + 1

		for l, b in pairs(v.atts) do
			if not istable(b) then
				v.atts[l] = {b, l} --name, ID
			end
		end

		if (#v.atts > max_row_atts) then
			while (#v.atts > max_row_atts) do
				local t = tableCopy(v)

				for _ = 1, max_row_atts do
					table.remove(t.atts, 1)
				end

				for _ = 1, #v.atts - max_row_atts do
					table.remove(v.atts)
				end

				table.insert(self2.VGUIAttachments, i, t)
			end
		end
	end
end

SWEP.ViewModelBodygroups = {}
SWEP.WorldModelBodygroups = {}

-- SUNSET PERF 28/10/2026 : les bodygroups sont recalcules a chaque tick, pour la
-- vue et pour le modele, par GetStatVersioned hors cache (liste noire du cache) :
-- 3 a 4 copies de table a chaque fois, l'essentiel des dechets de PlayerTickTFA
-- (70 a 111 Ko/s mesures). Quand ni accessoire ni fonction ne touche a la table de
-- l'arme, le resultat de GetStatVersioned a exactement son contenu : on la lit
-- directement. Sinon (accessoire qui change un bodygroup, table-fonction, traduction
-- de version), calcul complet comme avant.
-- SUNSET PERF 22/12/2026 : le resultat est garde tant que rien n'a change :
--  - les reglages et accessoires de l'arme : SunsetStatsL est une nouvelle table a chaque ClearStatCache (stat.lua) ;
--  - le contenu de la table de l'arme (evenements d'animation, chargeur qui se vide...) : compare a chaque tick ;
--  - ni l'arme ni ses accessoires ne donnent une fonction a la place d'une valeur (sinon calcul complet a chaque tick).
-- Serveur : deja applique sur cette entite, on ne redemande plus au moteur la valeur de chaque bodygroup (tout est
-- reapplique deux fois par seconde par securite, et des que l'arme est sortie ou rangee, voir viewmodel.lua).
-- Joueur : la valeur du modele est toujours relue a chaque tick, car le reseau peut la remettre en arriere.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable
local CurTime = CurTime
local pairs = pairs
local BG_REFAIRE = 0.5

local base_GetStatPath = SWEP.GetStatPath

local function bodygroupsCalcul(self, self2, tablename, version, etat, t)
	local statPath, _, translate

	if base_GetStatPath and self2.GetStatPath == base_GetStatPath then
		statPath, _, translate = TFA.GetStatPath(tablename, version, self2.TFADataVersion)
	else
		statPath, _, translate = self2.GetStatPath(self, tablename, version)
	end

	local n = #statPath
	local src, att = self2, self2.AttachmentTableCache

	for i = 1, n - 1 do
		src = istable(src) and src[statPath[i]]
	end

	for i = 1, n do
		if not istable(att) then att = nil break end
		att = att[statPath[i]]
	end

	local raw = istable(src) and src[statPath[n]]
	local simple = istable(raw) and not raw.functionTable
	local bgt

	if simple and att == nil and translate(raw) == raw then
		bgt = raw
	else
		bgt = self2.GetStatVersioned(self, tablename, version, self2[tablename])
	end

	-- accessoire : valeurs fixes seulement (une fonction peut changer de reponse a tout moment)
	local constant = simple and n == 1 and (att == nil or istable(att) and not att.functionTable)

	if constant and att then
		for _, v in pairs(att) do
			if istable(v) or isfunction(v) then constant = false break end
		end
	end

	-- SUNSET PERF 29/10/2026 : le nom du bodygroup (GetBodygroupName, un appel C et une chaine
	-- par bodygroup, 2 entites, a chaque tick de chaque joueur arme) ne sert que si la table a
	-- des entrees nommees. Sans aucune cle texte de valeur vraie, bgt[nom] est toujours nil :
	-- on ne le lit pas (memes SetBodygroup).
	local parNom = false

	for k, v in pairs(bgt) do
		if v and type(k) == "string" then
			parNom = true
			break
		end
	end

	if constant then
		local copie, nb = etat.copie, 0

		for k in pairs(copie) do copie[k] = nil end

		for k, v in pairs(raw) do
			copie[k] = v
			nb = nb + 1
		end

		etat.gen, etat.version, etat.fin = self2.SunsetStatsL, version, t + BG_REFAIRE
		etat.cle, etat.source, etat.nb = statPath[1], raw, nb
		etat.bgt, etat.parNom = bgt, parNom
	else
		etat.gen = nil
	end

	return bgt, parNom
end

function SWEP:IterateBodygroups(entity, tablename, version)
	local self2 = GetTable(self)
	local t = CurTime()
	local etats = self2.SunsetBG

	if not etats then
		etats = {}
		self2.SunsetBG = etats
	end

	local etat = etats[tablename]

	if not etat then
		etat = {copie = {}}
		etats[tablename] = etat
	end

	version = version or 0

	local bgt, parNom

	if etat.gen and etat.gen == self2.SunsetStatsL and etat.version == version and t < etat.fin and t > etat.fin - 1 and self2[etat.cle] == etat.source then
		local copie, nb = etat.copie, 0

		for k, v in pairs(etat.source) do
			if copie[k] ~= v then nb = -1 break end
			nb = nb + 1
		end

		if nb == etat.nb then
			if SERVER and etat.entite == entity then return end
			bgt, parNom = etat.bgt, etat.parNom
		end
	end

	if not bgt then
		bgt, parNom = bodygroupsCalcul(self, self2, tablename, version, etat, t)
	end

	for k, v in pairs(bgt) do
		if isnumber(k) then
			if parNom then
				local bgn = entity:GetBodygroupName(k)

				if bgt[bgn] then
					v = bgt[bgn]
				end
			end

			if entity:GetBodygroup(k) ~= v then
				entity:SetBodygroup(k, v)
			end
		end
	end

	etat.entite = entity
end

function SWEP:ProcessBodygroups()
	local self2 = GetTable(self)

	if not self2.HasFilledBodygroupTables then
		-- SUNSET PERF 28/10/2026 : lues seulement ici (avant : a chaque tick)
		local ViewModelBodygroups = self2.GetStatRawL(self, "ViewModelBodygroups")
		local WorldModelBodygroups = self2.GetStatRawL(self, "WorldModelBodygroups")

		if self2.VMIV(self) then
			for i = 0, #(self2.OwnerViewModel:GetBodyGroups() or ViewModelBodygroups) do
				ViewModelBodygroups[i] = ViewModelBodygroups[i] or 0
			end
		end

		for i = 0, #(ENTITY.GetBodyGroups(self) or WorldModelBodygroups) do
			WorldModelBodygroups[i] = WorldModelBodygroups[i] or 0
		end

		self2.HasFilledBodygroupTables = true
	end

	-- deja verifie dans ce tick par NullifyOIV (PlayerThink) : seule la validite est redemandee
	local vm = self2.OwnerViewModel

	if vm and ENTITY.IsValid(vm) then
		if ENTITY.IsValid(ENTITY.GetOwner(self)) then
			self2.IterateBodygroups(self, vm, "ViewModelBodygroups", TFA.LatestDataVersion)
		else
			self2.OwnerViewModel = nil -- arme posee au sol : le modele en main n'est plus le sien
		end
	end

	self2.IterateBodygroups(self, self, "WorldModelBodygroups", TFA.LatestDataVersion)
end

function SWEP:CallAttFunc(funcName, ...)
	for attName, sel in pairs(self.AttachmentCache or {}) do
		if not sel then goto CONTINUE end

		local att = TFA.Attachments.Atts[attName]
		if not att then goto CONTINUE end

		local attFunc = att[funcName]
		if attFunc and type(attFunc) == "function" then
			local _ret1, _ret2, _ret3, _ret4, _ret5, _ret6, _ret7, _ret8, _ret9, _ret10 = attFunc(att, self, ...)

			if _ret1 ~= nil then
				return _ret1, _ret2, _ret3, _ret4, _ret5, _ret6, _ret7, _ret8, _ret9, _ret10
			end
		end

		::CONTINUE::
	end

	return nil
end

