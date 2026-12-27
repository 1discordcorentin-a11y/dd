-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_d93fcdc94a22.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_ptbr.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if (zmlab2.config.SelectedLanguage == "ptbr") then
    zmlab2.language["YouDontOwnThis"] = "Você não é o dono desta entidade!"
    zmlab2.language["Minutes"] = "Minutos"
    zmlab2.language["Seconds"] = "Segundos"
    zmlab2.language["CratePickupFail"] = "A caixa está vazia!"
    zmlab2.language["CratePickupSuccess"] = "Coletou $MethAmount $MethName, Qualidade: $MethQuality%"
    zmlab2.language["Interaction_Fail_Job"] = "Job incorreta!"
    zmlab2.language["Interaction_Fail_Dropoff"] = "Você tá no ponto errado mané!"
    zmlab2.language["Dropoff_assinged"] = "Ponto de entrega marcado!"
    zmlab2.language["Dropoff_cooldown"] = "Volte mais tarde!"
    zmlab2.language["Equipment"] = "Equipamentos"
    zmlab2.language["Equipment_Build"] = "Construir"
    zmlab2.language["Equipment_Move"] = "Mover"
    zmlab2.language["Equipment_Repair"] = "Reparar"
    zmlab2.language["Equipment_Remove"] = "Remover"
    zmlab2.language["NotEnoughMoney"] = "Dinheiro insuficiente!"
    zmlab2.language["ExtinguisherFail"] = "O objeto não esta pegando fogo!"
    zmlab2.language["Start"] = "Iniciar"
    zmlab2.language["Drop"] = "Drop"
    zmlab2.language["Move Liquid"] = "Mover o liquido"
    zmlab2.language["Frezzer_NeedTray"] = "Nenhuma bandeja disponível!"
    zmlab2.language["ERROR"] = "ERRO"
    zmlab2.language["SPACE"] = "Aperte espaço"
    zmlab2.language["NPC_InteractionFail01"] = "Rala daqui o pé rapado! [Job Errada]"
    zmlab2.language["NPC_InteractionFail02"] = "Você não tá com o produto!"
    zmlab2.language["NPC_InteractionFail03"] = "Os meus pontos de entregas tão tudo cheio, volta mais tarde."
    zmlab2.language["PoliceWanted"] = "Venda de metanfetamina!"
    zmlab2.language["MissingCrate"] = "Você não tem nenhuma caixa!"
    zmlab2.language["Storage"] = "Armazém"
    zmlab2.language["ItemLimit"] = "Você atingiu o limite de $ItemName!"
    zmlab2.language["TentFoldInfo01"] = "Quer mesmo remover a tenda?"
    zmlab2.language["TentFoldInfo02"] = "Todos os equipamentos dentro da tenda serão removidos!"
    zmlab2.language["TentFoldAction"] = "Dobrar"
    zmlab2.language["TentType_None"] = "NENHUM"
    zmlab2.language["TentAction_Build"] = "CONSTRUIR"
    zmlab2.language["TentBuild_Info"] = "Limpe a área!"
    zmlab2.language["TentBuild_Abort"] = "Algo estava no caminho!"
    zmlab2.language["Enabled"] = "Habilitado"
    zmlab2.language["Disabled"] = "Desabilitado"
    zmlab2.language["MethTypeRestricted"] = "Você não pode fabricar esse tipo de metanfetamina!"
    zmlab2.language["SelectMethType"] = "Selecione o tipo de metanfetamina"
    zmlab2.language["SelectTentType"] = "Selecione o tipo de tenda"
    zmlab2.language["LightColor"] = "Cor da luz"
    zmlab2.language["Cancel"] = "Cancelar"
    zmlab2.language["Deconstruct"] = "Desconstruir"
    zmlab2.language["Construct"] = "Construir"
    zmlab2.language["Choosepostion"] = "Escolha uma nova posição"
    zmlab2.language["ChooseMachine"] = "Escolha uma maquina"
    zmlab2.language["Extinguish"] = "Apagar fogo"
    zmlab2.language["PumpTo"] = "Bombear para"
    zmlab2.language["ConstructionCompleted"] = "Construção completa!"
    zmlab2.language["Duration"] = "Duração"
    zmlab2.language["Amount"] = "Quantidade"
    zmlab2.language["Difficulty"] = "Dificuldade"
    zmlab2.language["Money"] = "Dinheiro"
    zmlab2.language["Difficulty_Easy"] = "Fácil"
    zmlab2.language["Difficulty_Medium"] = "Médio"
    zmlab2.language["Difficulty_Hard"] = "Difícil"
    zmlab2.language["Difficulty_Expert"] = "Expert"
    zmlab2.language["Connected"] = "Conectado!"
    zmlab2.language["Missed"] = "Errou!"

    // Tent Config
    // Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
    zmlab2.language["tent01_title"] = "Vamonos Pest Tenda - Pequena"
    zmlab2.language["tent01_desc"] = "Essa tenda tem espaço para 6 maquinas."
    zmlab2.language["tent02_title"] = "Vamonos Pest Tenda - Media"
    zmlab2.language["tent02_desc"] = "Essa tenda tem espaço para 9 maquinas."
    zmlab2.language["tent03_title"] = "Vamonos Pest Tenda - Grande"
    zmlab2.language["tent03_desc"] = "Essa tenda tem espaço para 16 maquinas."
    zmlab2.language["tent04_title"] = "Castelo Crystale"
    zmlab2.language["tent04_desc"] = "Algum mané roubou isso do circo, tem espaço pra 24 maquinas"

    // Equipment Config
    zmlab2.language["ventilation_title"] = "Ventilação"
    zmlab2.language["ventilation_desc"] = "Limpa as áreas por perto da poluição."
    zmlab2.language["storage_title"] = "Armazém"
    zmlab2.language["storage_desc"] = "Tem produtos químicos e equipamentos."
    zmlab2.language["furnace_title"] = "Forno"
    zmlab2.language["furnace_desc"] = "Usado para aquecer o ácido."
    zmlab2.language["mixer_title"] = "Batedor"
    zmlab2.language["mixer_desc"] = "Usado para misturar os componentes."
    zmlab2.language["filter_title"] = "Filtro"
    zmlab2.language["filter_desc"] = "Usado para remover impurezas da mistura final."
    zmlab2.language["filler_title"] = "Despejador"
    zmlab2.language["filler_desc"] = "Usado para preencher as bandejas com metanfetamina."
    zmlab2.language["frezzer_title"] = "Geladeira"
    zmlab2.language["frezzer_desc"] = "Usado para consolidar a mistura da metanfetamina."
    zmlab2.language["packingtable_title"] = "Empacotadora"
    zmlab2.language["packingtable_desc"] = "Usada para quebrar/embalar a metanfetamina."

    // Storage Config
    zmlab2.language["acid_title"] = "Ácido Hydrofluoric"
    zmlab2.language["acid_desc"] = "Um catalisador para aumentar os níveis de reação."
    zmlab2.language["methylamine_title"] = "Metilamina"
    zmlab2.language["methylamine_desc"] = "Metilamina (CH3NH2) é um composto orgânico usado na fabricação da metanfetamina."
    zmlab2.language["aluminum_title"] = "Aluminio"
    zmlab2.language["aluminum_desc"] = "Aluminio é usado como um reagente químico para reduzir as impurezas."
    zmlab2.language["lox_title"] = "Oxigénio líquido"
    zmlab2.language["lox_desc"] = "Oxigénio líquido é usado na Geladeira para consolidar a mistura da metanfetamina."
    zmlab2.language["crate_title"] = "Caixa"
    zmlab2.language["crate_desc"] = "Usada para transportar grandes quantidades de metanfetamina."
    zmlab2.language["palette_title"] = "Pallet"
    zmlab2.language["palette_desc"] = "Usada para transportar grandes quantidades de metanfetamina."
    zmlab2.language["crusher_title"] = "Quebra Gelo"
    zmlab2.language["crusher_desc"] = "Quebra e empacota a metanfetamina automaticamente quando instalado na Empacotadora."

    // Meth Config
    // Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
    zmlab2.language["meth_title"] = "Metanfetamina"
    zmlab2.language["meth_desc"] = "Produto genérico das ruas."
    zmlab2.language["bluemeth_title"] = "Cristal Azul"
    zmlab2.language["bluemeth_desc"] = "A formula original do Heisenberg."
    zmlab2.language["kalaxi_title"] = "Cristal Kalaxiano"
    zmlab2.language["kalaxi_desc"] = "O Cristal Kalaxiano é bem similar a muitas drogas, seu efeito principal e causar prazer nas pessoas."
    zmlab2.language["glitter_title"] = "Glitter"
    zmlab2.language["glitter_desc"] = "Glitter é uma droga altamente psicodélica e recente chegada às ruas de Night City. É uma coisa realmente forte, mesmo para os maiores noiados de Night City."
    zmlab2.language["kronole_title"] = "Kronole"
    zmlab2.language["kronole_desc"] = "Kronole é uma droga de rua vendida a bordo do Snowpiercer no mercado negro. A droga tem a capacidade de bloquear os receptores da dor, o Kronole é tão poderoso que bloqueia todos os sentimentos, não apenas a dor."
    zmlab2.language["melange_title"] = "Melange"
    zmlab2.language["melange_desc"] = "Melange (Spice) é uma droga capaz de prolongar a vida, profere vitalidade e consciência aumentadas e desbloquear a presciência em alguns humanos."
    zmlab2.language["mdma_title"] = "MDMA"
    zmlab2.language["mdma_desc"] = "MDMA foi desenvolvido em 1912 pela Merck. Foi usado para aprimorar a psicoterapia no início da década de 1970 e virou uma droga popular nas ruas em 1980."

    // Update 1.0.5
    zmlab2.language["tent05_title"] = "Round Tent"
    zmlab2.language["tent05_desc"] = "This round tent provides room for 8 machines."

	-- Update 1.3.2
    zmlab2.language["Won"] = "Won"
	zmlab2.language["Lost"] = "Lost"
    zmlab2.language["Remember"] = "Remember!"
	zmlab2.language["Repeat"] = "Repeat!"
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_ru.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if zmlab2.config.SelectedLanguage == "ru" then
	zmlab2.language[ "YouDontOwnThis" ] = "Тебе это не принадлежит!"
	zmlab2.language[ "Minutes" ] = "Минуты"
	zmlab2.language[ "Seconds" ] = "Секунды"
	zmlab2.language[ "CratePickupFail" ] = "Ящик пуст!"
	zmlab2.language[ "CratePickupSuccess" ] = "Собранно $MethAmount $MethName, Качество: $MethQuality%"
	zmlab2.language[ "Interaction_Fail_Job" ] = "У вас нет подходящей работы, чтобы взаимодействовать с этим!"
	zmlab2.language[ "Interaction_Fail_Dropoff" ] = "Эта точка продажи не назначена вам!"
	zmlab2.language[ "Dropoff_assinged" ] = "Продажа назначена!"
	zmlab2.language[ "Dropoff_cooldown" ] = "Перезарядки продажи!"
	zmlab2.language[ "Equipment" ] = "Оборудование"
	zmlab2.language[ "Equipment_Build" ] = "Построить"
	zmlab2.language[ "Equipment_Move" ] = "Передвинуть"
	zmlab2.language[ "Equipment_Repair" ] = "Починить"
	zmlab2.language[ "Equipment_Remove" ] = "Удалить"
	zmlab2.language[ "NotEnoughMoney" ] = "У тебя не хватает денег!"
	zmlab2.language[ "ExtinguisherFail" ] = "Объект не горит!"
	zmlab2.language[ "Start" ] = "Начать"
	zmlab2.language[ "Drop" ] = "Выбросить"
	zmlab2.language[ "Move Liquid" ] = "Передвинуть жидкость"
	zmlab2.language[ "Frezzer_NeedTray" ] = "Подноса с размороженным метамфетамином не найдено!"
	zmlab2.language[ "ERROR" ] = "ОШИБКА"
	zmlab2.language[ "SPACE" ] = "Нажмите SPACE"
	zmlab2.language[ "NPC_InteractionFail01" ] = "Я не имею дела с незнакомцами! [Неправильная работа]"
	zmlab2.language[ "NPC_InteractionFail02" ] = "У тебя нет никакого метамфетамина!"
	zmlab2.language[ "NPC_InteractionFail03" ] = "У меня нет свободного места для продажи, вернитесь позже."
	zmlab2.language[ "PoliceWanted" ] = "Продать метамфетамин!"
	zmlab2.language[ "MissingCrate" ] = "Неизвестный ящик"
	zmlab2.language[ "Storage" ] = "МЕСТО ХРАНЕНИЯ"
	zmlab2.language[ "ItemLimit" ] = "Вы достигли предела сущности для $ItemName!"
	zmlab2.language[ "TentFoldInfo01" ] = "Вы уверены, что хотите убрать палатку?"
	zmlab2.language[ "TentFoldInfo02" ] = "Любое оборудование внутри тоже будет удалено!"
	zmlab2.language[ "TentFoldAction" ] = "СОГНУТЬ"
	zmlab2.language[ "TentType_None" ] = "НИКТО"
	zmlab2.language[ "TentAction_Build" ] = "ПОСТАВИТЬ"
	zmlab2.language[ "TentBuild_Info" ] = "Пожалуйста, очистите территорию!"
	zmlab2.language[ "TentBuild_Abort" ] = "Что-то мешает!"
	zmlab2.language[ "Enabled" ] = "Включено"
	zmlab2.language[ "Disabled" ] = "Выключено"
	zmlab2.language[ "MethTypeRestricted" ] = "Вам не разрешается делать этот тип метамфетамина!"
	zmlab2.language[ "SelectMethType" ] = "Выбрать тип метамфетамина"
	zmlab2.language[ "SelectTentType" ] = "Выберите тип палатки"
	zmlab2.language[ "LightColor" ] = "Светлый цвет"
	zmlab2.language[ "Cancel" ] = "Отменить"
	zmlab2.language[ "Deconstruct" ] = "Разобрать"
	zmlab2.language[ "Construct" ] = "Построить"
	zmlab2.language[ "Choosepostion" ] = "Выберите новую позицию"
	zmlab2.language[ "ChooseMachine" ] = "Выберите машину"
	zmlab2.language[ "Extinguish" ] = "Потушить"
	zmlab2.language[ "PumpTo" ] = "Насос, чтобы"
	zmlab2.language[ "ConstructionCompleted" ] = "Строительство завершено!"
	zmlab2.language[ "Duration" ] = "Продолжительность"
	zmlab2.language[ "Amount" ] = "Количество"
	zmlab2.language[ "Difficulty" ] = "Сложность"
	zmlab2.language[ "Money" ] = "Деньги"
	zmlab2.language[ "Difficulty_Easy" ] = "Легко"
	zmlab2.language[ "Difficulty_Medium" ] = "Средне"
	zmlab2.language[ "Difficulty_Hard" ] = "Сложно"
	zmlab2.language[ "Difficulty_Expert" ] = "Эксперт"
	zmlab2.language[ "Connected" ] = "Подключен!"
	zmlab2.language[ "Missed" ] = "Промах!"
	-- Tent Config
	-- Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
	zmlab2.language[ "tent01_title" ] = "Vamonos Pest Tent - Маленькая"
	zmlab2.language[ "tent01_desc" ] = "В этой небольшой палатке предусмотрено место для 6 машин."
	zmlab2.language[ "tent02_title" ] = "Vamonos Pest Tent - Средняя"
	zmlab2.language[ "tent02_desc" ] = "В этой палатке среднего размера предусмотрено место для 9 машин."
	zmlab2.language[ "tent03_title" ] = "Vamonos Pest Tent - Большая"
	zmlab2.language[ "tent03_desc" ] = "В этой большой палатке предусмотрено место для 16 машин."
	zmlab2.language[ "tent04_title" ] = "Crystale Castle"
	zmlab2.language[ "tent04_desc" ] = "В этой кристальной палатке есть место для 24 машин."
	-- Equipment Config
	zmlab2.language[ "ventilation_title" ] = "Вентиляция"
	zmlab2.language[ "ventilation_desc" ] = "Очищает окружающую территорию от загрязнений."
	zmlab2.language[ "storage_title" ] = "Хранилище"
	zmlab2.language[ "storage_desc" ] = "Предоставляет химикаты и оборудование."
	zmlab2.language[ "furnace_title" ] = "Ториевая печь"
	zmlab2.language[ "furnace_desc" ] = "Используется для нагрева кислоты."
	zmlab2.language[ "mixer_title" ] = "Миксер"
	zmlab2.language[ "mixer_desc" ] = "Используется как основной реакционный сосуд для объединения соединений."
	zmlab2.language[ "filter_title" ] = "Фильтр"
	zmlab2.language[ "filter_desc" ] = "Используется для очистки конечной смеси для повышения ее качества."
	zmlab2.language[ "filler_title" ] = "Наполнитель"
	zmlab2.language[ "filler_desc" ] = "Используется для заполнения конечной смеси на лотках."
	zmlab2.language[ "frezzer_title" ] = "Морозилка"
	zmlab2.language[ "frezzer_desc" ] = "Используется для предотвращения дальнейшей реакции конечного раствора метамфетамина."
	zmlab2.language[ "packingtable_title" ] = "Упаковочный стол"
	zmlab2.language[ "packingtable_desc" ] = "Обеспечивает быстрый способ разбить / упаковать метамфетамин. Может вместить до 12 лотков. Может быть обновлен с помощью автоматического ледокола."
	-- Storage Config
	zmlab2.language[ "acid_title" ] = "Плавиковая кислота"
	zmlab2.language[ "acid_desc" ] = "Катализатор для увеличения скорости реакции."
	zmlab2.language[ "methylamine_title" ] = "Метиламин"
	zmlab2.language[ "methylamine_desc" ] = "Метиламин (CH3NH2) является органическим соединением и одним из основных ингредиентов для производства метамфетамина."
	zmlab2.language[ "aluminum_title" ] = "Алюминий"
	zmlab2.language[ "aluminum_desc" ] = "Алюминиевая амальгама используется в качестве химического реагента для восстановления соединений."
	zmlab2.language[ "lox_title" ] = "Жидкий кислород"
	zmlab2.language[ "lox_desc" ] = "Жидкий кислород используется во морозилке, чтобы остановить дальнейшую реакцию конечного раствора метамфетамина."
	zmlab2.language[ "crate_title" ] = "Транспортная скорость"
	zmlab2.language[ "crate_desc" ] = "Используется для транспортировки большого количества метамфетамина."
	zmlab2.language[ "palette_title" ] = "Палитра"
	zmlab2.language[ "palette_desc" ] = "Используется для транспортировки большого количества метамфетамина."
	zmlab2.language[ "crusher_title" ] = "Ледокол"
	zmlab2.language[ "crusher_desc" ] = "Автоматически разламывает и упаковывает метамфетамин при установке на упаковочный стол."
	-- Meth Config
	-- Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
	zmlab2.language[ "meth_title" ] = "Метамфетамин"
	zmlab2.language[ "meth_desc" ] = "Обычный уличный метамфетамин."
	zmlab2.language[ "bluemeth_title" ] = "Кристально-Голубой"
	zmlab2.language[ "bluemeth_desc" ] = "Оригинальная формула гейзенберга."
	zmlab2.language[ "kalaxi_title" ] = "Калаксианский кристалл"
	zmlab2.language[ "kalaxi_desc" ] = "Кристаллы Калаксиана очень похожи на многие лекарства, так как кристаллы дают вам хорошее ощущение."
	zmlab2.language[ "glitter_title" ] = "Блеск"
	zmlab2.language[ "glitter_desc" ] = "Блеск-это очень психоделический наркотик, недавно появившийся на улицах города. Это действительно сильная штука, даже для самых пресыщенных жителей города."
	zmlab2.language[ "kronole_title" ] = "Кроноль"
	zmlab2.language[ "kronole_desc" ] = "Кроноль это уличный наркотик, продаваемый на черном рынке. Препарат обладает способностью блокировать болевые рецепторы, Кроноль настолько силен, что блокирует все чувства, а не только боль."
	zmlab2.language[ "melange_title" ] = "Меланж"
	zmlab2.language[ "melange_desc" ] = "Меланж (Спайс) это лекарство, способное продлить жизнь, наделить повышенной жизненной силой и осознанностью, а также раскрыть предвидение у некоторых людей."
	zmlab2.language[ "mdma_title" ] = "МДМА"
	zmlab2.language[ "mdma_desc" ] = "МДМА впервые был разработан в 1912 году компанией Мерк. Он использовался для усиления психотерапии, начиная с 1970-х годов, и стал популярным в качестве уличного наркотика в 1980-х годах."
	-- Update 1.0.5
	zmlab2.language[ "tent05_title" ] = "Round Tent"
	zmlab2.language[ "tent05_desc" ] = "This round tent provides room for 8 machines."

	-- Update 1.3.2
    zmlab2.language["Won"] = "Won"
	zmlab2.language["Lost"] = "Lost"
    zmlab2.language["Remember"] = "Remember!"
	zmlab2.language["Repeat"] = "Repeat!"
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2_languages/sh_language_tr.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.language = zmlab2.language or {}

