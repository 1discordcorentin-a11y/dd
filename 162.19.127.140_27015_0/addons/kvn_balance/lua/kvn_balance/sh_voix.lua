-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/sh_voix.lua





KvnBalance = KvnBalance or {}
local V = { lignes = {}, groupes = {} }
KvnBalance.Voix = V

V.lignes.approche_1 = { t = "Pssst ! Oui, toi ! Viens là !", voix = true }
V.lignes.approche_2 = { t = "Hé, toi ! Viens voir tonton.", voix = true }
V.lignes.approche_3 = { t = "T'as une tête à t'ennuyer, toi. Viens !", voix = true }
V.lignes.approche_4 = { t = "Approche, approche… je mords pas. Plus.", voix = true }
V.lignes.approche_5 = { t = "Deux minutes ! J'ai un truc de ouf !", voix = true }
V.lignes.salut_1 = { t = "Te voilà ! Je savais que tu viendrais. Mon petit doigt sait tout.", voix = true }
V.lignes.salut_2 = { t = "Tiens, tiens, tiens… On s'ennuie, hein ?", voix = true }
V.lignes.salut_3 = { t = "Pile à l'heure ! J'ai un truc pour toi. Un truc chaud.", voix = true }
V.lignes.salut_4 = { t = "T'es pas un flic, toi ? Je rigole ! Approche.", voix = true }
V.lignes.revient_1 = { t = "Encore toi ?! T'es accro, avoue.", voix = true }
V.lignes.revient_2 = { t = "Déjà là ? J'adore les gens pressés.", voix = true }
V.lignes.revient_3 = { t = "Je t'attendais. Depuis deux heures. Dans le froid.", voix = true }
V.lignes.revoila_1 = { t = "La légende est de retour ! Ton dernier coup ? Magnifique.", voix = true }
V.lignes.revoila_2 = { t = "T'as pris goût, hein ? Je le savais. Je le savais !", voix = true }
V.lignes.plustard_1 = { t = "Pas maintenant… Très bien. Je vais pleurer dans ma ruelle.", voix = true }
V.lignes.plustard_2 = { t = "Vas-y, va. Abandonne-moi, comme tout le monde.", voix = true }
V.lignes.propose_1 = { t = "Regarde-moi ça ! Taillé sur mesure pour toi.", voix = true, tel = true }
V.lignes.propose_2 = { t = "Celui-là, je le gardais pour moi. Mais t'as une bonne tête.", voix = true, tel = true }
V.lignes.propose_3 = { t = "Ça, c'est du sûr. Enfin… presque sûr.", voix = true, tel = true }
V.lignes.propose_4 = { t = "Rapide, propre, discret. Tout l'inverse de toi.", voix = true, tel = true }
V.lignes.deux_1 = { t = "Tout seul ? Non, non, non, non ! T'as pas un pote ? Même un nul ?", voix = true, tel = true }
V.lignes.deux_2 = { t = "Seul, tu vas te faire découper. Ramène un pote.", voix = true, tel = true }
V.lignes.trois_1 = { t = "Là, c'est du lourd. Trois. Pas un de moins.", voix = true, tel = true }
V.lignes.trois_2 = { t = "Ça, c'est pour une équipe. Vous êtes combien, là ?", voix = true, tel = true }
V.lignes.hacker_1 = { t = "Ah, le petit génie du clavier ! J'ai un téléphone qui t'attend.", voix = true, tel = true }
V.lignes.manque_1 = { t = "Les mains vides ? T'es courageux ou t'es bête ? Regarde le dossier.", voix = true, tel = true }
V.lignes.manque_2 = { t = "Va t'équiper d'abord ! Je te garde le dossier au chaud.", voix = true, tel = true }
V.lignes.autre_1 = { t = "Trop dur pour toi ? Tiens, un plus facile.", voix = true, tel = true }
V.lignes.autre_2 = { t = "OK, OK… Autre chose. J'ai toujours autre chose.", voix = true, tel = true }
V.lignes.autre_3 = { t = "T'es difficile, toi ! J'aime bien.", voix = true, tel = true }
V.lignes.autre_4 = { t = "Celui-là, alors ! Hein ?", voix = true, tel = true }
V.lignes.autre_5 = { t = "Bon. Et ça, ça te parle ?", voix = true, tel = true }
V.lignes.catalogue_1 = { t = "J'suis pas un catalogue, hein ! Bon… j'en ai encore un.", voix = true, tel = true }
V.lignes.citoyen_1 = { t = "Attends… t'es citoyen ? Ici ? Choisis un camp !", voix = true, tel = true }
V.lignes.citoyen_2 = { t = "Un citoyen dans ma ruelle ! Choisis un gang, et après on parle.", voix = true, tel = true }
V.lignes.bienvenue_1 = { t = "Ohhh, ça te va trop bien ! Maintenant, on peut bosser.", voix = true, tel = true }
V.lignes.bienvenue_2 = { t = "Bienvenue dans la rue. Ta mère va être tellement déçue.", voix = true, tel = true }
V.lignes.bienvenue_3 = { t = "Pas mal, pas mal. Allez, au boulot.", voix = true, tel = true }
V.lignes.propre_1 = { t = "Tu restes propre ? Ta mère sera fière. Moi, non.", voix = true, tel = true }
V.lignes.equipe_1 = { t = "Les potes, approchez ! Quinze secondes, pas une de plus !", voix = true }
V.lignes.rejoint_1 = { t = "Un de plus ! On devient une vraie famille.", voix = true }
V.lignes.rejoint_2 = { t = "Oh, ça commence à sentir bon, ça.", voix = true }
V.lignes.rejoint_3 = { t = "Lui… il a une tête de criminel. J'adore.", voix = true }
V.lignes.complet_1 = { t = "Parfait ! Le compte est bon !", voix = true }
V.lignes.complet_2 = { t = "Voilà. Ça, c'est une équipe. Je suis ému.", voix = true }
V.lignes.personne_1 = { t = "Personne ? T'as pas d'amis, hein. Bon, on fait plus petit.", voix = true }
V.lignes.depart_1 = { t = "Ça marche. Et si tu te fais prendre, je te connais pas.", voix = true, tel = true }
V.lignes.depart_2 = { t = "Vas-y. Et oublie pas qui t'a filé le tuyau.", voix = true, tel = true }
V.lignes.depart_3 = { t = "File ! Je t'envoie les détails.", voix = true, tel = true }
V.lignes.depart_4 = { t = "Propre et rapide. Pour une fois.", voix = true, tel = true }
V.lignes.depart_5 = { t = "Allez, va ! Je compte sur toi, mon grand.", voix = true, tel = true }
V.lignes.flics_1 = { t = "T'as de la visite ! Bouge ! Et c'est pas moi qui t'ai prévenu.", tel = true }
V.lignes.flics_2 = { t = "Les flics ! Les flics ! File, file, file !", tel = true }
V.lignes.flics_3 = { t = "Ils arrivent, ils arrivent ! Finis ou dégage, mais fais quelque chose !", tel = true }
V.lignes.flics_4 = { t = "Ça sent le bleu… Sors de là, vite !", tel = true }
V.lignes.reussi_1 = { t = "Propre ! Magnifique ! Repasse me voir, j'en ai d'autres !", tel = true }
V.lignes.reussi_2 = { t = "Bien joué ! Ta part est partie. Achète-toi une vie.", tel = true }
V.lignes.reussi_3 = { t = "Tu vois ? Du sûr ! Je me trompe jamais. Presque.", tel = true }
V.lignes.reussi_4 = { t = "Voilà comment on bosse ! Je t'aime ! Non. File.", tel = true }
V.lignes.enchaine_1 = { t = "T'es chaud ? Tiens, un autre, tant que ça brûle.", tel = true }
V.lignes.enchaine_2 = { t = "J'en ai un autre… Comme par hasard.", tel = true }
V.lignes.aplus_1 = { t = "À plus. Tu sais où me trouver. Dans le noir.", tel = true }
V.lignes.rate_1 = { t = "Ça arrive. Surtout à toi, mais ça arrive.", tel = true }
V.lignes.rate_2 = { t = "Raté ? C'est pas grave. C'est juste la honte.", tel = true }
V.lignes.rate_3 = { t = "Bravo. Vraiment. Ma grand-mère fait mieux… en déambulateur.", tel = true }
V.lignes.rate_4 = { t = "T'as rien perdu ! À part ta dignité. On remet ça ?", tel = true }
V.lignes.relance_1 = { t = "Hé… oublie ça. J'ai beaucoup mieux pour toi.", tel = true }
V.lignes.relance_2 = { t = "Alors ? On remet ça ?", tel = true }
V.lignes.plante_1 = { t = "Tu vas rester planté là longtemps ? Je vais te faire payer le loyer.", voix = true }
V.lignes.plante_2 = { t = "Tu te décides, oui ? J'ai pas que ça à faire. Enfin… si.", voix = true }
V.lignes.rien_1 = { t = "Calme plat. Même les rats dorment. Repasse plus tard.", voix = true, tel = true }
V.lignes.encours_1 = { t = "T'es déjà sur un coup ! Un à la fois, champion.", voix = true, tel = true }
V.lignes.chef_salut_1 = { t = "Chef ! On se connaît pas, hein. J'ai un tuyau.", voix = true }
V.lignes.chef_salut_2 = { t = "Commissaire ! Je dis jamais rien à personne. Sauf à vous.", voix = true }
V.lignes.chef_salut_3 = { t = "Vous tombez bien, chef. J'ai entendu un truc. Un gros truc.", voix = true }
V.lignes.chef_propose_1 = { t = "Ça se passe maintenant ! Vous feriez bien d'y aller. Genre, tout de suite.", voix = true, tel = true }
V.lignes.chef_propose_2 = { t = "C'est chaud, c'est frais ! Foncez, chef.", voix = true, tel = true }
V.lignes.chef_autre_1 = { t = "J'ai autre chose, si vous préférez. Je suis une mine d'or.", voix = true, tel = true }
V.lignes.chef_autre_2 = { t = "Ou alors… ça.", voix = true, tel = true }
V.lignes.chef_depart_1 = { t = "Vous m'avez jamais vu. Je suis une ombre. Une ombre qui a faim.", voix = true, tel = true }
V.lignes.chef_depart_2 = { t = "Bonne chance, chef ! Et dites rien à ma mère.", voix = true, tel = true }
V.lignes.chef_radio_1 = { t = "Chef ! Ça se passe maintenant. Regardez votre carte, vite !", radio = true }
V.lignes.chef_reussi_1 = { t = "Propre, chef ! Vous me devez une bière. Deux.", radio = true }
V.lignes.chef_reussi_2 = { t = "Bien joué. J'ai jamais pu le blairer, celui-là.", radio = true }
V.lignes.chef_rate_1 = { t = "Ils ont filé… Ça arrive. Même aux meilleurs. Enfin, à vous.", radio = true }
V.lignes.chef_rien_1 = { t = "Rien de chaud, chef. Même les voyous font la sieste.", voix = true }

