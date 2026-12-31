-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/ch_fire_system/shared/config/ch_fire_config_lang.lua
-- I DO NOT ADVISE YOU TRY TO EDIT BELOW THIS LINE UNLESS YOU UNDERSTAND HOW THIS WORKS!
-- IF YOU WANT TO ADD A LANGUAGE PLEASE OPEN A SUPPORT TICKET ON GMODSTORE.
-- I WILL HELP YOU WITH ANYTHING YOU NEED AND ADD THE LANGUAGE TO THE OFFICIAL SCRIPT.
CH_FireSystem.Config.Lang = CH_FireSystem.Config.Lang or {}

-- Setting spawn points
CH_FireSystem.Config.Lang["Added a new spawn point for fire trucks. The new position is now in effect!"] = {
	["en"] = "Added a new spawn point for fire trucks. The new position is now in effect!",
	["fr"] = "Un nouveau point d'apparition pour les véhicules de pompier a été ajouté, et prend désormais effet!",
	["da"] = "Ny position for brændbiler er tilføjet. Denne position træder i kraft med det samme!",
	["de"] = "Der neue Spawnpunkt für den Feuerwehrwagen ist jetzt aktiv!",
	["pl"] = "Dodano nowy punkt spawnu dla wozów straży pożarnej. Nowa pozycja obowiązuje!",
	["ru"] = "Добавлена новая точка появления для пожарных машин. Новая позиция сейчас в силе!",
	["es"] = "Se ha agregado un nuevo punto de spawn para los camiones de bombero ¡La nueva posición está en funcionamiento!",
	["pt"] = "",
	["cn"] = "增加了一个新的消防车刷新点。新的位置已经生效了!",
	["tr"] = "Itfaiye araclari icin yeni bi olusma noktasi ayarlandi. Artik burasi kullanilacak.",
}

CH_FireSystem.Config.Lang["Only administrators can perform this action!"] = {
	["en"] = "Only administrators can perform this action!",
	["fr"] = "Seuls les administrateurs peuvent exécuter cette action!",
	["da"] = "Kun administratorer kan udføre denne handling!",
	["de"] = "Nur Administratoren können diese Aktion ausführen!",
	["pl"] = "Tylko administratorzy mogą to zrobić!",
	["ru"] = "Только администраторы могут выполнить это действие!",
	["es"] = "¡Sólo los administradores pueden ejecutar esta acción!",
	["pt"] = "",
	["cn"] = "只有管理员才能执行这个操作!",
	["tr"] = "Sadece yetkililer bu eylemi gerceklestirebilir.",
}

CH_FireSystem.Config.Lang["All fire truck spawn positions have been cleared."] = {
	["en"] = "All fire truck spawn positions have been cleared.",
	["fr"] = "Tous les points d'apparition de véhicules de pompier ont été supprimés.",
	["da"] = "Alle pladser for brændbiler er blevet slettet.",
	["de"] = "Alle Spawnpunkte wurden entfernt.",
	["pl"] = "Wszystkie miejsca spawnu dla wozów strażackich zostały usunięte.",
	["ru"] = "Все позиции появления пожарных машин были очищены.",
	["es"] = "Todas los puntos de spawn han sido eliminados.",
	["pt"] = "",
	["cn"] = "所有的消防车刷新点都已清除完毕。",
	["tr"] = "Tum itfaiye araclarinin pozisyonlari temizlendi.",
}

CH_FireSystem.Config.Lang["Type firetruck_addspawnpos to start adding new ones!"] = {
	["en"] = "Type firetruck_addspawnpos to start adding new ones!",
	["fr"] = "Écrivez firetruck_addspawnpos pour commencer а ajouter des points d'apparition de véhicules de pompier!",
	["da"] = "Skriv firetruck_addspawnpos for at tilføje flere positioner!",
	["de"] = "Schreibe 'firetruck_addspawnpos' in die Konsole, um einen neuen Spawnpunkt hinzuzufügen!",
	["pl"] = "Wpisz firetruck_addspawnpos aby dodać nowe miejsca spawnu dla wozów strażackich!",
	["ru"] = "Введите firetruck_addspawnpos, чтобы добавить новые!",
	["es"] = "¡Escribe firetruck_addspawnpos para añadir un nuevo punto de spawn!",
	["pt"] = "",
	["cn"] = "输入 firetruck_addspawnpos 开始添加新的!",
	["tr"] = "firetruck_addspawnpos yazarak yenilerini eklemeye baslayabilirsin",
}

CH_FireSystem.Config.Lang["New position for the firetruck NPC has been succesfully set!"] = {
	["en"] = "New position for the firetruck NPC has been succesfully set!",
	["fr"] = "Une nouvelle position pour le PNJ des véhicules de pompier a été ajouté avec succès!",
	["da"] = "Ny position for brændbil NPC er blevet tilføjet!",
	["de"] = "Eine neue Position für den NPC wurde erfolgreich gesetzt!",
	["pl"] = "Nowe miejsce na NPC od wozów strażackich zostało pomyślnie ustawione!",
	["ru"] = "Новая позиция для NPC пожарной машины была успешно установлена!",
	["es"] = "¡Nueva posición para el NPC de camiones establecida correctamente!",
	["pt"] = "",
	["cn"] = "消防车NPC的新位置已经成功设置!",
	["tr"] = "Itfaiye araci NPC'si nin yeni pozisyonu ayarlandi!",
}

CH_FireSystem.Config.Lang["The NPC will respawn in 5 seconds. Move out the way."] = {
	["en"] = "The NPC will respawn in 5 seconds. Move out the way.",
	["fr"] = "Le PNJ va réapparaitre dans 5 secondes. Veuillez vous éloigner.",
	["da"] = "NPC'en spawner om 5 sekunder. Flyt dig til siden.",
	["de"] = "Der NPC wird in 5 Sekunden neuspawnen! Bitte geh aus dem Weg!",
	["pl"] = "NPC zostanie zrespiony za 5 sekund, zejdź z miejsca respu.",
	["ru"] = "NPC возродится через 5 секунд. Освободите дорогу.",
	["es"] = "El NPC reaparecerá en 5 segundos. Muévete del lugar.",
	["pt"] = "",
	["cn"] = "NPC会在5秒后重现。",
	["tr"] = "NPC 5 saniye sonra canlanicak. Yoldan cekil.",
}

CH_FireSystem.Config.Lang["The NPC has been respawned."] = {
	["en"] = "The NPC has been respawned.",
	["fr"] = "Le PNJ est réapparu.",
	["da"] = "NPC'en er blevet respawnet.",
	["de"] = "Der NPC wurde respawnt!",
	["pl"] = "NPC został zespawnowany.",
	["ru"] = "NPC был возрожден.",
	["es"] = "El NPC ha reaparecido",
	["pt"] = "",
	["cn"] = "NPC已经重生了",
	["tr"] = "NPC yeniden canlandi.",
}

