-- oink.industries
-- lua source: addons/lbdh_langue/lua/lbdh_langue/en/19_restes.lua
--[[ LBDH Langue — dictionnaire anglais : fragments restants visibles par les joueurs
     (caisses, accueil, F4, tableau d'ordres, clergé, construction, Soldbuch). ]]

LBDH_Langue.Ajouter({
    -- Caisses : inventaire, marché, registre
    [" pièces de cette caisse"] = " pieces from this crate", [" à ouvrir"] = " to open",
    [" pièces ?"] = " pieces?", [" sélectionnée"] = " selected",
    ["L'annonce reste visible jusqu'à la vente ou son retrait. "] = "The listing stays visible until it is sold or withdrawn. ",
    [" annonces au plus par joueur."] = " listings at most per player.", [" en cours, de "] = " in progress, from ",
    ["Commission du marché ("] = "Market commission (", [" %), détruite"] = " %), destroyed",
    ["au plus "] = "at most ", [" à la fois"] = " at a time",
    ["La pièce mise en vente quitte ton paquetage jusqu'à la vente ou au retrait. À la vente, "] = "The piece put up for sale leaves your pack until it is sold or withdrawn. On sale, ",
    [" % du prix sont détruits, le reste t'est crédité."] = " % of the price is destroyed, the rest is credited to you.",
    [" dernière"] = " last", [" opération"] = " operation",
    ["Tous les chars"] = "All tanks", ["Extras et lots"] = "Extras and bundles", ["Bientôt"] = "Soon",
    ["Chercher un skin…"] = "Search for a skin…", ["Aucun skin ne correspond."] = "No skin matches.",

    -- Accueil : conseils, F4, guide
    ["Par camp"] = "Per side", ["Le compteur NLR est en haut à droite"] = "The NLR timer is at the top right",
    ["Il maintient E pendant "] = "He holds E for ", ["Sans soin, tu succombes au bout "] = "Without care, you die after ",
    ["Lance-t-on le combat"] = "Do we start the fight", ["ou tape !oui"] = "or type !oui",
    ["Ne sors jamais seul de la base"] = "Never leave the base alone",
    [": reviens en arrière et rejoins "] = ": go back and join ", ["Pour débuter"] = "To start out",
    [": le "] = ": the ", ["Clique sur "] = "Click on ", [". Tu pourras en changer plus tard."] = ". You can change it later.",
    [": %s %d joueur%s de plus"] = ": %1 %2 more player%3", ["les Alliés ont"] = "the Allies have", ["Rejoins plutôt "] = "Join instead ",
    ["Pour débuter, reviens en arrière (‹"] = "To start out, go back (‹", ["RETOUR) et prends le "] = "BACK) and take the ",
    [" est déjà choisi"] = " is already chosen", [": clique sur «"] = ": click on “", ["Clique sur «"] = "Click on “",
    ["» dans la liste."] = "” in the list.", ["écran"] = "screen",
    ["ÉTAPE %d / %d"] = "STEP %1 / %2", ["L'ESSENTIEL EN %d RÈGLE%s"] = "THE ESSENTIALS IN %1 RULE%2",
    [" ce soir)"] = " tonight)", ["(jusqu'à "] = "(until ", ["Dès %d"] = "From %1",
    ["soldat%s par camp. {F3} puis clic, ou **!oui** / **!non**."] = "soldier%1 per side. {F3} then click, or **!oui** / **!non**.",
    ["**Un secteur pris en entier pendant l'hostilité** : %d"] = "**A whole sector taken during hostilities**: %1",
    ["min de trêve, "] = "min of truce, ", ["puis l'hostilité reprend toute seule."] = "then hostilities resume on their own.",
    ["À terre, un médecin te relève en maintenant E. "] = "When down, a medic revives you by holding E. ", ["Mort, tu"] = "Dead, you",
    ["réapparais à ta base en maintenant {ESPACE}. Ensuite, NLR : pas de retour "] = "respawn at your base by holding {SPACE}. Then NLR: no return ",
    ["au front avant la fin du compteur"] = "to the front before the timer ends",
    ["La carte est découpée en secteurs de 3 points. Ton camp n'attaque un secteur que s'il tient tout "] = "The map is cut into sectors of 3 points. Your side only attacks a sector if it holds the whole ",
    ["le secteur d'avant. Restez à plusieurs dans la zone : un seul défenseur suffit à la bloquer (CONTESTÉ)."] = "previous sector. Stay in the zone in numbers: a single defender is enough to block it (CONTESTED).",
    ["{F2} ouvre les escouades : un sous-officier en crée une et"] = "{F2} opens the squads: an NCO creates one and",
    ["t'invite quand tu es près "] = "invites you when you are near ", ["de lui. Ne sors jamais seul de"] = "him. Never leave alone from",
    ["Un problème avec un joueur, bloqué dans le décor, un bug ? Tape **!ticket** (ou **///**) : "] = "A problem with a player, stuck in the scenery, a bug? Type **!ticket** (or **///**): ",
    ["le staff reçoit ton ticket."] = "the staff receives your ticket.",

    -- F4
    [" rôles"] = " roles", [" rôle"] = " role", ["  ·  attribués en escouade"] = "  ·  assigned in squad",
    ["NIVEAU DE SPÉCIALITÉ "] = "SPECIALITY LEVEL ", ["KIT DU PALIER "] = "TIER KIT ",
    ["NIV. = NIVEAU GÉNÉRAL  ·  TOI : "] = "LVL = GENERAL LEVEL  ·  YOU: ", ["TON NIVEAU : "] = "YOUR LEVEL: ",
    ["%d postes  ·  %d en ligne"] = "%1 posts  ·  %2 online",

    -- Tableau d'ordres
    ["%d présent(s)   ·   %d absent(s)   ·   total %d"] = "%1 present   ·   %2 absent   ·   total %3",
    [" présent(s), "] = " present, ", [" archive(s) sur "] = " archive(s) out of ", ["  ·  les "] = "  ·  the ",
    [" plus récentes affichées, précise la recherche"] = " most recent shown, refine the search",
    [" annexe(s), après la dernière feuille."] = " annex(es), after the last sheet.",
    ["Avec sa mise en forme (gras, traits…) : il se recolle tel quel "] = "With its formatting (bold, rules…): it pastes as is ",
    ["sur Discord ou dans une nouvelle affiche."] = "into Discord or a new notice.",
    ["L'affiche quitte le tableau et part dans les archives, "] = "The notice leaves the board and goes to the archives, ",
    ["où elle reste consultable."] = "where it can still be read.",
    ["Des pages en plus, lisibles depuis la fenêtre de lecture de l'affiche "] = "Extra pages, readable from the notice's reading window ",
    ["(ordre de mission et ses annexes, par exemple)."] = "(mission order and its annexes, for example).",
    [" pièces jointes par affiche."] = " attachments per notice.", [" pièce(s) jointe(s)"] = " attachment(s)",
    ["Colle ton texte (Ctrl+V).  **gras**  ·  *italique*  ·  une ligne de ▃▃▃ "] = "Paste your text (Ctrl+V).  **bold**  ·  *italic*  ·  a line of ▃▃▃ ",
    ["ou --- fait un trait  ·  6 espaces en début de ligne = centré  ·  « - » = puce"] = "or --- makes a rule  ·  6 spaces at line start = centred  ·  “-” = bullet",
    [" caractères"] = " characters",

    -- Clergé
    ["grave le nom de "] = "engraves the name of ", [" dans la pierre"] = " in the stone", ["La tombe de "] = "The grave of ",
    [" restera au cimetière."] = " will stay in the cemetery.", ["Cimetière plein ("] = "Cemetery full (",
    [" tombes) : celle-ci ne sera pas conservée."] = " graves): this one will not be kept.", [" au plus)"] = " at most)",
    ["Les fidèles restés jusqu'au bout d'une messe complète ("] = "The faithful who stay to the end of a full mass (",
    [" min au moins) reçoivent "] = " min at least) receive ", [" » du registre ?"] = "” from the register?",
    ["janvier"] = "January", ["février"] = "February", ["mars"] = "March", ["avril"] = "April", ["mai"] = "May", ["juin"] = "June",
    ["juillet"] = "July", ["août"] = "August", ["septembre"] = "September", ["octobre"] = "October", ["novembre"] = "November", ["décembre"] = "December",

    -- Capture (joueur)
    ["   ·   À "] = "   ·   ", [" m DE VOUS"] = " m FROM YOU", [" m de rayon"] = " m radius", [" m de haut"] = " m high",
    ["Tenu par"] = "Held by", ["Base alliée"] = "Allied base", ["Base de l'Axe"] = "Axis base",

    -- Construction
    [" max) ! Deposez dans une caisse [E]."] = " max)! Drop it in a crate [E].", ["Il faut une "] = "You need a ",
    ["Frappez le gisement avec votre "] = "Hit the deposit with your ", ["Il manque : "] = "Missing: ",
    [" - Portez des ressources ou activez une caisse proche !"] = " - Carry resources or activate a nearby crate!",
    [" étape"] = " step", ["Placement de « "] = "Placing “", [" » enregistrée ("] = "” saved (",
    [" vous a partagé « "] = " shared with you “", [" » — ajouté à Mes constructions"] = "” — added to My builds",
    [" prop(s) ajoute(s) a la selection"] = " prop(s) added to the selection",

    -- Soldbuch
    ["Résultat : %s (%.1f/5)"] = "Result: %1 (%2/5)",
    ["%s (%.1f/5) — les notes précédentes sont conservées, celle-ci s'ajoutera."] = "%1 (%2/5) — previous marks are kept, this one will be added.",
    [" » est déjà figé par la validation officielle du livret."] = "” is already frozen by the official validation of the book.",
    [" » : le porteur ne pourra plus le modifier"] = "”: the bearer will no longer be able to change it",
    [" signature(s) · joueurs en ligne"] = " signature(s) · players online", [" — aucun personnage enregistré"] = " — no character recorded",
    ["Cette fonction"] = "This function", ["bientôt"] = "soon",

    -- Scoreboard / médailles
    ["alliés"] = "allies", ["allié"] = "ally", ["américain"] = "American", ["spéc us"] = "US spec", ["spéc all"] = "GE spec",
    [" joueurs en ligne : ils sont dans les autres onglets (US, Allemands, Staff, Civil)."] = " players online: they are in the other tabs (US, Germans, Staff, Civilian).",
    ["Affichage de médaille  ·  "] = "Medal display  ·  ", ["Demandée le "] = "Requested on ",
    ["Catalogue reçu : "] = "Catalogue received: ", ["Resynchronisation demandée."] = "Resynchronisation requested.",
})

