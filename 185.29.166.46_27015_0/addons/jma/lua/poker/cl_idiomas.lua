-- oink.industries
-- lua source: addons/jma/lua/poker/cl_idiomas.lua
local C = POKER.C or {}
POKER.C = C

C.IDIOMAS = {{"es", "Español", "ar"}, {"en", "English", "us"}, {"pt", "Português", "br"}, {"fr", "Français", "fr"}, {"de", "Deutsch", "de"}, {"it", "Italiano", "it"}, {"ru", "Русский", "ru"}}

local PAIS = {AR = "es", ES = "es", UY = "es", CL = "es", MX = "es", CO = "es", PE = "es", PY = "es", BO = "es", EC = "es", VE = "es", CR = "es", PA = "es", GT = "es", HN = "es", NI = "es", SV = "es", DO = "es", CU = "es", PR = "es",
	BR = "pt", PT = "pt", FR = "fr", DE = "de", AT = "de", IT = "it", RU = "ru", BY = "ru", KZ = "ru"}

local TEXTO = {}

TEXTO.es = {
	armar = "Armar la mesa", mesa_desc = "Mesa de póker para ocho, con fichas, cartas y crupier.",
	mil = ".", sentate = "%s jugando   ·   E para sentarte", completa = "La mesa está completa.", noplata = "No te alcanza la plata.", nolugar = "Acá no entra la mesa: buscá un lugar despejado y parejo.",
	hay_gente = "Todavía hay gente en la mesa.", sin_lugar = "No tenés lugar para guardarla.", afk = "Te dejamos descansando porque no jugaste.",
	cobraste = "Te llevaste %s.", devuelto = "Te devolvieron %s que habían quedado en la mesa de póker.", tope_plata = "Llegaste al tope de plata del servidor: %s no entraron.",
	ciegas = "Ciegas %s / %s", pozo = "Pozo", lateral = "Pozo lateral", fichas = "Tus fichas", levantarse = "Levantarse", arriba = "Ver desde arriba", ojos = "Primera persona", reglas = "Reglas", ajustes = "Ajustes",
	comprar = "Comprar fichas", descansar = "Descansar", volver = "Volver a jugar", mostrar = "Mostrar cartas",
	novoy = "No voy", paso = "Paso", pago = "Pago %s", apuesto = "Apuesto %s", subo = "Subo a %s", allin = "All in", minimo = "Mínimo", medio = "½ pozo", todo = "Todo",
	teca = "Te toca", juega = "Juega %s", esperando = "Esperando que se sume alguien", proxima = "Ya arranca la mano", descansas = "Estás descansando", sinfichas = "Comprá fichas para jugar", descansa = "Descansa", mirando = "Mirando",
	compra = "¿Con cuánto te sentás?", compra_plata = "Sale de tu plata. Al levantarte te llevás lo que tengas.", compra_libre = "Acá no se juega por plata: las fichas son gratis.", tenes = "Tenés %s", mirar = "Mirar nomás",
	modo = "Se juega", por_plata = "Por plata", sin_plata = "Sin plata", ciega = "Ciegas", comision = "Comisión de la casa", maquinas = "Máquinas", solo_bots = "Las máquinas sólo juegan sin plata.", cobrado = "La casa lleva cobrado %s", despues = "Los cambios entran en la próxima mano.",
	guardar = "Sacar la mesa", cerrar = "Cerrar", salir = "¿Te levantás en medio de la mano?", salir2 = "Perdés lo que ya apostaste. Lo demás te lo llevás.", me_voy = "Me levanto", me_quedo = "Me quedo",
	gana = "%s gana %s", gana_con = "%s gana %s con %s", ayuda = "A / D: mirar a los costados   ·   W / S: acercarse   ·   Clic derecho: mirar libre   ·   E: cambiar la vista",
	sing = {"jota", "reina", "rey", "as"}, plur = {"jotas", "reinas", "reyes", "ases"},
	mano = {"Carta alta: %s", "Par de %s", "Doble par de %s y %s", "Pierna de %s", "Escalera al %s", "Color al %s", "Full de %s y %s", "Póker de %s", "Escalera de color al %s", "Escalera real"},
	nombre = {"Carta alta", "Par", "Doble par", "Pierna", "Escalera", "Color", "Full", "Póker", "Escalera de color", "Escalera real"},
	pasos = {"De mejor a peor. Gana la mejor mano de cinco cartas entre las dos tuyas y las cinco de la mesa.", "El botón DEALER marca al que reparte y corre un lugar por mano. Los dos que siguen ponen las ciegas.", "Cada uno recibe dos cartas tapadas y se apuesta por primera vez.", "Salen tres cartas en la mesa, después una y después otra. Se apuesta en cada vuelta.", "En tu turno podés no ir, pasar si nadie apostó, pagar o subir.", "All in es poner todo. Si no llegás a pagar, jugás por la parte del pozo que cubriste.", "Si dos manos son iguales, el pozo se reparte."}
}