-- Spawn/remove fire truck
CH_FireSystem.Config.Lang["The server owner has not configured any fire truck spawn positions!"] = {
	["en"] = "The server owner has not configured any fire truck spawn positions!",
	["fr"] = "Le propriétaire du serveur n'a pas configuré les points d'apparition des véhicules de pompier!",
	["da"] = "Server ejeren har ikke konfigureret nogle positioner for brændbilerne!",
	["de"] = "Der Server Owner hat keine Spawnpunkte für die Feuerwehr platziert!",
	["pl"] = "Właściciel serwera nie ustawił żadnych miejsc spawnu dla wozów strażackich!",
	["ru"] = "Владелец сервера не настроил ни одной позиции появления пожарных машин!",
	["es"] = "¡El dueño del servidor no ha configurado un punto de spawn para las camionetas!",
	["pt"] = "",
	["cn"] = "服主没有配置任何消防车刷新位置!",
	["tr"] = "Sunucu sahibi hic itfaiye araci canlanma pozisyonu ayarlamadi!",
}

CH_FireSystem.Config.Lang["You already own a fire truck. Please remove your current one to retrieve a new one!"] = {
	["en"] = "You already own a fire truck. Please remove your current one to retrieve a new one!",
	["fr"] = "Vous possédez déjà un véhicule de pompier. Veuillez supprimer celui-ci pour en prendre un autre!",
	["da"] = "Du ejer allerede en brændbil. Aflever venligst din nuværende brændbil for at få en ny!",
	["de"] = "Du besitzt bereits einen Feuerwehrwagen. Bitte entferne diesen, um einen neuen zu bekommen!",
	["pl"] = "Już posiadasz wóz strażacki, prosze usuń go aby dostać nowy!",
	["ru"] = "У вас уже есть пожарная машина. Пожалуйста, верните свою текущую машину, чтобы получить новую!",
	["es"] = "Ya tienes una camioneta ¡Por favor devuelve la antigua para retirar una nueva!",
	["pt"] = "",
	["cn"] = "你已经拥有一辆消防车。请先你现在的消防车收回，才能换一辆新的!",
	["tr"] = "Zaten bir itfaiye aracina sahipsin. Lutfen su an ki araci kaldirin ki yeniden cikartabilesiniz!",
}

CH_FireSystem.Config.Lang["The limitation of maximum fire trucks has been reached!"] = {
	["en"] = "The limitation of maximum fire trucks has been reached!",
	["fr"] = "La limite maximum des véhicules de pompier a été atteinte!",
	["da"] = "Det maksimale antal brændbiler er nået!",
	["de"] = "Du hast das maximale Limit an Feuerwehrwagen erreicht!",
	["pl"] = "Limit wozów strażackich osiągnął maximum!",
	["ru"] = "Максимальное количество пожарных машин достигнуто!",
	["es"] = "¡El límite de camionetas máximo ha sido alcanzado!",
	["pt"] = "",
	["cn"] = "已经达到消防车的上限限制了!",
	["tr"] = "Maksimum cikarilabilecek itfaiye araci sayisina ulasildi.",
}

CH_FireSystem.Config.Lang["You can not retrieve this fire truck as a"] = {
	["en"] = "You can not retrieve this fire truck as a",
	["fr"] = "Vous ne pouvez pas retirer de véhicule de pompier en tant que",
	["da"] = "Du kan ikke få denne brændbil som en",
	["de"] = "Du kannst keinen Feuerwehrwagen ausparken, denn du bist ein",
	["pl"] = "Nie możesz odzyskać tego wozu strażackiego jako",
	["ru"] = "Вы не можете пользоваться этой пожарной машиной за",
	["es"] = "No puedes retirar una camioneta como un",
	["pt"] = "",
	["cn"] = "你不能把这辆消防车当做一个",
	["tr"] = "Itfaiye aracini su meslekteyken cikartamazsiniz",
}

CH_FireSystem.Config.Lang["You are not the required ulx rank to retrieve the"] = {
	["en"] = "You are not the required ulx rank to retrieve the",
	["fr"] = "Vous n'avez pas le grade ulx requis pour récupérer le",
	["da"] = "Du er ikke tilstrækkeligt højt ULX rang for at hente brændbilen",
	["de"] = "Du hast nicht den erforderlichen ULX Rang für den",
	["pl"] = "Nie masz rangi ULX aby odzyskać",
	["ru"] = "Вы не имеете определённого ulx ранга чтобы получить",
	["es"] = "No tienes el rango ULX específico para retirar la",
	["pt"] = "",
	["cn"] = "你不在ULX权限组中，无法检索",
	["tr"] = "Sunu almak icin gerekli ulx rutbesine sahip degilsin",
}

CH_FireSystem.Config.Lang["You have successfully retrieved a"] = {
	["en"] = "You have successfully retrieved a",
	["fr"] = "Vous avez avec succès retiré un",
	["da"] = "Du har hentet brændbilen",
	["de"] = "Du hast den folgenden Feuerwehrwagen ausgeparkt:",
	["pl"] = "Pomyślnie odzyskałeś plik",
	["ru"] = "Вы успешно получили",
	["es"] = "Has retirado exitosamente una",
	["pt"] = "",
	["cn"] = "你已成功检索到一个",
	["tr"] = "Sundan basariyla geri aldiniz",
}

CH_FireSystem.Config.Lang["Your fire truck has been removed!"] = {
	["en"] = "Your fire truck has been removed!",
	["fr"] = "Votre véhicule de pompier a été supprimé!",
	["da"] = "Din brændbil er blevet afleveret tilbage!",
	["de"] = "Dein Feuerwehrwagen wurde eingeparkt!",
	["pl"] = "Twój wóz strażacki został usunięty!",
	["ru"] = "Ваша пожарная машина была возвращена!",
	["es"] = "¡Tu camioneta ha sido removida!",
	["pt"] = "",
	["cn"] = "你的消防车已经被收回了！",
	["tr"] = "Itfaiye araciniz kaldirildi!",
}

CH_FireSystem.Config.Lang["You don't have a fire truck!"] = {
	["en"] = "You don't have a fire truck!",
	["fr"] = "Vous n'avez pas de véhicule de pompier!",
	["da"] = "Du har ingen brændbil!",
	["de"] = "Du hast noch keinen Feuerwehrwagen!",
	["pl"] = "Nie masz wozu strażackiego!",
	["ru"] = "У вас нет пожарной машины!",
	["es"] = "¡No tienes una camioneta de bomberos!",
	["pt"] = "",
	["cn"] = "你没有消防车！",
	["tr"] = "Itfaiye aracina sahip degilsin.",
}

