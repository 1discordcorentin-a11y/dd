-- oink.industries
-- lua source: addons/jma/lua/magnate/cl_cartas.lua
local M = MAGNATE
local C = M.C
local CARTAS = {}

CARTAS.es = {
	noticias = {
		"Arranca la temporada alta. Avanzá hasta la Salida y cobrá %s.",
		"Te invitan a una inauguración. Avanzá hasta %s.",
		"Abre una feria en Berlín. Avanzá hasta %s. Si pasás por la Salida, cobrás %s.",
		"¡Es carnaval en Río! Avanzá hasta %s. Si pasás por la Salida, cobrás %s.",
		"Vuelo sobrevendido: te cambian el pasaje. Avanzá hasta el próximo aeropuerto. Si tiene dueño, le pagás el doble.",
		"Ganaste millas en un sorteo. Avanzá hasta el próximo aeropuerto. Si tiene dueño, le pagás el doble.",
		"Corte en toda la ciudad. Avanzá hasta el próximo servicio. Si tiene dueño, le pagás diez veces los dados.",
		"Suben tus acciones. Cobrás %s.",
		"El juez te creyó. Guardá esta carta: te saca de la cárcel gratis.",
		"Te olvidaste las llaves. Retrocedé %s casilleros.",
		"Encontraron tu cuenta sin declarar. Vas preso, sin pasar por la Salida.",
		"Inspección municipal. Pagás %s por cada casa y %s por cada hotel.",
		"Multa por exceso de velocidad. Pagás %s.",
		"Apareció tu valija perdida. Avanzá hasta %s. Si pasás por la Salida, cobrás %s.",
		"Te toca invitar la cena. Pagás %s a cada jugador.",
		"Compraron los derechos de tu novela. Cobrás %s."
	},
	correo = {
		"Telegrama urgente. Avanzá hasta la Salida y cobrá %s.",
		"Le ganaste un juicio a la aseguradora. Cobrás %s.",
		"Cuenta del dentista. Pagás %s.",
		"Vendiste la moto vieja. Cobrás %s.",
		"Carta con sello del juzgado. Guardala: te saca de la cárcel gratis.",
		"Es una citación. Vas preso, sin pasar por la Salida.",
		"Venció tu plazo fijo. Cobrás %s.",
		"Te devuelven un pago de más. Cobrás %s.",
		"Hacés una fiesta y todos colaboran. Cada jugador te da %s.",
		"El seguro te paga el choque. Cobrás %s.",
		"Se rompió el techo. Pagás %s.",
		"Cuota del club atrasada. Pagás %s.",
		"Diste clases de guitarra. Cobrás %s.",
		"Llegaron las expensas. Pagás %s por cada casa y %s por cada hotel.",
		"Tercer puesto en el concurso de empanadas. Cobrás %s.",
		"Herencia de un tío que no conocías. Cobrás %s."
	}
}

CARTAS.en = {
	noticias = {
		"High season is here. Advance to Start and collect %s.",
		"You're invited to a grand opening. Advance to %s.",
		"A trade fair opens in Berlin. Advance to %s. If you pass Start, collect %s.",
		"It's carnival in Rio! Advance to %s. If you pass Start, collect %s.",
		"Overbooked flight: they change your ticket. Advance to the next airport. If it's owned, pay double the rent.",
		"You won air miles in a raffle. Advance to the next airport. If it's owned, pay double the rent.",
		"Blackout across the city. Advance to the next utility. If it's owned, pay ten times the dice.",
		"Your shares are up. Collect %s.",
		"The judge believed you. Keep this card: it gets you out of jail for free.",
		"You forgot your keys. Go back %s spaces.",
		"They found your undeclared account. Go to jail without passing Start.",
		"City inspection. Pay %s for each house and %s for each hotel.",
		"Speeding ticket. Pay %s.",
		"Your lost suitcase turned up. Advance to %s. If you pass Start, collect %s.",
		"Dinner is on you. Pay %s to each player.",
		"Someone bought the rights to your novel. Collect %s."
	},
	correo = {
		"Urgent telegram. Advance to Start and collect %s.",
		"You won your case against the insurer. Collect %s.",
		"Dentist's bill. Pay %s.",
		"You sold the old motorbike. Collect %s.",
		"A letter stamped by the court. Keep it: it gets you out of jail for free.",
		"It's a summons. Go to jail without passing Start.",
		"Your savings deposit matured. Collect %s.",
		"You get an overpayment back. Collect %s.",
		"You throw a party and everyone chips in. Each player gives you %s.",
		"Insurance pays for the crash. Collect %s.",
		"The roof broke. Pay %s.",
		"Overdue club membership. Pay %s.",
		"You gave guitar lessons. Collect %s.",
		"The maintenance bill is here. Pay %s for each house and %s for each hotel.",
		"Third place in the pie contest. Collect %s.",
		"Inheritance from an uncle you never met. Collect %s."
	}
}

