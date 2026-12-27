-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_7dd46979f3b4.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_gprotect_1.12.98/lua/","g_protect/languages/sh_russian.lua",[=[
--russian translate from the MinimalRP team & St11l for Stromic <3    ​​           

if SERVER then
	slib.setLang("gprotect", "ru", "colliding-too-much", "%s энтити слишком часто сталкиваются")
	slib.setLang("gprotect", "ru", "too-many-obstructs", "%s блокируется слишком много плохих объектов")
	slib.setLang("gprotect", "ru", "blacklisted-multiple", "Успешно добалвено %s моделей в список заблокированных")
	slib.setLang("gprotect", "ru", "unblacklisted-multiple", "Удалено %s моделей из списка заблокированных")
	slib.setLang("gprotect", "ru", "blacklisted-multiple-ent", "Добавлено %s энтити в список заблокированных")
	slib.setLang("gprotect", "ru", "unblacklisted-multiple-ent", "Удалено %s энтити из списка заблокированных")
	slib.setLang("gprotect", "ru", "added-blacklist", "Добавлено %s в список заблокированных моделей")
	slib.setLang("gprotect", "ru", "removed-blacklist", "Удалено %s из заблокированных моделей")
	slib.setLang("gprotect", "ru", "added-blacklist-ent", "Добавлено %s в список заблокированных энтити")
	slib.setLang("gprotect", "ru", "removed-blacklist-ent", "Удалено %s из списка заблокированных энтити")
	slib.setLang("gprotect", "ru", "attempted-unfreeze-all", "%s пытался разморозить все после спавна дубликатором")
	slib.setLang("gprotect", "ru", "attempted-upscaled-ent", "%s пытался создать слишком большое энтити с помощью дубликатора")
	slib.setLang("gprotect", "ru", "attempted-rope-spawning", "%s пытался создать веревки, используя дубликатор")
	slib.setLang("gprotect", "ru", "attempted-no-gravity", "%s пытался заспавнить проп без гравитации, используя дубликатор")
	slib.setLang("gprotect", "ru", "attempted-trail", "%s пытался заспавнить пропы с трейлами используя дубликатора")

	slib.setLang("gprotect", "ru", "model-restricted", "Создание этой модели ограничено")
	slib.setLang("gprotect", "ru", "classname-restricted", "Создание этого энтити было ограничено")
	slib.setLang("gprotect", "ru", "attempted-blackout", "%s пытался использовать эксплойт затемнения")
	slib.setLang("gprotect", "ru", "spam-spawning", "%s пытается спамить энтити или пропами")

    slib.setLang("gprotect", "ru", "too-complex-model", "Эта модель была ограничена, потому что она слишком сложная!")
	slib.setLang("gprotect", "ru", "too-big-prop", "Проп слишком большой, поэтому он был удален")
	slib.setLang("gprotect", "ru", "successfull-fpp-blockedmodels", "Ты успешно перенес заблокированные модели из FPP в gProtect")
	slib.setLang("gprotect", "ru", "successfull-fpp-grouptools", "Ты успешно перенес инструменты группы с FPP на gProtect")
	slib.setLang("gprotect", "ru", "unsuccessfull-transfer", "Кажется, возникла проблема при передаче данных! (MySQL не поддерживается)")

	slib.setLang("gprotect", "ru", "you-ghosted-props", "Пропы игрока %s были сделаны призрачными")
	slib.setLang("gprotect", "ru", "you-frozen-props", "Заморожены все пропы игрока %s ")
	slib.setLang("gprotect", "ru", "you-removed-props", "Удалены все пропы игрока %s ")
	slib.setLang("gprotect", "ru", "you-removed-ents", "Удалены все энтити игрока %s")

	slib.setLang("gprotect", "ru", "props-ghosted", "Твои пропы сделаны призрачными")
	slib.setLang("gprotect", "ru", "props-frozen", "Твои пропы были заморожены")
	slib.setLang("gprotect", "ru", "props-removed", "Твои пропы были удалены")
	slib.setLang("gprotect", "ru", "ents-removed", "Твои энтити были удалены")

	slib.setLang("gprotect", "ru", "everyones-props-ghosted", "Администрация сделала все пропы призрачными")
	slib.setLang("gprotect", "ru", "everyones-props-frozen", "Администрация заморозила все пропы")
	slib.setLang("gprotect", "ru", "disconnected-ents-removed", "Удалены все энтити и пропы, игроков, которые отключились")

	slib.setLang("gprotect", "ru", "spawn-to-close", "В твоем пропе может застрять игрок")
	slib.setLang("gprotect", "ru", "entity-ghosted", "Твой энтити был сделан призрачным")

	slib.setLang("gprotect", "ru", "ratelimited_toolgun", "Воу, не так быстро! У этого инструмента есть задержка")
	slib.setLang("gprotect", "ru", "too_many_obstructs_purchase", "Слишком много препятствий для создания энтити. Энтити был удалён, а деньги возвращены")

	slib.setLang("gprotect", "ru", "mysql_successfull", "[gProtect] Соединение с базой данных успешно установлено")
    slib.setLang("gprotect", "ru", "mysql_failed", "[gProtect] Не удалось подключиться к базе данных")