CH_FireSystem.Config.Lang["Only firefighters can access this NPC!"] = {
	["en"] = "Only firefighters can access this NPC!",
	["fr"] = "Seuls les pompiers peuvent accéder а ce PNJ!",
	["da"] = "Kun brandmænd har adgang til denne NPC!",
	["de"] = "Nur Feuerwehrmänner können diesen NPC benutzen!",
	["pl"] = "Tylko strażacy mogą wejść w interakcje z tym NPC!",
	["ru"] = "Только пожарные могут пользоваться этим NPC!",
	["es"] = "¡Sólo los bomberos pueden acceder a este NPC!",
	["pt"] = "",
	["cn"] = "只有消防员才能使用这个NPC!",
	["tr"] = "Sadece Itfaiye personelleri bu NPC'ye ulasabilir!",
}

-- Extinguisher bonuses
CH_FireSystem.Config.Lang["Extinguishing fire bonus"] = {
	["en"] = "Extinguishing fire bonus",
	["fr"] = "Bonus d'extinction de feu",
	["da"] = "Slukning af brand bonus",
	["de"] = "Du hast ein Feuer gelöscht! Dafür erhältst du",
	["pl"] = "Premia za gaszenie ognia",
	["ru"] = "Вы получили бонус за тушение пожара",
	["es"] = "Bonus de extinguidores",
	["pt"] = "",
	["cn"] = "灭火奖励",
	["tr"] = "Yangin sondurme bonusu",
}

CH_FireSystem.Config.Lang["Extinguishing fire bonus as non-firefighter"] = {
	["en"] = "Extinguishing fire bonus as non-firefighter",
	["fr"] = "Bonus d'extinction de feu en tant que non-pompier",
	["da"] = "Slukning af brand bonus som civil",
	["de"] = "Du hast ein Feuer gelöscht! Du erhältst eine Belohnung in Höhe von",
	["pl"] = "Premia za gaszenie ognia jako strażak",
	["ru"] = "Бонус за тушение пожара в качестве не-пожарника",
	["es"] = "Extinguir fuego bonus como no-bombero",
	["pt"] = "",
	["cn"] = "作为非消防员的灭火奖励",
	["tr"] = "Itfaiye degilken yangin sondurme sonucu alinan bonus",
}

-- Fire extinguisher cabinet entity
CH_FireSystem.Config.Lang["Take Ext."] = {
	["en"] = "Take Ext.",
	["fr"] = "Prendre",
	["da"] = "Brandslukker",
	["de"] = "Nehmen",
	["pl"] = "Weź Ext",
	["ru"] = "Возьмите огнетушитель",
	["es"] = "Tomar Extinguidor",
	["pt"] = "",
	["cn"] = "拿上灭火器。",
	["tr"] = "Yangin Sondurucusu Al",
}

CH_FireSystem.Config.Lang["You cannot take an extinguisher at the moment."] = {
	["en"] = "You cannot take an extinguisher at the moment.",
	["fr"] = "Vous ne pouvez pas prendre d'extincteur pour le moment.",
	["da"] = "Du kan ikke tage en brandslukker på nuverænde tidspunkt og må vente.",
	["de"] = "Du kannst aktuell keinen Feuerlöscher nehmen.",
	["pl"] = "W tej chwili nie możesz wziąć gaśnicy.",
	["ru"] = "Вы не можете взять огнетушитель в данный момент.",
	["es"] = "No puedes tomar un extinguidor ahora mismo.",
	["pt"] = "",
	["cn"] = "你现在不能拿灭火器。",
	["tr"] = "Yangin sondurucusunu su anda alamazsin.",
}

CH_FireSystem.Config.Lang["Succesfully took a citizen extinguisher from the cabinet."] = {
	["en"] = "Succesfully took a citizen extinguisher from the cabinet.",
	["fr"] = "A réussi à prendre un extincteur citoyen du cabinet.",
	["da"] = "Du har taget en brandslukker.",
	["de"] = "Du hast einen Feuerlöscher genommen!",
	["pl"] = "Pomyślnie wyjąłeś z gabinetu gaśnicę obywatelską.",
	["ru"] = "Успешно взят гражданский огнетушитель из кабинета.",
	["es"] = "Has tomado exitosamente un extinguidor para ciudadanos del almacén.",
	["pt"] = "",
	["cn"] = "成功地从消防柜中取出一个公民灭火器。",
	["tr"] = "Dolaptan basariyla yangin sondurucu alindi.",
}

CH_FireSystem.Config.Lang["All fire extinguisher cabinets have been saved!"] = {
	["en"] = "All fire extinguisher cabinets have been saved!",
	["fr"] = "Toutes les armoires d'extincteurs ont été sauvées!",
	["da"] = "Alle brændslukker kabinetter er blevet gemt!",
	["de"] = "Alle Feuerlöscherschränke wurden gespeichert!",
	["pl"] = "Wszystkie szafki gaśnicze zostały zapisane",
	["ru"] = "Все шкафы огнетушителей были сохранены!",
	["es"] = "¡Todos los gabinetes de extintores de incendios se han guardado!",
	["pt"] = "",
	["cn"] = "所有灭火器柜已保存!",
	["tr"] = "Yangin sondurme dolaplari kaydedildi!",
}

-- Admin fire commands
CH_FireSystem.Config.Lang["Please choose a unique name for the fire!"] = {
	["en"] = "Please choose a unique name for the fire!",
	["fr"] = "Choisissez s'il-vous-plait un nom unique pour le feu!",
	["da"] = "Vælg venligst et unikt navn for denne brand lokation.",
	["de"] = "Bitte benutze einen einzigartigen Namen für das Feuer!",
	["pl"] = "Wybierz unikalną nazwę dla ognia!",
	["ru"] = "Пожалуйста, выберите уникальное имя для огня!",
	["es"] = "¡Elige un nombre único para el fuego!",
	["pt"] = "",
	["cn"] = "为火灾起一个独特的名字!",
	["tr"] = "Lutfen yangin icin ozel bir isim seciniz!",
}

CH_FireSystem.Config.Lang["This file name is already in use. Please choose another name for this location of fire."] = {
	["en"] = "This file name is already in use. Please choose another name for this location of fire.",
	["fr"] = "Ce nom de fichier est déjà utilisé. S'il-vous-plait choisissez un autre nom pour cette localisation de feu.",
	["da"] = "Dette navn er allerede i brug. Vælg venligst et andet navn for denne brand lokation.",
	["de"] = "Dieser Name wird bereits verwendet! Bitte benutze einen anderen Namen!",
	["pl"] = "Ta nazwa pliku jest już w użyciu. Wybierz inną nazwę dla tej lokalizacji ognia.",
	["ru"] = "Это имя файла уже используется. Пожалуйста, выберите другое имя для расположения этого пожара.",
	["es"] = "El nombre del archivo ya está en uso. Elige otro nombre para esta zona de fuego.",
	["pt"] = "",
	["cn"] = "这个文件名已经在使用。请为这个位置的火灾选择其他名称。",
	["tr"] = "Bu isim zaten kullanimda. Baska bir isim koyunuz.",
}