CARTAS.pt = {
	noticias = {
		"Começou a alta temporada. Avance até o Início e receba %s.",
		"Você foi convidado para uma inauguração. Avance até %s.",
		"Abre uma feira em Berlim. Avance até %s. Se passar pelo Início, receba %s.",
		"É carnaval no Rio! Avance até %s. Se passar pelo Início, receba %s.",
		"Voo lotado: trocaram sua passagem. Avance até o próximo aeroporto. Se tiver dono, pague o dobro.",
		"Você ganhou milhas num sorteio. Avance até o próximo aeroporto. Se tiver dono, pague o dobro.",
		"Apagão na cidade inteira. Avance até o próximo serviço. Se tiver dono, pague dez vezes os dados.",
		"Suas ações subiram. Receba %s.",
		"O juiz acreditou em você. Guarde esta carta: ela tira você da prisão de graça.",
		"Você esqueceu as chaves. Volte %s casas.",
		"Acharam sua conta não declarada. Vá preso sem passar pelo Início.",
		"Inspeção da prefeitura. Pague %s por casa e %s por hotel.",
		"Multa por excesso de velocidade. Pague %s.",
		"Sua mala perdida apareceu. Avance até %s. Se passar pelo Início, receba %s.",
		"O jantar é por sua conta. Pague %s a cada jogador.",
		"Compraram os direitos do seu romance. Receba %s."
	},
	correo = {
		"Telegrama urgente. Avance até o Início e receba %s.",
		"Você ganhou o processo contra a seguradora. Receba %s.",
		"Conta do dentista. Pague %s.",
		"Você vendeu a moto velha. Receba %s.",
		"Carta com selo do tribunal. Guarde-a: ela tira você da prisão de graça.",
		"É uma intimação. Vá preso sem passar pelo Início.",
		"Sua aplicação venceu. Receba %s.",
		"Devolveram um pagamento a mais. Receba %s.",
		"Você dá uma festa e todos ajudam. Cada jogador lhe dá %s.",
		"O seguro paga a batida. Receba %s.",
		"O telhado quebrou. Pague %s.",
		"Mensalidade do clube atrasada. Pague %s.",
		"Você deu aulas de violão. Receba %s.",
		"Chegou o condomínio. Pague %s por casa e %s por hotel.",
		"Terceiro lugar no concurso de pastéis. Receba %s.",
		"Herança de um tio que você não conhecia. Receba %s."
	}
}

CARTAS.fr = {
	noticias = {
		"La haute saison commence. Avancez jusqu'au Départ et touchez %s.",
		"On vous invite à une inauguration. Avancez jusqu'à : %s.",
		"Un salon ouvre à Berlin. Avancez jusqu'à : %s. Si vous passez par le Départ, touchez %s.",
		"C'est le carnaval à Rio ! Avancez jusqu'à : %s. Si vous passez par le Départ, touchez %s.",
		"Vol complet : on change votre billet. Avancez jusqu'au prochain aéroport. S'il a un propriétaire, payez le double.",
		"Vous gagnez des miles à une tombola. Avancez jusqu'au prochain aéroport. S'il a un propriétaire, payez le double.",
		"Panne dans toute la ville. Avancez jusqu'au prochain service. S'il a un propriétaire, payez dix fois les dés.",
		"Vos actions montent. Touchez %s.",
		"Le juge vous a cru. Gardez cette carte : elle vous fait sortir de prison gratuitement.",
		"Vous avez oublié vos clés. Reculez de %s cases.",
		"On a trouvé votre compte non déclaré. Allez en prison sans passer par le Départ.",
		"Inspection municipale. Payez %s par maison et %s par hôtel.",
		"Amende pour excès de vitesse. Payez %s.",
		"Votre valise perdue est retrouvée. Avancez jusqu'à : %s. Si vous passez par le Départ, touchez %s.",
		"C'est vous qui offrez le dîner. Payez %s à chaque joueur.",
		"On achète les droits de votre roman. Touchez %s."
	},
	correo = {
		"Télégramme urgent. Avancez jusqu'au Départ et touchez %s.",
		"Vous gagnez votre procès contre l'assureur. Touchez %s.",
		"Facture du dentiste. Payez %s.",
		"Vous avez vendu la vieille moto. Touchez %s.",
		"Une lettre du tribunal. Gardez-la : elle vous fait sortir de prison gratuitement.",
		"C'est une convocation. Allez en prison sans passer par le Départ.",
		"Votre placement arrive à terme. Touchez %s.",
		"On vous rembourse un trop-perçu. Touchez %s.",
		"Vous faites une fête et tout le monde participe. Chaque joueur vous donne %s.",
		"L'assurance paie l'accident. Touchez %s.",
		"Le toit est cassé. Payez %s.",
		"Cotisation du club en retard. Payez %s.",
		"Vous avez donné des cours de guitare. Touchez %s.",
		"Les charges sont arrivées. Payez %s par maison et %s par hôtel.",
		"Troisième place au concours de tartes. Touchez %s.",
		"Héritage d'un oncle inconnu. Touchez %s."
	}
}

