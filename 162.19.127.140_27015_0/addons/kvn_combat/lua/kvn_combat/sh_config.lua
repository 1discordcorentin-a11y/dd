-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/sh_config.lua






KvnCombat = KvnCombat or {}
KvnCombat.Version = "1.0.0"

KvnCombat.Config = KvnCombat.Config or {}
local C = KvnCombat.Config



C.Metier = "organisateur"
C.Intervalle = 15 * 60
C.DelaiReponse = 45
C.DureeParis = 60
C.DureePreparation = 5
C.DureeCombat = 180
C.DureeFin = 8
C.PV = 100
C.Degats = 0.5
C.MiseMin = 100
C.MiseMaxUneFois = 25000000


C.MiseMaxParCombat = 50000
C.Commission = 0.20
C.PartOrga, C.PartVainqueur, C.PartPerdant = 0.50, 0.35, 0.15


C.PersonneSurVainqueur = "commission"
C.Arme = "weapon_fists"
C.Historique = 8
C.SortieAbonnes = 0.5
C.DirectHz = 5
C.RetryDus = 60
C.Motifs = {
	combat_mise       = { sens = "-", texte = "mise d'un pari au ring" },
	combat_gain       = { sens = "+", texte = "gain ou remboursement d'un pari au ring" },
	combat_commission = { sens = "+", texte = "commission d'un combat au ring" },
}
C.Sons = { gong = "buttons/bell1.wav" }


C.Tranche = 25000000
C.DelaiDus = 20
C.RegardeValidite = 30
C.DelaiPari = 1
C.F3Validite = 30
C.DebutSoiree = 4




C.Raisons = {
	recherche = "avis de recherche",
	prison = "en prison",
	menotte = "menottes",
	mort = "à terre",
	staff = "au staff",
	combat = "déjà en combat",
	arrive = "en train d'arriver",
	voiture = "en voiture",

	deconnexion = "déconnexion",
	metier = "changement de métier",
	noclip = "noclip",
	sorti = "hors du ring",
	staff_annule = "annulation du staff",
}


C.Methodes = {
	ko = "par KO",
	points = "aux points",
	abandon = "par abandon",
	nul = "match nul",
	annule = "combat annulé",
}