elseif CLIENT then
	slib.setLang("gprotect", "ru", "title", "Настройки gProtect")
	slib.setLang("gprotect", "ru", "buddies-title", "Разрешение на управление пропами")

	slib.setLang("gprotect", "ru", "world", "World")
	slib.setLang("gprotect", "ru", "disconnected", "Отключился")
	slib.setLang("gprotect", "ru", "toolgun-name", "Заблокированные пропы")
	slib.setLang("gprotect", "ru", "toolgun-desc", "Управление заблокированными моделями")
	slib.setLang("gprotect", "ru", "toolgun-leftclick", "Добавить в список заблокированных моделей")
	slib.setLang("gprotect", "ru", "toolgun-rightclick", "Удалить из списка заблокированных моделей")
	slib.setLang("gprotect", "ru", "toolgun-help", "Используй тулган на пропе")
	slib.setLang("gprotect", "ru", "remove-on-blacklist", "Удалить проп из списка заблокированных пропов")
	slib.setLang("gprotect", "ru", "player-list", "Список игроков")

	slib.setLang("gprotect", "ru", "submit", "Применить")
	slib.setLang("gprotect", "ru", "input_number", "Введи число")

	slib.setLang("gprotect", "ru", "toolgun", "Инструмент")
	slib.setLang("gprotect", "ru", "physgun", "Физган")
	slib.setLang("gprotect", "ru", "gravity-gun", "гравипушка")
	slib.setLang("gprotect", "ru", "canproperty", "Может трогать")

	slib.setLang("gprotect", "ru", "add-blocked-models", "Добавить в заблокированные модели")
	slib.setLang("gprotect", "ru", "remove-blocked-models", "Удалить из заблокированных моделей")

	slib.setLang("gprotect", "ru", "add-blacklisted-ents", "Добавить в список заблокированных")
	slib.setLang("gprotect", "ru", "remove-blacklisted-ents", "Удалить из списков заблокированных")
	slib.setLang("gprotect", "ru", "copy-clipboard", "Скопировать")

	slib.setLang("gprotect", "ru", "general", "Основное")
	slib.setLang("gprotect", "ru", "ghosting", "Призрачность")
	slib.setLang("gprotect", "ru", "damage", "Урон")
	slib.setLang("gprotect", "ru", "anticollide", "Анти-столкновение")
	slib.setLang("gprotect", "ru", "spamprotection", "Защита от спама")
	slib.setLang("gprotect", "ru", "spawnrestriction", "Ограничение на спавн")
	slib.setLang("gprotect", "ru", "toolgunsettings", "Настройки тулгана")
	slib.setLang("gprotect", "ru", "physgunsettings", "Настройки физгана")
	slib.setLang("gprotect", "ru", "gravitygunsettings", "Настройки гравипушки")
	slib.setLang("gprotect", "ru", "canpropertysettings", "Настройки возможностей")
	slib.setLang("gprotect", "ru", "advdupe2", "Дубликатор")
	slib.setLang("gprotect", "ru", "miscs", "Разное")

	slib.setLang("gprotect", "ru", "ghost-props", "Призрачность пропов")
	slib.setLang("gprotect", "ru", "remove-props", "Удалить пропы")
	slib.setLang("gprotect", "ru", "freeze-props", "Заморозить пропы")
	slib.setLang("gprotect", "ru", "remove-entities", "Удалить энтити")
	slib.setLang("gprotect", "ru", "highlight-ents", "Включить подсветку энтити")
	slib.setLang("gprotect", "ru", "unhighlight-ents", "Выключить подсветку энтити")

	slib.setLang("gprotect", "ru", "ghost-everyones-props", "Сделать все пропы призрачными")
	slib.setLang("gprotect", "ru", "freeze-everyones-props", "Заморозить все пропы")
	slib.setLang("gprotect", "ru", "remove-disconnected-entities", "Удалить пропы отключившихся игроков")

	slib.setLang("gprotect", "ru", "general_remDiscPlyEnt", "Удалить энтити отключенных игроков")
	slib.setLang("gprotect", "ru", "general_remDiscPlyEnt_tooltip", "Удаляет пропы отключенных игроков по таймеру (если -1, он будет отключен)")
	slib.setLang("gprotect", "ru", "general_remDiscPlyEntSpecific", "Удалить определенные энтити отключенных игроков")
	slib.setLang("gprotect", "ru", "general_remDiscPlyEntSpecific_tooltip", "Время удаление энтити. Если значение ну указано, то оно будет выставлено по умолчанию. Если поставить -1, то название энтити будет проигнорировано")
    slib.setLang("gprotect", "ru", "general_blacklist", "Чёрный список")
	slib.setLang("gprotect", "ru", "general_blacklist_tooltip", "Добавить энтити, которые должны быть защищены всеми модулями")
	slib.setLang("gprotect", "ru", "general_protectedFrozenEnts", "Защищенные замороженные пропы")
	slib.setLang("gprotect", "ru", "general_protectedFrozenEnts_tooltip", "Это список энтити, которые будут защищены в замороженном состоянии")
	slib.setLang("gprotect", "ru", "general_protectedFrozenGroup", "Сollision groups для защищенных замороженных энтити")
	slib.setLang("gprotect", "ru", "general_protectedFrozenGroup_tooltip", "Сollision group, в которую нужно поместить замороженные объекты")

	slib.setLang("gprotect", "ru", "ghosting_enabled", "Включено")
	slib.setLang("gprotect", "ru", "ghosting_enabled_tooltip", "Включить модуль призрачности?")
	slib.setLang("gprotect", "ru", "ghosting_ghostColor", "Цвет призрачности")
	slib.setLang("gprotect", "ru", "ghosting_ghostColor_tooltip", "Цвет для призрачных объектов")
	slib.setLang("gprotect", "ru", "ghosting_antiObscuring", "Анти-затемнение")
	slib.setLang("gprotect", "ru", "ghosting_antiObscuring_tooltip", "Предотвращает энтити от состояния призрачности, пока они затемняют объект. Добавь энтити, которые не должны быть затемненными")
	slib.setLang("gprotect", "ru", "ghosting_onPhysgun", "Призрачность при использовании физгана")
	slib.setLang("gprotect", "ru", "ghosting_onPhysgun_tooltip", "Призрачность пропа во время использования физгана")
	slib.setLang("gprotect", "ru", "ghosting_useBlacklist", "Использовать чёрный список")
	slib.setLang("gprotect", "ru", "ghosting_useBlacklist_tooltip", "Делает призрачными запрещенные предметы из черного списка, если модуль включен")
	slib.setLang("gprotect", "ru", "ghosting_entities", "Энтити")
	slib.setLang("gprotect", "ru", "ghosting_entities_tooltip", "Энтити в этом списке будут всегда призрачными, это не изменит черный список, используемый другими модулями")

	slib.setLang("gprotect", "ru", "damage_enabled", "Включено")
	slib.setLang("gprotect", "ru", "damage_enabled_tooltip", "Включить модуль повреждений?")
	slib.setLang("gprotect", "ru", "damage_useBlacklist", "Использовать черный список")
	slib.setLang("gprotect", "ru", "damage_useBlacklist_tooltip", "Учитывает черный список из вкладки 'Основное', как основной в этом модуле")
	slib.setLang("gprotect", "ru", "damage_entities", "Чёрный список энтити")
	slib.setLang("gprotect", "ru", "damage_entities_tooltip", "Энтити в этом списке не будут наносить урон, если отключено повреждение, это не изменит черный список, используемый другими модулями")
	slib.setLang("gprotect", "ru", "damage_blacklistedEntPlayerDamage", "Отключить урон от энтити из черного списка")
	slib.setLang("gprotect", "ru", "damage_blacklistedEntPlayerDamage_tooltip", "Если этот флажок установлен, игроки не будут получать урон от энтити из черного списка")
	slib.setLang("gprotect", "ru", "damage_vehiclePlayerDamage", "Отключить повреждения от машин")
	slib.setLang("gprotect", "ru", "damage_vehiclePlayerDamage_tooltip", "Если этот флажок установлен, игроки не будут получать урон от транспортных средств")
	slib.setLang("gprotect", "ru", "damage_worldPlayerDamage", "Отключить повреждение от энтити класса World")
	slib.setLang("gprotect", "ru", "damage_worldPlayerDamage_tooltip", "Если этот флажок установлен, игроки могут получать урон от энтити из черного списка")
	slib.setLang("gprotect", "ru", "damage_immortalEntities", "Неуязвимые энтити")
	slib.setLang("gprotect", "ru", "damage_immortalEntities_tooltip", "Энтити в этом списке не получают повреждений, кроме случаев, когда игрок находится в спике доверенных групп")
	slib.setLang("gprotect", "ru", "damage_bypassGroups", "Доверенные группы")
	slib.setLang("gprotect", "ru", "damage_bypassGroups_tooltip", "Список групп, которые обходят ограничение на повреждения энтити. Значение '*' подразумевает все группы")
	slib.setLang("gprotect", "ru", "damage_canDamageWorldEntities", "Может нанести урон World энтити")
	slib.setLang("gprotect", "ru", "damage_canDamageWorldEntities_tooltip", "Группы, которые находятся в этом списке, могут нанести урон World энтити. Значение '*' подразумевает все группы")

	slib.setLang("gprotect", "ru", "anticollide_enabled", "Включено")
	slib.setLang("gprotect", "ru", "anticollide_enabled_tooltip", "Включить модуль защиты от столкновений?")
	slib.setLang("gprotect", "ru", "anticollide_notifyStaff", "Уведомлять администрацию")
	slib.setLang("gprotect", "ru", "anticollide_notifyStaff_tooltip", "Присылает уведомления администрации, если сработает защита")
	slib.setLang("gprotect", "ru", "anticollide_protectDarkRPEntities", "Защита DRP энтити")
	slib.setLang("gprotect", "ru", "anticollide_protectDarkRPEntities_tooltip", "Защищать объекты DarkRP? (0 = Отключено, 1 = Сделать призрачным, 2 = Заморозить, 3 = Удалить, 4 = Удалить и вернуть деньги)")
	slib.setLang("gprotect", "ru", "anticollide_DRPentitiesThreshold", "Предел столкновений предметов DRP")
	slib.setLang("gprotect", "ru", "anticollide_DRPentitiesThreshold_tooltip", "Сколько столкновений может быть у пропа до того, как сработает защита в течение 1 секунды?")
	slib.setLang("gprotect", "ru", "anticollide_DRPentitiesException", "Энтити DRP в исключениях")
	slib.setLang("gprotect", "ru", "anticollide_DRPentitiesException_tooltip", "Какие столкновения необходимо игнорировать? (0 = Никакие, 1 = Если другой владелец, 2 = Если нет владельца)")
	slib.setLang("gprotect", "ru", "anticollide_protectSpawnedEntities", "Защищать заспавненные энтити")
	slib.setLang("gprotect", "ru", "anticollide_protectSpawnedEntities_tooltip", "Следует ли защищать заспавненные энтити? (0 = Отключено, 1 = Сделать призрачным, 2 = Заморозить, 3 = Удалить)")
	slib.setLang("gprotect", "ru", "anticollide_entitiesThreshold", "Предел заспавненных энтити")
	slib.setLang("gprotect", "ru", "anticollide_entitiesThreshold_tooltip", "Сколько столкновений может быть у энтити до того, как сработает защита в течение 1 секунды?")
	slib.setLang("gprotect", "ru", "anticollide_entitiesException", "Энтити в исключениях")
	slib.setLang("gprotect", "ru", "anticollide_entitiesException_tooltip", "Какие столкновения необходимо игнорировать? (0 = Никакие, 1 = Если другой владелец, 2 = Если нет владельца)")
	slib.setLang("gprotect", "ru", "anticollide_protectSpawnedProps", "Защитить заспавненный проп")
	slib.setLang("gprotect", "ru", "anticollide_protectSpawnedProps_tooltip", "Должны ли мы защищать заспавненные пропы? (0 = Отключено, 1 = Сделать призрачным, 2 = Заморозить, 3 = Удалить)")
	slib.setLang("gprotect", "ru", "anticollide_propsThreshold", "Предел заспавненных пропов")
	slib.setLang("gprotect", "ru", "anticollide_propsThreshold_tooltip", "Сколько столкновений может быть у пропа до срабатывания защиты в течение 1 секунды?")
	slib.setLang("gprotect", "ru", "anticollide_propsException", "Пропы в исключениях")
	slib.setLang("gprotect", "ru", "anticollide_propsException_tooltip", "Какие столкновения необходимо игнорировать? (0 = Никакие, 1 = Если другой владелец, 2 = Если нет владельца)")
	slib.setLang("gprotect", "ru", "anticollide_useBlacklist", "Использовать чёрный список")
	slib.setLang("gprotect", "ru", "anticollide_useBlacklist_tooltip", "Энтити, занесенные в черный список, будут сделаны призрачными, если будет происходить частое столкновение, если это включено")
	slib.setLang("gprotect", "ru", "anticollide_ghostEntities", "Энтити")
	slib.setLang("gprotect", "ru", "anticollide_ghostEntities_tooltip", "Энтити в этом списке будут сделаны призрачными, если они будут слишком часто сталкиваться")
	slib.setLang("gprotect", "ru", "anticollide_specificEntities", "Определенные энтити")
	slib.setLang("gprotect", "ru", "anticollide_specificEntities_tooltip", "Энтити, которые будут иметь определенное правило, которое определяет их предел. Значение ниже 0 будет считаться исключением")

	slib.setLang("gprotect", "ru", "spamprotection_enabled", "Включено")
	slib.setLang("gprotect", "ru", "spamprotection_enabled_tooltip", "Включить модуль защиты от спама?")
	slib.setLang("gprotect", "ru", "spamprotection_threshold", "Предел спавна предметов")
	slib.setLang("gprotect", "ru", "spamprotection_threshold_tooltip", "Если спавнить предметы слишком быстро, то сработает задержка спавна предметов")
	slib.setLang("gprotect", "ru", "spamprotection_delay", "Задержка спавна предметов")
	slib.setLang("gprotect", "ru", "spamprotection_delay_tooltip", "Таймер, который срабатывает при слишком быстром спавне предметов")
	slib.setLang("gprotect", "ru", "spamprotection_action", "Наказание за слишком быстрый спавн предметов")
	slib.setLang("gprotect", "ru", "spamprotection_action_tooltip", "Это решит, как бороться со спамерами! (1 = Запретить спавн, 2 = Сделать предметы призрачными)")
	slib.setLang("gprotect", "ru", "spamprotection_notifyStaff", "Уведомлять администрацию")
	slib.setLang("gprotect", "ru", "spamprotection_notifyStaff_tooltip", "Присылает уведомления администрации, если сработает защита")
	slib.setLang("gprotect", "ru", "spamprotection_protectProps", "Защита пропов")
	slib.setLang("gprotect", "ru", "spamprotection_protectProps_tooltip", "Защита от спама пропами")
	slib.setLang("gprotect", "ru", "spamprotection_protectEntities", "Защита энтити")
	slib.setLang("gprotect", "ru", "spamprotection_protectEntities_tooltip", "Защита от спама энтити")

	slib.setLang("gprotect", "ru", "spawnrestriction_enabled", "Включено")
	slib.setLang("gprotect", "ru", "spawnrestriction_enabled_tooltip", "Включить модуль ограничения на спавн?")
	slib.setLang("gprotect", "ru", "spawnrestriction_propSpawnPermission", "Разрешения на спавн пропов")
	slib.setLang("gprotect", "ru", "spawnrestriction_propSpawnPermission_tooltip", "Ограничение на создание пропов для группы (* значит все)")
	slib.setLang("gprotect", "ru", "spawnrestriction_SENTSpawnPermission", "Разрешение на спавн энтити")
	slib.setLang("gprotect", "ru", "spawnrestriction_SENTSpawnPermission_tooltip", "Ограничение на создание энтити для группы (* значит все)")
	slib.setLang("gprotect", "ru", "spawnrestriction_SWEPSpawnPermission", "Разрешение на спавн оружия из Q-меню")
	slib.setLang("gprotect", "ru", "spawnrestriction_SWEPSpawnPermission_tooltip", "Ограничение на создание оружия из Q-меню для группы (* значит все)")
	slib.setLang("gprotect", "ru", "spawnrestriction_vehicleSpawnPermission", "Разрешение на спавн траспортных средств")
	slib.setLang("gprotect", "ru", "spawnrestriction_vehicleSpawnPermission_tooltip", "Ограничение на спавн траспортных средств из Q-меню для группы (* значит все)")
	slib.setLang("gprotect", "ru", "spawnrestriction_NPCSpawnPermission", "Разрешение на спавн NPC")
	slib.setLang("gprotect", "ru", "spawnrestriction_NPCSpawnPermission_tooltip", "Ограничение на спавн NPC из Q-меню для группы (* значит все)")
	slib.setLang("gprotect", "ru", "spawnrestriction_ragdollSpawnPermission", "Разрешение на спавн Ragdoll'ов")
	slib.setLang("gprotect", "ru", "spawnrestriction_ragdollSpawnPermission_tooltip", "Ограничение на спавн Ragdoll'ов для группы (* значит все)")
	slib.setLang("gprotect", "ru", "spawnrestriction_effectSpawnPermission", "Разрешение на спавн эффектов")
	slib.setLang("gprotect", "ru", "spawnrestriction_effectSpawnPermission_tooltip", "Ограничение на спавн эффектов для группы (* значит все)")
	slib.setLang("gprotect", "ru", "spawnrestriction_blockedEntities", "Заблокированные энтити")
	slib.setLang("gprotect", "ru", "spawnrestriction_blockedEntities_tooltip", "Список энтити, которые запрещено спавнить")
	slib.setLang("gprotect", "ru", "spawnrestriction_blockedEntitiesIsBlacklist", "Заблокированные энтити это чёрный список")
	slib.setLang("gprotect", "ru", "spawnrestriction_blockedEntitiesIsBlacklist_tooltip", "Если этот флажок установлен, энтити в списке будут заблокированы для спавна, иначе можно будет спавнить только эти энтити")
	slib.setLang("gprotect", "ru", "spawnrestriction_blockedModels", "Заблокированные модели")
	slib.setLang("gprotect", "ru", "spawnrestriction_blockedModels_tooltip", "Список моделей пропов, которые запрещено спавнить")
	slib.setLang("gprotect", "ru", "spawnrestriction_blockedModelsisBlacklist", "Заблокированные модели пропов это черный список")
	slib.setLang("gprotect", "ru", "spawnrestriction_blockedModelsisBlacklist_tooltip", "Если этот флажок установлен, модели пропов в списке будут заблокированы для спавна, иначе можно будет спавнить только эти модели пропов")
	slib.setLang("gprotect", "ru", "spawnrestriction_bypassGroups", "Доверенные группы")
	slib.setLang("gprotect", "ru", "spawnrestriction_bypassGroups_tooltip", "Группы пользователей, которые обходят все ограничения этого модуля (* значит все)")
	slib.setLang("gprotect", "ru", "spawnrestriction_maxModelSize", "Максимальный размер модели")
	slib.setLang("gprotect", "ru", "spawnrestriction_maxModelSize_tooltip", "Если больше 0, то более крупные пропы будут удалены сразу после появления")

	slib.setLang("gprotect", "ru", "toolgunsettings_enabled", "Включено")
	slib.setLang("gprotect", "ru", "toolgunsettings_enabled_tooltip", "Включить модуль настройки тулгана?")
	slib.setLang("gprotect", "ru", "toolgunsettings_targetWorld", "Группы, которые могут взаимодействовать с World предметами")
	slib.setLang("gprotect", "ru", "toolgunsettings_targetWorld_tooltip", "Группы, которые могут взаимодействовать с World энтити и пропами (* значит все)")
	slib.setLang("gprotect", "ru", "toolgunsettings_targetPlayerOwned", "Группы, которые могут взаимодействовать с предметами, принадлежащие игроку")
	slib.setLang("gprotect", "ru", "toolgunsettings_targetPlayerOwned_tooltip", "Группы, которые могут взаимодействовать с энтити и пропами других игроков (* значит все)")
	slib.setLang("gprotect", "ru", "toolgunsettings_restrictTools", "Ограничение на инструменты в тулгане")
	slib.setLang("gprotect", "ru", "toolgunsettings_restrictTools_tooltip", "Ограничение использования иструментов, кроме доверенных групп")
	slib.setLang("gprotect", "ru", "toolgunsettings_groupToolRestrictions", "Ограничения группового инструмента")
	slib.setLang("gprotect", "ru", "toolgunsettings_groupToolRestrictions_tooltip", "Настройка ограничения инструмента по инструменту")
	slib.setLang("gprotect", "ru", "toolgunsettings_entityTargetability", "Энтити, с которыми можно взаимодействовать")
	slib.setLang("gprotect", "ru", "toolgunsettings_entityTargetability_tooltip", "Это удобно, чтобы игроки могли использовать тулган, например, только на своем пропе")
	slib.setLang("gprotect", "ru", "toolgunsettings_bypassTargetabilityTools", "Обход взаимодействия тулганом")
	slib.setLang("gprotect", "ru", "toolgunsettings_bypassTargetabilityTools_tooltip", "Инструменты в этом списке обходят настройку ограничения взаимодействия")
    slib.setLang("gprotect", "ru", "toolgunsettings_bypassGroups", "Доверенные группы")
	slib.setLang("gprotect", "ru", "toolgunsettings_bypassGroups_tooltip", "Группы пользователей, которые обходят все ограничения этого модуля (* значит все)")
	slib.setLang("gprotect", "ru", "toolgunsettings_antiSpam", "Антиспам")
	slib.setLang("gprotect", "ru", "toolgunsettings_antiSpam_tooltip", "Список инструментов с ограничением использования в секунду")

	slib.setLang("gprotect", "ru", "physgunsettings_enabled", "Включено")
	slib.setLang("gprotect", "ru", "physgunsettings_enabled_tooltip", "Включить модуль настроек физгана?")
	slib.setLang("gprotect", "ru", "physgunsettings_targetWorld", "Может взаимодействовать с World предметами")
	slib.setLang("gprotect", "ru", "physgunsettings_targetWorld_tooltip", "Группы, которые могут взаимодействовать с World энтити и пропами (* значит все)")
	slib.setLang("gprotect", "ru", "physgunsettings_targetPlayerOwned", "Группы, которые могут взаимодействовать с предметами, принадлежащие игроку")
	slib.setLang("gprotect", "ru", "physgunsettings_targetPlayerOwned_tooltip", "Группы, которые могут взаимодействовать с энтити и пропами других игроков (* значит все)")
	slib.setLang("gprotect", "ru", "physgunsettings_DisableReloadUnfreeze", "Отключить разморозку")
	slib.setLang("gprotect", "ru", "physgunsettings_DisableReloadUnfreeze_tooltip", "Предотвращение размораживания предмета с помощью правой кнопкой мыши")
	slib.setLang("gprotect", "ru", "physgunsettings_PickupVehiclePermission", "Разрешение на взаимодействие с машинами")
	slib.setLang("gprotect", "ru", "physgunsettings_PickupVehiclePermission_tooltip", "Группы из списка могут взаимодействие с машинами")
	slib.setLang("gprotect", "ru", "physgunsettings_StopMotionOnDrop", "Остановить движение при падении")
	slib.setLang("gprotect", "ru", "physgunsettings_StopMotionOnDrop_tooltip", "Предотвращает proppushing/propkilling")
	slib.setLang("gprotect", "ru", "physgunsettings_blockMultiplePhysgunning", "Блокировать мультифизганинг")
	slib.setLang("gprotect", "ru", "physgunsettings_blockMultiplePhysgunning_tooltip", "Блокирует возможность другому игроку взаимодействовать с предметом, если на предмете уже используется физган")
    slib.setLang("gprotect", "ru", "physgunsettings_maxDropObstructs", "Максимальный предел препятствия")
	slib.setLang("gprotect", "ru", "physgunsettings_maxDropObstructs_tooltip", "Предел количества энтити, занесенных в черный список, до срабатывания")
	slib.setLang("gprotect", "ru", "physgunsettings_maxDropObstructsAction", "Максимальное препятствие действия триггера")
	slib.setLang("gprotect", "ru", "physgunsettings_maxDropObstructsAction_tooltip", "Значение срабатывания триггера (1 = Призрак, 2 = Заморозить, 3 = Удалить)")
	slib.setLang("gprotect", "ru", "physgunsettings_blockedEntities", "Заблокированные энтити")
	slib.setLang("gprotect", "ru", "physgunsettings_blockedEntities_tooltip", "Энтити, с которыми нельзя взаимодействовать с помощью физгана. Доверенные группы могут взаимодействовать")
	slib.setLang("gprotect", "ru", "physgunsettings_bypassGroups", "Доверенные группы")
	slib.setLang("gprotect", "ru", "physgunsettings_bypassGroups_tooltip", "Группы пользователей, которые обходят все ограничения этого модуля (* значит все)")

	slib.setLang("gprotect", "ru", "gravitygunsettings_enabled", "Включено")
	slib.setLang("gprotect", "ru", "gravitygunsettings_enabled_tooltip", "Включить защитный модуль гравипушки?")
	slib.setLang("gprotect", "ru", "gravitygunsettings_targetWorld", "Может взаимодействовать с World предметами")
	slib.setLang("gprotect", "ru", "gravitygunsettings_targetWorld_tooltip", "Группы, которые могут взаимодействовать с World энтити и пропами (* значит все)")
	slib.setLang("gprotect", "ru", "gravitygunsettings_targetPlayerOwned", "Группы, которые могут взаимодействовать с предметами, принадлежащие игроку")
	slib.setLang("gprotect", "ru", "gravitygunsettings_targetPlayerOwned_tooltip", "Группы, которые могут взаимодействовать с энтити и пропами других игроков (* значит все)")
	slib.setLang("gprotect", "ru", "gravitygunsettings_DisableGravityGunPunting", "Отключить бросок гравипушки")
	slib.setLang("gprotect", "ru", "gravitygunsettings_DisableGravityGunPunting_tooltip", "Метательная атака гравипушки")
	slib.setLang("gprotect", "ru", "gravitygunsettings_blockedEntities", "Заблокированные энтити")
	slib.setLang("gprotect", "ru", "gravitygunsettings_blockedEntities_tooltip", "Энтити, с которыми нельзя взаимодействовать с помощью гравипушки. Доверенные группы могут взаимодействовать")
	slib.setLang("gprotect", "ru", "gravitygunsettings_bypassGroups", "Доверенные группы")
	slib.setLang("gprotect", "ru", "gravitygunsettings_bypassGroups_tooltip", "Группы пользователей, которые обходят все ограничения этого модуля (* значит все)")

	slib.setLang("gprotect", "ru", "canpropertysettings_enabled", "Включено")
	slib.setLang("gprotect", "ru", "canpropertysettings_enabled_tooltip", "Включить модуль настройки возможностей?")
	slib.setLang("gprotect", "ru", "canpropertysettings_targetWorld", "Может взаимодействовать с World предметами")
	slib.setLang("gprotect", "ru", "canpropertysettings_targetWorld_tooltip", "Группы, которые могут взаимодействовать с World энтити и пропами (* значит все)")
	slib.setLang("gprotect", "ru", "canpropertysettings_targetPlayerOwned", "Группы, которые могут взаимодействовать с предметами, принадлежащие игроку")
	slib.setLang("gprotect", "ru", "canpropertysettings_targetPlayerOwned_tooltip", "Группы, которые могут взаимодействовать с энтити и пропами других игроков (* значит все)")
	slib.setLang("gprotect", "ru", "canpropertysettings_blockedProperties", "Заблокированные возможности (properties)")
	slib.setLang("gprotect", "ru", "canpropertysettings_blockedProperties_tooltip", "Список возможностей (properties), которые заблокирвоаны")
	slib.setLang("gprotect", "ru", "canpropertysettings_blockedPropertiesisBlacklist", "Заблокированные возможности это черный список")
	slib.setLang("gprotect", "ru", "canpropertysettings_blockedPropertiesisBlacklist_tooltip", "Если этот флажок установлен, возможности в списке будут заблокированы, иначе можно будет использовать только эти возможности")
	slib.setLang("gprotect", "ru", "canpropertysettings_blockedEntities", "Заблокированные энтити")
	slib.setLang("gprotect", "ru", "canpropertysettings_blockedEntities_tooltip", "Энтити, с которыми нельзя взаимодействовать. Доверенные группы могут взаимодействовать")
	slib.setLang("gprotect", "ru", "canpropertysettings_bypassGroups", "Доверенные группы")
	slib.setLang("gprotect", "ru", "canpropertysettings_bypassGroups_tooltip", "Группы пользователей, которые обходят все ограничения этого модуля (* значит все)")

	slib.setLang("gprotect", "ru", "advdupe2_enabled", "Включено")
	slib.setLang("gprotect", "ru", "advdupe2_enabled_tooltip", "Уведомлять администрацию")
	slib.setLang("gprotect", "ru", "advdupe2_notifyStaff", "Уведомить персона?")
	slib.setLang("gprotect", "ru", "advdupe2_notifyStaff_tooltip", "Присылает уведомления администрации, если сработает защита")
	slib.setLang("gprotect", "ru", "advdupe2_PreventRopes", "Запретить спавна веревки")
	slib.setLang("gprotect", "ru", "advdupe2_PreventRopes_tooltip", "Не допускает спавн веревок (1 = Предотвращение спавна, 2 = Спавн, но исправить)")
	slib.setLang("gprotect", "ru", "advdupe2_PreventScaling", "Запретить изменение размера")
	slib.setLang("gprotect", "ru", "advdupe2_PreventScaling_tooltip", "Предотвращение спавна измененных размеров пропов. (1 = Предотвращение спавна, 2 = Спавн, но исправить)")
	slib.setLang("gprotect", "ru", "advdupe2_PreventNoGravity", "Запретить спавн без гравитации")
	slib.setLang("gprotect", "ru", "advdupe2_PreventNoGravity_tooltip", "Запретить спавн пропа без гравитации. (1 = Предотвращение спавна, 2 = Спавн, но исправить)")
	slib.setLang("gprotect", "ru", "advdupe2_PreventTrail", "Запретить трейлы")
	slib.setLang("gprotect", "ru", "advdupe2_PreventTrail_tooltip", "Запретить спавнить пропы с трейлами. (1 = Предотвращение спавна, 2 = Спавн, но исправить)")
    slib.setLang("gprotect", "ru", "advdupe2_PreventUnfreezeAll", "Запретить размораживать все пропы")
	slib.setLang("gprotect", "ru", "advdupe2_PreventUnfreezeAll_tooltip", "Запретить игрокам размораживать все пропы. (1 = Предотвращение спавна, 2 = Спавн, но исправить)")
	slib.setLang("gprotect", "ru", "advdupe2_BlacklistedCollisionGroups", "Черный список collision groups")
	slib.setLang("gprotect", "ru", "advdupe2_BlacklistedCollisionGroups_tooltip", "Защита от пропов, с которыми нельзя взаимодействовать. Значение коллизии должно быть ENUM")
	slib.setLang("gprotect", "ru", "advdupe2_WhitelistedConstraints", "Ограничения белого списка")
	slib.setLang("gprotect", "ru", "advdupe2_WhitelistedConstraints_tooltip", "Предотвращение спавна каких-либо нежелательных вещей")

	slib.setLang("gprotect", "ru", "miscs_enabled", "Включено")
	slib.setLang("gprotect", "ru", "miscs_enabled_tooltip", "Включить модуль")
	slib.setLang("gprotect", "ru", "miscs_ClearDecals", "Таймер очистки декалей")
	slib.setLang("gprotect", "ru", "miscs_ClearDecals_tooltip", "Таймер в секундах. Чистка декалей для всех игроков за определенное время")
	slib.setLang("gprotect", "ru", "miscs_NoBlackoutGlitch", "Предотвратить эксплойт затемнения")
	slib.setLang("gprotect", "ru", "miscs_NoBlackoutGlitch_tooltip", "Предотвращает использование эксплойта 'pp/copy' (1 = Уведомить, 2 = Кик, 3 = Бан)")
	slib.setLang("gprotect", "ru", "miscs_FadingDoorLag", "Предотвратить лаги от fading door")
	slib.setLang("gprotect", "ru", "miscs_FadingDoorLag_tooltip", "Предотвращает сбой сервера при использовании fading door")
	slib.setLang("gprotect", "ru", "miscs_DisableMotion", "Отключить физику")
	slib.setLang("gprotect", "ru", "miscs_DisableMotion_tooltip", "Отключает физику для всех предметов из черного списка")
	slib.setLang("gprotect", "ru", "miscs_freezeOnSpawn", "Замораживание при спавне")
	slib.setLang("gprotect", "ru", "miscs_freezeOnSpawn_tooltip", "Заморозка предметов при спавне")
	slib.setLang("gprotect", "ru", "miscs_preventFadingDoorAbuse", "Предотвратить злоупотребление инструментом fading door")
	slib.setLang("gprotect", "ru", "miscs_preventFadingDoorAbuse_tooltip", "Предотвращает скрытие игроков в fading door")
	slib.setLang("gprotect", "ru", "miscs_preventSpawnNearbyPlayer", "Предотвратить спавн рядом с игроком")
	slib.setLang("gprotect", "ru", "miscs_preventSpawnNearbyPlayer_tooltip", "Если кто-то находится ближе к месту появления пропа, чем это значение, он не будет спавнить проп (0 означает, что отключено)")
    slib.setLang("gprotect", "ru", "miscs_DRPEntForceOwnership", "Принудительное назначение владельца DarkRP энтити")
    slib.setLang("gprotect", "ru", "miscs_DRPEntForceOwnership_tooltip", "Принудительно назначает владельца энтити, купленным в меню F4")
	slib.setLang("gprotect", "ru", "miscs_DRPMaxObstructsOnPurchaseEnts", "Предел спавна предметов DRP друг в друге")
	slib.setLang("gprotect", "ru", "miscs_DRPMaxObstructsOnPurchaseEnts_tooltip", "Предотвращает спавн большого количества предметов DRP друг в друге")
	slib.setLang("gprotect", "ru", "miscs_DRPObstructsFilter", "Фильтр предметов DarkRP")
	slib.setLang("gprotect", "ru", "miscs_DRPObstructsFilter_tooltip", "Фильтр предметов (1 = Предметы DRP, 2 = Пропы)")