if (zmlab2.config.SelectedLanguage == "tr") then
    zmlab2.language["YouDontOwnThis"] = "Buna sahip değilsin!"
    zmlab2.language["Minutes"] = "Dakika"
    zmlab2.language["Seconds"] = "Saniye"
    zmlab2.language["CratePickupFail"] = "Kutu boş!"
    zmlab2.language["CratePickupSuccess"] = "$MethAmount $MethName toplandı, Kalite: $MethQuality%"
    zmlab2.language["Interaction_Fail_Job"] = "Bununla etkileşime girmek için doğru meslekte değilsin!"
    zmlab2.language["Interaction_Fail_Dropoff"] = "Bu dağıtım noktası size ayarlanmamış!"
    zmlab2.language["Dropoff_assinged"] = "Dağıtım noktası ayarlandı!"
    zmlab2.language["Dropoff_cooldown"] = "Dağıtım noktası bekleme süresi!"
    zmlab2.language["Equipment"] = "Ekipman"
    zmlab2.language["Equipment_Build"] = "İnşa Et"
    zmlab2.language["Equipment_Move"] = "Hareket Ettir"
    zmlab2.language["Equipment_Repair"] = "Tamir Et"
    zmlab2.language["Equipment_Remove"] = "Kaldır"
    zmlab2.language["NotEnoughMoney"] = "Yeterli paraya sahip değilsin!"
    zmlab2.language["ExtinguisherFail"] = "Obje yanmıyor!"
    zmlab2.language["Start"] = "Başlat"
    zmlab2.language["Drop"] = "Bırak"
    zmlab2.language["Move Liquid"] = "Sıvıyı Hareket Ettir"
    zmlab2.language["Frezzer_NeedTray"] = "Sıvı meth içeren bir tepsi bulunamadı!"
    zmlab2.language["ERROR"] = "HATA"
    zmlab2.language["SPACE"] = "BOŞLUK tuşuna tıklayın"
    zmlab2.language["NPC_InteractionFail01"] = "Senin gibi garibanlarla konuşmuyorum! [Geçersiz Meslek]"
    zmlab2.language["NPC_InteractionFail02"] = "Üstünde hiç meth yok!"
    zmlab2.language["NPC_InteractionFail03"] = "Sana verebileceğim dağıtım noktası bulunmamakta, sonra tekrar gel."
    zmlab2.language["PoliceWanted"] = "Meth Satıldı!"
    zmlab2.language["MissingCrate"] = "Eksik Kutu"
    zmlab2.language["Storage"] = "DEPO"
    zmlab2.language["ItemLimit"] = "$ItemName için varlık limitine ulaştın!"
    zmlab2.language["TentFoldInfo01"] = "Çadırı kaldırmak istediğine emin misin?"
    zmlab2.language["TentFoldInfo02"] = "İçeride bulunan tüm ekipmanlar da kaldırılacak!"
    zmlab2.language["TentFoldAction"] = "KATLA"
    zmlab2.language["TentType_None"] = "HİÇ"
    zmlab2.language["TentAction_Build"] = "INŞA ET"
    zmlab2.language["TentBuild_Info"] = "Lütfen bölgeyi temizleyin!"
    zmlab2.language["TentBuild_Abort"] = "Yolda birşey vardı!"
    zmlab2.language["Enabled"] = "Aktif"
    zmlab2.language["Disabled"] = "Deaktif"
    zmlab2.language["MethTypeRestricted"] = "Bu meth türünü üretemezsin!"
    zmlab2.language["SelectMethType"] = "Meth Türünü Seçiniz"
    zmlab2.language["SelectTentType"] = "Çadır Türünü Seçiniz"
    zmlab2.language["LightColor"] = "Işık Rengini Seçiniz"
    zmlab2.language["Cancel"] = "İptal"
    zmlab2.language["Deconstruct"] = "Yık"
    zmlab2.language["Construct"] = "İnşa Et"
    zmlab2.language["Choosepostion"] = "Yeni Pozisyon Seçin"
    zmlab2.language["ChooseMachine"] = "Makine Seçin"
    zmlab2.language["Extinguish"] = "Söndür"
    zmlab2.language["PumpTo"] = "Şuna pompala"
    zmlab2.language["ConstructionCompleted"] = "İnşaat tamamlandı!"
    zmlab2.language["Duration"] = "Süre"
    zmlab2.language["Amount"] = "Miktar"
    zmlab2.language["Difficulty"] = "Zorluk"
    zmlab2.language["Money"] = "Para"
    zmlab2.language["Difficulty_Easy"] = "Kolay"
    zmlab2.language["Difficulty_Medium"] = "Orta"
    zmlab2.language["Difficulty_Hard"] = "Zor"
    zmlab2.language["Difficulty_Expert"] = "Uzman"
    zmlab2.language["Connected"] = "Bağlandı!"
    zmlab2.language["Missed"] = "Iskalandı!"

    // Tent Config
    // Note: "Vamonos Pest" and "Crystale Castle" are the names of those tents so you dont need to translate them if you dont want
    zmlab2.language["tent01_title"] = "Vamonos Pest Çadırı - Küçük"
    zmlab2.language["tent01_desc"] = "6 makine sığabilen küçük bir çadır."
    zmlab2.language["tent02_title"] = "Vamonos Pest Çadırı - Orta"
    zmlab2.language["tent02_desc"] = "9 makine sığabilen orta boy bir çadır."
    zmlab2.language["tent03_title"] = "Vamonos Pest Çadırı - Büyük"
    zmlab2.language["tent03_desc"] = "16 makine sığabilen büyük boy bir çadır."
    zmlab2.language["tent04_title"] = "Crystale Castle"
    zmlab2.language["tent04_desc"] = "24 makine sığdırabileceğin çalıntı bir sirk çadırı."

    // Equipment Config
    zmlab2.language["ventilation_title"] = "Havalandırma"
    zmlab2.language["ventilation_desc"] = "Çevrenin kirlenmesini engeller."
    zmlab2.language["storage_title"] = "Depo"
    zmlab2.language["storage_desc"] = "Kimyasal ve ekipmanları sağlar."
    zmlab2.language["furnace_title"] = "Toryum fırını"
    zmlab2.language["furnace_desc"] = "Asiti ısıtmayı sağlar."
    zmlab2.language["mixer_title"] = "Karıştırıcı"
    zmlab2.language["mixer_desc"] = "Bileşenleri karıştırmayı sağlar."
    zmlab2.language["filter_title"] = "Filtre"
    zmlab2.language["filter_desc"] = "Çıkan karışımı filtrelemeyi sağlar ve ürünün kalitesini arttırır."
    zmlab2.language["filler_title"] = "Doldurucu"
    zmlab2.language["filler_desc"] = "Dondurucu tepsilerini doldurmayı sağlar."
    zmlab2.language["frezzer_title"] = "Dondurucu"
    zmlab2.language["frezzer_desc"] = "Çıkan metanfetamini son reaksiyonunu yaşatır ve hazır hale getirir."
    zmlab2.language["packingtable_title"] = "Paketleme Masası"
    zmlab2.language["packingtable_desc"] = "Meth hazırlamayı hızlandırır. 12 tepsi sığdırabilirsin. Otomatik buz kırıcı ile güçlendirebilirsin."

    // Storage Config
    zmlab2.language["acid_title"] = "Hidroflorik Asit"
    zmlab2.language["acid_desc"] = "Reaksiyonun kaliteseini arttırabileceğin bir asit."
    zmlab2.language["methylamine_title"] = "Metilamin"
    zmlab2.language["methylamine_desc"] = "Metilamin (CH3NH2) metanfetaminin ana maddelerinden biri olan organik bir bileşendir."
    zmlab2.language["aluminum_title"] = "Aliminyum"
    zmlab2.language["aluminum_desc"] = "Aliminyum amalgam, bileşikleri azaltmak için kullanılan kimyasal reaktiftir."
    zmlab2.language["lox_title"] = "Sıvı Oksijen"
    zmlab2.language["lox_desc"] = "Sıvı oksijen metanfetaminin son adımını yani dondurmayı sağlamak için kullanılan bir bileşendir."
    zmlab2.language["crate_title"] = "Taşıma Kutusu"
    zmlab2.language["crate_desc"] = "Yüklü miktarda meth taşımak için kullanılır."
    zmlab2.language["palette_title"] = "Palet"
    zmlab2.language["palette_desc"] = "Yüklü miktarda meth taşımak için kullanılır."
    zmlab2.language["crusher_title"] = "Buz Kırıcı"
    zmlab2.language["crusher_desc"] = "Masaya gelen methi otomatik olarak kırıp paketlemeye yarar."

    // Meth Config
    // Note: Hard to say what about the meth should be translated and what not. Decide for yourself whats important here.
    zmlab2.language["meth_title"] = "Meth"
    zmlab2.language["meth_desc"] = "Sokak torbacılarının sattığı düz meth."
    zmlab2.language["bluemeth_title"] = "Kristal Mavisi"
    zmlab2.language["bluemeth_desc"] = "Heisenberg'in orijinal formülü."
    zmlab2.language["kalaxi_title"] = "Kalaksian Kristali"
    zmlab2.language["kalaxi_desc"] = "Kristaller sana aynı zevki verdiğinden dolayı Kalaksian Kristali diğer uyuşturuculara çok benzer."
    zmlab2.language["glitter_title"] = "Simli Cin"
    zmlab2.language["glitter_desc"] = "Simli Cin Night Street sokaklarında bolca bulunan saykodelik bir haptır. Gerçekten sağlam bir haptır, Night Street sivilleri bile buna dayanamıyor."
    zmlab2.language["kronole_title"] = "Kronol"
    zmlab2.language["kronole_desc"] = "Kronol Kar Küreyici içerisinde satılan bir uyuşturucu çeşididir. Kronol, vücudundaki acı reseptörlerini bile engelleyebilir, sadece acıyı da değil tüm hislerinizi engelleyebilir."
    zmlab2.language["melange_title"] = "Melanj"
    zmlab2.language["melange_desc"] = "Melanj (Baharat) ömrünüzü uzatabilen bir uyuşturucudur, size yüksek farkındalık ve yüksek enerji bahşedebilir hatta bazı insanların geleceği görmesini bile sağlayabilir."
    zmlab2.language["mdma_title"] = "Ekstazi"
    zmlab2.language["mdma_desc"] = "Ekstazi 1912 yılında Merck tarafından üretildi. Psikoterapileri geliştirmek için 1970 yıllarında kullanıldı ve 1980 yıllarında popüler bir sokak uyuşturucusu oldu."

    // Update 1.0.5
    zmlab2.language["tent05_title"] = "Round Tent"
    zmlab2.language["tent05_desc"] = "This round tent provides room for 8 machines."

	-- Update 1.3.2
    zmlab2.language["Won"] = "Won"
	zmlab2.language["Lost"] = "Lost"
    zmlab2.language["Remember"] = "Remember!"
	zmlab2.language["Repeat"] = "Repeat!"
