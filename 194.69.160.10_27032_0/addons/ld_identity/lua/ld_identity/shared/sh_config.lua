-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/shared/sh_config.lua
-- LD_Identity · shared config (job groups, themes, SCP URL)
LD_Identity = LD_Identity or {}
LD_Identity.Config = LD_Identity.Config or {}

local C = LD_Identity.Config

C.SpawnDelay = 0.55
C.SubmitCooldown = 1.0
C.MatriculeDigits = 4
C.NameMin = 3
C.NameMax = 30

C.ClassDCommands = {
	["classed"] = true,
	["classedc"] = true,
}

C.SkipCommands = {
	["classed2108"] = true, -- D-2108 force via job ; panneau identite ignore
	["spectateur"] = true,
	["ours"] = true,
}

-- Matricules reserves : seuls les jobs listes peuvent les porter (inchangeables via SkipCommands).
C.ReservedMatricules = {
	["D-2108"] = "classed2108",
}

C.SkipCategories = {
	["Externe"] = true,
	["Staff"] = true,
	["Honorifique"] = true,
	["Admin"] = true,
	["Raven"] = true,
}

C.DeptCategories = {
	["Opérations"] = true,
	["Sécurité"] = true,
	["Scientifique"] = true,
	["Administratif"] = true,
}