TEXTO.en = {
	armar = "Set up the table", mesa_desc = "Poker table for eight, with chips, cards and a dealer.",
	mil = ",", sentate = "%s playing   ·   E to sit down", completa = "The table is full.", noplata = "You can't afford that.", nolugar = "The table doesn't fit here: find a clear, level spot.",
	hay_gente = "There are still people at the table.", sin_lugar = "You have no room to store it.", afk = "You were sat out because you didn't act.",
	cobraste = "You cashed out %s.", devuelto = "You got back %s that was left on the poker table.", tope_plata = "You hit the server's money cap: %s didn't fit.",
	ciegas = "Blinds %s / %s", pozo = "Pot", lateral = "Side pot", fichas = "Your chips", levantarse = "Leave table", arriba = "View from above", ojos = "First person", reglas = "Rules", ajustes = "Settings",
	comprar = "Buy chips", descansar = "Sit out", volver = "Back in", mostrar = "Show cards",
	novoy = "Fold", paso = "Check", pago = "Call %s", apuesto = "Bet %s", subo = "Raise to %s", allin = "All in", minimo = "Min", medio = "½ pot", todo = "Max",
	teca = "Your turn", juega = "%s to act", esperando = "Waiting for someone to join", proxima = "Next hand is about to start", descansas = "You are sitting out", sinfichas = "Buy chips to play", descansa = "Sitting out", mirando = "Watching",
	compra = "How much do you buy in for?", compra_plata = "It comes out of your money. When you leave, you take what you have.", compra_libre = "No money at this table: chips are free.", tenes = "You have %s", mirar = "Just watch",
	modo = "Playing", por_plata = "For money", sin_plata = "For fun", ciega = "Blinds", comision = "House rake", maquinas = "Bots", solo_bots = "Bots only play for fun.", cobrado = "The house has made %s", despues = "Changes apply from the next hand.",
	guardar = "Remove table", cerrar = "Close", salir = "Leave in the middle of the hand?", salir2 = "You lose what you already bet. You keep the rest.", me_voy = "Leave", me_quedo = "Stay",
	gana = "%s wins %s", gana_con = "%s wins %s with %s", ayuda = "A / D: look around   ·   W / S: lean in   ·   Right click: free look   ·   E: change view",
	sing = {"jack", "queen", "king", "ace"}, plur = {"jacks", "queens", "kings", "aces"},
	mano = {"High card: %s", "Pair of %s", "Two pair, %s and %s", "Three of a kind, %s", "Straight to the %s", "Flush, %s high", "Full house, %s over %s", "Four of a kind, %s", "Straight flush to the %s", "Royal flush"},
	nombre = {"High card", "Pair", "Two pair", "Three of a kind", "Straight", "Flush", "Full house", "Four of a kind", "Straight flush", "Royal flush"},
	pasos = {"Best to worst. The best five-card hand wins, using your two cards and the five on the table.", "The DEALER button moves one seat every hand. The next two players post the blinds.", "Everyone gets two cards face down and there is a first round of betting.", "Three cards are dealt on the table, then one, then another. There is betting after each.", "On your turn you can fold, check if nobody bet, call or raise.", "All in means betting everything. If you can't cover a bet, you play for the part of the pot you matched.", "If two hands are equal, the pot is split."}
}

