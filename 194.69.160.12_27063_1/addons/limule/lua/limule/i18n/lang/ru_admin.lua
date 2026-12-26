-- oink.industries
-- lua source: addons/limule/lua/limule/i18n/lang/ru_admin.lua
-- Админ-моды и инструменты администратора: наказания, временные ранги, ситы, журналы, Здоровье, настройки.
Limule.Lang("limule", "ru", {
    error = {
        adapters = {
            bad_duration = "Неверная длительность: {minutes}.",
            bad_steamid = "Неверный SteamID: {text}.",
            no_sits = "bAdminSits не установлен на этом сервере.",
            sit_failed = "bAdminSits не смог открыть сит: {reason}",
        },
        cmd = {
            immune = "Нельзя выбрать {name}: его ранг защищает его.",
        },
    },
    adapters = {
        kicked = "Вы выгнаны с сервера.",
        banned = "Вы забанены на сервере.",
        forever = "навсегда",
        for_minutes = "{n} мин",
        no_reason = "без причины",
    },
    activity = {
        sanction_kick = "{name} выгнан игроком {admin}: {reason}",
        sanction_ban = "{name} забанен игроком {admin} ({duration}): {reason}",
        sanction_mute = "{name} лишён чата игроком {admin} ({duration}): {reason}",
        sanction_unmute = "{name} снова может писать (снял {admin})",
        sanction_gag = "Микрофон {name} отключён игроком {admin} ({duration}): {reason}",
        sanction_ungag = "Микрофон {name} снова включён (снял {admin})",
        temp_rank = "{name} получает ранг {group} на {duration} (затем {back})",
        temp_rank_end = "Ранг {group} у {name} закончился: снова {back}",
        sit_started = "{admin} открыл сит",
        sit_ended = "Сит {admin} закрыт",
    },
    doctor = {
        tool_blogs = "bLogs: журнал LimuleLib отправляется",
        tool_blogs_detail = "Категория LimuleLib > Activity в меню bLogs.",
        tool_mlogs = "mLogs: журнал LimuleLib отправляется",
        tool_mlogs_detail = "Категория LimuleLib в mLogs.",
        tool_plogs = "pLogs: журнал LimuleLib отправляется",
        tool_plogs_detail = "Категория LimuleLib в pLogs.",
        tool_openperms = "OpenPermissions: права LimuleLib в списке",
        tool_openperms_detail = "Отмеченная или зачёркнутая галочка в его меню важнее админ-мода.",
        tool_sits = "bAdminSits найден",
        tool_sits_detail = "Уведомления аддонов ждут конца сита.",
        logs_off = "Отправка выключена в настройках LimuleLib (Админ-моды > Отправлять в аддоны логов).",
        openperms_waiting = "OpenPermissions не готов: прав LimuleLib в нём нет.",
        openperms_fix = "Установи его аддон настроек (OpenPermissions Config), затем смени карту.",
    },
    cfg = {
        cat_admin = "Админ-моды",
        adminmod_cmds = "Команды в меню админ-модов",
        adminmod_cmds_desc = "Команды аддонов появляются в меню ULX, SAM и sAdmin (со следующей смены карты).",
        logs_forward = "Отправлять в аддоны логов",
        logs_forward_desc = "Журнал активности и изменения настроек также уходят в bLogs, mLogs или pLogs.",
        sit_hold = "Без уведомлений во время сита",
        sit_hold_desc = "С bAdminSits: уведомления аддонов ждут конца сита (кроме ошибок).",
    },
})