CH_FireSystem.Config.Lang["New fire location created!"] = {
	["en"] = "New fire location created!",
	["fr"] = "Nouvelle localisation de feu créée!",
	["da"] = "Ny brand lokation oprettet!",
	["de"] = "Du hast einen neuen Feuerort erstellt!",
	["pl"] = "Stworzono nową lokacje ognia!",
	["ru"] = "Новая локация пожара создана!",
	["es"] = "¡Nueva zona de fuego creada!",
	["pt"] = "",
	["cn"] = "新的火灾点创建!",
	["tr"] = "Yeni ateş konumu yaratildi",
}

CH_FireSystem.Config.Lang["Please enter a filename!"] = {
	["en"] = "Please enter a filename!",
	["fr"] = "Entrez un nom de fichier s'il-vous-plait!",
	["da"] = "Indsæt venligst et filnavn!",
	["de"] = "Gebe einen Namen ein!",
	["pl"] = "Prosze wprowadź nazwe pliku!",
	["ru"] = "Пожалуйста, введите имя файла!",
	["es"] = "¡Por favor ingresa un nombre de archivo!",
	["pt"] = "",
	["cn"] = "请输入一个文件名!",
	["tr"] = "Lutfen bir isim giriniz!",
}

CH_FireSystem.Config.Lang["The selected fire has been removed!"] = {
	["en"] = "The selected fire has been removed!",
	["fr"] = "Le feu selectionné a été supprimé!",
	["da"] = "Den valgte brand er blevet slettet!",
	["de"] = "Das ausgewählte Feuer wurde entfernt!",
	["pl"] = "Wybrany ogień został usunięty!",
	["ru"] = "Выбранный огонь был удален!",
	["es"] = "¡La zona de fuego seleccionada ha sido removida!",
	["pt"] = "",
	["cn"] = "选定的火灾已被移除!",
	["tr"] = "Secilen yangin kaldirildi!",
}

CH_FireSystem.Config.Lang["The selected fire does not exist!"] = {
	["en"] = "The selected fire does not exist!",
	["fr"] = "Le feu selectionné n'existe pas!",
	["da"] = "Den valgte brand eksisterer ikke!",
	["de"] = "Das ausgewählte Feuer existiert nicht!",
	["pl"] = "Wybrany ogień nie istnieje!",
	["ru"] = "Выбранный огонь не существует!",
	["es"] = "¡La zona de fuego seleccionada no existe!",
	["pt"] = "",
	["cn"] = "所选的火灾不存在!",
	["tr"] = "Secilen yangin bulunmuyor",
}

CH_FireSystem.Config.Lang["Successfully deleted all fire locations!"] = {
	["en"] = "Successfully deleted all fire locations!",
	["fr"] = "Suppression réussie de tous les emplacements d'incendie!",
	["da"] = "",
	["de"] = "Alle Feuerorte wurden erfolgreich gelöscht!",
	["pl"] = "Pomyślnie usunięto wszystkie lokalizacje pożarów!",
	["ru"] = "Удачно удалены все места возгорания!",
	["es"] = "¡Se eliminaron con éxito todas las ubicaciones de incendios!",
	["pt"] = "Excluídos com sucesso todos os locais de incêndio!",
	["cn"] = "成功删除了所有火灾地点！",
	["tr"] = "Tüm yangın yerleri başarıyla silindi!",
}

CH_FireSystem.Config.Lang["[ADMIN FIRE] All fires have been turned off."] = {
	["en"] = "[ADMIN FIRE] All fires have been turned off.",
	["fr"] = "[FEU ADMIN] Tous les feux ont été supprimйs.",
	["da"] = "[ADMIN BRAND] Alle brande er blevet slukket.",
	["de"] = "[ADMIN FEUER] Alle Brände wurden gelöscht!",
	["pl"] = "[ADMIN FIRE] Wszystkie płomienie zostaały wyłączone",
	["ru"] = "[ADMIN FIRE] Все пожары были отключены.",
	["es"] = "[FUEGOS ADMIN] Todas las zonas de fuego han sido apagadas.",
	["pt"] = "",
	["cn"] = "[管理火灾]所有的火灾已被关闭。",
	["tr"] = "[ADMIN ATESI] Tum atesler kapatildi.",
}

CH_FireSystem.Config.Lang["[ADMIN FIRE] Fire created at your aim of sight."] = {
	["en"] = "[ADMIN FIRE] Fire created at your aim of sight.",
	["fr"] = "[FEU ADMIN] Feu créé au lieu oé vous regardiez.",
	["da"] = "[ADMIN BRAND] Brand startet ved dit sigte.",
	["de"] = "[ADMIN FEUER] Ein Feuerort wurde hinzugefügt!",
	["pl"] = "[ADMIN FIRE] Ogień został rozpalony w miejscu na które patrzysz",
	["ru"] = "[ADMIN FIRE] Огонь создан в вашем поле зрения.",
	["es"] = "[FUEGOS ADMIN] Zona de fuego creada en tu mira.",
	["pt"] = "",
	["cn"] = "[管理火灾]在你的视线范围内产生的火灾。",
	["tr"] = "[ADMIN ATESI] Yangin baktigin yerde olusturuldu.",
}

CH_FireSystem.Config.Lang["[ADMIN FIRE] REMOVING FIRE: YOU ONLY USE THE LAST OF THE FILE NAME."] = {
	["en"] = "[ADMIN FIRE] REMOVING FIRE: YOU ONLY USE THE LAST OF THE FILE NAME.",
	["fr"] = "[FEU ADMIN] SUPPRESSION DU FEU: VOUS UTILISEZ UNIQUEMENT LA FIN DU NOM DE FICHIER.",
	["da"] = "[ADMIN BRAND] FJERNE BRAND: DU SKAL KUN BRUGE DEN SIDSTE DEL AF FIL NAVNET.",
	["de"] = "[ADMIN FEUER] ENTFERNUNG VOM FEUERORT: DU BENUTZT NUR DAS ENDE VOM NAMEN DES FEUERORTS.",
	["pl"] = "[ADMIN FIRE] USUWANIE POŻARU: WYKORZYSTUJESZ TYLKO OSTATNĄ NAZWĘ PLIKU.",
	["ru"] = "[ADMIN FIRE] УДАЛЕНИЕ ОГНЯ: ИСПОЛЬЗУЙТЕ ТОЛЬКО ПОСЛЕДНИЕ ИМЯ ФАЙЛА.",
	["es"] = "[FUEGOS ADMIN] REMOVIENDO ZONA: SÓLO USA LA ÚLTIMA PALABRA DEL ARCHIVO",
	["pt"] = "",
	["cn"] = "[管理火灾]删除火灾：只用文件名的最后一个。",
	["tr"] = "[ADMIN ATESI] ATESİ KALDIRMA: DOSYANIN SON ISMINI KULLANIN",
}