end

slib.setLang("gprotect", "ru", "insufficient-permission", "Недостаточно прав")]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/sh_cppi.lua",[=[
gProtect = gProtect or {}
gProtect.EmptyFuncs = gProtect.EmptyFuncs or {}
CPPI = CPPI or {}

local ENTITY = FindMetaTable("Entity")
local PLAYER = FindMetaTable("Player")



-- Create empty functions to prevent nil errors.
if !ENTITY.CPPIGetOwner then
    function ENTITY:CPPIGetOwner() end
    gProtect.EmptyFuncs["CPPIGetOwner"] = ENTITY.CPPIGetOwner
end

if !ENTITY.CPPISetOwner then
    function ENTITY:CPPISetOwner() end
end

local function overrideCPPI()
    ENTITY.oldCPPIGetOwner = ENTITY.oldCPPIGetOwner or (ENTITY.CPPIGetOwner != gProtect.EmptyFuncs["CPPIGetOwner"] and ENTITY.CPPIGetOwner)
    function ENTITY:CPPIGetOwner()
        local result = gProtect.GetOwner(self)
        
        if isstring(result) and isfunction(ENTITY.oldCPPIGetOwner) then result = self:oldCPPIGetOwner() end

        return SERVER and gProtect.ownershipCache[self] or (isstring(result) and nil or result), 200
    end

    function PLAYER:CPPIGetFriends()
        local friends_tbl = CLIENT and gProtect.BuddiesData or gProtect.TouchPermission
        local sid = self:SteamID()
        local found_friends = {}
        local result = {}

        if friends_tbl[sid] then
            for k, v in pairs(friends_tbl[sid]) do
                if !istable(v) then continue end
                for sid, v in pairs(v) do
                    found_friends[sid] = true
                end
            end
        end

        for k, v in pairs(found_friends) do
            table.insert(result, k)
        end
        
        return result
    end

    if SERVER then
        ENTITY.oldCPPISetOwner = ENTITY.oldCPPISetOwner or ENTITY.CPPISetOwner
        function ENTITY:CPPISetOwner(ply)
            if isfunction(ENTITY.oldCPPISetOwner) then
                self:oldCPPISetOwner(ply)
            end

            if !IsValid(ply) then return end
            gProtect.SetOwner(ply, self)
        end

        function ENTITY:CPPICanTool(ply, tool)            
            return gProtect.HandlePermissions(ply, self, "gmod_tool")
        end
    
        function ENTITY:CPPICanPhysgun(ply)
            return SERVER and gProtect.HandlePhysgunPermission(ply, self) or gProtect.HandlePermissions(ply, self, "weapon_physgun")
        end
    
        function ENTITY:CPPICanPickup(ply)
            return gProtect.HandlePermissions(ply, self, "weapon_physcannon")
        end
    
        function ENTITY:CPPICanPunt(ply)
            if cfg.enabled and (cfg.DisableGravityGunPunting or (IsValid(ent) and cfg.blockedEntities[ent:GetClass()])) then return false end

            return true
        end
    end
end

timer.Simple(3, function()
    overrideCPPI()
end)]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/sh_gprotect.lua",[=[
gProtect = gProtect or {}
gProtect.language = gProtect.language or {}

gProtect.PropClasses = {
	["prop_physics"] = true,
	["prop_physics_multiplayer"] = true,
	["prop_static"] = true
}

-- SUNSET PERF 26/10/2026 : CPPIGetOwner passe par ici pour chaque entite. Sans
-- proprietaire (gPOwner vide : portes, props de la map...) ou avec un proprietaire
-- deconnecte, l'original reparcourait tous les joueurs a CHAQUE appel. Les boucles
-- ents.GetAll() + CPPIGetOwner (FPP a la deconnexion, jail, police, AFK, ban)
-- faisaient ~5000 x 94 appels SteamID() : 85-103 ms de gel mesures en prod a
-- 94 joueurs. Une absence ne refait la table SteamID -> joueur qu'une fois par
-- tick (ou si un joueur est arrive entre-temps) ; meme resultat.
local cachedSID = {}
local iBuiltTick, iBuiltCount = -1, -1

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : gP:EntInfo (HUDPaint) 61 Ko/s. En visant une entite
-- sans proprietaire connecte (map, monde), la reconstruction tournait a chaque tick et creait 2 tables
-- (~6 Ko a 90 joueurs : la table SteamID -> joueur et la liste player.GetAll). La table est maintenant
-- videe sur place et les joueurs parcourus avec player.Iterator (meme liste, meme ordre) : meme contenu.
local function rebuildSIDs()
	for k in pairs(cachedSID) do cachedSID[k] = nil end
	for k,v in player.Iterator() do
		if !IsValid(v) then continue end
		local sid = v:SteamID()
		if !cachedSID[sid] then cachedSID[sid] = v end -- le premier trouve, comme l'original
	end
	iBuiltTick, iBuiltCount = engine.TickCount(), player.GetCount()
end

local function getBySteamID(sid)
	-- SUNSET PERF 21/12/2026 : sans proprietaire (carte, monde), rien a chercher : la table des joueurs
	-- etait refaite pour rien au premier appel de chaque tick.
	if sid == "" then return end
	if cachedSID[sid] and IsValid(cachedSID[sid]) then return cachedSID[sid] end
	if iBuiltTick == engine.TickCount() and iBuiltCount == player.GetCount() then return end

	rebuildSIDs()
	if cachedSID[sid] and IsValid(cachedSID[sid]) then return cachedSID[sid] end
end

gProtect.GetOwner = function(ent)
	if !IsValid(ent) then return end
	
	local result = ent.gPOwner or ""
	local foundply = getBySteamID(result)
	
	foundply = !isstring(foundply) and (IsValid(foundply) and foundply:IsPlayer() and foundply) or foundply

	return (foundply and foundply) or nil
end

gProtect.GetOwnerString = function(ent)
	return IsValid(ent) and ent.gPOwner or ""
end

gProtect.HasPermission = function(ply, perm)
	local usergroup, result = ply:GetUserGroup(), false

	if gProtect.config.Permissions[perm][usergroup] then return true end

	if CAMI and isfunction(CAMI.PlayerHasAccess) then
		if CAMI.PlayerHasAccess(ply, perm, function(cbResult)
			result = cbResult
		end) then
			return true
		end
	end

	return result
end

gProtect.HandlePermissions = function(ply, ent, permission)
	if (!IsValid(ent) and !ent:IsWorld()) or !IsValid(ply) or !ply:IsPlayer() then return false end

	local owner = gProtect.GetOwner(ent)
	local weapon = permission and permission or IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() or "weapon_physgun"
	local ownsid = isstring(owner) and owner or IsValid(owner) and owner:SteamID() or ""

	if gProtect.IsBuddyWithOwner(ent, ply, weapon) then
		return true
	end
	
	if ent:IsWorld() then return nil end

	if gProtect.TouchPermission then
		local touchtbl = (owner and IsValid(owner) and owner:IsPlayer()) and (gProtect.PropClasses[ent:GetClass()] and gProtect.TouchPermission["targetPlayerOwnedProps"] or gProtect.TouchPermission["targetPlayerOwned"]) or gProtect.TouchPermission["targetWorld"]

		if touchtbl and touchtbl[weapon] then
			touchtbl = touchtbl[weapon]
		end

		if !touchtbl then return false end

		if touchtbl and touchtbl["*"] or touchtbl[ply:GetUserGroup()] then return true end
	end
	
	return false, true
end

gProtect.IsBuddyWithOwner = function(ent, ply, permission)
    local owner = gProtect.GetOwner(ent)

    if !owner then return false end

    if ply == owner then return true end

    local ownsid = isstring(owner) and owner or IsValid(owner) and owner:SteamID()

    if !ownsid then return false end
    
    if gProtect.TouchPermission[ownsid] and gProtect.TouchPermission[ownsid][permission] and istable(gProtect.TouchPermission[ownsid][permission]) and gProtect.TouchPermission[ownsid][permission][ply:SteamID()] then
        return true
    end
end

local cfg = SERVER and gProtect.getConfig(nil, "physgunsettings") or {}

hook.Add("PhysgunPickup", "gP:PhysgunPickupLogic", function(ply, ent, norun)
	if SERVER and !cfg.enabled then return nil end
	if TCF and TCF.Config and ent:GetClass() == "cocaine_cooking_pot" and IsValid( ent:GetParent() ) then return nil end --- Compatibilty with the cocaine factory.

	if ent:IsPlayer() then return nil end

	if SERVER then
		local servercheck = gProtect.HandlePhysgunPermission(ply, ent)
		if isbool(servercheck) then
			local result = false
		
			if servercheck then result = nil end

			return result
		end
	end
	
	return gProtect.HandlePermissions(ply, ent, "weapon_physgun")
end )

hook.Add("gP:ConfigUpdated", "gP:UpdatePhysgunSH", function(updated)
	if updated ~= "physgunsettings" or CLIENT then return end
	cfg = gProtect.getConfig(nil, "physgunsettings")
end)

local function registerPerm(name)
	if CAMI and isfunction(CAMI.RegisterPrivilege) then CAMI.RegisterPrivilege({Name = name, hasAccess = false, callback = function() end}) end
end

registerPerm("gProtect_Settings")
registerPerm("gProtect_StaffNotifications")
registerPerm("gProtect_DashboardAccess")]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/sh_gprotect_baseconfig.lua",[=[
------------------------------------------------------                                   
-- NO NOT TOUCH ANYTHING IN HERE!!!!!!!!!                                                  
------------------------------------------------------                  
                  
gProtect = gProtect or {}                        
gProtect.config = gProtect.config or {}
gProtect.config.modules = gProtect.config.modules or {}

gProtect.config.modules.general = {
	["blacklist"] = {                   
		["prop_physics"] = true,
		["prop_physics_multiplayer"] = true
	},
	["remDiscPlyEnt"] = 120,
	["remDiscPlyEntSpecific"] = {},
	["remOutOfBounds"] = 120,
	["remOutOfBoundsWhitelist"] = {},
	["protectedFrozenEnts"] = {
		["prop_physics"] = true,
		["prop_physics_multiplayer"] = true
	},
	["protectedFrozenGroup"] = COLLISION_GROUP_NONE -- FIX: plus de groupe "debris" (faisait clignoter le nocollide quand un joueur se tient sur un prop gele). Applique en dur dans sv_gprotect.lua de toute facon.
}

gProtect.config.modules.ghosting = {
	["enabled"] = true,
	["ghostColor"] = Color(66, 135, 40, 120),
	["antiObscuring"] = {["player"] = true},
	["obscureOffset"] = 10,
	["entities"] = {},
	["onPhysgun"] = true,
	["forceUnfrozen"] = false,
	["forceUnfrozenEntities"] = {["prop_physics"] = true},
	["useBlacklist"] = true,
	["enableMotion"] = false,
}

gProtect.config.modules.damage = {
	["enabled"] = true,
	["useBlacklist"] = true,
	["vehiclePlayerDamage"] = false,
	["blacklistedEntPlayerDamage"] = true,
	["worldPlayerDamage"] = true,
	["entities"] = {},
	["immortalEntities"] = {},
	["bypassGroups"] = {},
	["canDamageWorldEntities"] = {["*"] = true}
}

gProtect.config.modules.anticollide = {
	["enabled"] = true,
	["notifyStaff"] = true,
	["protectDarkRPEntities"] = 1,
	["DRPentitiesThreshold"] = 125,
	["DRPentitiesException"] = 1,
	["protectSpawnedEntities"] = 1,
	["entitiesThreshold"] = 75,
	["entitiesException"] = 1,
	["protectSpawnedProps"] = 3,
	["propsThreshold"] = 45,
	["propsException"] = 1,
	["playerPropAction"] = 4,
	["playerPropThreshold"] = 500,
	["specificEntities"] = {},
	["squaredPhysicsMaxSize"] = 0,
	["squaredPhysicsEnts"] = {}
}

gProtect.config.modules.spamprotection = {
	["enabled"] = true,
	["threshold"] = 3,
	["delay"] = 1,
	["action"] = 1,
	["notifyStaff"] = true,
	["protectProps"] = true,
	["protectEntities"] = true
}

gProtect.config.modules.spawnrestriction = {
	["enabled"] = true,

	["propSpawnPermission"] = {["*"] = true},
	["SENTSpawnPermission"] = {["owner"] = true, ["superadmin"] = true},
	["SWEPSpawnPermission"] = {["owner"] = true, ["superadmin"] = true},
	["vehicleSpawnPermission"] = {["owner"] = true, ["superadmin"] = true},
	["NPCSpawnPermission"] = {["owner"] = true, ["superadmin"] = true},
	["ragdollSpawnPermission"] = {["owner"] = true, ["superadmin"] = true},
	["effectSpawnPermission"] = {["owner"] = true, ["superadmin"] = true},
	["blockedEntities"] = {},
	["blockedModels"] = {},
	["blockedModelsisBlacklist"] = true,
	["blockedModelsVehicleBypass"] = true,
	["blockedEntitiesIsBlacklist"] = true,
	["bypassGroups"] = {["owner"] = true, ["superadmin"] = true},
	["maxPropModelComplexity"] = 10,
	["maxModelSize"] = 3000
}

gProtect.config.modules.toolgunsettings = {
	["enabled"] = true,            
	["targetWorld"] = {},
	["targetPlayerOwned"] =  {},     
	["targetPlayerOwnedProps"] = {},
	["targetVehiclePermission"] = {["superadmin"] = true},
	["restrictTools"] = {["rope"] = true},
	["groupToolRestrictions"] = {             
		["superadmin"] = {
			isBlacklist = true,
			list = {}
		}
	},
	["bypassGroups"] = {["owner"] = true, ["superadmin"] = true},
	["entityTargetability"] = {
		isBlacklist = true,
		list = {["sammyservers_textscreen"] = true, ["player"] = true},
	},
	["bypassTargetabilityTools"] = {["remover"] = true},
	["bypassTargetabilityGroups"] = {["owner"] = true, ["superadmin"] = true},
	["antiSpam"] = {}
}

gProtect.config.modules.physgunsettings = {                    
	["enabled"] = true,
	["targetWorld"] = {},
	["targetPlayerOwned"] = {},
	["targetPlayerOwnedProps"] = {},
	["DisableReloadUnfreeze"] = true,          
	["PickupVehiclePermission"] = {["superadmin"] = true},
	["StopMotionOnDrop"] = true,
	["blockMultiplePhysgunning"] = true,
	["maxDropObstructs"] = 3,               
	["maxDropObstructsAction"] = 1,
	["preventPropClimbing"] = true,
	["preventPropClimbingThreshold"] = 5,
	["preventPropClimbingAction"] = 1,
	["blockedEntities"] = {},
	["bypassGroups"] = {}
}

gProtect.config.modules.gravitygunsettings = {                   
	["enabled"] = true,
	["targetWorld"] = {["*"] = true},
	["targetPlayerOwned"] = {["*"] = true},
	["targetPlayerOwnedProps"] = {["*"] = true},
	["DisableGravityGunPunting"] = true,
	["blockedEntities"] = {},
	["bypassGroups"] = {}
}

gProtect.config.modules.canpropertysettings = {
	["enabled"] = true,
	["targetWorld"] = {},
	["targetPlayerOwned"] = {},
	["targetPlayerOwnedProps"] = {},
	["blockedProperties"] = {},
	["blockedPropertiesisBlacklist"] = true,
	["blockedEntities"] = {},
	["bypassGroups"] = {["owner"] = true, ["superadmin"] = true}
}

gProtect.config.modules.canusesettings = {
	["enabled"] = true,
	["targetWorld"] = {["*"] = true},
	["targetPlayerOwned"] = {["*"] = true},
	["targetPlayerOwnedProps"] = {["*"] = true},
	["blockedEntities"] = {},
	["blockedEntitiesisBlacklist"] = true,
	["bypassGroups"] = {["owner"] = true, ["superadmin"] = true}
}

