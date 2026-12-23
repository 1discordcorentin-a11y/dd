-- oink.industries
-- lua source: addons/zeros_yeastbeast/lua/zyb_languages/sh_zyb_language_ru.lua
zyb = zyb or {}
zyb.language = zyb.language or {}
zyb.language.General = zyb.language.General or {}
zyb.language.NPC = zyb.language.NPC or {}

zyb.language.VGUI = zyb.language.VGUI or {}

if (zyb.config.SelectedLanguage == "ru") then

    zyb.language.General["Distillery"] = "Установка для перегонки"
    zyb.language.General["MissingCooler"] = "Отсутствует кулер!"
    zyb.language.General["MissingCondenser"] = "Отсутствует конденсатор!"
    zyb.language.General["YeastStew"] = "Сусло"
    zyb.language.General["Fuel"] = "Топливо"
    zyb.language.General["Depressurize"] = "Сбросьте давление"
    zyb.language.General["Condenser"] = "Конденсатор"
    zyb.language.General["Cooler"] = "Кулер"
    zyb.language.General["ReleaseWater"] = "Выпуск воды"
    zyb.language.General["Fermentation Barrel"] = "Бочка брожения"
    zyb.language.General["Yeast"] = "Дрожжи"
    zyb.language.General["Sugar"] = "Сахар"
    zyb.language.General["Water"] = "Вода"
    zyb.language.General["Shakeit"] = "Тряси это!"
    zyb.language.General["Fermenting"] = "Брожение!"
    zyb.language.General["Cleanit"] = "Очисти это!"
    zyb.language.General["NoMoney"] = "У вас недостаточно денег!"
    zyb.language.General["BuyInfo"] = "Вы купили $ItemName за $Currency$ItemPrice!"
    zyb.language.General["SellInfo"] = "Вы продали $ItemName за $Currency$ItemPrice!"
    zyb.language.General["ConstrtuctionCancelled"] = "Строительство отменено!"
    zyb.language.General["MoonshineJars"] = "Самогонные банки!"
    zyb.language.General["Collect"] = "Собрать"
    zyb.language.General["Extract"] = "Извлечь"
    zyb.language.General["Inventoryempty"] = "Самогонный инвентарь пуст!"


    zyb.language.NPC["MoonshineBuyer"] = "Скупщик самогона"
    zyb.language.NPC["Jar"] = "Банка"
    zyb.language.NPC["NoMoonshine"] = "Приходи когда у тебя появиться самогон для меня!"
    zyb.language.NPC["WrongJob"] = "Неверная работа!"
    zyb.language.NPC["SellInfo"] = "Вы продали $Amount банок самогона за $Currency$MoneyAmount!"

    zyb.language.VGUI["Speed"] = "Скорость"
    zyb.language.VGUI["Production"] = "Производство"
    zyb.language.VGUI["Ranks"] = "Ранги"
    zyb.language.VGUI["UpgradeLimitReached"] = "Достигнут лимит улучшений!"
    zyb.language.VGUI["UpgradeTypeLimitReached"] = "Вы не можете иметь более одного улучшения того же типа!"
    zyb.language.VGUI["UpgradeMenu"] = "Меню модернизации"
    zyb.language.VGUI["Shop"] = "Магазин"
    zyb.language.VGUI["Installed"] = "Установлено"
    zyb.language.VGUI["Buy"] = "Купить"
    zyb.language.VGUI["Sell"] = "Продать"
end