CARTAS.de = {
	noticias = {
		"Die Hochsaison beginnt. Rücke vor bis Start und kassiere %s.",
		"Du bist zu einer Eröffnung eingeladen. Rücke vor bis %s.",
		"In Berlin eröffnet eine Messe. Rücke vor bis %s. Kommst du über Start, kassiere %s.",
		"Karneval in Rio! Rücke vor bis %s. Kommst du über Start, kassiere %s.",
		"Flug überbucht: Dein Ticket wird geändert. Rücke vor zum nächsten Flughafen. Hat er einen Besitzer, zahlst du doppelt.",
		"Du gewinnst Flugmeilen. Rücke vor zum nächsten Flughafen. Hat er einen Besitzer, zahlst du doppelt.",
		"Ausfall in der ganzen Stadt. Rücke vor zum nächsten Versorger. Hat er einen Besitzer, zahlst du das Zehnfache der Würfel.",
		"Deine Aktien steigen. Kassiere %s.",
		"Der Richter glaubt dir. Behalte diese Karte: Sie bringt dich gratis aus dem Gefängnis.",
		"Du hast die Schlüssel vergessen. Geh %s Felder zurück.",
		"Dein Schwarzgeldkonto ist aufgeflogen. Ab ins Gefängnis, nicht über Start.",
		"Bauaufsicht. Zahle %s je Haus und %s je Hotel.",
		"Strafzettel wegen Raserei. Zahle %s.",
		"Dein verlorener Koffer ist aufgetaucht. Rücke vor bis %s. Kommst du über Start, kassiere %s.",
		"Das Abendessen geht auf dich. Zahle jedem Spieler %s.",
		"Die Rechte an deinem Roman sind verkauft. Kassiere %s."
	},
	correo = {
		"Eiltelegramm. Rücke vor bis Start und kassiere %s.",
		"Du gewinnst den Prozess gegen die Versicherung. Kassiere %s.",
		"Zahnarztrechnung. Zahle %s.",
		"Du hast das alte Motorrad verkauft. Kassiere %s.",
		"Ein Brief vom Gericht. Behalte ihn: Er bringt dich gratis aus dem Gefängnis.",
		"Es ist eine Vorladung. Ab ins Gefängnis, nicht über Start.",
		"Dein Festgeld wird fällig. Kassiere %s.",
		"Eine Überzahlung kommt zurück. Kassiere %s.",
		"Du gibst ein Fest und alle legen zusammen. Jeder Spieler gibt dir %s.",
		"Die Versicherung zahlt den Unfall. Kassiere %s.",
		"Das Dach ist kaputt. Zahle %s.",
		"Vereinsbeitrag überfällig. Zahle %s.",
		"Du hast Gitarrenunterricht gegeben. Kassiere %s.",
		"Die Nebenkosten sind da. Zahle %s je Haus und %s je Hotel.",
		"Dritter Platz beim Kuchenwettbewerb. Kassiere %s.",
		"Erbe von einem unbekannten Onkel. Kassiere %s."
	}
}