TEXTO.pt = {
	armar = "Montar a mesa", mesa_desc = "Mesa de pôquer para oito, com fichas, cartas e crupiê.",
	mil = ".", sentate = "%s jogando   ·   E para sentar", completa = "A mesa está cheia.", noplata = "Você não tem dinheiro suficiente.", nolugar = "A mesa não cabe aqui: procure um lugar livre e plano.",
	hay_gente = "Ainda tem gente na mesa.", sin_lugar = "Você não tem espaço para guardá-la.", afk = "Você ficou de fora porque não jogou.",
	cobraste = "Você saiu com %s.", devuelto = "Devolveram %s que tinham ficado na mesa de pôquer.", tope_plata = "Você atingiu o limite de dinheiro do servidor: %s ficaram de fora.",
	ciegas = "Blinds %s / %s", pozo = "Pote", lateral = "Pote paralelo", fichas = "Suas fichas", levantarse = "Sair da mesa", arriba = "Ver de cima", ojos = "Primeira pessoa", reglas = "Regras", ajustes = "Ajustes",
	comprar = "Comprar fichas", descansar = "Ficar de fora", volver = "Voltar a jogar", mostrar = "Mostrar cartas",
	novoy = "Desistir", paso = "Passar", pago = "Pagar %s", apuesto = "Apostar %s", subo = "Aumentar para %s", allin = "All in", minimo = "Mínimo", medio = "½ pote", todo = "Tudo",
	teca = "Sua vez", juega = "Vez de %s", esperando = "Esperando alguém entrar", proxima = "A mão já vai começar", descansas = "Você está de fora", sinfichas = "Compre fichas para jogar", descansa = "De fora", mirando = "Olhando",
	compra = "Com quanto você entra?", compra_plata = "Sai do seu dinheiro. Ao sair, você leva o que tiver.", compra_libre = "Aqui não se joga por dinheiro: as fichas são grátis.", tenes = "Você tem %s", mirar = "Só olhar",
	modo = "Jogando", por_plata = "Por dinheiro", sin_plata = "Sem dinheiro", ciega = "Blinds", comision = "Comissão da casa", maquinas = "Bots", solo_bots = "Os bots só jogam sem dinheiro.", cobrado = "A casa já ganhou %s", despues = "As mudanças valem a partir da próxima mão.",
	guardar = "Tirar a mesa", cerrar = "Fechar", salir = "Sair no meio da mão?", salir2 = "Você perde o que já apostou. O resto é seu.", me_voy = "Sair", me_quedo = "Ficar",
	gana = "%s ganha %s", gana_con = "%s ganha %s com %s", ayuda = "A / D: olhar para os lados   ·   W / S: chegar perto   ·   Botão direito: olhar livre   ·   E: mudar a visão",
	sing = {"valete", "dama", "rei", "ás"}, plur = {"valetes", "damas", "reis", "ases"},
	mano = {"Carta alta: %s", "Par de %s", "Dois pares: %s e %s", "Trinca de %s", "Sequência até %s", "Flush, carta alta %s", "Full house: %s e %s", "Quadra de %s", "Straight flush até %s", "Royal flush"},
	nombre = {"Carta alta", "Par", "Dois pares", "Trinca", "Sequência", "Flush", "Full house", "Quadra", "Straight flush", "Royal flush"},
	pasos = {"Da melhor para a pior. Vence a melhor mão de cinco cartas entre as suas duas e as cinco da mesa.", "O botão DEALER anda um lugar por mão. Os dois seguintes pagam os blinds.", "Cada um recebe duas cartas fechadas e há uma primeira rodada de apostas.", "Saem três cartas na mesa, depois uma e depois outra. Aposta-se a cada vez.", "Na sua vez você pode desistir, passar se ninguém apostou, pagar ou aumentar.", "All in é apostar tudo. Se não cobrir a aposta, você joga pela parte do pote que cobriu.", "Se duas mãos forem iguais, o pote é dividido."}
}