gProtect.config.modules.advdupe2 = {
	["enabled"] = true,
	["notifyStaff"] = true,
	["PreventRopes"] = 1,
	["PreventScaling"] = 1,
	["PreventNoGravity"] = 1,
	["PreventTrail"] = 1,
	["PreventUnreasonableValues"] = true,
	["PreventUnfreezeAll"] = true,
 	["BlacklistedCollisionGroups"] = {[COLLISION_GROUP_IN_VEHICLE] = true, [COLLISION_GROUP_PROJECTILE] = true},
	["WhitelistedConstraints"] = {
		["weld"] = true
	},
	["whitelistedClasses"] = {["gmod_button"] = true},
	["DelayBetweenUse"] = 2
}

gProtect.config.modules.miscs = {
	["enabled"] = true,
	["ClearDecals"] = 120,
	["blacklistedFadingDoorMats_punishment"] = 1,
	["blacklistedFadingDoorMats"] = {["pp/copy"] = true, ["dev/upscale"] = true},
	["FadingDoorLag"] = true,
	["DisableMotion"] = false,
	["DisableMotionEntities"] = {["prop_physics"] = true},
	["freezeOnSpawn"] = true,
	["preventFadingDoorAbuse"] = true,
	["precisionMoveFix"] = true,
	["preventSpawnNearbyPlayer"] = 10,
	["DRPEntForceOwnership"] = {},
	["DRPMaxObstructsOnPurchaseEnts"] = 3,
	["DRPObstructsFilter"] = 1
}

------------------------------------------------------           
-- NO NOT TOUCH ANYTHING IN HERE!!!!!!!!!                                                  
------------------------------------------------------76561197987428962]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/sh_gprotect_config.lua",[=[
gProtect = gProtect or {}
gProtect.config = gProtect.config or {}

gProtect.config.Prefix = "[gProtect] "

gProtect.config.FrameSize = {x = 720, y = 530}

gProtect.config.SelectedLanguage = "en"

gProtect.config.StorageType = "sql_local" -- (sql_local, mysql)

gProtect.config.EnableOwnershipHUD = true

gProtect.config.IgnoreEntitiesHUD = { -- Entities in this list will be ignored by the ray used for the ownership HUD.
	["mg_viewmodel"] = true,
}

gProtect.config.DisableOwnershipRayDetection = false -- Enable this if you dont have fading doors and such to slightly improve performance.

gProtect.config.DisableBuddySystem = false

gProtect.config.HideToolsInSpawnMenu = true -- Enable this to hide tools and categories if you dont have permission to use them

gProtect.config.Permissions = {
	["gProtect_Settings"] = { -- This is for modifying the values in gProtect
		["owner"] = true,
		["superadmin"] = true
	},
	["gProtect_StaffNotifications"] = { -- These groups will receive notifications from detections
		["superadmin"] = true,
		["gerant"] = true,
		["admin"] = true,
		["modo"] = true
	},
	["gProtect_DashboardAccess"] = { -- These groups will be able to open the gProtect menu
		["owner"] = true,
		["superadmin"] = true
	}
}]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/sh_gprotect_operators.lua",[=[
gProtect = gProtect or {config = {}}
gProtect.config = gProtect.config or {}

gProtect.config.ModuleCoordination = {
	["general"] = -3,
	["ghosting"] = 2,
	["damage"] = 3,
	["anticollide"] = 4,
	["spamprotection"] = 5,
	["spawnrestriction"] = 6,
	["toolgunsettings"] = 7,
	["physgunsettings"] = 8,
	["gravitygunsettings"] = 9,
	["canpropertysettings"] = 10,
	["canusesettings"] = 11,
	["advdupe2"] = 12,
	["miscs"] = 13
}

gProtect.config.ModuleShouldDisplay = {
	["advdupe2"] = function()
		if !AdvDupe2 then return false end
	end,
}

gProtect.config.sortOrders = {
	["general"] = {
		["blacklist"] = 0,
		["remDiscPlyEnt"] = 2,
		["remDiscPlyEntSpecific"] = 3,
		["remOutOfBounds"] = 4,
		["remOutOfBoundsWhitelist"] = 5,
		["protectedFrozenEnts"] = 6,
		["protectedFrozenGroup"] = 7
	},

	["ghosting"] = {
		["enabled"] = 1,
		["ghostColor"] = 2,
		["antiObscuring"] = 3,
		["obscureOffset"] = 4,
		["onPhysgun"] = 5,
		["useBlacklist"] = 6,
		["entities"] = 7,
		["forceUnfrozen"] = 8,
		["forceUnfrozenEntities"] = 9,
		["enableMotion"] = 10
	},

	["damage"] = {
		["enabled"] = 1,
		["useBlacklist"] = 2,
		["entities"] = 3,
		["blacklistedEntPlayerDamage"] = 4,
		["vehiclePlayerDamage"] = 5,
		["worldPlayerDamage"] = 6,
		["immortalEntities"] = 7,
		["bypassGroups"] = 8,
		["canDamageWorldEntities"] = 9
	},

	["anticollide"] = {
		["enabled"] = 1,
		["notifyStaff"] = 2,
		["protectDarkRPEntities"] = 3,
		["DRPentitiesThreshold"] = 4,
		["DRPentitiesException"] = 5,
		["protectSpawnedEntities"] = 6,
		["entitiesThreshold"] = 7,
		["entitiesException"] = 8,
		["protectSpawnedProps"] = 9,
		["propsThreshold"] = 10,
		["propsException"] = 11,
		["playerPropAction"] = 12,
		["playerPropThreshold"] = 13,
		["useBlacklist"] = 14,
		["ghostEntities"] = 15,
		["specificEntities"] = 16,
		["squaredPhysicsMaxSize"] = 17,
		["squaredPhysicsEnts"] = 18
	},

	["spamprotection"] = {
		["enabled"] = 1,
		["threshold"] = 2,
		["delay"] = 3,
		["action"] = 4,
		["notifyStaff"] = 5,
		["protectProps"] = 6,
		["protectEntities"] = 7,
	},

	["spawnrestriction"] = {
		["enabled"] = 1,
		["propSpawnPermission"] = 2,
		["SENTSpawnPermission"] = 3,
		["SWEPSpawnPermission"] = 4,
		["vehicleSpawnPermission"] = 5,
		["NPCSpawnPermission"] = 6,
		["ragdollSpawnPermission"] = 7,
		["effectSpawnPermission"] = 8,
		["blockedEntities"] = 9,
		["blockedEntitiesIsBlacklist"] = 10,
		["blockedModels"] = 11,
		["blockedModelsisBlacklist"] = 12,
		["blockedModelsVehicleBypass"] = 13,
		["bypassGroups"] = 14,
		["maxPropModelComplexity"] = 15,
		["maxModelSize"] = 16
	},

	["toolgunsettings"] = {
		["enabled"] = 1,
		["targetWorld"] = 2,
		["targetPlayerOwned"] = 3,
		["targetPlayerOwnedProps"] = 4,
		["targetVehiclePermission"] = 5,
		["restrictTools"] = 6,
		["groupToolRestrictions"] = 7,
		["bypassGroups"] = 8,
		["entityTargetability"] = 9,
		["bypassTargetabilityTools"] = 10,
		["bypassTargetabilityGroups"] = 11,
		["antiSpam"] = 12
	},

	["physgunsettings"] = {
		["enabled"] = 1,
		["targetWorld"] = 2,
		["targetPlayerOwned"] = 3,
		["targetPlayerOwnedProps"] = 4,
		["DisableReloadUnfreeze"] = 5,
		["PickupVehiclePermission"] = 6,
		["StopMotionOnDrop"] = 7,
		["blockMultiplePhysgunning"] = 8,
		["maxDropObstructs"] = 9,
		["maxDropObstructsAction"] = 10,
		["preventPropClimbing"] = 11,
		["preventPropClimbingThreshold"] = 12,
		["preventPropClimbingAction"] = 13,
		["blockedEntities"] = 14,
		["bypassGroups"] = 15
	},

	["gravitygunsettings"] = {
		["enabled"] = 1,
		["targetWorld"] = 2,
		["targetPlayerOwned"] = 3,
		["targetPlayerOwnedProps"] = 4,
		["DisableGravityGunPunting"] = 5,
		["blockedEntities"] = 6,
		["bypassGroups"] = 7
	},

	["canpropertysettings"] = {
		["enabled"] = 1,
		["targetWorld"] = 2,
		["targetPlayerOwned"] = 3,
		["targetPlayerOwnedProps"] = 4,
		["blockedProperties"] = 5,
		["blockedPropertiesisBlacklist"] = 6,
		["blockedEntities"] = 7,
		["bypassGroups"] = 8
	},

	["canusesettings"] = {
		["enabled"] = 1,
		["targetWorld"] = 2,
		["targetPlayerOwned"] = 3,
		["targetPlayerOwnedProps"] = 4,
		["blockedEntities"] = 5,
		["blockedEntitiesisBlacklist"] = 6,
		["bypassGroups"] = 7
	},

	["advdupe2"] = {
		["enabled"] = 1,
		["notifyStaff"] = 2,
		["PreventRopes"] = 3,
		["PreventScaling"] = 4,
		["PreventNoGravity"] = 5,
		["PreventTrail"] = 6,
		["PreventUnreasonableValues"] = 7,
		["PreventUnfreezeAll"] = 8,
		["BlacklistedCollisionGroups"] = 9,
		["WhitelistedConstraints"] = 10,
		["whitelistedClasses"] = 11,
		["DelayBetweenUse"] = 12
	},

	["miscs"] = {
		["enabled"] = 1,
		["ClearDecals"] = 2,
		["blacklistedFadingDoorMats_punishment"] = 3,
		["blacklistedFadingDoorMats"] = 4,
		["FadingDoorLag"] = 5,
		["DisableReloadUnfreeze"] = 6,
		["DisableMotion"] = 7,
		["DisableMotionEntities"] = 8,
		["DisableGravityGunPunting"] = 9,
		["freezeOnSpawn"] = 10,
		["preventFadingDoorAbuse"] = 11,
		["precisionMoveFix"] = 12,
		["preventSpawnNearbyPlayer"] = 13,
		["DRPEntForceOwnership"] = 14,
		["DRPMaxObstructsOnPurchaseEnts"] = 15,
		["DRPObstructsFilter"] = 16
	}
}

local function getEntitiesList()
	local tbl = {
		["prop_physics"] = true,
		["prop_physics_multiplayer"] = true,
		["prop_vehicle_jeep"] = true
	}

	for k,v in pairs(scripted_ents.GetList()) do
		tbl[v.ClassName or k] = true
	end
	
	return tbl
end

local function getUsergroups()
	local tbl = {}

	if CAMI and CAMI.GetUsergroups then for k,v in pairs(CAMI.GetUsergroups()) do tbl[k] = true end end

	return tbl
end

local function getTools()
	local tbl = {}

	for k,v in pairs(spawnmenu.GetTools()) do
		for i,z in pairs(v.Items) do
			for key, data in pairs(z) do
				if istable(data) and data.ItemName then
					if data.ItemName ~= string.lower(data.ItemName) then continue end
					tbl[data.ItemName] = true
				end
			end
		end
	end
	
	return tbl
end

local function getProperties()
	local tbl = {
		["ignite"] = true,
		["remover"] = true,
		["collision"] = true
	}

	module( "properties", package.seeall )
	
	for k,v in pairs(List) do tbl[k] = true end

	return tbl
end

gProtect.config.valueRules = { --- This is because the tableviewer is modular and coded to be as efficient as possible hence its structure.76561197987428987
	["general"] = {
		["blacklist"] = {tableAlternatives = getEntitiesList},
		["notifyType"] = {intLimit = {min = 0, max = 2}},
		["remDiscPlyEnt"] = {intLimit = {min = -1, max = 999}},
		["remDiscPlyEntSpecific"] = {customTable = "int", tableAlternatives = getEntitiesList},
		["remOutOfBounds"] = {intLimit = {min = -1, max = 999}},
		["remOutOfBoundsWhitelist"] = {tableAlternatives = getEntitiesList},
		["protectedFrozenEnts"] = {tableAlternatives = getEntitiesList},
	},
	["ghosting"] = {
		["entities"] = {tableAlternatives = getEntitiesList},
		["forceUnfrozenEntities"] = {tableAlternatives = getEntitiesList},
		["antiObscuring"] = {tableAlternatives = getEntitiesList},
		["obscureOffset"] = {intLimit = {min = 0, max = 300}},
	},
	["damage"] = {
		["entities"] = {tableAlternatives = getEntitiesList},
		["immortalEntities"] = {tableAlternatives = getEntitiesList},
		["bypassGroups"] = {tableAlternatives = getUsergroups},
		["canDamageWorldEntities"] = {tableAlternatives = getUsergroups},
	},
	["anticollide"] = {
		["ghostEntities"] = {tableAlternatives = getEntitiesList},
		["threshold"] = {intLimit = {min = 0, max = 100000}},
		["delay"] = {intLimit = {min = 0, max = 30}},
		["action"] = {intLimit = {min = 1, max = 3}},
		["exception"] = {intLimit = {min = 0, max = 2}},
		["protectDarkRPEntities"] = {intLimit = {min = 0, max = 4}},
		["protectSpawnedEntities"] = {intLimit = {min = 0, max = 3}},
		["protectSpawnedProps"] = {intLimit = {min = 0, max = 4}},
		["specificEntities"] = {customTable = "int", tableAlternatives = getEntitiesList},
		["squaredPhysicsEnts"] = {tableAlternatives = getEntitiesList},
		["playerPropAction"] = {intLimit = {min = 0, max = 4}},
	},
	["spamprotection"] = {
		["threshold"] = {intLimit = {min = 0, max = 100000}},
		["delay"] = {intLimit = {min = 0, max = 30}},
		["action"] = {intLimit = {min = 0, max = 2}}
 	},
	["spawnrestriction"] = {
		["blockedEntities"] = {tableAlternatives = getEntitiesList},
		["bypassGroups"] = {tableAlternatives = getUsergroups},
		["propSpawnPermission"] = {tableAlternatives = getUsergroups},
		["SENTSpawnPermission"] = {tableAlternatives = getUsergroups},
		["SWEPSpawnPermission"] = {tableAlternatives = getUsergroups},
		["vehicleSpawnPermission"] = {tableAlternatives = getUsergroups},
		["NPCSpawnPermission"] = {tableAlternatives = getUsergroups},
		["ragdollSpawnPermission"] = {tableAlternatives = getUsergroups},
		["effectSpawnPermission"] = {tableAlternatives = getUsergroups},
		["maxPropModelComplexity"] = {intLimit = {min = 0, max = 100}},
		["maxModelSize"] = {intLimit = {min = 0, max = 100000}}
	},
	["toolgunsettings"] = {
		["restrictTools"] = {tableAlternatives = getTools},
		["groupToolRestrictions"] = {addRules = {list = {}, isBlacklist = true}, toggleableValue = "isBlacklist", tableDeletable = true, undeleteableTable = "list", tableAlternatives = getTools},
		["bypassGroups"] = {tableAlternatives = getUsergroups},
		["entityTargetability"] = {tableAlternatives = getEntitiesList, toggleableValue = "isBlacklist", onlymodifytable = true},
		["targetWorld"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwned"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwnedProps"] = {tableAlternatives = getUsergroups},
		["targetVehiclePermission"] = {tableAlternatives = getUsergroups},
		["blockedEntities"] = {tableAlternatives = getEntitiesList},
		["bypassTargetabilityTools"] = {tableAlternatives = getTools},
		["bypassTargetabilityGroups"] = {tableAlternatives = getUsergroups},
		["antiSpam"] = {customTable = "int", tableAlternatives = getTools},

	},
	["physgunsettings"] = {
		["targetWorld"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwned"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwnedProps"] = {tableAlternatives = getUsergroups},
		["maxDropObstructs"] = {intLimit = {min = 0, max = 10000}},
		["maxDropObstructsAction"] = {intLimit = {min = 1, max = 3}},
		["preventPropClimbingThreshold"] = {intLimit = {min = 1, max = 30}},
		["preventPropClimbingAction"] = {intLimit = {min = 1, max = 2}},
		["blockedEntities"] = {tableAlternatives = getEntitiesList},
		["bypassGroups"] = {tableAlternatives = getUsergroups},
		["PickupVehiclePermission"] = {tableAlternatives = getUsergroups}
	},
	["gravitygunsettings"] = {
		["targetWorld"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwned"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwnedProps"] = {tableAlternatives = getUsergroups},
		["blockedEntities"] = {tableAlternatives = getEntitiesList},
		["bypassGroups"] = {tableAlternatives = getUsergroups}
	},
	["canpropertysettings"] = {
		["blockedProperties"] = {tableAlternatives = getProperties},
		["targetWorld"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwned"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwnedProps"] = {tableAlternatives = getUsergroups},
		["bypassGroups"] = {tableAlternatives = getUsergroups},
		["blockedEntities"] = {tableAlternatives = getEntitiesList}
	},
	["canusesettings"] = {
		["targetWorld"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwned"] = {tableAlternatives = getUsergroups},
		["targetPlayerOwnedProps"] = {tableAlternatives = getUsergroups},
		["blockedEntities"] = {tableAlternatives = getEntitiesList},
		["bypassGroups"] = {tableAlternatives = getUsergroups}
	},
	["advdupe2"] = {
		["WhitelistedConstraints"] = {tableAlternatives = {["weld"] = true, ["rope"] = true, ["axis"] = true, ["ballsocket"] = true, ["elastic"] = true, ["hydraulic"] = true, ["motor"] = true, ["muscle"] = true, ["pulley"] = true, ["slider"] = true, ["winch"] = true}},
		["PreventRopes"] = {intLimit = {min = 0, max = 2}},
		["PreventScaling"] = {intLimit = {min = 0, max = 2}},
		["PreventNoGravity"] =  {intLimit = {min = 0, max = 2}},
		["PreventTrail"] =  {intLimit = {min = 0, max = 2}},
		["whitelistedClasses"] = {tableAlternatives = getEntitiesList},
	},

	["miscs"] = {
		["ClearDecals"] = {intLimit = {min = 0, max = 1200}},
		["NoBlackoutGlitch"] = {intLimit = {min = 0, max = 3}},
		["DRPEntForceOwnership"] = {tableAlternatives = getEntitiesList},
		["DisableMotionEntities"] = {tableAlternatives = getEntitiesList},
	}
}]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/sh_util.lua",[=[
gProtect.returnStatements = function(fallback, bad, ...)
    local args = {...}

    for k, v in pairs(args) do
        if isfunction(v) then v = v() end
        if v == bad then return bad end
    end

    return fallback