C.Textes = {

	["invitation.titre"] = "Le Ring",
	["invitation.texte"] = "%s te propose un combat contre %s. Sors ton téléphone pour répondre.",
	["refus.orga"] = "%s a refusé le combat.",
	["silence.orga"] = "%s n'a pas répondu.",
	["indispo.orga"] = "%s n'est plus disponible (%s).",
	["paris.titre"] = "Paris ouverts",
	["paris.texte"] = "%s contre %s. Gong dans %d s.",
	["gong.titre"] = "C'est parti",
	["gong.texte"] = "%s contre %s, en direct dans l'appli.",
	["fin.gagne"] = "%s gagne %s. Tu touches %s.",
	["fin.perdu"] = "%s gagne %s. Ta mise sur %s est perdue.",
	["fin.personne"] = "Personne n'avait misé sur %s. On te rend %s.",
	["fin.rembourse"] = "%s. Ta mise t'est rendue.",
	["fin.combattant_v"] = "Victoire %s. %s de commission.",
	["fin.combattant_d"] = "Défaite %s. %s de commission quand même.",
	["fin.combattant_ab"] = "Tu as abandonné. Pas de commission.",
	["fin.orga"] = "Combat terminé. %s de commission.",
	["refus.pas_paris"] = "Les paris sont fermés.",

	["refus.orga_parie"] = "L'organisateur ne parie pas.",
	["refus.autre_coin"] = "Tu ne peux miser que sur toi.",
	["refus.deux_coins"] = "Tu as déjà misé sur %s.",
	["refus.min"] = "Mise minimum : %s.",
	["refus.max"] = "Au plus %s par combat.",
	["refus.max_reste"] = "Au plus %s par combat : tu peux encore miser %s.",
	["refus.argent"] = "Pas assez d'argent sur toi.",
	["refus.retrait"] = "Le paiement n'est pas passé. Réessaie.",
	["ok.pari"] = "Pari pris : %s sur %s.",
	["lancer.delai"] = "Prochain combat possible dans %s.",
	["lancer.encours"] = "Un combat est déjà en cours.",
	["lancer.meme"] = "Choisis deux joueurs différents.",
	["lancer.indispo"] = "%s n'est pas disponible (%s).",
	["lancer.ok"] = "Invitations envoyées. Ils ont %d s pour répondre.",
	["jeux_faits"] = "Les jeux sont faits.",


	["titre"] = "Le Ring",
	["resultat.nul"] = "Match nul",
	["resultat.annule"] = "Combat annulé",
	["resultat.gagne"] = "%s gagne %s",
	["methode.points_pv"] = "aux points (%d contre %d)",
	["invitation.annulee"] = "Le combat contre %s n'aura pas lieu.",
	["fin.combattant_n"] = "Match nul. Pas de commission.",
	["fin.combattant_an"] = "Combat annulé. Pas de commission.",
	["fin.orga_nul"] = "Match nul. Les mises sont rendues, pas de commission.",
	["fin.orga_annule"] = "Combat annulé. Les mises sont rendues.",
	["lancer.pas_orga"] = "Réservé à l'organisateur de combats en service.",
	["lancer.mort"] = "Il faut être en vie pour lancer un combat.",
	["lancer.absent"] = "Un des deux n'est plus en ville.",
	["lancer.soi"] = "Tu organises, tu ne combats pas.",
	["lancer.bot"] = "%s est un bot.",
	["annuler.ok"] = "Invitations retirées.",
	["annuler.rien"] = "Aucune invitation en cours.",
	["annuler.tard"] = "Les paris sont ouverts, le combat aura lieu.",
	["repondre.oui"] = "Combat accepté. On attend ton adversaire.",
	["repondre.non"] = "Combat refusé.",
	["repondre.expire"] = "Cette invitation n'est plus valable.",
	["repondre.indispo"] = "Tu n'es pas disponible (%s). Le combat n'aura pas lieu.",
	["raison.format"] = "%s (%s)",
	["menotter.ring"] = "Pas sur le ring, attends la fin du combat.",
	["argent.label"] = "Le Ring",
	["argent.gain"] = "Gain d'un pari",
	["argent.rembourse"] = "Mise rendue",
	["argent.commission"] = "Commission d'un combat",
	["argent.reprise"] = "Mise rendue après un redémarrage",
	["admin.refus"] = "Réservé aux superadmins.",
	["admin.rien"] = "Aucun combat en cours.",
	["admin.fin"] = "Le combat est déjà fini, rien à annuler.",
	["admin.retire"] = "Invitations retirées.",
	["admin.annule"] = "Combat annulé, tout le monde est remboursé.",
	["admin.delai"] = "Délai remis à zéro. Un combat peut s'ouvrir tout de suite.",
	["admin.etat_libre"] = "Aucun combat. Prochain possible dans %s.",
	["admin.etat_libre_maintenant"] = "Aucun combat. Un combat peut s'ouvrir tout de suite.",
	["admin.etat_combat"] = "Combat n° %d, étape %s, organisé par %s.",
	["admin.etat_coin"] = "Coin %s : %s (%s), %s PV.",
	["admin.accepte"] = "a accepté",
	["admin.attente"] = "pas encore répondu",
	["admin.etat_totaux"] = "Mises : rouge %s (%d parieurs), bleu %s (%d parieurs).",
	["admin.etat_dus"] = "Dus en attente : %d, pour %s.",
}


do
	local groupes = {}
	for cle, texte in pairs(C.Textes) do
		local g, n = string.match(cle, "^([%w_]+)%.([%w_]+)$")
		if g and type(texte) == "string" then
			groupes[g] = groupes[g] or {}
			groupes[g][n] = texte
		end
	end
	for g, t in pairs(groupes) do C.Textes[g] = t end
end