TEXTO.fr = {
	armar = "Installer la table", mesa_desc = "Table de poker pour huit, avec jetons, cartes et croupier.",
	mil = " ", sentate = "%s en jeu   ·   E pour s'asseoir", completa = "La table est complète.", noplata = "Vous n'avez pas assez d'argent.", nolugar = "La table ne tient pas ici : cherchez un endroit dégagé et plat.",
	hay_gente = "Il y a encore du monde à la table.", sin_lugar = "Vous n'avez pas la place de la ranger.", afk = "Vous êtes en pause car vous n'avez pas joué.",
	cobraste = "Vous repartez avec %s.", devuelto = "On vous a rendu %s restés sur la table de poker.", tope_plata = "Vous avez atteint le plafond d'argent du serveur : %s n'ont pas pu être ajoutés.",
	ciegas = "Blindes %s / %s", pozo = "Pot", lateral = "Pot secondaire", fichas = "Vos jetons", levantarse = "Quitter la table", arriba = "Vue de dessus", ojos = "Première personne", reglas = "Règles", ajustes = "Réglages",
	comprar = "Acheter des jetons", descansar = "Faire une pause", volver = "Revenir en jeu", mostrar = "Montrer les cartes",
	novoy = "Se coucher", paso = "Parole", pago = "Suivre %s", apuesto = "Miser %s", subo = "Relancer à %s", allin = "Tapis", minimo = "Min.", medio = "½ pot", todo = "Max.",
	teca = "À vous de jouer", juega = "Au tour de %s", esperando = "En attente d'un joueur", proxima = "La main va commencer", descansas = "Vous êtes en pause", sinfichas = "Achetez des jetons pour jouer", descansa = "En pause", mirando = "Regarde",
	compra = "Avec combien entrez-vous ?", compra_plata = "C'est pris sur votre argent. En partant, vous gardez ce qui vous reste.", compra_libre = "Ici on ne joue pas d'argent : les jetons sont gratuits.", tenes = "Vous avez %s", mirar = "Juste regarder",
	modo = "On joue", por_plata = "Pour de l'argent", sin_plata = "Sans argent", ciega = "Blindes", comision = "Commission", maquinas = "Bots", solo_bots = "Les bots ne jouent que sans argent.", cobrado = "La maison a gagné %s", despues = "Les changements s'appliquent à la main suivante.",
	guardar = "Retirer la table", cerrar = "Fermer", salir = "Partir au milieu de la main ?", salir2 = "Vous perdez ce que vous avez misé. Vous gardez le reste.", me_voy = "Partir", me_quedo = "Rester",
	gana = "%s gagne %s", gana_con = "%s gagne %s avec %s", ayuda = "A / D : regarder autour   ·   W / S : se pencher   ·   Clic droit : vue libre   ·   E : changer de vue",
	sing = {"valet", "dame", "roi", "as"}, plur = {"valets", "dames", "rois", "as"},
	mano = {"Carte haute : %s", "Paire : %s", "Double paire : %s et %s", "Brelan : %s", "Suite, hauteur %s", "Couleur, hauteur %s", "Full : %s et %s", "Carré : %s", "Quinte flush, hauteur %s", "Quinte flush royale"},
	nombre = {"Carte haute", "Paire", "Double paire", "Brelan", "Suite", "Couleur", "Full", "Carré", "Quinte flush", "Quinte flush royale"},
	pasos = {"De la meilleure à la moins bonne. La meilleure main de cinq cartes gagne, avec vos deux cartes et les cinq de la table.", "Le bouton DEALER avance d'une place à chaque main. Les deux joueurs suivants posent les blindes.", "Chacun reçoit deux cartes cachées, puis il y a un premier tour de mises.", "On pose trois cartes sur la table, puis une, puis une autre. On mise à chaque fois.", "À votre tour : se coucher, parole si personne n'a misé, suivre ou relancer.", "Faire tapis, c'est tout miser. Si vous ne couvrez pas la mise, vous jouez pour la part du pot que vous avez suivie.", "Si deux mains sont égales, le pot est partagé."}
}