CH_FireSystem.Config.Lang["[ADMIN FIRE] SO IF A FILE NAME IS CALLED 'FIRE_LOCATION_TRAIN', THEN YOU WOULD USE 'CH_REMOVE_FIRE TRAIN' TO REMOVE IT!"] = {
	["en"] = "[ADMIN FIRE] SO IF A FILE NAME IS CALLED 'FIRE_LOCATION_TRAIN', THEN YOU WOULD USE 'CH_REMOVE_FIRE TRAIN' TO REMOVE IT!",
	["fr"] = "[FEU ADMIN] DONC SI UN NOM DE FICHIER ÉTAIT APPELÉ 'FIRE_LOCATION_TRAIN', VOUS UTILISERIEZ 'CH_REMOVE_FIRE TRAIN' POUR LE SUPPRIMER!",
	["da"] = "[ADMIN BRAND] SÅ HVIS DIN FIL ER KALDET 'FIRE_LOCATION_TRAIL', SÅ SKAL DU SKRIVE 'CH_REMOVE_FIRE TRAIN FOR AT SLETTE DEN!",
	["de"] = "[ADMIN FEUER] WÄRE DER NAME VOM FEUERORT 'FIRE_LOCATION_TRAIN' GEWESEN, DANN MÜSSTEST DU 'CH_REMOVE_FIRE TRAIN' SCHREIBEN, UM DEN FEUERORT ZU ENTFERNEN!",
	["pl"] = "[ADMIN FIRE] KIEDY NAZWĄ PLIKU JEST 'FIRE_LOCATION_TRAIN', ABY GO USUNĄĆ MUSISZ WPISAĆ 'CH_REMOVE_FIRE TRAIN'",
	["ru"] = "[ADMIN FIRE] ТАК, ЕСЛИ ИМЯ ФАЙЛА НАЗЫВАЕТСЯ «FIRE_LOCATION_TRAIN», ТО ВАМ СЛЕДУЕТ ИСПОЛЬЗОВАТЬ «CH_REMOVE_FIRE TRAIN», ЧТОБЫ УДАЛИТЬ ЕГО!",
	["es"] = "[FUEGOS ADMIN] SI EL ARCHIVO SE LLAMA 'FIRE_LOCATION_TRAIN' ENTONCES DEBERÁS USAR 'CH_REMOVE_FIRE TRAIN' PARA REMOVERLO",
	["pt"] = "",
	["cn"] = "[管理火灾]所以如果一个文件名叫'fire_location_train'，那么你可以用'ch_remove_fire train'来删除它!",
	["tr"] = "[ADMIN ATESI] EGER DOSYA ADI 'FIRE_LOCATION_TRAIN', O ZAMAN 'CH_REMOVE_FIRE TRAIN' KULLANIP KALDIRABILIRSINIZ!",
}

CH_FireSystem.Config.Lang["[ADMIN FIRE] You have started all fires at all set spawn locations."] = {
	["en"] = "[ADMIN FIRE] You have started all fires at all set spawn locations.",
	["fr"] = "[FEU ADMIN] Vous avez démarré tous les feux а tous les lieux d'apparition de feu.",
	["da"] = "[ADMIN BRAND] Du har startet brande pе alle lokationer.",
	["de"] = "[ADMIN FEUER] Du hast das Feuer für jeden Feuerort gespawnt!",
	["pl"] = "[ADMIN FIRE] Rozpaliłeś wszystkie pożary we wszystkich ustalonych miejscach odradzania",
	["ru"] = "[ADMIN FIRE] Вы начали все пожары во всех установленных местах спавна.",
	["es"] = "[FUEGOS ADMIN] Has activado todas las zonas de fuego en sus puntos de spawn.",
	["pt"] = "",
	["cn"] = "[管理火灾]你已经在所有设定的刷新点启动了所有的火灾。",
	["tr"] = "[ADMIN ATESI] Tum yangin noktalarinda ates spawnlandi.",
}

CH_FireSystem.Config.Lang["[ADMIN FIRE] Amount of active fires:"] = {
	["en"] = "[ADMIN FIRE] Amount of active fires:",
	["fr"] = "[FEU ADMIN] Montant de feux actifs:",
	["da"] = "[ADMIN BRAND] Antal aktive brande:",
	["de"] = "[ADMIN FEUER] Anzahl der aktiven Feuer:",
	["pl"] = "[ADMIN FIRE] Ilość aktywnych pożarów:",
	["ru"] = "[ADMIN FIRE] Количество активных пожаров:",
	["es"] = "[FUEGOS ADMIN] Cantidad de zonas activas:",
	["pt"] = "",
	["cn"] = "[管理火灾] 现行火灾的数量：",
	["tr"] = "[ADMIN ATESI] Aktif ateslerin sayisi",
}

CH_FireSystem.Config.Lang["XP rewarded."] = {
    ["en"] = "XP rewarded.",
    ["fr"] = "XP récompensé",
    ["da"] = "XP givet.",
    ["de"] = "XP bekommen.",
    ["pl"] = "Nagrodzone XP.",
    ["ru"] = "Опыт получен.",
    ["es"] = "Recompensa de EXP",
    ["pt"] = "",
    ["cn"] = "XP奖励。",
    ["tr"] = "TP verildi.",
}

CH_FireSystem.Config.Lang["Your citizen fire extinguisher has expired."] = {
	["en"] = "Your citizen fire extinguisher has expired.",
	["fr"] = "L'extincteur public a été désactivé.",
	["da"] = "Din brandslukker er udløbet.",
	["de"] = "Du kannst deinen Feuerlöscher jetzt nicht mehr verwenden.",
	["pl"] = "Twoja gaśnica straciła ważność.",
	["ru"] = "Срок действия вашего огнетушителя истек.",
	["es"] = "Su extintor de incendios ha caducado.",
	["pt"] = "",
	["cn"] = "您的灭火器已过期。",
	["tr"] = "Yangın söndürücünüzün süresi doldu.",
}

CH_FireSystem.Config.Lang["Your citizen fire extinguisher has been activated. You can use it for"] = {
	["en"] = "Your citizen fire extinguisher has been activated. You can use it for",
	["fr"] = "L'extincteur public a été activé. Vous pouvez l'utiliser pendant",
	["da"] = "Din ildslukker er blevet aktiveret. Du kan bruge den i",
	["de"] = "Dein Feuerlöscher wurde aktiviert! Du kannst ihn benutzen für",
	["pl"] = "Twoja gaśnica została aktywowana. Możesz go użyć do",
	["ru"] = "Ваш огнетушитель активирован. Вы можете использовать его для",
	["es"] = "Su extintor de incendios ha sido activado. Puedes usarlo para",
	["pt"] = "",
	["cn"] = "您的灭火器已启动。您可以将其用于",
	["tr"] = "Yangın söndürücünüz devreye girdi. için kullanabilirsin",
}

