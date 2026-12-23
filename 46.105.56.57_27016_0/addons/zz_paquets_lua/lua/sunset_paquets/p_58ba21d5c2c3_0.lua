-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_58ba21d5c2c3.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/lang/french.lua",[=[
return {
	Name = "French",
	Flag = "flags16/fr.png",
	Phrases = function() return {

		module_name = "Billy's Whitelist",

		insufficient_permissions_jobwhitelist = "La Whitelist/Blacklist ne sont pas activées pour ce métier,\net vous n'avez pas les permissions suffisantes pour les activer.",
		no_data                               = "Aucune Données",
		type                                  = "Type",
		value                                 = "Valeur",
		name                                  = "Nom",
		added_by                              = "Ajouté Par",
		click_delete_entry_tip                = "Cliquez sur une entrée pour la supprimer !",
		copied                                = "Copié !",
		delete_entry                          = "Supprimer Entrée",
		add_player                            = "Ajouter un Joueur",
		add_usergroup                         = "Ajouter Groupe d'Utilisateurs",
		add_lua_function                      = "Ajouter Fonction Lua",
		lua_function                          = "Fonction Lua",
		script_page                           = "Page du Script",
		wiki                                  = "Wiki",
		jobs                                  = "Métiers",
		whitelist                             = "Whitelist",
		blacklist                             = "Blacklist",
		settings                              = "Paramètres",
		enable_whitelist                      = "Activer Whitelist",
		enable_blacklist                      = "Activer Blacklist",
		default_whitelisted                   = "Whitelisté par défaut",
		default_blacklisted                   = "Blacklisté par défaut",
		disable_autoswitch                    = "Désactiver l'AutoSwitch pour ce métier",
		players                               = "Joueurs",
		job                                   = "Métier",
		usergroup                             = "Groupes d'Utilisateurs",
		distance                              = "Distance",
		click_for_options_tip                 = "Cliquez pour les paramètres !",
		refreshing_ellipsis                   = "Actualisation...",
		refreshing_in_1_second                = "Actualisation dans 1 seconde",
		refreshing_in_seconds                 = "Actualisation dans %s secondes",
		operator                              = "Opérateur",
		OperatorsSkipWhitelists_help          = "Lorsque activé, les Opérateurs outre-passeront les whitelists.",
		OperatorsSkipBlacklists_help          = "Lorsque activé, les Opérateurs outre-passeront les blacklists.",
		ShowUnjoinableJobs_help               = "Lorsque désactivé, les joueurs ne verront pas les métiers dont ils ne sont pas whitelistés, ou dont ils sont blacklistés, dans le menu F4.\nSi activé, les joueurs verront le menu F4 dans son état normal.",
		ContextMenu_help                      = "Lorsque activé, les joueurs pourront interragir avec bWhitelist à travers le menu contextuel (recommandé)\nLorsque désactivé, cette fonctionnalité est désactivée.",
		off                                   = "Innactif",
		FunctionMenuKey_help                  = "Vous autorise à assigner une touche de fonction au menu bWhitelist (F1/F2/F3/F4)",
		AutoSwitch_help                       = "Lorsque activé, quand un joueur est whitelisté, il est automatiquement assigné à ce métier. (Fonctionne seulement avec les SteamIDs)",
		SwitchJobOnUnwhitelist_help           = "Lorsque activé, quand un joueur est retiré de la whitelist de son métier, il est automatiquement assigné au métier par défaut. (Fonctionne seulement avec les SteamIDs)",
		SwitchJobOnBlacklist_help             = "Lorsque activé, quand un joueur est blacklisté de son métier, il est automatiquement assigné au métier par défaut. (Fonctionne seulement avec les SteamIDs)",
		NotWhitelistedMsg_help                = "C'est le message affiché lorsqu'un joueur essaie de rejoindre un métier auquel il n'est pas whitelisté.",
		BlacklistedMsg_help                   = "C'est le message affiché lorsqu'un joueur essaie de rejoindre un métier auquel il est blacklisté.",
		NotifyWhitelisted_help                = "Active les notifications lorsqu'un joueur vient d'être whitelisté sur un métier. (Fonctionnement seulement avec les SteamIDs)",
		NotifyWhitelisted_Msg_help            = "C'est le message affiché lorsqu'un joueur vient d'être whitelisté sur un métier.",
		NotifyUnwhitelisted_help              = "Active les notifications lorsqu'un joueur vient d'être retiré de la whitelist d'un métier. (Fonctionnement seulement avec les SteamIDs)",
		NotifyUnwhitelisted_Msg_help          = "C'est le message affiché lorsqu'un joueur vient d'être retiré de la whitelist d'un métier.",
		NotifyBlacklisted_help                = "Active les notifications lorsqu'un joueur vient d'être blacklisté d'un métier. (Fonctionnement seulement avec les SteamIDs)",
		NotifyBlacklisted_Msg_help            = "C'est le message affiché lorsqu'un joueur vient d'être blacklisté d'un métier.",
		NotifyUnblacklisted_help              = "Active les notifications lorsqu'un joueur vient d'être retiré de la blacklist d'un métier. (Fonctionnement seulement avec les SteamIDs)",
		NotifyUnblacklisted_Msg_help          = "C'est le message affiché lorsqu'un joueur vient d'être retiré de la blacklist d'un métier.",
		permissions                           = "Permissions",
		modify_whitelist                      = "Modifier Whitelist",
		modify_blacklist                      = "Modifier Blacklist",
		enable_disable_whitelist              = "Activer/Désactiver Whitelist",
		enable_disable_blacklist              = "Activer/Désactiver Blacklist",
		job_category                          = "Catégorie du Métier",
		steamid                               = "SteamID",
		all_jobs                              = "TOUS LES METIERS",
		save                                  = "Sauvegarder",
		all_jobs_in_category                  = "Tous les métiers dans la catégorie",
		job_categories                        = "Catégories de métier",
		usergroups                            = "Groupes d'Utilisateurs",
		steamids                              = "SteamIDs",
		lua_functions                         = "Fonctions Lua",
		usergroup_ellipsis                    = "Groupes d'Utilisateurs...",
		steamid_ellipsis                      = "SteamID...",
		enter_steamid_ellipsis                = "Entrez SteamID...",
		resets                                = "Réinitialiser",
		enable_buttons                        = "Activer Boutons",
		reset_config                          = "Réinitialiser Config",
		done_exclamation                      = "Terminé !",
		reset_permissions_config              = "Réinitialiser Config Permissions",
		disable_all_whitelists                = "Désactiver Toutes les Whitelists",
		disable_all_blacklists                = "Désactiver Toutes les Blacklists",
		destroy_whitelist                     = "Détruire les Données de Whitelist...",
		destroy_blacklist                     = "Détruire les Données de Blacklist...",
		destroy_all_data                      = "Détruire Toutes les Données",
		destroy_all_data_help                 = "Détruits toutes les données de whitelist et de blacklist, désactive toutes les whitelists et blacklists mais ne réinitialise pas la configuration.",
		reset_everything                      = "Tout Réinitialiser",
		reset_everything_help                 = "Détruits toutes les données de whitelists et blacklists, désactive toutes les whitelists et blacklists et réinitialise la configuration.",
		disable_buttons                       = "Détruits les Boutons",
		open_menu                             = "Ouvrir Menu",
		add_to_whitelist                      = "Ajouter à la Whitelist",
		loading_ellipsis                      = "Chargement...",
		no_whitelists_available               = "Aucunes whitelists disponnibles !",
		add_to_blacklist                      = "Ajouter à la Blacklist",
		no_blacklists_available               = "Aucunes blacklists disponnibles !",
		click_to_focus                        = "Clic pour faire le focus",
		right_click_to_focus                  = "Clic Droit pour faire le focus",
		copy_steamid                          = "Copier SteamID",
		copy_steamid64                        = "Copier SteamID64",
		copy                                  = "Copier",
		default_team_error                    = "Vous ne pouvez pas whitelister/blacklister ce métier car c'est le métier de base.",
		saved_exclamation                     = "Sauvegardé !",
		whitelisted                           = "Whitelisté",
		blacklisted                           = "Blacklisté",
		choose_faction                        = "Choisissez une fonction",
		faction_not_permitted                 = "(Vous n'êtes pas autorisé à rejoindre cette faction)",
		factions                              = "Factions",
		new_faction                           = "Nouvelles Faction",
		destroy_faction_data                  = "Détruire les Données de Faction",
		destroy_faction_data_help             = "Détruits toutes les données de faction (ex: what factions players have chosen)",
		reset_factions_config                 = "Réinitialiser Config des Factions",
		logo_url                              = "URL du Logo... (PNG)",
		faction_name                          = "Nom de la Faction",
		faction_name_tip                      = "Le nom de cette faction",
		description                           = "Description",
		faction_description_tip               = "Les joueurs verront la description lorsqu'ils survoleront la faction avec leur curseur",
		ShowIfNotPermitted                    = "Afficher, même si non-autorisé",
		ShowIfNotPermitted_help               = "Si le joueur n'est pas autorisé à rejoindre la faction, est-ce que cela doit être affiché ?",
		SetTeam                               = "Métier défini pour le joueur",
		SetTeam_help                          = "A quel métier le joueur doit-il est assigné après avoir choisit sa faction ?",
		WhitelistedTo                         = "Whitelisté pour",
		WhitelistedTo_help                    = "A quels métiers de cette faction le joueur doit-il être whitelisté ?",
		BlacklistedFrom                       = "Blacklisté de",
		BlacklistedFrom_help                  = "De quels métiers de cette faction le joueur doit-il est blacklisté ?",
		delete_faction_confirm                = "Etes-vous certain de vouloir supprimer cette faction ?",
		confirm_action                        = "Confirmer Action",
		yes                                   = "Oui",
		no                                    = "Non",
		save_faction                          = "Sauvegarder Faction",
		delete_faction                        = "Supprimer Faction",
		factions_ShowOnFirstJoin              = "Afficher à la première connexion",
		factions_ShowOnFirstJoin_help         = "Afficher le menu de séléction des factions à la première connexion d'un joueur ?",
		factions_ShowOnEveryJoin              = "Afficher à chaque connexion",
		factions_ShowOnEveryJoin_help         = "Afficher le menu de séléction des factions à chaque connexion d'un joueur ?",
		factions_ShowOnEverySpawn             = "Afficher à chaque apparition",
		factions_ShowOnEverySpawn_help        = "Afficher le menu de séléction des factions à chaque apparition d'un joueur ?",
		factions_HelpText                     = "Conseil d'Aide",
		factions_HelpText_help                = "Texte à afficher lorsque le joueur ne survole aucune faction avec son curseur",
		factions_OnPopupSound                 = "Son de Popup",
		factions_OnPopupSound_help            = "Son à jouer lorsque le menu de séléction des factions est ouvert",
		factions_OnHoverSound                 = "Son de Survol",
		factions_OnHoverSound_help            = "Son à jouer lorsqu'une faction est survolée par le curseur du joueur",
		factions_OnSelectionSound             = "Son de Séléction",
		factions_OnSelectionSound_help        = "Son à jouer lorsqu'une faction est séléctionnée",
		factions_PermissionDeniedSound        = "Son Permission Refusée",
		factions_PermissionDeniedSound_help   = "Song à jouer lorsqu'une faction interdite est séléctionnée",
		enable_factions                       = "Activer Factions",
		edit_factions                         = "Modifier Factions",
		chat_command                          = "Commande du Chat",
		console_command                       = "Commande de Console",
		blank_to_disable                      = "Laissez vide pour désactiver",
		add_to_all_whitelists                 = "AJOUTER à toutes les whitelists",
		add_to_all_blacklists                 = "AJOUTER à toutes les blacklists",
		remove_from_all_whitelists            = "SUPPRIMER de toutes les whitelists",
		remove_from_all_blacklists            = "SUPPRIMER de toutes les blacklists",
		bulk_actions                          = "Action de Masse",
		add                                   = "Ajouter",
		remove                                = "Supprimer",
		remove_player                         = "Supprimer Joueur",
		remove_usergroup                      = "Supprimer Groupe d'Utilisateurs",
		remove_lua_function                   = "Supprimer Fonction Lua",
		convert_old_data                      = "Convertir anciennes données de bWhitelist",
		offline                               = "Hors Ligne",
		add_usergroup                         = "Ajouter Groupe d'Utilisateurs",
		no_permission_action                  = "Vous n'avez pas la permission de faire cela !",

} end }]=])
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/lang/polish.lua",[=[
return {
	Name = "Polish",
	Flag = "flags16/pl.png",
	Phrases = function() return {

		module_name = "Billy's Whitelist",

		insufficient_permissions_jobwhitelist = "Whitelista/Czarna Lista nie jest wlączona dla tej pracy,\noraz nie posiadasz wystarczających permisji do wlączenia jej.",
		no_data                               = "Brak danych",
		type                                  = "Typ",
		value                                 = "Wartość",
		name                                  = "Nazwa",
		added_by                              = "Dodano przez",
		click_delete_entry_tip                = "Kliknij na pozycje, by ją usunąć!",
		copied                                = "Skopiowano!",
		delete_entry                          = "Usuń Pozycję",
		add_player                            = "Dodaj Gracza",
		add_usergroup                         = "Dodaj Rangę",
		add_lua_function                      = "Dodaj funkcję Lua",
		lua_function                          = "Funkcja Lua",
		script_page                           = "Strona Skryptu",
		wiki                                  = "Wikipedia",
		jobs                                  = "Prace",
		whitelist                             = "Whitelista",
		blacklist                             = "Blacklista",
		settings                              = "Ustawienia",
		enable_whitelist                      = "Włącz Whiteliste",
		enable_blacklist                      = "Włącz Czarną Listę",
		default_whitelisted                   = "Dodany do Whitelisty domyślnie",
		default_blacklisted                   = "Dodany do Czarnej Listy domyślnie",
		disable_autoswitch                    = "Wyłącz Automatyczną Zmianę dla tej Pracy",
		players                               = "Gracze",
		job                                   = "Praca",
		usergroup                             = "Ranga",
		distance                              = "Dystans",
		click_for_options_tip                 = "Kliknij po Więcej!",
		refreshing_ellipsis                   = "Odświeżanie...",
		refreshing_in_1_second                = "Odświeżanie za 1 sekundę",
		refreshing_in_seconds                 = "Odświeżanie w %s sekundy",
		operator                              = "SuperAdministrator",
		OperatorsSkipWhitelists_help          = "Jeśli to jest włączone, SuperAdministratorzy omijają Whiteliste.",
		OperatorsSkipBlacklists_help          = "Jeśli to jest włączone, SuperAdministratorzy omijają Czarną Listę.",
		ShowUnjoinableJobs_help               = "Jeśli wyłączone, Gracze nie widzą prac w F4 w których są na Czarnej Liście/nie mają Whitelisty.\nJeśli włączone, widzą wszystkie prace.",
		ContextMenu_help                      = "Jeśli włączone, Gracze mogą używać Whitelisty w Context Menu (pod C) Zalecane!\nJeśli wyłączone, ta opcja jest niedostępna.",
		off                                   = "Wyłączone",
		FunctionMenuKey_help                  = "Pozwala dodać klawisz Funkcyjny do Menu Whitelisty (F1/F2/F3/F4)",
		AutoSwitch_help                       = "Jeśli włączone, kiedy Gracz otrzymuje Whitelistę do danej pracy, automatycznie zostanie w nią zmieniony. (Działa tylko ze SteamID)",
		SwitchJobOnUnwhitelist_help           = "Jeśli włączone, kiedy Whitelista zostanie odebrana od Gracza do danej pracy, automatycznie zostanie zmieniony w podstawową pracę. (Działa tylko ze SteamID)",
		SwitchJobOnBlacklist_help             = "Jeśli włączone, kiedy Gracz zostaje dodany do Czarnej Listy danej pracy, automatycznie zostanie zmieniony w podstawową pracę. (Działa tylko ze SteamID)",
		NotWhitelistedMsg_help                = "Wiadomość, którą zobaczy Gracz kiedy nie ma dostępu do danej pracy, kiedy próbuje do niej dołączyć.",
		BlacklistedMsg_help                   = "Wiadomość, którą zobaczy Gracz kiedy znajduje się na Czarnej Liście danej pracy, oraz próbuje do niej dołączyć.",
		NotifyWhitelisted_help                = "Włącz by powiadamiać Graczy, jeśli dostali Whitelistę do danej pracy. (Działa tylko ze SteamID)",
		NotifyWhitelisted_Msg_help            = "Wiadomość, którą zobaczy Gracz kiedy otrzyma Whitelistę do danej pracy.",
		NotifyUnwhitelisted_help              = "Włącz by powiadamiać Graczy, jeśli odebrano Whitelistę do danej pracy. (Działa tylko ze SteamID)",
		NotifyUnwhitelisted_Msg_help          = "Wiadomość, którą zobaczy Gracz kiedy zostanie odebrana Whitelista do danej pracy.",
		NotifyBlacklisted_help                = "Włącz by powiadamiać Graczy, jeśli zostali dodani na Czarną Listę danej pracy. (Działa tylko ze SteamID)",
		NotifyBlacklisted_Msg_help            = "Wiadomość, którą zobaczy Gracz kiedy zostanie dodany do Czarnej Listy danej pracy.",
		NotifyUnblacklisted_help              = "Włącz by powiadamiać Graczy, jeśli zostali usunięci z Czarnej Listy danej pracy. (Działa tylko ze SteamID)",
		NotifyUnblacklisted_Msg_help          = "Wiadomość, którą zobaczy Gracz kiedy zostanie usunięty z Czarnej Listy danej pracy.",
		permissions                           = "Uprawnienia",
		modify_whitelist                      = "Edytuj Whiteliste",
		modify_blacklist                      = "Edytuj Czarną Listę",
		enable_disable_whitelist              = "Włącz/Wyłącz Whiteliste",
		enable_disable_blacklist              = "Włącz/Wyłącz Czarną Listę",
		job_category                          = "Kategoria",
		steamid                               = "SteamID",
		all_jobs                              = "Wszystkie Prace",
		save                                  = "Zapisz",
		all_jobs_in_category                  = "Wszystkie Prace w Kategorii",
		job_categories                        = "Kategorie",
		usergroups                            = "Rangi",
		steamids                              = "SteamID",
		lua_functions                         = "Funkcje Lua",
		usergroup_ellipsis                    = "Ranga...",
		steamid_ellipsis                      = "SteamID...",
		enter_steamid_ellipsis                = "Wpisz SteamID...",
		resets                                = "Zaawansowane",
		enable_buttons                        = "Odblokuj przyciski",
		reset_config                          = "Zresetuj Konfig",
		done_exclamation                      = "Gotowe!",
		reset_permissions_config              = "Zresetuj konfig Uprawnień",
		disable_all_whitelists                = "Wyłącz wszystkie Whitelisty",
		disable_all_blacklists                = "Wyłącz wszystkie Czarne Listy",
		destroy_whitelist                     = "Zniszcz Dane Whitelisty...",
		destroy_blacklist                     = "Zniszcz Dane Czarnych List...",
		destroy_all_data                      = "Zniszcz wszystkie Dane",
		destroy_all_data_help                 = "Usuń Dane Whitelisty i Czarnej Listy, wyłącz Whiteliste i Czarną Liste, lecz nie resetuj konfiguracji.",
		reset_everything                      = "Zresetuj wszystko (!)",
		reset_everything_help                 = "Usuń Dane Whitelisty i Czarnej Listy, wyłącz Whiteliste i Czarną Liste, i resetuje konfiguracje.",
		disable_buttons                       = "Zablokuj przyciski",
		open_menu                             = "Otwórz Menu",
		add_to_whitelist                      = "Dodaj do Whitelisty",
		loading_ellipsis                      = "Wczytywanie...",
		no_whitelists_available               = "Brak dostępnych Whitelist!",
		add_to_blacklist                      = "Dodaj do Czarnej Listy",
		no_blacklists_available               = "Brak dostępnych Czarnych List!",
		click_to_focus                        = "Kliknij by przypiąć",
		right_click_to_focus                  = "Prawy Przycisk by przypiąć",
		copy_steamid                          = "Skopiuj SteamID",
		copy_steamid64                        = "Skopiuj SteamID64",
		copy                                  = "Skopiuj",
		default_team_error                    = "Nie możesz używać Whitelisty/Czarnej Listy, bo jest to domyślna praca.",
		saved_exclamation                     = "Zapisano!",
		whitelisted                           = "Dodano do Whitelisty",
		blacklisted                           = "Dodano do Czarnej Listy",
		choose_faction                        = "Wybierz frakcję",
		faction_not_permitted                 = "(Nie masz uprawnień, by dołączyć do tej Frakcji)",
		factions                              = "Frakcje",
		new_faction                           = "Nowa Frakcja",
		destroy_faction_data                  = "Usuń dane Frakcji",
		destroy_faction_data_help             = "Usuń wszystkie dane Frakcji (np. jakie Frakcje wybrali Gracze)",
		reset_factions_config                 = "Zresetuj konfig Frakcji",
		logo_url                              = "Link do Logo... (PNG)",
		faction_name                          = "Nazwa frakcji",
		faction_name_tip                      = "Nazwa tej frakcji",
		description                           = "Opis",
		faction_description_tip               = "Gracze zobaczą opis po najechaniu na Frakcję",
		ShowIfNotPermitted                    = "Pokaż ignorując uprawnienia Gracza",
		ShowIfNotPermitted_help               = "Jeśli Gracz nie ma uprawnień by dołączyć do Frakcji, powinna być ona pokazana?",
		SetTeam                               = "Praca Gracza",
		SetTeam_help                          = "W jaką pracę powinien zamienić się Gracz po wybraniu tej Frakcji?",
		WhitelistedTo                         = "Dodaj Whiteliste do",
		WhitelistedTo_help                    = "Do jakich prac Gracz powinien mieć Whitelistę w tej Frakcji?",
		BlacklistedFrom                       = "Dodaj do Czarnej Listy",
		BlacklistedFrom_help                  = "W jakich pracach Gracz powinien być na Czarnej Liście w tej Frakcji?",
		delete_faction_confirm                = "Jesteś pewien, że chcesz usunąć te Frakcję?",
		confirm_action                        = "Potwierdź",
		yes                                   = "Tak",
		no                                    = "Nie",
		save_faction                          = "Zapisz Frakcję",
		delete_faction                        = "Usuń Frakcję",
		factions_ShowOnFirstJoin              = "Pokaż na pierwszym dołączeniu",
		factions_ShowOnFirstJoin_help         = "Pokaż wybór Frakcji, kiedy Gracz dołączy pierwszy raz?",
		factions_ShowOnEveryJoin              = "Pokaż na każdym dołączeniu",
		factions_ShowOnEveryJoin_help         = "Pokaż wybór Frakcji za każdym razem, kiedy Gracz dołączy?",
		factions_ShowOnEverySpawn             = "Pokaż na każdym respawnie",
		factions_ShowOnEverySpawn_help        = "Pokaż wybór Frakcji za każdym razem, kiedy Gracz się zrespi?",
		factions_HelpText                     = "Wskazówka",
		factions_HelpText_help                = "Wyświetlony tekst, kiedy żadna Frakcja nie jest najechana myszką",
		factions_OnPopupSound                 = "Dźwięk otwarcia",
		factions_OnPopupSound_help            = "Dźwięk do odtworzenia, kiedy Menu wybrania Frakcji jest otwarte",
		factions_OnHoverSound                 = "Dźwięk najechania",
		factions_OnHoverSound_help            = "Dźwięk do odtworzenia, kiedy Frakcja jest najechana myszką",
		factions_OnSelectionSound             = "Dźwięk wybrania",
		factions_OnSelectionSound_help        = "Dźwięk do odtworzenia, kiedy Frakcja jest wybrana",
		factions_PermissionDeniedSound        = "Dźwięk braku Uprawnień",
		factions_PermissionDeniedSound_help   = "Dźwięk do odtworzenia, kiedy wybrana Frakcja jest niedostępna",
		enable_factions                       = "Włącz Frakcje",
		edit_factions                         = "Edytuj Frakcje",
		chat_command                          = "Komenda Chatu",
		console_command                       = "Komenda w Konsoli",
		blank_to_disable                      = "Zostaw puste by wyłączyć",
		add_to_all_whitelists                 = "DODAJ do wszystkich Whitelist",
		add_to_all_blacklists                 = "DODAJ do wszystkich Czarnych List",
		remove_from_all_whitelists            = "USUŃ z wszystkich Whitelist",
		remove_from_all_blacklists            = "USUŃ z wszystkich Czarnych List",
		bulk_actions                          = "Masowe Akcje",
		add                                   = "Dodaj",
		remove                                = "Usuń",
		remove_player                         = "Usuń Gracza",
		remove_usergroup                      = "Usuń Rangę",
		remove_lua_function                   = "Usuń funkcję Lua",
		convert_old_data                      = "Importuj dane starej Whitelisty",
		offline                               = "Offline",
		add_usergroup                         = "Dodaj Rangę",
		no_permission_action                  = "Nie masz uprawnień do wykonania tej Akcji!",

} end }]=])
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/sh_contextmenu.lua",[=[
local function L(phrase, ...)
	if (#({...}) == 0) then
		return GAS:Phrase(phrase, "jobwhitelist")
	else
		return GAS:PhraseFormat(phrase, "jobwhitelist", ...)
	end
end

if (CLIENT) then
	GAS:ContextProperty("gas_jobwhitelist", {
		MenuLabel = L"module_name",
		MenuIcon = "icon16/group_edit.png",
		MenuOpen = function(self, option, ply, tr)
			GAS.JobWhitelist:OpenContextMenu(option, ply, true)
		end,
		Filter = function(self, ent, ply)
			return GAS.JobWhitelist.Config ~= nil and GAS.JobWhitelist.Config.ContextMenu == true and ent:IsPlayer() and not ent:IsBot() and OpenPermissions:HasPermission(LocalPlayer(), "gmodadminsuite/jobwhitelist")
		end
	})
	
	function GAS.JobWhitelist:OpenContextMenu(option, target_ply, open_menu_btn)
		local target_ply_account_id = target_ply:AccountID()

		local is_operator = OpenPermissions:IsOperator(LocalPlayer())

		if (open_menu_btn) then
			option:AddOption(L"open_menu", function()
				RunConsoleCommand("gmodadminsuite", "jobwhitelist")
			end):SetIcon("icon16/application_form_magnify.png")

			option:AddSpacer()
		end

		local add_to_whitelist, add_to_whitelist_pnl = option:AddSubMenu(L"add_to_whitelist")
		add_to_whitelist_pnl:SetIcon("icon16/report_add.png")

		add_to_whitelist_pnl.LoadingOption = add_to_whitelist:AddOption(L"loading_ellipsis")
		add_to_whitelist_pnl.LoadingOption:SetIcon("icon16/transmit_blue.png")

		local add_to_blacklist, add_to_blacklist_pnl = option:AddSubMenu(L"add_to_blacklist")
		add_to_blacklist_pnl:SetIcon("icon16/report_delete.png")

		add_to_blacklist_pnl.LoadingOption = add_to_blacklist:AddOption(L"loading_ellipsis")
		add_to_blacklist_pnl.LoadingOption:SetIcon("icon16/transmit_blue.png")

		local function OnCursorEntered(self, network_str, is_refresh)
			self:GAS_OLD_OnCursorEntered()

			if (not IsValid(self.LoadingOption)) then return end

			GAS:StartNetworkTransaction("jobwhitelist:contextmenu:" .. network_str, function(transaction_id)
				self.LoadingOption.GAS_transaction_id = transaction_id
				net.WriteEntity(target_ply, 31)
			end, function()
				local data = {}
				for i=1,net.ReadUInt(16) do
					local category_index = net.ReadUInt(16)
					data[category_index] = {}
					for x=1,net.ReadUInt(16) do
						local index = net.ReadUInt(16)
						table.insert(data[category_index], {index = index, name = RPExtraTeams[index].name, listed = net.ReadBool()})
					end
				end

				if (not IsValid(self.LoadingOption)) then return end
				self.LoadingOption:Remove()

				if (GAS:table_IsEmpty(data)) then
					if (network_str == "add_to_whitelist") then
						add_to_whitelist:AddOption(L"no_whitelists_available"):SetIcon("icon16/cancel.png")
					else
						add_to_blacklist:AddOption(L"no_blacklists_available"):SetIcon("icon16/cancel.png")
					end
					return
				end

				self.ListData = data
				self.JobOptions = {{},{}}

				local categories = DarkRP.getCategories().jobs
				for category_index, members in pairs(self.ListData) do
					local submenu, _submenu
					if (network_str == "add_to_whitelist") then
						submenu, _submenu = add_to_whitelist:AddSubMenu(categories[category_index].name)
					else
						submenu, _submenu = add_to_blacklist:AddSubMenu(categories[category_index].name)
					end
					bVGUI_DermaMenuOption_ColorIcon(_submenu, categories[category_index].color)

					table.SortByMember(members, "name", true)
					for _,v in ipairs(members) do
						local job_index = v.index
						local job_name = v.name
						local listed = v.listed
						
						local job_id = OpenPermissions:GetTeamIdentifier(job_index)

						local option = submenu:AddOption(job_name)
						if (network_str == "add_to_whitelist") then
							self.JobOptions[1][job_index] = option
						else
							self.JobOptions[2][job_index] = option
						end

						local perm_str = "whitelist"
						if (network_str == "add_to_blacklist") then perm_str = "blacklist" end
						local can_add = is_operator or OpenPermissions:HasPermission(LocalPlayer(), "gmodadminsuite_jobwhitelist/" .. job_id .. "/" .. perm_str .. "/add_to/steamids")
						local can_remove = is_operator or OpenPermissions:HasPermission(LocalPlayer(), "gmodadminsuite_jobwhitelist/" .. job_id .. "/" .. perm_str .. "/remove_from/steamids")

						function option:OnMouseReleased(m)
							DButton.OnMouseReleased(self, m)
							if (m ~= MOUSE_LEFT or not self.m_MenuClicking) then return end
							self.m_MenuClicking = false

							if (not is_operator and ((self.IsListed and not can_remove) or (not self.IsListed and not can_add))) then
								GAS:PlaySound("error")
								notification.AddLegacy(L"no_permission_action", NOTIFY_ERROR, 2)
								return
							end

							self.IsListed = not self.IsListed
							if (self.IsListed) then
								if (network_str == "add_to_whitelist") then
									if (add_to_blacklist_pnl.JobOptions and IsValid(add_to_blacklist_pnl.JobOptions[2][job_index]) and add_to_blacklist_pnl.JobOptions[2][job_index].IsListed) then
										add_to_blacklist_pnl.ListData[category_index][job_index] = false
										add_to_blacklist_pnl.JobOptions[2][job_index].IsListed = false
										add_to_blacklist_pnl.JobOptions[2][job_index]:SetIcon("icon16/cross.png")
									end
								else
									if (add_to_whitelist_pnl.JobOptions and IsValid(add_to_whitelist_pnl.JobOptions[1][job_index]) and add_to_whitelist_pnl.JobOptions[1][job_index].IsListed) then
										add_to_whitelist_pnl.ListData[category_index][job_index] = false
										add_to_whitelist_pnl.JobOptions[1][job_index].IsListed = false
										add_to_whitelist_pnl.JobOptions[1][job_index]:SetIcon("icon16/cross.png")
									end
								end

								GAS:PlaySound("success")

								self:SetIcon("icon16/tick.png")

								GAS:netStart("jobwhitelist:add_to_list")
									net.WriteBool(network_str == "add_to_blacklist")
									net.WriteUInt(job_index, 16)
									net.WriteUInt(GAS.JobWhitelist.LIST_TYPE_STEAMID, 4)
									net.WriteUInt(target_ply_account_id, 31)
								net.SendToServer()
							else
								GAS:PlaySound("delete")

								self:SetIcon("icon16/cross.png")

								GAS:netStart("jobwhitelist:delete_from_list")
									net.WriteBool(network_str == "add_to_blacklist")
									net.WriteUInt(job_index, 16)
									net.WriteUInt(GAS.JobWhitelist.LIST_TYPE_STEAMID, 4)
									net.WriteUInt(target_ply_account_id, 31)
								net.SendToServer()
							end
						end
						option.IsListed = listed
						if (option.IsListed) then
							option:SetIcon("icon16/tick.png")
						else
							option:SetIcon("icon16/cross.png")
						end
					end
				end
			end)
		end
		local function OnCursorExited(self, network_str)
			self:GAS_OLD_OnCursorExited()

			if (IsValid(self.LoadingOption) and self.LoadingOption.GAS_transaction_id) then
				GAS:CancelNetworkTransaction("jobwhitelist:contextmenu:" .. network_str, self.LoadingOption.GAS_transaction_id)
			end
		end

		add_to_whitelist_pnl.GAS_OLD_OnCursorEntered = add_to_whitelist_pnl.OnCursorEntered
		add_to_whitelist_pnl.GAS_OLD_OnCursorExited = add_to_whitelist_pnl.OnCursorExited
		function add_to_whitelist_pnl:OnCursorEntered()
			OnCursorEntered(self, "add_to_whitelist")
		end
		function add_to_whitelist_pnl:OnCursorExited()
			OnCursorExited(self, "add_to_blacklist")
		end

		add_to_blacklist_pnl.GAS_OLD_OnCursorEntered = add_to_blacklist_pnl.OnCursorEntered
		add_to_blacklist_pnl.GAS_OLD_OnCursorExited = add_to_blacklist_pnl.OnCursorExited
		function add_to_blacklist_pnl:OnCursorEntered()
			OnCursorEntered(self, "add_to_blacklist")
		end
		function add_to_blacklist_pnl:OnCursorExited()
			OnCursorExited(self, "add_to_blacklist")
		end

		if (OpenPermissions:HasPermission(LocalPlayer(), {
			"gmodadminsuite_jobwhitelist/add_to_all_whitelists",
			"gmodadminsuite_jobwhitelist/add_to_all_blacklists",
			"gmodadminsuite_jobwhitelist/remove_from_all_whitelists",
			"gmodadminsuite_jobwhitelist/remove_from_all_blacklists"
		})) then
			option:AddSpacer()

			local bulk_sub, _ = option:AddSubMenu(L"bulk_actions")
			_:SetIcon("icon16/cog.png")

			bulk_sub:AddOption(L"add_to_all_whitelists", function()

				GAS:netStart("jobwhitelist:contextmenu:add_to_all_whitelists")
					net.WriteUInt(target_ply_account_id, 31)
				net.SendToServer()

				bVGUI.MouseInfoTooltip.Create(L"done_exclamation")
				GAS:PlaySound("success")

			end):SetIcon("icon16/user_green.png")

			bulk_sub:AddOption(L"add_to_all_blacklists", function()
				
				GAS:netStart("jobwhitelist:contextmenu:add_to_all_blacklists")
					net.WriteUInt(target_ply_account_id, 31)
				net.SendToServer()

				bVGUI.MouseInfoTooltip.Create(L"done_exclamation")
				GAS:PlaySound("success")

			end):SetIcon("icon16/user_red.png")

			bulk_sub:AddSpacer()

			bulk_sub:AddOption(L"remove_from_all_whitelists", function()
				
				GAS:netStart("jobwhitelist:contextmenu:remove_from_all_whitelists")
					net.WriteUInt(target_ply_account_id, 31)
				net.SendToServer()

				bVGUI.MouseInfoTooltip.Create(L"done_exclamation")
				GAS:PlaySound("success")

			end):SetIcon("icon16/user_green.png")

			bulk_sub:AddOption(L"remove_from_all_blacklists", function()
				
				GAS:netStart("jobwhitelist:contextmenu:remove_from_all_blacklists")
					net.WriteUInt(target_ply_account_id, 31)
				net.SendToServer()

				bVGUI.MouseInfoTooltip.Create(L"done_exclamation")
				GAS:PlaySound("success")

			end):SetIcon("icon16/user_red.png")
		end
	end
else
	GAS:netInit("jobwhitelist:contextmenu:add_to_whitelist")
	GAS:ReceiveNetworkTransaction("jobwhitelist:contextmenu:add_to_whitelist", function(transaction_id, ply)
		local target_ply = net.ReadEntity()
		if (not IsValid(target_ply)) then return end

		local is_operator = OpenPermissions:IsOperator(ply)

		local data = {}
		for category_index, category in pairs(DarkRP.getCategories().jobs) do
			if (#category.members == 0) then continue end
			for _,job in ipairs(category.members) do
				local job_index = job.team
				if (job_index == (GM or GAMEMODE).DefaultTeam) then continue end
				if (not GAS.JobWhitelist:IsWhitelistEnabled(job_index)) then continue end

				local is_whitelisted = false
				if (GAS.JobWhitelist.Whitelists[GAS.JobWhitelist.LIST_TYPE_STEAMID][target_ply:AccountID()]) then
					if (GAS.JobWhitelist.Whitelists[GAS.JobWhitelist.LIST_TYPE_STEAMID][target_ply:AccountID()][job_index]) then
						is_whitelisted = true
					end
				end
				if (not is_operator) then
					local job_id = OpenPermissions:GetTeamIdentifier(job_index)
					if (not OpenPermissions:HasPermission(ply, {"gmodadminsuite_jobwhitelist/" .. job_id .. "/whitelist/add_to/steamids", "gmodadminsuite_jobwhitelist/" .. job_id .. "/whitelist/remove_from/steamids"})) then
						continue
					end
				end

				data[category_index] = data[category_index] or {}
				data[category_index][job_index] = is_whitelisted
			end
		end

		GAS:netStart("jobwhitelist:contextmenu:add_to_whitelist")
			net.WriteUInt(transaction_id, 16)

			net.WriteUInt(table.Count(data), 16)
			for category_index, members in pairs(data) do
				net.WriteUInt(category_index, 16)
				net.WriteUInt(table.Count(members), 16)
				for job_index, is_whitelisted in pairs(members) do
					net.WriteUInt(job_index, 16)
					net.WriteBool(is_whitelisted)
				end
			end
		net.Send(ply)
	end)

	GAS:netInit("jobwhitelist:contextmenu:add_to_blacklist")
	GAS:ReceiveNetworkTransaction("jobwhitelist:contextmenu:add_to_blacklist", function(transaction_id, ply)
		local target_ply = net.ReadEntity()
		if (not IsValid(target_ply)) then return end

		local is_operator = OpenPermissions:IsOperator(ply)

		local data = {}
		for category_index, category in pairs(DarkRP.getCategories().jobs) do
			if (#category.members == 0) then continue end
			for _,job in ipairs(category.members) do
				local job_index = job.team
				if (job_index == (GM or GAMEMODE).DefaultTeam) then continue end
				if (not GAS.JobWhitelist:IsBlacklistEnabled(job_index)) then continue end

				local is_blacklisted = false
				if (GAS.JobWhitelist.Blacklists[GAS.JobWhitelist.LIST_TYPE_STEAMID][target_ply:AccountID()]) then
					if (GAS.JobWhitelist.Blacklists[GAS.JobWhitelist.LIST_TYPE_STEAMID][target_ply:AccountID()][job_index]) then
						is_blacklisted = true
					end
				end
				if (not is_operator) then
					local job_id = OpenPermissions:GetTeamIdentifier(job_index)
					if (not OpenPermissions:HasPermission(ply, {"gmodadminsuite_jobwhitelist/" .. job_id .. "/blacklist/add_to/steamids", "gmodadminsuite_jobwhitelist/" .. job_id .. "/blacklist/remove_from/steamids"})) then
						continue
					end
				end

				data[category_index] = data[category_index] or {}
				data[category_index][job_index] = is_blacklisted
			end
		end

		GAS:netStart("jobwhitelist:contextmenu:add_to_blacklist")
			net.WriteUInt(transaction_id, 16)

			net.WriteUInt(table.Count(data), 16)
			for category_index, members in pairs(data) do
				net.WriteUInt(category_index, 16)
				net.WriteUInt(table.Count(members), 16)
				for job_index, is_blacklisted in pairs(members) do
					net.WriteUInt(job_index, 16)
					net.WriteBool(is_blacklisted)
				end
			end
		net.Send(ply)
	end)
end]=])
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/sh_factions.lua",[=[
if (GAS.JobWhitelist.Factions and IsValid(GAS.JobWhitelist.Factions.Menu)) then
	GAS.JobWhitelist.Factions.Menu:Close()