end
]=])
A("addons/gms_zero_weed/lua/","bricks_server/itemtypes/zgo2_baggy.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

local ITEM = BRICKS_SERVER.Func.CreateItemType("zgo2_baggy")

ITEM.GetItemData = function(ent)
	if not IsValid(ent) then return end
	if not ent.GetWeedID then return end
	if not ent.GetWeedAmount then return end
	if not ent.GetWeedTHC then return end
	local itemData = { "zgo2_baggy", "models/zerochain/props_growop2/zgo2_baggy.mdl", zgo2.Plant.GetID(ent:GetWeedID()), math.Round(ent:GetWeedAmount()), math.Round(ent:GetWeedTHC()) }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	return itemData, 1
end

ITEM.OnSpawn = function(ply, pos, itemData, itemAmount)
	if not zgo2.Plant.IsValid(itemData[ 3 ]) then
		zclib.Notify(ply, zgo2.language[ "InvalidPlantData" ], 1)

		return false
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	if zgo2.Baggy.ReachedSpawnLimit(ply) then
		zclib.Notify(ply, zgo2.language[ "Spawnlimit" ], 1)

		return false
	end

	local ent = ents.Create("zgo2_baggy")
	if not IsValid(ent) then return end
	ent:SetPos(pos)
	ent:Spawn()
	ent:Activate()
	zclib.Player.SetOwner(ent, ply)
	ent:SetWeedID(zgo2.Plant.GetListID(itemData[ 3 ]))
	ent:SetWeedAmount(itemData[ 4 ])
	ent:SetWeedTHC(itemData[ 5 ] or 50)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

ITEM.GetInfo = function(itemData)
	return { zgo2.Plant.GetName(itemData[ 3 ]) .. " " .. tostring(itemData[ 4 ]) .. zgo2.config.UoM .. " THC: " .. (itemData[ 5 ] or 50) .. "%", "Holds weed.", "" }
end

local ang = Angle(0, -45, 0)

ITEM.ModelDisplay = function(Panel, itemtable)
	if not Panel.Entity or not IsValid(Panel.Entity) then return end
	local mn, mx = Panel.Entity:GetRenderBounds()
	local size = 0
	size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
	size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
	size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
	Panel:SetFOV(20)
	Panel:SetCamPos(Vector(size, size * 3, size * 2))
	Panel:SetLookAt((mn + mx) * 0.5)
	Panel.Entity:SetAngles(ang)
	local WeedData = zgo2.Plant.GetData(itemtable[ 3 ])
	if not WeedData then return end
	zgo2.Plant.UpdateMaterial(Panel.Entity, WeedData)
end

ITEM.CanCombine = function(itemData1, itemData2) return false end
ITEM:Register()

if BRICKS_SERVER and BRICKS_SERVER.CONFIG and BRICKS_SERVER.CONFIG.INVENTORY and BRICKS_SERVER.CONFIG.INVENTORY.Whitelist then
	BRICKS_SERVER.CONFIG.INVENTORY.Whitelist[ "zgo2_baggy" ] = { true, true }
end
]=])
A("addons/gms_zero_weed/lua/","bricks_server/itemtypes/zgo2_jar.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

local ITEM = BRICKS_SERVER.Func.CreateItemType("zgo2_jar")

ITEM.GetItemData = function(ent)
    if (not IsValid(ent)) then return end

	if not ent.GetWeedID then return end
	if not ent.GetWeedAmount then return end
	if not ent.GetWeedTHC then return end

    local itemData = {"zgo2_jar", "models/zerochain/props_growop2/zgo2_jar.mdl",zgo2.Plant.GetID(ent:GetWeedID()),math.Round(ent:GetWeedAmount()),math.Round(ent:GetWeedTHC())}

    return itemData, 1
end

ITEM.OnSpawn = function(ply, pos, itemData, itemAmount)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if not zgo2.Plant.IsValid(itemData[ 3 ]) then
		zclib.Notify(ply, zgo2.language[ "InvalidPlantData" ], 1)
		return false
	end

	if zgo2.Jar.ReachedSpawnLimit(ply) then
		zclib.Notify(ply, zgo2.language["Spawnlimit"], 1)
		return false
	end

    local ent = ents.Create("zgo2_jar")
    if not IsValid(ent) then return end
    ent:SetPos(pos)
    ent:Spawn()
    ent:Activate()
    zclib.Player.SetOwner(ent, ply)

	ent:SetWeedID(zgo2.Plant.GetListID(itemData[3]))
	ent:SetWeedAmount(itemData[4])
	ent:SetWeedTHC(itemData[5] or 50)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	zgo2.Jar.UpdateBodygroups(ent)
end

ITEM.GetInfo = function(itemData)
	if not itemData then return end
    return {zgo2.Plant.GetName(itemData[3]) .. " " .. tostring(itemData[4]) .. zgo2.config.UoM .. " THC: ".. (itemData[5] or 50) .. "%", "Holds weed.", ""}
end

local ang = Angle(0, -45, 0)
ITEM.ModelDisplay = function(Panel, itemtable)
    if (not Panel.Entity or not IsValid(Panel.Entity)) then return end
    local mn, mx = Panel.Entity:GetRenderBounds()
    local size = 0
    size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
    size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
    size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
    Panel:SetFOV(20)
    Panel:SetCamPos(Vector(size, size * 3, size * 2))
    Panel:SetLookAt((mn + mx) * 0.5)
    Panel.Entity:SetAngles(ang)

	local WeedData = zgo2.Plant.GetData(itemtable[3])
	if not WeedData then return end

	local weed_amount = itemtable[4]
	local Jar = Panel.Entity
	Jar:SetBodygroup(0, 0)
	Jar:SetBodygroup(1, 0)
	Jar:SetBodygroup(2, 0)
	Jar:SetBodygroup(3, 0)
	Jar:SetBodygroup(4, 0)

	if weed_amount > 0 then
		local bg = math.Clamp(math.Round((5 / zgo2.config.Jar.Capacity) * weed_amount), 1, 5)

		for i = 0, bg - 1 do
			Jar:SetBodygroup(i, 1)
		end
	end

	zgo2.Plant.UpdateMaterial(Jar, WeedData)
end


ITEM.CanCombine = function(itemData1, itemData2) return false end
ITEM:Register()

if BRICKS_SERVER and BRICKS_SERVER.CONFIG and BRICKS_SERVER.CONFIG.INVENTORY and BRICKS_SERVER.CONFIG.INVENTORY.Whitelist then
    BRICKS_SERVER.CONFIG.INVENTORY.Whitelist["zgo2_jar"] = {true, true}
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
]=])
A("addons/gms_zero_weed/lua/","bricks_server/itemtypes/zgo2_joint_ent.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

local ITEM = BRICKS_SERVER.Func.CreateItemType("zgo2_joint_ent")

ITEM.GetItemData = function(ent)
    if (not IsValid(ent)) then return end
	if not ent.GetWeedID then return end
	if not ent.GetWeedAmount then return end
	if not ent.GetWeedTHC then return end
    local itemData = {"zgo2_joint_ent", "models/zerochain/props_growop2/zgo2_joint.mdl",zgo2.Plant.GetID(ent:GetWeedID()),math.Round(ent:GetWeedAmount()),math.Round(ent:GetWeedTHC())}

    return itemData, 1
end

ITEM.OnSpawn = function(ply, pos, itemData, itemAmount)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if not zgo2.Plant.IsValid(itemData[ 3 ]) then
		zclib.Notify(ply, zgo2.language[ "InvalidPlantData" ], 1)
		return false
	end

    local ent = ents.Create("zgo2_joint_ent")
    if not IsValid(ent) then return end
    ent:SetPos(pos)
    ent:Spawn()
    ent:Activate()
    zclib.Player.SetOwner(ent, ply)

	ent:SetWeedID(zgo2.Plant.GetListID(itemData[3]))
	ent:SetWeedAmount(itemData[4])
	ent:SetWeedTHC(itemData[5] or 50)
end

ITEM.GetInfo = function(itemData)
    return {zgo2.Plant.GetName(itemData[3]) .. " " .. tostring(itemData[4]) .. zgo2.config.UoM .. " THC: ".. (itemData[5] or 50) .. "%", "A Joint.", ""}
end

local ang = Angle(0, -45, 0)
ITEM.ModelDisplay = function(Panel, itemtable)
    if (not Panel.Entity or not IsValid(Panel.Entity)) then return end
    local mn, mx = Panel.Entity:GetRenderBounds()
    local size = 0
    size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
    size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
    size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
    Panel:SetFOV(20)
    Panel:SetCamPos(Vector(size, size * 3, size * 2))
    Panel:SetLookAt((mn + mx) * 0.5)
    Panel.Entity:SetAngles(ang)
end


ITEM.CanCombine = function(itemData1, itemData2) return false end
ITEM:Register()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

if BRICKS_SERVER and BRICKS_SERVER.CONFIG and BRICKS_SERVER.CONFIG.INVENTORY and BRICKS_SERVER.CONFIG.INVENTORY.Whitelist then
    BRICKS_SERVER.CONFIG.INVENTORY.Whitelist["zgo2_joint_ent"] = {true, true}
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_weed/lua/","bricks_server/itemtypes/zgo2_seed.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

local ITEM = BRICKS_SERVER.Func.CreateItemType("zgo2_seed")

ITEM.GetItemData = function(ent)
	if not IsValid(ent) then return end
	if not ent.GetPlantID then return end

	local itemData = { "zgo2_seed", "models/zerochain/props_growop2/zgo2_weedseeds.mdl", zgo2.Plant.GetID(ent:GetPlantID()), math.Round(ent:GetCount()) }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	return itemData, 1
end

ITEM.OnSpawn = function(ply, pos, itemData, itemAmount)
	if not zgo2.Plant.IsValid(itemData[ 3 ]) then
		zclib.Notify(ply, zgo2.language[ "InvalidPlantData" ], 1)

		return false
	end

	local ent = ents.Create("zgo2_seed")
	if not IsValid(ent) then return end
	ent:SetPos(pos)
	ent:Spawn()
	ent:Activate()
	zclib.Player.SetOwner(ent, ply)
	ent:SetPlantID(zgo2.Plant.GetListID(itemData[ 3 ]))
	ent:SetCount(itemData[ 4 ])
end

ITEM.GetInfo = function(itemData)
	if not itemData then return {"",""} end
	return { zgo2.Plant.GetName(itemData[ 3 ]) .. " " .. tostring(itemData[ 4 ]) .. "x", "Some weed seeds.", "" }
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

local ang = Angle(0, -45, 0)

ITEM.ModelDisplay = function(Panel, itemtable)
	if not Panel.Entity or not IsValid(Panel.Entity) then return end
	local mn, mx = Panel.Entity:GetRenderBounds()
	local size = 0
	size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
	size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
	size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
	Panel:SetFOV(20)
	Panel:SetCamPos(Vector(size, size * 3, size * 2))
	Panel:SetLookAt((mn + mx) * 0.5)
	Panel.Entity:SetAngles(ang)
	local WeedData = zgo2.Plant.GetData(itemtable[ 3 ])
	if not WeedData then return end
	zgo2.Seed.UpdateMaterial(Panel.Entity, WeedData, false)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

ITEM.CanCombine = function(itemData1, itemData2) return false end
ITEM:Register()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

if BRICKS_SERVER and BRICKS_SERVER.CONFIG and BRICKS_SERVER.CONFIG.INVENTORY and BRICKS_SERVER.CONFIG.INVENTORY.Whitelist then
	BRICKS_SERVER.CONFIG.INVENTORY.Whitelist[ "zgo2_seed" ] = { true, true }
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
]=])
A("addons/gms_zero_weed/lua/","bricks_server/itemtypes/zgo2_weedblock.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

local ITEM = BRICKS_SERVER.Func.CreateItemType("zgo2_weedblock")

ITEM.GetItemData = function(ent)
	if not IsValid(ent) then return end
	if not ent.GetWeedID then return end

	local itemData = { "zgo2_weedblock", "models/zerochain/props_growop2/zgo2_weedblock.mdl", zgo2.Plant.GetID(ent:GetWeedID()) }

	return itemData, 1
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

ITEM.OnSpawn = function(ply, pos, itemData, itemAmount)
	if not zgo2.Plant.IsValid(itemData[ 3 ]) then
		zclib.Notify(ply, zgo2.language[ "InvalidPlantData" ], 1)
		return false
	end

	if zgo2.Weedblock.ReachedSpawnLimit(ply) then
		zclib.Notify(ply, zgo2.language["Spawnlimit"], 1)
		return
	end

	local ent = ents.Create("zgo2_weedblock")
	if not IsValid(ent) then return end
	ent:SetPos(pos)
	ent:Spawn()
	ent:Activate()
	zclib.Player.SetOwner(ent, ply)
	ent:SetWeedID(zgo2.Plant.GetListID(itemData[ 3 ]))
end

ITEM.GetInfo = function(itemData)
	return { zgo2.Plant.GetName(itemData[ 3 ]), "A block of weed.", "" }
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

local ang = Angle(0, -45, 0)
ITEM.ModelDisplay = function(Panel, itemtable)
	if not Panel.Entity or not IsValid(Panel.Entity) then return end
	local mn, mx = Panel.Entity:GetRenderBounds()
	local size = 0
	size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
	size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
	size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
	Panel:SetFOV(20)
	Panel:SetCamPos(Vector(size, size * 3, size * 2))
	Panel:SetLookAt((mn + mx) * 0.5)
	Panel.Entity:SetAngles(ang)
	local WeedData = zgo2.Plant.GetData(itemtable[ 3 ])
	if not WeedData then return end
	zgo2.Plant.UpdateMaterial(Panel.Entity, WeedData)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

ITEM.CanCombine = function(itemData1, itemData2) return false end
ITEM:Register()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

if BRICKS_SERVER and BRICKS_SERVER.CONFIG and BRICKS_SERVER.CONFIG.INVENTORY and BRICKS_SERVER.CONFIG.INVENTORY.Whitelist then
	BRICKS_SERVER.CONFIG.INVENTORY.Whitelist[ "zgo2_weedblock" ] = { true, true }
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
]=])
A("addons/gms_zero_weed/lua/","darkrp_modules/zgo2/sh_zgo2_darkrp.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/


/*

	Here we setup all the DarkRP Jobs

*/
TEAM_ZGO2_AMATEUR = DarkRP.createJob("Amateur Grower", {
	color = Color(111, 150, 97, 255),
	model = {"models/player/group03/male_06.mdl"},
	description = [[You grow and sell weed.]],
	weapons = {"zgo2_multitool","zgo2_backpack"},
	command = "zgo2_amateur",
	max = 4,
	salary = 0,
	admin = 0,
	vote = false,
	category = "Illégal",
	hasLicense = false
})

TEAM_ZGO2_BASIC = DarkRP.createJob("Cannabis", {
	color = Color(111, 150, 97, 255),
	model = {"models/player/group03/male_03.mdl"},
	description = [[Cultivez et vendez du cannabis.
Votre multitool (clic gauche ou droit) ouvre la boutique d'équipement : pots, terre, graines, lampes, tentes, réservoirs d'eau, corde de séchage, bocaux...
Plantez, arrosez, éclairez, puis récoltez : chaque plant donne 3 branches, à faire sécher (60 secondes) puis à mettre en bocal (1 000 g).
5 variétés, de 2 à 10€ le gramme.
Vente rapide au PNJ « Marchand de Weed » (75% de la valeur), ou export via le « Chef d'Exportation » : prix qui varient de 70 à 130% et contrats mieux payés.
Attention : votre sac à dos tombe si vous mourez.]],
	weapons = {"zgo2_multitool","zgo2_backpack"},
	command = "zgo2_basic",
	max = 6,
	salary = 0,
	admin = 0,
	vote = false,
	category = "Illégal",
	hasLicense = false
})

TEAM_ZGO2_PRO = DarkRP.createJob("Cannabis VIP", {
	color = Color(111, 150, 97, 255),
	model = {"models/player/group03/male_02.mdl"},
	description = [[La version pro du Cannabis : même culture, même vente, 8 places.
En plus de l'équipement du Cannabis, votre multitool débloque du matériel réservé : presse à weed, pompe à eau, lampes LED, étagères de culture, grand réservoir, gros générateur.
Le Splicer vous permet de créer vos propres variétés (une toutes les 30 minutes).
Pour l'export, vous seul avez accès à la mule Frank : 1% de perte seulement.
Attention : votre sac à dos tombe si vous mourez.]],
	weapons = {"zgo2_multitool","zgo2_backpack"},
	command = "zgo2_pro",
	max = 8,
	salary = 0,
	admin = 0,
	vote = false,
	category = "Illégal",
	hasLicense = false
})

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*

	Bellow are all the grow entities if you wanna spawn them with the f4 menu instead

*/
local function SetupDarkRPEntities()

	// If the shop config has not yet been loaded then wait 1 second
	if not zgo2.Shop or not zgo2.Shop.List then
		timer.Simple(1,SetupDarkRPEntities)
		return
	end

	DarkRP.createCategory{
		name = "Grow Equipment",
		categorises = "entities",
		startExpanded = true,
		color = Color(111, 150, 97, 255),
		canSee = function(ply) return true end,
		sortOrder = 100
	}

	DarkRP.createCategory{
		name = "Plant Seeds",
		categorises = "entities",
		startExpanded = false,
		color = Color(111, 150, 97, 255),
		canSee = function(ply) return true end,
		sortOrder = 99
	}

	DarkRP.createCategory{
		name = "Production",
		categorises = "entities",
		startExpanded = true,
		color = Color(111, 150, 97, 255),
		canSee = function(ply) return true end,
		sortOrder = 100
	}

	DarkRP.createEntity("Soil", {
		ent = "zgo2_soil",
		model = "models/zerochain/props_growop2/zgo2_soil.mdl",
		price = 100,
		max = 4,
		cmd = "buy_zgo2_soil",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	DarkRP.createEntity("Splicer", {
		ent = "zgo2_splicer",
		model = "models/zerochain/props_growop2/zgo2_lab.mdl",
		price = 1000,
		max = 1,
		cmd = "buy_zgo2_splicer",
		allowed = {
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Drying Line", {
		ent = "zgo2_dryline",
		model = "models/zerochain/props_growop2/zgo2_dryline.mdl",
		price = 1000,
		max = 1,
		cmd = "buy_zgo2_dryline",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Weed Clipper", {
		ent = "zgo2_clipper",
		model = "models/zerochain/props_growop2/zgo2_weedcruncher.mdl",
		price = 5000,
		max = 2,
		cmd = "buy_zgo2_clipper",
		allowed = {
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Weed Packer", {
		ent = "zgo2_packer",
		model = "models/zerochain/props_growop2/zgo2_weedpacker.mdl",
		price = 5000,
		max = 2,
		cmd = "buy_zgo2_packer",
		allowed = {
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Palette", {
		ent = "zgo2_palette",
		model = "models/zerochain/props_growop2/zgo2_palette.mdl",
		price = 100,
		max = 6,
		cmd = "buy_zgo2_palette",
		allowed = {
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Weed Clipper - Motor", {
		ent = "zgo2_motor",
		model = "models/zerochain/props_growop2/zgo2_motor.mdl",
		price = 1000,
		max = 2,
		cmd = "buy_zgo2_motor",
		allowed = {
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Jar", {
		ent = "zgo2_jar",
		model = "models/zerochain/props_growop2/zgo2_jar.mdl",
		price = 500,
		max = 12,
		cmd = "buy_zgo2_jar",
		allowed = {
			TEAM_ZGO2_PRO,
			TEAM_ZGO2_BASIC
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Transport Crate", {
		ent = "zgo2_crate",
		model = "models/zerochain/props_growop2/zgo2_crate.mdl",
		price = 1000,
		max = 6,
		cmd = "buy_zgo2_crate",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Jar Crate", {
		ent = "zgo2_jarcrate",
		model = "models/zerochain/props_growop2/zgo2_jarcrate.mdl",
		price = 1000,
		max = 6,
		cmd = "buy_zgo2_jarcrate",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})


	DarkRP.createEntity("Log Book", {
		ent = "zgo2_logbook",
		model = "models/props_lab/binderblue.mdl",
		price = 1000,
		max = 1,
		cmd = "buy_zgo2_logbook",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Water Pump", {
		ent = "zgo2_pump",
		model = "models/zerochain/props_growop2/zgo2_pump.mdl",
		price = 3000,
		max = 2,
		cmd = "buy_zgo2_pump",
		allowed = {
			TEAM_ZGO2_PRO,
			TEAM_ZGO2_BASIC
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Battery", {
		ent = "zgo2_battery",
		model = "models/zerochain/props_growop2/zgo2_battery.mdl",
		price = 500,
		max = 3,
		cmd = "buy_zgo2_battery",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Fuel", {
		ent = "zgo2_fuel",
		model = "models/zerochain/props_growop2/zgo2_fuel.mdl",
		price = 500,
		max = 3,
		cmd = "buy_zgo2_fuel",
		allowed = {
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	DarkRP.createEntity("Bulb", {
		ent = "zgo2_bulb",
		model = "models/zerochain/props_growop2/zgo2_bulb.mdl",
		price = 500,
		max = 3,
		cmd = "buy_zgo2_bulb",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Grow Equipment",
	})

	DarkRP.createEntity("Seed Libary", {
		ent = "zgo2_seedlibary",
		model = "models/zerochain/props_growop2/zgo2_seedlibary.mdl",
		price = 1000,
		max = 1,
		cmd = "buy_zgo2_seedlibary",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Plant Seeds",
	})
	for k, v in pairs(zgo2.config.Plants) do

		if zgo2.Plant.IsSplice(k) then continue end

		DarkRP.createEntity(v.name .. " [Seeds]", {
			ent = "zgo2_seed",
			model = "models/zerochain/props_growop2/zgo2_weedseeds.mdl",
			price = zgo2.Plant.GetTotalMoney(k) * ((1 / 100) * zgo2.config.Seedbox.Cost),
			max = 5,
			cmd = "buy_zgo2_seed" .. v.uniqueid,
			allowed = { TEAM_ZGO2_AMATEUR, TEAM_ZGO2_PRO , TEAM_ZGO2_BASIC },
			customCheck = function(ply) return zgo2.Player.CanUse(ply,v) end,
			CustomCheckFailMsg = function(ply, entTable) return "" end,
			category = "Plant Seeds",
			spawn = function(ply, tr, tblEnt)
				local ent = ents.Create("zgo2_seed")
				ent:SetPlantID(k)
				ent:Spawn()
				ent:SetPos(tr.HitPos)

				return ent
			end
		})
	end

	for k, v in pairs(zgo2.config.Pots) do
		DarkRP.createEntity(v.name, {
			ent = "zgo2_pot",
			model = zgo2.Pot.GetModel(k),
			price = v.price,
			max = 6,
			cmd = "buy_zgo2_pot" .. v.uniqueid,
			allowed = { TEAM_ZGO2_AMATEUR, TEAM_ZGO2_PRO , TEAM_ZGO2_BASIC },
			customCheck = function(ply) return zgo2.Player.CanUse(ply,v) end,
			CustomCheckFailMsg = function(ply, entTable) return "" end,
			category = "Grow Equipment",
			spawn = function(ply, tr, tblEnt)
				local ent = ents.Create("zgo2_pot")
				ent:SetPotID(k)
				ent:Spawn()
				ent:SetPos(tr.HitPos)

				return ent
			end
		})
	end

	for k,v in pairs(zgo2.config.Racks) do
		DarkRP.createEntity(v.name .. "0" .. k, {
			ent = "zgo2_rack",
			model = v.mdl,
			price = v.price,
			max = 6,
			cmd = "buy_zgo2_rack" .. v.uniqueid,
			allowed = { TEAM_ZGO2_AMATEUR, TEAM_ZGO2_PRO , TEAM_ZGO2_BASIC },
			customCheck = function(ply) return zgo2.Player.CanUse(ply,v) end,
			CustomCheckFailMsg = function(ply, entTable) return "" end,
			category = "Grow Equipment",
			spawn = function(ply, tr, tblEnt)
				local ent = ents.Create("zgo2_rack")
				ent:SetRackID(k)
				ent:Spawn()
				ent:SetPos(tr.HitPos)

				return ent
			end
		})
	end

	for k, v in pairs(zgo2.config.Watertanks) do
		DarkRP.createEntity(v.name, {
			ent = "zgo2_watertank",
			model = v.mdl,
			price = v.price,
			max = 6,
			cmd = "buy_zgo2_watertank" .. v.uniqueid,
			allowed = { TEAM_ZGO2_AMATEUR, TEAM_ZGO2_PRO , TEAM_ZGO2_BASIC },
			customCheck = function(ply) return zgo2.Player.CanUse(ply,v) end,
			CustomCheckFailMsg = function(ply, entTable) return "" end,
			category = "Grow Equipment",
			spawn = function(ply, tr, tblEnt)
				local ent = ents.Create("zgo2_watertank")
				ent:SetWatertankID(k)
				ent:Spawn()
				ent:SetPos(tr.HitPos)

				return ent
			end
		})
	end

	for k, v in pairs(zgo2.config.Lamps) do

		if v.tent then
			DarkRP.createEntity(v.name, {
				ent = "zgo2_lamp",
				model = v.mdl,
				price = v.price,
				max = 8,
				cmd = "buy_zgo2_lamp" .. v.uniqueid,
				allowed = { TEAM_ZGO2_AMATEUR, TEAM_ZGO2_PRO , TEAM_ZGO2_BASIC },
				customCheck = function(ply) return zgo2.Player.CanUse(ply,v) end,
				CustomCheckFailMsg = function(ply, entTable) return "" end,
				category = "Grow Equipment",
				spawn = function(ply, tr, tblEnt)
					local ent = ents.Create("zgo2_lamp")
					ent:SetLampID(k)
					ent:Spawn()
					ent:SetPos(tr.HitPos)

					return ent
				end
			})
		else
			DarkRP.createEntity(v.name, {
				ent = "zgo2_lamp",
				model = v.mdl,
				price = v.price,
				max = 6,
				cmd = "buy_zgo2_lamp" .. v.uniqueid,
				allowed = { TEAM_ZGO2_AMATEUR, TEAM_ZGO2_PRO , TEAM_ZGO2_BASIC },
				customCheck = function(ply) return zgo2.Player.CanUse(ply,v) end,
				CustomCheckFailMsg = function(ply, entTable) return "" end,
				category = "Grow Equipment",
				spawn = function(ply, tr, tblEnt)
					local ent = ents.Create("zgo2_lamp")
					ent:SetLampID(k)
					ent:Spawn()
					ent:SetPos(tr.HitPos)

					return ent
				end
			})
		end
	end

	for k, v in pairs(zgo2.config.Tents) do
		DarkRP.createEntity(v.name, {
			ent = "zgo2_tent",
			model = v.mdl,
			price = v.price,
			max = 4,
			cmd = "buy_zgo2_tent" .. v.uniqueid,
			allowed = { TEAM_ZGO2_AMATEUR, TEAM_ZGO2_PRO , TEAM_ZGO2_BASIC },
			customCheck = function(ply) return zgo2.Player.CanUse(ply,v) end,
			CustomCheckFailMsg = function(ply, entTable) return "" end,
			category = "Grow Equipment",
			spawn = function(ply, tr, tblEnt)
				local ent = ents.Create("zgo2_tent")
				ent:SetTentID(k)
				ent:Spawn()
				ent:SetPos(tr.HitPos)

				return ent
			end
		})
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	for k, v in pairs(zgo2.config.Generators) do
		DarkRP.createEntity(v.name, {
			ent = "zgo2_generator",
			model = v.mdl,
			price = v.price,
			max = 1,
			cmd = "buy_zgo2_generator" .. v.uniqueid,
			allowed = { TEAM_ZGO2_AMATEUR, TEAM_ZGO2_PRO , TEAM_ZGO2_BASIC },
			customCheck = function(ply) return zgo2.Player.CanUse(ply,v) end,
			CustomCheckFailMsg = function(ply, entTable) return "" end,
			category = "Grow Equipment",
			spawn = function(ply, tr, tblEnt)
				local ent = ents.Create("zgo2_generator")
				ent:SetGeneratorID(k)
				ent:Spawn()
				ent:SetPos(tr.HitPos)

				return ent
			end
		})
	end

	DarkRP.createEntity("DoobyTable", {
		ent = "zgo2_doobytable",
		model = "models/zerochain/props_growop2/zgo2_doobytable.mdl",
		price = 1000,
		max = 1,
		cmd = "buy_zgo2_doobytable",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Production",
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	DarkRP.createEntity("Mixer", {
		ent = "zgo2_mixer",
		model = "models/zerochain/props_growop2/zgo2_mixer.mdl",
		price = 1000,
		max = 5,
		cmd = "buy_zgo2_mixer",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Production",
	})

	DarkRP.createEntity("Oven", {
		ent = "zgo2_oven",
		model = "models/zerochain/props_growop2/zgo2_oven.mdl",
		price = 1000,
		max = 5,
		cmd = "buy_zgo2_oven",
		allowed = {
			TEAM_ZGO2_AMATEUR,
			TEAM_ZGO2_BASIC,
			TEAM_ZGO2_PRO
		},
		category = "Production",
	})

	for k, v in pairs(zgo2.config.Edibles) do
		DarkRP.createEntity(v.name, {
			ent = "zgo2_backmix",
			model = v.backmix_model,
			price = 1000,
			max = 5,
			cmd = "buy_zgo2_backmix" .. k,
			allowed = { TEAM_ZGO2_AMATEUR, TEAM_ZGO2_BASIC, TEAM_ZGO2_PRO },
			category = "Production",
			spawn = function(ply, tr, tblEnt)
				local ent = ents.Create("zgo2_backmix")
				ent.EdibleID = k
				ent:Spawn()
				ent:SetPos(tr.HitPos)

				return ent
			end
		})
	end
end

// Delayed by 5 second to make sure all the custom config files have been loaded
// NOTE If you change any of the configs Pot / Plant then you need to restart in order for them to appear in F4 Menu

// NOTE Remove // bellow to add all the weed entities to the f4 menu
// timer.Simple(5,SetupDarkRPEntities)
]=])
A("addons/gms_zero_weed/lua/","itemstore/items/zgo2_baggy.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

ITEM.Name = "Weed Baggy"
ITEM.Description = "A bag of weed."
ITEM.Model = "models/zerochain/props_growop2/zgo2_baggy.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

function ITEM:SaveData(ent)
	self:SetData("WeedID", zgo2.Plant.GetID(ent:GetWeedID()))
	self:SetData("WeedAmount", math.Round(ent:GetWeedAmount()))
	self:SetData("WeedTHC", math.Round(ent:GetWeedTHC()))
end

function ITEM:LoadData(ent)
	ent:SetWeedID(zgo2.Plant.GetListID(self:GetData("WeedID")))
	ent:SetWeedAmount(self:GetData("WeedAmount"))
	ent:SetWeedTHC(self:GetData("WeedTHC") or 50)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function ITEM:CanMerge(item)
	return false
end

function ITEM:Drop(ply, con, slot, ent)
	if not IsValid(ent) then return end
	if not zgo2.Plant.IsValid(self:GetData("WeedID")) then
		zclib.Notify(ply, zgo2.language["InvalidPlantData"], 1)
		SafeRemoveEntity(ent)
		return
	end
	if zgo2.Baggy.ReachedSpawnLimit(ply) then
		zclib.Notify(ply, zgo2.language[ "Spawnlimit" ], 1)
		zclib.Inventory.Pickup(ply,ent,ent:GetClass())
		//SafeRemoveEntity(ent)
		return false
	end
	zclib.Player.SetOwner(ent, ply)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

function ITEM:GetName()
	local name = zgo2.Plant.GetName(self:GetData("WeedID")) .. " " .. self:GetData("WeedAmount") .. zgo2.config.UoM .. " THC: ".. (self:GetData("WeedTHC") or 50) .. "%"

	return self:GetData("Name", name)
end
]=])
A("addons/gms_zero_weed/lua/","itemstore/items/zgo2_jar.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

ITEM.Name = "Jar"
ITEM.Description = "A weed jar."
ITEM.Model = "models/zerochain/props_growop2/zgo2_jar.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function ITEM:SaveData(ent)
	self:SetData("WeedID", zgo2.Plant.GetID(ent:GetWeedID()))
	self:SetData("WeedAmount", math.Round(ent:GetWeedAmount()))
	self:SetData("WeedTHC", math.Round(ent:GetWeedTHC()))
end

function ITEM:LoadData(ent)
	ent:SetWeedID(zgo2.Plant.GetListID(self:GetData("WeedID")))
	ent:SetWeedAmount(self:GetData("WeedAmount"))
	ent:SetWeedTHC(self:GetData("WeedTHC") or 50)
	zgo2.Jar.UpdateBodygroups(ent)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

function ITEM:CanMerge(item)
	return false
end

function ITEM:Drop(ply, con, slot, ent)
	if not IsValid(ent) then return end
	if not zgo2.Plant.IsValid(self:GetData("WeedID")) then
		zclib.Notify(ply, zgo2.language["InvalidPlantData"], 1)
		SafeRemoveEntity(ent)
		return
	end

	if zgo2.Jar.ReachedSpawnLimit(ply) then
		zclib.Notify(ply, zgo2.language[ "Spawnlimit" ], 1)
		zclib.Inventory.Pickup(ply,ent,ent:GetClass())
		//SafeRemoveEntity(ent)
		return
	end
	zclib.Player.SetOwner(ent, ply)
end

function ITEM:GetName()
	local name = zgo2.Plant.GetName(self:GetData("WeedID")) .. " " .. self:GetData("WeedAmount") .. zgo2.config.UoM .. " THC: ".. (self:GetData("WeedTHC") or 50) .. "%"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	return self:GetData("Name", name)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_weed/lua/","itemstore/items/zgo2_joint_ent.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

ITEM.Name = "Joint"
ITEM.Description = "A Joint."
ITEM.Model = "models/zerochain/props_growop2/zgo2_joint.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

function ITEM:SaveData(ent)
	self:SetData("WeedID", zgo2.Plant.GetID(ent:GetWeedID()))
	self:SetData("WeedAmount", math.Round(ent:GetWeedAmount()))
	self:SetData("WeedTHC", math.Round(ent:GetWeedTHC()))
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

function ITEM:LoadData(ent)
	ent:SetWeedID(zgo2.Plant.GetListID(self:GetData("WeedID")))
	ent:SetWeedAmount(self:GetData("WeedAmount"))
	ent:SetWeedTHC(self:GetData("WeedTHC") or 50)
end

function ITEM:CanMerge(item)
	return false
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

function ITEM:Drop(ply, con, slot, ent)
	if not IsValid(ent) then return end
	if not zgo2.Plant.IsValid(self:GetData("WeedID")) then
		zclib.Notify(ply, zgo2.language["InvalidPlantData"], 1)
		SafeRemoveEntity(ent)
		return
	end
	zclib.Player.SetOwner(ent, ply)
end

function ITEM:GetName()
	local name = zgo2.Plant.GetName(self:GetData("WeedID")) .. " " .. self:GetData("WeedAmount") .. zgo2.config.UoM .. " THC: ".. (self:GetData("WeedTHC") or 50) .. "%"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	return self:GetData("Name", name)
end
]=])
A("addons/gms_zero_weed/lua/","itemstore/items/zgo2_seed.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

ITEM.Name = "Weed Seeds"
ITEM.Description = "Seeds of weed."
ITEM.Model = "models/zerochain/props_growop2/zgo2_weedseeds.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function ITEM:SaveData(ent)
	self:SetData("WeedID", zgo2.Plant.GetID(ent:GetPlantID()))
	self:SetData("Count", math.Round(ent:GetCount()))
end

function ITEM:LoadData(ent)
	ent:SetPlantID(zgo2.Plant.GetListID(self:GetData("WeedID")))
	ent:SetCount(self:GetData("Count"))
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function ITEM:CanMerge(item)
	return false
end

function ITEM:Drop(ply, con, slot, ent)
	if not IsValid(ent) then return end
	if not zgo2.Plant.IsValid(self:GetData("WeedID")) then
		zclib.Notify(ply, zgo2.language["InvalidPlantData"], 1)
		SafeRemoveEntity(ent)
		return
	end
	zclib.Player.SetOwner(ent, ply)
end

function ITEM:GetName()
	local name = zgo2.Plant.GetName(self:GetData("WeedID")) .. " " .. (self:GetData("Count") or 1) .. "x"
	return self:GetData("Name", name)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_weed/lua/","itemstore/items/zgo2_weedblock.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

ITEM.Name = "Weedblock"
ITEM.Description = "A block of weed."
ITEM.Model = "models/zerochain/props_growop2/zgo2_weedblock.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

function ITEM:SaveData(ent)
	self:SetData("WeedID", zgo2.Plant.GetID(ent:GetWeedID()))
end

function ITEM:LoadData(ent)
	ent:SetWeedID(zgo2.Plant.GetListID(self:GetData("WeedID")))
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

function ITEM:CanMerge(item)
	return false
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function ITEM:Drop(ply, con, slot, ent)
	if not IsValid(ent) then return end
	if not zgo2.Plant.IsValid(self:GetData("WeedID")) then
		zclib.Notify(ply, zgo2.language["InvalidPlantData"], 1)
		SafeRemoveEntity(ent)
		return
	end
	if zgo2.Weedblock.ReachedSpawnLimit(ply) then
		zclib.Notify(ply, zgo2.language["Spawnlimit"], 1)
		zclib.Inventory.Pickup(ply,ent,ent:GetClass())
		//SafeRemoveEntity(ent)
		return
	end
	zclib.Player.SetOwner(ent, ply)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function ITEM:GetName()
	local name = zgo2.Plant.GetName(self:GetData("WeedID"))

	return self:GetData("Name", name)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/backpack/cl_backpack.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Backpack = zgo2.Backpack or {}

/*

	The backpack swep can be used to transport weed

*/

if not zgo2.config.Backpack.DrawModel then return end

zclib.CacheModel("models/zerochain/props_growop2/zgo2_backpack.mdl")

zclib.Hook.Remove("PostPlayerDraw", "zgo2_Backpack_draw")
zclib.Hook.Add("PostPlayerDraw", "zgo2_Backpack_draw", function(ply,flags) zgo2.Backpack.Draw(ply) end)

// SUNSET PERF 29/10/2026 : capture client du 28/10 23h47 : 166 Ko/s restants. Les sommes et produits de Vector
// sont faits en place (Mul/Add sur des Vector neufs qui n'appartiennent qu'a ce calcul : memes operations float,
// a + b = b + a), la position du joueur deja lue pour la distance est reprise et l'Angle de base est reutilise.
// ~10 objets de moins par sac dessine. Rendu identique.
// entPos : position de ent deja lue pendant ce dessin (evite un GetPos de plus)
local function GetBonePos(ent, id, entPos)
	local pos, ang = ent:GetBonePosition(id)
	if pos == (entPos or ent:GetPos()) then
		local mat = ent:GetBoneMatrix(id)
		if mat then
			pos = mat:GetTranslation()
			ang = mat:GetAngles()
		end
	end

	// pos = pos + ang:Up() * 2 (pos vient de GetBonePosition ou GetTranslation : Vector neuf)
	local up = ang:Up()
	up:Mul(2)
	pos:Add(up)

	return pos, ang
end

// Reutilise pour baseAng (lu seulement pendant ce calcul, SetAngles copie)
local baseAngTmp = Angle()

// pos = pos + dir * n, en place (dir : Vector neuf rendu par Up/Right/Forward)
local function AddScaled(pos, dir, n)
	dir:Mul(n)
	pos:Add(dir)
end

// SUNSET PERF 21/12/2026 : un joueur sans sac n'est reverifie que 5 fois par seconde, plus a chaque image
local tSansSac = setmetatable({}, {__mode = "k"})
// SUNSET 22/12/2026 : modele range dans zgo2_backpack_mdl. zgo2_backpack est aussi le contenu du sac du menu
// (cl_backpack_vgui.lua) : chacun ecrasait l'autre et le modele oublie n'etait jamais supprime.
function zgo2.Backpack.Draw(ply)
	local fNow = RealTime()
	if (tSansSac[ply] or 0) > fNow then return end

	// SUNSET PERF 28/10/2026 : capture client du 28/10 (65-70 joueurs) : 187 Ko/s pour ce PostPlayerDraw.
	// Les 2 Vector de la distance (ply:GetPos, LocalPlayer():GetPos) etaient crees pour chaque joueur
	// dessine, sac ou pas. Le test du sac (sans allocation) passe en premier : les deux tests font la
	// meme chose quand ils echouent (sac retire, fin), l'ordre ne change donc rien au resultat.
	if not ply:HasWeapon("zgo2_backpack") then
		tSansSac[ply] = fNow + 0.2
		if IsValid(ply.zgo2_backpack_mdl) then ply.zgo2_backpack_mdl:Remove() end
		return
	end

	local plyPos = ply:GetPos()
	if not zclib.util.InDistance(plyPos, LocalPlayer():GetPos(), 1000) then
		if IsValid(ply.zgo2_backpack_mdl) then ply.zgo2_backpack_mdl:Remove() end
		return
	end

	if IsValid(ply.zgo2_backpack_mdl) then

		local pos,ang , scale

		local boneid = ply:LookupBone("ValveBiped.Bip01_Spine4")
		if boneid then
			local p, a = GetBonePos(ply, boneid, plyPos)
			if p and a then
				pos = p
				ang = a
				ang:RotateAroundAxis(ang:Right(),-90)
				ang:RotateAroundAxis(ang:Up(),-90)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

				local dat = zgo2.Backpack.Offsets[ply:GetModel()]
				if not dat then dat = zgo2.Backpack.Offsets["default"] end

				if isvector(dat) then
					AddScaled(pos, ang:Up(), dat.y)
					AddScaled(pos, ang:Right(), dat.x)
					AddScaled(pos, ang:Forward(), dat.z)
				else
					scale = dat[3]

					AddScaled(pos, ang:Up(), dat[1].y)
					AddScaled(pos, ang:Right(), dat[1].x)
					AddScaled(pos, ang:Forward(), dat[1].z)

					local baseAng = baseAngTmp
					baseAng:SetUnpacked(ang.p,ang.y,ang.r)

					ang:RotateAroundAxis(baseAng:Right(),dat[2].p)
					ang:RotateAroundAxis(baseAng:Up(),dat[2].y)
					ang:RotateAroundAxis(baseAng:Forward(),dat[2].r)
				end
			else
				pos = ply:GetPos()
				ang = ply:GetAngles()
			end
		else
			pos = ply:GetPos()
			ang = ply:GetAngles()
		end

		ply.zgo2_backpack_mdl:SetModelScale(0.8 * (scale or 1))
		ply.zgo2_backpack_mdl:SetPos(pos)
		ply.zgo2_backpack_mdl:SetAngles(ang)
		ply.zgo2_backpack_mdl:DrawModel()
	else
		local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_backpack.mdl")
		if not IsValid(ent) then return end
		ent:Spawn()
		ent:SetNoDraw(true)
		ent:SetPredictable(false)
		ent:DrawShadow(false)
		ent:DestroyShadow()
		ent:SetMoveType(MOVETYPE_NONE)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		ply.zgo2_backpack_mdl = ent
	end
end


gameevent.Listen("player_disconnect")
zclib.Hook.Add("player_disconnect", "zgo2_Backpack_draw", function(data)

	local ply = player.GetBySteamID(data.networkid)
	if IsValid(ply) and IsValid(ply.zgo2_backpack_mdl) then
		ply.zgo2_backpack_mdl:Remove()
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
]=])
A("addons/gms_zero_weed/lua/","zgo2/backpack/cl_backpack_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Backpack = zgo2.Backpack or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

/*

	The backpack swep can be used to transport weed

*/

local BackpackEntity
local BackpackPanel
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

net.Receive("zgo2.Backpack.Open", function(len, ply)
	zclib.Debug_Net("zgo2.Backpack.Open", len)

	BackpackEntity = net.ReadEntity()

	local dataLength = net.ReadUInt(16)
	local dataDecompressed = util.Decompress(net.ReadData(dataLength))

	LocalPlayer().zgo2_backpack = util.JSONToTable(dataDecompressed) or {}

	zgo2.Backpack.Open(Backpack)
end)

net.Receive("zgo2.Backpack.Update", function(len, ply)
	zclib.Debug_Net("zgo2.Backpack.Update", len)

	BackpackEntity = net.ReadEntity()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	local dataLength = net.ReadUInt(16)
	local dataDecompressed = util.Decompress(net.ReadData(dataLength))

	LocalPlayer().zgo2_backpack = util.JSONToTable(dataDecompressed) or {}
end)

net.Receive("zgo2.Backpack.ForceClose", function(len, ply)
	zclib.Debug_Net("zgo2.Backpack.ForceClose", len)
	if IsValid(BackpackPanel) then BackpackPanel:Close() end
end)


function zgo2.Backpack.Open()
	zclib.vgui.Page(zgo2.language[ "Backpack" ], function(main, top)

		main:SetSize(800 * zclib.wM, 610 * zclib.hM)

		BackpackPanel = main

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors[ "red01" ], function()
			main:Close()
		end, function() return false end, zgo2.language[ "Close" ])

		local seperator = zclib.vgui.AddSeperator(top)
		seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
		seperator:Dock(RIGHT)
		seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		local content = vgui.Create("DPanel", main)
		content:Dock(FILL)
		content:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
		content:SetSize(700 * zclib.wM, 300 * zclib.hM)
		content.Paint = function(s, w, h)
			draw.RoundedBox(10, 0, 0, w, h, zclib.colors[ "black_a100" ])
		end

		local list, scroll = zclib.vgui.List(content)
		list:DockMargin(10 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		scroll:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		scroll.Paint = function(s, w, h) end
		list.Paint = function(s, w, h) end

		for i = 1, zgo2.config.Backpack.SlotCount do
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

			local size = 105
			if zgo2.config.Backpack.SlotCount > 24 then size = 102 end

			local itm = list:Add("DPanel")
			itm:SetSize(size * zclib.wM, size * zclib.hM)
			itm.Paint = function(s, w, h)
				draw.RoundedBox(10, 0, 0, w, h, zclib.colors[ "black_a100" ])
			end

			local SlotData = LocalPlayer().zgo2_backpack[i]
			if not SlotData then continue end

			local TargetData = zgo2.Backpack.Items[SlotData.Class]
			local DisplayPanel
			if TargetData and TargetData.DisplayOverwrite then
				DisplayPanel = TargetData.DisplayOverwrite(itm,SlotData)
			else
				DisplayPanel = zclib.vgui.ModelPanel({model = SlotData.Model,skin = SlotData.Skin})
			end
			DisplayPanel:SetParent(itm)
			DisplayPanel:Dock(FILL)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

			local btnPnl = vgui.Create("DButton", DisplayPanel)
			btnPnl:Dock(FILL)
			btnPnl:SetText("")
			btnPnl.Paint = function(s,w,h)
				if s:IsHovered() then
					draw.RoundedBox(10, 0, 0, w, h, zclib.colors[ "white_a15" ])
				end
			end
			btnPnl.DoClick = function()
				zclib.vgui.PlaySound("UI/buttonclick.wav")

				net.Start("zgo2.Backpack.Drop")
				net.WriteEntity(BackpackEntity)
				net.WriteUInt(i,32)
				net.SendToServer()

				btnPnl:SetDisabled(true)
				timer.Simple(1.5,function() if IsValid(btnPnl) then btnPnl:SetDisabled(false) end end)
			end
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/backpack/items/sh_meth.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/


/*

	Here we register a custom Backpack item class to overwrite
		What custom data we wanna send to the client
		How the item looks in the slot
		When it can be pickedup or dropped from the inventory

*/

local function SnapshotPanel(itm,SlotData)
	local imgpnl = vgui.Create("DImage", itm)
	imgpnl:Dock(FILL)

	local img = zclib.Snapshoter.Get({
		class = SlotData.Class,
		model = SlotData.Model,
		extraData = SlotData.extraData,
	}, imgpnl)

	imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
	return imgpnl
end

zgo2.Backpack.RegisterItem("zmlab2_item_crate",{
	CanPickUp = function(ent) return ent:GetMethAmount() > 0 end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	CanDrop = function(ply, data)
		return true
	end,

	GetData = function(slot_data) return {
		extraData = {
			meth_type = slot_data.DT.MethType,
			meth_amount = slot_data.DT.MethAmount,
			meth_qual = slot_data.DT.MethQuality,
		}
	}
	end,

	DisplayOverwrite = function(itm,SlotData) return SnapshotPanel(itm,SlotData) end
})







zgo2.Backpack.RegisterItem("zmlab2_item_meth",{
	CanPickUp = function(ent) return ent:GetMethAmount() > 0 end,

	CanDrop = function(ply, data)
		return true
	end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	GetData = function(slot_data) return {
		extraData = {
			meth_type = slot_data.DT.MethType,
			meth_amount = slot_data.DT.MethAmount,
			meth_qual = slot_data.DT.MethQuality,
		}
	}
	end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	DisplayOverwrite = function(itm,SlotData) return SnapshotPanel(itm,SlotData) end
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987


zclib.CacheModel("models/zerochain/props_methlab/zmlab2_bag.mdl")

zclib.Snapshoter.SetPath("zmlab2_item_meth", function(ItemData)
	if ItemData.extraData.meth_amount > 0 then
		return "zmlab2/meth/meth_" .. math.Round(ItemData.extraData.meth_type) .. "_" .. math.Round((3 / 100) * ItemData.extraData.meth_qual)
	end
end)

hook.Add("zclib_RenderProductImage", "zclib_RenderProductImage_ZerosMethlab2_zgo2", function(cEnt, ItemData)
	if zmlab2 and ItemData.class == "zmlab2_item_meth" and ItemData.extraData and ItemData.extraData.meth_amount > 0 then
		local MethMat = zmlab2.Meth.GetMaterial(ItemData.extraData.meth_type, ItemData.extraData.meth_qual)

		if MethMat then
			cEnt:SetSubMaterial(0, "!" .. MethMat)
		end
	end
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/backpack/items/sh_weed.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/


/*

	Here we register a custom Backpack item class to overwrite
		What custom data we wanna send to the client
		How the item looks in the slot
		When it can be pickedup or dropped from the inventory

*/

local function SnapshotPanel(itm,SlotData)
	local imgpnl = vgui.Create("DImage", itm)
	imgpnl:Dock(FILL)

	local img = zclib.Snapshoter.Get({
		class = SlotData.Class,
		model = SlotData.Model,
		PlantID = SlotData.weed_id,
	}, imgpnl)

	imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
	return imgpnl
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd


zgo2.Backpack.RegisterItem("zgo2_jar",{
	CanPickUp = function(ent) return ent:GetWeedID() > 0 end,

	CanDrop = function(ply, data)
		if zgo2.Jar.ReachedSpawnLimit(ply) then
			zclib.Notify(ply, zgo2.language[ "Spawnlimit" ], 1)

			return
		end
		return true
	end,

	GetData = function(slot_data) return { weed_id = slot_data.DT.WeedID, weed_amount = slot_data.DT.WeedAmount or 1 } end,

	DisplayOverwrite = function(itm,SlotData) return SnapshotPanel(itm,SlotData) end
})

zgo2.Backpack.RegisterItem("zgo2_weedblock",{
	CanPickUp = function(ent) return ent:GetWeedID() > 0 end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	CanDrop = function(ply, data)
		if zgo2.Weedblock.ReachedSpawnLimit(ply) then
			zclib.Notify(ply, zgo2.language[ "Spawnlimit" ], 1)

			return
		end
		return true
	end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	GetData = function(slot_data) return { weed_id = slot_data.DT.WeedID, weed_amount = slot_data.DT.WeedAmount or 1 } end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	DisplayOverwrite = function(itm,SlotData) return SnapshotPanel(itm,SlotData) end
})
]=])
A("addons/gms_zero_weed/lua/","zgo2/backpack/sh_backpack.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Backpack = zgo2.Backpack or {}
zgo2.Backpack.List = zgo2.Backpack.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

/*

	The backpack swep can be used to transport weed

*/
zgo2.Backpack.Offsets = {}
zgo2.Backpack.Offsets["default"] = {	Vector(-2,-7.2,-3.2),	Angle(-8,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/corpse1.mdl"] = Vector(-2,-7,0)
zgo2.Backpack.Offsets["models/player/monk.mdl"] = Vector(-2,-7,-1)
zgo2.Backpack.Offsets["models/player/police_fem.mdl"] = Vector(-2,-8,0)
zgo2.Backpack.Offsets["models/player/gman_high.mdl"] = {	Vector(-2,-8,-1),	Angle(0,0,0),	1}
zgo2.Backpack.Offsets["models/player/alyx.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_01.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_02.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_03.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_04.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_05.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group01/female_06.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_06.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_01.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_02.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_03.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_04.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_05.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03/female_06.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_01.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_02.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_03.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_04.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_05.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/group03m/female_06.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/police_fem.mdl"] = {	Vector(-2,-6.6,-1),	Angle(3,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/mossman.mdl"] = {	Vector(-2,-6.7,-1),	Angle(4,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/mossman_arctic.mdl"] = {	Vector(-2,-6.7,-1),	Angle(4,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/p2_chell.mdl"] = {	Vector(-2,-5.7,-0.3),	Angle(0,0,0),	0.75}
zgo2.Backpack.Offsets["models/player/arctic.mdl"] = {	Vector(-2,-7,-1),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/breen.mdl"] = {	Vector(-2,-6,-2),	Angle(-10,0,0),	0.8}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/barney.mdl"] = {	Vector(-2,-7,-2),	Angle(-10,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/phoenix.mdl"] = {	Vector(-2,-7,0),	Angle(-12,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/combine_super_soldier.mdl"] = {	Vector(-2,-7,0),	Angle(-12,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/combine_soldier_prisonguard.mdl"] = {	Vector(-2,-7,0),	Angle(-12,0,0),	0.9}
zgo2.Backpack.Offsets["models/player/combine_soldier.mdl"] = {	Vector(-2,-7,0),	Angle(-12,0,0),	0.9}


                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

/*

	Here we can register custom items for the Backpack, this serves as a method to overwrite certain checks
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

*/
zgo2.Backpack.Items = {}
function zgo2.Backpack.RegisterItem(id, data) zgo2.Backpack.Items[ id ] = data end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
zgo2.Backpack.RegisterItem("entity_class",{
	CanPickUp = function(ent) return true end,

	CanDrop = function(ply, data)
		return true
	end,

	GetData = function(slot_data)
		return { key = val, otherkey = val }
	end,

	DisplayOverwrite = function(itm,SlotData)
		local CustomImagePanel = vgui.Create("Panel")
		return CustomImagePanel
	end
})
*/

/*
zgo2.Backpack.RegisterItem("prop_physics",{
	CanPickUp = function(ent) return true end,
	CanDrop = function(ply, data) return true end
})
*/
]=])
A("addons/gms_zero_weed/lua/","zgo2/baggy/cl_baggy.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Baggy = zgo2.Baggy or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

/*

	The weed Baggy holds weed
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

*/
function zgo2.Baggy.Think(Baggy)
	if zgo2.Plant.UpdateMaterials[ Baggy ] == nil then
		zgo2.Plant.UpdateMaterials[ Baggy ] = true
	end
end

function zgo2.Baggy.Draw(Baggy)
	if not LocalPlayer().zgo2_Initialized then return end
	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Baggy:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if zclib.Entity.GetLookTarget() ~= Baggy then return end

	local id = Baggy:GetWeedID()
	if id and id > 0 then
		zgo2.HUD.Draw(Baggy,function()
			local name = zgo2.Plant.GetName(id)
			local boxSize = zclib.util.GetTextSize(name, zclib.GetFont("zclib_world_font_medium")) * 1.2
			draw.RoundedBox(20, -boxSize/2,-90, boxSize, 210, zclib.colors["black_a200"])
			draw.SimpleText(name, zclib.GetFont("zclib_world_font_medium"), 0, -45, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(Baggy:GetWeedAmount() .. zgo2.config.UoM, zclib.GetFont("zclib_world_font_medium"), 0, 20, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(Baggy:GetWeedTHC() .. "%", zclib.GetFont("zclib_world_font_medium"), 0, 80, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			draw.SimpleText("▼", zclib.GetFont("zclib_world_font_large"), 0, 150, zclib.colors["black_a200"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end,0.05)
	end
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/bong/cl_bong.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Bong = zgo2.Bong or {}
zgo2.Bong.List = zgo2.Bong.List or {}

/*

	Bongs are used to smoke da weed

*/

function zgo2.Bong.Initialize(Bong)
	Bong:SetHoldType(Bong.HoldType)

	timer.Simple(0,function()
		if IsValid(Bong) then
			Bong.UpdateMaterials = nil
		end
	end)
end

function zgo2.Bong.DrawHUD(Bong)

	local w = ScrW()

	local effect_dur = LocalPlayer().zgo2_screeneffect_duration
	if effect_dur and effect_dur > 0 then
		local DurBar = math.Clamp((400 / zgo2.config.HighEffect.MaxDuration) * effect_dur,0,400)
		draw.RoundedBox(0, (w / 2) - 200 * zclib.wM,985 * zclib.hM, 400 * zclib.wM, 10 * zclib.hM,zclib.colors["ui00"])
		draw.RoundedBox(0, (w / 2) - 200 * zclib.wM,985 * zclib.hM, DurBar * zclib.wM, 10 * zclib.hM,zclib.colors["blue02"])
		zclib.util.DrawOutlinedBox((w / 2) - 200 * zclib.wM, 985 * zclib.hM, 400 * zclib.wM, 10 * zclib.hM, 2, color_white)
	end


	local WeedID = Bong:GetWeedID()
	local WeedAmount = Bong:GetWeedAmount()
	if WeedID ~= -1 then
		local WeedData = zgo2.Plant.GetData(WeedID)
		local BongData = zgo2.Bong.GetData(Bong:GetBongID())

		local width = math.Clamp((400 / BongData.capacity) * WeedAmount,0,400)

		if WeedData then
			local barHeight = 50 * zclib.hM
			draw.RoundedBox(0, (w / 2) - 200 * zclib.wM, 1000 * zclib.hM, 400 * zclib.wM, barHeight, zclib.colors[ "ui00" ])
			draw.RoundedBox(0, (w / 2) - 200 * zclib.wM, 1000 * zclib.hM, width * zclib.wM, barHeight, WeedData.style.bud.color01)
			zclib.util.DrawOutlinedBox((w / 2) - 200 * zclib.wM, 1000 * zclib.hM, 400 * zclib.wM, barHeight, 2, color_white)

			draw.SimpleText("[ " .. WeedAmount .. " " .. zgo2.config.UoM .. " ]", zclib.GetFont("zclib_font_small"), w / 2, 1033 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(WeedData.name, zclib.GetFont("zclib_font_mediumsmall"), w / 2, 1015 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

function zgo2.Bong.Think(Bong)
	zgo2.Bong.UpdateTexture(Bong)
end

function zgo2.Bong.Deploy(Bong)
	timer.Simple(0,function()
		if IsValid(Bong) then
			Bong.UpdateMaterials = nil
		end
	end)
end

function zgo2.Bong.Holster(Bong)
	zgo2.Bong.StopLoopedSound(Bong)

	local ply = Bong:GetOwner()

	// Reset the material of the world / viezclib.wMel back to default
	timer.Simple(0,function()
		if IsValid(Bong) then
			Bong:SetMaterial("")
			Bong:SetSubMaterial()
		end
		if not IsValid(ply) then return end
		if ply.GetViewModel then
			local vm = ply:GetViewModel(0)
			if IsValid(vm) then
				vm:SetMaterial("")
				vm:SetSubMaterial()
			end
		end
	end)
end

function zgo2.Bong.OnRemove(Bong)
	zgo2.Bong.StopLoopedSound(Bong)
end

function zgo2.Bong.StopLoopedSound(Bong)
	Bong:StopSound("zgo2_bong_loop")
end

function zgo2.Bong.PreDrawViewModel(Bong,vm, weapon, ply)
	local BongTypeData = zgo2.Bong.GetTypeData(Bong:GetBongID())
	vm:SetModel(BongTypeData.vm)
end

/*
	Updates the bongs Texture and plays the smoking sound
*/
function zgo2.Bong.UpdateTexture(Bong)
	zclib.util.LoopedSound(Bong, "zgo2_bong_loop", Bong:GetIsSmoking())

	local BongData = zgo2.Bong.GetData(Bong:GetBongID())
	local WeedData = zgo2.Plant.GetData(Bong:GetWeedID())

	// Its a hacky solution but it does reset the viewmodel correctly
	local ply = Bong:GetOwner()
	// SUNSET PERF 22/12/2026 : minuterie relancee 4 fois par seconde au plus au lieu de chaque image
	if IsValid(ply) and LocalPlayer() == ply and CurTime() >= (Bong.zgo2_NextReset or 0) then
		Bong.zgo2_NextReset = CurTime() + 0.25
		local timerid = "zgo2_bong_"..Bong:EntIndex()
		zclib.Timer.Remove(timerid)
		zclib.Timer.Create(timerid, 1.25, 1, function()
			if not IsValid(ply) then return end
			if ply.GetViewModel then
				local vm = ply:GetViewModel(0)
				if IsValid(vm) then
					vm:SetMaterial("")
					vm:SetSubMaterial()
				end
			end
		end)
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	if Bong.LastCheck == nil or CurTime() > (Bong.LastCheck + 1) then
		Bong.LastCheck = CurTime()
		Bong.UpdateMaterials = nil
	end

	// If the weed inside the bong changes then we need to update the weed material again
	if Bong:GetWeedID() ~= Bong.LastWeedID then
		Bong.LastWeedID = Bong:GetWeedID()
		Bong.UpdateMaterials = nil
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	// If the bong id changes then we need to update the weed material again
	if Bong:GetBongID() ~= Bong.LastBongID then
		Bong.LastBongID = Bong:GetBongID()
		Bong.UpdateMaterials = nil
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	if Bong.UpdateMaterials then return end
	Bong.UpdateMaterials = true

	// Rebuild material to be save
	// SUNSET PERF 22/12/2026 : une fois par type de bong et par 30 s (avant : chaque seconde et pour chaque bong visible)
	if zgo2.util.NeedMaterialBuild(BongData) then
		zgo2.util.MaterialBuilt(BongData, BongData.style.url)
		zgo2.Bong.RebuildMaterial(BongData)
	end

	// Update world model texture
	zgo2.Bong.ApplyMaterial(Bong,BongData)

	if WeedData then zgo2.Plant.UpdateMaterial(Bong,WeedData,nil,true) end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	// Update view model texture
	if IsValid(ply) and LocalPlayer() == ply and ply.GetViewModel then
		local vm = ply:GetViewModel(0)
		if IsValid(vm) then
			zgo2.Bong.ApplyMaterial(vm, BongData)
			if WeedData then
				zgo2.Plant.UpdateMaterial(vm, WeedData, nil, true)
			end
		end
	end
end

// SUNSET PERF 22/12/2026 : le hook PostPlayerDraw (chaque joueur dessine, a chaque image) faisait doublon :
// SWEP:DrawWorldModel et DrawWorldModelTranslucent (weapons/zgo2_bong/cl_init.lua) appellent deja UpdateTexture.
// La ligne ci-dessous le debranche aussi lors d'un lua refresh.
zclib.Hook.Remove("PostPlayerDraw", "zgo2.Bong.DrawTexture")
]=])
A("addons/gms_zero_weed/lua/","zgo2/bong/cl_bong_editor_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

if SERVER then return end
zgo2 = zgo2 or {}
zgo2.Bong = zgo2.Bong or {}
zgo2.Bong.Editor = zgo2.Bong.Editor or {}

concommand.Add("zgo2_bong_editor", function(ply, cmd, args)
	if zclib.Player.IsAdmin(ply) then
		zgo2.Bong.Editor.MainMenu()
	end
end)

// Stores the bong data we are currently working on
local BongData

// If we edit a existing config then this is the id we overwrite after saving
local OverwriteID

// The Root model of the bong
local BongEntity

local function UpdateMaterial()
	zclib.Timer.Remove("zgo2_editor_preview_update")
	zclib.Timer.Create("zgo2_editor_preview_update", 0.3, 1, function()
		zgo2.Bong.RebuildMaterial(BongData,true)
		zgo2.Bong.ApplyMaterial(BongEntity,BongData,true)
	end)
end

/*
    Opens the Bong selection menu
*/
function zgo2.Bong.Editor.MainMenu()

    zclib.vgui.Page(zgo2.language[ "Bong Selection" ], function(main, top)
        main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
            main:Close()
        end,function() return false end,zgo2.language[ "Close" ])

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

        local SelectedID = -1

        local function InvalidBong() return not zgo2.Bong.GetData(SelectedID) end

        // Only admins can edit the skins
        if zclib.Player.IsAdmin(LocalPlayer()) then

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("delete"), zclib.colors["red01"], function()
                if SelectedID and zgo2.Bong.GetData(SelectedID) then

                    zgo2.vgui.ConfirmationWindow(zgo2.language[ "confirm_delete" ],function()
                        zgo2.config.Bongs[SelectedID] = nil
                        SelectedID = nil

						// Update the config on the SERVER
						zclib.Data.UpdateConfig("zgo2_bong_config")

                        zgo2.vgui.Wait(zgo2.language[ "Bong Editor" ],function()
							zgo2.Bong.Editor.MainMenu()
						end)
                    end)
                end
            end, function() return InvalidBong() end, zgo2.language[ "Delete" ])

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("edit"), zclib.colors["orange01"], function()
                if SelectedID and zgo2.Bong.GetData(SelectedID) then

					local FoundBongData = zgo2.Bong.GetData(SelectedID)
					BongData = table.Copy(FoundBongData)
					BongData = zgo2.Bong.VerifyData(BongData)

					zgo2.Bong.RebuildMaterial(BongData,true)

					OverwriteID = SelectedID

                    zgo2.Bong.Editor.Start()
                end
            end,function() return InvalidBong() end,zgo2.language[ "Edit" ])

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("duplicate"), zclib.colors["blue02"], function()
                if SelectedID and zgo2.Bong.GetData(SelectedID) then

                    zgo2.vgui.ConfirmationWindow(zgo2.language[ "confirm_duplicate" ],function()
                        local m_BongData = table.Copy(zgo2.Bong.GetData(SelectedID))
                        m_BongData.uniqueid = zclib.util.GenerateUniqueID("xxxxxxxxxx")

						m_BongData.name = m_BongData.name .. " Copy"

                        table.insert(zgo2.config.Bongs,m_BongData)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

						// Update the config on the SERVER
						zclib.Data.UpdateConfig("zgo2_bong_config")

                        // NOTE We need to build the material before the snapshoter is gonna use it in the next frame to render the thumbnail
                        // Its something about the Imgur material not being present in the current frame

						// Build every single part of the bongs material
						zgo2.Bong.RebuildMaterial(m_BongData,true)

						zgo2.vgui.Wait(zgo2.language[ "Bong Editor" ],function()
							zgo2.Bong.Editor.MainMenu()
						end)
                    end)
                end
            end,function() return InvalidBong() end,zgo2.language[ "Duplicate" ])

			zgo2.vgui.ImageButton(top, zclib.Materials.Get("clipboard"), zclib.colors[ "blue02" ], function()
				if SelectedID and zgo2.Bong.GetData(SelectedID) then
					// Copys/Formats the select bongs data to the clipboard
					local dat = zgo2.Bong.GetData(SelectedID)
					if dat == nil then return end

					// Convert any job ids to job commands
					dat = zgo2.util.ConvertJobIDToCommand(dat)

					SetClipboardText(zgo2.Editor.BuildClipboard(dat,"AddBong"))

					zclib.vgui.Notify(zgo2.language[ "ClipboardNotify" ], NOTIFY_GENERIC)
				end
			end, function() return InvalidBong() end,  zgo2.language[ "ClipboardTooltip" ] )


            zgo2.vgui.ImageButton(top, zclib.Materials.Get("plus"), zclib.colors["green01"], function()

				BongData = {}
				BongData.uniqueid = zclib.util.GenerateUniqueID("xxxxxxxxxx")
		        BongData = zgo2.Bong.VerifyData(BongData)
				OverwriteID = nil

				zgo2.Bong.RebuildMaterial(BongData,true)

				zgo2.vgui.Wait("Bong Editor",function()
					zgo2.Bong.Editor.Start()
				end)
            end,function() return false end,zgo2.language[ "Create" ])

            local seperator = zclib.vgui.AddSeperator(top)
            seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
            seperator:Dock(RIGHT)
            seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
        end

        local Machines_content = vgui.Create("DPanel", main)
        Machines_content:SetSize(1000 * zclib.wM, 1000 * zclib.hM)
        Machines_content:Dock(FILL)
        Machines_content:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
        Machines_content.Paint = function(s, w, h)
            draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])
            draw.RoundedBox(5, w - 15 * zclib.wM, 0, 15 * zclib.wM, h, zclib.colors["black_a50"])
        end

        local list,scroll = zclib.vgui.List(Machines_content)
        scroll:DockMargin(10 * zclib.wM,0 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
        list:DockMargin(0 * zclib.wM,10 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
        list:SetSpaceY( 10 * zclib.hM)
        list:SetSpaceX( 10 * zclib.wM)

		for k, v in pairs(zgo2.config.Bongs) do
			if not v then continue end
			zgo2.vgui.BongPanel(list, 205, k, v, function() return SelectedID == k end, function(id)
				SelectedID = id
			end,false)
		end
    end)
end

/*
    Opens the Bong editor
*/
local WindowMode = true
function zgo2.Bong.Editor.Start()
    zclib.vgui.Page(zgo2.language[ "Bong Editor" ], function(main, top)

		if WindowMode then
			main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)
			main:SetDraggable(true)
		else
			main:SetSize(ScrW(), ScrH())
			main:SetDraggable(false)
		end
		main:Center()

		local Randomizing = false

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
            main:Close()
        end,function() return false end,zgo2.language["Close"])


		local windowButton = zgo2.vgui.ImageButton(top, zclib.Materials.Get("fullscreen"), zclib.colors[ "orange01" ], function(s)
			WindowMode = not WindowMode

			if WindowMode then
				main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)
				main:SetDraggable(true)
			else
				main:SetSize(ScrW(), ScrH())
				main:SetDraggable(false)
			end

			main:Center()
			s.IconImage = WindowMode and zclib.Materials.Get("fullscreen") or zclib.Materials.Get("minimize")
		end, function() return false end)
		windowButton.IconImage = WindowMode and zclib.Materials.Get("fullscreen") or zclib.Materials.Get("minimize")

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("save"), zclib.colors["green01"], function()

            if OverwriteID then
                // Overwrite existing one
                zgo2.config.Bongs[OverwriteID] = table.Copy(BongData)

				// Send out net Message to all Clients to remove this file so it gets rebuild
				zclib.Snapshoter.Delete("zgo2/bong_" .. BongData.uniqueid,true)
            else
                // Create new
                table.insert(zgo2.config.Bongs,BongData)
            end

			// Update the config on the SERVER
			zclib.Data.UpdateConfig("zgo2_bong_config")

            // NOTE We need to build the material before the snapshoter is gonna use it in the next frame to render the thumbnail
            // Its something about the Imgur material not being present in the current frame

			// Rebuild material
			zgo2.Bong.RebuildMaterial(BongData)

			// Back to the main menu
			zgo2.vgui.Wait(zgo2.language[ "Bong Editor" ],function()
				zgo2.Bong.Editor.MainMenu()
			end)
        end,function() return false end, zgo2.language["Save"])

		local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		///////////////////////////////////////////////
		local RandomizeStart
		local RandomizeDur = 0
		zgo2.vgui.ImageButton(top, zclib.Materials.Get("random_style"), zclib.colors["orange01"], function()

			// Randomize data
			BongData = zgo2.Bong.RandomizeData(BongData)

			// Update model
			UpdateMaterial()

			zgo2.Editor.UpdateControlls()
		end,function() return false end, zgo2.language[ "Randomize Style" ])
		///////////////////////////////////////////////

        local PageContent = vgui.Create("DPanel", main)
        PageContent:SetSize(1000 * zclib.wM, 800 * zclib.hM)
        PageContent:Dock(FILL)
        PageContent:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
        PageContent.Paint = function(s, w, h)
            draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])
        end

		local PreviewContent = vgui.Create("DPanel", PageContent)
		PreviewContent:Dock(FILL)
		PreviewContent:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		PreviewContent.Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors["white_a15"])
		end

		///////////////////////////////////////////////
		local OptionsPnl = vgui.Create("DPanel", PageContent)
        OptionsPnl:SetSize(410 * zclib.wM, 800 * zclib.hM)
        OptionsPnl:Dock(LEFT)
        OptionsPnl:DockPadding(10 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
        OptionsPnl:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
        OptionsPnl.Paint = function(s, w, h) draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"]) end

		local OptionsContainer = vgui.Create("DPanel", OptionsPnl)
		OptionsContainer:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		OptionsContainer:SetSize(410 * zclib.wM, 800 * zclib.hM)
		OptionsContainer:Dock(FILL)
		OptionsContainer.Paint = function(s, w, h) end

		local Options
		local function RebuildOptions(content)
			if IsValid(Options) then Options:Remove() end

	        Options = vgui.Create("DCategoryList", OptionsContainer)
	        Options:SetSize(300 * zclib.wM, 200 * zclib.hM)
	        Options:DockPadding(0, 0 * zclib.hM, 0, 0 * zclib.hM)
	        Options:Dock(FILL)
	        Options.Paint = function(s, w, h) end
	        local sbar = Options:GetVBar()
	    	sbar:SetHideButtons(true)
	    	function sbar:Paint(w, h) draw.RoundedBox(5, w * 0.1, 0, w * 0.8, h, zclib.colors["black_a50"]) end
	    	function sbar.btnUp:Paint(w, h) end
	    	function sbar.btnDown:Paint(w, h) end
	        function sbar.btnGrip:Paint(w, h) draw.RoundedBox(5, w * 0.1, 0, w * 0.8, h, zclib.colors["text01"]) end

			pcall(content,Options)
		end
		///////////////////////////////////////////////

		local BongType = zgo2.Bong.Types[BongData.type]

		// Creates either a 3d or 2d preview
		local preview
		local function BuildPreview()
			if IsValid(preview) then preview:Remove() end

			preview = zclib.vgui.DAdjustableModelPanel({model = BongType.wm})
			preview:OnMouseWheeled( 0 )
			preview:SetParent(PreviewContent)
			preview:Dock(FILL)

			preview:SetDirectionalLight(BOX_TOP, color_white)
			preview:SetDirectionalLight(BOX_FRONT, color_white)
			preview:SetDirectionalLight(BOX_BACK, color_white)
			preview:SetDirectionalLight(BOX_LEFT, color_black)
			preview:SetDirectionalLight(BOX_RIGHT, color_white)

			preview:OnMousePressed( MOUSE_LEFT )
			timer.Simple(0.01,function() if IsValid(preview) then preview:OnMouseReleased( MOUSE_LEFT ) end end)

			BongEntity = preview.Entity
			BongEntity.IsEditor = true

			local function SimpleTextBox(txt, color, font, x, y)
				local txtWidth, txtHeight = zclib.util.GetTextSize(txt, font)
				txtWidth = txtWidth + 20 * zclib.wM
				txtHeight = txtHeight + 5 * zclib.hM
				draw.RoundedBox(5, x - 10 * zclib.wM, y, txtWidth, txtHeight, zclib.colors["black_a100"])
				draw.SimpleText(txt, font, x, y + 3 * zclib.hM, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			function preview:PreDrawModel(ent)
				cam.Start2D()
					surface.SetDrawColor(zclib.colors["text01"])
					surface.SetMaterial(zclib.Materials.Get("zgo2_editor_bg"))
					surface.DrawTexturedRect(0, 0, preview:GetWide(), preview:GetTall())
				cam.End2D()
			end

			function preview:PostDrawModel(ent)
				cam.Start2D()
					local w,h = preview:GetWide(), preview:GetTall()
					if Randomizing then


						surface.SetDrawColor(zclib.colors[ "text01" ])
						surface.SetMaterial(zclib.Materials.Get("zgo2_editor_bg"))
						surface.DrawTexturedRect(0, 0, w, h)

						draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a100" ])

						draw.SimpleText(zgo2.language[ "Randomizing" ], zclib.GetFont("zclib_font_big"), w / 2, h / 2 + 200 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

						if RandomizeStart then
							draw.RoundedBox(5, (w / 2) - w * 0.4, h / 2 + 300 * zclib.hM, w * 0.8, 16 * zclib.hM, zclib.colors[ "black_a100" ])
							local barW = ((w * 0.8) / RandomizeDur) * (CurTime() - RandomizeStart)
							barW = math.Clamp(barW, 0, w * 0.8)
							draw.RoundedBox(5, w / 2 - w * 0.4, h / 2 + 300 * zclib.hM, barW, 16 * zclib.hM, color_white)
						end
					else
						local name = BongData.name
						if name then
							SimpleTextBox(name, zclib.colors["orange01"], zclib.GetFont("zclib_font_big"), 7 * zclib.wM, 10 * zclib.hM)
						end
						draw.RoundedBox(5, 0, h - 80 * zclib.hM, w, 80 * zclib.hM, zclib.colors["black_a200"])
					end
				cam.End2D()
			end

			// Display the restrictions
			zgo2.vgui.Restriction(preview,BongData)

			UpdateMaterial()
		end

		timer.Simple(0,BuildPreview)

		RebuildOptions(function(cat_list)
			zgo2.Editor.CategoryBox(cat_list,zgo2.language["Basic"],function(parent)

				zgo2.Editor.TextEntry(parent, zgo2.language["Name"] .. ":", BongData.name, function(val)
					BongData.name = val
				end)

				zgo2.Editor.Numslider(parent,BongData.price,zgo2.language[ "Price" ],function(val)
					BongData.price = val
				end,0,1000000000,0,function(s)
					s:SetValue(BongData.price)
				end)

				zgo2.Editor.Numslider(parent,BongData.capacity,zgo2.language[ "Capacity" ],function(val)
					BongData.capacity = val
				end,5,100,0,function(s)
					s:SetValue(BongData.capacity)
				end)

				zgo2.vgui.Button(parent,zgo2.language["Rank Restriction"],zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["orange01"], function()
					zgo2.vgui.ListEditor(BongData,zgo2.language["Rank Restriction"],"ranks",zclib.colors["orange01"],function()
						zgo2.Bong.Editor.Start()
					end,function(data)
						BongData = data
					end)
				end)

				zgo2.vgui.Button(parent,zgo2.language["Job Restriction"],zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["blue02"], function()
					zgo2.vgui.ListEditor(BongData,zgo2.language["Job Restriction"],"jobs",zclib.colors["blue02"],function()
						zgo2.Bong.Editor.Start()
					end,function(data)
						BongData = data
					end)
				end)
			end)

			local ImgurMat
			local LastFrame = CurTime()

			zgo2.Editor.CategoryBox(cat_list,zgo2.language["Main"],function(parent)

				// Select which model
				local BongMesh_DComboBox = zgo2.Editor.ComboBox(parent, zgo2.language["Mesh"] .. " - " .. BongData.type, function(index, value, pnl)
					BongData.type = pnl:GetOptionData(index)

					BongType = zgo2.Bong.Types[BongData.type]

					local mdl = zgo2.Bong.Types[BongData.type].wm
					zclib.CacheModel(mdl)
					BongEntity:SetModel(mdl)
					UpdateMaterial()
				end, function(s)
					s:SetValue(BongData.type)
				end)
				for k, v in ipairs(zgo2.Bong.Types) do BongMesh_DComboBox:AddChoice(zgo2.language["Mesh"] .. " - " .. k, k) end

				zgo2.Editor.ColorMixer(parent, BongData.style.color,zgo2.language["Color"], false, function(col)
					BongData.style.color = Color(col.r, col.g, col.b, col.a)
					UpdateMaterial()
				end,function(s)
					s:SetColor(BongData.style.color)
				end)
			end)

			zgo2.Editor.CategoryBox(cat_list,zgo2.language["Image"],function(parent)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

				zgo2.Editor.ColorMixer(parent, BongData.style.img_color,zgo2.language["Color"], true, function(col)
					BongData.style.img_color = Color(col.r, col.g, col.b, col.a)
					UpdateMaterial()
				end,function(s)
					s:SetColor(BongData.style.img_color)
				end)

				zgo2.Editor.BlendMode(parent, BongData.style.blendmode or 0, function(index, value, pnl)
					local val = pnl:GetOptionData(index)
					BongData.style.blendmode = val
					UpdateMaterial()
				end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

				zgo2.Editor.ImageGallery(parent,BongData.style.url,function(val,txt)
					BongData.style.url = val
					ImgurMat = nil
					zclib.Imgur.GetMaterial(tostring(BongData.style.url), function(result)
						if result then
							ImgurMat = result
						else
							BongData.style.url = nil
						end

						UpdateMaterial()
					end)

					if LastFrame ~= CurTime() then
						txt:SetValue(BongData.style.url)
						LastFrame = CurTime()
					end
				end,function(s)
					s:SetValue(BongData.style.url)
				end)


				zgo2.Editor.Numslider(parent,BongData.style.pos_x,zgo2.language["PositionX"],function(val)
					BongData.style.pos_x = val
					UpdateMaterial()
				end,0,1,2,function(s)
					s:SetValue(BongData.style.pos_x)
				end)

				zgo2.Editor.Numslider(parent,BongData.style.pos_y,zgo2.language["PositionY"],function(val)
					BongData.style.pos_y = val
					UpdateMaterial()
				end,0,1,2,function(s)
					s:SetValue(BongData.style.pos_y)
				end)

				zgo2.Editor.Numslider(parent,BongData.style.scale,zgo2.language["Scale"],function(val)
					BongData.style.scale = val
					UpdateMaterial()
				end,0.1,15,2,function(s)
					s:SetValue(BongData.style.scale)
				end)

				if BongData and BongData.style.url then
					zclib.Imgur.GetMaterial(tostring(BongData.style.url), function(result)
						if result then
							ImgurMat = result
							UpdateMaterial()
						end
					end)
				end
			end)

			zgo2.Editor.CategoryBox(cat_list,zgo2.language["Shine"],function(parent)

				zgo2.Editor.Numslider(parent,BongData.style.phongexponent,zgo2.language["Exponent"],function(val)
					BongData.style.phongexponent = val
					UpdateMaterial()
				end,1,25,2,function(s)
					s:SetValue(BongData.style.phongexponent)
				end)

				zgo2.Editor.Numslider(parent,BongData.style.phongboost,zgo2.language["Boost"],function(val)
					BongData.style.phongboost = val
					UpdateMaterial()
				end,0,25,2,function(s)
					s:SetValue(BongData.style.phongboost)
				end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

				zgo2.Editor.ColorMixer(parent, BongData.style.phongtint,zgo2.language["Tint"], false, function(col)
					BongData.style.phongtint = col
					UpdateMaterial()
				end,function(s)
					s:SetColor(BongData.style.phongtint)
				end)

				zgo2.Editor.Numslider(parent,BongData.style.fresnel,zgo2.language["Fresnel"],function(val)
					BongData.style.fresnel = val
					UpdateMaterial()
				end,0,3,2,function(s)
					s:SetValue(BongData.style.fresnel)
				end)
			end)

			local _2dpreview = vgui.Create("DButton", cat_list)
			_2dpreview:SetText("")
			_2dpreview:SetSize(350 * zclib.wM, 350 * zclib.hM)
			_2dpreview:Dock(TOP)
			_2dpreview:DockMargin(0 * zclib.wM,10 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
			_2dpreview.DrawUV = false
			_2dpreview.Paint = function(s, w, h)

				zgo2.Bong.DrawTexture(w, h,BongData,ImgurMat,true)

				if s.DrawUV then
					surface.SetDrawColor(zclib.colors["white_a100"])
					surface.SetMaterial(BongType.uv)
					surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
				end
			end
			_2dpreview.DoClick = function(s)
				zclib.vgui.PlaySound("UI/buttonclick.wav")
				s.DrawUV = not s.DrawUV
			end
		end)
    end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/bong/cl_bong_material.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Bong = zgo2.Bong or {}

local function GetMaterialName(BongData,IsEditor)
	return IsEditor and "zgo2_bong_editor" or "zgo2_bong_" .. BongData.uniqueid
end

/*
	Rebuilds / Updates all materials which are used for this plant
*/
function zgo2.Bong.RebuildMaterial(BongData,IsEditor)
	zgo2.Bong.GetMaterial(BongData,GetMaterialName(BongData,IsEditor))
end

/*
	Update the plants material
*/
function zgo2.Bong.ApplyMaterial(Bong, BongData, IsEditor)
	if not IsValid(Bong) then return end
	local mat = "!" .. GetMaterialName(BongData, IsEditor)

	// NOTE SetSubMaterial doesent seem to work on a real SERVER on CLIENT
	// https://github.com/Facepunch/garrysmod-issues/issues/3362
	// For now if the bong is a client model we can use SetSubMaterial but if the weapon got dropped then just use SetMaterial, it does not look too bad so ok
	if Bong:GetClass() == "viewmodel" then
		Bong:SetSubMaterial(zgo2.Bong.Types[ BongData.type ].id, mat)
	else
		Bong:SetMaterial(mat)
	end
end

/*
	Creates / Caches / Updates the final lua material
*/
zgo2.Bong.CachedMaterials = zgo2.Bong.CachedMaterials or {}
function zgo2.Bong.GetMaterial(BongData,MatID)
	local m_material

	// Create / Cache the material
	if zgo2.Bong.CachedMaterials[MatID] == nil then
		zgo2.Print("Cached "..tostring(MatID))
		zgo2.Bong.CachedMaterials[MatID] = CreateMaterial(MatID, "VertexLitGeneric", {
			["$basetexture"] = "zerochain/props_growop2/bong/zgo2_bong_glass",

			["$color2"] = "[1 1 1]",

			["$halflambert"] = 1,
			["$model"] = 1,
			["$nodecal"] = 1,
			["$surfaceprop"] = "glass",
			["$nocull"] = 1,

			["$alphatest"] = 1,
			["$alphatestreference"] = 0.5,

			["$bumpmap"] = zgo2.Bong.Types[BongData.type].nrm or "null-bumpmap",
			["$normalmapalphaenvmapmask"] = 1,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			["$envmap"] = "env_cubemap",
			["$envmaptint"] = "[1 1 1]",
			["$envmapfresnel"] = 1,

			["$phong"] = 1,
			["$phongexponent"] = 15,
			["$phongboost"] = 0.5,
			["$phongfresnelranges"] = "[1 1 1]",
			["$phongtint"] = "[1 1 1]",
		})
	end
	m_material = zgo2.Bong.CachedMaterials[MatID]

	// Load imgur image
	if BongData.style.url then

		zclib.Imgur.GetMaterial(tostring(BongData.style.url), function(ImgurMat)

			local base_target = zgo2.util.PushTexture(0,0,0,255,MatID,function()

				local w,h = ScrW(), ScrH()

				zgo2.Bong.DrawTexture(w,h, BongData, ImgurMat)

				zclib.Blendmodes.Blend("Additive",false,function()
					surface.SetDrawColor(BongData.style.color)
					surface.SetMaterial(zgo2.Bong.Types[BongData.type].diff)
					surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
				end)
			end)
			m_material:SetTexture("$basetexture", base_target)
		end)
	else
		local base_target = zgo2.util.PushTexture(0,0,0,255,MatID,function()

			local w,h = ScrW(), ScrH()

			zgo2.Bong.DrawTexture(w,h, BongData, nil)

			zclib.Blendmodes.Blend("Additive",false,function()
				surface.SetDrawColor(BongData.style.color)
				surface.SetMaterial(zgo2.Bong.Types[BongData.type].diff)
				surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
			end)
		end)
		m_material:SetTexture("$basetexture", base_target)
	end

	m_material:SetVector("$color2", zclib.util.ColorToVector(BongData.style.color))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	m_material:SetInt("$halflambert", 1)
	m_material:SetInt("$model", 1)
	m_material:SetInt("$nocull", 1)

	local v_spec_color = zclib.util.ColorToVector(BongData.style.phongtint)
	v_spec_color = Vector(v_spec_color.x * BongData.style.fresnel,v_spec_color.y * BongData.style.fresnel,v_spec_color.z * BongData.style.fresnel)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	m_material:SetInt("$phong", 1)
	m_material:SetFloat("$phongexponent", BongData.style.phongexponent)
	m_material:SetFloat("$phongboost", BongData.style.phongboost)
	m_material:SetVector("$phongfresnelranges", Vector(1, 4, 6))
	m_material:SetVector("$phongtint", v_spec_color)

	m_material:SetFloat("$alphatestreference",0.01)

	m_material:SetVector("$envmaptint", v_spec_color)
	m_material:SetFloat("$envmapfresnel", BongData.style.fresnel)

	m_material:SetTexture("$bumpmap", zgo2.Bong.Types[BongData.type].nrm or "null-bumpmap")
	m_material:SetInt("$normalmapalphaenvmapmask", 1)

	m_material:SetInt("$rimlight", 1)
	m_material:SetFloat("$rimlightexponent", BongData.style.phongexponent)
	m_material:SetFloat("$rimlightboost", BongData.style.fresnel)

	// $model + $nodecal  + $nocull + $normalmapalphaenvmapmask
	m_material:SetInt("$flags", 2048 + 67108864 + 8192 + 256 + 536870912 + 4194304 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	// Refresh the material
	m_material:Recompute()

	return m_material
end

/*
	Draws the final texture using multiply blend modes and gradients
*/
local BaseTexMatNoAlpha = Material("zerochain/props_growop2/bong/zgo2_bong_mat.png","ignorez smooth")
function zgo2.Bong.DrawTexture(w, h, BongData,ImgurMat,IsPreview)

	local col = BongData.style.color

	surface.SetDrawColor(col.r,col.g,col.b,255)
	surface.SetMaterial(BaseTexMatNoAlpha)
	surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)

	surface.SetDrawColor(col.r,col.g,col.b,col.a)
	surface.SetMaterial(zgo2.Bong.Types[BongData.type].diff)
	surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if ImgurMat then

		local imgCol = BongData.style.img_color

		local x, y = BongData.style.pos_x or 0, BongData.style.pos_y or 0
		local u0, v0 = 0 + x, 0 + y
		local u1, v1 = 1 + x, 1 + y

		if BongData.style.blendmode == 0 then
			// Dont blend
			surface.SetDrawColor(imgCol.r,imgCol.g,imgCol.b,imgCol.a)
			surface.SetMaterial(ImgurMat)
			surface.DrawTexturedRectUV(0, 0, w, h, u0 * BongData.style.scale, v0 * BongData.style.scale, u1 * BongData.style.scale, v1 * BongData.style.scale)
		else

			// Blend according to mode
			local bm = zclib.Blendmodes.List[BongData.style.blendmode]
			render.OverrideBlend(true, bm.srcBlend, bm.destBlend, bm.blendFunc, bm.srcBlendAlpha, bm.destBlendAlpha, bm.blendFuncAlpha)
				surface.SetDrawColor(imgCol.r,imgCol.g,imgCol.b,imgCol.a)
				surface.SetMaterial(ImgurMat)
				surface.DrawTexturedRectUV(0, 0, w, h, u0 * BongData.style.scale, v0 * BongData.style.scale, u1 * BongData.style.scale, v1 * BongData.style.scale)
			render.OverrideBlend( false )
		end
	end
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/bong/sh_bong.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Bong = zgo2.Bong or {}

/*

	Bongs are used to smoke da weed

*/

zgo2.Bong.Types = {}
local function AddBongType(data)
	zclib.CacheModel(data.vm)
	table.insert(zgo2.Bong.Types,data)
end
AddBongType({
	wm = "models/zerochain/props_growop2/zgo2_bong01_wm.mdl",
	vm = "models/zerochain/props_growop2/zgo2_bong01_vm.mdl",
	uv = Material("materials/zerochain/zgo2/bong/bong01_uv.png", "noclamp smooth"),
	id = 1,
	diff = Material("zerochain/props_growop2/bong01/zgo2_bong01_diff.png","ignorez smooth"),
	nrm = "zerochain/props_growop2/bong01/zgo2_bong01_nrm",
})

AddBongType({
	wm = "models/zerochain/props_growop2/zgo2_bong02_wm.mdl",
	vm = "models/zerochain/props_growop2/zgo2_bong02_vm.mdl",
	uv = Material("materials/zerochain/zgo2/bong/bong02_uv.png", "noclamp smooth"),
	id = 1,
	diff = Material("zerochain/props_growop2/bong02/zgo2_bong02_diff.png","ignorez smooth"),
	nrm = "zerochain/props_growop2/bong02/zgo2_bong02_nrm",
})

AddBongType({
	wm = "models/zerochain/props_growop2/zgo2_bong03_wm.mdl",
	vm = "models/zerochain/props_growop2/zgo2_bong03_vm.mdl",
	uv = Material("materials/zerochain/zgo2/bong/bong03_uv.png", "noclamp smooth"),
	id = 1,
	diff = Material("zerochain/props_growop2/bong03/zgo2_bong03_diff.png","ignorez smooth"),
	nrm = "zerochain/props_growop2/bong03/zgo2_bong03_nrm",
})

/*
	Get the Bong type data
*/
function zgo2.Bong.GetTypeData(UniqueID)
	local dat = zgo2.Bong.GetData(UniqueID)
	return zgo2.Bong.Types[dat.type]
end

/*
	Get the UniqueID
*/
function zgo2.Bong.GetID(ListID)
    return zgo2.Bong.GetData(ListID).uniqueid
end

/*
	Get the list id
*/
function zgo2.Bong.GetListID(UniqueID)
    return zgo2.config.Bongs_ListID[UniqueID] or 0
end

/*
	Get the Bong config data
*/
function zgo2.Bong.GetData(UniqueID)
    if UniqueID == nil then return end

    // If its a list id then lets return its data
    if zgo2.config.Bongs[UniqueID] then return zgo2.config.Bongs[UniqueID] end

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Bong.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Bongs[id] then
        return zgo2.config.Bongs[id]
    end
end

/*
	Returns the bongs name
*/
function zgo2.Bong.GetName(UniqueID)
    local dat = zgo2.Bong.GetData(UniqueID)
	if not dat then return "Unknown" end
	return dat.name or "Unknown"
end

/*
	Modify the provided Bong data so its not missing any config value
*/
function zgo2.Bong.VerifyData(Data)
	local BongData = table.Copy(Data)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	BongData.type = BongData.type or 1
	BongData.name = BongData.name or "Bong"
	BongData.price = BongData.price or 1000
	BongData.capacity = BongData.capacity or 25

	BongData.ranks = BongData.ranks or {}
	BongData.jobs = BongData.jobs or {}

	BongData.style = BongData.style or {}
	BongData.style.color = BongData.style.color or color_white
	BongData.style.blendmode = BongData.style.blendmode or 0
	BongData.style.url = BongData.style.url or ""
	BongData.style.scale = BongData.style.scale or 1
	BongData.style.img_color = BongData.style.img_color or color_white
	BongData.style.pos_x = BongData.style.pos_x or 0
	BongData.style.pos_y = BongData.style.pos_y or 0

	BongData.style.phongexponent = BongData.style.phongexponent or 15
	BongData.style.phongboost = BongData.style.phongboost or 0.5
	BongData.style.phongtint = BongData.style.phongtint or color_white
	BongData.style.fresnel = BongData.style.fresnel or 1

	return BongData
end

/*
	Randomizes the Bong values of the provided data
*/
function zgo2.Bong.RandomizeData(BongData)

	BongData.style.url = imgid
	BongData.style.scale = math.Rand(0.1,1.5)
	BongData.style.color = ColorRand(false)
	BongData.style.alpha = math.Rand(0.1,1)

	return BongData
end


//////////////////////////////////////////

file.CreateDir( "zgo2" )
local function LoadBongData(data)

	zgo2.Print("Loaded Bong Skins")

	// Convert any job command to job ids before loading
	data = zgo2.util.ConvertJobCommandToJobID(data)

	zgo2.config.Bongs = table.Copy(data)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	// Verify the data
	for k,v in pairs(zgo2.config.Bongs) do
		zgo2.config.Bongs[k] = zgo2.Bong.VerifyData(v) 
	end

	// Rebuild its materials
	if CLIENT then
		// NOTE This is so important, we need to delay the rebuild action
		timer.Simple(1,function()
			for k, v in pairs(zgo2.config.Bongs) do
				// Predownload the imgur images
				zclib.Imgur.GetMaterial(tostring(v.style.url), function(result)
					zgo2.Bong.RebuildMaterial(v)
				end)
			end
		end)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

timer.Simple(0, function()
	zclib.Data.Setup("zgo2_bong_config", "[Zero´s GrowOP - 2]", "zgo2/config_bong.txt", function() return zgo2.config.Bongs end, function(data)
		// OnLoaded

		LoadBongData(data)
	end, function()
		// OnSend
	end, function(data)
		// OnReceived
		LoadBongData(data)
	end, function(list)
		//OnIDListRebuild
		zgo2.config.Bongs_ListID = table.Copy(list)
	end,function(data)
		// OnPreSave

		// Convert any job id to its job command before saving
		data = zgo2.util.ConvertJobIDToCommand(data)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		return data
	end)
end)

if SERVER then
	concommand.Add("zgo2_bong_factory_reset", function(ply, cmd, args)
		if zclib.Player.IsAdmin(ply) then

			zgo2.util.ConfirmAction(ply,function()

				// Remove the config data
				zclib.Data.Remove(ply,"zgo2_bong_config")

				// Reload default config
				include("sh_zgo2_config_bong.lua")

				// Send the file to all clients
				zclib.Data.UpdateConfig("zgo2_bong_config")

				zclib.Notify(ply, "Bong config reset, restart server to have full effect.", 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

				// Tell all clients to remove their thumbnails
				zclib.Snapshoter.Delete("zgo2")
			end)
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/clipper/cl_clipper.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Clipper = zgo2.Clipper or {}
zgo2.Clipper.List = zgo2.Clipper.List or {}

/*

	Clippers are used to clip dried weedbranches in to single flowers

*/

function zgo2.Clipper.Initialize(Clipper)

	timer.Simple(1, function()
		if IsValid(Clipper) then
			Clipper.m_Initialized = true
		end
	end)
end

function zgo2.Clipper.OnRemove(Clipper)
	Clipper:StopSound("zgo2_grind_empty")
	Clipper:StopSound("zgo2_grind_weed")

	if IsValid(Clipper.ActiveWeedBranch) then
		Clipper.ActiveWeedBranch:Remove()
	end

	// SUNSET 22/12/2026 : les autres branches restaient en memoire (zgo2.Clipper.Draw les recree au besoin)
	if Clipper.WeedBranches then
		for _,v in pairs(Clipper.WeedBranches) do
			if IsValid(v) then v:Remove() end
		end
	end

	if Clipper.LeafEmitter and Clipper.LeafEmitter:IsValid() then
		Clipper.LeafEmitter:Finish()
		Clipper.LeafEmitter = nil
	end
end

/*
	Draw ui stuff
*/
local vec,ang = Vector(-7.8,0,40.5),Angle(0,-90,90)
local vec01,ang01 = Vector(5.6,-28.2,6),Angle(0,0,90)
local vec02,ang02 = Vector(4.2,-15,31.7),Angle(0,0,90)

-- SUNSET 15/12/2026 : chez un joueur qui n'a pas (encore) le modele de la machine, l'os n'existe pas et
-- LookupBone renvoie nil : une erreur a chaque image. On saute alors la rotation.
local function TournerRouleau(Clipper, os, angle)
	local id = Clipper:LookupBone(os)
	if id then Clipper:ManipulateBoneAngles(id, Angle(0, 0, angle)) end
end

function zgo2.Clipper.OnDraw(Clipper)

	if zclib.Convar.GetBool("zclib_cl_drawui") then
		cam.Start3D2D(Clipper:LocalToWorld(vec), Clipper:LocalToWorldAngles(ang), 0.05)
			zgo2.util.DrawBar(370,25,zclib.Materials.Get("zgo2_icon_weed"), zclib.colors[ "orange01" ],0, 50, (1 / 100) * Clipper:GetProgress())
		cam.End3D2D()

		// Draw some power indicator
		if Clipper:GetPower() > 0 then
			cam.Start3D2D(Clipper:LocalToWorld(vec01), Clipper:LocalToWorldAngles(ang01), 0.05)
				zgo2.util.DrawBar(250,50,zclib.Materials.Get("zgo2_icon_power"), zclib.colors[ "orange01" ],0, 0, (1 / zgo2.config.Battery.Power) * Clipper:GetPower())
			cam.End3D2D()
		end

		// Draw some motor switch indicator
		if Clipper:GetHasMotor() then
			local w, h = 100, 100
			cam.Start3D2D(Clipper:LocalToWorld(vec02), Clipper:LocalToWorldAngles(ang02), 0.05)

				draw.RoundedBox(h/2, -w / 2, -h / 2, w, h, Clipper:GetMotorSwitch() and zclib.colors["orange01"] or zclib.colors["blue02"])
				surface.SetDrawColor(zclib.colors[ "white_a100" ])
				surface.SetMaterial(zclib.Materials.Get("switch"))
				surface.DrawTexturedRectRotated(0, 0, w, h, 0)

				if Clipper:OnMotorSwitch(LocalPlayer()) then
					draw.RoundedBox(h / 2, -w / 2, -h / 2, w, h, zclib.colors[ "white_a100" ])
				end
			cam.End3D2D()
		end
	end

	zclib.util.LoopedSound(Clipper, "zgo2_grind_empty", (Clipper.SpinSpeed or 0) > 0.02)
	zclib.util.LoopedSound(Clipper, "zgo2_grind_weed", (Clipper.SpinSpeed or 0) > 0.3 and Clipper:GetWeedID() > 0)

	if Clipper:GetSpin() then
		Clipper.SpinSpeed = math.Clamp(math.Round(Lerp(FrameTime() * 0.8, Clipper.SpinSpeed or 0, 1),5), 0, 1)

		if Clipper.FadeIn == nil then
			Clipper.FadeIn = true

			if Clipper.Sounds[ "zgo2_grind_empty" ] then
				Clipper.Sounds[ "zgo2_grind_empty" ]:ChangePitch(70, 0)
				Clipper.Sounds[ "zgo2_grind_empty" ]:ChangePitch(100, 1.5)
				Clipper.Sounds[ "zgo2_grind_empty" ]:ChangeVolume(0, 0)
				Clipper.Sounds[ "zgo2_grind_empty" ]:ChangeVolume(1, 0.5)
			end

			if Clipper.Sounds[ "zgo2_grind_weed" ] then
				Clipper.Sounds[ "zgo2_grind_weed" ]:ChangePitch(70, 0)
				Clipper.Sounds[ "zgo2_grind_weed" ]:ChangePitch(100, 1.5)
				Clipper.Sounds[ "zgo2_grind_weed" ]:ChangeVolume(0, 0)
				Clipper.Sounds[ "zgo2_grind_weed" ]:ChangeVolume(1, 0.5)
			end
		end
	else
		Clipper.SpinSpeed = math.Clamp(math.Round(Lerp(FrameTime() * 0.8, Clipper.SpinSpeed or 0, 0),5), 0, 1)

		if Clipper.FadeIn then
			Clipper.FadeIn = nil

			if Clipper.Sounds[ "zgo2_grind_empty" ] then
				Clipper.Sounds[ "zgo2_grind_empty" ]:ChangePitch(100, 0)
				Clipper.Sounds[ "zgo2_grind_empty" ]:ChangePitch(70, 1.5)
				Clipper.Sounds[ "zgo2_grind_empty" ]:ChangeVolume(1, 0)
				Clipper.Sounds[ "zgo2_grind_empty" ]:ChangeVolume(0, 1.5)
			end

			if Clipper.Sounds[ "zgo2_grind_weed" ] then
				Clipper.Sounds[ "zgo2_grind_weed" ]:ChangePitch(100, 0)
				Clipper.Sounds[ "zgo2_grind_weed" ]:ChangePitch(70, 1.5)
				Clipper.Sounds[ "zgo2_grind_weed" ]:ChangeVolume(1, 0)
				Clipper.Sounds[ "zgo2_grind_weed" ]:ChangeVolume(0, 1.5)
			end
		end
	end

	if Clipper.SpinSpeed > 0.01 then
		Clipper.SwenkRotation = (Clipper.SwenkRotation or 0) + (Clipper.SpinSpeed * 0.5)
		TournerRouleau(Clipper, "roll01_jnt", Clipper.SwenkRotation)
		TournerRouleau(Clipper, "roll02_jnt", Clipper.SwenkRotation)
		TournerRouleau(Clipper, "roll03_jnt", -Clipper.SwenkRotation)
		TournerRouleau(Clipper, "roll04_jnt", -Clipper.SwenkRotation)
	end


	if (Clipper.NextProgressCheck == nil or CurTime() > Clipper.NextProgressCheck) then
		Clipper.IsProgressing = (Clipper.LastProgress or 0) ~= Clipper:GetProgress()
		Clipper.LastProgress = Clipper:GetProgress()
		Clipper.NextProgressCheck = CurTime() + 1
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	// Emit weed leaf effect
	zgo2.Clipper.LeafEmitter(Clipper,Clipper.IsProgressing )
end

/*
	Adds the Clipper to the list
*/
function zgo2.Clipper.OnThink(Clipper)
	if zgo2.Clipper.List[Clipper] == nil then
		zgo2.Clipper.List[Clipper] = true
	end

	if zgo2.Plant.UpdateMaterials[ Clipper ] == nil then
		zgo2.Plant.UpdateMaterials[ Clipper ] = true
	end
end

function zgo2.Clipper.PreDraw()
	for Clipper,_ in pairs(zgo2.Clipper.List) do

        if not IsValid(Clipper) then
			continue
		end

		if not Clipper.m_Initialized then continue end

		if zclib.util.InDistance(Clipper:GetPos(), LocalPlayer():GetPos(), 300) == false then
			if IsValid(Clipper.ActiveWeedBranch) then
				Clipper.ActiveWeedBranch:Remove()
			end
			continue
		end

		zgo2.Clipper.Draw(Clipper)
    end
end
zclib.Hook.Remove("PreDrawOpaqueRenderables", "zgo2_Clipper_draw")
zclib.Hook.Add("PreDrawOpaqueRenderables", "zgo2_Clipper_draw", function(bDrawingDepth, bDrawingSkybox, isDraw3DSkybox)
	if not isDraw3DSkybox then
		zgo2.Clipper.PreDraw()
	end
end)

/*
	Draw the weedbranche
*/
local function AddWeedStick(PlantData)
	local ent = ClientsideModel("models/zerochain/props_growop2/zgo2_weedstick.mdl")
	if not IsValid(ent) then return end
	ent:Spawn()

	// Disable normal leafs
	ent:SetBodygroup(4,1)

	// Enable shrunk leafs
	ent:SetBodygroup(6,1)
	ent:SetBodygroup(7,1)
	ent:SetBodygroup(8,1)

	// Disable hair
	//ent:SetBodygroup(3,1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	ent:SetNoDraw(true)

	// Creates / Updates the plants lua materials
	zgo2.Plant.UpdateMaterial(ent,PlantData,false,true)

	ent.RndRotation = math.random(8)
	ent.RndSpin = math.random(360)

	return ent
end

local offset = Vector(0,0,38)
function zgo2.Clipper.Draw(Clipper)

	local PlantData = zgo2.Plant.GetData(Clipper:GetWeedID())
	if not PlantData then

		if IsValid(Clipper.ActiveWeedBranch) then
			Clipper.ActiveWeedBranch:Remove()
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		if not Clipper.WeedBranches then return end
		for i,v in ipairs(Clipper.WeedBranches) do
			if IsValid(Clipper.WeedBranches[i]) then
				Clipper.WeedBranches[i]:Remove()
			end
		end
		Clipper.WeedBranches = nil
		return
	end

	if Clipper.WeedBranches == nil then Clipper.WeedBranches = {} end

	local count = Clipper:GetStickCount() - 1

	Clipper.SmoothProgress = Lerp(FrameTime() * 6,Clipper.SmoothProgress or 0,(1 / 100) * Clipper:GetProgress())

	if Clipper:GetProgress() == 0 and Clipper.SmoothProgress ~= 0 then
		Clipper.SmoothProgress = 0

		if IsValid(Clipper.ActiveWeedBranch) then zgo2.Plant.UpdateMaterial(Clipper.ActiveWeedBranch,PlantData,false,true) end
	end

	// Everything "behind" this normal will be clipped
	local normal = Clipper:GetUp()
	local position = normal:Dot( Clipper:LocalToWorld(offset) )

	local oldEC = render.EnableClipping( true )
	render.PushCustomClipPlane( normal, position )

	if not IsValid(Clipper.ActiveWeedBranch) then
		Clipper.ActiveWeedBranch = AddWeedStick(PlantData)
	else
		local ent = Clipper.ActiveWeedBranch
		local fract = 1 - Clipper.SmoothProgress
		ent:SetPos(Clipper:LocalToWorld(Vector(3, 0, 15 + 40 * fract)))

		if Clipper.SpinSpeed and ent.RndRotation then
			local wAng = Angle(0, (Clipper.SpinSpeed or 0) > 0.1 and (CurTime() * 90) or 0, 10 * math.sin((CurTime() + (ent.RndRotation or 0)) * ((Clipper.SpinSpeed or 0) > 0.1 and 6 or 0)))
			ent:SetAngles(Clipper:LocalToWorldAngles(wAng))
		end

		ent:DrawModel()
	end


	// Remove any weedsticks that are too much
	for i,v in ipairs(Clipper.WeedBranches) do
		if i > count and IsValid(Clipper.WeedBranches[i]) then
			Clipper.WeedBranches[i]:Remove()
		end
	end

	// Create / Update the weedsticks
	for i = 1,count do
		if not IsValid(Clipper.WeedBranches[i]) then
			Clipper.WeedBranches[i] = AddWeedStick(PlantData)
		else
			local ent = Clipper.WeedBranches[i]

			local spin = (Clipper.SpinSpeed or 0) > 0.1 and CurTime() * 0.25 or 0

			local x,y = math.sin(i + spin) * 3,math.cos(i + spin) * 3

			ent:SetPos(Clipper:LocalToWorld(Vector(3.4 + x, 0 + y, 55)))

			ent:SetAngles(Clipper:LocalToWorldAngles(Angle(x * 2,ent.RndSpin,-y * 3)))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

			ent:DrawModel()
		end
	end

	render.PopCustomClipPlane()
	render.EnableClipping( oldEC )
end

local emitterOffset = Vector(10, 0, 25)
local particleGravity = Vector(0, 0, -300)
function zgo2.Clipper.LeafEmitter(Clipper,emit)
	local PlantData = zgo2.Plant.GetData(Clipper:GetWeedID())

	if not emit or not PlantData then
		if Clipper.LeafEmitter and Clipper.LeafEmitter:IsValid() then
			Clipper.LeafEmitter:Finish()
			Clipper.LeafEmitter = nil
		end
		return
	end

	if Clipper.NextLeafEmit and CurTime() < Clipper.NextLeafEmit then return end
	Clipper.NextLeafEmit = CurTime() + 0.05

	if not Clipper.LeafEmitter or not Clipper.LeafEmitter:IsValid() then Clipper.LeafEmitter = ParticleEmitter( Clipper:GetPos() , true ) end

	local particle = Clipper.LeafEmitter:Add("!zgo2_plant_leaf0" .. math.random(1, 2) .. "_dried_" .. PlantData.uniqueid, Clipper:LocalToWorld(emitterOffset))
	particle:SetVelocity(Clipper:GetRight() * math.Rand(-50,50) + Clipper:GetForward() * math.Rand(20,110))
	particle:SetVelocityScale( true )

	particle:SetAngles(Angle(-90,math.Rand(0, 360),0))
	particle:SetAngleVelocity(Angle(0,math.Rand(0, 360),0))

	particle:SetDieTime(math.Rand(2, 9))

	local size = math.Rand(5, 9)
	particle:SetStartSize(size)
	particle:SetEndSize(size)

	particle:SetCollide(true)
	particle:SetBounce(0.26)

	particle:SetGravity(particleGravity)
	particle:SetAirResistance(1)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
]=])