CH_FireSystem.Config.Lang["seconds."] = {
	["en"] = "seconds.",
	["fr"] = "secondes.",
	["da"] = "sekunder.",
	["de"] = "Sekunden.",
	["pl"] = "sekundy.",
	["ru"] = "секунды.",
	["es"] = "segundos.",
	["pt"] = "",
	["cn"] = "秒。",
	["tr"] = "saniye.",
}

CH_FireSystem.Config.Lang["Firetruck Station"] = {
	["en"] = "Firetruck Station",
	["fr"] = "Station de pompiers",
	["da"] = "Brandstation",
	["de"] = "Feuerwehr - Garage",
	["pl"] = "Stacja Wozów Strażackich",
	["ru"] = "Пожарная станция",
	["es"] = "Estación de Bomberos",
	["pt"] = "",
	["cn"] = "救火车站",
	["tr"] = "itfaiye istasyonu",
}

CH_FireSystem.Config.Lang["Description"] = {
	["en"] = "Description",
	["fr"] = "Description",
	["da"] = "Beskrivelse",
	["de"] = "Beschreibung",
	["pl"] = "Opis",
	["ru"] = "Описание",
	["es"] = "Descripción",
	["pt"] = "",
	["cn"] = "描述",
	["tr"] = "Tanım",
}

CH_FireSystem.Config.Lang["Allowed Jobs"] = {
	["en"] = "Allowed Jobs",
	["fr"] = "Emploi requis",
	["da"] = "Påkrævet job",
	["de"] = "Berufe",
	["pl"] = "Wymagana praca",
	["ru"] = "Требуемая работа",
	["es"] = "Trabajo requerido",
	["pt"] = "",
	["cn"] = "所需工作",
	["tr"] = "Gerekli İş",
}

CH_FireSystem.Config.Lang["Allowed Ranks"] = {
	["en"] = "Allowed Ranks",
	["fr"] = "Rang autorisé",
	["da"] = "Tilladt rang",
	["de"] = "Rang",
	["pl"] = "Dozwolona ranga",
	["ru"] = "Допустимый ранг",
	["es"] = "Rango permitido",
	["pt"] = "",
	["cn"] = "允许等级",
	["tr"] = "İzin Verilen Derece",
}

CH_FireSystem.Config.Lang["All ranks"] = {
	["en"] = "All ranks",
	["fr"] = "Tout",
	["da"] = "Alle",
	["de"] = "Jeder",
	["pl"] = "Wszystko",
	["ru"] = "Все",
	["es"] = "Todo",
	["pt"] = "",
	["cn"] = "全部",
	["tr"] = "Tüm",
}

CH_FireSystem.Config.Lang["Remove"] = {
	["en"] = "Remove",
	["fr"] = "Retirer",
	["da"] = "Fjern",
	["de"] = "Einparken",
	["pl"] = "Usunąć",
	["ru"] = "Удалять",
	["es"] = "Eliminar",
	["pt"] = "",
	["cn"] = "删除救火车",
	["tr"] = "Kaldır",
}

CH_FireSystem.Config.Lang["Retrieve"] = {
	["en"] = "Retrieve",
	["fr"] = "Récupérer",
	["da"] = "Hent",
	["de"] = "Ausparken",
	["pl"] = "Odzyskać",
	["ru"] = "",
	["es"] = "Recuperar",
	["pt"] = "",
	["cn"] = "取回",
	["tr"] = "Geri almak",
}

CH_FireSystem.Config.Lang["You are not allowed to perform this action on your firetruck!"] = {
	["en"] = "You are not allowed to perform this action on your firetruck!",
	["fr"] = "Vous n'êtes pas autorisé à effectuer cette action sur votre camion de pompier !",
	["da"] = "Du må ikke udføre denne handling på din brandbil!",
	["de"] = "Du darfst diese Aktion nicht an deinem Feuerwehrwagen durchführen!",
	["pl"] = "Nie możesz wykonać tej akcji na swoim wozie strażackim!",
	["ru"] = "Вы не можете выполнять это действие на своей пожарной машине!",
	["es"] = "¡No está permitido realizar esta acción en su camión de bomberos!",
	["pt"] = "",
	["cn"] = "您不能在救火车上执行此操作！",
	["tr"] = "İtfaiye aracınızda bu eylemi gerçekleştirmenize izin verilmiyor!",
}

CH_FireSystem.Config.Lang["There is no fire nearby."] = {
	["en"] = "There is no fire nearby.",
	["fr"] = "Il n'y a pas de feu à proximité.",
	["da"] = "Der er ingen ild i nærheden.",
	["de"] = "Es ist kein Feuer in der Nähe!",
	["pl"] = "W pobliżu nie ma ognia.",
	["ru"] = "Поблизости нет огня.",
	["es"] = "No hay fuego cerca.",
	["pt"] = "",
	["cn"] = "附近没有火。",
	["tr"] = "Yakınlarda yangın yok.",
}

CH_FireSystem.Config.Lang["You've failed to break down the faded door!"] = {
	["en"] = "You've failed to break down the faded door!",
	["fr"] = "Vous avez échoué à détruire la porte fanée !",
	["da"] = "Du har fejlet at bryde den falmede dør ned!",
	["de"] = "Du hast es nicht geschafft, die Tür einzuschlagen!",
	["pl"] = "Nie udało ci się wyważyć wyblakłych drzwi!",
	["ru"] = "Вы не смогли сломать выцветшую дверь!",
	["es"] = "¡No has logrado derribar la puerta descolorida!",
	["pt"] = "",
	["cn"] = "你没能打破褪色的门！",
	["tr"] = "Solmuş kapıyı kırmayı başaramadın!",
}

CH_FireSystem.Config.Lang["To active your fire alarm press 'E' on it. Press 'E' again to deactivate."] = {
	["en"] = "To activate your fire alarm press 'E' on it. Press 'E' again to deactivate.",
	["fr"] = "Pour activer votre alarme incendie, appuyez sur 'E'. Appuyez à nouveau sur 'E' pour désactiver.",
	["da"] = "For at aktivere din brandalarm, tryk 'E' på den. Tryk på 'E' igen for at deaktivere.",
	["de"] = "Um deine Brandmelder zu aktivieren, drücke 'E' darauf. Drücke erneut 'E', um sie wieder zu deaktivieren.",
	["pl"] = "Aby aktywować alarm pożarowy, naciśnij 'E'. Naciśnij 'E' ponownie, aby go dezaktywować.",
	["ru"] = "Чтобы активировать вашу пожарную сигнализацию, нажмите 'E'. Нажмите 'E' еще раз, чтобы деактивировать.",
	["es"] = "Para activar tu alarma contra incendios, presiona 'E' sobre ella. Presiona 'E' nuevamente para desactivarla.",
	["pt"] = "",
	["cn"] = "要激活火警，按一下 'E'。再次按 'E' 以停用。",
	["tr"] = "'E'ye basarak yangın alarmını etkinleştirin. Devre dışı bırakmak için tekrar 'E'ye basın.",
}

