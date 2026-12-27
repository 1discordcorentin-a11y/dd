-- oink.industries
-- lua source: addons/floridarp_accueil/lua/floridarp_accueil/sh_reglement.lua
-- Florida RP : texte du menu. Modifier uniquement ce fichier pour changer le règlement.
-- Chaque entrée possède un titre et un texte. Ajouter une entrée avant la dernière accolade.
-- Garder les guillemets, les virgules et les accolades. Enregistrer en UTF-8.

FloridaRPReglement = {
    introduction = {
        "Florida RP est un serveur Serious Roleplay francophone qui vous propose une expérience immersive inspirée           de la vie française.",
"Si vous avez la moindre question ou le moindre problème, tapez !ticket dans le chat.",
        "Que vous soyez simple citoyen, commerçant, membre des forces de l'ordre ou criminel, vous êtes libre de construire votre propre histoire et de faire évoluer votre personnage.",
        "Notre objectif est de proposer un environnement réaliste, convivial et accessible à tous, que vous soyez débutant ou expérimenté dans le Roleplay.",
        "Le respect, le fair-play et l'immersion sont les valeurs fondamentales de notre communauté.",
        "Afin de garantir une expérience agréable à tous les joueurs, nous vous demandons de prendre connaissance du règlement avant de commencer votre aventure.",
        "Toute infraction au règlement pourra entraîner une sanction de la part de l'équipe administrative.",
        "Nous vous souhaitons une excellente expérience sur Florida RP !",
    },
    assurance = {
        "Même si certaines règles RP peuvent paraître strictes, un système d'assurance est mis en place pour couvrir vos pertes liées aux vols et aux braquages. Après vérification, vos pertes vous seront remboursées.",
        "N'ayez donc pas peur de participer pleinement aux scènes RP !",
        "Toute fausse déclaration ou tentative de fraude entraînera une exclusion définitive du système d'assurance, mais pas du serveur.",
    },
    bases = {
        { titre = "FreeKill", texte = "Interdiction de tuer un joueur sans raison RP valable." },
        { titre = "CarKill", texte = "Interdiction d'écraser volontairement un joueur sans raison RP valable." },
        { titre = "NLR", texte = "Après votre mort, vous devez oublier les événements ayant conduit à celle-ci et ne pas retourner sur la scène en cours." },
        { titre = "Metagaming", texte = "Interdiction d'utiliser en jeu des informations obtenues hors RP." },
        { titre = "Pain RP", texte = "Vous devez simuler la douleur et prendre en compte vos blessures." },
        { titre = "Fear RP", texte = "Vous devez craindre pour la vie de votre personnage." },
        { titre = "Powergaming", texte = "Interdiction de réaliser des actions irréalistes ou impossibles dans la vie réelle." },
        { titre = "Déconnexion RP", texte = "Interdiction de quitter le serveur pour échapper à une scène RP, une arrestation ou une sanction." },
    },
    noteBases = "Le non-respect de ces fondamentaux entraînera des sanctions adaptées à la gravité des faits.",
    regles = {
        { titre = "1. Activités illégales", texte = "Les habitants peuvent exercer les mêmes activités illégales que les organisations criminelles : acquisition d'armes, braquages, prises d'otages et courses-poursuites. Les alliances sont limitées à 4 joueurs. Seuls la DZ Mafia et le Clan Yoda sont activement recherchés en permanence par la police." },
        { titre = "2. Corruption policière", texte = "Les policiers ripoux sont autorisés. Cependant, si vous êtes démasqué, vous devrez assumer les conséquences RP de vos actes." },
        { titre = "3. Respect des métiers", texte = "Si vous choisissez un métier spécifique (voleur, manifestant, Uber, vendeur de voitures, etc.), vous devez vous consacrer à vos fonctions. Si vous souhaitez exercer librement d'autres activités, choisissez le métier Habitant (voir règle n°1)." },
        { titre = "4. Maire et dictature", texte = "Le bureau du maire est situé au commissariat, aux côtés du commandement et des forces de police. Le maire peut disposer d'un appartement en ville avec ses agents de protection rapprochée. En cas de dictature, il doit obligatoirement rester au commissariat." },
        { titre = "5. Vol de véhicules", texte = "IL est autorisé de voler tout les vehicules le vol et la revente de leurs véhicules sont autorisés dans le cadre du RP." },
        { titre = "6. Port d'armes", texte = "Aucun permis de port d'armes n'est délivré sur Florida RP. Toute arme portée sur vous est illégale et peut entraîner une arrestation lors d'un contrôle de police. Les armes rangées dans votre sac à dos font exception à cette règle RP." },
        { titre = "7. Contrôles de police", texte = "Les contrôles de routine sont autorisés. Tout refus de contrôle peut entraîner un déplacement au commissariat pour vérification. Si vous sollicitez abusivement le staff plus de trois fois par méconnaissance de cette règle, vous serez sanctionné d'un bannissement de 30 minutes. En cas de récidive, la durée du bannissement sera augmentée." },
        { titre = "8. Troll", texte = "Tout comportement de troll visant volontairement à perturber le Roleplay ou l'expérience des autres joueurs entraînera un bannissement définitif du serveur, que vous soyez VIP ou non. Aucune exception ne sera accordée." },
        { titre = "9. Égalité des joueurs", texte = "Le statut VIP n'accorde aucun favoritisme auprès de l'administration. Tous les joueurs, qu'ils aient dépensé de l'argent sur le serveur ou non, seront traités avec le même respect et la même impartialité." },
        { titre = "10. Hors Roleplay (HRP)", texte = "Les légers écarts HRP involontaires sont tolérés. Toutefois, les abus et les comportements HRP volontaires pourront être sanctionnés." },
        { titre = "11. Recrutement du staff", texte = "Si vous souhaitez rejoindre l'équipe administrative en tant que modérateur test, adressez-vous à un administrateur afin qu'il vous mette en relation avec le fondateur ou le cofondateur du serveur." },
        { titre = "12. Insultes et respect", texte = "Les insultes sont tolérées dans un contexte RP cohérent, notamment lors d'une confrontation ou d'une prise d'otage. Toutefois, les insultes envers les familles sont à éviter. Toute insulte personnelle en dehors du RP est strictement interdite et pourra être sanctionnée." },
        { titre = "13. Microphone et maturité", texte = "Un microphone fonctionnel et audible est obligatoire. Tout problème persistant après avertissement entraînera un bannissement d'une semaine. Les enfants dont l'âge ou la maturité ne correspond pas aux exigences du serveur seront bannis une semaine, sans avertissement préalable." },
        { titre = "14. Amusement et convivialité", texte = "Florida RP est un serveur Serious RP, mais cela n'empêche pas de rigoler et de passer de bons moments, tant que l'immersion et le respect des autres joueurs sont préservés. N'oubliez pas que nous sommes avant tout ici pour nous amuser et que cela reste un jeu !" },
        { titre = "15. Vol de véhicules de police", texte = "Le vol de véhicules de police est autorisé. Une seule sommation suffit avant d'ouvrir le feu a vous d'obéir a la premiere sommation Toutefois, le policier devra répondre de ses actes dans le cadre du RP devant le commissaire, le juge et l'IGPN." },
        { titre = "16. Fear RP", texte = "Toute personne directement menacée par un individu armé doit craindre pour sa vie. Il est interdit de s'enfuir, de se cacher ou de sortir une arme dans cette situation. Tout manquement entraînera un bannissement de 48 heures, sans avertissement préalable." },
        { titre = "17. Réaction face à une menace", texte = "Si un individu vous menace avec un couteau à distance suffisante, vous pouvez riposter. En revanche, si une arme à feu est pointée sur vous, vous devez obéir à ses instructions, même si vous possédez une arme plus puissante. Il est interdit de la sortir." },
        { titre = "18. Réalisme RP", texte = "Vous devez agir comme vous le feriez dans la vie réelle. Par exemple, si un policier vous menace avec son taser, votre premier réflexe doit être de vous soumettre ou de prendre la fuite si la situation le permet. Adoptez toujours un comportement réaliste et cohérent avec la situation." },
        { titre = "19. Menace armée envers la police", texte = "Si vous sortez une arme face à deux policiers ou plus, ceux-ci peuvent vous ordonner de la lâcher. En cas de refus, ils sont autorisés à ouvrir le feu sans sommation supplémentaire. Si le policier est seul, il doit respecter le Fear RP, sous peine d'être considéré en tort." },
        { titre = "20. Organisation des forces de l'ordre", texte = "Tout policier municipal est interdit d'intervenir dans les affaire de grand banditisme ou individu armée il doit appelé du renfort. À chaque prise de service, les policiers doivent se présenter au bureau du commissaire et attendre ses directives. Toute initiative contraire à la hiérarchie pourra être sanctionnée. Après trois avertissements, ou dès la première faute grave, le joueur pourra être définitivement exclu des métiers de police." },
        { titre = "21. Missions des unités spécialisées", texte = "Les CRS interviennent uniquement lors de mouvements de foule. En dehors de ces interventions, ils assurent la surveillance du commissariat et de la place publique. La BRI doit se consacrer aux enquêtes sur la DZ Mafia et le Clan Yoda, mais peut également intervenir en renfort des CRS." },
        { titre = "22. Missions de la BAC", texte = "Les agents de la BAC doivent agir avec la plus grande discrétion, mener des enquêtes de terrain et effectuer des infiltrations. Ils doivent transmettre les renseignements recueillis à la BRI afin de contribuer aux enquêtes et aux interventions." },
        { titre = "23. Amendes et contraventions", texte = "Les amendes doivent être délivrées principalement par les ASVP, la Police municipale et la Police nationale. Les unités spécialisées doivent privilégier leurs missions respectives." },
        -- La règle 24 n'a pas encore été définie. Ajouter sa ligne ici si nécessaire.
        { titre = "25. Achat de véhicules", texte = "Pour acquérir un véhicule, vous devez vous adresser au vendeur de voitures situé au car dealer. Comme dans la vie réelle, nous privilégions les interactions avec un véritable vendeur plutôt qu'avec un PNJ, afin de favoriser les échanges RP.Si il n'y en a pas le pnj reste disponible" },
        { titre = "26. Armement des voleurs", texte = "Les joueurs exerçant le métier de voleur sont autorisés à acquérir et utiliser des armes lourdes a 2 minimum dans le cadre de leurs activités RP." },
        { titre = "27. Armement des manifestants", texte = "Les manifestants ne sont pas autorisés à posséder d'armes à feu. Seuls les couteaux sont autorisés. En cas de menace au couteau envers les forces de l'ordre, les agents de la BRI assistant les CRS pourront vous abattre sans sommation." },
        { titre = "28. Fuite en véhicule", texte = "Tout joueur prenant la fuite en véhicule alors qu'un policier le tient en joue pourra faire l'objet de tirs sans sommation supplémentaire, dans le cadre du RP." },
        { titre = "29. Armement du vendeur de voitures", texte = "Le vendeur de voitures est uniquement autorisé à posséder des pistolets pour assurer sa défense. Toute arme lourde est interdite dans l'exercice de son métier." },
        { titre = "30. Règlement des chauffeurs Uber", texte = "Le chauffeur Uber peut réclamer le paiement de la course avant de prendre en charge son client. Le port d'armes à feu lui est interdit ; seul le couteau est autorisé pour sa défense." },
        { titre = "31. Dépôt bancaire", texte = "L'argent que vous souhaitez mettre en sécurité doit être confié au banquier. En cas de perte de votre argent à la suite d'un braquage de banque, celui-ci vous sera intégralement restitué après confirmation du banquier." },
        { titre = "32. Agents de sécurité", texte = "Un agent de sécurité est autorisé à vous exclure de l'établissement qu'il protège. Il est interdit de sortir immédiatement une arme en réaction. Vous devez quitter les lieux et pourrez revenir ultérieurement pour une éventuelle vengeance, dans le respect des règles RP." },
        { titre = "33. Braquage de l'armurerie", texte = "Le braquage du vendeur d'armes est autorisé, dans la limite de 3 armes par braquage ainsi que l'argent qu'il possède sur lui. Son établissement étant situé juste à côté du commissariat, les risques d'intervention policière sont particulièrement élevés. À vous d'en assumer les conséquences RP." },
        { titre = "34. Organisations criminelles", texte = "La DZ Mafia et le Clan Yoda sont les organisations les plus redoutées de la ville. Composées de 10 membres chacune et lourdement armées, elles représentent une menace importante. Évitez toute confrontation imprudente. Seule la BRI est habilitée à diriger les interventions contre ces clans, avec le soutien des autres forces de l'ordre." },
        { titre = "35. Droit à un avocat", texte = "Toute personne arrêtée a le droit de bénéficier d'un avocat commis d'office. Les avocats privés ne sont pas autorisés sur Florida RP afin d'éviter les abus et les comportements de troll." },
        { titre = "36. Hiérarchie des forces de l'ordre", texte = "La hiérarchie sur Florida RP est établie dans l'ordre suivant, du grade le moins élevé au plus élevé :\n1. ASVP\n2. Police municipale\n3. Police nationale\n4. BST\n5. BAC\n6. CRS\n7. BRI\n8. Responsable général\n9. Commissaire\n10. IGPN\n11. Juge\n12. Maire\n\nEn l'absence des grades supérieurs, l'autorité revient au grade le plus élevé présent en ville. Par exemple, si la BST représente le grade le plus élevé disponible, les policiers municipaux et nationaux doivent suivre ses directives.\n\nTout abus d'autorité entraînera un avertissement, suivi d'une exclusion des métiers de police en cas de récidive." },
    },
}