C.DeptThemes = {
	["IA"] = {
		digital = true,
		title = "Protocole d'activation — IA",
		overline = "INTERFACE NUMÉRIQUE // AUTHENTIFICATION",
		band = Color(76, 100, 112),
		paper = Color(24, 30, 36),
		ink = Color(220, 230, 236),
		accent = Color(148, 180, 192),
		nameLabel = "Identifiant de l'IA",
		namePlaceholder = "Désignation numérique",
		signLabel = "Signature numérique — empreinte à tracer",
		body = [[Initialisation de l'intelligence artificielle du site. Renseignez votre identifiant et tracez votre signature numérique pour valider le protocole d'activation.

L'instance signataire reconnaît l'autorité de l'O5 et s'engage à respecter les autorisations d'accès, les protocoles de confinement et la confidentialité des données.

Cette validation engage l'IA pour toute la durée de son affectation.]],
	},
	["Opérations"] = {
		title = "Dossier personnel — Opérations",
		overline = "PÔLE OPÉRATIONS",
		band = Color(186, 74, 0),
		paper = Color(245, 238, 225),
		ink = Color(40, 32, 24),
		accent = Color(186, 74, 0),
		body = [[Affectation au pôle Opérations. Le soussigné accepte les protocoles de service, de coordination et de compte-rendu en vigueur sur le site.

Le nom porté ci-dessous figurera sur les briefings, les ordres de mission et le suivi des équipes terrain. La chaîne de commandement et les consignes de sécurité s'imposent sans délai.

Toute manœuvre hors cadre ou non-respect des procédures expose à un retrait d'affectation.]],
	},
	["Sécurité"] = {
		title = "Fiche d'identité — Sécurité",
		overline = "DIVISION SÉCURITÉ",
		band = Color(62, 73, 94),
		paper = Color(232, 236, 242),
		ink = Color(28, 32, 40),
		accent = Color(62, 73, 94),
		body = [[Identification obligatoire avant prise de poste. Le nom ci-dessous sert de désignation radio, d'inscription badge et d'entrée dans les registres de service.

Le soussigné confirme la connaissance des règles d'engagement, des procédures de confinement et des canaux d'alerte. L'abus d'autorité ou la divulgation d'informations opérationnelles entraînent des sanctions disciplinaires.

Le port du badge nominatif est exigé pendant toute la durée du service.]],
	},
	["Scientifique"] = {
		title = "Formulaire d'affectation — Recherche",
		overline = "DÉPARTEMENT SCIENTIFIQUE",
		band = Color(41, 128, 185),
		paper = Color(236, 244, 250),
		ink = Color(24, 36, 48),
		accent = Color(41, 128, 185),
		body = [[Affectation au Département Scientifique. Le nom ci-dessous figurera sur les rapports, dossiers d'expérience et communications internes du site.

Le soussigné confirme la prise de connaissance des protocoles de manipulation, de confinement et de classification des données. Toute divulgation non autorisée relative aux sujets d'étude constitue une faute grave.

L'accès aux zones de recherche reste soumis aux autorisations en cours.]],
	},
	["Administratif"] = {
		title = "Enregistrement — Administration",
		overline = "BRANCHE ADMINISTRATIVE",
		band = Color(176, 36, 36),
		paper = Color(250, 238, 236),
		ink = Color(48, 24, 24),
		accent = Color(176, 36, 36),
		body = [[Enregistrement auprès de la branche Administrative. Le nom ci-dessous figurera sur les dossiers du personnel, les autorisations et les communications officielles du site.

Le soussigné s'engage à traiter les informations confidentielles avec discrétion et à respecter les procédures de validation, d'archivage et de transmission.

Un nom unique et conforme aux standards du site est requis pour la validation du dossier.]],
	},
}

C.ClassD = {
	agency = "Bureau fédéral des corrections",
	title = "Accord de remise de peine",
	subtitle = "Programme de travail volontaire — Affectation Classe D",
	body = [[Le soussigné, détenu sous autorité fédérale, accepte d'être transféré vers un établissement partenaire afin de participer à un programme de travail et d'essais médicaux / techniques encadrés. En contrepartie, une réduction de peine pourra être accordée selon les barèmes en vigueur, sous réserve d'une conduite conforme pendant toute la durée de l'affectation.

Le participant sera désigné uniquement par le matricule indiqué ci-dessous. Ce matricule remplace tout autre nom d'usage auprès du personnel d'encadrement. Il est interdit de communiquer son identité civile, de contacter l'extérieur ou de conserver des effets personnels non autorisés.

Les tâches confiées peuvent inclure des travaux physiques, de l'assistance logistique, ou la participation à des contrôles de routine (équipements, procédures, simulations). Le participant s'engage à suivre sans délai les consignes des agents et superviseurs, y compris les consignes de sécurité, de confinement temporaire et d'évacuation.

Le soussigné reconnaît que certaines activités comportent des risques (blessures, fatigue, exposition à des substances ou environnements contrôlés) et renonce, dans les limites prévues par la loi, à tout recours contre l'administration pénitentiaire et ses partenaires pour les dommages résultant d'ordres régulièrement donnés.

Tout refus d'obtempérer, tentative d'évasion, violence ou divulgation d'informations relatives à l'établissement entraînera l'annulation immédiate des crédits de peine et le retour au régime carcéral d'origine, sans préjudice des poursuites complémentaires.]],
	signLabel = "Signature du détenu",
	matriculeLabel = "Matricule",
}

C.ScpUrlPattern = "https://fondationscp.wikidot.com/scp-%s"
C.ScpDefaultBrief = "Consultez le rapport officiel pour le contexte RP de cette entité. Respectez les protocoles de confinement et le roleplay associé."

-- Optional short briefs keyed by SCP number string ("049", "173", ...)
C.ScpBrief = {
	["049"] = "SCP-049 se présente comme un médecin de la peste. Contacter uniquement sous protocole autorisé.",
	["173"] = "SCP-173 : contact visuel permanent requis. Clignement = risque létal.",
	["096"] = "SCP-096 : ne jamais observer le visage. Réaction d'agression irrépressible.",
	["106"] = "SCP-106 : entité corrosive. Évacuation et protocole de reconfinement immédiats.",
}

--[[ IsClassDCommand(cmd) — true if job.command is Class-D intake. ]]
function LD_Identity.IsClassDCommand(cmd)
	return C.ClassDCommands[tostring(cmd or "")] == true
end

--[[ IsSkipCommand(cmd) — true if job should never show a panel. ]]
function LD_Identity.IsSkipCommand(cmd)
	return C.SkipCommands[tostring(cmd or "")] == true
end

--[[ ReservedJobCommand(matricule) — job.command owner of reserved D-XXXX, or nil. ]]
function LD_Identity.ReservedJobCommand(matricule)
	local n = LD_Identity.NormalizeMatricule(matricule)
	if not n then return nil end
	local cmd = C.ReservedMatricules and C.ReservedMatricules[n]
	if not cmd then return nil end
	return tostring(cmd)
end

--[[ CanUseMatricule(ply, matricule) — false if reserved for another job. ]]
function LD_Identity.CanUseMatricule(ply, matricule)
	local reservedCmd = LD_Identity.ReservedJobCommand(matricule)
	if not reservedCmd then return true end
	if not IsValid(ply) then return false end
	local jt = ply.getJobTable and ply:getJobTable()
	if not istable(jt) then return false end
	return tostring(jt.command or "") == reservedCmd
end

--[[ NormalizeMatricule(raw) — "d-12" / "4812" -> "D-4812" or nil. ]]
function LD_Identity.NormalizeMatricule(raw)
	raw = tostring(raw or ""):gsub("%s+", ""):upper()
	local digits = raw:match("^D%-(%d+)$") or raw:match("^(%d+)$")
	if not digits then return nil end
	local n = tonumber(digits)
	if not n or n < 0 or n > 9999 then return nil end
	return string.format("D-%04d", n)
end

--[[ NormalizeRPName(raw) — trim + length check, or nil. ]]
function LD_Identity.NormalizeRPName(raw)
	raw = tostring(raw or ""):match("^%s*(.-)%s*$") or ""
	if raw == "" then return nil end
	local len = #raw
	if utf8 and utf8.len then
		local ok, n = pcall(utf8.len, raw)
		if ok and n then len = n end
	end
	if len < C.NameMin or len > C.NameMax then return nil end
	if raw:find("[\n\r\t]") then return nil end
	return raw
end

--[[ ExtractScpNumber(jobTable) — "049" from command/name, or nil. ]]
function LD_Identity.ExtractScpNumber(jt)
	if not istable(jt) then return nil end
	local cmd = tostring(jt.command or ""):lower()
	local fromCmd = cmd:match("^scp(%d+)$") or cmd:match("^scp[_%-](%d+)$")
	if fromCmd then return fromCmd end
	local name = tostring(jt.name or "")
	local fromName = name:match("[Ss][Cc][Pp]%D*(%d+)")
	return fromName
end

--[[ ScpUrl(num) — foundation wiki URL for SCP number. ]]
function LD_Identity.ScpUrl(num)
	num = tostring(num or "")
	-- Wiki pages use scp-049 style (keep digits as extracted, pad if under 3)
	if num:match("^%d+$") and #num < 3 then
		num = string.format("%03d", tonumber(num) or 0)
	end
	if num == "" then num = "000" end
	return string.format(C.ScpUrlPattern, num)
end

--[[ ResolveGroup(ply) — "classd" | "scp" | "dept" | nil, extra. ]]
function LD_Identity.ResolveGroup(ply)
	if not IsValid(ply) then return nil end
	local jt = ply.getJobTable and ply:getJobTable()
	if not istable(jt) then return nil end

	local cmd = tostring(jt.command or "")
	if LD_Identity.IsSkipCommand(cmd) then return nil end

	local cat = tostring(jt.category or "")
	if cmd == "ia" then
		return "dept", { category = "IA", theme = C.DeptThemes["IA"] }
	end
	if C.SkipCategories[cat] then return nil end

	if LD_Identity.IsClassDCommand(cmd) then
		return "classd", { category = cat }
	end

	if cat == "SCP" then
		local num = LD_Identity.ExtractScpNumber(jt)
		return "scp", {
			scp = num or "???",
			url = num and LD_Identity.ScpUrl(num) or nil,
			brief = (num and C.ScpBrief[num]) or C.ScpDefaultBrief,
			jobName = tostring(jt.name or ("SCP-" .. tostring(num or "?"))),
		}
	end

	if C.DeptCategories[cat] then
		return "dept", {
			category = cat,
			theme = C.DeptThemes[cat] or C.DeptThemes["Opérations"],
		}
	end

	return nil
end