CH_FireSystem.Config.Lang["You have turned off the alarm!"] = {
	["en"] = "You have turned off the alarm!",
	["fr"] = "Vous avez éteint l'alarme !",
	["da"] = "Du har slået alarmen fra!",
	["de"] = "Du hast den Alarm ausgeschaltet!",
	["pl"] = "Wyłączyłeś alarm!",
	["ru"] = "Вы выключили сигнализацию!",
	["es"] = "¡Has apagado la alarma!",
	["pt"] = "",
	["cn"] = "你已关闭警报！",
	["tr"] = "Alarmı kapattın!",
}

CH_FireSystem.Config.Lang["You have turned on the alarm!"] = {
	["en"] = "You have turned on the alarm!",
	["fr"] = "Vous avez activé l'alarme !",
	["da"] = "Du har slået alarmen til!",
	["de"] = "Du hast den Alarm eingeschaltet!",
	["pl"] = "Włączyłeś alarm!",
	["ru"] = "Вы включили сигнализацию!",
	["es"] = "¡Has encendido la alarma!",
	["pt"] = "",
	["cn"] = "你已启动警报！",
	["tr"] = "Alarmı açtın!",
}

CH_FireSystem.Config.Lang["A fire alarm of yours have started!"] = {
	["en"] = "A fire alarm of yours has started!",
	["fr"] = "Une de vos alarmes incendie s'est déclenchée !",
	["da"] = "Din brandalarm er startet!",
	["de"] = "Einer deiner Feueralarme ist angegangen!",
	["pl"] = "Jedna z twoich alarmów pożarowych została uruchomiona!",
	["ru"] = "Ваш пожарный сигнал сработал!",
	["es"] = "¡Una de tus alarmas de incendios se ha activado!",
	["pt"] = "",
	["cn"] = "你的火警响了！",
	["tr"] = "Bir yangın alarmınız çaldı!",
}

CH_FireSystem.Config.Lang["The C4 has been defused and safely destroyed!"] = {
	["en"] = "The C4 has been defused and safely destroyed!",
	["fr"] = "Le C4 a été désamorcé et détruit en toute sécurité !",
	["da"] = "C4 er blevet uskadeliggjort og sikkert ødelagt!",
	["de"] = "Das C4 wurde entschärft und sicher zerstört!",
	["pl"] = "C4 zostało zneutralizowane i bezpiecznie zniszczone!",
	["ru"] = "C4 был обезврежен и безопасно уничтожен!",
	["es"] = "¡El C4 ha sido desactivado y destruido de forma segura!",
	["pt"] = "",
	["cn"] = "C4 已被拆除并安全销毁！",
	["tr"] = "C4 etkisiz hale getirildi ve güvenli bir şekilde imha edildi!",
}

CH_FireSystem.Config.Lang["The bomb has been deactivated!"] = {
	["en"] = "The bomb has been deactivated!",
	["fr"] = "La bombe a été désactivée !",
	["da"] = "Bomben er blevet deaktiveret!",
	["de"] = "Die Bombe wurde deaktiviert!",
	["pl"] = "Bomba została dezaktywowana!",
	["ru"] = "Бомба была деактивирована!",
	["es"] = "¡La bomba ha sido desactivada!",
	["pt"] = "",
	["cn"] = "炸弹已被停用！",
	["tr"] = "Bomba devre dışı bırakıldı!",
}

CH_FireSystem.Config.Lang["The bomb has been activated!"] = {
	["en"] = "The bomb has been activated!",
	["fr"] = "La bombe a été activée !",
	["da"] = "Bomben er blevet aktiveret!",
	["de"] = "Die Bombe wurde aktiviert!",
	["pl"] = "Bomba została aktywowana!",
	["ru"] = "Бомба была активирована!",
	["es"] = "¡La bomba ha sido activada!",
	["pt"] = "",
	["cn"] = "炸弹已被激活！",
	["tr"] = "Bomba aktive edildi!",
}

CH_FireSystem.Config.Lang["The C4 has no owner. Make sure it spawned through the F4 menu!"] = {
	["en"] = "The C4 has no owner. Make sure it spawned through the F4 menu!",
	["fr"] = "Le C4 n'a pas de propriétaire. Assurez-vous qu'il a été généré via le menu F4 !",
	["da"] = "C4 har ingen ejer. Sørg for, at den kom gennem F4-menuen!",
	["de"] = "Das C4 hat keinen Besitzer. Stelle sicher, dass es über das F4-Menü gekauft wurde!",
	["pl"] = "C4 nie ma właściciela. Upewnij się, że został stworzony przez menu F4!",
	["ru"] = "У C4 нет владельца. Убедитесь, что он появился через меню F4!",
	["es"] = "El C4 no tiene propietario. ¡Asegúrate de que se generó a través del menú F4!",
	["pt"] = "",
	["cn"] = "C4 没有拥有者。请确保它是通过 F4 菜单生成的！",
	["tr"] = "C4'ün sahibi yok. F4 menüsünden geldiğinden emin olun!",
}

CH_FireSystem.Config.Lang["Type !c4phone in your chat if you've planted this explosive. It will open the detonation menu."] = {
	["en"] = "Type !c4phone in your chat if you've planted this explosive. It will open the detonation menu.",
	["fr"] = "Tapez !c4phone dans votre chat si vous avez planté cet explosif. Cela ouvrira le menu de détonation.",
	["da"] = "Skriv !c4phone i din chat, hvis du har plantet denne C4. Det åbner detonationsmenuen.",
	["de"] = "Gebe !c4phone in den Chat ein, wenn du diese Bombe platziert hast. Der Command öffnet das Detonationsmenü.",
	["pl"] = "Wpisz !c4phone w czacie, jeśli zasadziłeś ten ładunek. Otworzy to menu detonacji.",
	["ru"] = "Введите !c4phone в вашем чате, если вы установили этот взрывчатый предмет. Это откроет меню детонации.",
	["es"] = "Escribe !c4phone en tu chat si has plantado este explosivo. Abrirá el menú de detonación.",
	["pt"] = "",
	["cn"] = "如果您已经种植了这个爆炸物，请在您的聊天中输入 !c4phone。这将打开引爆菜单。",
	["tr"] = "Bu patlayıcıyı ektiyseniz sohbetinize !c4phone yazın. Patlatma menüsünü açacaktır.",
}

CH_FireSystem.Config.Lang["You've not planted any remote explosives."] = {
	["en"] = "You've not planted any remote explosives.",
	["fr"] = "Vous n'avez pas planté d'explosifs à distance.",
	["da"] = "Du har ikke plantet nogen fjerntliggende sprængstoffer.",
	["de"] = "Du hast keine Fernzündladungen platziert!",
	["pl"] = "Nie posadziłeś żadnych zdalnych ładunków wybuchowych.",
	["ru"] = "Вы не установили никаких удаленных взрывчатых веществ.",
	["es"] = "No has plantado ningún explosivo remoto.",
	["pt"] = "",
	["cn"] = "您没有种植任何遥控炸药。",
	["tr"] = "Herhangi bir uzaktan patlayıcı eklemediniz.",
}