V.groupes.approche = { "approche_1", "approche_2", "approche_3", "approche_4", "approche_5" }
V.groupes.salut = { "salut_1", "salut_2", "salut_3", "salut_4" }
V.groupes.revient = { "revient_1", "revient_2", "revient_3" }
V.groupes.revoila = { "revoila_1", "revoila_2" }
V.groupes.plustard = { "plustard_1", "plustard_2" }
V.groupes.propose = { "propose_1", "propose_2", "propose_3", "propose_4" }
V.groupes.deux = { "deux_1", "deux_2" }
V.groupes.trois = { "trois_1", "trois_2" }
V.groupes.hacker = { "hacker_1" }
V.groupes.manque = { "manque_1", "manque_2" }
V.groupes.autre = { "autre_1", "autre_2", "autre_3", "autre_4", "autre_5" }
V.groupes.catalogue = { "catalogue_1" }
V.groupes.citoyen = { "citoyen_1", "citoyen_2" }
V.groupes.bienvenue = { "bienvenue_1", "bienvenue_2", "bienvenue_3" }
V.groupes.propre = { "propre_1" }
V.groupes.equipe = { "equipe_1" }
V.groupes.rejoint = { "rejoint_1", "rejoint_2", "rejoint_3" }
V.groupes.complet = { "complet_1", "complet_2" }
V.groupes.personne = { "personne_1" }
V.groupes.depart = { "depart_1", "depart_2", "depart_3", "depart_4", "depart_5" }
V.groupes.flics = { "flics_1", "flics_2", "flics_3", "flics_4" }
V.groupes.reussi = { "reussi_1", "reussi_2", "reussi_3", "reussi_4" }
V.groupes.enchaine = { "enchaine_1", "enchaine_2" }
V.groupes.aplus = { "aplus_1" }
V.groupes.rate = { "rate_1", "rate_2", "rate_3", "rate_4" }
V.groupes.relance = { "relance_1", "relance_2" }
V.groupes.plante = { "plante_1", "plante_2" }
V.groupes.rien = { "rien_1" }
V.groupes.encours = { "encours_1" }
V.groupes.chef_salut = { "chef_salut_1", "chef_salut_2", "chef_salut_3" }
V.groupes.chef_propose = { "chef_propose_1", "chef_propose_2" }
V.groupes.chef_autre = { "chef_autre_1", "chef_autre_2" }
V.groupes.chef_depart = { "chef_depart_1", "chef_depart_2" }
V.groupes.chef_radio = { "chef_radio_1" }
V.groupes.chef_reussi = { "chef_reussi_1", "chef_reussi_2" }
V.groupes.chef_rate = { "chef_rate_1" }
V.groupes.chef_rien = { "chef_rien_1" }

local derniere = {}


function V.Tirer(groupe)
	local l = V.groupes[groupe]
	if not l or #l == 0 then return nil end
	if #l == 1 then return l[1] end
	local id
	repeat id = l[math.random(#l)] until id ~= derniere[groupe]
	derniere[groupe] = id
	return id
end


function V.Texte(id) local l = V.lignes[id] return l and l.t or nil end