end
]=])
A("addons/gms_police/lua/","darkrp_modules/realistic_police/sh_police.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

if Realistic_Police.DefaultJob then 
	TEAM_CAMERAREPAIRER = DarkRP.createJob("Réparateur de caméra", {
		color =  Color(252, 133, 0),
		model = {"models/player/odessa.mdl"},
		description = [[Réparez les caméras de surveillance de la police.
Une caméra casse quand on lui tire dessus, et des pannes surviennent aussi au hasard.
Les caméras cassées apparaissent sur votre écran : rejoignez-les et faites clic gauche dessus avec l'outil de réparation.
Vous restez immobile 10 secondes, puis touchez 200€ par caméra.
Changer d'arme annule la réparation.]],
		weapons = {"weapon_rpt_wrench"},
		command = "camerarepairer",
		max = 2,
		salary = 45,
		admin = 0,
		vote = false,
		hasLicense = false
	})
end ]=])
A("addons/gms_police/lua/","realistic_police/client/cl_rpt_camera.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

net.Receive("RealisticPolice:SecurityCamera", function()
    local RPTListCamera = net.ReadTable() or {}
    if not IsValid(RPTCFrame) then Realistic_Police.OpenCamera(RPTListCamera) end 
end ) 

function Realistic_Police.Camera()
    net.Start("RealisticPolice:SecurityCamera")
    net.SendToServer()
end 

function Realistic_Police.OpenCamera(RPTListCamera)
    local RpRespX, RpRespY = ScrW(), ScrH()

    local RPTValue = 0
    local RPTTarget = 300
    local speed = 10
    local RPTId = 1 

    if IsValid(RPTCFrame) then RPTCFrame:Remove() end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c
    
    RPTCFrame = vgui.Create("DFrame", RPTFrame)
	RPTCFrame:SetSize(RpRespX*0.682, RpRespY*0.675)
    RPTCFrame:SetPos(RpRespX*0.1569, RpRespY*0.153)
	RPTCFrame:ShowCloseButton(false)
	RPTCFrame:SetDraggable(true)
	RPTCFrame:SetTitle("")
    RPTCFrame:SetScreenLock( true )
    RPTCFrame.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime( ), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w*0.708, h*0.72 )

        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( 0, 0, w*0.708, h*0.053 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5

        surface.SetDrawColor( Realistic_Police.Colors["black15200"] )
        surface.DrawOutlinedRect( 0, 0, w*0.708, h*0.72 )

        draw.DrawText(Realistic_Police.GetSentence("cameraCenter"), "rpt_font_7", RpRespX*0.003, RpRespY*0.0038, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
    end 
    function RPTCFrame:OnMousePressed()
        RPTCFrame:RequestFocus()
        local screenX, screenY = self:LocalToScreen( 0, 0 )
        if ( self.m_bSizable && gui.MouseX() > ( screenX + self:GetWide() - 20 ) && gui.MouseY() > ( screenY + self:GetTall() - 20 ) ) then
            self.Sizing = { gui.MouseX() - self:GetWide(), gui.MouseY() - self:GetTall() }
            self:MouseCapture( true )
            return
        end
        if ( self:GetDraggable() && gui.MouseY() < ( screenY + 24 ) ) then
            self.Dragging = { gui.MouseX() - self.x, gui.MouseY() - self.y }
            self:MouseCapture( true )
            return
        end
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 824e54f557a929d58164cd0e8660903c2add566e6db5c7cee888a78be008582c

    local RPTScroll = vgui.Create("DScrollPanel", RPTCFrame)
    RPTScroll:SetSize(RpRespX*0.12, RpRespY*0.44)
    RPTScroll:SetPos(RpRespX*0.003, RpRespY*0.04)
    RPTScroll.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["black15"] )
        surface.DrawRect( 0, 0, w, h )

        surface.SetDrawColor( Realistic_Police.Colors["gray60"] )
        surface.DrawOutlinedRect( 0, 0, w, h )
    end 
    local sbar = RPTScroll:GetVBar()
    sbar:SetSize(0,0)

    local DPanel = vgui.Create("DPanel", RPTCFrame)
    DPanel:SetSize(RpRespX*0.355, RpRespY*0.44)
    DPanel:SetPos(RpRespX*0.125, RpRespY*0.04)
    DPanel.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["black15"] )
        surface.DrawRect( 0, 0, w, h )

        surface.SetDrawColor( Realistic_Police.Colors["gray60"] )
        surface.DrawOutlinedRect( 0, 0, w, h )
        draw.DrawText(Realistic_Police.GetSentence("cameraSecurityOfCity"), "rpt_font_7", RpRespX*0.01, RpRespY*0.014, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
    end 

    timer.Simple(0.2, function()
        local DScroll2 = vgui.Create("DScrollPanel", DPanel)
        DScroll2:SetSize(RpRespX*0.335, RpRespY*0.37)
        DScroll2:SetPos(RpRespX*0.01, RpRespY*0.055)
        DScroll2.Paint = function(self,w,h)  
            surface.SetDrawColor( Realistic_Police.Colors["black49"] )
            surface.DrawRect( 0, 0, w, h )

            local x,y = self:LocalToScreen(0, 0)
            if #RPTListCamera != 0 then 
                local pos, ang = RPTListCamera[RPTId]:GetBonePosition(2)
                if pos == RPTListCamera[RPTId]:GetPos() then
                    pos = RPTListCamera[RPTId]:GetBoneMatrix(2):GetTranslation()
                end
                local VectorBone = pos
                local Angles = ang  

                if isangle(ang) then 
                    Angles:RotateAroundAxis(Angles:Up(), -90)
                    Angles:RotateAroundAxis(Angles:Forward(), -270)
                    Angles:RotateAroundAxis(Angles:Right(), 90)
                else 
                    Angles = RPTListCamera[RPTId]:GetAngles()
                    Angles:RotateAroundAxis(Angles:Up(), -90)
                end 

                local Pos = RPTListCamera[RPTId]:GetPos() 
                Pos = Pos + Angles:Forward() * 25 + Angles:Up() * 10

                if not RPTListCamera[RPTId]:GetRptCam() then 
                    render.RenderView( {
                        origin = Pos,
                        angles = Angles,
                        x = x + 7.5, y = y + 7.5,
                        w = w - 15, h = h - 15
                    } )
                    if IsValid(DPanelBroke) then 
                        DPanelBroke:Remove()
                    end 
                else 
                    if not IsValid(DPanelBroke) then 
                        DPanelBroke = vgui.Create("DPanel", DScroll2)
                        DPanelBroke:SetSize(RpRespX*0.335, RpRespY*0.37)
                        DPanelBroke:SetPos(0, 0)
                        DPanelBroke.Paint = function(self,w,h)
                            surface.SetDrawColor( Realistic_Police.Colors["black20"] )
                            surface.DrawRect( 0, 0, w, h )

                            draw.SimpleText(Realistic_Police.GetSentence("noSignal"), "rpt_font_12", DPanelBroke:GetWide()/2, DPanelBroke:GetTall()/2.5, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                            draw.SimpleText(Realistic_Police.GetSentence("connectionProblem"), "rpt_font_13", DPanelBroke:GetWide()/2, DPanelBroke:GetTall()/1.8, Realistic_Police.Colors["red"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end 
                    end 
                end 
            end 
        end 
        
        local sbar = DScroll2:GetVBar()
        sbar:SetSize(10,0)
        function sbar.btnUp:Paint() end
        function sbar.btnDown:Paint() end
        function sbar:Paint(w, h)
            surface.SetDrawColor( Realistic_Police.Colors["black100"] )
            surface.DrawRect( 0, 0, w, h )
        end
        function sbar.btnGrip:Paint(w, h)
            surface.SetDrawColor( Realistic_Police.Colors["gray50"] )
            surface.DrawRect( 0, 0, w, h )
        end
        if istable(RPTListCamera) then 
            for k,v in pairs(RPTListCamera) do 
                local DButton1 = vgui.Create("DButton", RPTScroll)
                DButton1:SetSize(0,RpRespY*0.05)
                if isstring(v:GetNWString("rpt_name_camera")) && #v:GetNWString("rpt_name_camera") > 1 then 
                    DButton1:SetText(v:GetNWString("rpt_name_camera"))
                else 
                    DButton1:SetText("Camera "..k)
                end 
                DButton1:SetFont("rpt_font_7")
                DButton1:SetTextColor(Realistic_Police.Colors["white"])
                DButton1:Dock(TOP)
                DButton1:DockMargin(0,5,0,0)
                DButton1.Paint = function(self,w,h) 
                    if self:IsHovered() then 
                        surface.SetDrawColor( Realistic_Police.Colors["black25200"] )
                        surface.DrawRect( 5, 0, w-10, h )
                    else 
                        surface.SetDrawColor( Realistic_Police.Colors["black25"] )
                        surface.DrawRect( 5, 0, w-10, h )
                    end 
                end 
                DButton1.DoClick = function()
                    RPTId = k
                    net.Start("RealisticPolice:SecurityCamera")
                        net.WriteString("ShowCamera")
                        net.WriteEntity(RPTListCamera[RPTId])
                    net.SendToServer()
                    Realistic_Police.Clic()
                end  
            end 
        end

        local DButtonLeft = vgui.Create("DButton", DScroll2)
        DButtonLeft:SetSize(RpRespX*0.03, DScroll2:GetTall()*0.96)
        DButtonLeft:SetPos(RpRespX*0.001, RpRespY*0.008)
        DButtonLeft:SetText("〈")
        DButtonLeft:SetFont("rpt_font_13")
        DButtonLeft:SetTextColor(Realistic_Police.Colors["white200"])
        DButtonLeft.Paint = function(self,w,h)
            surface.SetDrawColor( Realistic_Police.Colors["black2510"] )
            surface.DrawRect( 5, 0, w-10, h )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c
            
            if IsValid(RPTListCamera[RPTId]) then 
                if not self:IsHovered() then 
                    if #RPTListCamera != 0 then 
                        if IsValid(RPTListCamera[RPTId]) then 
                            if RPTListCamera[RPTId]:GetRptRotate() != "nil" && RPTListCamera[RPTId]:GetRptRotate()  != "Right" then 
                                if input.IsMouseDown( MOUSE_LEFT ) then 
                                    net.Start("RealisticPolice:SecurityCamera")
                                        net.WriteString("RotateCamera")
                                        net.WriteEntity(RPTListCamera[RPTId])
                                        net.WriteString("nil")
                                    net.SendToServer()
                                end 
                            end 
                        end 
                    end 
                end 
            end 
        end
        DButtonLeft.OnMousePressed = function()
            if IsValid(RPTListCamera[RPTId]) then 
                local BoneLookUp = RPTListCamera[RPTId]:LookupBone(RPTListCamera[RPTId]:GetBoneName(2))
                net.Start("RealisticPolice:SecurityCamera")
                    net.WriteString("RotateCamera")
                    net.WriteEntity(RPTListCamera[RPTId])
                    net.WriteString("Left")
                net.SendToServer()
            end 
        end 
        DButtonLeft.OnMouseReleased = function()
            if IsValid(RPTListCamera[RPTId]) then 
                net.Start("RealisticPolice:SecurityCamera")
                    net.WriteString("RotateCamera")
                    net.WriteEntity(RPTListCamera[RPTId])
                    net.WriteString("nil")
                net.SendToServer()
            end 
        end

        local DButtonRight = vgui.Create("DButton", DScroll2)
        DButtonRight:SetSize(RpRespX*0.03, DScroll2:GetTall()*0.96)
        DButtonRight:SetPos(RpRespX*0.304, RpRespY*0.008)
        DButtonRight:SetText("〉")
        DButtonRight:SetFont("rpt_font_13")
        DButtonRight:SetTextColor(Realistic_Police.Colors["white200"])
        DButtonRight.Paint = function(self,w,h)
            surface.SetDrawColor( Realistic_Police.Colors["black2510"] )
            surface.DrawRect( 5, 0, w-10, h )

            if not self:IsHovered() then 
                if IsValid(RPTListCamera[RPTId]) then 
                    if #RPTListCamera != 0 then
                        if RPTListCamera[RPTId]:GetRptRotate() != "nil" && RPTListCamera[RPTId]:GetRptRotate() != "Left" then 
                            if input.IsMouseDown( MOUSE_LEFT ) then 
                                net.Start("RealisticPolice:SecurityCamera")
                                    net.WriteString("RotateCamera")
                                    net.WriteEntity(RPTListCamera[RPTId])
                                    net.WriteString("nil")
                                net.SendToServer()
                            end 
                        end 
                    end 
                end 
            end 
        end
        DButtonRight.OnMousePressed = function()
            if IsValid(RPTListCamera[RPTId]) then 
                net.Start("RealisticPolice:SecurityCamera")
                    net.WriteString("RotateCamera")
                    net.WriteEntity(RPTListCamera[RPTId])
                    net.WriteString("Right")
                net.SendToServer()
            end 
        end 
        DButtonRight.OnMouseReleased = function()
            if RPTListCamera[RPTId] then 
                net.Start("RealisticPolice:SecurityCamera")
                    net.WriteString("RotateCamera")
                    net.WriteEntity(RPTListCamera[RPTId])
                    net.WriteString("nil")
                net.SendToServer()
            end 
        end
    end ) 
    
    local RPTResize = vgui.Create("DButton", RPTCFrame)
    RPTResize:SetSize(RpRespX*0.016, RpRespY*0.026)
    RPTResize:SetPos(RPTCFrame:GetWide()*0.667, RPTCFrame:GetTall()*0.075)
    RPTResize:SetText("")
    RPTResize.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["white200"] )
        surface.SetMaterial( Realistic_Police.Colors["Material8"] )
        surface.DrawTexturedRect( 0, 0, w, h )
    end 
    RPTResize.DoClick = function()
        Realistic_Police.Clic()
        Realistic_Police.FulLScreenCamera(RPTListCamera)
        --RPTCFrame:Remove()
    end  

    local RPTClose = vgui.Create("DButton", RPTCFrame)
    RPTClose:SetSize(RpRespX*0.03, RpRespY*0.028)
    RPTClose:SetPos(RPTCFrame:GetWide()*0.663, RPTCFrame:GetTall()*0.005)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTCFrame:Remove()
        Realistic_Police.Clic()
    end  
end 

function Realistic_Police.FulLScreenCamera(RPTListCamera)
    local RpRespX, RpRespY = ScrW(), ScrH()

    local RPTValue = 0
    local RPTTarget = 300
    local speed = 10
    local RPTId = 1 
    if IsValid(RPTCFrame) then RPTCFrame:Remove() end 

    RPTCFrame = vgui.Create("DFrame", RPTFrame)
	RPTCFrame:SetSize(RpRespX*1, RpRespY*1)
	RPTCFrame:ShowCloseButton(false)
	RPTCFrame:SetDraggable(false)
	RPTCFrame:SetTitle("")
    RPTCFrame:SetScreenLock( true )
    RPTCFrame.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime( ), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black15200"].r, Realistic_Police.Colors["black15200"].g, Realistic_Police.Colors["black15200"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( Realistic_Police.Colors["black15200"] )
        surface.DrawOutlinedRect( 0, 0, w, h )
        draw.DrawText(Realistic_Police.GetSentence("cameraCenter"), "rpt_font_7", RpRespX*0.008, RpRespY*0.01, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
    end 

    local RPTScroll = vgui.Create("DScrollPanel", RPTCFrame)
    RPTScroll:SetSize(RpRespX*0.12, RpRespY*0.72)
    RPTScroll:SetPos(RpRespX*0.01, RpRespY*0.04)
    RPTScroll.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["black15"] )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( Realistic_Police.Colors["gray60"] )
        surface.DrawOutlinedRect( 0, 0, w, h )
    end 
    local sbar = RPTScroll:GetVBar()
    sbar:SetSize(0,0)

    local DPanel = vgui.Create("DPanel", RPTCFrame)
    DPanel:SetSize(RpRespX*0.648, RpRespY*0.72)
    DPanel:SetPos(RpRespX*0.137, RpRespY*0.04)
    DPanel.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["black15"] )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( Realistic_Police.Colors["gray60"] )
        surface.DrawOutlinedRect( 0, 0, w, h )
    end 
    net.Start("RealisticPolice:SecurityCamera")
    net.SendToServer()

    timer.Simple(0.2, function()
        local DScroll2 = vgui.Create("DScrollPanel", DPanel)
        DScroll2:SetSize(RpRespX*0.639, RpRespY*0.703)
        DScroll2:SetPos(RpRespX*0.005, RpRespY*0.008)
        DScroll2.Paint = function(self,w,h)  
            surface.SetDrawColor( Realistic_Police.Colors["black49"] )
            surface.DrawRect( 0, 0, w, h )

            local x,y = self:LocalToScreen(0, 0)
            if #RPTListCamera != 0 then 
                local pos, ang = RPTListCamera[RPTId]:GetBonePosition(2)
                if pos == RPTListCamera[RPTId]:GetPos() then
                    pos = RPTListCamera[RPTId]:GetBoneMatrix(2):GetTranslation()
                end
                local VectorBone = pos
                local Angles = ang  

                if isangle(ang) then 
                    Angles:RotateAroundAxis(Angles:Up(), -90)
                    Angles:RotateAroundAxis(Angles:Forward(), -270)
                    Angles:RotateAroundAxis(Angles:Right(), 90)
                else 
                    Angles = RPTListCamera[RPTId]:GetAngles()
                    Angles:RotateAroundAxis(Angles:Up(), -90)
                end 

                local Pos = RPTListCamera[RPTId]:GetPos() 
                Pos = Pos + Angles:Forward() * 25 + Angles:Up() * 10

                if not RPTListCamera[RPTId]:GetRptCam() then 
                    render.RenderView( {
                        origin = Pos,
                        angles = Angles,
                        x = x + 7.5, y = y + 7.5,
                        w = w - 15, h = h - 15
                    } )
                    if IsValid(DPanelBroke) then 
                        DPanelBroke:Remove()
                    end 
                else 
                    if not IsValid(DPanelBroke) then 
                        DPanelBroke = vgui.Create("DPanel", DScroll2)
                        DPanelBroke:SetSize(RpRespX*0.639, RpRespY*0.703)
                        DPanelBroke:SetPos(0, 0)
                        DPanelBroke.Paint = function(self,w,h)
                            surface.SetDrawColor( Realistic_Police.Colors["black20"] )
                            surface.DrawRect( 0, 0, w, h )

                            draw.SimpleText(Realistic_Police.GetSentence("noSignal"), "rpt_font_12", DPanelBroke:GetWide()/2, DPanelBroke:GetTall()/2.5, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                            draw.SimpleText(Realistic_Police.GetSentence("connectionProblem"), "rpt_font_13", DPanelBroke:GetWide()/2, DPanelBroke:GetTall()/1.8, Realistic_Police.Colors["red"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end 
                    end 
                end 
            end
        end 
        
        local sbar = DScroll2:GetVBar()
        sbar:SetSize(10,0)
        function sbar.btnUp:Paint() end
        function sbar.btnDown:Paint() end
        function sbar:Paint(w, h)
            surface.SetDrawColor( Realistic_Police.Colors["black100"] )
            surface.DrawRect( 0, 0, w, h )
        end
        function sbar.btnGrip:Paint(w, h)
            surface.SetDrawColor( Realistic_Police.Colors["gray50"] )
            surface.DrawRect( 0, 0, w, h )
        end
        if istable(RPTListCamera) then 
            for k,v in pairs(RPTListCamera) do 
                local DButton1 = vgui.Create("DButton", RPTScroll)
                DButton1:SetSize(0,RpRespY*0.05)
                if isstring(v:GetNWString("rpt_name_camera")) && #v:GetNWString("rpt_name_camera") > 1 then 
                    DButton1:SetText(v:GetNWString("rpt_name_camera"))
                else 
                    DButton1:SetText("Camera "..k)
                end 
                DButton1:SetFont("rpt_font_7")
                DButton1:SetTextColor(Realistic_Police.Colors["white"])
                DButton1:Dock(TOP)
                DButton1:DockMargin(0,5,0,0)
                DButton1.Paint = function(self,w,h) 
                    if self:IsHovered() then 
                        surface.SetDrawColor( Realistic_Police.Colors["black25200"] )
                        surface.DrawRect( 5, 0, w-10, h )
                    else 
                        surface.SetDrawColor( Realistic_Police.Colors["black25"] )
                        surface.DrawRect( 5, 0, w-10, h )
                    end 
                end 
                DButton1.DoClick = function()
                    RPTId = k
                    net.Start("RealisticPolice:SecurityCamera")
                        net.WriteString("ShowCamera")
                        net.WriteEntity(RPTListCamera[RPTId])
                    net.SendToServer()
                    Realistic_Police.Clic()
                end 
            end 
        end

        local DButtonLeft = vgui.Create("DButton", DScroll2)
        DButtonLeft:SetSize(RpRespX*0.03, DScroll2:GetTall()*0.96)
        DButtonLeft:SetPos(RpRespX*0.001, RpRespY*0.008)
        DButtonLeft:SetText("〈")
        DButtonLeft:SetFont("rpt_font_13")
        DButtonLeft:SetTextColor(Realistic_Police.Colors["white"])
        DButtonLeft.Paint = function(self,w,h)
            surface.SetDrawColor( Realistic_Police.Colors["black2510"] )
            surface.DrawRect( 5, 0, w-10, h )
            if not self:IsHovered() then 
                if #RPTListCamera != 0 && IsValid(RPTListCamera[RPTId]) then 
                    if RPTListCamera[RPTId]:GetRptRotate() != "nil" && RPTListCamera[RPTId]:GetRptRotate() != "Right" then 
                        if input.IsMouseDown( MOUSE_LEFT ) then 
                            net.Start("RealisticPolice:SecurityCamera")
                                net.WriteString("RotateCamera")
                                net.WriteEntity(RPTListCamera[RPTId])
                                net.WriteString("nil")
                            net.SendToServer()
                        end 
                    end 
                end 
            end 
        end
        DButtonLeft.OnMousePressed = function()
            net.Start("RealisticPolice:SecurityCamera")
                net.WriteString("RotateCamera")
                net.WriteEntity(RPTListCamera[RPTId])
                net.WriteString("Left")
            net.SendToServer()
        end 
        DButtonLeft.OnMouseReleased = function()
            net.Start("RealisticPolice:SecurityCamera")
                net.WriteString("RotateCamera")
                net.WriteEntity(RPTListCamera[RPTId])
                net.WriteString("nil")
            net.SendToServer()
        end

        local DButtonRight = vgui.Create("DButton", DScroll2)
        DButtonRight:SetSize(RpRespX*0.03, DScroll2:GetTall()*0.96)
        DButtonRight:SetPos(RpRespX*0.605, RpRespY*0.008)
        DButtonRight:SetText("〉")
        DButtonRight:SetFont("rpt_font_13")
        DButtonRight:SetTextColor(Realistic_Police.Colors["white"])
        DButtonRight.Paint = function(self,w,h)
            surface.SetDrawColor( Realistic_Police.Colors["black2510"] )
            surface.DrawRect( 5, 0, w-10, h )
            if not self:IsHovered() then 
                if #RPTListCamera != 0 && IsValid(RPTListCamera[RPTId]) then 
                    if RPTListCamera[RPTId]:GetRptRotate()  != "nil" && RPTListCamera[RPTId]:GetRptRotate()  != "Left" then 
                        if input.IsMouseDown( MOUSE_LEFT ) then 
                            net.Start("RealisticPolice:SecurityCamera")
                                net.WriteString("RotateCamera")
                                net.WriteEntity(RPTListCamera[RPTId])
                                net.WriteString("nil")
                            net.SendToServer()
                        end 
                    end 
                end 
            end 
        end
        DButtonRight.OnMousePressed = function()
            net.Start("RealisticPolice:SecurityCamera")
                net.WriteString("RotateCamera")
                    net.WriteEntity(RPTListCamera[RPTId])
                net.WriteString("Right")
            net.SendToServer()
        end 
        DButtonRight.OnMouseReleased = function()
            net.Start("RealisticPolice:SecurityCamera")
                net.WriteString("RotateCamera")
                    net.WriteEntity(RPTListCamera[RPTId])
                net.WriteString("nil")
            net.SendToServer()
        end
    end ) 
    local RPTClose = vgui.Create("DButton", RPTCFrame)
    RPTClose:SetSize(RpRespX*0.03, RpRespY*0.028)
    RPTClose:SetPos(RPTCFrame:GetWide()*0.763, RPTCFrame:GetTall()*0.0052)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTCFrame:Remove()
        Realistic_Police.Clic()
    end  
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30
]=])
A("addons/gms_police/lua/","realistic_police/client/cl_rpt_cmd.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

local Sounds = {
    [1] = "https://media.vocaroo.com/mp3/5nsksDxB4mJ",
    [2] = "https://media.vocaroo.com/mp3/hPxWgG4BJTH",
    [3] = "https://media.vocaroo.com/mp3/BgNxBllRoEE",
}

function Realistic_Police.HackKey()
    sound.PlayURL( Sounds[math.random(1, #Sounds)], "", 
    function( station )
        if IsValid( station ) then
            station:Play()
            station:SetVolume(1)
        end 
    end )
end 

local ipNumbers = {
    [1] = {min = 100, max = 999},
    [2] = {min = 100, max = 999},
    [3] = {min = 1, max = 30},
    [4] = {min = 1, max = 10}
}

local function generateIP()
    local ipAdress = ""
    for _, v in ipairs(ipNumbers) do
        if not isnumber(v.min) then continue end
        if not isnumber(v.max) then continue end
        ipAdress = ipAdress == "" and ipAdress..math.random(v.min, v.max) or ipAdress.."."..math.random(v.min, v.max)
    end
    return ipAdress
end

function Realistic_Police.Cmd(Frame, Ent)
    CoultDown = CoultDown or CurTime()
    if CoultDown > CurTime() then return end 
    CoultDown = CurTime() + 1 

    local RpRespX, RpRespY = ScrW(), ScrH()
    if not Realistic_Police.HackerJob[team.GetName(LocalPlayer():Team())] then RealisticPoliceNotify(Realistic_Police.GetSentence("cantDoThat")) return end  
    local RPTValue = 0
    local RPTTarget = 300
    local speed = 10
    local TextHack = ""
    local TextColor = Realistic_Police.Colors["gray220"]
    local CanWrite = true  
    local FinishHack = false 
    local ipAdress = generateIP()
    local TableString = {
        [1] = ""
    }
    local RandomWord = Realistic_Police.WordHack[math.random(1, #Realistic_Police.WordHack)]
    local Progress = 1 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
    
    local RPTCMDFrame = vgui.Create("DFrame", RPTFrame)
    RPTCMDFrame:SetSize(RpRespX*0.4825, RpRespY*0.486)
    RPTCMDFrame:ShowCloseButton(false)
    RPTCMDFrame:SetDraggable(true)
    RPTCMDFrame:SetTitle("")
    RPTCMDFrame:Center()
    RPTCMDFrame:SetKeyboardInputEnabled(true)
    RPTCMDFrame:RequestFocus()
    RPTCMDFrame.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime( ), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30187217ccdc50fd5530f4e6402355b19d4a46ecf3acaf433ef5b9bd546b7807
        
        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( 0, 0, w + 10, h*0.074)

        surface.SetDrawColor( Realistic_Police.Colors["black15200"] )
        surface.DrawOutlinedRect( 0, 0, w, h )

        draw.DrawText(Realistic_Police.NameOs.." CMD", "rpt_font_7", RpRespX*0.003, RpRespY*0.0038, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
        
        draw.DrawText(Realistic_Police.NameOs.." OS [Version 1.0] \n(c) "..Realistic_Police.NameOs.." Corporation 2020", "rpt_font_7", RpRespX*0.003, RpRespY*0.05, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
        draw.DrawText("C:/Users/"..Realistic_Police.NameOs.."Corporation/cmd", "rpt_font_7", RpRespX*0.003, RpRespY*0.12, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)

        for k,v in pairs(TableString) do     
            if k > 7 then table.remove(TableString, 1) end 
            if not FinishHack then 
                if TableString[k] == "" then 
                    draw.DrawText("Write this Word "..RandomWord.." : "..TextHack, "rpt_font_7", RpRespX*0.003, (RpRespY*0.16) * (k*0.25) + RpRespY*0.12, TextColor, TEXT_ALIGN_LEFT)
                elseif isstring(TableString[k]) then 
                    draw.DrawText("Write this Word "..TableString[k].." : "..TableString[k], "rpt_font_7", RpRespX*0.003, (RpRespY*0.16) * (k*0.25) + RpRespY*0.12, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
                end 
            elseif k != 7 then 
                if isstring(TableString[k]) then 
                    draw.DrawText(TableString[k], "rpt_font_7", RpRespX*0.003, (RpRespY*0.16) * (k*0.25) + RpRespY*0.12, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
                end 
            elseif k == 7 then 
                if isstring(TableString[k]) then 
                    draw.DrawText(TableString[k], "rpt_font_7", RpRespX*0.003, (RpRespY*0.16) * (k*0.25) + RpRespY*0.12, TextColor, TEXT_ALIGN_LEFT)
                end 
            end 
        end 
    end 
    function RPTCMDFrame:OnMousePressed()
        RPTCMDFrame:RequestFocus()
        local screenX, screenY = self:LocalToScreen( 0, 0 )
        if ( self.m_bSizable && gui.MouseX() > ( screenX + self:GetWide() - 20 ) && gui.MouseY() > ( screenY + self:GetTall() - 20 ) ) then
            self.Sizing = { gui.MouseX() - self:GetWide(), gui.MouseY() - self:GetTall() }
            self:MouseCapture( true )
            return
        end
        if ( self:GetDraggable() && gui.MouseY() < ( screenY + 24 ) ) then
            self.Dragging = { gui.MouseX() - self.x, gui.MouseY() - self.y }
            self:MouseCapture( true )
            return
        end
    end 

    local RPTCMDFrameP = vgui.Create( "DProgress", RPTCMDFrame )
    RPTCMDFrameP:SetPos( 0, RpRespY*0.48 )
    RPTCMDFrameP:SetSize( RpRespX*0.4825, RpRespY*0.01 )
    RPTCMDFrameP:SetFraction( 0 )
    function RPTCMDFrame:OnKeyCodePressed( key ) 
        Realistic_Police.HackKey()
        if CanWrite then 
            if input.GetKeyName( key ) != "BACKSPACE" && input.GetKeyName( key ) != "ENTER" then 
                if CanWrite then 
                    if key >= 0 && key <= 36 or key == 59 then 
                        TextHack = TextHack..input.GetKeyName( key )
                    elseif key > 36 && key <= 46 then 
                        local TableKey = {
                            [37] = 0, 
                            [38] = 1, 
                            [39] = 2, 
                            [40] = 3, 
                            [41] = 4, 
                            [42] = 5, 
                            [43] = 6, 
                            [44] = 7, 
                            [45] = 8, 
                            [46] = 9, 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

                        }
                        TextHack = TextHack..TableKey[key]
                    end 
                end 
            elseif input.GetKeyName( key ) == "BACKSPACE" then 
                TextHack = string.sub(TextHack, 0, #TextHack-1)
            elseif input.GetKeyName( key ) == "ENTER" then 
                if RandomWord == TextHack then 
                    TextColor = Realistic_Police.Colors["green"]
                    CanWrite = false 
                    surface.PlaySound( "UI/buttonclick.wav" )
                    timer.Simple(0.5, function()
                        CanWrite = true 
                        TextColor = Realistic_Police.Colors["gray220"] 
                        TableString[#TableString] = TextHack
                        TableString[#TableString + 1] = ""
                        TextHack = ""
                        RPTCMDFrameP:SetFraction( Progress * ( 1 / Realistic_Police.WordCount) )
                        Progress = Progress + 1 
                        TextHack = ""
                        RandomWord = Realistic_Police.WordHack[math.random(1, #Realistic_Police.WordHack)]
                        if Progress * 0.10 > Realistic_Police.WordCount*0.10  then 
                            TableString = {}
                            local Pourcentage = "0" 
                            FinishHack = true 
                            timer.Create("rpt_access", 0.05, 101, function()
                                Pourcentage = Pourcentage + 1 
                                if Pourcentage != 101 then 
                                    TableString[#TableString + 1] = "$root@"..ipAdress.." - Hack Progress ...... "..Pourcentage.."%"
                                else 
                                    TableString[#TableString + 1] = "Access Granted to the Computer"
                                    timer.Create("rpt_clicker", 0.5, 5, function()
                                        if TextColor == Realistic_Police.Colors["gray220"] then 
                                            TextColor = Realistic_Police.Colors["green"]
                                        else 
                                            TextColor = Realistic_Police.Colors["gray220"]
                                        end 
                                    end ) 
                                end 
                            end ) 
                            timer.Simple(8, function()
                                if IsValid(RPTCMDFrame) then 
                                    RPTCMDFrame:SlideUp(0.2)
                                    net.Start("RealisticPolice:Open")
                                        net.WriteEntity(Ent)
                                    net.SendToServer()
                                end 
                            end ) 
                        end 
                    end ) 
                else 
                    if Progress > 1 then 
                        Progress = Progress - 1
                        RPTCMDFrameP:SetFraction( (Progress * ( 1 / Realistic_Police.WordCount)) - (1 * ( 1 / Realistic_Police.WordCount)) )
                    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5

                    surface.PlaySound( "buttons/combine_button1.wav" )
                    TextColor = Realistic_Police.Colors["red"]
                    CanWrite = false 
                    timer.Simple(0.5, function()
                        CanWrite = true 
                        TextColor = Realistic_Police.Colors["gray220"] 
                        TextHack = ""
                    end ) 
                end 
            end 
        end 
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

    local RPTClose = vgui.Create("DButton", RPTCMDFrame)
    RPTClose:SetSize(RpRespX*0.03, RpRespY*0.028)
    RPTClose:SetPos(RPTCMDFrame:GetWide()*0.938, RPTCMDFrame:GetTall()*0.0068)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h ) 
    end 
    RPTClose.DoClick = function()
        RPTCMDFrame:Remove()
        Realistic_Police.Clic()
    end  
end 
]=])
A("addons/gms_police/lua/","realistic_police/client/cl_rpt_criminal.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.7 (stable)
*/

local function CriminalRecord(ply)
    net.Start("RealisticPolice:CriminalRecord")
        net.WriteUInt(0, 10)
        net.WriteString("SendRecord")
        net.WriteEntity(ply)
    net.SendToServer()
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2b4d134cb5ccccc156751d9c92d6a55b3fbf39dca8502a677c0ccf38ad6e3b97

local function ScrollCriminalRecord(p, RPTCriminalRecord)
    local RpRespX, RpRespY = ScrW(), ScrH()
    
    if isstring(p:SteamID64()) then 
        DScroll2:Clear()

        if istable(RPTCriminalRecord) then 
            for k,v in pairs(RPTCriminalRecord) do
                local reason = v.Motif.." ("..v.Date..")"
                local reasonLength = string.len(reason)
                local lines = math.ceil(reasonLength / 44)

                local DPanel = vgui.Create("DPanel", DScroll2)
                DPanel:SetSize(0, RpRespY*0.05 + (lines-1) * RpRespY*0.022)
                DPanel:Dock(TOP)
                DPanel:DockMargin(0,5,0,0)
                DPanel.Paint = function(self,w,h) 
                    if self:IsHovered() then 
                        surface.SetDrawColor( Realistic_Police.Colors["black240"] )
                        surface.DrawRect(5, 0, w-10, h)
                    else 
                        surface.SetDrawColor( Realistic_Police.Colors["black25"] )
                        surface.DrawRect(5, 0, w-10, h)
                    end 
                end

                local descriptionLabel = vgui.Create("RichText", DPanel)
                descriptionLabel:SetSize(RpRespY*0.45, RpRespY*0.05 + ( (RpRespX * 0.011) * ( (string.len(v.Motif.." ("..v.Date..")")/44) - 1) ) )
                descriptionLabel:SetPos(RpRespX*0.01, RpRespY*0.014)
                descriptionLabel:SetVerticalScrollbarEnabled(false)
                descriptionLabel:InsertColorChange(240, 240, 240, 255)
                descriptionLabel:AppendText(v.Motif.." ("..v.Date..")")
                function descriptionLabel:PerformLayout(w, h)
                    descriptionLabel:SetContentAlignment(5)
                    self:SetFontInternal("rpt_font_7")
                end

                local DButton2 = vgui.Create("DButton", DPanel)
                DButton2:SetSize(RpRespX*0.018,RpRespX*0.018)
                DButton2:SetPos(RpRespX*0.3, RpRespY*0.01)
                DButton2:SetText("")
                DButton2.Paint = function(self,w,h) 
                    surface.SetDrawColor( Realistic_Police.Colors["white240"] )
                    surface.SetMaterial( Realistic_Police.Colors["Material1"] )
                    surface.DrawTexturedRect( 0, 0, w, h )
                end
                DButton2.DoClick = function()
                    if Realistic_Police.JobDeleteRecord[team.GetName(LocalPlayer():Team())] then  
                        if p != LocalPlayer() then 
                            net.Start("RealisticPolice:CriminalRecord")
                                net.WriteUInt(k, 10)
                                net.WriteString("RemoveRecord")
                                net.WriteEntity(p)
                            net.SendToServer()
                            DPanel:Remove()
                            Realistic_Police.Clic()
                        else 
                            RealisticPoliceNotify(Realistic_Police.GetSentence("cantDeleteSelfSanctions"))
                        end 
                    else 
                        RealisticPoliceNotify(Realistic_Police.GetSentence("cantDelete"))
                    end 
                end 
            end
        end 
    end 
end 

net.Receive("RealisticPolice:CriminalRecord", function()
    local RPTNumber = net.ReadInt(32)
    local RPTInformationDecompress = util.Decompress(net.ReadData(RPTNumber)) or {}
    local RPTCriminalRecord = util.JSONToTable(RPTInformationDecompress)
    local RPTEntity = net.ReadEntity()

    ScrollCriminalRecord(RPTEntity, RPTCriminalRecord)
end ) 

local antiSpamWanted = 0
local antiSpamWarrant = 0

function Realistic_Police.CriminalRecord()
    local RpRespX, RpRespY = ScrW(), ScrH()

    local TablePlayers = player.GetAll()
    local CrimeRecordName = ""
    local RPTEntity = nil

    local RPTValue = 0
    local RPTTarget = 300
    local speed = 10
    local RPTActivate = false 
    local RPTCriminalP = nil 

    local RPTCFrame = vgui.Create("DFrame", RPTFrame)
	RPTCFrame:SetSize(RpRespX*0.605, RpRespY*0.486)
    RPTCFrame:SetPos(RpRespX*0.115, RpRespY*0.15 )
	RPTCFrame:ShowCloseButton(false)
	RPTCFrame:SetDraggable(true)
	RPTCFrame:SetTitle("")
    RPTCFrame.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime(), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )
        
        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( 0, 0, w + 10, h*0.074 )

        surface.SetDrawColor( Realistic_Police.Colors["black15200"] )
        surface.DrawOutlinedRect( 0, 0, w, h )
        draw.DrawText(Realistic_Police.GetSentence("criminalRecord"), "rpt_font_7", RpRespX*0.003, RpRespY*0.0038, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
    end 
    function RPTCFrame:OnMousePressed()
        RPTCFrame:RequestFocus()
        local screenX, screenY = self:LocalToScreen( 0, 0 )
        if ( self.m_bSizable && gui.MouseX() > ( screenX + self:GetWide() - 20 ) && gui.MouseY() > ( screenY + self:GetTall() - 20 ) ) then
            self.Sizing = { gui.MouseX() - self:GetWide(), gui.MouseY() - self:GetTall() }
            self:MouseCapture( true )
            return
        end
        if ( self:GetDraggable() && gui.MouseY() < ( screenY + 24 ) ) then
            self.Dragging = { gui.MouseX() - self.x, gui.MouseY() - self.y }
            self:MouseCapture( true )
            return
        end
    end 

    local RPTScroll = vgui.Create("DScrollPanel", RPTCFrame)
    RPTScroll:SetSize(RpRespX*0.12, RpRespY*0.44)
    RPTScroll:SetPos(RpRespX*0.003, RpRespY*0.04)
    RPTScroll.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["black15"] )
        surface.DrawRect( 0, 0, w, h )

        surface.SetDrawColor(Realistic_Police.Colors["gray60"])
        surface.DrawOutlinedRect( 0, 0, w, h )
    end 
    local sbar = RPTScroll:GetVBar()
    sbar:SetSize(0,0)
    
    for k, v in ipairs(TablePlayers) do 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        CrimeRecordName = v:Name()
        RPTEntity = v
        CriminalRecord(v)
        break
    end

    local DPanel = vgui.Create("DPanel", RPTCFrame)
    DPanel:SetSize(RpRespX*0.355, RpRespY*0.44)
    DPanel:SetPos(RpRespX*0.125, RpRespY*0.04)
    DPanel.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["black15"] )
        surface.DrawRect( 0, 0, w, h )

        surface.SetDrawColor(Realistic_Police.Colors["gray60"])
        surface.DrawOutlinedRect( 0, 0, w, h )
        draw.DrawText(Realistic_Police.GetSentence("recordOf").." : "..CrimeRecordName, "rpt_font_7", RpRespX*0.01, RpRespY*0.015, Realistic_Police.Colors["gray"], TEXT_ALIGN_LEFT)
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2b4d134cb5ccccc156751d9c92d6a55b3fbf39dca8502a677c0ccf38ad6e3b97

    DScroll2 = vgui.Create("DScrollPanel", DPanel)
    DScroll2:SetSize(RpRespX*0.335, RpRespY*0.37)
    DScroll2:SetPos(RpRespX*0.01, RpRespY*0.055)
    DScroll2.Paint = function(self,w,h)  
        surface.SetDrawColor( Realistic_Police.Colors["black49"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    local sbar = DScroll2:GetVBar()
    sbar:SetSize(10,0)
    function sbar.btnUp:Paint() end
    function sbar.btnDown:Paint() end
    function sbar:Paint(w, h)
        surface.SetDrawColor( Realistic_Police.Colors["black100"] )
        surface.DrawRect( 0, 0, w, h )
    end
    function sbar.btnGrip:Paint(w, h)
        surface.SetDrawColor( Realistic_Police.Colors["gray50"] )
        surface.DrawRect( 0, 0, w, h )
    end

    local RPTPanel = vgui.Create("DPanel", RPTCFrame)
    RPTPanel:SetSize(RpRespX*0.12, RpRespY*0.44)
    RPTPanel:SetPos(RpRespX*0.482, RpRespY*0.04)
    RPTPanel.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["black15"] )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor(Realistic_Police.Colors["gray60"])
        surface.DrawOutlinedRect( 0, 0, w, h )
    end 

    local PanelDModel = vgui.Create("DModelPanel", RPTPanel)
    PanelDModel:SetSize(RpRespX*0.1, RpRespY*0.3)
    PanelDModel:SetPos(RpRespX*0.01, RpRespY*0.04)
    PanelDModel:SetModel(RPTEntity:GetModel())
    PanelDModel.LayoutEntity = function() end 
    PanelDModel:SetCamPos( Vector( 310, 10, 45 ) )
    PanelDModel:SetLookAt( Vector( 0, 0, 36 ) )
    PanelDModel:SetFOV(8)

    if not Realistic_Police.DisableWantedButton then
        local BWanted = vgui.Create("DButton", RPTPanel)
        BWanted:SetSize(RpRespX*0.115, RpRespY*0.03)
        BWanted:SetPos(RpRespX*0.003, RPTPanel:GetTall()*0.92)
        BWanted:SetText("Wanted Player")
        BWanted:SetFont("rpt_font_7")
        BWanted:SetTextColor(Realistic_Police.Colors["gray"])
        BWanted.Paint = function(self,w,h) 
            if isfunction(RPTEntity.isWanted) && RPTEntity:isWanted() then 
                BWanted:SetText("UnWanted Player")
            else 
                BWanted:SetText("Wanted Player")
            end
            surface.SetDrawColor( Realistic_Police.Colors["black25"] )
            surface.DrawRect( 0, 0, w, h )
            surface.SetDrawColor(Realistic_Police.Colors["gray60"])
            surface.DrawOutlinedRect( 0, 0, w, h )
        end 
        BWanted.DoClick = function()
            if not isfunction(RPTEntity.isWanted) then return end
        
            local curTime = CurTime()
            
            antiSpamWanted = antiSpamWanted or 0
            if antiSpamWanted > curTime then return end
            antiSpamWanted = curTime + 30

            if RPTEntity:isWanted() then
                RunConsoleCommand("say", "/unwanted "..RPTEntity:Name())
            else
                RunConsoleCommand("say", "/wanted "..RPTEntity:Name().." "..Realistic_Police.WantedMessage)
            end
        end
    end
    
    for k,v in pairs(player.GetAll()) do        
        local DButton1 = vgui.Create("DButton", RPTScroll)
        DButton1:SetSize(0,RpRespY*0.05)
        DButton1:SetText(v:Name())
        DButton1:SetFont("rpt_font_7")
        DButton1:Dock(TOP)
        DButton1:DockMargin(0,5,0,0)
        DButton1.Paint = function(self,w,h) 
            surface.SetDrawColor( Realistic_Police.Colors["black25150"] )
            surface.DrawRect( 5, 0, w, h ) 
            -- SUNSET 28/10/2026 : joueur parti pendant que la liste est ouverte = erreur
            -- "NULL entity" a chaque image (IsValid ajoute)
            if IsValid(v) && isfunction(v.isWanted) && v:isWanted() then
                DButton1:SetTextColor(Realistic_Police.Colors["red"])
            else 
                DButton1:SetTextColor(Realistic_Police.Colors["gray"])
            end 
        end 
        DButton1.DoClick = function()
            DScroll2:Clear()
            CriminalRecord(v)
            Realistic_Police.Clic()
            RPTEntity = v 
            PanelDModel:SetModel(v:GetModel())
            CrimeRecordName = v:Name()
        end
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    local BAdd = vgui.Create("DButton", DPanel)
    BAdd:SetSize(RpRespX*0.06, RpRespY*0.03)
    BAdd:SetPos(RpRespX*0.2877, RpRespY*0.0145)
    BAdd:SetText(Realistic_Police.GetSentence("addUpperCase"))
    BAdd:SetFont("rpt_font_7")
    BAdd:SetTextColor(Realistic_Police.Colors["gray"])
    BAdd.Paint = function(self,w,h) 
        if RPTEntity == LocalPlayer() then 
            self:SetDisabled(true)
            self:SetText("")
            self:SetCursor("arrow")
        else
            self:SetDisabled(false)
            self:SetText(Realistic_Police.GetSentence("addUpperCase"))
            self:SetCursor("hand")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

            surface.SetDrawColor(Realistic_Police.Colors["black25"])
            surface.DrawRect(5, 0, w-10, h)
        end
    end 
    BAdd.DoClick = function()
        local PanelCreate = vgui.Create("DFrame", RPTBaseFrame)
        PanelCreate:SetSize(RpRespX*0.2, RpRespY*0.22)
        PanelCreate:Center()
        PanelCreate:SetTitle("")
        PanelCreate:ShowCloseButton(false)
        PanelCreate.Paint = function(self,w,h)
            surface.SetDrawColor( Realistic_Police.Colors["black25"] )
            surface.DrawRect( 0, 0, w, h )  

            surface.SetDrawColor(Realistic_Police.Colors["gray60"])
            surface.DrawOutlinedRect( 0, 0, w, h )
        end 

        local PanelCD = vgui.Create("DComboBox", PanelCreate)
        PanelCD:SetSize(RpRespX*0.18, RpRespY*0.05)
        PanelCD:SetPos(RpRespX*0.01, RpRespY*0.03)
        PanelCD:SetText(Realistic_Police.GetSentence("username"))
        PanelCD:SetFont("rpt_font_7")
        for k,v in pairs(player.GetAll()) do 
            if v == LocalPlayer() then continue end
            
            PanelCD:AddChoice(v:Name(), v)
        end 
        function PanelCD:OnSelect( index, text, data )
            RPTActivate = true 
            RPTCriminalP = data
            Realistic_Police.Clic()
        end

        local PanelCT = vgui.Create("DTextEntry", PanelCreate)
        PanelCT:SetSize(RpRespX*0.18, RpRespY*0.05)
        PanelCT:SetPos(RpRespX*0.01, RpRespY*0.085)
        PanelCT:SetText(" "..Realistic_Police.GetSentence("infractionReason"))
        PanelCT:SetFont("rpt_font_7")
        PanelCT:SetDrawLanguageID(false)
        PanelCT.OnGetFocus = function(self) 
            if PanelCT:GetText() == " "..Realistic_Police.GetSentence("infractionReason") then 
                PanelCT:SetText("") 
            end 
        end 
        PanelCT.OnLoseFocus = function(self)
            if PanelCT:GetText() == "" then  
                PanelCT:SetText(" "..Realistic_Police.GetSentence("infractionReason"))
            end
        end 
        PanelCT.AllowInput = function( self, stringValue )
            if string.len(PanelCT:GetValue()) > 1000 then 
                return true 
            end 
        end
        local ButtonAdd = vgui.Create("DButton", PanelCreate)
        ButtonAdd:SetSize(RpRespX*0.088, RpRespY*0.05)
        ButtonAdd:SetPos(RpRespX*0.01, RpRespY*0.145)
        ButtonAdd:SetText(Realistic_Police.GetSentence("create"))
        ButtonAdd:SetFont("rpt_font_7")
        ButtonAdd:SetTextColor(Realistic_Police.Colors["gray"])
        ButtonAdd.Paint = function(self,w,h)
            if ButtonAdd:IsHovered() then 
                surface.SetDrawColor( Realistic_Police.Colors["black15200"] )
                surface.DrawRect( 0, 0, w, h )  
            else 
                surface.SetDrawColor( Realistic_Police.Colors["black15"] )
                surface.DrawRect( 0, 0, w, h )
            end 
        end 
        ButtonAdd.DoClick = function()
            if RPTActivate && IsValid(RPTCriminalP) then 
                if PanelCT:GetText() != " "..Realistic_Police.GetSentence("infractionReason") then 
                    if Realistic_Police.JobEditRecord[team.GetName(LocalPlayer():Team())] then 
                        net.Start("RealisticPolice:CriminalRecord")
                            net.WriteUInt(1, 10)
                            net.WriteString("AddRecord")
                            net.WriteEntity(RPTCriminalP)
                            net.WriteString(PanelCT:GetValue())
                        net.SendToServer()
                        PanelCreate:Remove()
                        DScroll2:Clear()
                        CriminalRecord(RPTCriminalP)
                        Realistic_Police.Clic()
                    else 
                        RealisticPoliceNotify(Realistic_Police.GetSentence("cantDoThat"))
                    end 
                else 
                    surface.PlaySound( "buttons/combine_button1.wav" )
                end 
            else    
                surface.PlaySound( "buttons/combine_button1.wav" )
            end 
        end 

        local ButtonDel = vgui.Create("DButton", PanelCreate)
        ButtonDel:SetSize(RpRespX*0.0885, RpRespY*0.05)
        ButtonDel:SetPos(RpRespX*0.101, RpRespY*0.145)
        ButtonDel:SetText(Realistic_Police.GetSentence("cancel"))
        ButtonDel:SetFont("rpt_font_7")
        ButtonDel:SetTextColor(Realistic_Police.Colors["white"])
        ButtonDel.Paint = function(self,w,h)
            if ButtonAdd:IsHovered() then 
                surface.SetDrawColor( Realistic_Police.Colors["black15200"] )
                surface.DrawRect( 0, 0, w, h )
            else 
                surface.SetDrawColor( Realistic_Police.Colors["black15"] )
                surface.DrawRect( 0, 0, w, h )
            end 
        end 
        ButtonDel.DoClick = function()
            PanelCreate:Remove()
            Realistic_Police.Clic()
        end 
        Realistic_Police.Clic()
    end 

    local RPTClose = vgui.Create("DButton", RPTCFrame)
    RPTClose:SetSize(RpRespX*0.03, RpRespY*0.028)
    RPTClose:SetPos(RPTCFrame:GetWide()*0.95, RPTCFrame:GetTall()*0.0068)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTCFrame:Remove()
        Realistic_Police.Clic()
    end  
end 
]=])
A("addons/gms_police/lua/","realistic_police/client/cl_rpt_fining.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

local function GetAmountByName(String)
    local Amount = 0 
    for k,v in pairs(Realistic_Police.FiningPolice) do 
        if v.Name == String then 
            Amount = v.Price 
        end 
    end 
    return Amount 
end

local function RPTGetCategory(Bool)
    local Table = {}
    for k,v in pairs(Realistic_Police.FiningPolice) do 
        if v.Vehicle == Bool then 
            if not table.HasValue(Table, v.Category) then 
                table.insert(Table, v.Category)
            end 
        end 
    end
    return Table 
end 

local function RPTGetFineByCategory(String, Bool)
    local Table = {}
    for k,v in pairs(Realistic_Police.FiningPolice) do 
        if String == v.Category && Bool == v.Vehicle then 
            Table[#Table + 1] = v 
        end 
    end
    return Table 
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function Realistic_Police.OpenFiningMenu(Boolen)
    local RpRespX, RpRespY = ScrW(), ScrH()

    local RPTValue = 0
    local RPTTarget = 300
    local speed = 10
    local RPTActivate = false 

    if IsValid(RPTFFrame) then RPTFFrame:Remove() end 

    RPTFFrame = vgui.Create("DFrame")
	RPTFFrame:SetSize(RpRespX*0.28, RpRespY*0.602)
    RPTFFrame:Center()
	RPTFFrame:ShowCloseButton(false)
	RPTFFrame:SetDraggable(false)
    RPTFFrame:MakePopup()
	RPTFFrame:SetTitle("")
    RPTFFrame.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime( ), RPTValue, RPTTarget )

        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )

        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( 0, 0, w + 10, h*0.074 )

        surface.SetDrawColor( Realistic_Police.Colors["gray60"] )
        surface.DrawRect( RpRespX*0.005,  RpRespY*0.04, w*0.97, h*0.918 )

        surface.SetDrawColor( Realistic_Police.Colors["black15200"] )
        surface.DrawOutlinedRect( 0, 0, w, h )

        draw.DrawText(Realistic_Police.GetSentence("fineBook"), "rpt_font_9", RpRespX*0.005, RpRespY*0.007, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
    end 

    local RPTScroll = vgui.Create("DScrollPanel", RPTFFrame)
    RPTScroll:SetSize(RpRespX*0.27, RpRespY*0.496)
    RPTScroll:SetPos(RpRespX*0.006, RpRespY*0.04)
    RPTScroll.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["gray60"] )
        surface.DrawRect( 0, 0, w, h )
    end
    local sbar = RPTScroll:GetVBar()
    sbar:SetSize(0,0)
    
    RPTCheckbox = {}
    local TableFiningSytem = {}
    local DButton1 = {}
    local RPTMoney = 0
    for k,v in pairs(RPTGetCategory(Boolen)) do 
        DButton1[k] = vgui.Create("DButton", RPTScroll)
        DButton1[k]:SetSize(0,RpRespY*0.05)
        DButton1[k]:SetText("")
        DButton1[k]:SetFont("rpt_font_7")
        DButton1[k]:SetTextColor(Realistic_Police.Colors["white"])
        DButton1[k]:Dock(TOP)
        DButton1[k].Extend = false 
        DButton1[k].FineName = v 
        DButton1[k]:DockMargin(0,5,0,0)
        DButton1[k].Paint = function(self,w,h) 
            if self:IsHovered() then 
                surface.SetDrawColor( Realistic_Police.Colors["black25"] )
                surface.DrawRect( 5, 0, w-10, h )
                surface.SetDrawColor(Realistic_Police.Colors["gray100"])
                surface.DrawOutlinedRect( 5, 0, w-10, h )
                surface.SetDrawColor(Realistic_Police.Colors["gray100"])
                surface.DrawOutlinedRect( 5, 0, w-10, RpRespY*0.05 )
            else 
                surface.SetDrawColor( Realistic_Police.Colors["black25"] )
                surface.DrawRect( 5, 0, w-10, h )
                surface.SetDrawColor(Realistic_Police.Colors["gray100"])
                surface.DrawOutlinedRect( 5, 0, w-10, h )
                surface.SetDrawColor(Realistic_Police.Colors["gray100"])
                surface.DrawOutlinedRect( 5, 0, w-10, RpRespY*0.05 )
            end 
            draw.DrawText("Category : "..v, "rpt_font_7", DButton1[k]:GetWide()/2.05, RpRespY*0.013,  Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER)
        end
        local ParentDScrollPanel = {}
        DButton1[k].DoClick = function()
            if not DButton1[k].Extend then 
                DButton1[k]:SetSize(0,#RPTGetFineByCategory(DButton1[k].FineName, Boolen) * RpRespY*0.054 + RpRespY*0.06 )
                DButton1[k]:SlideDown(0.5)
                DButton1[k].Extend = true 

                ParentDScrollPanel[k] = vgui.Create("DScrollPanel", DButton1[k])
                ParentDScrollPanel[k]:SetPos(RpRespX*0.0034, RpRespY*0.051)
                ParentDScrollPanel[k]:SetSize(RpRespX*0.262, #RPTGetFineByCategory(DButton1[k].FineName, Boolen) * RpRespY*0.054 + RpRespY*0.06 )
                ParentDScrollPanel[k]:SlideDown(0.5)
                ParentDScrollPanel[k].Paint = function() end 
                ParentDScrollPanel[k]:GetVBar():SetSize(0,0)

                local DButtonScroll = {}
                for id, v in pairs( RPTGetFineByCategory(DButton1[k].FineName, Boolen) ) do 
                    DButtonScroll[id] = vgui.Create("DButton", ParentDScrollPanel[k])
                    DButtonScroll[id]:SetSize(0,RpRespY*0.05)
                    DButtonScroll[id]:SetText("")
                    DButtonScroll[id]:SetFont("rpt_font_7")
                    DButtonScroll[id]:SetTextColor(Realistic_Police.Colors["white"])
                    DButtonScroll[id]:Dock(TOP)
                    DButtonScroll[id]:DockMargin(3,4,0,0)
                    DButtonScroll[id].Paint = function(self,w,h) 
                        if self:IsHovered() then 
                            surface.SetDrawColor( Realistic_Police.Colors["gray50"] )
                            surface.DrawRect( 0, 0, w, h )
                            surface.SetDrawColor(Realistic_Police.Colors["gray60"])
                            surface.DrawOutlinedRect( 0, 0, w, RpRespY*0.05 )
                        else 
                            surface.SetDrawColor( Realistic_Police.Colors["gray50"] )
                            surface.DrawRect( 0, 0, w, h )
                            surface.SetDrawColor(Realistic_Police.Colors["gray60"])
                            surface.DrawOutlinedRect( 0, 0, w, RpRespY*0.05 )
                        end 
                        draw.DrawText("  "..(v.Name or ""), "rpt_font_7", DButtonScroll[id]:GetWide()/2.05, RpRespY*0.013,  Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER)
                    end
                    DButtonScroll[id].DoClick = function()
                        if not IsValid(RPTCheckbox[id]) then return end
                        
                        if not table.HasValue(TableFiningSytem, v.Name) then 
                            if #TableFiningSytem < Realistic_Police.MaxPenalty then
                                table.insert(TableFiningSytem, v.Name)
                                RPTCheckbox[id]:SetChecked(true)
                            else 
                                table.RemoveByValue(TableFiningSytem, v.Name)
                                RPTCheckbox[id]:SetChecked(false)
                                RealisticPoliceNotify(Realistic_Police.GetSentence("richSanctions"))
                            end
                        else 
                            table.RemoveByValue(TableFiningSytem, v.Name)
                            RPTCheckbox[id]:SetChecked(false) 
                        end 
                        RPTMoney = 0 
                        for k,v in pairs(Realistic_Police.FiningPolice) do 
                            if table.HasValue(TableFiningSytem, v.Name) then 
                                RPTMoney = RPTMoney + v.Price
                            end 
                        end    
                    end 
                    
                    RPTCheckbox[id] = vgui.Create( "DCheckBox", DButtonScroll[id] )
                    RPTCheckbox[id]:SetPos( RpRespX*0.01, RpRespY*0.02 ) 
                    RPTCheckbox[id]:SetChecked( false )
                    RPTCheckbox[id].OnChange = function(val)
                        if IsValid(RPTCheckbox[id]) then
                            if not table.HasValue(TableFiningSytem, v.Name) then 
                                if #TableFiningSytem < Realistic_Police.MaxPenalty then
                                    table.insert(TableFiningSytem, v.Name)
                                    RPTCheckbox[id]:SetChecked(true)
                                else 
                                    table.RemoveByValue(TableFiningSytem, v.Name)
                                    RPTCheckbox[id]:SetChecked(false)
                                    RealisticPoliceNotify(Realistic_Police.GetSentence("richSanctions"))
                                end
                            else 
                                table.RemoveByValue(TableFiningSytem, v.Name)
                                RPTCheckbox[id]:SetChecked(false) 
                            end 
                        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

                        RPTMoney = 0 
                        for k,v in pairs(Realistic_Police.FiningPolice) do 
                            if table.HasValue(TableFiningSytem, v.Name) then 
                                RPTMoney = RPTMoney + v.Price
                            end 
                        end 
                    end 
                    for _,name in pairs(TableFiningSytem) do 
                        if name == v.Name then
                            if IsValid(RPTCheckbox[id]) then
                                RPTCheckbox[id]:SetChecked(true) 
                            end
                        end 
                    end 
                end 
            else 
                DButton1[k].Extend = false 
                DButton1[k]:SizeTo(DButton1[k]:GetWide(), RpRespY*0.05, 0.5, 0, -1, function()
                    ParentDScrollPanel[k]:Remove()
                end )
            end 
        end 
    end 


    local DButtonAccept = vgui.Create("DButton", RPTFFrame)
    DButtonAccept:SetSize(RpRespX*0.271, RpRespY*0.05)
    DButtonAccept:SetPos(RpRespX*0.005, RpRespY*0.5375)
    DButtonAccept:SetText(Realistic_Police.GetSentence("confirm").." ( "..RPTMoney.."  $ )")
    DButtonAccept:SetFont("rpt_font_7")
    DButtonAccept:SetTextColor(Realistic_Police.Colors["white"])
    DButtonAccept.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["black25"] )
        surface.DrawRect( 5, 0, w-10, h )
        DButtonAccept:SetText(Realistic_Police.GetSentence("confirm").." ( "..RPTMoney.."  $ )")
    end 
    DButtonAccept.DoClick = function()
        if istable(TableFiningSytem) && #TableFiningSytem != 0 then
            local StringToSend = ""
            for k,v in pairs(TableFiningSytem) do 
                StringToSend = StringToSend.."§"..v 
            end 
            net.Start("RealisticPolice:FiningSystem")
                net.WriteString("SendFine")
                net.WriteString(StringToSend)
            net.SendToServer()
            RPTFFrame:SlideUp(0.7)
        else 
            RealisticPoliceNotify(Realistic_Police.GetSentence("mustSelectPenality"))
        end 
    end 

    local RPTClose = vgui.Create("DButton", RPTFFrame)
    RPTClose:SetSize(RpRespX*0.03, RpRespY*0.028)
    RPTClose:SetPos(RPTFFrame:GetWide()*0.878, RPTFFrame:GetTall()*0.0068)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTFFrame:Remove()
        Realistic_Police.Clic()
        net.Start("RealisticPolice:FiningSystem")
            net.WriteString("StopFine")
        net.SendToServer()
    end
end

net.Receive("RealisticPolice:FiningSystem", function()
    local Table = net.ReadTable() or {}
    local RpRespX, RpRespY = ScrW(), ScrH()

    local RPTValue = 0
    local RPTTarget = 300
    local speed = 10
    local RPTActivate = false 
    local Amount = 0 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 824e54f557a929d58164cd0e8660903c2add566e6db5c7cee888a78be008582c

    for k,v in pairs(Realistic_Police.FiningPolice) do 
        if table.HasValue(Table, v.Name) then 
            Amount = Amount + v.Price
        end 
    end     

    if IsValid(RPTFFrame) then RPTFFrame:Remove() end 
    RPTFFrame = vgui.Create("DFrame")
	RPTFFrame:SetSize(RpRespX*0.28, RpRespY*0.602)
    RPTFFrame:Center()
	RPTFFrame:ShowCloseButton(false)
	RPTFFrame:SetDraggable(false)
	RPTFFrame:SetTitle("")
    RPTFFrame:MakePopup()
    RPTFFrame.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime( ), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )

        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( 0, 0, w + 10, h*0.074 )

        surface.SetDrawColor( Realistic_Police.Colors["gray60"] )
        surface.DrawRect( RpRespX*0.005,  RpRespY*0.04, w*0.97, h*0.918 )

        surface.SetDrawColor( Realistic_Police.Colors["black15200"] )
        surface.DrawOutlinedRect( 0, 0, w, h )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 81b6ccfc8bd06047ce7ef7dc10c3a113309b5da20fe90d8176bf659c5c7418c5
        
        draw.DrawText(Realistic_Police.GetSentence("fineBook"), "rpt_font_9", RpRespX*0.005, RpRespY*0.007, Color(Realistic_Police.Colors["gray220"].r, Realistic_Police.Colors["gray220"].g, Realistic_Police.Colors["gray220"].b, RPTValue), TEXT_ALIGN_LEFT)
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 824e54f557a929d58164cd0e8660903c2add566e6db5c7cee888a78be008582c

    local RPTScroll = vgui.Create("DScrollPanel", RPTFFrame)
    RPTScroll:SetSize(RpRespX*0.27, RpRespY*0.496)
    RPTScroll:SetPos(RpRespX*0.005, RpRespY*0.04)
    RPTScroll.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["gray60"] )
        surface.DrawRect( 0, 0, w, h )
    end
    local sbar = RPTScroll:GetVBar()
    sbar:SetSize(0,0)

    for k,v in pairs(Table) do 
        DButton1 = vgui.Create("DButton", RPTScroll)
        DButton1:SetSize(0,RpRespY*0.05)
        DButton1:SetText(v.." ("..DarkRP.formatMoney(GetAmountByName(v))..")")
        DButton1:SetFont("rpt_font_7")
        DButton1:SetTextColor(Realistic_Police.Colors["white"])
        DButton1:Dock(TOP)
        DButton1:DockMargin(0,5,0,0)
        DButton1.Paint = function(self,w,h) 
            surface.SetDrawColor( Realistic_Police.Colors["black25"] )
            surface.DrawRect( 5, 0, w-10, h )
        end
    end 

    local DButtonBuy = vgui.Create("DButton", RPTFFrame)
    DButtonBuy:SetSize(RpRespX*0.27, RpRespY*0.05)
    DButtonBuy:SetPos(RpRespX*0.005, RpRespY*0.5375)
    DButtonBuy:SetText(Realistic_Police.GetSentence("payFine").." : "..DarkRP.formatMoney(Amount))
    DButtonBuy:SetFont("rpt_font_7")
    DButtonBuy:SetTextColor(Realistic_Police.Colors["white"])
    DButtonBuy.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Police.Colors["green"] )
        surface.DrawRect( 5, 0, w-10, h )

        surface.SetDrawColor( Realistic_Police.Colors["green"] )
        surface.DrawOutlinedRect( 5, 0, w-10, h )
    end 
    DButtonBuy.DoClick = function() 
        if LocalPlayer():getDarkRPVar("money") >= Amount then 
            net.Start("RealisticPolice:FiningSystem")
                net.WriteString("BuyFine")
            net.SendToServer()
            RPTFFrame:SlideUp(0.7)
        else 
            RealisticPoliceNotify(Realistic_Police.GetSentence("cantAffordFine"))
        end
    end     

    local RPTClose = vgui.Create("DButton", RPTFFrame)
    RPTClose:SetSize(RpRespX*0.03, RpRespY*0.028)
    RPTClose:SetPos(RPTFFrame:GetWide()*0.878, RPTFFrame:GetTall()*0.0068)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTFFrame:Remove()
        Realistic_Police.Clic()
        net.Start("RealisticPolice:FiningSystem")
            net.WriteString("RefuseFine")
        net.SendToServer()
    end 
end ) 
]=])
A("addons/gms_police/lua/","realistic_police/client/cl_rpt_firefox.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

function Realistic_Police.FireFox(RPTFrame)
    -- Client 32 bits (SunsetUI) : pas de navigateur dans le jeu (mémoire ->
    -- crash), la page s'ouvre dans l'overlay Steam
    if SunsetUI and SunsetUI.UseLua() then
        gui.OpenURL("https://www.google.com/")
        return
    end

    local RpRespX, RpRespY = ScrW(), ScrH()

    local RPTValue = 100
    local RPTTarget = 300
    local speed = 4

    local RPTMenu = vgui.Create("DFrame", RPTFrame)
	RPTMenu:SetSize(RpRespX*0.794, RpRespY*0.8)
    RPTMenu:SetPos(0, 0)
	RPTMenu:ShowCloseButton(false)
	RPTMenu:SetDraggable(false)
	RPTMenu:SetTitle("")
    RPTMenu.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime(), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( 0, 0, w + 10, h*0.05 )
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

    local html = vgui.Create("DHTML", RPTMenu)
    html:Dock(FILL)
    html:OpenURL("https://www.google.com/")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    local RPTClose = vgui.Create("DButton", RPTMenu)
    RPTClose:SetSize(RpRespX*0.0295, RpRespY*0.025)
    RPTClose:SetPos(RPTMenu:GetWide()*0.96, RPTMenu:GetTall()*0.005)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTMenu:Remove()
        Realistic_Police.Clic()
    end   
end 
]=])
A("addons/gms_police/lua/","realistic_police/client/cl_rpt_fonts.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

surface.CreateFont("rpt_font_1", {
  font = "License Plate", 
  size = 30*(ScrH()/1080), 
  weight = 1000,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rpt_font_2", {
  font = "License Plate", 
  size = 24*(ScrH()/1080), 
  weight = 1000,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rpt_font_3", {
  font = "License Plate", 
  size = 30*(ScrH()/1080), 
  weight = 1000,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rpt_font_4", {
  font = "License Plate", 
  size = 24*(ScrH()/1080), 
  weight = 1000,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rpt_font_5", {
  font = "Arial",
  size = 16.8*(ScrH()/1080),
  weight = 550,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_6", {
  font = "Circular Std Medium",
  size = 22.5*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_7", {
  font = "Circular Std Medium",
  size = ScrH()*0.021,
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_8", {
  font = "Circular Std Medium",
  size = 20*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_9", {
  font = "Circular Std Medium",
  size = 24*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_10", {
  font = "Circular Std Medium",
  size = 36*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30187217ccdc50fd5530f4e6402355b19d4a46ecf3acaf433ef5b9bd546b7807

surface.CreateFont("rpt_font_11", {
  font = "Circular Std Medium",
  size = 21*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_12", {
  font = "Circular Std Medium",
  size = 75*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_13", {
  font = "Circular Std Medium",
  size = 45*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_14", {
  font = "Circular Std Medium",
  size = 15*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_15", {
  font = "Circular Std Medium",
  size = 24*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_16", {
  font = "Circular Std Medium",
  size = 15*(ScrH()/1080),
  weight = 0,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_17", {
  font = "Circular Std Medium",
  size = 21*(ScrH()/1080),
  weight = 550,
  antialias = true,
  extended = true
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

surface.CreateFont("rpt_font_18", {
  font = "Circular Std Medium", 
  size = 24*(ScrH()/1080), 
  weight = 0,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rpt_font_19", {
  font = "Circular Std Medium", 
  size = 18*(ScrH()/1080), 
  weight = 0,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rpt_font_20", {
  font = "LEMON MILK",
  size = 20*(ScrH()/1080),
  weight = 800,
  antialias = true,
  extended = true
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

surface.CreateFont("rpt_font_21", {
  font = "Poiret One",
  size = 21*(ScrH()/1080),
  weight = 800,
  antialias = true,
  extended = true
})

surface.CreateFont("rpt_font_22", {
  font = "Circular Std Medium",
  size = 180*(ScrH()/1080),
  weight = 0,
  blursize = 0,
	scanlines = 0,
	extended = true,
	shadow = true,
})

surface.CreateFont("rpt_font_23", {
  font = "Circular Std Medium",
  size = 80*(ScrH()/1080),
  weight = 0,
  blursize = 0,
	scanlines = 0,
	extended = true,
	shadow = true,
})

surface.CreateFont("rpt_notify_24", {
	font = "Arial", 
	size = 100*(ScrH()/1080), 
	weight = 1000,
	antialias = true,
	extended = true, 
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30187217ccdc50fd5530f4e6402355b19d4a46ecf3acaf433ef5b9bd546b7807
]=])