TEXTO.de = {
	armar = "Tisch aufbauen", mesa_desc = "Pokertisch für acht, mit Chips, Karten und Dealer.",
	mil = ".", sentate = "%s am Tisch   ·   E zum Hinsetzen", completa = "Der Tisch ist voll.", noplata = "Dafür reicht dein Geld nicht.", nolugar = "Hier passt der Tisch nicht hin: Such eine freie, ebene Stelle.",
	hay_gente = "Es sitzen noch Leute am Tisch.", sin_lugar = "Du hast keinen Platz dafür.", afk = "Du setzt aus, weil du nicht gespielt hast.",
	cobraste = "Du nimmst %s mit.", devuelto = "Du hast %s zurückbekommen, die am Pokertisch lagen.", tope_plata = "Du hast das Geldlimit des Servers erreicht: %s konnten nicht gutgeschrieben werden.",
	ciegas = "Blinds %s / %s", pozo = "Pot", lateral = "Side Pot", fichas = "Deine Chips", levantarse = "Aufstehen", arriba = "Ansicht von oben", ojos = "Ego-Ansicht", reglas = "Regeln", ajustes = "Einstellungen",
	comprar = "Chips kaufen", descansar = "Aussetzen", volver = "Weiterspielen", mostrar = "Karten zeigen",
	novoy = "Passen", paso = "Schieben", pago = "Mitgehen %s", apuesto = "Setzen %s", subo = "Erhöhen auf %s", allin = "All in", minimo = "Min.", medio = "½ Pot", todo = "Max.",
	teca = "Du bist dran", juega = "%s ist dran", esperando = "Warten auf Mitspieler", proxima = "Gleich geht es los", descansas = "Du setzt aus", sinfichas = "Kauf Chips, um mitzuspielen", descansa = "Setzt aus", mirando = "Schaut zu",
	compra = "Mit wie viel steigst du ein?", compra_plata = "Das kommt von deinem Geld. Beim Aufstehen nimmst du mit, was du hast.", compra_libre = "Hier geht es nicht um Geld: Die Chips sind gratis.", tenes = "Du hast %s", mirar = "Nur zuschauen",
	modo = "Gespielt wird", por_plata = "Um Geld", sin_plata = "Ohne Geld", ciega = "Blinds", comision = "Anteil des Hauses", maquinas = "Bots", solo_bots = "Bots spielen nur ohne Geld.", cobrado = "Das Haus hat %s verdient", despues = "Änderungen gelten ab der nächsten Hand.",
	guardar = "Tisch entfernen", cerrar = "Schließen", salir = "Mitten in der Hand aufstehen?", salir2 = "Du verlierst deinen Einsatz. Den Rest behältst du.", me_voy = "Aufstehen", me_quedo = "Bleiben",
	gana = "%s gewinnt %s", gana_con = "%s gewinnt %s mit %s", ayuda = "A / D: umsehen   ·   W / S: vorbeugen   ·   Rechtsklick: frei umsehen   ·   E: Ansicht wechseln",
	sing = {"Bube", "Dame", "König", "Ass"}, plur = {"Buben", "Damen", "Könige", "Asse"},
	mano = {"Höchste Karte: %s", "Ein Paar: %s", "Zwei Paare: %s und %s", "Drilling: %s", "Straße bis %s", "Flush, hoch: %s", "Full House: %s und %s", "Vierling: %s", "Straight Flush bis %s", "Royal Flush"},
	nombre = {"Höchste Karte", "Ein Paar", "Zwei Paare", "Drilling", "Straße", "Flush", "Full House", "Vierling", "Straight Flush", "Royal Flush"},
	pasos = {"Von der besten zur schlechtesten. Es gewinnt die beste Hand aus fünf Karten: deine zwei und die fünf auf dem Tisch.", "Der DEALER-Button wandert jede Hand einen Platz weiter. Die nächsten zwei Spieler zahlen die Blinds.", "Jeder bekommt zwei verdeckte Karten, dann gibt es die erste Setzrunde.", "Drei Karten kommen auf den Tisch, dann eine, dann noch eine. Jedes Mal wird gesetzt.", "Wenn du dran bist: passen, schieben (falls niemand gesetzt hat), mitgehen oder erhöhen.", "All in heißt alles setzen. Reicht es nicht, spielst du um den Teil des Pots, den du mitgegangen bist.", "Bei gleichen Händen wird der Pot geteilt."}
}