end

local function L(phrase, ...)
	if (#({...}) == 0) then
		return GAS:Phrase(phrase, "jobwhitelist")
	else
		return GAS:PhraseFormat(phrase, "jobwhitelist", ...)
	end
end

GAS.JobWhitelist.Factions = {}

if (SERVER) then
	GAS.JobWhitelist.Factions.DefaultConfig = {
		Enabled = false,

		Factions = {},

		ShowOnFirstJoin = true,
		ShowOnEveryJoin = false,
		ShowOnEverySpawn = false,

		ShowForJobs = {},
		ShowForJobsOnce = true,

		ShowForUsergroups = {},
		ShowForUsergroupsOnce = true,

		ChatCommand = false,
		ConsoleCommand = false,

		HelpText = "Please select a faction you want to play as",

		OnPopupSound = "gmodadminsuite/popup.ogg",
		OnHoverSound = "gmodadminsuite/btn_light.ogg",
		OnSelectionSound = "gmodadminsuite/success.ogg",
		PermissionDeniedSound = "gmodadminsuite/error.ogg",
	}
	GAS.JobWhitelist.Factions.Config = GAS:GetConfig("jobwhitelist_factions", GAS.JobWhitelist.Factions.DefaultConfig)

	function GAS.JobWhitelist:GetPlayerFaction(ply)
		local fac_index = GAS.JobWhitelist.PlayerFactions[ply]
		if (fac_index == nil) then return nil end
		return GAS.JobWhitelist.Factions.Config.Factions[fac_index]
	end

	GAS.JobWhitelist.Factions.Authenticated = {}
	GAS.JobWhitelist.Factions.ShowOnEveryJoin = {}
	GAS.JobWhitelist.Factions.ShowForUsergroupsOnce = {}
	GAS.JobWhitelist.Factions.ShowForJobsOnce = {}
	GAS:hook("PlayerDisconnect", "jobwhitelist:CleanupDisconnect", function(ply)
		GAS.JobWhitelist.Factions.ShowForJobsOnce[ply] = nil
		GAS.JobWhitelist.Factions.ShowForUsergroupsOnce[ply] = nil
		GAS.JobWhitelist.Factions.ShowOnEveryJoin[ply] = nil
		GAS.JobWhitelist.Factions.Authenticated[ply] = nil
	end)

	function GAS.JobWhitelist.Factions:ShowMenu(ply)
		GAS.JobWhitelist.Factions.Authenticated[ply] = true
		GAS:netStart("factions:Init")
		net.Send(ply)
	end

	GAS:netInit("factions:Init")
	GAS:netReceive("factions:Init", function(ply)
		if (not GAS.JobWhitelist.Factions.Config.Enabled) then return end

		if (GAS.JobWhitelist.Factions.Config.ShowOnFirstJoin) then
			if (ply:GetPData("GAS:JobWhitelist:Factions:ShowOnFirstJoin", "0") == "1") then
				return
			end
		end

		if (GAS.JobWhitelist.Factions.Config.ShowOnEveryJoin) then
			if (GAS.JobWhitelist.Factions.ShowOnEveryJoin[ply] ~= true) then
				return
			else
				GAS.JobWhitelist.Factions.ShowOnEveryJoin[ply] = nil
			end
		end

		GAS.JobWhitelist.Factions:ShowMenu(ply)
	end)

	function GAS.JobWhitelist.Factions:ConfigRefresh()
		if (GAS.JobWhitelist.Factions.Config.Enabled) then
			if (GAS.JobWhitelist.Factions.Config.ChatCommand) then
				GAS:hook("PlayerSay", "factions:ChatCommand", function(ply, txt)
					if (txt:lower() == GAS.JobWhitelist.Factions.Config.ChatCommand) then
						GAS.JobWhitelist.Factions:ShowMenu(ply)
						return ""
					end
				end)
			else
				GAS:unhook("PlayerSay", "factions:ChatCommand")
			end

			if (GAS.JobWhitelist.Factions.Config.ConsoleCommand) then
				GAS_JobWhitelist_Factions_ConsoleCommand = GAS.JobWhitelist.Factions.Config.ConsoleCommand
				concommand.Add(GAS_JobWhitelist_Factions_ConsoleCommand, function(ply)
					GAS.JobWhitelist.Factions:ShowMenu(ply)
				end)
			elseif (GAS_JobWhitelist_Factions_ConsoleCommand ~= nil) then
				concommand.Remove(GAS_JobWhitelist_Factions_ConsoleCommand)
				GAS_JobWhitelist_Factions_ConsoleCommand = nil
			end

			if (GAS.JobWhitelist.Factions.Config.ShowOnEveryJoin) then
				GAS:hook("PlayerInitialSpawn", "jobwhitelist:factions:ShowOnEveryJoin", function(ply)
					GAS.JobWhitelist.Factions.ShowOnEveryJoin[ply] = true
				end)
			else
				GAS:unhook("PlayerInitialSpawn", "jobwhitelist:factions:ShowOnEveryJoin")
			end

			local ShowForJobs = not GAS:table_IsEmpty(GAS.JobWhitelist.Factions.Config.ShowForJobs)
			local ShowForUsergroups = not GAS:table_IsEmpty(GAS.JobWhitelist.Factions.Config.ShowForUsergroups)
			if (GAS.JobWhitelist.Factions.Config.ShowOnEverySpawn or ShowForJobs or ShowForUsergroups) then
				GAS:hook("PlayerSpawn", "jobwhitelist:factions:PlayerSpawn", function(ply)
					if (GAS.JobWhitelist.Factions.ShowOnEveryJoin[ply]) then return end

					local show = GAS.JobWhitelist.Factions.Config.ShowOnEverySpawn

					if (not show and ShowForJobs) then
						if (GAS.JobWhitelist.Factions.Config.ShowForJobs[OpenPermissions:GetTeamIdentifier(ply:Team())]) then
							if (GAS.JobWhitelist.Factions.Config.ShowForJobsOnce) then
								if (GAS.JobWhitelist.Factions.ShowForJobsOnce[ply] == nil or GAS.JobWhitelist.Factions.ShowForJobsOnce[ply][ply:Team()] == nil) then
									GAS.JobWhitelist.Factions.ShowForJobsOnce[ply] = GAS.JobWhitelist.Factions.ShowForJobsOnce[ply] or {}
									GAS.JobWhitelist.Factions.ShowForJobsOnce[ply][ply:Team()] = true
									show = true
								end
							else
								show = true
							end
						end
					end

					if (not show and ShowForUsergroups) then
						for usergroup in pairs(OpenPermissions:GetUserGroups(ply)) do
							if (GAS.JobWhitelist.Factions.Config.ShowForUsergroups[usergroup]) then
								if (GAS.JobWhitelist.Factions.Config.ShowForUsergroupsOnce) then
									if (GAS.JobWhitelist.Factions.ShowForUsergroupsOnce[ply] == nil or GAS.JobWhitelist.Factions.ShowForUsergroupsOnce[ply][usergroup] == nil) then
										GAS.JobWhitelist.Factions.ShowForUsergroupsOnce[ply] = GAS.JobWhitelist.Factions.ShowForUsergroupsOnce[ply] or {}
										GAS.JobWhitelist.Factions.ShowForUsergroupsOnce[ply][usergroup] = true
										show = true
										break
									end
								else
									show = true
									break
								end
							end
						end
					end

					if (show) then
						GAS.JobWhitelist.Factions:ShowMenu(ply)
					end
				end)
			else
				GAS:unhook("PlayerSpawn", "jobwhitelist:factions:PlayerSpawn")
			end
		else
			if (GAS_JobWhitelist_Factions_ConsoleCommand ~= nil) then
				concommand.Remove(GAS_JobWhitelist_Factions_ConsoleCommand)
				GAS_JobWhitelist_Factions_ConsoleCommand = nil
			end
			GAS:unhook("PlayerSay", "factions:ChatCommand")
			GAS:unhook("PlayerInitialSpawn", "jobwhitelist:factions:ShowOnEveryJoin")
			GAS:unhook("PlayerSpawn", "jobwhitelist:factions:PlayerSpawn")
		end

		if (GAS.JobWhitelist.Factions.ReloadPermissions) then
			GAS.JobWhitelist.Factions:ReloadPermissions()
		end
	end
	GAS.JobWhitelist.Factions:ConfigRefresh()

	GAS:netInit("factions:choose")
	GAS:netReceive("factions:choose", function(ply)
		local faction_index = net.ReadUInt(6)

		if (not GAS.JobWhitelist.Factions.Authenticated[ply]) then return end
		GAS.JobWhitelist.Factions.Authenticated[ply] = nil

		local faction = GAS.JobWhitelist.Factions.Config.Factions[faction_index]
		if (faction == nil) then return end

		-- SUNSET 22/12/2026 : meme droit que dans le menu (un message forge choisissait n'importe quelle faction)
		if (not OpenPermissions:IsOperator(ply) and not OpenPermissions:HasPermission(ply, "gmodadminsuite_jobwhitelist_factions/" .. faction.ID)) then return end

		ply:SetPData("GAS:JobWhitelist:Factions:ShowOnFirstJoin", "1")

		GAS.JobWhitelist.PlayerFactions[ply] = faction_index

		GAS.Database:Prepare("REPLACE INTO " .. GAS.Database:ServerTable("gas_jobwhitelist_factions") .. " (`account_id`, `faction`) VALUES(?,?)", {ply:AccountID(), faction.ID}, function()
			local changeTeam = OpenPermissions:GetTeamFromIdentifier(faction.SetTeam)
			if (changeTeam ~= nil) then
				ply:changeTeam(changeTeam)
				GAS.JobWhitelist:SendPlayerAccessibleJobs(ply)
			else
				GAS:print("[JobWhitelist Factions] Faction " .. faction.Name .. " has a missing/invalid job for SetTeam, please correct this", GAS_PRINT_COLOR_BAD, GAS_PRINT_TYPE_FAIL)
			end
		end)
	end)

	GAS:netInit("factions:new")
	GAS:netReceive("factions:new", function(ply)
		local Name = net.ReadString()
		local Description = net.ReadString()
		local Logo = net.ReadString()
		local ShowIfNotPermitted = net.ReadBool()
		local SetTeam = net.ReadUInt(8)

		local WhitelistTo = {}
		for i=1,net.ReadUInt(8) do
			WhitelistTo[#WhitelistTo + 1] = net.ReadUInt(8)
		end

		local BlacklistFrom = {}
		for i=1,net.ReadUInt(8) do
			BlacklistFrom[#BlacklistFrom + 1] = net.ReadUInt(8)
		end

		local is_editing_faction = net.ReadBool()
		local editing_faction
		if (is_editing_faction) then
			editing_faction = net.ReadUInt(16)
		end

		if (not OpenPermissions:IsOperator(ply)) then return end

		local faction_tbl = {
			Name = Name,
			Description = Description,
			Logo = Logo,
			ShowIfNotPermitted = ShowIfNotPermitted,
			WhitelistTo = {},
			BlacklistFrom = {},
			SetTeam = OpenPermissions:GetTeamIdentifier(SetTeam)
		}
		for _,t in ipairs(WhitelistTo) do
			if (not RPExtraTeams[t]) then continue end
			faction_tbl.WhitelistTo[OpenPermissions:GetTeamIdentifier(t)] = true
		end
		for _,t in ipairs(BlacklistFrom) do
			if (not RPExtraTeams[t]) then continue end
			local id = OpenPermissions:GetTeamIdentifier(t)
			faction_tbl.BlacklistFrom[id] = true
			faction_tbl.WhitelistTo[id] = nil
		end
		faction_tbl.WhitelistTo[faction_tbl.SetTeam] = true
		faction_tbl.BlacklistFrom[faction_tbl.SetTeam] = nil

		if (editing_faction) then
			for i, faction in pairs(GAS.JobWhitelist.Factions.Config.Factions) do
				if (faction.ID == editing_faction) then
					faction_tbl.ID = faction.ID
					GAS.JobWhitelist.Factions.Config.Factions[i] = faction_tbl
					break
				end
			end

			GAS:SaveConfig("jobwhitelist_factions", GAS.JobWhitelist.Factions.Config)
			GAS.JobWhitelist.Factions:ConfigRefresh()

			GAS:netStart("factions:new")
			net.Send(ply)
		else
			local local_max_id = 0
			for i, faction in pairs(GAS.JobWhitelist.Factions.Config.Factions) do
				if (faction.ID > local_max_id) then
					local_max_id = faction.ID
				end
			end
			GAS.Database:Query("SELECT MAX(`faction`) AS 'max_faction_id' FROM " .. GAS.Database:ServerTable("gas_jobwhitelist_factions"), function(rows)
				local new_faction_id
				if (not rows or #rows == 0 or rows[1].max_faction_id == nil) then
					new_faction_id = math.max(local_max_id + 1, 1)
				else
					local remote_max_id = tonumber(rows[1].max_faction_id)
					new_faction_id = math.max(remote_max_id + 1, local_max_id + 1)
				end
				faction_tbl.ID = new_faction_id
				table.insert(GAS.JobWhitelist.Factions.Config.Factions, faction_tbl)

				GAS:SaveConfig("jobwhitelist_factions", GAS.JobWhitelist.Factions.Config)
				GAS.JobWhitelist.Factions:ConfigRefresh()

				GAS:netStart("factions:new")
				net.Send(ply)
			end)
		end
	end)

	GAS:netInit("factions:delete")
	GAS:netReceive("factions:delete", function(ply)
		local faction_id = net.ReadUInt(16)
		if (not OpenPermissions:IsOperator(ply)) then return end

		for index, faction in pairs(GAS.JobWhitelist.Factions.Config.Factions) do
			if (faction.ID == faction_id) then
				GAS.JobWhitelist.Factions.Config.Factions[index] = nil
				GAS.Database:Query("DELETE FROM " .. GAS.Database:ServerTable("gas_jobwhitelist_factions") .. " WHERE `faction`=" .. faction_id)
				break
			end
		end

		GAS:SaveConfig("jobwhitelist_factions", GAS.JobWhitelist.Factions.Config)
		GAS.JobWhitelist.Factions:ConfigRefresh()
	end)

	GAS:netInit("factions:ChangeConfig:string")
	GAS:netInit("factions:ChangeConfig:bool")

	-- SUNSET 22/12/2026 : reserve aux operateurs, comme factions:new et factions:delete (avant : ouvert a tous)
	GAS:netReceive("factions:ChangeConfig:string", function(ply)
		if (not OpenPermissions:IsOperator(ply)) then return end
		GAS.JobWhitelist.Factions.Config[net.ReadString()] = net.ReadString()
		
		GAS:SaveConfig("jobwhitelist_factions", GAS.JobWhitelist.Factions.Config)
		GAS.JobWhitelist.Factions:ConfigRefresh()
	end)

	GAS:netReceive("factions:ChangeConfig:bool", function(ply)
		if (not OpenPermissions:IsOperator(ply)) then return end
		GAS.JobWhitelist.Factions.Config[net.ReadString()] = net.ReadBool()
		
		GAS:SaveConfig("jobwhitelist_factions", GAS.JobWhitelist.Factions.Config)
		GAS.JobWhitelist.Factions:ConfigRefresh()
	end)
else
	GAS.JobWhitelist.Factions.ImageCRCs = {}
	function GAS.JobWhitelist.Factions:ShowMenu()
		if (IsValid(GAS.JobWhitelist.Factions.Menu)) then
			GAS.JobWhitelist.Factions.Menu:Close()
		end

		surface.PlaySound(GAS.JobWhitelist.Factions.Config.OnPopupSound)

		GAS.JobWhitelist.Factions.Menu = vgui.Create("bVGUI.Frame")
		GAS.JobWhitelist.Factions.Menu:SetVisible(false)
		GAS.JobWhitelist.Factions.Menu:SetSize(225,200 + 24 + 16)
		GAS.JobWhitelist.Factions.Menu:ShowFullscreenButton(false)
		GAS.JobWhitelist.Factions.Menu:ShowCloseButton(false)
		GAS.JobWhitelist.Factions.Menu:SetTitle(L"choose_faction")
		GAS.JobWhitelist.Factions.Menu:Center()
		GAS.JobWhitelist.Factions.Menu:MakePopup()
		GAS.JobWhitelist.Factions.Menu:DockPadding(10,24 + 10,10,10)

		GAS.JobWhitelist.Factions.Menu.FactionContainer = vgui.Create("bVGUI.BlankPanel", GAS.JobWhitelist.Factions.Menu)
		GAS.JobWhitelist.Factions.Menu.FactionContainer:Dock(FILL)

		local faction_pnls = {}
		function GAS.JobWhitelist.Factions.Menu.FactionContainer:LayoutFactions()
			local w = 0
			for _,faction_pnl in ipairs(faction_pnls) do
				faction_pnl:AlignLeft(w)
				w = w + faction_pnl:GetWide() + 10
			end
			GAS.JobWhitelist.Factions.Menu:SetWide((w - 10) + 20)
		end

		GAS.JobWhitelist.Factions.Menu.Description = vgui.Create("DLabel", GAS.JobWhitelist.Factions.Menu)
		GAS.JobWhitelist.Factions.Menu.Description:SetContentAlignment(5)
		GAS.JobWhitelist.Factions.Menu.Description:SetTextColor(bVGUI.COLOR_WHITE)
		GAS.JobWhitelist.Factions.Menu.Description:SetFont(bVGUI.FONT(bVGUI.FONT_CIRCULAR, "REGULAR", 16))
		GAS.JobWhitelist.Factions.Menu.Description:Dock(BOTTOM)
		GAS.JobWhitelist.Factions.Menu.Description:SetAutoStretchVertical(true)
		GAS.JobWhitelist.Factions.Menu.Description:SetWrap(true)
		function GAS.JobWhitelist.Factions.Menu.Description:PerformLayout()
			GAS.JobWhitelist.Factions.Menu:SetTall(200 + 24 + self:GetTall())
			if (self:GetTall() == 16) then
				self:SetWrap(false)
				self:SetAutoStretchVertical(false)
			end
		end
		function GAS.JobWhitelist.Factions.Menu.Description:Update(txt)
			self:SetText(txt)
			self:SetWrap(true)
			self:SetAutoStretchVertical(true)
		end
		GAS.JobWhitelist.Factions.Menu.Description:Update(GAS.JobWhitelist.Factions.Config.HelpText)

		local is_operator = OpenPermissions:IsOperator(LocalPlayer())
		local created_faction = false
		for index, selection in ipairs(GAS.JobWhitelist.Factions.Config.Factions) do
			local permitted = is_operator or OpenPermissions:HasPermission(LocalPlayer(), "gmodadminsuite_jobwhitelist_factions/" .. selection.ID)
			if (not selection.ShowIfNotPermitted and not permitted) then continue end
			created_faction = true

			local faction = vgui.Create("GAS.JobWhitelist.Faction", GAS.JobWhitelist.Factions.Menu.FactionContainer)
			table.insert(faction_pnls, faction)
			faction:SetImage(selection.Logo)
			faction:SetName(selection.Name)

			if (permitted) then
				faction:SetDescription(selection.Description)
				function faction:DoClick()
					GAS:netStart("factions:choose")
						net.WriteUInt(index, 6)
					net.SendToServer()

					surface.PlaySound(GAS.JobWhitelist.Factions.Config.OnSelectionSound)

					GAS.JobWhitelist.Factions.Menu:Close()
				end
			else
				faction:SetDescription(L"faction_not_permitted" .. "\n" .. selection.Description)
				function faction:DoClick()
					surface.PlaySound(GAS.JobWhitelist.Factions.Config.PermissionDeniedSound)
				end
			end
		end

		local fs = file.Find("gas_jobwhitelist_faction_imgs/*.png", "DATA")
		for _,f in ipairs(fs) do
			if (GAS.JobWhitelist.Factions.ImageCRCs[f] == nil) then
				file.Delete("gas_jobwhitelist_faction_imgs/" .. f)
			end
		end

		if (created_faction) then
			GAS.JobWhitelist.Factions.Menu:SetVisible(true)
			GAS.JobWhitelist.Factions.Menu.FactionContainer:LayoutFactions()
		else
			GAS.JobWhitelist.Factions.Menu:Close()
			GAS:print("[JobWhitelist Factions] There are no factions available for you to choose", GAS_PRINT_COLOR_BAD, GAS_PRINT_TYPE_WARN)
		end
	end

	GAS:InitPostEntity(function()
		GAS:GetConfig("jobwhitelist_factions", function(config)
			GAS.JobWhitelist.Factions.Config = config
			if (config.Enabled and (config.ShowOnFirstJoin or config.ShowOnEveryJoin)) then
				GAS:netStart("factions:Init")
				net.SendToServer()
			end
		end)
	end)
	GAS:netReceive("factions:Init", function()
		GAS.JobWhitelist.Factions:ShowMenu()
	end)
end

GAS:print("[JobWhitelist] Factions initialized")]=])
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/sh_init.lua",[=[
if (SERVER) then
	AddCSLuaFile("sh_jobwhitelist.lua")
	AddCSLuaFile("sh_permissions.lua")
	AddCSLuaFile("sh_contextmenu.lua")
	AddCSLuaFile("cl_menu.lua")
	AddCSLuaFile("sh_factions.lua")
end

GAS:hook("gmodadminsuite:LoadModule:jobwhitelist", "LoadModule:jobwhitelist", function(module_info)
	if (SERVER) then
		include("autorun/server/gas_jobwhitelist_darkrp_load.lua")
	end
	
	GAS:GMInitialize(function()
		if (not DarkRP) then
			GAS:print("[JobWhitelist] DarkRP is not running, aborting", GAS_PRINT_COLOR_BAD, GAS_PRINT_TYPE_ERROR)
			return
		end

		include("gmodadminsuite/modules/jobwhitelist/sh_jobwhitelist.lua")

		if (SERVER) then
			GAS.XEON:PostLoad(function()
				XEON:Init("6017", "[GAS] Billy's Whitelist", "1.3", "gmodadminsuite/modules/jobwhitelist/sv_drm.lua", include("gmodadminsuite/modules/jobwhitelist/license.lua"))
			end)
		end
	end)
end)]=])
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/sh_jobwhitelist.lua",[=[
GAS.JobWhitelist = {}