CH_FireSystem.Config.Lang["C4 Device"] = {
	["en"] = "C4 Device",
	["fr"] = "Dispositif C4",
	["da"] = "C4 enhed",
	["de"] = "C4-Gerät",
	["pl"] = "Urządzenie C4",
	["ru"] = "Устройство C4",
	["es"] = "Dispositivo C4",
	["pt"] = "",
	["cn"] = "C4 设备",
	["tr"] = "C4 Cihazı",
}

CH_FireSystem.Config.Lang["Deactivated"] = {
	["en"] = "Deactivated",
	["fr"] = "Désactivé",
	["da"] = "Deaktiveret",
	["de"] = "Deaktiviert",
	["pl"] = "Dezaktywowany",
	["ru"] = "Деактивирован",
	["es"] = "Desactivado",
	["pt"] = "",
	["cn"] = "已停用",
	["tr"] = "Devre dışı bırakıldı",
}

CH_FireSystem.Config.Lang["Type !c4phone in chat"] = {
	["en"] = "Type !c4phone in chat",
	["fr"] = "Tapez !c4phone dans le chat",
	["da"] = "Skriv !c4phone i chatten",
	["de"] = "Gebe !c4phone im Chat ein",
	["pl"] = "Wpisz !c4phone w czacie",
	["ru"] = "Введите !c4phone в чате",
	["es"] = "Escribe !c4phone en el chat",
	["pt"] = "",
	["cn"] = "在聊天中输入 !c4phone",
	["tr"] = "!c4phone sohbetinde yazın",
}

CH_FireSystem.Config.Lang["To open bomb menu"] = {
	["en"] = "To open bomb menu",
	["fr"] = "Pour ouvrir le menu de la bombe",
	["da"] = "For at åbne bombemenuen",
	["de"] = "Um das Bombenmenü zu öffnen",
	["pl"] = "Aby otworzyć menu bomby",
	["ru"] = "Чтобы открыть меню бомбы",
	["es"] = "Para abrir el menú de la bomba",
	["pt"] = "",
	["cn"] = "要打开炸弹菜单",
	["tr"] = "Bomba menüsünü açmak için",
}

CH_FireSystem.Config.Lang["C4 Detonator"] = {
	["en"] = "C4 Detonator",
	["fr"] = "Détonateur C4",
	["da"] = "C4 detonator",
	["de"] = "C4-Zünder",
	["pl"] = "Detonator C4",
	["ru"] = "Детонатор C4",
	["es"] = "Detonador C4",
	["pt"] = "",
	["cn"] = "C4 引信",
	["tr"] = "C4 Ateşleyici",
}

CH_FireSystem.Config.Lang["Detonate"] = {
	["en"] = "Detonate",
	["fr"] = "Détonez",
	["da"] = "Detonere",
	["de"] = "Detonieren",
	["pl"] = "Detonować",
	["ru"] = "Детонировать",
	["es"] = "Detonar",
	["pt"] = "",
	["cn"] = "引爆",
	["tr"] = "Patlat",
}

CH_FireSystem.Config.Lang["On"] = {
	["en"] = "On",
	["fr"] = "Activé",
	["da"] = "Tændt",
	["de"] = "An",
	["pl"] = "Włączony",
	["ru"] = "Включен",
	["es"] = "Encendido",
	["pt"] = "",
	["cn"] = "开",
	["tr"] = "Açık",
}

CH_FireSystem.Config.Lang["Off"] = {
	["en"] = "Off",
	["fr"] = "Désactivé",
	["da"] = "Slukket",
	["de"] = "Aus",
	["pl"] = "Wyłączony",
	["ru"] = "Выключен",
	["es"] = "Apagado",
	["pt"] = "",
	["cn"] = "关",
	["tr"] = "Kapalı",
}

CH_FireSystem.Config.Lang["You must be near a firetruck or fire hydrant to use the hose!"] = {
	["en"] = "You must be near a firetruck or fire hydrant to use the hose!",
	["fr"] = "Vous devez être près d'un camion de pompier ou d'une borne d'incendie pour utiliser le tuyau !",
	["da"] = "Du skal være i nærheden af en brandbil eller en brandhydrant for at bruge slangen!",
	["de"] = "Du musst dich in der Nähe eines Feuerwehrwagens oder eines Hydranten befinden, um den Schlauch zu benutzen!",
	["pl"] = "Musisz być blisko wozu strażackiego lub hydrantu, aby użyć węża!",
	["ru"] = "Вы должны находиться рядом с пожарной машиной или гидрантом, чтобы использовать шланг!",
	["es"] = "¡Debes estar cerca de un camión de bomberos o de un hidrante para usar la manguera!",
	["pt"] = "",
	["cn"] = "您必须在消防车或消防栓附近才能使用水管！",
	["tr"] = "Su hortumunu kullanmak için bir itfaiye aracının veya itfaiye hidrantının yakınında olmalısınız!",
}


CH_FireSystem.Config.Lang["All fire alarms have been saved to the map!"] = {
	["en"] = "All fire alarms have been saved to the map!",
	["fr"] = "Toutes les alarmes incendie ont été sauvegardées sur la carte !",
	["da"] = "Alle brandalarmer er blevet gemt på kortet!",
	["de"] = "Alle Brandmelder wurden gespeichert!",
	["pl"] = "Wszystkie alarmy pożarowe zostały zapisane na mapie!",
	["ru"] = "Все пожарные сигнализации были сохранены на карте!",
	["es"] = "¡Todas las alarmas contra incendios han sido guardadas en el mapa!",
	["pt"] = "",
	["cn"] = "所有火警已保存到地图上！",
	["tr"] = "Tüm yangın alarmları haritaya kaydedildi!",
}

CH_FireSystem.Config.Lang["All fire hydrants have been saved to the map!"] = {
	["en"] = "All fire hydrants have been saved to the map!",
	["fr"] = "Tous les hydrants ont été enregistrés sur la carte !",
	["da"] = "Alle brandhaner er blevet gemt på kortet!",
	["de"] = "Alle Hydranten wurden gespeichert!",
	["pl"] = "Wszystkie hydranty zostały zapisane na mapie!",
	["ru"] = "Все гидранты были сохранены на карте!",
	["es"] = "¡Todos los hidrantes han sido guardados en el mapa!",
	["pt"] = "",
	["cn"] = "所有消防栓已保存到地图上！",
	["tr"] = "Tüm yangın hidrantları haritaya kaydedildi!",
}

--[[
CH_FireSystem.Config.Lang[""] = {
	["en"] = "",
	["fr"] = "",
	["da"] = "",
	["de"] = "",
	["pl"] = "",
	["ru"] = "",
	["es"] = "",
	["pt"] = "",
	["cn"] = "",
	["tr"] = "",
}
--]]
