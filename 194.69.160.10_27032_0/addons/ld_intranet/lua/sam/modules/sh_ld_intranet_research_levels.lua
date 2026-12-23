-- oink.industries
-- lua source: addons/ld_intranet/lua/sam/modules/sh_ld_intranet_research_levels.lua
-- Commandes SAM pour les niveaux de recherche d'A.R.O.S.
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command
local category = "Recherche A.R.O.S."
local permission = "LD_Intranet_ResearchLevels"
local domainHelp = "Domaines disponibles — bio (Biologie), chimie (Chimie), num (Numérique), "
	.. "phy (Physique), ing (Ingénierie), soc (Social)."
local errors = {
	bad_target = "Sélectionnez un joueur connecté.",
	bad_domain = "Domaine inconnu. Choisissez bio, chimie, num, phy, ing ou soc.",
	bad_level = "Entrez un entier valide. L’ajout doit être positif, et le niveau final doit être compris entre 0 et 2147483647.",
	storage = "La modification du niveau n’a pas pu être enregistrée.",
}

-- Applique une modification à la cible SAM et confirme le niveau enregistré.
-- @param admin Player, targets table, domain string, input string, add boolean
local function execute(admin, targets, domain, input, add)
	if not SERVER then return end
	if not LD_Intranet or not LD_Intranet.AdjustResearchDomainLevel then
		if IsValid(admin) then
			admin:sam_send_message("Le module de recherche A.R.O.S. est indisponible.")
		else
			MsgN("A.R.O.S. research module unavailable.")
		end
		return
	end

	local target = targets[1]
	local level, err = LD_Intranet.AdjustResearchDomainLevel(target, domain, tonumber(input), add)
	if not IsValid(admin) then
		if level then
			MsgN(string.format("A.R.O.S. research: %s %s -> %d", target:SteamID64(), string.lower(domain), level))
		else
			MsgN("A.R.O.S. research: " .. tostring(err))
		end
		return
	end

	if not level then
		admin:sam_send_message(errors[err])
		return
	end

	admin:sam_send_message("{T} a maintenant le niveau {V} dans le domaine {S}.", {
		T = targets,
		V = tostring(level),
		S = LD_Intranet.GetResearchDomain(domain).label,
	})
end

-- Enregistre une commande sur les deux realms avec les arguments standard de SAM.
-- @param name string, help string, add boolean
local function register(name, help, add)
	if command.get_command(name) then return end
	command.new(name)
		:SetCategory(category)
		:SetPermission(permission, "superadmin")
		:Help(help .. "\n" .. domainHelp)
		:AddArg("player", { single_target = true })
		:AddArg("text", { hint = "bio / chimie / num / phy / ing / soc" })
		:AddArg("text", {
			hint = add and "Niveaux à ajouter" or "Niveau souhaité",
			check = function(input) return input:match("^%d+$") ~= nil end,
		})
		:OnExecute(function(admin, targets, domain, input)
			execute(admin, targets, domain, input, add)
		end)
	:End()
end

register("ld_research_setlevel", "Fixe le niveau de recherche et remet à zéro l’XP du niveau.", false)
register("ld_research_addlevel", "Ajoute des niveaux de recherche et conserve l’XP du niveau.", true)