include("gmodadminsuite/modules/jobwhitelist/sh_factions.lua")

GAS.JobWhitelist.LIST_TYPE_STEAMID      = 0
GAS.JobWhitelist.LIST_TYPE_USERGROUP    = 1
GAS.JobWhitelist.LIST_TYPE_LUA_FUNCTION = 2

if (CLIENT) then
	local function L(phrase, ...)
		if (#({...}) == 0) then
			return GAS:Phrase(phrase, "jobwhitelist")
		else
			return GAS:PhraseFormat(phrase, "jobwhitelist", ...)
		end
	end
	
	function GAS.JobWhitelist:GetListType(str)
		if (str == L"steamid") then
			return GAS.JobWhitelist.LIST_TYPE_STEAMID
		elseif (str == L"usergroup") then
			return GAS.JobWhitelist.LIST_TYPE_USERGROUP
		elseif (str == L"lua_function") then
			return GAS.JobWhitelist.LIST_TYPE_LUA_FUNCTION
		end
	end

	function GAS.JobWhitelist:GetJobData(job_index, callback)
		GAS:StartNetworkTransaction(
			"jobwhitelist:getjobdata",

			function()
				net.WriteUInt(job_index, 16)
			end,

			function()
				callback(net.ReadBool(), net.ReadBool(), net.ReadBool(), net.ReadBool(), net.ReadBool(), net.ReadBool(), net.ReadBool())
			end
		)
	end

	function GAS.JobWhitelist:GetListDataPage(is_blacklist, job_index, page, callback)
		local msg
		if (is_blacklist) then
			msg = "jobwhitelist:getblacklistpage"
		else
			msg = "jobwhitelist:getwhitelistpage"
		end
		GAS:StartNetworkTransaction(
			msg,

			function()
				net.WriteUInt(job_index, 16)
				net.WriteUInt(page, 8)
			end,

			function(data_received)
				if (data_received) then
					local page_count = net.ReadUInt(8)
					local page_data_num = net.ReadUInt(16)
					local page_data = net.ReadData(page_data_num)
					callback(true, GAS:DeserializeTable(util.Decompress(page_data)), page_count)
				else
					callback(false)
				end
			end
		)
	end

	local function SetupCustomChecks()
		for job_index,job in pairs(RPExtraTeams) do
			if (job.GAS_JobWhitelist_customCheck == nil) then
				job.GAS_JobWhitelist_customCheck = job.customCheck or false
			end
			job.customCheck = function(ply)
				return ((not GAS.JobWhitelist.Config or not GAS.JobWhitelist.AccessibleJobs) or (GAS.JobWhitelist.Config.ShowUnjoinableJobs == true or GAS.JobWhitelist.AccessibleJobs[job_index] == true)) and (job.GAS_JobWhitelist_customCheck == false or job.GAS_JobWhitelist_customCheck(ply))
			end
		end
	end

	GAS:netReceive("jobwhitelist:CanAccessAllJobs", function()
		GAS.JobWhitelist.AccessibleJobs = {}
		for job_index in ipairs(RPExtraTeams) do
			GAS.JobWhitelist.AccessibleJobs[job_index] = true
		end
	end)
	GAS:netReceive("jobwhitelist:GetPlayerAccessibleJobs", function(l)
		GAS.JobWhitelist.AccessibleJobs = {}
		local jobs = net.ReadUInt(16)
		for i=1,jobs do
			GAS.JobWhitelist.AccessibleJobs[net.ReadUInt(16)] = true
		end
	end)
	GAS:netReceive("jobwhitelist:GetPlayerAccessibleJob", function()
		GAS.JobWhitelist.AccessibleJobs = GAS.JobWhitelist.AccessibleJobs or {}
		GAS.JobWhitelist.AccessibleJobs[net.ReadUInt(16)] = net.ReadBool() or nil
	end)
	GAS:netReceive("jobwhitelist:RemovePlayerAccessibleJob", function()
		GAS.JobWhitelist.AccessibleJobs = GAS.JobWhitelist.AccessibleJobs or {}
		GAS.JobWhitelist.AccessibleJobs[net.ReadUInt(16)] = true
	end)

	GAS:netReceive("jobwhitelist:GetClientsideSettings", function(l)
		local data = net.ReadData(l)
		data = GAS:DeserializeTable(util.Decompress(data))
		GAS.JobWhitelist.Config = data
	end)
	GAS:netReceive("jobwhitelist:GetClientsideSetting:string", function(l)
		local key = net.ReadString()
		local val = net.ReadString()
		GAS.JobWhitelist.Config[key] = val
	end)
	GAS:netReceive("jobwhitelist:GetClientsideSetting:bool", function(l)
		local key = net.ReadString()
		local val = net.ReadBool()
		GAS.JobWhitelist.Config[key] = val

		if (key == "ShowUnjoinableJobs" and val == false) then
			GAS:netStart("jobwhitelist:GetPlayerAccessibleJobs")
			net.SendToServer()
		end
	end)

	GAS:InitPostEntity(function()
		GAS:netStart("jobwhitelist:GetClientsideSettings")
		net.SendToServer()

		GAS:netStart("jobwhitelist:GetPlayerAccessibleJobs")
		net.SendToServer()

		SetupCustomChecks()
	end)

	include("sh_permissions.lua")
	include("sh_contextmenu.lua")
	include("cl_menu.lua")
else
	GAS.JobWhitelist.DefaultConfig = {
		AutoSwitch_Disabled = {},
		DefaultWhitelisted = {},
		DefaultBlacklisted = {},
		SpawnAsJob = {},

		NotifyWhitelisted = true,
		NotifyWhitelisted_Msg = "You have been whitelisted to %job%!",

		NotifyUnwhitelisted = true,
		NotifyUnwhitelisted_Msg = "You have been unwhitelisted from %job%!",

		NotifyBlacklisted = true,
		NotifyBlacklisted_Msg = "You have been blacklisted from %job%!",

		NotifyUnblacklisted = true,
		NotifyUnblacklisted_Msg = "You have been unblacklisted from %job%!",

		NotWhitelistedMsg = "You are not whitelisted to this job!",
		BlacklistedMsg = "You are blacklisted from this job!",

		OperatorsSkipWhitelists = true,
		OperatorsSkipBlacklists = true,
		ShowUnjoinableJobs = false,
		AutoSwitch = false,
		ContextMenu = true,
		FunctionMenuKey = "Off",
		SwitchJobOnUnwhitelist = true,
		SwitchJobOnBlacklist = true,
	}
	GAS.JobWhitelist.Config = GAS:GetConfig("jobwhitelist", GAS.JobWhitelist.DefaultConfig)

	GAS.JobWhitelist.Config.SpawnAsJob = GAS.JobWhitelist.Config.SpawnAsJob or {} -- backwards compatibility

	GAS.JobWhitelist.ClientsideConfigKeys = {
		NotifyWhitelisted_Msg = true,
		NotifyUnwhitelisted_Msg = true,
		NotifyBlacklisted_Msg = true,
		NotifyUnblacklisted_Msg = true,
		ShowUnjoinableJobs = true,
		ContextMenu = true
	}
	
	GAS:hook("gmodadminsuite:jobwhitelist:DarkRPReady", "jobwhitelist:DarkRPReady", function()
		GAS.Teams:Ready(function()
			include("gmodadminsuite/modules/jobwhitelist/sv_jobwhitelist.lua")
		end)
		include("gmodadminsuite/modules/jobwhitelist/sh_permissions.lua")
		include("gmodadminsuite/modules/jobwhitelist/sh_contextmenu.lua")
	end)
	if (GAS_JobWhitelist_DarkRPReady) then hook.Run("gmodadminsuite:jobwhitelist:DarkRPReady") end

	function GAS.JobWhitelist:SendPlayerAccessibleJobs(ply)
		if (GAS.JobWhitelist.Config.ShowUnjoinableJobs == true) then return	end
		if (GAS.JobWhitelist.Config.OperatorsSkipBlacklists and GAS.JobWhitelist.Config.OperatorsSkipWhitelists and OpenPermissions:IsOperator(ply)) then
			GAS:netStart("jobwhitelist:CanAccessAllJobs")
			net.Send(ply)
		else
			local accessible, count = GAS.JobWhitelist:GetPlayerAccessibleJobs(ply)
			GAS:netStart("jobwhitelist:GetPlayerAccessibleJobs")
				net.WriteUInt(count, 16)
				for job_index in pairs(accessible) do
					net.WriteUInt(job_index, 16)
				end
			net.Send(ply)
		end
	end

	GAS:netInit("jobwhitelist:CanAccessAllJobs")
	GAS:netInit("jobwhitelist:RemovePlayerAccessibleJob")
	GAS:netInit("jobwhitelist:GetPlayerAccessibleJob")
	GAS:netInit("jobwhitelist:GetPlayerAccessibleJobs")
	-- SUNSET 22/12/2026 : une demande par seconde et par joueur (envoyee une fois, a l'arrivee)
	GAS:netReceive("jobwhitelist:GetPlayerAccessibleJobs", function(ply)
		if ((ply.GAS_JW_NextJobs or 0) > CurTime()) then return end
		ply.GAS_JW_NextJobs = CurTime() + 1
		GAS.JobWhitelist:SendPlayerAccessibleJobs(ply)
	end)

	GAS:netInit("jobwhitelist:GetClientsideSetting")
	GAS:netInit("jobwhitelist:GetClientsideSettings")
	function GAS.JobWhitelist:GetClientsideSettings()
		local clientside_settings = {}
		for key in pairs(GAS.JobWhitelist.ClientsideConfigKeys) do
			clientside_settings[key] = GAS.JobWhitelist.Config[key]
		end
		return clientside_settings
	end
	GAS:netReceive("jobwhitelist:GetClientsideSettings", function(ply)
		if ((ply.GAS_JW_NextSettings or 0) > CurTime()) then return end
		ply.GAS_JW_NextSettings = CurTime() + 1
		local data = util.Compress(GAS:SerializeTable(GAS.JobWhitelist:GetClientsideSettings()))
		GAS:netStart("jobwhitelist:GetClientsideSettings")
			net.WriteData(data, #data)
		net.Send(ply)
	end)
end]=])
A("addons/gms_bwhitelist/lua/","gmodadminsuite/modules/jobwhitelist/sh_permissions.lua",[=[
function GAS.JobWhitelist:CanAccessJob(ply, job_identifier)
	return OpenPermissions:HasPermission(ply, {
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/enable_disable",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/enable_disable",

		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/add_to/steamids",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/add_to/steamids",

		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/add_to/usergroups",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/add_to/usergroups",

		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/add_to/lua_functions",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/add_to/lua_functions",

		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/remove_from/steamids",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/remove_from/steamids",

		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/remove_from/usergroups",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/remove_from/usergroups",

		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/remove_from/lua_functions",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/remove_from/lua_functions"
	})
end
function GAS.JobWhitelist:CanModifyWhitelist(ply, job_identifier)
	return OpenPermissions:HasPermission(ply, {
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/add_to/steamids",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/add_to/usergroups",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/add_to/lua_functions",

		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/remove_from/steamids",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/remove_from/usergroups",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/whitelist/remove_from/lua_functions"
	})
end

function GAS.JobWhitelist:CanModifyBlacklist(ply, job_identifier)
	return OpenPermissions:HasPermission(ply, {
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/add_to/steamids",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/add_to/usergroups",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/add_to/lua_functions",

		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/remove_from/steamids",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/remove_from/usergroups",
		"gmodadminsuite_jobwhitelist/" .. job_identifier .. "/blacklist/remove_from/lua_functions"
	})
end

function GAS.JobWhitelist:ModificationPermissionCheck(ply, job_identifier, add_to, blacklist, data_type)
	local permission_id = "gmodadminsuite_jobwhitelist/" .. job_identifier .. "/"
	if (blacklist) then
		permission_id = permission_id .. "blacklist/"
	else
		permission_id = permission_id .. "whitelist/"
	end
	if (add_to) then
		permission_id = permission_id .. "add_to/"
	else
		permission_id = permission_id .. "remove_from/"
	end
	if (data_type == GAS.JobWhitelist.LIST_TYPE_STEAMID) then
		permission_id = permission_id .. "steamids"
	elseif (data_type == GAS.JobWhitelist.LIST_TYPE_USERGROUP) then
		permission_id = permission_id .. "usergroups"
	elseif (data_type == GAS.JobWhitelist.LIST_TYPE_LUA_FUNCTION) then
		permission_id = permission_id .. "lua_functions"
	end
	return OpenPermissions:HasPermission(ply, permission_id)
end]=])
A("addons/gms_cityworker/lua/","darkrp_modules/cityworker/sh_cityworker.lua",[=[
-- 76561197987428987
-- #NoSimplerr#

--TEAM_CITYWORKER = DarkRP.createJob( CITYWORKER.Config.Job.name, CITYWORKER.Config.Job )]=])
A("addons/gms_echat/lua/","echat/config/config.lua",[=[
echat.config = echat.config or {}
local cfg = echat.config

--------------------
--# Basic config #--
--------------------
cfg.multiline = true
cfg.emojies = true
cfg.max_message_len = 512 --maximum chars
cfg.chat_name = "Sunset EasyRP Chat" --name in the left corner

------------------------
--# In game defaults #--
------------------------
cfg.base_font_size = 17
cfg.chat_spacey = 1
cfg.message_time = 8 -- in seconds
-- SUNSET PERF 24/09/2026 : 512 -> 150 ; le chat ouvert reparcourt toutes les lignes a chaque frame
cfg.maximum_lines = 150 --maximum active lines in chat (for optimization)
cfg.maximum_autocomplete_hints = 80
cfg.pos_x = 0.01 --Relative X position of the left corner of the chat on the screen [0, 1]
cfg.pos_y = 0.45 --Relative Y position of the left corner of the chat on the screen [0, 1]
cfg.size_width = 0.36 --Relative size (width) from the screen. [0, 1]
cfg.size_height = 0.33 --Relative size (height) from the screen. [0, 1]
cfg.clear_chat = false --Clear chat textentry after closing it
cfg.ambilight = true --Enable ambilight effect
cfg.ambilight_clr1 = Color(0,225,255,100)
cfg.ambilight_clr2 = Color(0,255,157,100)


-------------------------
--# Message modifiers #--
-------------------------
--formats:
-- {hour}:{minute}:{second} --24 time format
-- {hour12}:{minute}:{second} {am_pm} --12 hours format
-- {time}, 24 hours time format
-- {time12}, 12 hours time format
-- {message} Full message. fe - [superadmin] onexev: hello world!
cfg.time_format = "{hour}:{minute}"

-- <time> -- formatted time (see above)
-- <adafont_mono> - adaptive monospaced font | <adafont> - adaptive font
--custom parsers like <clr> you can found in core/parsers.lua
cfg.message_format = "<clr:gray><adafont_mono><time><adafont> {message}"


--["Rank / SteamID64"] = "format"
-- formats: {rank}, {nick}, {job_color} {steamid}, {steamid64}
-- You can use emoji here!
-- custom parsers like <clr> you can found in core/parsers.lua
-- <clr:> uses colors from pallete
-- <theme:main.text> uses colors from themes.lua
cfg.rank_formats = {
    ["superadmin"] = "<clr:white>:fire: <rainbow>[Fondateur] {job_color}{nick}",
    ["gerant"] = "<rgb:157,157,157>:gear: [Gerant]{job_color} {nick}",
    ["responsablestaff"] = "<rgb:157,157,157>:eye: [Responsable Staff]{job_color} {nick}",

    ["adminsnr"] = "<rgb:255,79,35>:large_orange_diamond: [Administrateur Senior]{job_color} {nick}",
    ["admin"] = "<rgb:255,79,35>:large_orange_diamond: [Administrateur]{job_color} {nick}",
    ["adminjnr"] = "<rgb:255,79,35>:large_orange_diamond: [Administrateur Junior]{job_color} {nick}",

    ["chefmodo"] = "<rgb:49,255,35>:large_blue_diamond: [Chef Moderateur]{job_color} {nick}",
    ["supermodo"] = "<rgb:49,255,35>:large_blue_diamond: [Super Moderateur]{job_color} {nick}",
    ["modosnr"] = "<rgb:49,255,35>:large_blue_diamond: [Moderateur Senior]{job_color} {nick}",
    ["modo"] = "<rgb:49,255,35>:large_blue_diamond: [Moderateur Confirmé]{job_color} {nick}",
    ["modojnr"] = "<rgb:49,255,35>:large_blue_diamond: [Moderateur Junior]{job_color} {nick}",
    ["modostg"] = "<rgb:49,255,35>:large_blue_diamond: [Moderateur Stagiaire]{job_color} {nick}",

    ["viplegendary"] = "<rgb:213,28,0>:diamonds: [VIP Legendary]{job_color} {nick}",
    ["vipdiamond"] = "<rgb:35,172,255>:gem: [VIP Diamond]{job_color} {nick}",
    ["vipor"] = "<rgb:255,225,35>:large_orange_diamond: [VIP Or]{job_color} {nick}",
    
    --steamid64 example (it is a higher priority than rank format)
    -- ["76561198123505655"] = "<rgb:255,40,0>[echat dev] {job_color}{nick}",

    --format, if no required format is found, i.e. default format (user for example) --DONT CHANGE NAME __default__
    ["__default__"] = "{job_color}{nick}", 
}


-----------------------
--# Custom commands #--
-----------------------
-- me_command, pm_command, ooc_command, advert_command - only works in DarkRP

--formats: {nick} {text}
cfg.me_command = {
    ["enabled"] = true,
    ["format"] = "<clr:pink>[Action] {nick}: {text}",
}

--formats: {from} {to} {from_nick} {to_nick}
--{from_nick} {to_nick} are needed to avoid formatting by usergroup (if you want it)
cfg.pm_command = {
    ["enabled"] = true,
    ["sender"] = { --outcoming message
        ["format"] = "<clr:green>[SMS] <clr:orange>{from}<clr:green> -> <clr:orange>{to}<clr:white>: "
    },
    ["reciever"] = { --incoming message
        ["format"] = "<clr:green>[SMS] <clr:orange>{from}<clr:green> -> <clr:orange>{to}<clr:white>: "
    }
}

--formats: {jobclr} {ply} {ply_nick} {steamid} {steamid64}
cfg.ooc_command = {
    ["enabled"] = true,
    ["format"] = "{jobclr}[HORS RP] {ply}<clr:white>: ",
}

--formats {jobclr} {ply} {ply_nick} {steamid} {steamid64}
cfg.advert_command = {
    ["enabled"] = true,
    ["format"] = "<clr:orange>[Publicité] {ply}: <clr:orange>"
}

--You can specify any of your commands here and they will be a autocomplete hint in the game.
cfg.custom_commands = {
    -- ["!best_ban"] = { --will be !best_ban <player_name> <reason> <time>
    --     ["args"] = { --It's just a list of supposed arguments
    --         "<player_name>", --any string here
    --         "<reason>",
    --         "<time>",
    --     },
    --     ["description"] = "Your best ban command",
    -- },
    
    -- ["!best_ban"] = {}, --can be empty (no arguments and description)
}

-------------------
--# Game events #--
-------------------
cfg.game_events = {
    --formats: {username} {steamid}
    ["player_connect"] = {
        ["enable"] = false,
        ["format"] = "<clr:green>[+] <clr:white>Player <clr:gold>{username} ({steamid}) <clr:white>has joined the server"--"<clr:green>[+] <clr:white>{player} "
    },

    --formats: {username} {steamid} {reason}
    ["player_disconnect"] = {
        ["enable"] = false,
        ["format"] = "<clr:red>[-] <clr:white>Le Joueur <clr:gold>{username} ({steamid}) <clr:white>a déconnecté <clr:gold>[{reason}]"--"<clr:green>[+] <clr:white>{player} "
    },

    --formats: {text}
    ["server_say"] = {
        ["enable"] = true,
        ["format"] = "<clr:gray>[Console]: <clr:white>{text}",
    },
}


------------------------------
--# Modifiers accesibility #--
------------------------------
--If not defined there then parser will be available for everyone
--If the table is empty, no one has access
cfg.rank_parsers = {
    ["rainbow"] = {
        ["superadmin"] = true,
        ["responsablestaff"] = true,
        ["adminsnr"] = true,
        ["admin"] = true,
        ["adminjnr"] = true,
        ["chefmodo"] = true,
        ["supermodo"] = true,
        ["modosnr"] = true,
        ["modo"] = true,
        ["modojnr"] = true,
        ["modostg"] = true,
        --["moderator"] = true, --for example
    },
    ["shake"] = {
        ["superadmin"] = true,
        ["responsablestaff"] = true,
        ["adminsnr"] = true,
        ["admin"] = true,
        ["adminjnr"] = true,
        ["chefmodo"] = true,
        ["supermodo"] = true,
        ["modosnr"] = true,
        ["modo"] = true,
        ["modojnr"] = true,
        ["modostg"] = true,
    },
    ["separator"] = {
        ["superadmin"] = true,
        ["responsablestaff"] = true,
    },
    ["rgb"] = {
        ["superadmin"] = true,
        ["responsablestaff"] = true,
        ["adminsnr"] = true,
        ["admin"] = true,
        ["adminjnr"] = true,
        ["chefmodo"] = true,
        ["supermodo"] = true,
        ["modosnr"] = true,
        ["modo"] = true,
        ["modojnr"] = true,
        ["modostg"] = true,
    },
    ["clr"] = {
        ["superadmin"] = true,
        ["responsablestaff"] = true,
        ["adminsnr"] = true,
        ["admin"] = true,
        ["adminjnr"] = true,
        ["chefmodo"] = true,
        ["supermodo"] = true,
        ["modosnr"] = true,
        ["modo"] = true,
        ["modojnr"] = true,
        ["modostg"] = true,
    },
    ["font"] = {
        ["superadmin"] = true,
        ["responsablestaff"] = true,
    },
    ["adafont"] = { --adaptive font
        ["superadmin"] = true,
        ["responsablestaff"] = true,
    },
    ["adafont_mono"] = { --adaptive font monospaced
        ["superadmin"] = true,
        ["responsablestaff"] = true,
    },
    ["bg_col"] = {
        ["superadmin"] = true,
        ["responsablestaff"] = true,
    },
    ["theme"] = { --theme colors
        ["superadmin"] = true,
        ["responsablestaff"] = true,
    },
    ["time"] = { --Useful if you want to specify the current time on the computer when sending a message from the server
        ["superadmin"] = true,
        ["responsablestaff"] = true,
    },
    ["img"] = {
        ["superadmin"] = true,
        ["responsablestaff"] = true,
    },
    -- ["separator"] = {}, --no one can use it
}

-- chatlisteners access control 
-- Display information about chat listeners only to the necessary people
cfg.chatlisteners_access_control = {
    ["enabled"] = false, --enable access control? false - everyone can see

    --Config
    ["jobs"] = {
        ["__inversed__"] = false, --If true, the jobs listed here do not see chatlisteners, otherwise - only these jobs can see chatlisteners
        ["YourSuperCoolJob"] = true,
    },

    ["usergroups"] = { --has more priority
        ["__inversed__"] = false, --If true, the usergroups listed here do not see chatlisteners
        ["superadmin"] = true,
    },
}


----------------------
--# Autocompleters #--
----------------------
--you can enable/disable some autocompleters here
--to disable, simple change true -> false
-- NOTE: Restart needed
cfg.autocompleters = {
    ["PlayerHelper"] = true, --PlayerHelper - id from complete_helpers.lua
    ["EmojiHelper"] = true,
    ["ParserHelper"] = true,
    ["DarkRP_Commands"] = true, --If you have a different gamemode, disables automatically, no need to disable that here.
    ["SAM_Commands"] = true,
    ["sAdmin_Commands"] = true,
}

---------------
--# Pallete #--
---------------
--pallete for <clr> modifier
cfg.pallete = {
    red = Color(255, 0, 0),
    green = Color(0, 255, 0),
    blue = Color(0, 0, 255),
    yellow = Color(255, 255, 0),
    orange = Color(255, 165, 0),
    purple = Color(128, 0, 128),
    pink = Color(255, 192, 203),
    cyan = Color(0, 255, 255),
    white = Color(255, 255, 255),
    black = Color(0, 0, 0),
	gold = Color(255, 215, 0),
	silver = Color(192, 192, 192),
	gray = Color(128, 128, 128),
}




--DONT TOUCH IT! Lua refresh compat
if isfunction(echat.Restart) then echat:Restart() end]=])
A("addons/gms_echat/lua/","echat/config/ingame_config.lua",[=[
local cfg = echat.config

--Init settings on client
local settings = esclib:InitSettings("echat", "client")

--Players can change this settings through menu!
--tab creating
local tab = settings:AddTab("general") --uid
tab:SetNameTranslateKey("s_tab_general") --key in language file
tab:SetPosition(1) --postion

tab:AddVar("chat_spacey", "numslider")
:SetNameTranslateKey("s_chat_spacey_name")
:SetDescTranslateKey("s_chat_spacey_desc")
:SetValue(cfg.chat_spacey)
:SetMin(0)
:SetMax(20)
:SetDecimals(0)
:SetStep(1)

tab:AddVar("msg_time", "numslider")
:SetNameTranslateKey("s_msg_time_name")
:SetDescTranslateKey("s_msg_time_desc")
:SetValue(cfg.message_time)
:SetMin(1)
:SetMax(30)
:SetDecimals(0)
:SetStep(1)

tab:AddVar("max_lines", "float")
:SetNameTranslateKey("s_max_lines_name")
:SetDescTranslateKey("s_max_lines_desc")
:SetValue(cfg.maximum_lines)
:SetMin(10)
:SetMax(2048)

tab:AddVar("autocomplete_count", "float")
:SetNameTranslateKey("s_autocomplete_count_name")
:SetDescTranslateKey("s_autocomplete_count_desc")
:SetValue(cfg.maximum_autocomplete_hints)
:SetMin(1)
:SetMax(512)

tab:AddVar("base_font_size", "numslider")
:SetNameTranslateKey("s_base_font_size_name")
:SetDescTranslateKey("s_base_font_size_desc")
:SetValue(cfg.base_font_size)
:SetMin(12)
:SetMax(48)
:SetDecimals(0)

tab:AddVar("clean_chat", "bool")
:SetNameTranslateKey("s_clean_chat_name")
:SetDescTranslateKey("s_clean_chat_desc")
:SetValue(cfg.clear_chat)

tab:AddVar("ambilight", "bool")
:SetNameTranslateKey("s_ambilight_name")
:SetValue(cfg.ambilight)

--new tab
local tab = settings:AddTab("location") --uid
tab:SetNameTranslateKey("s_tab_location") --key in language file
tab:SetPosition(2) --postion

tab:AddVar("pos_x", "numslider")
:SetNameTranslateKey("s_posx_name")
:SetDescTranslateKey("s_xywh_mod_name")
:SetValue(cfg.pos_x)
:SetMin(0)
:SetMax(1)
:SetDecimals(2)

tab:AddVar("pos_y", "numslider")
:SetNameTranslateKey("s_posy_name")
:SetDescTranslateKey("s_xywh_mod_name")
:SetValue(cfg.pos_y)
:SetMin(0)
:SetMax(1)
:SetDecimals(2)

tab:AddVar("size_w", "numslider")
:SetNameTranslateKey("s_sizew_name")
:SetDescTranslateKey("s_xywh_mod_name")
:SetValue(cfg.size_width)
:SetMin(0)
:SetMax(1)
:SetDecimals(2)

tab:AddVar("size_h", "numslider")
:SetNameTranslateKey("s_sizeh_name")
:SetDescTranslateKey("s_xywh_mod_name")
:SetValue(cfg.size_height)
:SetMin(0)
:SetMax(1)
:SetDecimals(2)

settings:End()


local settings = esclib:InitSettings("echat", "server")

local tab = settings:AddTab("general") --uid
tab:SetNameTranslateKey("s_tab_general") --key in language file
tab:SetPosition(1) --postion

tab:AddVar("ambilight_clr1", "clr")
:SetNameTranslateKey("s_ambilight_clr1_name")
:SetValue(cfg.ambilight_clr1)
:SetShared(true)

tab:AddVar("ambilight_clr2", "clr")
:SetNameTranslateKey("s_ambilight_clr2_name")
:SetValue(cfg.ambilight_clr2)
:SetShared(true)

tab:AddVar("chat_name", "str")
:SetNameTranslateKey("s_chat_name_name")
:SetValue(cfg.chat_name)
:SetMinimumCharCount(1)
:SetMaximumCharCount(128)
:SetPosition(1)
:SetShared(true) --make it accessible on client


settings:End()
]=])
A("addons/gms_echat/lua/","echat/config/languages.lua",[=[
local langs = {
	---------------
	--# ENGLISH #--
	---------------
	["en"] = {
		__name__ = "English", --name in game
		__code__ = "US", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		chat_mode_normal = "Say",
		chat_mode_team = "Team",

		type_something = "Type something...",
		send = "Send",
		settings = "Settings",
		emoji = "Emoji",
		copied_to_clipboard = "Text copied to clipboard!",
		sizing_mode = "Editing size",
		goto_end = "Go to end",
		copy = "Copy",

		--parser related
		rgb_hint = "RGB color 3 or 4 number(alpha)",
		rainbow_hint = "Rainbow effect",
		separator_hint = "Separation line. No arguments",
		clr_hint = "Color from pallete",
		shaking_hint = "Start / Stop shaking effect. Param: [0(none),1] - Shake intensivity",
		font_hint = "Use specific font",

		--settings related
		s_tab_general = "General",
		s_tab_location = "Location",
		s_tab_parser_examples = "Parser examples",
		s_chat_spacey_name = "Message gap",
		s_chat_spacey_desc = "Distance between chat messages",
		s_font_size_name = "Font size", --font size
		s_msg_time_name = "Message time",
		s_msg_time_desc = "Message time on screen in seconds",
		s_max_lines_name = "Maximum lines",
		s_max_lines_desc = "Maximum lines visible in chat",
		s_posx_name = "Position X",
		s_posy_name = "Position Y",
		s_sizew_name = "Width",
		s_sizeh_name = "Height",
		s_xywh_mod_name = "This setting is automatically saved when you change the chat window",
		s_autocomplete_count_name = "Autocomplete hints",
		s_autocomplete_count_desc = "Autocomplete hints count when you typing something",
		s_base_font_size_name = "Font size",
		s_base_font_size_desc = "Base font size (screen dependent)",
		s_clean_chat_name = "Clean input on close",
		s_clean_chat_desc = "Clean the input when closing chat",
		s_ambilight_name = "Ambilight",
		s_ambilight_clr1_name = "Ambilight color 1",
		s_ambilight_clr2_name = "Ambilight color 2",
		s_chat_name_name = "Chat name",
	},

	---------------
	--# RUSSIAN #--
	---------------
	["ru"] = {
		__name__ = "Русский", --name in game
		__code__ = "RU", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		chat_mode_normal = "Сказать",
		chat_mode_team = "Группа",

		type_something = "Напишите что-то...",
		send = "Отправить",
		settings = "Настройки",
		emoji = "Эмодзи",
		copied_to_clipboard = "Текст скопирован в буфер обмена!",
		sizing_mode = "Редактирование размера ",
		goto_end = "К концу",
		copy = "Скопировать",

		--parser related
		rgb_hint = "RGB цвет 3 или 4 числа(альфа канал)",
		rainbow_hint = "Эффект радуги. Прерывается любым новым цветом",
		separator_hint = "Линия разделения. Без аргументов",
		clr_hint = "Цвет из палитры",
		shaking_hint = "Начать / остановить эффект тряски. Параметр: [0(none),1] - сила",
		font_hint = "Использовать специфический шрифт",

		--settings related
		s_tab_general = "Основа",
		s_tab_location = "Положение",
		s_tab_parser_examples = "Примеры парсера",
		s_chat_spacey_name = "Расстояние между сообщениями",
		s_chat_spacey_desc = "Дистанция между сообщениями в чате",
		s_font_size_name = "Размер шрифта", --font size
		s_msg_time_name = "Время сообщения",
		s_msg_time_desc = "Время сообщения на экране в секундах",
		s_max_lines_name = "Максимум линий",
		s_max_lines_desc = "Максимум линий, которые видны в чате",
		s_posx_name = "Позиция X",
		s_posy_name = "Позиция Y",
		s_sizew_name = "Ширина",
		s_sizeh_name = "Высота",
		s_xywh_mod_name = "Эта настройка автоматически сохраняется когда вы изменяете окно чата",
		s_autocomplete_count_name = "Количество подсказок",
		s_autocomplete_count_desc = "Количество подсказок при наборе текста в окне чата",
		s_base_font_size_name = "Размер шрифта",
		s_base_font_size_desc = "Базовый размер шрифта (зависит от экрана)",
		s_clean_chat_name = "Очистить ввод",
		s_clean_chat_desc = "Очистить ввод при закрытии",
		s_ambilight_name = "Подсветка",
		s_ambilight_clr1_name = "Цвет подсветки 1",
		s_ambilight_clr2_name = "Цвет подсветки 2",
		s_chat_name_name = "Имя чата",
	},

	---------------
	--# SPANISH #--
	---------------
	--by https://www.gmodstore.com/users/Goran
	["es"] = {
		__name__ = "Español",--name in game
		__code__ = "ES", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		chat_mode_normal = "Decir",
		chat_mode_team = "Equipo",

		type_something = "Escribe algo...",
		send = "Enviar",
		settings = "Ajustes",
		emoji = "Emoji",
		copied_to_clipboard = "¡Texto copiado al portapapeles!",
		sizing_mode = "Editar tamaño",
		goto_end = "Ir al final",
		copy = "Copiar",

		--parser related
		rgb_hint = "Color RGB. Admite 3 o 4 números (4 = alpha)",
		rainbow_hint = "Efecto arcoíris",
		separator_hint = "Línea de separación. Sin argumentos",
		clr_hint = "Paleta de colores",
		shaking_hint = "Iniciar / Detener efecto de temblor. Parám.: [0(nada),1] - Intensidad del temblor",
		font_hint = "Usar una fuente específica",

		--settings related
		s_tab_general = "General",
		s_tab_location = "Ubicación",
		s_tab_parser_examples = "Ejemplos de analizador",
		s_chat_spacey_name = "Espacio de los mensajes",
		s_chat_spacey_desc = "Distancia entre los mensajes de chat",
		s_font_size_name = "Tamaño de la fuente", --font size
		s_msg_time_name = "Duración del mensaje",
		s_msg_time_desc = "Tiempo del mensaje en pantalla en segundos",
		s_max_lines_name = "Líneas máximas",
		s_max_lines_desc = "Líneas máximas visibles",
		s_posx_name = "Posición en eje X",
		s_posy_name = "Posición en eje Y",
		s_sizew_name = "Largo",
		s_sizeh_name = "Alto",
		s_xywh_mod_name = "Este ajuste se guarda automáticamente cuando modificas la ventana de chat",
		s_autocomplete_count_name = "Pistas de autocompletado",
		s_autocomplete_count_desc = "Autocompleta los comandos mientras se escribe",
		s_base_font_size_name = "Tamaño de la fuente",
		s_base_font_size_desc = "Tamaño de la fuente base (depende de la resolución)",
		s_clean_chat_name = "Limpiar la entrada",
		s_clean_chat_desc = "Limpiar la entrada al cerrar",
		s_ambilight_name = "Subrayado",
		s_ambilight_clr1_name = "Color de subrayado 1",
		s_ambilight_clr2_name = "Color de subrayado 2",
		s_chat_name_name = "Nombre del chat",
	},


	--------------
	--# FRENCH #--
	--------------
	-- by https://www.gmodstore.com/users/76561198273468522
	["fr"] = {
		__name__ = "French",--name in game
		__code__ = "FR", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		chat_mode_normal = "Parler",
		chat_mode_team = "Equipe",

		type_something = "Ecrire quelque chose...",
		send = "Envoyer",
		settings = "Paramètres",
		emoji = "Emoji",
		copied_to_clipboard = "Texte copié dans le presse-papier !",
		sizing_mode = "Taille d'édition",
		goto_end = "Aller jusqu'au bout",
		copy = "Copier",

		--parser related
		rgb_hint = "Couleur RBG 3 ou 4 chiffres (alpha)",
		rainbow_hint = "Effet arc-en-ciel",
		separator_hint = "Ligne de séparation",
		clr_hint = "Couleur depuis la palette",
		shaking_hint = "Commencer / arrêter l'effet de secousse. Param: [0(none),1] - Intensité de la secousse",
		font_hint = "Utiliser une police spécifique",

		--settings related
		s_tab_general = "Général",
		s_tab_location = "Emplacement",
		s_tab_parser_examples = "Exemple d'analyse",
		s_chat_spacey_name = "Ecart de message",
		s_chat_spacey_desc = "Distance entre les messages dans le chat",
		s_font_size_name = "Taille de la police", --font size
		s_msg_time_name = "Durée du messages",
		s_msg_time_desc = "Durée du message à l'écran en secondes",
		s_max_lines_name = "Lignes maximum",
		s_max_lines_desc = "Maximum de lignes visibles dans le chat",
		s_posx_name = "Position X",
		s_posy_name = "Position Y",
		s_sizew_name = "Largeur",
		s_sizeh_name = "Hauteur",
		s_xywh_mod_name = "Ce paramètre est automatiquement enregistré lorsque vous modifiez la fenêtre de discussion",
		s_autocomplete_count_name = "Compteur du correcteur semi-automatique ",
		s_autocomplete_count_desc = "Compteur du correcteur semi-automatique pendant que vous tapez quelque chose",
		s_base_font_size_name = "Taille de la police",
		s_base_font_size_desc = "Taille de police de base (en fonction de l'écran)",
		s_clean_chat_name = "Nettoyez l'entrée lors",
		s_clean_chat_desc = "Nettoyez l'entrée lors de la fermeture",
		s_ambilight_name = "Sous-lumière",
		s_ambilight_clr1_name = "Couleur de sous-lumière 1",
		s_ambilight_clr2_name = "Couleur de sous-lumière 2",
		s_chat_name_name = "Nom du chat",
	},

	---------------
	--# DEUTSCH #--
	---------------
	--by https://www.gmodstore.com/users/76561198801156110
	["de"] = {
		__name__ = "Deutsch",--Name im Spiel
		__code__ = "DE", --Sprachcode: https://de.wikipedia.org/wiki/ISO_3166-1_alpha-2

		chat_mode_normal = "Sprechen",
		chat_mode_team = "Team",

		type_something = "Etwas schreiben...",
		send = "Senden",
		settings = "Einstellungen",
		emoji = "Emoji",
		copied_to_clipboard = "Text in die Zwischenablage kopiert!",
		sizing_mode = "Bearbeitungsgröße",
		goto_end = "Zum Ende gehen",
		copy = "Kopieren",

		--Parser-bezogen
		rgb_hint = "RGB-Farbe mit 3 oder 4 Ziffern (Alpha)",
		rainbow_hint = "Regenbogeneffekt",
		separator_hint = "Trennlinie",
		clr_hint = "Farbe aus der Palette",
		shaking_hint = "Starten/Stoppen des Schüttel-Effekts. Parameter: [0(keiner), 1] - Intensität des Schüttelns",
		font_hint = "Bestimmte Schriftart verwenden",

		--Einstellungsbezogen
		s_tab_general = "Allgemein",
		s_tab_location = "Ort",
		s_tab_parser_examples = "Parser-Beispiele",
		s_chat_spacey_name = "Nachrichtenabstand",
		s_chat_spacey_desc = "Abstand zwischen den Nachrichten im Chat",
		s_font_size_name = "Schriftgröße",
		s_msg_time_name = "Nachrichtendauer",
		s_msg_time_desc = "Dauer der Nachricht auf dem Bildschirm in Sekunden",
		s_max_lines_name = "Maximale Zeilen",
		s_max_lines_desc = "Maximale sichtbare Zeilen im Chat",
		s_posx_name = "Position X",
		s_posy_name = "Position Y",
		s_sizew_name = "Breite",
		s_sizeh_name = "Höhe",
		s_xywh_mod_name = "Diese Einstellung wird automatisch gespeichert, wenn Sie das Chat-Fenster ändern",
		s_autocomplete_count_name = "Semi-automatischer Autokorrektur-Zähler",
		s_autocomplete_count_desc = "Zähler für die semi-automatische Autokorrektur während des Schreibens",
		s_base_font_size_name = "Basis-Schriftgröße",
		s_base_font_size_desc = "Grundlegende Schriftgröße (abhängig vom Bildschirm)",
		s_clean_chat_name = "Reinigen Sie den Eingang",
		s_clean_chat_desc = "Reinigen Sie den Eingang beim Schließen",
		s_ambilight_name = "Unterstreichung",
		s_ambilight_clr1_name = "Basis-Schriftgröße",
		s_ambilight_clr2_name = "Basis-Schriftgröße",
		s_chat_name_name = "Basis-Schriftgröße",
	},

	--------------
	--# POLISH #--
	--------------
	-- by https://www.gmodstore.com/users/76561198260331846
	["pl"] = {
		__name__ = "Polish",
		__code__ = "PL",

		chat_mode_normal = "Globalny",
		chat_mode_team = "Drużyna",

		type_something = "Napisz coś...",
		send = "Wyślij",
		settings = "Ustawienia",
		emoji = "Emotki",
		copied_to_clipboard = "Tekst skopiowany do schowka!",
		sizing_mode = "Edycja rozmiarów",
		goto_end = "Idź do końca",
		copy = "Skopiuj",

		--parser related
		rgb_hint = "Kolor RGB 3 lub 4 wartości(alpha)",
		rainbow_hint = "Efekt tęczy",
		separator_hint = "Separator. Brak argumentów!",
		clr_hint = "Kolor z palety",
		shaking_hint = "Rozpocznij / Zatrzymaj efekt wstrząsów. Parametry: [0(none),1] - Intensywność wstrząsów",
		font_hint = "Użyj konkretnej czcionki",

		--settings related
		s_tab_general = "Ogólne",
		s_tab_location = "Lokalizacja",
		s_tab_parser_examples = "Przykłady parsera",
		s_chat_spacey_name = "Odstęp wiadomości",
		s_chat_spacey_desc = "Dystans między wiadomościami czatu",
		s_font_size_name = "Rozmiar czcionki", --font size
		s_msg_time_name = "Czas wiadomości",
		s_msg_time_desc = "Czas wiadomości na ekranie w sekundach",
		s_max_lines_name = "Maksymalna liczba linii",
		s_max_lines_desc = "Maksymalna ilość linii na czacie",
		s_posx_name = "Pozycja X",
		s_posy_name = "Pozycja Y",
		s_sizew_name = "Szerokość",
		s_sizeh_name = "Wysokość",
		s_xywh_mod_name = "To ustawienie jest automatycznie zapisywane po zmianie okna czatu",
		s_autocomplete_count_name = "Podpowiedzi autouzupełnienia",
		s_autocomplete_count_desc = "Liczba podpowiedzi autouzupełnienia, gdy coś piszesz",
		s_base_font_size_name = "Rozmiar czcionki",
		s_base_font_size_desc = "Podstawowy rozmiar czcionki (zależne od ekranu)",
		s_clean_chat_name = "Oczyść dane wejściowe",
		s_clean_chat_desc = "Oczyść dane wejściowe podczas zamykania",
		s_ambilight_name = "Podświetlenie",
		s_ambilight_clr1_name = "Podstawowy rozmiar czcionki",
		s_ambilight_clr2_name = "Podstawowy rozmiar czcionki",
		s_chat_name_name = "Podstawowy rozmiar czcionki",
	},

	--------------
	--# Turkish #--
	--------------
	-- by https://www.gmodstore.com/users/maellwoe
	["tr"] = {
        __name__ = "Turkish",
        __code__ = "TR",

        chat_mode_normal = "Konuş",
        chat_mode_team = "Takım",

        type_something = "Bir şeyler yaz...",
        send = "Gönder",
        settings = "Ayarlar",
        emoji = "Emoji",
        copied_to_clipboard = "Pano'ya kopyalandı.",
        sizing_mode = "Boyut ayarlanıyor",
        goto_end = "En sona git",
        copy = "Kopyala",

        --parser related
        rgb_hint = "3 veya 4 rakamlı RGB Renk(alpha)",
        rainbow_hint = "Gökkuşağı efekti",
        separator_hint = "Ayrım çizgisi. Konu yok.",
        clr_hint = "Palet'ten renk",
        shaking_hint = "Sallanma efektini Başlat / Durdur Param: [0(yok),1] - Sallanma Yoğunluğu",
        font_hint = "Spesifik font kullan",

        --settings related
        s_tab_general = "Genel",
        s_tab_location = "Konum",
        s_tab_parser_examples = "Ayrıştırıcı örnekleri",
        s_chat_spacey_name = "Mesaj boşluğu",
        s_chat_spacey_desc = "Sohbet mesajları arasındaki mesafe",
        s_font_size_name = "Font büyüklüğü", --font size
        s_msg_time_name = "Mesaj Zamanı",
        s_msg_time_desc = "Mesaj Zamanı'nda saniye",
        s_max_lines_name = "Maksimum satır",
        s_max_lines_desc = "Ekranda en fazla kaç satır gözükeceği",
        s_posx_name = "X Pozisyonu",
        s_posy_name = "Y Pozisyonu",
        s_sizew_name = "Genişlik",
        s_sizeh_name = "Uzunluk",
        s_xywh_mod_name = "Bu ayar, sohbet penceresini değiştirdiğinizde otomatik olarak kaydedilir",
        s_autocomplete_count_name = "Düzeltme ipuçları",
        s_autocomplete_count_desc = "Bir şeyler yazdığında hatalıları düzeltmek için ipuçları",
        s_base_font_size_name = "Font büyüklüğü",
        s_base_font_size_desc = "Temel yazı tipi boyutu (ekrana bağlı)",
		s_clean_chat_name = "Kapatırken girişi",
		s_clean_chat_desc = "Kapatırken girişi temizleyin",
		s_ambilight_name = "Podświetlenie",
		s_ambilight_clr1_name = "Podstawowy rozmiar czcionki",
		s_ambilight_clr2_name = "Podstawowy rozmiar czcionki",
		s_chat_name_name = "Podstawowy rozmiar czcionki",
    },

	----------------
	--# Chinese #--
	----------------
	-- by https://www.gmodstore.com/users/modcraft
	["zh-cn"] = {
		__name__ = "简体中文",
		__code__ = "CN",

		chat_mode_normal = "发言",
		chat_mode_team = "队伍",

		type_something = "说些什么...",
		send = "发送",
		settings = "设置",
		emoji = "表情",
		copied_to_clipboard = "已复制文本到剪切板!",
		sizing_mode = "编辑尺寸中",
		goto_end = "回到底部",
		copy = "复制",

		--parser related
		rgb_hint = "RGB 颜色 3 到 4 个数字(alpha)",
		rainbow_hint = "彩虹效果",
		separator_hint = "分割线. 无参数",
		clr_hint = "调色板上的颜色",
		shaking_hint = "开始 / 停止 抖动效果. 参数: [0,1] - 抖动强度",
		font_hint = "使用指定字体",

		--settings related
		s_tab_general = "一般",
		s_tab_location = "位置",
		s_tab_parser_examples = "解析器例子",
		s_chat_spacey_name = "间隔距离",
		s_chat_spacey_desc = "各条消息间的间隔距离",
		s_font_size_name = "字体大小", --font size
		s_msg_time_name = "消息时间",
		s_msg_time_desc = "消息显示在屏幕上的秒数",
		s_max_lines_name = "最大行数",
		s_max_lines_desc = "聊天中的最大可见行数",
		s_posx_name = "坐标 X",
		s_posy_name = "坐标 Y",
		s_sizew_name = "宽度",
		s_sizeh_name = "高度",
		s_xywh_mod_name = "设置将会在你关闭窗口后自动保存",
		s_autocomplete_count_name = "自动补全提示",
		s_autocomplete_count_desc = "在输入时使用自动补全",
		s_base_font_size_name = "字体大小",
		s_base_font_size_desc = "基础字体大小 (基于屏幕)",
		s_clean_chat_name = "关闭时清洁输入",
		s_clean_chat_desc = "关闭时清洁输入",
		s_ambilight_name = "高亮",
		s_ambilight_clr1_name = "基础字体大小",
		s_ambilight_clr2_name = "基础字体大小",
		s_chat_name_name = "基础字体大小",
	},
	-----------------
    --# PORTUGUÊS #--
    -----------------
    -- by: https://www.gmodstore.com/users/metzy
    ["pt-br"] = {
        __name__ = "Português", --name in game
        __code__ = "BR", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2
 
        chat_mode_normal = "Falar",
        chat_mode_team = "Equipe",
 
        type_something = "Digite algo...",
        send = "Enviar",
        settings = "Configurações",
        emoji = "Emoji",
        copied_to_clipboard = "Texto copiado!",
        sizing_mode = "Redimensionando",
        goto_end = "Ir para o final",
        copy = "Copiar",
 
        --parser related
        rgb_hint = "Cor RGB com 3 ou 4 números (alpha)",
        rainbow_hint = "Efeito arco-íris",
        separator_hint = "Linha de separação. Sem argumentos",
        clr_hint = "Cor da paleta",
        shaking_hint = "Iniciar/parar efeito de tremor. Parâmetro: [0(nenhum),1] - Intensidade do tremor",
        font_hint = "Usar fonte específica",
 
        --settings related
        s_tab_general = "Geral",
        s_tab_location = "Posição",
        s_tab_parser_examples = "Exemplos de formatação",
        s_chat_spacey_name = "Espaçamento das mensagens",
        s_chat_spacey_desc = "Distância entre as mensagens do chat",
        s_font_size_name = "Tamanho da fonte",
        s_msg_time_name = "Duração da mensagem",
        s_msg_time_desc = "Tempo em que a mensagem permanece na tela (em segundos)",
        s_max_lines_name = "Máximo de linhas",
        s_max_lines_desc = "Quantidade máxima de linhas visíveis no chat",
        s_posx_name = "Posição X",
        s_posy_name = "Posição Y",
        s_sizew_name = "Largura",
        s_sizeh_name = "Altura",
        s_xywh_mod_name = "Essa configuração é salva automaticamente ao mover/redimensionar o chat",
        s_autocomplete_count_name = "Sugestões de autocompletar",
        s_autocomplete_count_desc = "Quantidade de sugestões exibidas ao digitar",
        s_base_font_size_name = "Tamanho base da fonte",
        s_base_font_size_desc = "Tamanho base da fonte (depende da resolução da tela)",
        s_clean_chat_name = "Limpar ao fechar",
        s_clean_chat_desc = "Limpa o campo de texto ao fechar o chat",
        s_ambilight_name = "Ambilight",
        s_ambilight_clr1_name = "Cor 1 do Ambilight",
        s_ambilight_clr2_name = "Cor 2 do Ambilight",
        s_chat_name_name = "Nome do chat",
    },
}

echat.addon:RegisterLanguages(langs)

-- if GetConVar("gmod_language") not in languages table, sets this language
echat.addon:SetDefaultLanguage("en")]=])

