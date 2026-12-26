-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/shared/sh_language.lua
LDT_Closetter.Language = LDT_Closetter.Language or {}

LDT_Closetter.Language = {
    en = {
        ClosetterTitle = "Closetter",
        ClosetToolName = "Closetter Closet Spawner",
        ToolDesc = "Spawns a Closet",
        ToolLeft = "Left click to an empty space to create a Closet",
        ToolRight = "Right click to remove a Closet",
        ToolFPPPerms = "FPP Blocks your ability to use this tool",
        ToolFPPCheck = "Check you can toolgun this entity with FPP",
        ClosetterText = "Closet",
        ConfigurationText = "Spawner",
        ClosetText = "Closet",
        OpenClosetText = "Press E to open",
        LoadBtnText = "Load",
        PlayersmodelsText = "Playermodels",
        SkinsText = "Skins",
        CloneFromUsersBtnText = "Clone From Other Users",
        ServerJobPresetsText = "Server Job Presets",
        UserJobPresetsText = "User Job Presets",
        SaveJobPresetBtnText = "Save Job Preset",
        SaveServerJobPresetBtnText = "Save Server Job Preset",
        RandomizeBtnText = "Randomize",
        NewPresetTitle = "New Preset",
        CloseBtnText = "Close",
        SaveBtnText = "Save",
        CloneBodygroupsTitle = "Clone bodygroups from other users",
        NoUsersFoundText = "No users found",
        CloneBtnText = "Clone",
        EditBodygroupsBtnText = "Edit Bodygroups",
        DeleteWithoutSavingBtnText = "Delete Closets Without Saving",
        LoadClosetsBtnText = "Load Closets",
        ClosetterAdminMenuTitle = "Closetter Admin Menu"
    },
    -- LBDH : textes français réécrits (fautes et anglicismes de la traduction d'origine).
    fr = {
        ClosetterTitle = "Armoire",
        ClosetToolName = "Armoire : outil de pose",
        ToolDesc = "Pose une armoire",
        ToolLeft = "Clic gauche sur un espace libre pour poser une armoire.",
        ToolRight = "Clic droit pour retirer une armoire.",
        ToolFPPPerms = "FPP t'empêche d'utiliser cet outil.",
        ToolFPPCheck = "Vérifie dans FPP que tu as le droit d'utiliser l'outil sur cette entité.",
        ClosetterText = "Armoire",
        ConfigurationText = "Pose",
        ClosetText = "Armoire",
        OpenClosetText = "Appuie sur E pour ouvrir",
        LoadBtnText = "Mettre",
        PlayersmodelsText = "Tenues",
        SkinsText = "Variantes",
        CloneFromUsersBtnText = "Copier la tenue d'un camarade",
        ServerJobPresetsText = "Tenues réglementaires",
        UserJobPresetsText = "Mes tenues",
        SaveJobPresetBtnText = "Enregistrer ma tenue",
        SaveServerJobPresetBtnText = "En faire une tenue réglementaire",
        RandomizeBtnText = "Au hasard",
        NewPresetTitle = "Nouvelle tenue",
        CloseBtnText = "Fermer",
        SaveBtnText = "Enregistrer",
        CloneBodygroupsTitle = "Copier la tenue d'un camarade",
        NoUsersFoundText = "Aucun camarade trouvé",
        CloneBtnText = "Copier",
        EditBodygroupsBtnText = "Modifier la tenue",
        DeleteWithoutSavingBtnText = "Supprimer les armoires sans enregistrer",
        LoadClosetsBtnText = "Recharger les armoires",
        ClosetterAdminMenuTitle = "Armoires : administration"
    },
    de = {
        ClosetterTitle = "Kleiderschrank", 
        ClosetToolName = "Kleiderschrank Spawner",
        ToolDesc = "Füge einen Schrank hinzu",
        ToolLeft = "Linksklick auf eine leere Fläche, um den Schrank erscheinen zu lassen.",
        ToolRight = "Rechtsklick, um einen Schrank zu entfernen.",
        ToolFPPPerms = "FPP blockiert die Möglichkeit, dieses Werkzeug zu benutzen.",
        ToolFPPCheck = "Überprüfe, ob du das Werkzeug auf diese Entität mit FPP benutzen kannst.",
        ClosetterText = "Kleidungsschrank",
        ConfigurationText = "Spawner",
        ClosetText = "Kleidungsschrank",
        OpenClosetText = "Drücke E, um zu öffnen",
        LoadBtnText = "Laden",
        PlayersmodelsText = "Modelle",
        SkinsText = "Skins",
        CloneFromUsersBtnText = "Von anderen Nutzern kopieren",
        ServerJobPresetsText = "Berufsoutfit (vom Server)",
        UserJobPresetsText = "Berufsoutfit (vom Spieler)",
        SaveJobPresetBtnText = "Berufsoutfit speichern",
        SaveServerJobPresetBtnText = "Berufsoutfit (Server) speichern",
        RandomizeBtnText = "Zufällig",
        NewPresetTitle = "Neues Outfit speichern",
        CloseBtnText = "Schließen",
        SaveBtnText = "Speichern",
        CloneBodygroupsTitle = "Bodygroups von anderen Spilern klonen",
        NoUsersFoundText = "Keine Spieler gefunden",
        CloneBtnText = "Klonen",
        EditBodygroupsBtnText = "Bodygroups bearbeiten",
        DeleteWithoutSavingBtnText = "Schrank ohne Speichern löschen",
        LoadClosetsBtnText = "Schränke laden",
        ClosetterAdminMenuTitle = "Kleiderschrank Admin-Menü"
    },
    sp = {
        ClosetterTitle = "Closetter",
        ClosetToolName = "Generador de armario Closetter",
        ToolDesc = "Hacer aparecer un armario",
        ToolLeft = "Haz clic izquierdo en un área vacía para hacer aparecer el armario.",
        ToolRight = "Haz clic derecho para eliminar un armario.",
        ToolFPPPerms = "FPP bloquea la posibilidad de usar esta herramienta.",
        ToolFPPCheck = "Verificar si puedes usar la pistola de herramientas en esta entidad desde FPP",
        ClosetterText = "Armario",
        ConfigurationText = "Generador",
        ClosetText = "Armario",
        OpenClosetText = "Presiona E para abrir",
        LoadBtnText = "Cargar",
        PlayersmodelsText = "Modelos",
        SkinsText = "Pieles",
        CloneFromUsersBtnText = "Copiar de otros usuarios",
        ServerJobPresetsText = "Uniforme de trabajo (por el servidor)",
        UserJobPresetsText = "Uniforme de trabajo (por el jugador)",
        SaveJobPresetBtnText = "Guardar el uniforme de trabajo",
        SaveServerJobPresetBtnText = "Guardar el uniforme de trabajo (Servidor)",
        RandomizeBtnText = "Aleatorio",
        NewPresetTitle = "Nuevo registro de uniforme",
        CloseBtnText = "Cerrar",
        SaveBtnText = "Guardar",
        CloneBodygroupsTitle = "Clonar grupos corporales de otros usuarios",
        NoUsersFoundText = "No se encontraron usuarios",
        CloneBtnText = "Clonar",
        EditBodygroupsBtnText = "Editar grupos corporales",
        DeleteWithoutSavingBtnText = "Eliminar el armario sin guardar",
        LoadClosetsBtnText = "Cargar los armarios",
        ClosetterAdminMenuTitle = "Menú Admin de Closetter"
    },
    it = {
        ClosetterTitle = "Closetter",
        ClosetToolName = "Generatore di Armadio Closetter",
        ToolDesc = "Far apparire un armadio",
        ToolLeft = "Clicca con il tasto sinistro in un'area vuota per far apparire l'armadio.",
        ToolRight = "Clicca con il tasto destro per rimuovere un armadio.",
        ToolFPPPerms = "FPP blocca la possibilità di usare questo strumento.",
        ToolFPPCheck = "Verifica se puoi usare la pistola degli attrezzi su questa entità tramite FPP",
        ClosetterText = "Armadio",
        ConfigurationText = "Generatore",
        ClosetText = "Armadio",
        OpenClosetText = "Premi E per aprire",
        LoadBtnText = "Carica",
        PlayersmodelsText = "Modelli",
        SkinsText = "Skin",
        CloneFromUsersBtnText = "Copia da altri utenti",
        ServerJobPresetsText = "Uniforme di lavoro (del server)",
        UserJobPresetsText = "Uniforme di lavoro (del giocatore)",
        SaveJobPresetBtnText = "Salva l'uniforme di lavoro",
        SaveServerJobPresetBtnText = "Salva l'uniforme di lavoro (Server)",
        RandomizeBtnText = "Casuale",
        NewPresetTitle = "Nuova registrazione dell'uniforme",
        CloseBtnText = "Chiudi",
        SaveBtnText = "Salva",
        CloneBodygroupsTitle = "Clona gruppi corporali da altri utenti",
        NoUsersFoundText = "Nessun utente trovato",
        CloneBtnText = "Clona",
        EditBodygroupsBtnText = "Modifica gruppi corporali",
        DeleteWithoutSavingBtnText = "Elimina l'armadio senza salvare",
        LoadClosetsBtnText = "Carica gli armadi",
        ClosetterAdminMenuTitle = "Menu Admin di Closetter"
    },
    ru = {
        ClosetterTitle = "Гардероб",
        ClosetToolName = "Инструмент создания шкафов Гардероба",
        ToolDesc = "Создает шкаф",
        ToolLeft = "Левая кнопка мыши по пустому месту для создания шкафа",
        ToolRight = "Правая кнопка мыши для удаления шкафа",
        ToolFPPPerms = "FPP блокирует использование этого инструмента",
        ToolFPPCheck = "Проверьте возможность использования этого инструмента с FPP",
        ClosetterText = "Шкаф",
        ConfigurationText = "Настройка",
        ClosetText = "Шкаф",
        OpenClosetText = "Нажмите E, чтобы открыть",
        LoadBtnText = "Загрузить",
        PlayersmodelsText = "Модели игроков",
        SkinsText = "Скины",
        CloneFromUsersBtnText = "Клонировать от других пользователей",
        ServerJobPresetsText = "Предустановки заданий сервера",
        UserJobPresetsText = "Предустановки заданий пользователя",
        SaveJobPresetBtnText = "Сохранить предустановку задания",
        SaveServerJobPresetBtnText = "Сохранить предустановку задания сервера",
        RandomizeBtnText = "Случайно",
        NewPresetTitle = "Новая предустановка",
        CloseBtnText = "Закрыть",
        SaveBtnText = "Сохранить",
        CloneBodygroupsTitle = "Клонировать группы тел от других пользователей",
        NoUsersFoundText = "Пользователи не найдены",
        CloneBtnText = "Клонировать",
        EditBodygroupsBtnText = "Редактировать группы тел",
        DeleteWithoutSavingBtnText = "Удалить шкафы без сохранения",
        LoadClosetsBtnText = "Загрузить шкафы",
        ClosetterAdminMenuTitle = "Админ-меню Гардероба"
    },
    pl = {
        ClosetterTitle = "Szafa",
        ClosetToolName = "Narzędzie do Tworzenia Szaf",
        ToolDesc = "Tworzy szafę",
        ToolLeft = "Lewy przycisk myszy w puste miejsce, aby stworzyć szafę",
        ToolRight = "Prawy przycisk myszy, aby usunąć szafę",
        ToolFPPPerms = "FPP blokuje możliwość użycia tego narzędzia",
        ToolFPPCheck = "Sprawdź, czy możesz użyć tego narzędzia na tej rzeczy za pomocą FPP",
        ClosetterText = "Szafa",
        ConfigurationText = "Tworzyć",
        ClosetText = "Szafa",
        OpenClosetText = "Naciśnij E, aby otworzyć",
        LoadBtnText = "Załaduj",
        PlayersmodelsText = "Modele graczy",
        SkinsText = "Skórki",
        CloneFromUsersBtnText = "Skopiuj od innych użytkowników",
        ServerJobPresetsText = "Ustawienia pracy serwera",
        UserJobPresetsText = "Ustawienia pracy użytkownika",
        SaveJobPresetBtnText = "Zapisz ustawienia pracy",
        SaveServerJobPresetBtnText = "Zapisz ustawienia pracy serwera",
        RandomizeBtnText = "Losuj",
        NewPresetTitle = "Nowe ustawienia",
        CloseBtnText = "Zamknij",
        SaveBtnText = "Zapisz",
        CloneBodygroupsTitle = "Skopiuj grupy ciała od innych użytkowników",
        NoUsersFoundText = "Nie znaleziono użytkowników",
        CloneBtnText = "Skopiuj",
        EditBodygroupsBtnText = "Edytuj grupy ciała",
        DeleteWithoutSavingBtnText = "Usuń szafy bez zapisywania",
        LoadClosetsBtnText = "Załaduj szafy",
        ClosetterAdminMenuTitle = "Menu Admina Closetter"
    },
    tr = {
        ClosetterTitle = "Kıyafet Dolabı",
        ClosetToolName = "Kıyafet Dolabı Oluşturucu",
        ToolDesc = "Bir Kıyafet Dolabı oluşturur",
        ToolLeft = "Boş bir alana sol tıkla, dolap oluştur",
        ToolRight = "Bir dolabı kaldırmak için sağ tıkla",
        ToolFPPPerms = "FPP bu aracı kullanmanı engelliyor",
        ToolFPPCheck = "Bu varlığı FPP ile toolgun'layabiliyor musun kontrol et",
        ClosetterText = "Dolap",
        ConfigurationText = "Oluşturucu",
        ClosetText = "Dolap",
        OpenClosetText = "Açmak için E'ye bas",
        LoadBtnText = "Yükle",
        PlayersmodelsText = "Oyuncu Modelleri",
        SkinsText = "Kaplamalar",
        CloneFromUsersBtnText = "Diğer Kullanıcılardan Kopyala",
        ServerJobPresetsText = "Sunucu Meslek Ön Ayarları",
        UserJobPresetsText = "Kullanıcı Meslek Ön Ayarları",
        SaveJobPresetBtnText = "Meslek Ayarını Kaydet",
        SaveServerJobPresetBtnText = "Sunucu Meslek Ayarını Kaydet",
        RandomizeBtnText = "Rastgeleleştir",
        NewPresetTitle = "Yeni Ayar",
        CloseBtnText = "Kapat",
        SaveBtnText = "Kaydet",
        CloneBodygroupsTitle = "Diğer kullanıcılardan vücut gruplarını kopyala",
        NoUsersFoundText = "Kullanıcı bulunamadı",
        CloneBtnText = "Kopyala",
        EditBodygroupsBtnText = "Vücut Gruplarını Düzenle",
        DeleteWithoutSavingBtnText = "Kaydetmeden Dolapları Sil",
        LoadClosetsBtnText = "Dolapları Yükle",
        ClosetterAdminMenuTitle = "Closetter Yönetici Menüsü"
    }
}