TEXTO.it = {
	armar = "Monta il tavolo", mesa_desc = "Tavolo da poker per otto, con fiches, carte e croupier.",
	mil = ".", sentate = "%s in gioco   ·   E per sederti", completa = "Il tavolo è al completo.", noplata = "Non hai abbastanza soldi.", nolugar = "Il tavolo qui non ci sta: cerca un posto libero e piano.",
	hay_gente = "C'è ancora gente al tavolo.", sin_lugar = "Non hai spazio per metterlo via.", afk = "Sei in pausa perché non hai giocato.",
	cobraste = "Ti porti via %s.", devuelto = "Ti hanno restituito %s rimasti sul tavolo da poker.", tope_plata = "Hai raggiunto il limite di soldi del server: %s non sono stati aggiunti.",
	ciegas = "Bui %s / %s", pozo = "Piatto", lateral = "Piatto laterale", fichas = "Le tue fiches", levantarse = "Alzati", arriba = "Vista dall'alto", ojos = "Prima persona", reglas = "Regole", ajustes = "Impostazioni",
	comprar = "Compra fiches", descansar = "Pausa", volver = "Torna in gioco", mostrar = "Mostra le carte",
	novoy = "Passo", paso = "Check", pago = "Vedo %s", apuesto = "Punto %s", subo = "Rilancio a %s", allin = "All in", minimo = "Min.", medio = "½ piatto", todo = "Tutto",
	teca = "Tocca a te", juega = "Tocca a %s", esperando = "In attesa di qualcuno", proxima = "La mano sta per iniziare", descansas = "Sei in pausa", sinfichas = "Compra fiches per giocare", descansa = "In pausa", mirando = "Guarda",
	compra = "Con quanto ti siedi?", compra_plata = "Vengono dai tuoi soldi. Quando ti alzi, tieni quello che hai.", compra_libre = "Qui non si gioca a soldi: le fiches sono gratis.", tenes = "Hai %s", mirar = "Guardo e basta",
	modo = "Si gioca", por_plata = "A soldi", sin_plata = "Senza soldi", ciega = "Bui", comision = "Quota della casa", maquinas = "Bot", solo_bots = "I bot giocano solo senza soldi.", cobrado = "La casa ha incassato %s", despues = "Le modifiche valgono dalla prossima mano.",
	guardar = "Togli il tavolo", cerrar = "Chiudi", salir = "Ti alzi a metà mano?", salir2 = "Perdi quello che hai già puntato. Il resto è tuo.", me_voy = "Mi alzo", me_quedo = "Resto",
	gana = "%s vince %s", gana_con = "%s vince %s con %s", ayuda = "A / D: guardati intorno   ·   W / S: avvicinati   ·   Clic destro: vista libera   ·   E: cambia vista",
	sing = {"jack", "donna", "re", "asso"}, plur = {"jack", "donne", "re", "assi"},
	mano = {"Carta alta: %s", "Coppia di %s", "Doppia coppia: %s e %s", "Tris di %s", "Scala, carta alta %s", "Colore, carta alta %s", "Full: %s e %s", "Poker di %s", "Scala colore, carta alta %s", "Scala reale"},
	nombre = {"Carta alta", "Coppia", "Doppia coppia", "Tris", "Scala", "Colore", "Full", "Poker", "Scala colore", "Scala reale"},
	pasos = {"Dalla migliore alla peggiore. Vince la miglior mano di cinque carte tra le tue due e le cinque sul tavolo.", "Il bottone DEALER avanza di un posto a ogni mano. I due giocatori dopo mettono i bui.", "Ognuno riceve due carte coperte e c'è un primo giro di puntate.", "Escono tre carte sul tavolo, poi una, poi un'altra. Si punta ogni volta.", "Quando tocca a te puoi passare, fare check se nessuno ha puntato, vedere o rilanciare.", "All in vuol dire puntare tutto. Se non copri la puntata, giochi per la parte di piatto che hai coperto.", "Se due mani sono uguali, il piatto si divide."}
}