CARTAS.it = {
	noticias = {
		"Inizia l'alta stagione. Avanza fino al Via e incassa %s.",
		"Sei invitato a un'inaugurazione. Avanza fino a %s.",
		"Apre una fiera a Berlino. Avanza fino a %s. Se passi dal Via, incassa %s.",
		"È carnevale a Rio! Avanza fino a %s. Se passi dal Via, incassa %s.",
		"Volo al completo: ti cambiano il biglietto. Avanza fino al prossimo aeroporto. Se ha un proprietario, paga il doppio.",
		"Hai vinto delle miglia. Avanza fino al prossimo aeroporto. Se ha un proprietario, paga il doppio.",
		"Blackout in tutta la città. Avanza fino al prossimo servizio. Se ha un proprietario, paga dieci volte i dadi.",
		"Le tue azioni salgono. Incassa %s.",
		"Il giudice ti ha creduto. Conserva questa carta: ti fa uscire gratis di prigione.",
		"Hai dimenticato le chiavi. Torna indietro di %s caselle.",
		"Hanno trovato il tuo conto non dichiarato. Vai in prigione senza passare dal Via.",
		"Ispezione del comune. Paga %s per ogni casa e %s per ogni albergo.",
		"Multa per eccesso di velocità. Paga %s.",
		"È ricomparsa la tua valigia. Avanza fino a %s. Se passi dal Via, incassa %s.",
		"La cena la offri tu. Paga %s a ogni giocatore.",
		"Hanno comprato i diritti del tuo romanzo. Incassa %s."
	},
	correo = {
		"Telegramma urgente. Avanza fino al Via e incassa %s.",
		"Hai vinto la causa contro l'assicurazione. Incassa %s.",
		"Conto del dentista. Paga %s.",
		"Hai venduto la vecchia moto. Incassa %s.",
		"Una lettera del tribunale. Conservala: ti fa uscire gratis di prigione.",
		"È una convocazione. Vai in prigione senza passare dal Via.",
		"Il tuo deposito è scaduto. Incassa %s.",
		"Ti rimborsano un pagamento in più. Incassa %s.",
		"Dai una festa e tutti contribuiscono. Ogni giocatore ti dà %s.",
		"L'assicurazione paga l'incidente. Incassa %s.",
		"Si è rotto il tetto. Paga %s.",
		"Quota del circolo arretrata. Paga %s.",
		"Hai dato lezioni di chitarra. Incassa %s.",
		"Sono arrivate le spese condominiali. Paga %s per ogni casa e %s per ogni albergo.",
		"Terzo posto alla gara di torte. Incassa %s.",
		"Eredità di uno zio mai conosciuto. Incassa %s."
	}
}

CARTAS.ru = {
	noticias = {
		"Начался высокий сезон. Идите на Старт и получите %s.",
		"Вас пригласили на открытие. Идите на: %s.",
		"В Берлине открывается ярмарка. Идите на: %s. Пройдя Старт, получите %s.",
		"В Рио карнавал! Идите на: %s. Пройдя Старт, получите %s.",
		"Рейс переполнен, вам меняют билет. Идите в ближайший аэропорт. Если есть владелец, платите вдвойне.",
		"Вы выиграли мили. Идите в ближайший аэропорт. Если есть владелец, платите вдвойне.",
		"Авария во всём городе. Идите к ближайшей компании. Если есть владелец, платите десятикратную сумму кубиков.",
		"Ваши акции растут. Получите %s.",
		"Судья вам поверил. Сохраните карточку: она бесплатно освободит из тюрьмы.",
		"Вы забыли ключи. Вернитесь на %s клетки назад.",
		"Нашли ваш тайный счёт. Отправляйтесь в тюрьму, не проходя Старт.",
		"Городская проверка. Заплатите %s за каждый дом и %s за каждый отель.",
		"Штраф за превышение скорости. Заплатите %s.",
		"Нашёлся ваш потерянный чемодан. Идите на: %s. Пройдя Старт, получите %s.",
		"Ужин за ваш счёт. Заплатите каждому игроку %s.",
		"Купили права на ваш роман. Получите %s."
	},
	correo = {
		"Срочная телеграмма. Идите на Старт и получите %s.",
		"Вы выиграли суд у страховой. Получите %s.",
		"Счёт от стоматолога. Заплатите %s.",
		"Вы продали старый мотоцикл. Получите %s.",
		"Письмо из суда. Сохраните его: оно бесплатно освободит из тюрьмы.",
		"Это повестка. Отправляйтесь в тюрьму, не проходя Старт.",
		"Подошёл срок вклада. Получите %s.",
		"Вам вернули переплату. Получите %s.",
		"Вы устраиваете праздник, и все скидываются. Каждый игрок даёт вам %s.",
		"Страховка оплатила аварию. Получите %s.",
		"Сломалась крыша. Заплатите %s.",
		"Просрочен взнос в клуб. Заплатите %s.",
		"Вы давали уроки гитары. Получите %s.",
		"Пришли коммунальные счета. Заплатите %s за каждый дом и %s за каждый отель.",
		"Третье место в конкурсе пирогов. Получите %s.",
		"Наследство от незнакомого дяди. Получите %s."
	}
}

function C.TextoCarta(mazo, i, idioma)
	local que, x, y = unpack(M.MAZOS[mazo][i])
	local texto = CARTAS[idioma or C.Idioma()][mazo][i]
	local sueldo = C.Plata(M.Config.Salary)

	if (que == "va") then return x == 0 and texto:format(sueldo) or texto:format(C.Propia(x), sueldo) end
	if (que == "atras") then return texto:format(x) end
	return texto:format(x and C.Plata(x), y and C.Plata(y))
end

