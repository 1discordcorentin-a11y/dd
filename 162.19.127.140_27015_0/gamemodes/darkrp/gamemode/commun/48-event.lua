-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/48-event.lua





























KAVEN.Event = KAVEN.Event or {}
local E = KAVEN.Event

E.Droit = "kaven_event"

if CAMI and CAMI.RegisterPrivilege then
	CAMI.RegisterPrivilege({
		Name = E.Droit,
		MinAccess = "admin",
		Description = "KAVEN : animer un event (Atmos, animatroniques FNAF, tenue d'Afton)",
	})
end



function E.Peut(ply)
	if not (IsValid(ply) and ply:IsPlayer()) then return false end
	if isfunction(ply.HasPermission) then return ply:HasPermission(E.Droit) == true end
	return ply:IsAdmin()
end





local JOUEUR = FindMetaTable("Player")
if JOUEUR then
	function JOUEUR:AtmosAdmin()
		return E.Peut(self)
	end
end



E.Animatroniques = {
	WitheredFreddy = "Freddy (abime)", WitheredBonnie = "Bonnie (abime)",
	WitheredChica = "Chica (abimee)", WitheredFoxy = "Foxy (abime)",
	Mangle = "Mangle",
}



E.Afton = "models/fnaf/afton.mdl"



do
	local J = KAVEN.Journal
	if J and J.Categories and J.TypeVersCategorie and not J.TypeVersCategorie.event_mort then
		for _, cat in ipairs(J.Categories) do
			if cat.cle == "morts" then
				cat.types[#cat.types + 1] = "event_mort"
				J.TypeVersCategorie.event_mort = "morts"
			end
		end
	end
	if J and J.TypesJournal then
		J.TypesJournal.event_mort = "joueur elimine par un animatronique pendant un event : il ne meurt pas, il reapparait avec ses affaires"
	end
end