TEXTO.ru = {
	armar = "Поставить стол", mesa_desc = "Покерный стол на восемь мест, с фишками, картами и крупье.",
	mil = " ", sentate = "В игре: %s   ·   E, чтобы сесть", completa = "За столом нет мест.", noplata = "Не хватает денег.", nolugar = "Стол здесь не помещается: найдите свободное ровное место.",
	hay_gente = "За столом ещё есть люди.", sin_lugar = "Некуда его убрать.", afk = "Вы пропускаете игру, потому что не сделали ход.",
	cobraste = "Вы забрали %s.", devuelto = "Вам вернули %s, оставшиеся на покерном столе.", tope_plata = "Вы достигли лимита денег на сервере: %s не зачислено.",
	ciegas = "Блайнды %s / %s", pozo = "Банк", lateral = "Побочный банк", fichas = "Ваши фишки", levantarse = "Встать", arriba = "Вид сверху", ojos = "От первого лица", reglas = "Правила", ajustes = "Настройки",
	comprar = "Купить фишки", descansar = "Пропустить", volver = "Вернуться", mostrar = "Показать карты",
	novoy = "Пас", paso = "Чек", pago = "Колл %s", apuesto = "Ставка %s", subo = "Рейз до %s", allin = "Олл-ин", minimo = "Мин.", medio = "½ банка", todo = "Всё",
	teca = "Ваш ход", juega = "Ходит %s", esperando = "Ждём игроков", proxima = "Раздача сейчас начнётся", descansas = "Вы пропускаете игру", sinfichas = "Купите фишки, чтобы играть", descansa = "Пропускает", mirando = "Смотрит",
	compra = "Со сколькими садитесь?", compra_plata = "Спишется с ваших денег. Когда встанете, заберёте всё, что есть.", compra_libre = "Здесь играют не на деньги: фишки бесплатные.", tenes = "У вас %s", mirar = "Просто смотреть",
	modo = "Игра", por_plata = "На деньги", sin_plata = "Без денег", ciega = "Блайнды", comision = "Доля заведения", maquinas = "Боты", solo_bots = "Боты играют только без денег.", cobrado = "Заведение заработало %s", despues = "Изменения вступят в силу со следующей раздачи.",
	guardar = "Убрать стол", cerrar = "Закрыть", salir = "Встать посреди раздачи?", salir2 = "Вы потеряете уже поставленное. Остальное заберёте.", me_voy = "Встать", me_quedo = "Остаться",
	gana = "%s выигрывает %s", gana_con = "%s выигрывает %s. %s", ayuda = "A / D: смотреть по сторонам   ·   W / S: наклониться   ·   Правая кнопка: свободный обзор   ·   E: сменить вид",
	sing = {"валет", "дама", "король", "туз"}, plur = {"валеты", "дамы", "короли", "тузы"},
	mano = {"Старшая карта: %s", "Пара: %s", "Две пары: %s и %s", "Тройка: %s", "Стрит, старшая карта: %s", "Флеш, старшая карта: %s", "Фулл-хаус: %s и %s", "Каре: %s", "Стрит-флеш, старшая карта: %s", "Роял-флеш"},
	nombre = {"Старшая карта", "Пара", "Две пары", "Тройка", "Стрит", "Флеш", "Фулл-хаус", "Каре", "Стрит-флеш", "Роял-флеш"},
	pasos = {"От лучшей к худшей. Побеждает лучшая комбинация из пяти карт: две ваши и пять на столе.", "Кнопка DEALER каждую раздачу сдвигается на одно место. Двое следующих ставят блайнды.", "Каждый получает две закрытые карты, затем идёт первый круг ставок.", "На стол выкладывают три карты, потом ещё одну и ещё одну. После каждого раза делают ставки.", "В свой ход можно спасовать, сказать чек, если ставок не было, уравнять или повысить.", "Олл-ин значит поставить всё. Если фишек не хватает, вы играете за ту часть банка, которую уравняли.", "Если комбинации равны, банк делится."}
}

local ELIGE = CreateClientConVar("poker_idioma", "", true, false)

function C.Idioma()
	local id = ELIGE:GetString()
	if (TEXTO[id]) then return id end

	id = GetConVar("gmod_language"):GetString():sub(1, 2)
	if (id != "en" and TEXTO[id]) then return id end

	return PAIS[system.GetCountry()] or "en"
end


function C.T(que, ...)
	local texto = TEXTO[C.Idioma()][que] or TEXTO.en[que] or que
	if (select("#", ...) == 0) then return texto end
	return string.format(texto, ...)
end

function C.N(x) return string.Comma(math.floor(x), C.T("mil")) end

function C.Plata(x)
	if (DarkRP and DarkRP.formatMoney) then return DarkRP.formatMoney(x) end
	if (ix and ix.currency) then return ix.currency.Get(x) end
	if (getwblmoneycl) then return "ω" .. C.N(x) end
	return C.N(x)
end

function C.Mano(m)
	if (!m) then return end

	local t = TEXTO[C.Idioma()]
	local lista = (m[1] == 1 or m[1] == 5 or m[1] == 6 or m[1] == 9) and t.sing or t.plur
	local function Num(n) return n and (n > 10 and lista[n - 10] or tostring(n)) or "" end

	return string.format(t.mano[m[1]], Num(m[2]), Num(m[3]))
end

function C.Item()
	local item = ix and ix.item.list.mesa_poker
	if (!item) then return end

	item.description = C.T("mesa_desc")
	item.functions.Armar.name, item.functions.Armar.tip = C.T("armar"), C.T("mesa_desc")
end

function C.CambiaIdioma(id)
	ELIGE:SetString(id)
	C.Item()
end

C.TEXTO = TEXTO

