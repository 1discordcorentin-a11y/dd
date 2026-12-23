-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_cc8c575994c5.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_gms_radio/lua/","realistic_radio/languages/sh_language_ru.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio = Realistic_Radio or {}
Realistic_Radio.Language = Realistic_Radio.Language or {}

Realistic_Radio.Language["ru"] = {
    ["createfreq"] = "Создать канал", 
    ["joinfreq"] = "Присоединиться к каналу", 
    ["insertpassword"] = "Введите пароль", 
    ["nothingfreq"] = "Нету защищённых каналов", 
    ["freq"] = "Частота", 
    ["mute"] = "Заглушить микрофон", 
    ["nosound"] = "Заглушить звук", 
    ["unmute"] = "Снять заглушение микрофона",
    ["offnosound"] = "Снять заглушение звука",
    ["yourfreq"] = "Ваша частота", 
    ["radiooff"] = "РАДИО ОТКЛЮЧЕНО", 
    ["rightclick"] = "ПКМ",
    ["turnon"] = "Включить рацию",
    ["beforetutorial"] = "ПЕРЕД ОБУЧЕНИЕМ",
    ["nexttutorial"] = "СЛЕД. СТРАНИЦА",
    ["tutorialtitle"] = "ОБУЧЕНИЕ ПО ИСПОЛЬЗОВАНИЮ РАДИО",
    ["tuto1"] = "Это главное меню радио, здесь вы можете изменить частоту",
    ["tuto2"] = "Вы можете использовать цифры на клавиатуре, чтобы настроить частоту",
    ["tuto3"] = "Вы можете использовать стрелки на клавиатуре, чтобы выбрать кнопку в меню радио",
    ["tuto4"] = "Вы также можете использовать колёсико мыши, чтобы изменить частоту",
    ["tuto5"] = "Вы можете нажать Enter, чтобы подтвердить действие",
    ["tuto6"] = "В этом меню вы можете настроить защищённый канал связи с паролем",
    ["tuto7"] = "Вы можете использовать Enter, чтобы создать канал",
    ["tuto8"] = "Вы можете использовать Enter, чтобы войти в канал",
    ["tuto9"] = "Это меню выбора защищённых каналов, здесь вы можете выбрать канал и войти в него",
    ["tuto10"] = "Чтобы войти в голосовой вам нужно ввести пароль, иначе у вас будут только шумы в рации",
    ["tuto11"] = "Вы можете использовать цифры на клавиатуре, чтобы вписать пароль",
    ["help"] = "У вас есть радио! Если вы не знаете как им пользоваться, пропишите /rdo",
    ["alreadysecure"] = "Данная частота уже защищена",
    ["cantcreatesecure1"] = "Вы не можете создать канал с этой работой", 
    ["cantjoinfreq"] = "Вы не можете войти в данный защищённый канал с этой работой",
    ["offStopSound"] = "Вы сняли заглушение рации",
    ["unmutenotify"] = "Вы сняли заглушение микрофона",
    ["mutesoundnotify"] = "Вы заглушили рацию",
    ["mutenotify"] = "Вы заглушили микрофон рации",
    ["joinedfrequency"] = "Вы должны войти в канал",
    ["passwordfailed"] = "Пароль неверный",
    ["passwordproblem"] = "Пароль должен состоять из 4 цифр",
    ["frequencyno0"] = "Частота не может быть 0",
    ["cancreatesecurefreq"] = "На данной частоте уже кто-то есть! Вы не можете сделать её защищённой",
    ["toomuchsecure"] = "Слишком много защищённых каналов, подождите пока кто-то не удалит!",
    ["joinedyour"] = "вход в защищённый канал !",
    ["cantjoinyoursecure"] = "Вы не можете войти в свой же защищённый канал",
}
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/languages/sh_language_tr.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio = Realistic_Radio or {}
Realistic_Radio.Language = Realistic_Radio.Language or {}

Realistic_Radio.Language["tr"] = {
    ["createfreq"] = "Frekans Oluştur", 
    ["joinfreq"] = "Frekans'a katıl", 
    ["insertpassword"] = "Parolayı Girin", 
    ["nothingfreq"] = "Güvenli olmayan Frekans", 
    ["freq"] = "Frekans", 
    ["mute"] = "Mik. kapat", 
    ["nosound"] = "Sesi kapat", 
    ["unmute"] = "Mik. aç",
    ["offnosound"] = "Sesi aç",
    ["yourfreq"] = "Sizin Frek.", 
    ["radiooff"] = "RADYO KAPALI", 
    ["rightclick"] = "SAĞ-TIK",
    ["turnon"] = "Radyoyu aç",
    ["beforetutorial"] = "EĞİTİM ÖNCESİ",
    ["nexttutorial"] = "SONRAKİ EĞİTİM",
    ["tutorialtitle"] = "RADYO KULLANMA EĞİTİMİ",
    ["tuto1"] = "Bu, radyonun ana menüsüdür, burada frekansı değiştirebilirsiniz.",
    ["tuto2"] = "Radyonun frekansını seçmek için klavyenizin rakamlarını kullanabilirsiniz.",
    ["tuto3"] = "Düğmeler arasında hareket etmek için klavyenizin oklarını kullanabilirsiniz.",
    ["tuto4"] = "Radyonun frekansını değiştirmek için fare tekerleğini yukarı / aşağı kullanabilirsiniz.",
    ["tuto5"] = "Uygulama seçimini onaylamak için enter tuşunu kullanabilirsiniz.",
    ["tuto6"] = "Bu menü, güvenlik içinde konuşmak için bir şifre ile güvenli bir frekans oluşturmanıza izin verir.",
    ["tuto7"] = "Güvenli frekansın oluşturulmasını onaylamak için enter tuşunu kullanabilirsiniz.",
    ["tuto8"] = "You can use the key enter in the frequency for join it",
    ["tuto9"] = "Bu menü, katılmak istediğiniz güvenli frekansı seçmenize izin verir.",
    ["tuto10"] = "Bu menü, güvenli frekansa katılmak için şifre girmenize izin verir.",
    ["tuto11"] = "Frekans şifresini yazmak için klavyenizin rakamlarını kullanabilirsiniz.",
    ["help"] = "Bir radyonuz var, nasıl kullanacağınızı bilmiyorsanız /rdo komutunu yapabilirsiniz.",
    ["alreadysecure"] = "Bu frekans zaten güvenli",
    ["cantcreatesecure1"] = "Bu Meslek ile güvenli bir frekans oluşturamazsınız",
    ["cantjoinfreq"] = "Bu Meslekle güvenli bir frekansa katılamazsınız",
    ["offStopSound"] = "Radyonun sesini açtınız",
    ["unmutenotify"] = "Radyonun mikrofonunun sesini açtınız",
    ["mutesoundnotify"] = "Radyonun sesini kapattın",
    ["mutenotify"] = "Radyonun mikrofonunun sesini kapattın",
    ["joinedfrequency"] = "Frekansa katıldınız",
    ["passwordfailed"] = "Bu, güvenli frekansın doğru şifresi değil",
    ["passwordproblem"] = "Şifrenin 4 rakamdan oluşması gerekir",
    ["frequencyno0"] = "Frekans sıfıra eşit olamaz",
    ["cancreatesecurefreq"] = "Frekansta bir oyuncu veya birkaç oyuncu var, onu güvence altına alamazsınız",
    ["toomuchsecure"] = "Çok fazla güvenli frekans var, başka bir tane oluşturmadan önce güvenli bir frekansın silinmesini bekleyin",
    ["joinedyour"] = "güvenli frekansınıza katıldı!",
    ["cantjoinyoursecure"] = "Güvenli frekansınıza katılamazsınız!",
}
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/sh_advanced_config.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio.Tutorial = Realistic_Radio.Tutorial or {}

Realistic_Radio.NumberKey = {
    [KEY_0] = 0,[KEY_1] = 1,[KEY_2] = 2,[KEY_3] = 3,[KEY_4] = 4,[KEY_5] = 5,[KEY_6] = 6,[KEY_7] = 7,[KEY_8] = 8,[KEY_9] = 9,
    [KEY_PAD_0] = 0,[KEY_PAD_1] = 1,[KEY_PAD_2] = 2,[KEY_PAD_3] = 3,[KEY_PAD_4] = 4,[KEY_PAD_5] = 5,[KEY_PAD_6] = 6,[KEY_PAD_7] = 7,[KEY_PAD_8] = 8,[KEY_PAD_9] = 9,
}

Realistic_Radio.Tutorial[1] = {
    ["Image"] = Material("rdo_materials/rdo_image3.png", "smooth"),
    ["KeyTutorial"] = {
        [1] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto1"),
            ["KeyImage"] = Material("rdo_materials/rdo_info.png", "smooth")
        },
        [2] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto2"),
            ["KeyImage"] = Material("rdo_materials/rdo_numero.png", "smooth")
        },
        [3] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto3"),
            ["KeyImage"] = Material("rdo_materials/rdo_arrowright.png", "smooth")
        },
        [4] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto4"),
            ["KeyImage"] = Material("rdo_materials/rdo_molette1.png", "smooth")
        },
        [5] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto5"),
            ["KeyImage"] = Material("rdo_materials/rdo_enterp.png", "smooth")
        },
    },
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 9b1dba5d2af878c0a425d5787b438bc6cf0035bd943494d598a613b0578f2ad6 */
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2160fe924f4748913cf5317785d7cd5562f6c181b614e41857fcbf9c8c03fdde

Realistic_Radio.Tutorial[2] = {
    ["Image"] = Material("rdo_materials/rdo_image4.png", "smooth"),
    ["KeyTutorial"] = {
        [1] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto6"),
            ["KeyImage"] = Material("rdo_materials/rdo_info.png", "smooth")
        },
        [2] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto2"),
            ["KeyImage"] = Material("rdo_materials/rdo_numero.png", "smooth")
        },
        [3] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto4"),
            ["KeyImage"] = Material("rdo_materials/rdo_molette1.png", "smooth")
        },
        [4] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto3"),
            ["KeyImage"] = Material("rdo_materials/rdo_arrowright.png", "smooth")
        },
        [5] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto7"),
            ["KeyImage"] = Material("rdo_materials/rdo_enterp.png", "smooth")
        },
    },
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9b1dba5d2af878c0a425d5787b438bc6cf0035bd943494d598a613b0578f2ad6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58 */

Realistic_Radio.Tutorial[3] = {
    ["Image"] = Material("rdo_materials/rdo_image2.png", "smooth"),
    ["KeyTutorial"] = {
        [1] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto9"),
            ["KeyImage"] = Material("rdo_materials/rdo_info.png", "smooth")
        },
        [2] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto3"),
            ["KeyImage"] = Material("rdo_materials/rdo_arrowright.png", "smooth")
        },
        [3] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto8"),
            ["KeyImage"] = Material("rdo_materials/rdo_enterp.png", "smooth")
        },
    },
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

Realistic_Radio.Tutorial[4] = {
    ["Image"] = Material("rdo_materials/rdo_image5.png", "smooth"),
    ["KeyTutorial"] = {
        [1] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto10"),
            ["KeyImage"] = Material("rdo_materials/rdo_info.png", "smooth")
        },
        [2] = {
            ["Text"] = Realistic_Radio.GetSentence("tuto11"),
            ["KeyImage"] = Material("rdo_materials/rdo_numero.png", "smooth")
        },
    },
}
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/sh_config_rdo.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio = Realistic_Radio or {}
Realistic_Radio.BaseFrequencies = Realistic_Radio.BaseFrequencies or {}

Realistic_Radio.Lang = "fr" -- Langage of the Addon ( en, fr, pl, tr, ru, cn, de )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

Realistic_Radio.RadioTheme = "lighttheme" -- Theme of the Radio ( darktheme / lighttheme )

Realistic_Radio.MaxFrequencies = 999 -- Max frequencies

Realistic_Radio.UseCustomNotify = false -- Do you want to use custom Notify 

Realistic_Radio.MaxSecureFrequency = 50 -- Max Secure frequency for all player
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 9b1dba5d2af878c0a425d5787b438bc6cf0035bd943494d598a613b0578f2ad6 */

Realistic_Radio.SeePlayerName = true -- Can see player name when a person talk 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

Realistic_Radio.KeyMute = KEY_P -- This is the key for mute your microphone

Realistic_Radio.KeyNoSound = KEY_G -- This is the key for mute the sound

Realistic_Radio.CommandChat = "/r" -- The command for talk on the chat in the frequency

Realistic_Radio.CommandTutorial = "/rdo" -- The command for open the tutorial menu of the radio 

Realistic_Radio.KeysCommand = "/rdokeys" -- Command for open the keys settings 

Realistic_Radio.ColorTextFreq = Color(231, 76, 60) -- Color of the Start of the text 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58 */

Realistic_Radio.ColorTextMessage = Color(211, 84, 0) -- Color of the message 

Realistic_Radio.PosXY = {0, 0} -- Position X, Y of the menu 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a59a3970488bac3bd43388fec9e24ff10127285ef5869fe412c4af20a8cbe6e9

Realistic_Radio.HUDPosition = true -- true == left or false ==right rotation 

Realistic_Radio.SaveFrequencyOnDeath = true -- Does frequency is saved when you death

Realistic_Radio.DisableSound = false -- Disable sound when you talk

Realistic_Radio.ChanelName = {
    [911] = "Police", 
    [18] = "Pompiers",
}

Realistic_Radio.SecureFrequencyChange = false -- Enable people in base frequencies can switch to standar frequencies

Realistic_Radio.BaseFrequencies[1] = { -- You can create a base frequency for a job 
    ["Frequency"] = 911, 
    ["Dispatch"] = 1, 
    ["Team"] = {
        ["Policier"] = true,
        ["*VIP* Chef de Police"] = true, 
    }
}

Realistic_Radio.BaseFrequencies[2] = { -- You can create a base frequency for a job 
    ["Frequency"] = 912, 
    ["Dispatch"] = 1, 
    ["Team"] = {
        ["Policier"] = true,
        ["*VIP* Chef de Police"] = true, 
    }
}

-- Sapeurs-pompiers (addon sunseteasy_pompier) : frequence 18, comme le numero des pompiers.
-- Les metiers listes recoivent la radio a l'apparition et sont places d'office sur le 18.
Realistic_Radio.BaseFrequencies[3] = {
    ["Frequency"] = 18,
    ["Dispatch"] = 0,
    ["Team"] = {
        ["Sapeur-pompier"] = true,
        ["*VIP* Chef des pompiers"] = true,
    }
}

-- Realistic_Radio.BaseFrequencies[2] = { -- You can create a base frequency for a job 
--     ["Frequency"] = 10, 
--     ["Dispatch"] = 0, 
--     ["Team"] = {
--         ["Civil Protection"] = true,
--         ["Civil Protection Chief"] = true,
--     }
-- }

Realistic_Radio.SetFrenquencyByJob = {
    -- ["Civil Protection"] = 10
}
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/sh_materials_rdo.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio.Colors = Realistic_Radio.Colors or {}

Realistic_Radio.Colors["white"] = Color(255,255,255)

Realistic_Radio.Colors["white240"] = Color(255,255,255,210)

Realistic_Radio.Colors["whiteg"] = Color(240,240,240)

Realistic_Radio.Colors["white200"] = Color(200,200,200)

Realistic_Radio.Colors["black"] = Color(80,80,80)

Realistic_Radio.Colors["black0"] = Color(0,0,0)

Realistic_Radio.Colors["lightblue"] = Color(53,156,224)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428987 */

Realistic_Radio.Colors["white24280"] = Color(242,242,242,80)

Realistic_Radio.Colors["white242"] = Color(242,242,242)

Realistic_Radio.Colors["white242200"] = Color(242,242,242,200)

Realistic_Radio.Colors["black41100"] = Color(41,42,53,100)

Realistic_Radio.Colors["black41200"] = Color(41,42,53,200)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58

Realistic_Radio.Colors["black41"] = Color(41,42,53)

Realistic_Radio.Colors["blue41200"] = Color(41, 128, 185, 200)

Realistic_Radio.Colors["frequencies"] = Material("rdo_materials/rdo_frequency_back.png")

Realistic_Radio.Colors["chanelbackground"] = Material("rdo_materials/rdo_background_add.png")

Realistic_Radio.Colors["arrow"] = Material("rdo_materials/rdo_arrow.png")

Realistic_Radio.Colors["microphone"] = Material("rdo_materials/rdo_microphone.png")

Realistic_Radio.Colors["tutoriallign"] = Material("rdo_materials/rdo_lign.png")

Realistic_Radio.Colors["generaltext"] = Material("rdo_materials/rdo_general.png")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58

Realistic_Radio.Colors["listplayer"] = Material("rdo_materials/rdo_listplayer.png")

Realistic_Radio.Colors["nosound"] = Material("rdo_materials/rdo_nosound.png")

Realistic_Radio.Colors["sound"] = Material("rdo_materials/rdo_sound.png")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

Realistic_Radio.Colors["nomicrophone"] = Material("rdo_materials/rdo_nomicrophone.png")

Realistic_Radio.Colors["tutobackground"] = Material("rdo_materials/rdo_tuto_background.png")

Realistic_Radio.Colors["lighttheme"] = {
    ["background"] = Material("rdo_materials/rdo_light_background.png"),
    ["plusover"] = Material("rdo_materials/rdo_light_plusover.png"),
    ["plus"] = Material("rdo_materials/rdo_light_plus.png"),
    ["searchover"] = Material("rdo_materials/rdo_light_search_over.png"),
    ["search"] = Material("rdo_materials/rdo_light_search.png"),
    ["quit"] = Material("rdo_materials/rdo_light_quit.png"),
    ["quitover"] = Material("rdo_materials/rdo_light_quitover.png"),
    ["backhud"] = Material("rdo_materials/radiokb_fond_purple.png", "smooth"),
    ["backhudleft"] = Material("rdo_materials/radiokb_fond_purple_reversed.png", "smooth"),
    ["playertalk"] = Material("rdo_materials/rdo_light_playertalknofix.png", "smooth"),
    ["playertalkleft"] = Material("rdo_materials/rdoradio_violet_backhudmirrored.png", "smooth"),
    ["tutobackground"] = Material("rdo_materials/rdo_tuto_backgroundlight.png"), 
    ["keysettingback"] = Material("rdo_materials/windows_box.png", "smooth"), 
}

Realistic_Radio.Colors["darktheme"] = {
    ["background"] = Material("rdo_materials/rdo_dark_background.png"),
    ["plusover"] = Material("rdo_materials/rdo_dark_plusover.png"),
    ["plus"] = Material("rdo_materials/rdo_dark_plus.png"),
    ["searchover"] = Material("rdo_materials/rdo_dark_search_over.png"),
    ["search"] = Material("rdo_materials/rdo_dark_search.png"),
    ["quit"] = Material("rdo_materials/rdo_dark_quit.png"),
    ["quitover"] = Material("rdo_materials/rdo_dark_quitover.png"),
    ["backhud"] = Material("rdo_materials/radiokb_fond_dark.png", "smooth"),
    ["backhudleft"] = Material("rdo_materials/radiokb_fond_dark_reversed.png", "smooth"),
    ["playertalk"] = Material("rdo_materials/rdo_dark_playertalkfix.png", "smooth"),
    ["playertalkleft"] = Material("rdo_materials/rdoradio_dark_backhudmirrored.png", "smooth"),
    ["tutobackground"] = Material("rdo_materials/rdo_tuto_background.png"), 
    ["keysettingback"] = Material("rdo_materials/windows_box_dark.png", "smooth"), 
}
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/shared/sh_functions.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

--[[ Make sure sentence exist and also langage exist]]
function Realistic_Radio.GetSentence(string)
    local result = "Lang Problem"
    local sentence = istable(Realistic_Radio.Language[Realistic_Radio.Lang]) and Realistic_Radio.Language[Realistic_Radio.Lang][string] or "Lang Problem"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2160fe924f4748913cf5317785d7cd5562f6c181b614e41857fcbf9c8c03fdde
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3638529714206fd31e200ece9c1de1801c0b5820211321d71fe94ae938b9f28a
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if istable(Realistic_Radio.Language[Realistic_Radio.Lang]) and isstring(sentence) then
        result = sentence
    elseif istable(Realistic_Radio.Language["en"]) and isstring(Realistic_Radio.Language["en"][sentence]) then
        result = Realistic_Radio.Language["en"][sentence]
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 2160fe924f4748913cf5317785d7cd5562f6c181b614e41857fcbf9c8c03fdde */
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

    return result
end
]=])
A("addons/opti_gms_vote_maire/lua/","panels/cl_playericon.lua",[=[
--
-- Credits: TEAM GARRY
-- https://github.com/garrynewman/garrysmod/blob/master/garrysmod/lua/vgui/spawnicon.lua
-- Copy of panel with slight changes including inheritance
--

local PANEL = {}

AccessorFunc( PANEL, "m_strModelName", 		"ModelName" )
AccessorFunc( PANEL, "m_iSkin", 			"SkinID" )
AccessorFunc( PANEL, "m_strBodyGroups", 	"BodyGroup" )
AccessorFunc( PANEL, "m_strIconName", 		"IconName" )


--[[---------------------------------------------------------
   Name: Paint
-----------------------------------------------------------]]
function PANEL:Init()

	self:SetText( "" )
	
	self.Icon = vgui.Create( "ModelImage", self )
	self.Icon:SetMouseInputEnabled( false )
	self.Icon:SetKeyboardInputEnabled( false )
	
	self:SetSize( 64, 64 )	
	
	self.m_strBodyGroups = "000000000";

end

function PANEL:DoRightClick()

	local pCanvas = self:GetSelectionCanvas()
	if ( IsValid( pCanvas ) && pCanvas:NumSelectedChildren() > 0 ) then
		return hook.Run( "SpawnlistOpenGenericMenu", pCanvas )
	end

	self:OpenMenu()
end

function PANEL:Paint( w, h )

	if ( !self.Hovered ) then return end
	
	//derma.SkinHook( "Paint", "Shadow", self, w, h )

end

function PANEL:PerformLayout()
	
	self.Icon:StretchToParent( 0, 0, 0, 0 )

end

function PANEL:SetSpawnIcon( name )
	self.m_strIconName = name
	self.Icon:SetSpawnIcon( name )
end

function PANEL:SetBodyGroup( k, v )

	if ( k < 0 ) then return end
	if ( k > 9 ) then return end
	if ( v < 0 ) then return end
	if ( v > 9 ) then return end
	
	self.m_strBodyGroups = self.m_strBodyGroups:SetChar( k+1, v )

end

function PANEL:SetModel( mdl, iSkin, BodyGorups )

	if (!mdl) then debug.Trace() return end

	self:SetModelName( mdl )
	self:SetSkinID( iSkin )
	
	if ( tostring(BodyGorups):len() != 9 ) then
		BodyGorups = "000000000"
	end
	
	self.m_strBodyGroups = BodyGorups;

	self.Icon:SetModel( mdl, iSkin, BodyGorups )
	
	if ( iSkin && iSkin > 0 ) then
		self:SetToolTip( Format( "%s (Skin %i)", mdl, iSkin+1 ) )
	else
		self:SetToolTip( Format( "%s", mdl ) )
	end

end

function PANEL:RebuildSpawnIcon()

	self.Icon:RebuildSpawnIcon()

end

function PANEL:RebuildSpawnIconEx( t )

	self.Icon:RebuildSpawnIconEx( t )

end

-- Icon has been editied, they changed the skin
-- what should we do?
function PANEL:SkinChanged( i )

	-- Change the skin, and change the model
	-- this way we can edit the spawnmenu....
	self:SetSkinID( i )
	self:SetModel( self:GetModelName(), self:GetSkinID(), self:GetBodyGroup() )
	
end

function PANEL:BodyGroupChanged( k, v )

	self:SetBodyGroup( k, v )
	self:SetModel( self:GetModelName(), self:GetSkinID(), self:GetBodyGroup() )
	
end

vgui.Register( "VotingPlayerIcon", PANEL, "DLabel" )]=])
A("addons/opti_gms_vote_maire/lua/","panels/cl_votingpanel.lua",[=[
/*---------------------------------------------------------
  START PlayerVotingPanel
---------------------------------------------------------*/
local PlayerVotingPanel = {}

function PlayerVotingPanel:Init()
	self:SetDrawBackground(false)
	self:SetDrawBorder(false)
	//self:SetStretchToFit(false)
	self:SetSize(350, 70)
	self.CurrentWidth = 350
	self.ColorBarWidth = 38
	self.CurrentAlpha = 0
	self.BackColor = VOTING.Theme.ControlColor
	self.TextColor = Color(255, 255, 255, 250 )
	self.HoverColor = Color(23, 55, 94, 250 )
	self.HoverTextColor = Color(142, 180, 227, 250)
	self.Hovering = false
	
	self.HeaderLbl = vgui.Create("DLabel", self)
	self.HeaderLbl:SetFont("Bebas24Font")
	self.HeaderLbl:SetColor(self.TextColor)
	
	self.VoteLbl = vgui.Create("DLabel", self)
	self.VoteLbl:SetFont("Bebas70Font")
	self.VoteLbl:SetColor(self.TextColor)
	
	self.PlayerIcon = vgui.Create("VotingPlayerIcon", self)
	
	self.VoteCircle = vgui.Create("DImage", self)
	self.VoteCircle:SetImage("mayorvoting/smallvotecircle.png")
	self.VoteCircle:SetSize(68, 65)
	self.VoteCircle:SetVisible(false)
	
	//self.BorderColor = Color(190,40,0,255)
end

function PlayerVotingPanel:SetNoActionEnbaled(results)
	self.NoAction = true
	self.HoverColor = Color(0, 0, 0, 155 )
	self.AlphaFade = 255
	self.StartAlphaFade = true
	self.HeaderLbl:SetColor(Color(153, 153, 153, 90 ))
	self.VoteLbl:SetColor(Color(153, 153, 153, 90 ))
	if results then
		self.PlayerIcon:SetVisible(false)
		self.VoteCircle:SetVisible(false)
	end
end

function PlayerVotingPanel:SetPlayer(ply)
	if not IsValid(ply) then self:SetNoActionEnbaled() end
	
	if (#ply:Nick() > 20) then
	self.HeaderLbl:SetText(string.sub(ply:Nick(), 1, 25) .. "...")
	else
	self.HeaderLbl:SetText(ply:Nick())
	end
	self.HeaderLbl:SizeToContents()
	self.CurrentPlayer = ply
	self.CurrentVotes = 0
	self.VoteLbl:SetText(tostring(self.CurrentVotes))
	self.VoteLbl:SizeToContents()
	
	self.PlayerIcon:InvalidateLayout( true )
	self.PlayerIcon:SetModel(ply:GetModel())
	self.PlayerIcon:SetSize(64, 64)
	self.PlayerIcon:SetToolTip(ply:Nick())
end

function PlayerVotingPanel:GetPlayer(ply)
	if IsValid(self.CurrentPlayer) then return self.CurrentPlayer
	else self:SetNoActionEnbaled() return nil end
end

function PlayerVotingPanel:SetColor(color)
	if not type(color) == "color" then return end
	//self.NoAction = true
	self.BackColor = color
	self.HoverTextColor = color
end

function PlayerVotingPanel:GetColor()
	return self.BackColor
end

function PlayerVotingPanel:IncreaseVote(num)
	self.CurrentVotes = (self.CurrentVotes + num)
	self.VoteLbl:SetText(tostring(self.CurrentVotes))
	self.VoteLbl:SizeToContents()
	self.CurrentAlpha = 255
end

function PlayerVotingPanel:SetText(text)
	self.HeaderLbl:SetText(text)
	self.HeaderLbl:SizeToContents()
end

function PlayerVotingPanel:SetSubText(text)
	self.SubLbl:SetText(text)
	self.SubLbl:SizeToContents()
	self.SubLbl:SetVisible(true)
end

function PlayerVotingPanel:PerformLayout()
	
	local offset = (self.CurrentWidth - self.HeaderLbl:GetWide()) / 2
	self.HeaderLbl:SetPos(offset, 3)
	
	self.VoteLbl:SetPos(300, 3)
	
	self.PlayerIcon:SetPos(3,3)

	self:SetWide( self.CurrentWidth )
end

function PlayerVotingPanel:Paint()

	if self.StartAlphaFade then
		self.AlphaFade = math.Approach( self.AlphaFade, 50, FrameTime() * 400 )
		local c = self.BackColor
		local r,g,b = c.r,c.g,c.b
		surface.SetDrawColor(r,g,b,self.AlphaFade)
	else
	surface.SetDrawColor(self.BackColor)
	end
	surface.DrawRect( 0, 0, self:GetWide(), self:GetTall())
	
	//Vote count box
	self.CurrentAlpha = math.Approach( self.CurrentAlpha, 0, FrameTime() * 200 )

	surface.SetDrawColor(self:ColorWithCurrentAlpha(VOTING.Theme.ControlColor))
	surface.DrawRect( 295, 0, self.VoteLbl:GetWide() + 10, self.VoteLbl:GetTall())
end

function PlayerVotingPanel:OnCursorEntered()
	self.Hovering = true
	self.ColorBarWidth = 38
	if not self.NoAction and not self.CurrentSelection and not LocalPlayer().HasVoted then
		self.VoteCircle:SetVisible(true)
	end
end

function PlayerVotingPanel:OnCursorExited()
	self.Hovering = false
	if not self.NoAction and not self.CurrentSelection and not LocalPlayer().HasVoted then
		self.VoteCircle:SetVisible(false)
	end
end

function PlayerVotingPanel:ToggleSelect(select)
	if select then
		self.CurrentSelection = true
	else
		self.CurrentSelection = false
	end
end

function PlayerVotingPanel:ColorWithCurrentAlpha(c)
	local r,g,b = c.r,c.g,c.b
	return Color(r,g,b,self.CurrentAlpha)
end

derma.DefineControl("PlayerVotingPanel", "Player voting panel for mayor elections", PlayerVotingPanel, "DImageButton")

/*---------------------------------------------------------
  End PlayerVotingPanel
---------------------------------------------------------*/]=])
A("addons/opti_gms_zone/lua/","customzones/client/cl_drawzones.lua",[=[
// Multiple Customizable Zone Areas
// The Commander

--[[
	This bit of code is what draws the zone boundary boxes
]]--

local beam_text = Material("cable/blue_elec")

local cvMontrer -- SUNSET PERF 22/12/2026 : convar gardee, au lieu de GetInfoNum 2 fois par image

hook.Add("PostDrawOpaqueRenderables", "drawZones", function( a, b )
	cvMontrer = cvMontrer or GetConVar( "cz_showzones" )
	if not cvMontrer or cvMontrer:GetInt() ~= 1 then return end
	if not LocalPlayer():IsSuperAdmin() then return end
	for k, v in pairs( Zones ) do
		local test
		local test2
		if v.StartVector.y > v.EndVector.y then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z

		cam.Start3D()
			render.SetMaterial( beam_text )
			render.DrawBeam( Vector(x, y, z), Vector(x2, y, z), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y, z), Vector(x2, y2, z), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y2, z), Vector(x, y2, z), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y2, z), Vector(x, y, z), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y, z2), Vector(x2, y, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y, z2), Vector(x2, y2, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y2, z2), Vector(x, y2, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y2, z2), Vector(x, y, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y2, z), Vector(x, y2, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y2, z), Vector(x2, y2, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x, y, z), Vector(x, y, z2), 12, 0, 12.5, Color(255,0,0,255) )
			render.DrawBeam( Vector(x2, y, z), Vector(x2, y, z2), 12, 0, 12.5, Color(255,0,0,255) )
		cam.End3D()
		
		--Top
		if v.StartVector.z > v.EndVector.z then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		
		local ang = Angle(0,180,0)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x2,y,z2), ang, 1)
			draw.RoundedBox( 0, 0, 0, x2-x, y2-y, col )
			draw.SimpleText( k, "ZoneWallText", (x2-x) / 2, (y2-y) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Bottom		
		local ang = Angle(180,180,0)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(test, ang, 1)
			draw.RoundedBox( 0, 0, 0, x2-x, y2-y, col )
			draw.SimpleText( k, "ZoneWallText", (x2-x) / 2, (y2-y) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Side 1
		if v.StartVector.x > v.EndVector.x then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		local ang = Angle(0,90,90)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x2,y,z2), ang, 1)
			draw.RoundedBox( 0, 0, 0, y2-y, z2-z, col )
			draw.SimpleText( k, "ZoneWallText", (y2-y) / 2, (z2-z) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Side 2
		if v.StartVector.x > v.EndVector.x then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		local ang = Angle(0,-90,90)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x,y2,z2), ang, 1)
			draw.RoundedBox( 0, 0, 0, y2-y, z2-z, col )
			draw.SimpleText( k, "ZoneWallText", (y2-y) / 2, (z2-z) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Side 3
		if v.StartVector.y > v.EndVector.y then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		local ang = Angle(0,180,90)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x2,y2,z), ang, 1)
			draw.RoundedBox( 0, 0, 0, x2-x, z-z2, col )
			draw.SimpleText( k, "ZoneWallText", (x2-x) / 2, (z-z2) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
		
		--Side 4
		if v.StartVector.y > v.EndVector.y then
			test2 = v.StartVector
			test = v.EndVector
		else
			test = v.StartVector
			test2 = v.EndVector
		end
		local x, y, z = test.x, test.y, test.z
		local x2, y2, z2 = test2.x, test2.y, test2.z
		local ang = Angle(0,0,90)
		local col = ColorAlpha(color_black, 180)
		cam.Start3D2D(Vector(x,y,z), ang, 1)
			draw.RoundedBox( 0, 0, 0, x2-x, z-z2, col )
			draw.SimpleText( k, "ZoneWallText", (x2-x) / 2, (z-z2) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()
	end
end )]=])
A("addons/opti_gms_zone/lua/","customzones/client/cl_vgui.lua",[=[
// Multiple Customizable Zone Areas
// The Commander
--------------------------------------------------------
function CZ_ShowMenu( ply, com, args )
	if IsValid(czmenu) then czmenu:Remove() end
	czmenu = vgui.Create( "cz_zonemenu" )
	czmenu:MakePopup()
end

concommand.Add("CZ_Options", function(ply)
	if ply:IsModerator()then
		if IsValid(czmenu) then czmenu:Remove() end
		czmenu = vgui.Create( "cz_zonemenu" )
		czmenu:MakePopup()
	else
		if IsValid(OptionsMenu) then OptionsMenu:Remove() end
		OptionsMenu = vgui.Create("cz_optionsmenu")
		OptionsMenu:MakePopup()
	end
end)
--[[
	Zone Edit Menu
]]--

local PANEL = {}

function PANEL:Init()
	self:SetSize( 800, 600 )
    self:Center()
	self:DrawFrame()
	self:SetTitle("Custom Zones - Zone Edit Tool")
	self:SetDraggable( true )
end

function PANEL:DrawFrame()
	self.selected = 0
	local t_panel = vgui.Create( "DPanel", self )
	t_panel:SetHeight( 38 )
	t_panel:Dock( TOP )
	t_panel:DockMargin( 4, 4, 4, 4 )
	t_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, t_panel:GetWide(), t_panel:GetTall() )
	end
	local btn_create = vgui.Create( "menu_button", t_panel )
	btn_create:SetText( "CREATE ZONE" )
	btn_create:DockMargin( 4, 4, 0, 4 )
	btn_create:Dock( LEFT )
	btn_create.OnMousePressed = function()
		if IsValid(czcreatemenu) then czcreatemenu:Remove() end
		czcreatemenu = vgui.Create( "cz_createzone" )
		czcreatemenu:MakePopup()
	end
	
	local btn_options = vgui.Create( "menu_button", t_panel )
	btn_options:SetText( "Options" )
	btn_options:DockMargin( 0, 4, 4, 4 )
	btn_options:Dock( RIGHT )
	btn_options.OnMousePressed = function()
		CZ_ShowOptions()
	end
	
	local r_panel = vgui.Create( "DPanel", self )
	r_panel:Dock( FILL )
	r_panel:DockMargin( 0, 0, 4, 4 )
	r_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, r_panel:GetWide(), r_panel:GetTall() )
		for k, v in pairs(Zones) do
		draw.DrawText(self.toptext or "", "Menu1", r_panel:GetWide() / 2, 5, Color( v.TopTextColour.r, v.TopTextColour.g, v.TopTextColour.b, 255 ), TEXT_ALIGN_CENTER)
		draw.DrawText(self.printname or "", "Menu2", r_panel:GetWide() / 2, 15, Color( v.MiddleTextColour.r, v.MiddleTextColour.g, v.MiddleTextColour.b, 255 ), TEXT_ALIGN_CENTER)
		draw.DrawText(self.bottomtext or "", "Menu1", r_panel:GetWide() / 2, 35, Color( v.BottomTextColour.r, v.BottomTextColour.g, v.BottomTextColour.b, 255 ), TEXT_ALIGN_CENTER)
		end
		
		if self.selected ~= 0 then
			draw.DrawText("Top Text", "Menu3", 5, 50, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Colour", "Menu3", 100, 50, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone Name", "Menu3", 5, 90, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Colour", "Menu3", 100, 90, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Bottom Text", "Menu3", 5, 130, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Colour", "Menu3", 100, 130, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Text Glow", "Menu3", 5, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 5, 187, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Colour", "Menu3", 100, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone Music", "Menu3", 5, 210, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("e.g. music/hl2_song29.mp3", "Menu4", 80, 210, Color(230,230,230,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone Music Duration", "Menu3", 5, 250, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("e.g. 120", "Menu4", 140, 250, Color(230,230,230,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone Start Position", "Menu3", 250, 50, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("X:", "Menu3", 250, 67, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Y:", "Menu3", 330, 67, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Z:", "Menu3", 410, 67, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Zone End Position", "Menu3", 250, 90, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("X:", "Menu3", 250, 107, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Y:", "Menu3", 330, 107, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Z:", "Menu3", 410, 107, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Gravity Zone", "Menu3", 250, 130, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 147, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Admin Only", "Menu3", 250, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 187, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("VIP Only", "Menu3", 350, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 350, 187, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("God Mode", "Menu3", 450, 170, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 450, 187, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Death Zone", "Menu3", 250, 210, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 227, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Death Zone Silent", "Menu3", 350, 210, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 350, 227, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			
			draw.DrawText("Restore Max Health", "Menu3", 250, 250, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 267, Color(210,210,210,255), TEXT_ALIGN_LEFT)

			draw.DrawText("Cant Spawn Props", "Menu3", 250, 290, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 250, 307, Color(210,210,210,255), TEXT_ALIGN_LEFT)

			draw.DrawText("Disable Weapons", "Menu3", 350, 290, Color(210,210,210,255), TEXT_ALIGN_LEFT)
			draw.DrawText("Enabled:", "Menu3", 350, 307, Color(210,210,210,255), TEXT_ALIGN_LEFT)
		end
	end
	local l_panel = vgui.Create( "DScrollPanel", self )
	l_panel:SetWidth( 200 )
	l_panel:Dock( LEFT )
	l_panel:DockMargin( 4, 0, 4, 4 )
	l_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, l_panel:GetWide(), l_panel:GetTall() )
	end
	
	for k, v in pairs(Zones) do
		local zone_button = vgui.Create( "DPanel", l_panel )
		zone_button:SetHeight( 30 )
		zone_button.Paint = function()
			if not ( self.selected == k ) then
				surface.SetDrawColor( 80, 80, 80, 210 )
			else
				surface.SetDrawColor( 80, 110, 80, 210 )
			end
			surface.DrawRect( 0, 0, zone_button:GetWide(), zone_button:GetTall() )
			draw.DrawText(k, "Menu1", zone_button:GetWide() / 2, 7, Color(210,210,210,255), TEXT_ALIGN_CENTER)
		end
		zone_button.OnMousePressed = function()
			self.selected = k
			self.toptext = v.TopText
			self.printname = v.PrintName
			self.bottomtext = v.BottomText
			
			if IsValid(self.arbutton) then self.arbutton:Remove() end
			self.arbutton = vgui.Create( "menu_button", r_panel )
			self.arbutton:SetText( "Remove" )
			self.arbutton:SetPos( r_panel:GetWide() - self.arbutton:GetWide() - 10, r_panel:GetTall() - 40 )
			self.arbutton.OnMousePressed = function()
				print( "Removing Zone: " .. self.selected )
				RemoveZone( self.selected )
				self:Remove()
			end
			
			if IsValid(self.savebutton) then self.savebutton:Remove() end
			self.savebutton = vgui.Create( "menu_button", r_panel )
			self.savebutton:SetPos( 5, r_panel:GetTall() - 40 )
			self.savebutton:SetText( "SAVE" )
			self.savebutton.OnMousePressed = function()
				local StartPos = Vector( tonumber( self.startposxtextbox:GetValue() ), tonumber( self.startposytextbox:GetValue() ), tonumber( self.startposztextbox:GetValue() ) )
				local EndPos = Vector( tonumber( self.endposxtextbox:GetValue() ), tonumber( self.endposytextbox:GetValue() ), tonumber( self.endposztextbox:GetValue() ) )
				local TopText = self.toptexttextbox:GetValue()
				local ZoneName = self.zonenametextbox:GetValue()
				local BottomText = self.bottomtexttextbox:GetValue()
				local ZoneMusic = self.zonemusictextbox:GetValue()
				local ZoneMusicDuration = tonumber(self.zonemusicdurationtextbox:GetValue())
				local adminonly = self.adminonlycheckbox:GetChecked()
				local viponly = self.viponlycheckbox:GetChecked()
				local godmode = self.godmodecheckbox:GetChecked()
				local gravity = self.gravitycheckbox:GetChecked()
				local CantSpawnProps = self.cantspawnpropcheckbox:GetChecked()
				local NoWeapons = self.noweaponscheckbox:GetChecked()
				local GravityAmount = tonumber( self.gravityamounttextbox:GetValue() )
				local deathzone = self.deathzonecheckbox:GetChecked()
				local deathzonesilent = self.deathzonesilentcheckbox:GetChecked()
				local maxhealth = self.maxhealthcheckbox:GetChecked()
				local TopTextColour = Color( tonumber( self.toptextcolourtextboxr:GetValue() ), tonumber( self.toptextcolourtextboxg:GetValue() ), tonumber( self.toptextcolourtextboxb:GetValue() ) ) or color2
				local MiddleTextColour = Color( tonumber( self.middletextcolourtextboxr:GetValue() ), tonumber( self.middletextcolourtextboxg:GetValue() ), tonumber( self.middletextcolourtextboxb:GetValue() ) )
				local BottomTextColour = Color( tonumber( self.bottomtextcolourtextboxr:GetValue() ), tonumber( self.bottomtextcolourtextboxg:GetValue() ), tonumber( self.bottomtextcolourtextboxb:GetValue() ) )
				
				local TextGlow = self.textglowcheckbox:GetChecked()
				local TextGlowColour = Color( tonumber( self.textglowcolourtextboxr:GetValue() ), tonumber( self.textglowcolourtextboxg:GetValue() ), tonumber( self.textglowcolourtextboxb:GetValue() ) )
				
				ModifyZone( self.selected, StartPos, EndPos, TopText, ZoneName, BottomText, ZoneMusic, ZoneMusicDuration, adminonly, viponly, godmode, gravity, CantSpawnProps, GravityAmount, maxhealth, deathzone, deathzonesilent, TopTextColour, MiddleTextColour, BottomTextColour, TextGlow, TextGlowColour, NoWeapons )
				
				self:Remove()
			end
			
			if IsValid( self.toptexttextbox ) then self.toptexttextbox:Remove() end
			self.toptexttextbox = vgui.Create( "DTextEntry", r_panel )
			self.toptexttextbox:SetPos( 5, 65 )
			self.toptexttextbox:SetSize( 90, 20 )
			self.toptexttextbox:SetText( v.TopText )
				-- Top Text Colour
				if IsValid( self.toptextcolourtextboxr ) then self.toptextcolourtextboxr:Remove() end
				self.toptextcolourtextboxr = vgui.Create( "DNumberWang", r_panel )
				self.toptextcolourtextboxr:SetPos( 100, 65 )
				self.toptextcolourtextboxr:SetSize( 40, 20 )
				self.toptextcolourtextboxr:SetMin( 0 )
				self.toptextcolourtextboxr:SetMax( 255 )
				self.toptextcolourtextboxr:SetText( v.TopTextColour.r )
				
				if IsValid( self.toptextcolourtextboxg ) then self.toptextcolourtextboxg:Remove() end
				self.toptextcolourtextboxg = vgui.Create( "DNumberWang", r_panel )
				self.toptextcolourtextboxg:SetPos( 140, 65 )
				self.toptextcolourtextboxg:SetSize( 40, 20 )
				self.toptextcolourtextboxg:SetMin( 0 )
				self.toptextcolourtextboxg:SetMax( 255 )
				self.toptextcolourtextboxg:SetText( v.TopTextColour.g )
				
				if IsValid( self.toptextcolourtextboxb ) then self.toptextcolourtextboxb:Remove() end
				self.toptextcolourtextboxb = vgui.Create( "DNumberWang", r_panel )
				self.toptextcolourtextboxb:SetPos( 180, 65 )
				self.toptextcolourtextboxb:SetSize( 40, 20 )
				self.toptextcolourtextboxb:SetMin( 0 )
				self.toptextcolourtextboxb:SetMax( 255 )
				self.toptextcolourtextboxb:SetText( v.TopTextColour.b )
				--
					if IsValid(self.colourbutton1) then self.colourbutton1:Remove() end
					self.colourbutton1 = vgui.Create( "DImageButton", r_panel )
					self.colourbutton1:SetPos( 225, 67 )
					self.colourbutton1:SetImage( "icon16/color_wheel.png" )
					self.colourbutton1:SizeToContents()
					self.colourbutton1.DoClick = function()
						local Frame = vgui.Create( "DFrame" )
						Frame:SetSize( 267, 186 )
						Frame:Center()
						Frame:MakePopup()
						Frame:SetTitle("Top Text Colour")

						local Mixer = vgui.Create( "DColorMixer", Frame )
						Mixer:Dock( FILL )
						Mixer:SetPalette( true )
						Mixer:SetAlphaBar( true )
						Mixer:SetWangs( true )
						Mixer:SetColor( Color( v.TopTextColour.r, v.TopTextColour.g, v.TopTextColour.b ) )
					end
				--
				
			if IsValid( self.zonenametextbox ) then self.zonenametextbox:Remove() end
			self.zonenametextbox = vgui.Create( "DTextEntry", r_panel )
			self.zonenametextbox:SetPos( 5, 105 )
			self.zonenametextbox:SetSize( 90, 20 )
			self.zonenametextbox:SetText( v.PrintName )
				-- Middle Text Colour
				if IsValid( self.middletextcolourtextboxr ) then self.middletextcolourtextboxr:Remove() end
				self.middletextcolourtextboxr = vgui.Create( "DNumberWang", r_panel )
				self.middletextcolourtextboxr:SetPos( 100, 105 )
				self.middletextcolourtextboxr:SetSize( 40, 20 )
				self.middletextcolourtextboxr:SetMin( 0 )
				self.middletextcolourtextboxr:SetMax( 255 )
				self.middletextcolourtextboxr:SetText( v.MiddleTextColour.r )
				
				if IsValid( self.middletextcolourtextboxg ) then self.middletextcolourtextboxg:Remove() end
				self.middletextcolourtextboxg = vgui.Create( "DNumberWang", r_panel )
				self.middletextcolourtextboxg:SetPos( 140, 105 )
				self.middletextcolourtextboxg:SetSize( 40, 20 )
				self.middletextcolourtextboxg:SetMin( 0 )
				self.middletextcolourtextboxg:SetMax( 255 )
				self.middletextcolourtextboxg:SetText( v.MiddleTextColour.g )
				
				if IsValid( self.middletextcolourtextboxb ) then self.middletextcolourtextboxb:Remove() end
				self.middletextcolourtextboxb = vgui.Create( "DNumberWang", r_panel )
				self.middletextcolourtextboxb:SetPos( 180, 105 )
				self.middletextcolourtextboxb:SetSize( 40, 20 )
				self.middletextcolourtextboxb:SetMin( 0 )
				self.middletextcolourtextboxb:SetMax( 255 )
				self.middletextcolourtextboxb:SetText( v.MiddleTextColour.b )
				--
					if IsValid(self.colourbutton2) then self.colourbutton2:Remove() end
					self.colourbutton2 = vgui.Create( "DImageButton", r_panel )
					self.colourbutton2:SetPos( 225, 107 )
					self.colourbutton2:SetImage( "icon16/color_wheel.png" )
					self.colourbutton2:SizeToContents()
					self.colourbutton2.DoClick = function()
						local Frame = vgui.Create( "DFrame" )
						Frame:SetSize( 267, 186 )
						Frame:Center()
						Frame:MakePopup()
						Frame:SetTitle("Middle Text Colour")

						local Mixer = vgui.Create( "DColorMixer", Frame )
						Mixer:Dock( FILL )
						Mixer:SetPalette( true )
						Mixer:SetAlphaBar( true )
						Mixer:SetWangs( true )
						Mixer:SetColor( Color( v.MiddleTextColour.r, v.MiddleTextColour.g, v.MiddleTextColour.b ) )
					end
				--
				
			if IsValid( self.bottomtexttextbox ) then self.bottomtexttextbox:Remove() end
			self.bottomtexttextbox = vgui.Create( "DTextEntry", r_panel )
			self.bottomtexttextbox:SetPos( 5, 145 )
			self.bottomtexttextbox:SetSize( 90, 20 )
			self.bottomtexttextbox:SetText( v.BottomText )
				-- Bottom Text Colour
				if IsValid( self.bottomtextcolourtextboxr ) then self.bottomtextcolourtextboxr:Remove() end
				self.bottomtextcolourtextboxr = vgui.Create( "DNumberWang", r_panel )
				self.bottomtextcolourtextboxr:SetPos( 100, 145 )
				self.bottomtextcolourtextboxr:SetSize( 40, 20 )
				self.bottomtextcolourtextboxr:SetMin( 0 )
				self.bottomtextcolourtextboxr:SetMax( 255 )
				self.bottomtextcolourtextboxr:SetText( v.BottomTextColour.r )
				
				if IsValid( self.bottomtextcolourtextboxg ) then self.bottomtextcolourtextboxg:Remove() end
				self.bottomtextcolourtextboxg = vgui.Create( "DNumberWang", r_panel )
				self.bottomtextcolourtextboxg:SetPos( 140, 145 )
				self.bottomtextcolourtextboxg:SetSize( 40, 20 )
				self.bottomtextcolourtextboxg:SetMin( 0 )
				self.bottomtextcolourtextboxg:SetMax( 255 )
				self.bottomtextcolourtextboxg:SetText( v.BottomTextColour.g )
				
				if IsValid( self.bottomtextcolourtextboxb ) then self.bottomtextcolourtextboxb:Remove() end
				self.bottomtextcolourtextboxb = vgui.Create( "DNumberWang", r_panel )
				self.bottomtextcolourtextboxb:SetPos( 180, 145 )
				self.bottomtextcolourtextboxb:SetSize( 40, 20 )
				self.bottomtextcolourtextboxb:SetMin( 0 )
				self.bottomtextcolourtextboxb:SetMax( 255 )
				self.bottomtextcolourtextboxb:SetText( v.BottomTextColour.b )
				--
					if IsValid(self.colourbutton3) then self.colourbutton3:Remove() end
					self.colourbutton3 = vgui.Create( "DImageButton", r_panel )
					self.colourbutton3:SetPos( 225, 147 )
					self.colourbutton3:SetImage( "icon16/color_wheel.png" )
					self.colourbutton3:SizeToContents()
					self.colourbutton3.DoClick = function()
						local Frame = vgui.Create( "DFrame" )
						Frame:SetSize( 267, 186 )
						Frame:Center()
						Frame:MakePopup()
						Frame:SetTitle("Bottom Text Colour")

						local Mixer = vgui.Create( "DColorMixer", Frame )
						Mixer:Dock( FILL )
						Mixer:SetPalette( true )
						Mixer:SetAlphaBar( true )
						Mixer:SetWangs( true )
						Mixer:SetColor( Color( v.BottomTextColour.r, v.BottomTextColour.g, v.BottomTextColour.b ) )
					end
				--
			if IsValid( self.textglowcheckbox ) then self.textglowcheckbox:Remove() end
			self.textglowcheckbox = vgui.Create( "DCheckBox", r_panel )
			self.textglowcheckbox:SetPos( 65, 187 )
			if v.TextGlow then
				self.textglowcheckbox:SetValue(1)
			end
				-- Text Glow Colour
				if IsValid( self.textglowcolourtextboxr ) then self.textglowcolourtextboxr:Remove() end
				self.textglowcolourtextboxr = vgui.Create( "DNumberWang", r_panel )
				self.textglowcolourtextboxr:SetPos( 100, 187 )
				self.textglowcolourtextboxr:SetSize( 40, 20 )
				self.textglowcolourtextboxr:SetMin( 0 )
				self.textglowcolourtextboxr:SetMax( 255 )
				self.textglowcolourtextboxr:SetText( v.TextGlowColour.r )
				
				if IsValid( self.textglowcolourtextboxg ) then self.textglowcolourtextboxg:Remove() end
				self.textglowcolourtextboxg = vgui.Create( "DNumberWang", r_panel )
				self.textglowcolourtextboxg:SetPos( 140, 187 )
				self.textglowcolourtextboxg:SetSize( 40, 20 )
				self.textglowcolourtextboxg:SetMin( 0 )
				self.textglowcolourtextboxg:SetMax( 255 )
				self.textglowcolourtextboxg:SetText( v.TextGlowColour.g )
				
				if IsValid( self.textglowcolourtextboxb ) then self.textglowcolourtextboxb:Remove() end
				self.textglowcolourtextboxb = vgui.Create( "DNumberWang", r_panel )
				self.textglowcolourtextboxb:SetPos( 180, 187 )
				self.textglowcolourtextboxb:SetSize( 40, 20 )
				self.textglowcolourtextboxb:SetMin( 0 )
				self.textglowcolourtextboxb:SetMax( 255 )
				self.textglowcolourtextboxb:SetText( v.TextGlowColour.b )
				--
			if IsValid( self.zonemusictextbox ) then self.zonemusictextbox:Remove() end
			self.zonemusictextbox = vgui.Create( "DTextEntry", r_panel )
			self.zonemusictextbox:SetPos( 5, 225 )
			self.zonemusictextbox:SetSize( 200, 20 )
			self.zonemusictextbox:SetText( v.ZoneMusic )
			
			if IsValid( self.zonemusicdurationtextbox ) then self.zonemusicdurationtextbox:Remove() end
			self.zonemusicdurationtextbox = vgui.Create( "DTextEntry", r_panel )
			self.zonemusicdurationtextbox:SetPos( 5, 265 )
			self.zonemusicdurationtextbox:SetSize( 200, 20 )
			self.zonemusicdurationtextbox:SetText( v.ZoneMusicDuration )
			
			if IsValid( self.startposxtextbox ) then self.startposxtextbox:Remove() end
			self.startposxtextbox = vgui.Create( "DTextEntry", r_panel )
			self.startposxtextbox:SetPos( 265, 65 )
			self.startposxtextbox:SetSize( 60, 20 )
			self.startposxtextbox:SetText( v.StartVector.x )
			
			if IsValid( self.startposytextbox ) then self.startposytextbox:Remove() end
			self.startposytextbox = vgui.Create( "DTextEntry", r_panel )
			self.startposytextbox:SetPos( 345, 65 )
			self.startposytextbox:SetSize( 60, 20 )
			self.startposytextbox:SetText( v.StartVector.y )
			
			if IsValid( self.startposztextbox ) then self.startposztextbox:Remove() end
			self.startposztextbox = vgui.Create( "DTextEntry", r_panel )
			self.startposztextbox:SetPos( 425, 65 )
			self.startposztextbox:SetSize( 60, 20 )
			self.startposztextbox:SetText( v.StartVector.z )
			
			if IsValid( self.endposxtextbox ) then self.endposxtextbox:Remove() end
			self.endposxtextbox = vgui.Create( "DTextEntry", r_panel )
			self.endposxtextbox:SetPos( 265, 105 )
			self.endposxtextbox:SetSize( 60, 20 )
			self.endposxtextbox:SetText( v.EndVector.x )
			
			if IsValid( self.endposytextbox ) then self.endposytextbox:Remove() end
			self.endposytextbox = vgui.Create( "DTextEntry", r_panel )
			self.endposytextbox:SetPos( 345, 105 )
			self.endposytextbox:SetSize( 60, 20 )
			self.endposytextbox:SetText( v.EndVector.y )
			
			if IsValid( self.endposztextbox ) then self.endposztextbox:Remove() end
			self.endposztextbox = vgui.Create( "DTextEntry", r_panel )
			self.endposztextbox:SetPos( 425, 105 )
			self.endposztextbox:SetSize( 60, 20 )
			self.endposztextbox:SetText( v.EndVector.z )
		
			if IsValid( self.gravitycheckbox ) then self.gravitycheckbox:Remove() end
			self.gravitycheckbox = vgui.Create( "DCheckBox", r_panel )
			self.gravitycheckbox:SetPos( 305, 147 )
			if v.Gravity then
				self.gravitycheckbox:SetValue(1)
			end
			
			if IsValid( self.gravityamounttextbox ) then self.gravityamounttextbox:Remove() end
			self.gravityamounttextbox = vgui.Create( "DNumSlider", r_panel )
			self.gravityamounttextbox:SetPos( 330, 145 )
			self.gravityamounttextbox:SetSize( 200, 20 )
			self.gravityamounttextbox:SetText( "Amount:" )
			self.gravityamounttextbox.TextArea:SetTextColor( Color( 255, 255, 255, 255 ) )
			self.gravityamounttextbox:SetMin( 0.1 )
			self.gravityamounttextbox:SetMax( 1 )
			self.gravityamounttextbox:SetDecimals( 1 )
			self.gravityamounttextbox:GetValue( v.GravityAmount )
			self.gravityamounttextbox:SetValue( v.GravityAmount )
			
			if IsValid( self.adminonlycheckbox ) then self.adminonlycheckbox:Remove() end
			self.adminonlycheckbox = vgui.Create( "DCheckBox", r_panel )
			self.adminonlycheckbox:SetPos( 305, 187 )
			if v.Admin then
				self.adminonlycheckbox:SetValue(1)
			end
			
			if IsValid( self.viponlycheckbox ) then self.viponlycheckbox:Remove() end
			self.viponlycheckbox = vgui.Create( "DCheckBox", r_panel )
			self.viponlycheckbox:SetPos( 405, 187 )
			if v.VIP then
				self.viponlycheckbox:SetValue(1)
			end
			
			if IsValid( self.godmodecheckbox ) then self.godmodecheckbox:Remove() end
			self.godmodecheckbox = vgui.Create( "DCheckBox", r_panel )
			self.godmodecheckbox:SetPos( 505, 187 )
			if v.GodMode then
				self.godmodecheckbox:SetValue(1)
			end

			if IsValid( self.deathzonecheckbox ) then self.deathzonecheckbox:Remove() end
			self.deathzonecheckbox = vgui.Create( "DCheckBox", r_panel )
			self.deathzonecheckbox:SetPos( 305, 227 )
			if v.deathzone then
				self.deathzonecheckbox:SetValue(1)
			end

			if IsValid( self.deathzonesilentcheckbox ) then self.deathzonesilentcheckbox:Remove() end
			self.deathzonesilentcheckbox = vgui.Create( "DCheckBox", r_panel )
			self.deathzonesilentcheckbox:SetPos( 405, 227 )
			if v.deathzonesilent then
				self.deathzonesilentcheckbox:SetValue(1)
			end
			
			if IsValid( self.maxhealthcheckbox ) then self.maxhealthcheckbox:Remove() end
			self.maxhealthcheckbox = vgui.Create( "DCheckBox", r_panel )
			self.maxhealthcheckbox:SetPos( 305, 267 )
			if v.maxhealth then
				self.maxhealthcheckbox:SetValue(1)
			end

			if IsValid( self.cantspawnpropcheckbox ) then self.cantspawnpropcheckbox:Remove() end
			self.cantspawnpropcheckbox = vgui.Create( "DCheckBox", r_panel )
			self.cantspawnpropcheckbox:SetPos( 305, 307 )
			if v.CantSpawnProps then
				self.cantspawnpropcheckbox:SetValue(1)
			end

			if IsValid( self.noweaponscheckbox ) then self.noweaponscheckbox:Remove() end
			self.noweaponscheckbox = vgui.Create( "DCheckBox", r_panel )
			self.noweaponscheckbox:SetPos( 405, 307 )
			if v.NoWeapons then
				self.noweaponscheckbox:SetValue(1)
			end


		end
		zone_button:Dock( TOP )
		zone_button:DockMargin( 2, 2, 2, 0 )
	end
end
vgui.Register("cz_zonemenu", PANEL, "DFrame")

local BUTTON = {}
function BUTTON:Init()
	self:SetTall( 30 )
	self.btxt = ""
	self.enabled = true
end
function BUTTON:Paint()
	if self.enabled then
		surface.SetDrawColor( 100, 100, 100, 210 )
		surface.DrawRect( 0, 0, self:GetWide(), self:GetTall() )
		draw.DrawText(self.btxt, "Menu1", self:GetWide() / 2, 6, Color(220,220,220,255), TEXT_ALIGN_CENTER)
	else
		surface.SetDrawColor( 65, 65, 65, 210 )
		surface.DrawRect( 0, 0, self:GetWide(), self:GetTall() )
		draw.DrawText(self.btxt, "Menu1", self:GetWide() / 2, 6, Color(150,150,150,255), TEXT_ALIGN_CENTER)
	end
end
function BUTTON:SetText( txt )
	self.btxt = txt
	surface.SetFont( "Menu1" )
	local w, h = surface.GetTextSize( txt )
	if w < 85 then w = 85 end
	self:SetWide( w + 15 )
end
function BUTTON:Disable( bool )
	if bool then
		self.enabled = false
	else
		self.enabled = true
	end
end
vgui.Register("menu_button", BUTTON, "DPanel")


--[[
	Small Zone Creation Menu
]]--

local PANEL = {}
function PANEL:Init()
	self:SetSize( 200, 150 )
    self:Center()
	self:DrawFrame()
	self:SetTitle("New Zone")
	self:SetDraggable( true )
end

function PANEL:DrawFrame()
	local r_panel = vgui.Create( "DPanel", self )
	r_panel:Dock( FILL )
	r_panel:DockMargin( 4, 4, 4, 4 )
	r_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, r_panel:GetWide(), r_panel:GetTall() )
		draw.DrawText("Zone ID:", "Menu3", 10, 10, Color(210,210,210,255), TEXT_ALIGN_LEFT)
		draw.DrawText("zone_", "Menu3", 10, 28, Color(210,210,210,255), TEXT_ALIGN_LEFT)
	end
	local zidtextbox = vgui.Create( "DTextEntry", r_panel )
	zidtextbox:SetPos( 50, 25 )
	zidtextbox:SetSize( 120, 20 )
	
	local createbutton = vgui.Create( "menu_button", r_panel )
	createbutton:SetText( "Create Zone" )
	createbutton:SetPos( 42 , 65 )
	createbutton.OnMousePressed = function()
		StartCreateZone( zidtextbox:GetValue() )
		self:Remove()
		if IsValid(czmenu) then	czmenu:Remove() end
	end
end
vgui.Register("cz_createzone", PANEL, "DFrame")

--[[
	Options Menu
]]--

OptionsMenu = nil

local PANEL = {}
function PANEL:Init()
	self:SetSize( 320, 180 )
    self:Center()
	self:DrawFrame()
	self:SetTitle("Custom Zones: Options")
	self:SetDraggable( true )
end

function PANEL:DrawFrame()
	local r_panel = vgui.Create( "DPanel", self )
	r_panel:Dock( FILL )
	r_panel:DockMargin( 4, 4, 4, 4 )
	r_panel.Paint = function()
		surface.SetDrawColor( 50, 50, 50, 255 )
		surface.DrawRect( 0, 0, r_panel:GetWide(), r_panel:GetTall() )
	end
	
	local label1 = vgui.Create( "DLabel", r_panel )
	label1:SetFont("Menu1")
	label1:SetText("Area Options")
	label1:SetTextColor( Color(255,0,0,255) )
	label1:Dock( TOP )
	label1:DockMargin( 100, 2, 2, 2 )
	
	local option1 = vgui.Create( "DCheckBoxLabel", r_panel )
	option1:SetText("Disable Zone Notifications")
	option1:Dock( TOP )
	option1:DockMargin( 2, 2, 2, 2 )
	option1:SetConVar( "cz_notificationtoggle" )
	
	local option2 = vgui.Create( "DCheckBoxLabel", r_panel )
	option2:SetText("Disable Zone Music")
	option2:Dock( TOP )
	option2:DockMargin( 2, 2, 2, 2 )
	option2:SetConVar( "cz_musictoggle" )
	
	local option3 = vgui.Create( "DCheckBoxLabel", r_panel )
	option3:SetText("Show Zone Boundries (Admin Only)")
	option3:Dock( TOP )
	option3:DockMargin( 2, 2, 2, 2 )
	option3:SetConVar( "cz_showzones" )
	
	local option4 = vgui.Create( "DNumSlider", r_panel )
	option4:SetText( "Zone Music Volume" )
	option4:SetMin( 0 )
	option4:SetMax( 1 )
	option4:SetDecimals( 1 )
	option4:SetConVar( "cz_musicvolume" )
	option4:Dock( TOP )
	option4:DockMargin( 2, 2, 2, 2 )
end
vgui.Register("cz_optionsmenu", PANEL, "DFrame")

function CZ_ShowOptions( ply, com, args )
	if IsValid(OptionsMenu) then OptionsMenu:Remove() end
	OptionsMenu = vgui.Create("cz_optionsmenu")
	OptionsMenu:MakePopup()
end]=])
A("addons/opti_gms_zone/lua/","customzones/client/cl_zones.lua",[=[
// Multiple Customizable Zone Areas
// The Commander

CreateClientConVar( "cz_notificationtoggle", "0", true, true ) -- DO NOT EDIT THIS
CreateClientConVar( "cz_musictoggle", "0", true, true ) -- DO NOT EDIT THIS
CreateClientConVar( "cz_musicvolume", "1", true, true ) -- DO NOT EDIT THIS
CreateClientConVar( "cz_showzones", "0", true, true ) -- DO NOT EDIT THIS

local noz = surface.GetTextureID( "particle/Particle_Glow_04_Additive" )
local strDisp = nil
local tDisp = CurTime()
local yofs = 0
local disalpha = 0
local cl_zonesound_dur = CurTime()
local cl_zonemusic_tgl = cl_zonemusic_tgl or true

hook.Add( "AreaEnter", "CL_AreaHandle", function( ply )	
	if ply != LocalPlayer() then return end
	local tblZone = GetZoneInfo( LocalPlayer().strCurZone )
	if LocalPlayer():GetInfoNum( "cz_musictoggle", 1 ) == 0 then
		-- SUNSET PERF 22/12/2026 : ZoneMusic "" (toutes nos zones) = pas de musique ; le son vide etait
		-- relance a chaque image par CL_AreaMusicHandle
		if  tblZone.ZoneMusic and tblZone.ZoneMusic ~= "" and cl_zonemusic_tgl then
			cl_zonesound = CreateSound( LocalPlayer(), tblZone.ZoneMusic )
			cl_zonesound:Play()
			cl_zonesound:ChangeVolume(LocalPlayer():GetInfoNum( "cz_musicvolume", 1 ))
			cl_zonesound_dur = CurTime() + tblZone.ZoneMusicDuration
		end
	end
	
	if tblZone.VIP == true then
		if LocalPlayer():IsDonator() then
		elseif tblZone.VIP == true && !LocalPlayer():IsDonator() then
			LocalPlayer():EmitSound( "vo/npc/male01/gethellout.wav", 100, 100 )
			LocalPlayer():ChatPrint( CS.viptext )
			LocalPlayer():EmitSound( "buttons/button15.wav", 100, 100 )
		end
	end
	
	if tblZone.Admin == true then
		if LocalPlayer():IsModerator() then
		elseif tblZone.Admin == true && !LocalPlayer():IsModerator() then
			LocalPlayer():EmitSound( "vo/npc/male01/gethellout.wav", 100, 100 )
			LocalPlayer():ChatPrint( CS.admintext )
			LocalPlayer():EmitSound( "buttons/button15.wav", 100, 100 )
		end
	end
	
	-- reset display
	yofs = -30
	tDisp = CurTime() + tonumber(CS.zonedisplaytime)
	
	strDisp = tblZone.PrintName
	
	if tblZone.TopText then
		strDisp2 = tblZone.TopText
	end
	if tblZone.BottomText then
		strDisp3 = tblZone.BottomText
	end
	
	if tblZone.TopTextColour then
		strDispColourTop = tblZone.TopTextColour
	end
	if tblZone.MiddleTextColour then
		strDispColourMiddle = tblZone.MiddleTextColour
	end
	if tblZone.BottomTextColour then
		strDispColourBottom = tblZone.BottomTextColour
	end
	
	if tblZone.TextGlow then
		strDispColourGlow = tblZone.TextGlowColour
	end
	
	if !tblZone.TextGlow then
		strDispColourGlow = color_black
	end
	
end)

hook.Add( "AreaExit", "CL_AreaHandle", function(  ply )	
	if ply != LocalPlayer() then return end
	if LocalPlayer():GetInfoNum( "cz_musictoggle", 0 ) == 0 then
		if cl_zonesound and cl_zonemusic_tgl then
			cl_zonesound:FadeOut( .5 )
			tDisp = CurTime() 
		end
	end
end)

hook.Add( "Think", "CL_AreaMusicHandle", function()
	-- Sortie immediate dans le cas courant (aucune musique de zone en cours)
	-- pour eviter une lecture de convar a chaque frame.
	if not cl_zonesound then return end
	if not cl_zonemusic_tgl then return end
	if cl_zonesound_dur >= CurTime() then return end

	local ply = LocalPlayer()
	if ply:GetInfoNum( "cz_musictoggle", 0 ) ~= 0 then return end
	if not ply.strCurZone then return end

	local tblZone = GetZoneInfo( ply.strCurZone )
	if tblZone and tblZone.ZoneMusic and tblZone.ZoneMusic ~= "" then
		cl_zonesound:Stop()
		cl_zonesound:Play()
		cl_zonesound:ChangeVolume( ply:GetInfoNum( "cz_musicvolume", 1 ) )
		cl_zonesound_dur = CurTime() + tblZone.ZoneMusicDuration
	end
end)

net.Receive( "network_zones", function( len )
	Zones = net.ReadTable()
end )

function ModifyZone( zoneID, StartPos, EndPos, TopText, ZoneName, BottomText, ZoneMusic, ZoneMusicDuration, adminonly, viponly, godmode, gravity, CantSpawnProps, GravityAmount, maxhealth, deathzone, deathzonesilent, TopTextColour, MiddleTextColour, BottomTextColour, TextGlow, TextGlowColour, NoWeapons )
	if not Zones[zoneID] then return end
	Zones[zoneID].StartVector			= StartPos
	Zones[zoneID].EndVector 			= EndPos
	Zones[zoneID].TopText	 			= TopText
	Zones[zoneID].PrintName 			= ZoneName
	Zones[zoneID].BottomText 			= BottomText
	Zones[zoneID].ZoneMusic 			= ZoneMusic
	Zones[zoneID].ZoneMusicDuration		= ZoneMusicDuration
	Zones[zoneID].Admin					= adminonly
	Zones[zoneID].VIP					= viponly
	Zones[zoneID].GodMode				= godmode
	Zones[zoneID].Gravity				= gravity
	Zones[zoneID].GravityAmount			= GravityAmount
	Zones[zoneID].CantSpawnProps		= CantSpawnProps
	Zones[zoneID].maxhealth				= maxhealth
	Zones[zoneID].deathzone				= deathzone
	Zones[zoneID].deathzonesilent		= deathzonesilent
	Zones[zoneID].TopTextColour			= TopTextColour
	Zones[zoneID].MiddleTextColour		= MiddleTextColour
	Zones[zoneID].BottomTextColour		= BottomTextColour
	Zones[zoneID].TextGlow				= TextGlow
	Zones[zoneID].TextGlowColour		= TextGlowColour
	Zones[zoneID].NoWeapons				= NoWeapons
	NetworkZoneToServer( zoneID )
	print("Zone Modified Successfully!")
end

function RemoveZone( zoneID )
	if not Zones[zoneID] then return end
	Zones[zoneID] = nil
	NetworkZoneRemoval( zoneID )
	print("Zone Removed Successfully!")
end

function NetworkZoneRemoval( zoneID )
	net.Start( "network_zone_cl" )
		net.WriteString( zoneID )
		net.WriteTable( {remove = true} )
	net.SendToServer()
end

function NetworkZoneToServer( zoneID )
	if not Zones[zoneID] then return end
	net.Start( "network_zone_cl" )
		net.WriteString( zoneID )
		net.WriteTable( Zones[zoneID] )
	net.SendToServer()

end

function StartCreateZone( zoneID )
	zoneID = "zone_" .. zoneID
	if Zones[zoneID] then
		chat.AddText( Color( 100, 100, 255 ), "A zone by the name: ", Color(255, 0, 0), zoneID, Color( 100, 100, 255 ), " already exists." )
		return
	end
	net.Start("create_zone_cl")
	net.WriteString( zoneID )
	net.SendToServer()
end

function CZ_Error( errornum )
	if errornum == 1 then
		chat.AddText( Color( 150, 150, 255 ), "You are not currently setting up a new zone." )
	else
		chat.AddText( Color( 150, 150, 255 ), "Unknown Zone Error!" )
	end
end

-- ===============================
-- Badge "SAFEZONE" en bas de l'ecran (zones "Disable Weapons")
-- ===============================
-- S'appuie sur le flag LocalPlayer().cz_noweapons deja entretenu cote client par
-- la boucle de zone (sh_zones.lua). Aucun calcul de zone refait ici.
-- SUNSET 13/12/2026 : style "Epure" (outils communs Sunset.Epure de la lib Sunset) :
-- plus de carte ni de pastille, un trait vert qui pulse, le titre et le sous-titre
-- sans fond, avec le meme fondu + glissement qu'avant.
local SAFE_VERT = Color( 46, 230, 168 )

local cz_safeAnim = 0 -- 0 = cache, 1 = visible (lerp pour l'animation)

hook.Add( "HUDPaint", "CZ_SafeZoneHUD", function()
	if not CS or not CS.safezone or not CS.safezone.Enabled then return end
	local E = Sunset and Sunset.Epure
	if not E then return end
	local ply = LocalPlayer()
	if not IsValid( ply ) then return end

	-- Animation : cible 1 dans une safezone, 0 sinon (fondu + glissement vertical).
	local target = ply.cz_noweapons and 1 or 0
	cz_safeAnim = Lerp( FrameTime() * 12, cz_safeAnim, target )
	local f = cz_safeAnim
	if f <= 0.01 then return end

	local title  = CS.safezone.Text or "SAFEZONE"
	local sub    = CS.safezone.SubText or ""
	local hasSub = sub ~= ""

	local U = E.U
	local fTitre, fSous = Sunset:CreateFont( "Bold", 18 ), Sunset:CreateFont( "Bold", 14 )
	local tw = E.Largeur( title, fTitre )
	local sw = hasSub and E.Largeur( sub, fSous ) or 0

	local wTrait, gap = math.max( 3, U( 3 ) ), U( 10 )
	local h = hasSub and U( 40 ) or U( 24 )
	local w = wTrait + gap + math.max( tw, sw )

	-- En bas a droite, juste au-dessus des munitions (ou dans le coin sans arme a munitions) :
	-- la place est donnee par Sunset.Epure.Pile, partagee avec les autres affichages du coin.
	local bx = ScrW() - U( 20 ) - w
	local by = E.Pile( "bd", "safezone", 1, h )
	by = by + ( 1 - f ) * 14 -- glisse vers le bas en disparaissant

	local pulse = 0.55 + 0.45 * math.abs( math.sin( CurTime() * 3 ) )
	E.Trait( bx, by, h, SAFE_VERT, f * pulse )

	local txX = bx + wTrait + gap
	if hasSub then
		E.Texte( title, fTitre, txX, by + U( 11 ), SAFE_VERT, nil, nil, f )
		E.Texte( sub, fSous, txX, by + U( 30 ), E.cGris, nil, nil, f )
	else
		E.Texte( title, fTitre, txX, by + h * 0.5, SAFE_VERT, nil, nil, f )
	end
end )

function CZ_Message( message )
	if message == 1 then
		chat.AddText( Color( 150, 150, 255 ), "Zone creation started. Go to the ", color_black, "bottom left ", Color(150,150,255), "of your new zone and rerun the ", Color(255,145,0), "!setpoint ", Color(150,150,255), "command." )
		chat.AddText( Color( 150, 150, 255 ), "Type ", Color(255,145,0), "!zonecancel ", Color(150,150,255), "to cancel this process." )
	elseif message == 2 then
		chat.AddText( Color( 150, 150, 255 ), "Point Set. Go to the ", color_black, "top right ", Color(150,150,255), "of your new zone and rerun the ", Color(255,145,0), "!setpoint ", Color(150,150,255), "command." )
		chat.AddText( Color( 150, 150, 255 ), "Type ", Color(255,145,0), "!zonecancel ", Color(150,150,255), "to cancel this process." )
	elseif message == 3 then
		chat.AddText( Color( 150, 150, 255 ), "Zone created! Edit your new zone in the zone creation menu." )
	elseif message == 4 then
		chat.AddText( Color( 150, 150, 255 ), "Zone creation cancelled. To start a new zone, use the creation menu." )
	else
		chat.AddText( Color( 150, 150, 255 ), "Unknown Zone Error!" )
	end
end]=])
A("addons/opti_gms_zone/lua/","customzones/config.lua",[=[
// Multiple Customizable Zone Areas
// The Commander

// Custom Zones Config file, most of this should be self explanatory. If you are not sure on something don't change it!

print ("Loaded Custom Zones Config")
CS = CS or {}

CS.version = 2.0 -- Script Version "Do not change this value or bad things will happen"

CS.teleport = true -- If this is set to true players will be teleported back to spawn instead of being pushed back if they try to enter VIP/ADMIN zones.

CS.vip = { "superadmin", "vipor", "vipdiamond", "viplegendary" } -- Add or edit these groups to match your own donator/vip groups.
CS.viptext = ( "Ceci est une zones VIP, Pour devenir VIP aller dans F4 et l'onglet a gauche Boutique." ) -- Text displayed to players in chat that are not VIP.

CS.admin = { "superadmin", "gerant", "admin", "modo"  } -- Add or edit these groups to match your own admin/moderator groups.
CS.admintext = ( "ZONE ADMIN QU'EST CE QUE TU FAIS LA ?????" ) -- Text displayed to players in chat that are not Admin/Moderators.

CS.zonedisplaytime = 5 -- The amount of time the zone name is displayed on screen.
CS.middletextshadow = color_black -- The shadow colour of the middle text, really should be no reason to change it from black.																																																																																																																													86621894

-- ===============================
-- Badge "SAFEZONE" (zones avec l'option "Disable Weapons")
-- ===============================
-- Petit badge affiche en bas de l'ecran quand le joueur est dans une zone ou
-- les armes sont desactivees.
CS.safezone = {
	Enabled = true,                -- false = ne pas afficher le badge
	Text    = "SAFEZONE",          -- titre du badge
	SubText = "Armes interdites",   -- petit sous-titre (mettre "" pour le cacher)
	-- Position : automatique, en bas a droite juste au-dessus du compteur de munitions
	-- (voir client/cl_zones.lua). Sans arme a munitions en main : dans le coin bas-droit.
}

-- Armes TOUJOURS autorisees dans les zones "Disable Weapons" (par classe).
-- Permet de continuer a build / au staff d'attraper un cheater. Ajoute/retire
-- des classes selon tes besoins (mets la classe en cle, = true).
CS.noweapons_whitelist = {
	["weapon_physgun"]    = true, -- Physgun
	["gmod_tool"]         = true, -- Toolgun
	["weapon_physcannon"] = true, -- Gravity gun
	["keys"]              = true, -- Cles DarkRP
	["itemstore_pickup"]  = true, -- Ramassage d'items
	["gmod_camera"]       = true, -- Camera
	["weapon_sunset_iphone"] = true, -- Telephone (ouverture + photos)
	["weapon_sunseteasy_lance"] = true, -- Lance a incendie des pompiers (eteindre un feu)
	["weapon_rpt_handcuff"] = true, -- Menottes de police (menotter / escorter)
	["cityworker_pliers"]  = true, -- Agent d'entretien : pince electrique (probleme electrique)
	["cityworker_shovel"]  = true, -- Agent d'entretien : pelle (gravats)
	["cityworker_wrench"]  = true, -- Agent d'entretien : cle (fuite / bouche d'incendie)
}]=])
A("addons/opti_gms_zone/lua/","customzones/sh_zones.lua",[=[
// Multiple Customizable Zone Areas
// The Commander
-- SUNSET 28/10/2026 : "or {}" : un lua refresh de ce fichier ne vide plus les
-- zones chargees (CZ_LoadMap ne repasse qu'au demarrage).
Zones = Zones or {}

function RegisterZone( dat )
	Zones[ dat.Name ] = dat
end

function GetZoneInfo( name )
	return Zones[ name ]
end

local Player = FindMetaTable( "Entity" )

local function checkVec( v1, v2, cv ) -- small , big
	local temp = 0 -- 86621894
	if v1 > v2 then -- if v1 is bigger than v2
		temp = v2 -- store small temp value
		v2  = v1 -- v2 is bigger.
		v1 = temp -- v1 is now small.
	end
	if ( v1 <= cv && cv <= v2 ) then
		return true
	end
	return false
end

function Player:IsDonator()
	-- Grade SAM de la liste OU VIP à part (addon sunseteasy_vip, 14/12/2026)
	return ( table.HasValue( CS.vip, (self:GetUserGroup()) ) ) or ( SunsetVIP and SunsetVIP.Est( self ) ) or false
end

function Player:IsModerator()
	return ( table.HasValue( CS.admin, (self:GetUserGroup()) ) )
end

local function inZoneData( data, px, py, pz )
	local s, e = data.StartVector, data.EndVector
	return checkVec( s.x, e.x, px ) && checkVec( s.y, e.y, py ) && checkVec( s.z, e.z, pz )
end

local function zoneAt( px, py, pz )
	if not Zones then return end
	for name, data in pairs( Zones ) do
		if inZoneData( data, px, py, pz ) then
			return name
		end
	end
	return nil
end

function Player:GetZone( )
	local pos = self:GetPos()
	return zoneAt( pos.x, pos.y, pos.z )
end

-- SUNSET PERF 28/10/2026 : cote serveur, la position vient de SunsetGCPos
-- (zz_fix_darkrp_perf/fix_gc_positions.lua) : lue une fois par tick et
-- partagee avec l'anti-stuck, les teleporteurs et les gangs, qui passent dans
-- le meme tick. Cette passe creait 196 Vector/s (capture du 28/10 15h40, 49
-- joueurs). Sans ce fichier, et cote client : GetPos comme avant.
local function getPos( ply )
	local P = SunsetGCPos
	if P then return P.Get( ply ) end
	local pos = ply:GetPos()
	return pos.x, pos.y, pos.z
end

-- Le joueur a pu etre deplace (Spawn, hooks AreaEnter / AreaExit) : position
-- relue par la passe suivante du meme tick
local function forget( ply )
	if SunsetGCPos then SunsetGCPos.Forget( ply ) end
end

-- SUNSET PERF 22/12/2026 : 0,40 ms par passe a 114 joueurs, surtout des .x/.y/.z de Vector relus pour
-- chaque joueur et chaque zone. Les bornes des zones sont lues une fois au debut de chaque passe
-- (rien a vider quand une zone change), puis comparees en nombres. Meme ordre de zones, meme resultat.
local tNom, tData, nZones = {}, {}, 0
local tX1, tY1, tZ1, tX2, tY2, tZ2 = {}, {}, {}, {}, {}, {}
local function lireBornes()
	nZones = 0
	if not Zones then return end
	for name, data in pairs( Zones ) do
		local s, e = data.StartVector, data.EndVector
		local n = nZones + 1
		nZones = n
		tNom[n], tData[n] = name, data
		local a, b = s.x, e.x
		if a > b then a, b = b, a end
		tX1[n], tX2[n] = a, b
		a, b = s.y, e.y
		if a > b then a, b = b, a end
		tY1[n], tY2[n] = a, b
		a, b = s.z, e.z
		if a > b then a, b = b, a end
		tZ1[n], tZ2[n] = a, b
	end
end

local function dansZone( i, px, py, pz )
	return tX1[i] <= px and px <= tX2[i] and tY1[i] <= py and py <= tY2[i] and tZ1[i] <= pz and pz <= tZ2[i]
end

-- Zone du joueur : celle d'avant s'il y est encore, sinon la premiere trouvee
local function chercherZone( prevZone, px, py, pz )
	local iTrouve
	for i = 1, nZones do
		if tNom[i] == prevZone then
			if dansZone( i, px, py, pz ) then return prevZone, tData[i] end
		elseif not iTrouve and dansZone( i, px, py, pz ) then
			iTrouve = i
		end
	end
	if iTrouve then return tNom[iTrouve], tData[iTrouve] end
end

-- Joueurs sans armes (copie de ply.cz_noweapons, lue a chaque commande de chaque joueur)
local tSansArmes = setmetatable( {}, { __mode = "k" } )

local intThinkRate = .25
local timeThinkTime = CurTime()
local iEvery = math.max( 1, math.Round( intThinkRate / engine.TickInterval() ) )
local function funcCheckZoneThink( )
	-- Cote serveur on doit verifier tous les joueurs (le serveur applique les effets).
	-- Cote client, seul le joueur local nous interesse (musique / affichage de zone) :
	-- inutile de parcourir les 100 joueurs sur la machine de chacun.
	-- SUNSET PERF 28/10/2026 : serveur = hook Tick tous les 4 ticks (0,25 s), dans
	-- le meme tick que les autres passes de fond (voir en bas) ; player.Iterator
	-- au lieu d'une table player.GetAll() neuve a chaque passe.
	local fIter, tList, iStart
	if SERVER then
		fIter, tList, iStart = player.Iterator()
	else
		if CurTime() < timeThinkTime then return end
		timeThinkTime = CurTime() + intThinkRate
		fIter, tList, iStart = ipairs( { LocalPlayer() } )
	end

	lireBornes()
	local bPurge = GetGlobalBool( "SPurge:SansSafezone", false )
	local bSalles = SAdmin and SAdmin.ZoneSafeXYZ

	for _, ply in fIter, tList, iStart do
		if not IsValid( ply ) then continue end

		local t = ply:GetTable()
		local prevZone = t.strCurZone

		local px, py, pz = getPos( ply )
		-- zoneData : donnees de la zone, resolues une seule fois
		local curZone, zoneData = chercherZone( prevZone, px, py, pz )

		t.strCurZone = curZone

		if !prevZone and curZone then
			hook.Call( "AreaEnter", nil, ply )
		end
		if prevZone and !curZone then
			hook.Call( "AreaExit", nil, ply )
		end
		if ( prevZone and curZone and prevZone != curZone ) then
			hook.Call( "AreaExit", nil, ply )
			hook.Call( "AreaEnter", nil, ply )
		end
		if prevZone != curZone then forget( ply ) end

		-- Zone "desactiver les armes" : on memorise un flag (re)lu chaque tick par
		-- le hook StartCommand, qui neutralise alors le clic gauche/droit. Aucune
		-- arme n'est retiree -> tout refonctionne des la sortie de zone.
		-- Purge d'Halloween (sunseteasy_purge) : safezones coupees pendant la purge (SPurge:SansSafezone)
		-- SUNSET 13/12/2026 : les salles admin sous la map (opti_sunset_adminsys, sh_salles.lua) sont
		-- aussi des safezones, toujours actives (meme pendant la purge). Sans cet addon : comme avant.
		local bSansArmes = (( bSalles and SAdmin:ZoneSafeXYZ( px, py, pz )) or (zoneData and zoneData.NoWeapons and not bPurge)) and true or false
		t.cz_noweapons = bSansArmes
		tSansArmes[ ply ] = bSansArmes or nil

		if zoneData then
			-- VIP ZONE CODE
			if zoneData.VIP then
				if ply:IsDonator() then
				elseif !ply:IsDonator() && CS.teleport then
					ply:Spawn()
					forget( ply )
				elseif !ply:IsDonator() then
					ply:SetVelocity( ply:GetVelocity() *-4 )
					if SERVER then
						ply:Ignite( 0.1 )
					end
				end
			end
			-- ADMIN ZONE CODE
			if zoneData.Admin then
				if ply:IsModerator() then
				elseif !ply:IsModerator() && CS.teleport then
					ply:Spawn()
					forget( ply )
				elseif !ply:IsModerator() then
					ply:SetVelocity( ply:GetVelocity() *-4 )
					if SERVER then
						ply:Ignite( 0.1 )
					end
				end
			end
			-- GOD MODE ZONE CODE
			if zoneData.GodMode and SERVER then
				ply:GodEnable()
			end
			-- GRAVITY MODE ZONE CODE
			if zoneData.Gravity then
				ply:SetGravity( zoneData.GravityAmount )
			end
			-- DEATH ZONE CODE
			if zoneData.deathzone and SERVER then
				if ply:Alive() then ply:Kill() end
			end
			-- DEATH ZONE SILENT CODE
			if zoneData.deathzonesilent and SERVER then
				if ply:Alive() then ply:KillSilent() end
			end
			-- RESTORE MAX HEALTH ZONE CODE
			if zoneData.maxhealth then
				ply:SetHealth( ply:GetMaxHealth() )
			end
		end

		-- Sortie de zone : on retire le godmode et on remet la gravite normale.
		if prevZone and !curZone then
			if ply:HasGodMode(true) and SERVER then
				ply:GodDisable()
			end
			ply:SetGravity( 0 )
		end
	end
end
if SERVER then
	-- Une erreur reste isolee : elle ne saute pas les autres hooks Tick du tick
	hook.Remove( "Think", "CheckZoneThink" ) -- avant le 28/10 (lua refresh)
	hook.Add( "Tick", "CheckZoneThink", function()
		if engine.TickCount() % iEvery != 0 then return end
		local bOk, sErr = xpcall( funcCheckZoneThink, debug.traceback )
		if not bOk then ErrorNoHalt( tostring( sErr ) .. "\n" ) end
	end )
else
	hook.Add( "Think", "CheckZoneThink", funcCheckZoneThink )
end

-- Blocage du tir / de l'usage d'arme dans les zones "Disable Weapons".
-- On retire simplement les touches d'attaque de la commande : l'arme reste en
-- main mais devient inerte (tir, melee, physgun, medkit, gravgun...). Rien n'est
-- retire au joueur, donc tout refonctionne instantanement a la sortie de zone.
-- Le flag ply.cz_noweapons est entretenu par funcCheckZoneThink (toutes les 0.1s).
-- StartCommand est partage : cote serveur c'est autoritatif, cote client ca
-- evite la prediction d'un tir (pas de flash de bouche fantome) pour le joueur local.
hook.Add( "StartCommand", "CZ_NoWeaponsBlockAttack", function( ply, cmd )
	if not tSansArmes[ ply ] then return end

	-- Whitelist : si l'arme tenue est autorisee (physgun, toolgun, keys...), on ne
	-- bloque rien -> le build et le staff (attraper un cheater) restent possibles.
	local wep = ply:GetActiveWeapon()
	if IsValid( wep ) and CS.noweapons_whitelist and CS.noweapons_whitelist[ wep:GetClass() ] then
		return
	end

	cmd:RemoveKey( IN_ATTACK )
	cmd:RemoveKey( IN_ATTACK2 )
end )

-- Protection degats : dans une zone "Disable Weapons", le joueur ne prend AUCUN
-- degat. Sinon on pourrait lui tirer dessus depuis l'exterieur de la zone safe
-- sans qu'il puisse riposter (ses armes y sont desactivees). Server-side : les
-- degats sont autoritatifs cote serveur. Le flag ply.cz_noweapons n'existe que
-- sur les joueurs, donc les autres entites ne sont pas affectees.
if SERVER then
	hook.Add( "EntityTakeDamage", "CZ_SafeZoneNoDamage", function( ent, dmginfo )
		if ent.cz_noweapons then
			dmginfo:SetDamage( 0 )
			dmginfo:SetDamageForce( vector_origin )
		end
	end )
end]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/client/cl_functions.lua",[=[
Sunset.tRegistedFonts = Sunset.tRegistedFonts or {}
Sunset.ScrW = Sunset.ScrW or ScrW()
Sunset.ScrH = Sunset.ScrH or ScrH()

function Sunset:RX(x)
    return x / 1920 * Sunset.ScrW
end

function Sunset:RY(y)
    return y / 1080 * Sunset.ScrH
end

function RX(x)
	return Sunset:RX(x) 
end

function RY(y)
	return Sunset:RY(y) 
end

function Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)

    local sDefaultFont, iDefaultSize = sFont, iSize

    if isnumber(sFont) and isstring(iSize) then
        sFont, iSize = iSize, sFont
    elseif isnumber(sFont) and not iSize then
        iSize = sFont
        sFont = "Medium"
    end
    
    sFont = sFont or "Medium"
    if not Sunset.Constants["sFonts"][sFont] then return end

    iSize = iSize or 25
    iWeigth = iWeigth or 600
    b3D2D = b3D2D or false
    
    local sFontName = ((b3D2D and "Sunset:Font:3D2D:%s:%i" or "Sunset:Font:%s:%i")):format(sFont, iSize)
    if not Sunset.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or Sunset:RX(iSize)),
            weight = (b3D2D and iWeigth or Sunset:RY(iWeigth))
        })

        Sunset.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function Sunset:Font3D2D(sFont, iSize)
    return Sunset:CreateFont(sFont, iSize, nil, true)
end

Sunset.Font = Font
Sunset.tRegisteredDics = Sunset.tRegisteredDics or {}
Sunset.tRegisteredPolys = Sunset.tRegisteredPolys or {}
-- SUNSET PERF 24/09/2026 : tampons de dessin deja translates (1 par disque en cache) + compteur
-- d'entrees, pour plafonner le cache (voir DrawDisc).
Sunset.tRegisteredDiscDraws = Sunset.tRegisteredDiscDraws or {}
Sunset.iRegisteredDicsCount = Sunset.iRegisteredDicsCount or 0

-- SUNSET PERF 24/09/2026 : au-dela de ce nombre de disques differents, le cache est vide puis
-- reconstruit a la demande (memoire bornee quoi qu'il arrive).
local DISC_CACHE_MAX = 128

-- Draw a filled circle
function Sunset:DrawDisc(x, y, iRadius, iProgress, cColor, iOffset)

	if not isnumber(x) or not isnumber(y) then return end

	iOffset = iOffset or 0
	iRadius = iRadius or 25
	iProgress = math.floor(iProgress or 360) -- the loop only uses integer steps, so flooring keeps identical geometry
	cColor = cColor or color_white

	-- SUNSET PERF 24/09/2026 : fuite memoire. Un rayon anime (Lerp) ou un decalage qui tourne
	-- (crochetage) donnait une cle nouvelle a CHAQUE image -> ~30-70 Mo jamais liberes par
	-- crochetage. On arrondit rayon au 1/4 de pixel et decalage au degre (ecart visuel < 1/8 px
	-- et < 0,5 degre) : le nombre de disques differents devient borne.
	iRadius = math.Round(iRadius * 4) / 4
	iOffset = math.Round(iOffset)

    -- Cache the geometry relative to the origin (no x/y in the key) so the same disc isn't rebuilt
    -- every frame and the cache can't grow unbounded when the disc moves around the screen.
    local sId = ("%s_%s_%s"):format(iRadius, iProgress, iOffset)
    local tDisc = Sunset.tRegisteredDics[sId]
    if not tDisc then

        -- SUNSET PERF 24/09/2026 : plafond du cache (garde-fou si un appelant varie encore trop).
        if Sunset.iRegisteredDicsCount >= DISC_CACHE_MAX then
            Sunset.tRegisteredDics = {}
            Sunset.tRegisteredDiscDraws = {}
            Sunset.iRegisteredDicsCount = 0
        end
        Sunset.iRegisteredDicsCount = Sunset.iRegisteredDicsCount + 1

        tDisc = {}
        tDisc[1] = { x = 0, y = 0 }
        for i = 0, iProgress do
            local iRad = math.rad(-i + iOffset)
            tDisc[#tDisc + 1] = { x = math.sin(iRad) * iRadius, y = math.cos(iRad) * iRadius }
        end
        tDisc[#tDisc + 1] = { x = 0, y = 0 }

        Sunset.tRegisteredDics[sId] = tDisc

    end

	draw.NoTexture()
	surface.SetDrawColor(cColor)

    -- Translate the cached origin-relative polygon to (x, y) by baking the offset into the
    -- vertices. We deliberately avoid cam.PushModelMatrix here: surface.DrawPoly does not
    -- reliably honour the model matrix inside a VGUI Paint on every render path (notably with
    -- multicore rendering enabled, or when another addon leaves render state dirty), which
    -- collapsed the disc to the panel origin and left only a quadrant visible in production.
    -- The trig is still cached above, so this stays cheap (just additions, no sin/cos per frame).
    -- SUNSET PERF 24/09/2026 : le tampon translate est garde par disque et reutilise. Meme
    -- position qu'a l'appel precedent (icones du HUD) -> rien n'est recalcule ; sinon les
    -- sommets sont mis a jour sur place. Plus aucune table allouee par image (avant : 363 par
    -- disque complet et par image).
    local tCache = Sunset.tRegisteredDiscDraws[sId]
    if not tCache then
        tCache = { tDraw = {} }
        Sunset.tRegisteredDiscDraws[sId] = tCache
    end

    local tDraw = tCache.tDraw
    if tCache.x ~= x or tCache.y ~= y or #tDraw ~= #tDisc then
        for i = 1, #tDisc do
            local p = tDisc[i]
            local d = tDraw[i]
            if d then
                d.x, d.y = p.x + x, p.y + y
            else
                tDraw[i] = { x = p.x + x, y = p.y + y }
            end
        end
        tCache.x, tCache.y = x, y
    end

    surface.DrawPoly(tDraw)

end

-- Draw a progress circle
function Sunset:DrawArc(x, y, iRadius, iRadiusTwo, iProgress, cColor, iOffset)

	iRadiusTwo = iRadiusTwo or Sunset:RY(5)
	iOffset = iOffset or 0

    Sunset:DrawStencilMask(function()
        Sunset:DrawDisc(x, y, iRadius, nil, color_white)
    end, function()
        Sunset:DrawDisc(x, y, iRadius + iRadiusTwo, iProgress, cColor, iOffset)
    end, true)

	return iOffset

end

-- Draw a reversed stencil mask
function Sunset:DrawStencilMask(fcMask, fcRender, bInvert)

	if not isfunction(fcMask) or not isfunction(fcRender) then return end

	render.ClearStencil()
	render.SetStencilEnable(true)

	render.SetStencilWriteMask(1)
	render.SetStencilTestMask(1)

	render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
	render.SetStencilPassOperation(bInvert and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
	render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
	render.SetStencilReferenceValue(1)

	fcMask()

	render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
	render.SetStencilPassOperation(bInvert and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
	render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
	render.SetStencilReferenceValue(bInvert and 0 or 1)

	fcRender()

	render.SetStencilEnable(false)
	render.ClearStencil()

end

-- Wrap a text
function Sunset:WrapText(sText, sFont, iMaxWeigth)

    surface.SetFont(sFont)

    local tLines = {}
    local tWords = string.Split(sText, " ")
    local sLine = ""

    for _, sWord in ipairs(tWords) do

        local iWordW = surface.GetTextSize(sWord)
        local iLineW = surface.GetTextSize(sLine)

        if iLineW + iWordW > iMaxWeigth then
            tLines[#tLines + 1] = sLine
            sLine = ""
        end

        if sLine ~= "" then
            sLine = ("%s "):format(sLine)
        end

        sLine = ("%s%s"):format(sLine, sWord)

    end

    if sLine ~= "" then
        tLines[#tLines + 1] = sLine
    end

    return table.concat(tLines, "\n")

end

-- Auto wrap a text
function Sunset:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	return sShouldDraw

end

local mBlur = Sunset:GetMaterial("blurscreen")
function Sunset:DrawBlur(vPanel, iAmount) 

	local x, y = vPanel:LocalToScreen(0, 0)
	local scrW, scrH = Sunset.ScrW, Sunset.ScrH

	surface.SetDrawColor(color_white)
	surface.SetMaterial(mBlur)

	for i = 1, 3 do 
		mBlur:SetFloat("$blur", (i / 3) * (iAmount or 6)) 
		mBlur:Recompute() 
		render.UpdateScreenEffectTexture() 
		surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH) 
	end

end

function Sunset:DrawHUDBlur(x, y, w, h, amount)

    surface.SetDrawColor(color_white)
    surface.SetMaterial(mBlur)

    for i = 1, 3 do

        mBlur:SetFloat("$blur", (i / 3) * (amount or 6))
        mBlur:Recompute()

        render.SetScissorRect(x, y, x + w, y + h, true)
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(0, 0, Sunset.ScrW, Sunset.ScrH)
        render.SetScissorRect(0, 0, 0, 0, false)

    end

end

-- Draw a 3D2D Sphere on a position
function Sunset:Draw3D2DSphere(vecPos, iRadius, cColor, iDistance, iSphereQuality, iOffset)

    iRadius = iRadius or 100
    cColor = cColor or color_white

    iDistance = iDistance or 500 ^ 2
    iSphereQuality = iSphereQuality or 45
    iOffset = iOffset or 10

    if LocalPlayer():GetPos():DistToSqr(vecPos) > iDistance then return end
    
    local iCurrentRadius = 10
    local iAnimStart = 0
    local iAnimDuration = 0.5
    local vecCurrentColor = cColor:ToVector()
    local vecNewColor = cColor:ToVector()

    local cNegative = ColorAlpha(color_black, 0)

    if iCurrentRadius ~= iRadius then
        iCurrentRadius = Lerp((SysTime() - iAnimStart) / iAnimDuration, iCurrentRadius, iRadius)

        if math.ceil(iCurrentRadius) == math.ceil(iRadius) then
            iCurrentRadius = iRadius
        end
    end

    vecCurrentColor = LerpVector(FrameTime(), vecCurrentColor, vecNewColor)

    -- Clear stencil
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(0)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.ClearStencil()

    -- Draw our stencil
    render.SetColorMaterial()
    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilTestMask(0xFF)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)

    render.SetStencilZFailOperation(STENCILOPERATION_REPLACE)
    render.DrawSphere(vecPos, -iCurrentRadius, iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_DECR)
    render.DrawSphere(vecPos, iCurrentRadius, iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_INCR)
    render.DrawSphere(vecPos, -(iCurrentRadius - iOffset), iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_DECR)
    render.DrawSphere(vecPos, iCurrentRadius - iOffset, iSphereQuality, iSphereQuality, cNegative)
    
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)

    cam.Start2D()
        surface.SetDrawColor(vecCurrentColor:ToColor())
        surface.DrawRect(0, 0, Malkidow.ScrW, Malkidow.ScrH)
    cam.End2D()

    render.SetStencilEnable(false)
    render.ClearStencil()

end

-- Lerp a color
function Sunset:LerpColor(iTime, cForm, cTo)

    iTime = iTime or FrameTime()
    cForm = cForm or color_white
    cTo = cTo or color_white

    local r = Lerp(iTime, cForm.r, cTo.r)
    local g = Lerp(iTime, cForm.g, cTo.g)
    local b = Lerp(iTime, cForm.b, cTo.b)
    local a = Lerp(iTime, cForm.a, cTo.a)

    return Color(r, g, b, a)

end

-- Draw a text with multiple colors in it
function Sunset:MultiColorText(sFont, x, y, xAlign, yAlign, ...)

	surface.SetFont(sFont)

	local tArgs = {...}
	local CurX = x
	local CurColor = nil
	local AllText = ""

	for _, v in ipairs(tArgs) do

		if not IsColor(v) then
			AllText = AllText .. tostring(v)
		end

	end

	local w, h = surface.GetTextSize(AllText)

	if xAlign == 1 then
		CurX = x - w/2
	elseif xAlign == TEXT_ALIGN_RIGHT then
		CurX = x - w
	end

	if yAlign == 1 then
		y = y - h/2
	elseif yAlign == TEXT_ALIGN_BOTTOM then
		y = y - h
	end

	for _, v in ipairs(tArgs) do

		if IsColor(v) or istable(v) then

			CurColor = Color(v.r, v.g, v.b, v.a)
			continue

		elseif CurColor == nil then
			CurColor = color_white
		end

		local sText = tostring(v)
        draw.DrawText(sText, sFont, CurX, y, CurColor)

		CurX = CurX + surface.GetTextSize(sText)

	end

end

-- ===========================================================================
-- Style "Epure" (13/12/2026) : les outils de dessin communs a tout ce qui
-- s'affiche a l'ecran en jeu (HUD, notifications, conteneur, grade, radio...).
-- Pas de boite ni de capsule : du texte avec un fin contour sombre et l'ombre
-- du HUD, un petit trait de couleur debout, des barres fines en rectangles.
-- Seules les touches du clavier gardent leur petit fond.
--   local E = Sunset.Epure
--   E.Texte, E.Largeur, E.Trait, E.Barre, E.Touche, E.Image, E.Pile
-- ===========================================================================
Sunset.Epure = Sunset.Epure or {}
local E = Sunset.Epure

E.cTexte  = Color(238, 240, 255)
E.cGris   = Color(204, 209, 232)   -- textes secondaires (plus clair qu'un gris de boite : il n'y a plus de fond)
E.cAmbre  = Color(255, 177, 85)
E.cOrange = Color(255, 122, 72)
E.cRouge  = Color(255, 93, 108)
E.cVert   = Color(46, 230, 168)
E.cBleu   = Color(77, 181, 255)
E.cOr     = Color(255, 213, 138)

-- Pixels pour un ecran de 1920 de large, arrondis
function E.U(v) return math.Round(v / 1920 * ScrW()) end
local U = E.U

function E.Largeur(sTexte, sPolice)
    surface.SetFont(sPolice)
    return surface.GetTextSize(sTexte)
end

-- Texte sans fond : contour fin (4 passes), ombre, puis le texte. Renvoie largeur, hauteur.
-- ax : gauche par defaut ; ay : centre par defaut (TEXT_ALIGN_TOP / TEXT_ALIGN_BOTTOM sinon).
-- fAlpha (0 a 1) : pour les fondus.
function E.Texte(sTexte, sPolice, x, y, c, ax, ay, fAlpha)
    fAlpha = fAlpha or 1
    surface.SetFont(sPolice)
    local tw, th = surface.GetTextSize(sTexte)
    if ax == TEXT_ALIGN_CENTER then x = x - tw / 2 elseif ax == TEXT_ALIGN_RIGHT then x = x - tw end
    if ay == TEXT_ALIGN_BOTTOM then y = y - th elseif ay ~= TEXT_ALIGN_TOP then y = y - th / 2 end
    x, y = math.ceil(x), math.ceil(y)
    local o1, o2 = math.max(1, U(1)), math.max(1, U(2))
    surface.SetTextColor(0, 0, 0, 160 * fAlpha)
    surface.SetTextPos(x - o1, y) surface.DrawText(sTexte)
    surface.SetTextPos(x + o1, y) surface.DrawText(sTexte)
    surface.SetTextPos(x, y - o1) surface.DrawText(sTexte)
    surface.SetTextPos(x, y + o1) surface.DrawText(sTexte)
    surface.SetTextColor(0, 0, 0, 215 * fAlpha)
    surface.SetTextPos(x + o1, y + o2) surface.DrawText(sTexte)
    surface.SetTextColor(c.r, c.g, c.b, (c.a or 255) * fAlpha)
    surface.SetTextPos(x, y) surface.DrawText(sTexte)
    return tw, th
end

-- Trait de couleur debout (piste sombre dessous) ; renvoie sa largeur
function E.Trait(x, y, h, c, fAlpha)
    fAlpha = fAlpha or 1
    local w = math.max(3, U(3))
    x, y, h = math.Round(x), math.Round(y), math.Round(h)
    surface.SetDrawColor(0, 0, 0, 150 * fAlpha)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(c.r, c.g, c.b, 255 * fAlpha)
    surface.DrawRect(x, y, w, h)
    return w
end

-- Barre fine : piste sombre, remplissage f (0 a 1) de la couleur c
function E.Barre(x, y, w, h, f, c, fAlpha)
    fAlpha = fAlpha or 1
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    surface.SetDrawColor(0, 0, 0, 170 * fAlpha)
    surface.DrawRect(x - 1, y - 1, w + 2, h + 2)
    local wPlein = math.Round(w * math.Clamp(f, 0, 1))
    if wPlein > 0 then
        surface.SetDrawColor(c.r, c.g, c.b, 255 * fAlpha)
        surface.DrawRect(x, y, wPlein, h)
    end
end

-- Touche du clavier (son petit fond), centree en hauteur sur cy ; renvoie sa largeur.
-- iTaille : taille du texte (15 par defaut).
local cToucheOmbre, cToucheBord, cToucheFond, cToucheTexte = Color(0, 0, 0, 120), Color(255, 255, 255, 30), Color(32, 37, 66), Color(238, 240, 255)
function E.LargeurTouche(sTexte, iTaille)
    iTaille = iTaille or 15
    return math.max((E.Largeur(sTexte, Sunset:CreateFont("Bold", iTaille))) + U(iTaille * 0.9), U(iTaille * 1.85))
end

function E.Touche(x, cy, sTexte, iTaille, fAlpha)
    iTaille, fAlpha = iTaille or 15, fAlpha or 1
    local w, h = E.LargeurTouche(sTexte, iTaille), U(iTaille * 1.75)
    local r = math.max(3, U(iTaille * 0.4))
    x = math.Round(x)
    local y = math.Round(cy - h / 2)
    cToucheOmbre.a, cToucheBord.a, cToucheFond.a, cToucheTexte.a = 120 * fAlpha, 30 * fAlpha, 255 * fAlpha, 255 * fAlpha
    draw.RoundedBox(r, x, y + math.max(1, U(2)), w, h, cToucheOmbre)
    draw.RoundedBox(r, x, y, w, h, cToucheBord)
    draw.RoundedBox(math.max(2, r - 1), x + 1, y + 1, w - 2, h - 3, cToucheFond)
    draw.SimpleText(sTexte, Sunset:CreateFont("Bold", iTaille), x + w / 2, y + (h - 2) / 2, cToucheTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return w
end

-- Image (icone) avec son ombre ; c = teinte (blanc par defaut)
function E.Image(mat, x, y, w, h, c, fAlpha)
    fAlpha = fAlpha or 1
    x, y = math.Round(x), math.Round(y)
    surface.SetMaterial(mat)
    surface.SetDrawColor(0, 0, 0, 150 * fAlpha)
    surface.DrawTexturedRect(x + math.max(1, U(1)), y + math.max(1, U(2)), w, h)
    if c then surface.SetDrawColor(c.r, c.g, c.b, (c.a or 255) * fAlpha) else surface.SetDrawColor(255, 255, 255, 255 * fAlpha) end
    surface.DrawTexturedRect(x, y, w, h)
end

-- Empilement : plusieurs addons affichent au meme endroit de l'ecran. Chacun
-- annonce sa hauteur a chaque image et recoit sa place ; ils se rangent par
-- ordre sans se chevaucher (un element absent ne prend pas de place).
--   zone "hg" : haut gauche, vers le bas   (x = E.U(25))
--   zone "hc" : haut centre, vers le bas   (sous la barre du haut du HUD)
--   zone "bc" : bas centre, vers le haut
--   zone "bd" : bas droite, vers le haut   (au-dessus des munitions ; bord droit = ScrW() - E.U(20))
-- Renvoie le y du haut de l'emplacement.
--   hg : 1 rappel des touches, 2 radio, 3 annonce de famille, 4 territoire,
--        5 recapitulatif du metier (journaliste, pompier, taxi, livreur, peche, cuisine),
--        6 journal en main, 9 notifications
--   hc : 1 annonce du serveur, 2 giveaway, 3 appel, 4 notifs du telephone, 5 braquage (police),
--        6 alerte de metier (pompier, taxi), 7 consigne de la peche
--   bc : 1 grade, 2 conteneur, 3 braquage, 4 examen du PPA, 5 mains du cuisinier
--   bd : 1 safezone, 2 poison
local tPiles = { hg = {}, hc = {}, bc = {}, bd = {} }

local function HautCentre()
    local y = math.floor(ScrH() * 0.075)
    if SHUD and SHUD.GetWantedHUDBottom then
        local bOk, iBas = pcall(SHUD.GetWantedHUDBottom, SHUD, LocalPlayer())
        if bOk and isnumber(iBas) and iBas > 0 then y = math.max(y, math.floor(iBas + ScrH() * 0.012)) end
    end
    return y
end

function E.Pile(sZone, sCle, iOrdre, h)
    local tZone = tPiles[sZone]
    local n = FrameNumber()
    local t = tZone[sCle]
    if not t then t = {} tZone[sCle] = t end
    t.o, t.h, t.f = iOrdre, h, n

    local iEcart, iPris = U(10), 0
    for _, v in pairs(tZone) do
        if v ~= t and v.o < iOrdre and n - v.f <= 1 then iPris = iPris + v.h + iEcart end
    end

    if sZone == "bc" then return ScrH() - U(35) - iPris - h end
    if sZone == "bd" then
        -- opti_sunset_hud publie la place des munitions a chaque image (SunsetHUDMunitions)
        local M = SunsetHUDMunitions
        local iBas = (M and M.frame and n - M.frame <= 2) and (M.haut - U(10)) or (ScrH() - U(20))
        return iBas - iPris - h
    end
    if sZone == "hc" then return HautCentre() + iPris end
    return U(17) + iPris
end

-- Action en cours (peche, reparation, controle d'un point de ronde...) : un titre,
-- sa valeur en couleur et une barre fine, juste sous le viseur. Renvoie le y du bas
-- (pour ajouter une consigne dessous).
function E.Action(sTitre, sValeur, f, c)
    c = c or E.cAmbre
    local sPolice = Sunset:CreateFont("Bold", 16)
    local w1 = E.Largeur(sTitre, sPolice)
    local w2 = sValeur and ((E.Largeur(sValeur, sPolice)) + U(8)) or 0
    local cy = math.floor(ScrH() * 0.62)
    local x = math.Round((ScrW() - w1 - w2) / 2)
    E.Texte(sTitre, sPolice, x, cy, E.cTexte)
    if sValeur then E.Texte(sValeur, sPolice, x + w1 + U(8), cy, c) end
    local bw, bh = U(240), math.max(3, U(4))
    E.Barre((ScrW() - bw) / 2, cy + U(15), bw, bh, f, c)
    return cy + U(15) + bh
end
]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "Sunset:Library:OnScreenSizeChanged", function()

    Sunset.ScrW = ScrW()
    Sunset.ScrH = ScrH()

    Sunset.tRegistedFonts = {}
    Sunset.tRegisteredDics = {}

    hook.Call("Sunset:Library:OnScreenSizeChanged")

end)

-- Touches gérées par les menus Sunset:GTAMenu (F6, F7)
local tMenuKeys = {
    [KEY_UP] = true, [KEY_DOWN] = true, [KEY_LEFT] = true, [KEY_RIGHT] = true,
    [KEY_ENTER] = true, [KEY_PAD_ENTER] = true, [KEY_BACKSPACE] = true,
}

hook.Add("PlayerButtonDown", "Sunset:Library:PlayerButtonDown", function(pPlayer, iButton)

    if not IsFirstTimePredicted() then return end

    if IsValid(pPlayer) and iButton == KEY_F8 then
        RunConsoleCommand("simple_thirdperson_enable_toggle")
    end

    if not IsValid(Sunset.vGTAMenu) then return end
    if not tMenuKeys[iButton] then return end

    -- Pas pendant qu'on tape dans la console ou dans une case de texte
    -- (recherche de joueur du menu staff)
    if gui.IsConsoleVisible() then return end
    local vFocus = vgui.GetKeyboardFocus()
    if IsValid(vFocus) and vFocus:GetClassName() == "TextEntry" then return end

    local vFrame = Sunset.vGTAMenu

    if iButton == KEY_BACKSPACE then

        -- Pages empilées (OpenPage) : on revient à la page d'avant
        if vFrame.tCurPage then
            return vFrame:Back()
        end

        if vFrame.iSelectedOnglet == 0 then
            return vFrame:CustomRemove()
        end

        if isfunction(vFrame.fcPreviousOnglet) then
            vFrame.fcPreviousOnglet(vFrame)
        end

    elseif iButton == KEY_UP then

        vFrame:MoveSelection(-1)

    elseif iButton == KEY_DOWN then

        vFrame:MoveSelection(1)

    elseif iButton == KEY_LEFT or iButton == KEY_RIGHT then

        local vContentPanel = vFrame.tContentsPanel[vFrame.iSelected]
        if IsValid(vContentPanel) and isfunction(vContentPanel.fcLeftRight) then
            vContentPanel.fcLeftRight(vContentPanel, vFrame, iButton == KEY_RIGHT and 1 or -1)
        end

    elseif iButton == KEY_ENTER or iButton == KEY_PAD_ENTER then

        local vContentPanel = vFrame.tContentsPanel[vFrame.iSelected]
        if not IsValid(vContentPanel) or vContentPanel.bIsCategory then return end

        if isfunction(vContentPanel.fcActionPanel) then

            vContentPanel.fcActionPanel(vContentPanel, vFrame)

            -- Menus à l'ancienne (menu staff) : après une action, Effacer
            -- appelle la page précédente au lieu de fermer
            if not vContentPanel.tRow and IsValid(vFrame) and not vFrame.tCurPage then
                vFrame.iSelectedOnglet = 1
            end

        end

    end

end)

-- Menu ouvert : les flèches, Entrée et Effacer ne font pas bouger le joueur
-- (seulement à l'appui : un relâchement passe toujours, sinon une touche
-- restée enfoncée avant l'ouverture du menu resterait bloquée)
hook.Add("PlayerBindPress", "Sunset:GTAMenu:Touches", function(pPlayer, sBind, bPressed, iCode)
    if not bPressed or not iCode then return end
    if not IsValid(Sunset.vGTAMenu) then return end
    if tMenuKeys[iCode] then return true end
end)
]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/client/cl_sui.lua",[=[
--[[---------------------------------------------------------------------------
    Sunset UI - kit des menus en Lua pur (clients 32 bits)

    POURQUOI
    En 32 bits, GMod plafonne a ~4 Go d'espace memoire, deja presque rempli
    par le contenu du serveur. Chaque menu DHTML lance un navigateur Chromium
    plein ecran : a l'ouverture l'allocation echoue -> freeze puis crash.
    Les menus gardent leur version HTML en 64 bits et basculent sur une
    version Lua (VGUI + surface) en 32 bits.

    INTERRUPTEUR
        SunsetUI.UseLua()   true si le menu doit etre rendu en Lua
        convar client "sunset_ui_lua" :
            0 = auto (Lua en 32 bits, HTML en 64 bits)
            1 = toujours Lua (pour tester depuis un client 64 bits)
            2 = toujours HTML

    POLICES
    Tout passe par Sunset:CreateFont (Montserrat, jeu latin) avec des tailles
    arrondies sur une echelle fixe : les menus partagent les polices du HUD,
    l'atlas de glyphes ne grossit presque pas (cf. aaa_sunset_fontopti).

    UNITES
    SunsetUI.R(n) = n "rem" du CSS d'origine (1rem = min(ScrH/52, ScrW/82)),
    pour reprendre telles quelles les dimensions des maquettes HTML.

    ICONES
    PNG blancs 64x64 dans materials/sunset_ui/icons (meme jeu que les SVG
    des menus HTML), generes par tools/sunset_ui_icons/gen_icons.py.
---------------------------------------------------------------------------]]

SunsetUI = SunsetUI or {}
local SUI = SunsetUI

-- ---------------------------------------------------------------------------
-- Interrupteur HTML / Lua
-- ---------------------------------------------------------------------------
local cvMode = CreateClientConVar("sunset_ui_lua", "0", true, false,
    "Menus Sunset : 0 = auto (Lua en 32 bits), 1 = toujours Lua, 2 = toujours HTML", 0, 2)

function SUI.UseLua()
    local iMode = cvMode:GetInt()
    if iMode == 1 then return true end
    if iMode == 2 then return false end
    return not (jit and jit.arch == "x64")
end

function Sunset:UseLuaUI()
    return SUI.UseLua()
end

-- ---------------------------------------------------------------------------
-- Palette (tokens du CSS des menus HTML)
-- Les variantes "O" sont pre-melangees sur le fond de fenetre (opaques) :
-- pas de superposition de transparences, pas de stencil pour les lisérés.
-- ---------------------------------------------------------------------------
SUI.Col = {
    Bg0     = Color(10, 13, 28),
    Bg1     = Color(15, 19, 38),
    Bg2     = Color(21, 26, 51),

    WinTop  = Color(20, 26, 54),          -- #141a36
    WinBot  = Color(14, 16, 36),          -- #0d1024 / #120f22
    Side    = Color(11, 13, 30),          -- barre latérale (rgba(7,9,20,.55) sur la fenêtre)
    Modal   = Color(25, 30, 64),          -- popups (#1d2348 -> #131734)
    ModalB  = Color(19, 23, 52),

    -- Translucides (sur le monde 3D / fonds variables)
    Card    = Color(255, 255, 255, 9),
    Card2   = Color(255, 255, 255, 18),
    Stroke  = Color(255, 255, 255, 20),
    Stroke2 = Color(255, 255, 255, 41),

    -- Opaques pré-mélangées sur la fenêtre
    CardO   = Color(24, 27, 50),          -- --card
    Card2O  = Color(33, 36, 57),          -- --card2
    RowO    = Color(26, 29, 51),          -- rgba(255,255,255,.04)
    HoverO  = Color(34, 37, 58),          -- rgba(255,255,255,.075)
    StrokeO = Color(35, 38, 59),          -- --stroke
    Stroke2O = Color(54, 57, 76),         -- --stroke2

    Txt     = Color(238, 240, 255),
    Muted   = Color(154, 160, 195),
    Muted2  = Color(110, 116, 148),

    Acc1    = Color(255, 177, 85),        -- orange
    Acc2    = Color(255, 122, 72),        -- corail
    Acc3    = Color(255, 77, 109),        -- rose

    Green   = Color(46, 230, 168),
    Red     = Color(255, 93, 108),
    Gold    = Color(255, 194, 75),
    Silver  = Color(201, 212, 239),
    Bronze  = Color(226, 154, 99),

    Dim     = Color(5, 7, 16, 215),       -- fond assombri derrière un menu
    ModalDim = Color(5, 8, 18, 160),      -- fond derrière un popup interne
    Scroll  = Color(255, 255, 255, 30),
    ScrollH = Color(255, 255, 255, 64),
    White   = Color(255, 255, 255),
    Black   = Color(0, 0, 0),
}
local C = SUI.Col

-- Couleur avec alpha (cache indexé par la valeur RGBA : marche aussi avec
-- une couleur tampon qui change, ex. LerpColor ; taille plafonnée)
local tAlphaCache, iAlphaCount = {}, 0
function SUI.Alpha(c, a)
    a = math.Clamp(math.Round(a), 0, 255)
    local k = ((math.floor(c.r) * 256 + math.floor(c.g)) * 256 + math.floor(c.b)) * 256 + a
    local r = tAlphaCache[k]
    if not r then
        if iAlphaCount >= 4096 then tAlphaCache, iAlphaCount = {}, 0 end
        r = Color(c.r, c.g, c.b, a)
        tAlphaCache[k] = r
        iAlphaCount = iAlphaCount + 1
    end
    return r
end

-- Interpolation de couleur dans une couleur tampon (pas d'allocation)
function SUI.LerpColor(f, a, b, out)
    out = out or Color(0, 0, 0)
    out.r = a.r + (b.r - a.r) * f
    out.g = a.g + (b.g - a.g) * f
    out.b = a.b + (b.b - a.b) * f
    out.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * f
    return out
end

-- Couleur stable dérivée d'un texte (fond des avatars par initiales)
function SUI.HashColor(s, fSat, fVal)
    s = tostring(s or "?")
    local h = 0
    for i = 1, #s do h = (h * 31 + s:byte(i)) % 360 end
    return HSVToColor(h, fSat or 0.65, fVal or 0.75)
end

-- Majuscules UTF-8 : string.upper ne touche pas aux lettres accentuées
-- ("Légal" -> "LéGAL"). Équivalent du text-transform:uppercase du CSS.
local tUpperAccents = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È",
    ["ê"] = "Ê", ["ë"] = "Ë", ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
    ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["æ"] = "Æ", -- œ / ÿ : majuscules hors Latin-1, laissées telles quelles
}
local tUpperCache = {}
function SUI.Upper(s)
    s = tostring(s or "")
    local sOut = tUpperCache[s]
    if sOut then return sOut end
    sOut = string.upper(s):gsub("[\195\197][\128-\191]", tUpperAccents)
    if table.Count(tUpperCache) > 256 then tUpperCache = {} end
    tUpperCache[s] = sOut
    return sOut
end

function SUI.Initials(s)
    s = string.Trim(tostring(s or "?"))
    local a, b = s:match("^(%S)%S*%s+(%S)")
    if a then return (a .. b):upper() end
    return (s:sub(1, 1) ~= "" and s:sub(1, 1) or "?"):upper()
end

-- ---------------------------------------------------------------------------
-- Unités
-- ---------------------------------------------------------------------------
local fRemPx, fScale = 20, 1

local function updateUnits()
    fRemPx = math.min(ScrH() / 52, ScrW() / 82)
    fScale = math.min(ScrW() / 1920, ScrH() / 1080)
end
updateUnits()

-- n rem du CSS -> pixels écran
function SUI.R(n)
    return math.Round(n * fRemPx)
end

-- pixels d'une maquette 1920x1080 -> pixels écran
function SUI.S(n)
    return math.Round(n * fScale)
end

-- ---------------------------------------------------------------------------
-- Polices : poids "Medium" | "SemiBold" | "Bold", taille en rem.
-- La taille est ramenée sur une échelle fixe pour réutiliser les polices
-- déjà créées par les autres addons Sunset (Sunset:CreateFont).
-- ---------------------------------------------------------------------------
local tSizes = { 12, 13, 14, 15, 16, 18, 20, 22, 24, 26, 30, 34, 40, 48, 60 }
local tFontCache = {}

local function snapSize(fNominal)
    local iBest, fBestDiff = tSizes[1], math.huge
    for _, i in ipairs(tSizes) do
        local f = math.abs(i - fNominal)
        if f < fBestDiff then iBest, fBestDiff = i, f end
    end
    return iBest
end

function SUI.Font(sWeight, fRem)
    local tW = tFontCache[sWeight]
    if not tW then tW = {} tFontCache[sWeight] = tW end
    local sFont = tW[fRem]
    if sFont then return sFont end

    -- Sunset:CreateFont multiplie la taille par ScrW/1920 : on vise des pixels réels
    local fPixels = fRem * fRemPx
    local iNominal = snapSize(fPixels * 1920 / ScrW())

    sFont = Sunset:CreateFont(sWeight, iNominal) or "DermaDefault"
    tW[fRem] = sFont
    return sFont
end

-- ---------------------------------------------------------------------------
-- Icônes
-- ---------------------------------------------------------------------------
local tIconMats = {}
local GLYPH_RATIO = 64 / 56 -- le PNG a une marge (cf. gen_icons.py)

function SUI.IconMat(sName)
    if not sName then return end
    local m = tIconMats[sName]
    if m == nil then
        m = Material("sunset_ui/icons/" .. string.lower(sName) .. ".png", "smooth mips")
        if m:IsError() then m = false end
        tIconMats[sName] = m
    end
    return m or nil
end

-- Dessine l'icône dans le carré (x, y, iSize)
function SUI.DrawIcon(sName, x, y, iSize, cColor)
    local m = SUI.IconMat(sName)
    if not m then return end
    local fFull = iSize * GLYPH_RATIO
    local fOff = (fFull - iSize) / 2
    surface.SetMaterial(m)
    surface.SetDrawColor(cColor or C.Txt)
    surface.DrawTexturedRect(x - fOff, y - fOff, fFull, fFull)
end

-- Variante centrée sur (cx, cy)
function SUI.DrawIconC(sName, cx, cy, iSize, cColor)
    SUI.DrawIcon(sName, cx - iSize / 2, cy - iSize / 2, iSize, cColor)
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
-- Sens vérifié dans les VTF du jeu (garrysmod_dir.vpk)
local mGradL = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local mGradR = Material("vgui/gradient-r") -- opaque à droite -> transparent à gauche
local mGradU = Material("vgui/gradient-u") -- opaque en haut  -> transparent en bas
local mGradD = Material("vgui/gradient-d") -- opaque en bas   -> transparent en haut

SUI.Mat = { GradR = mGradR, GradL = mGradL, GradD = mGradD, GradU = mGradU }

function SUI.Box(r, x, y, w, h, c)
    draw.RoundedBox(r, x, y, w, h, c)
end

-- Boîte opaque avec liseré 1px (fond opaque obligatoire)
function SUI.BoxStroke(r, x, y, w, h, cFill, cStroke, iThick)
    iThick = iThick or 1
    draw.RoundedBox(r, x, y, w, h, cStroke)
    draw.RoundedBox(math.max(r - iThick, 0), x + iThick, y + iThick, w - iThick * 2, h - iThick * 2, cFill)
end

-- Stencil sans closure (mêmes réglages que Sunset:DrawStencilMask) :
-- appelé à chaque frame par les boutons, on n'alloue rien.
--   StencilMask(bInvert) -> dessin du masque -> StencilDraw(bInvert) -> rendu -> StencilEnd()
local function StencilMask(bInvert)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(bInvert and STENCILOPERATION_REPLACE or STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
end

local function StencilDraw(bInvert)
    -- KEEP : sinon le premier dessin réécrit le stencil hors masque et les
    -- couches suivantes ne sont plus découpées
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(bInvert and 0 or 1)
end

-- Masque arrondi en polygone : draw.RoundedBox écrit le carré entier de ses
-- coins dans le stencil (pas de test d'alpha). Table de sommets réutilisée.
local iSeg = 8
local tCos, tSin = {}, {}
for i = 0, iSeg do
    local a = (i / iSeg) * math.pi / 2
    tCos[i], tSin[i] = math.cos(a), math.sin(a)
end
local tPoly, iPolyN = {}, 0

local function PolyAdd(px, py)
    iPolyN = iPolyN + 1
    local v = tPoly[iPolyN]
    if not v then v = {} tPoly[iPolyN] = v end
    v.x, v.y = px, py
end

-- iQuarter : 0 = haut-gauche, 1 = haut-droit, 2 = bas-droit, 3 = bas-gauche
local function PolyCorner(cx, cy, r, iQuarter)
    for i = 0, iSeg do
        local c, sn = tCos[i], tSin[i]
        if iQuarter == 0 then PolyAdd(cx - c * r, cy - sn * r)
        elseif iQuarter == 1 then PolyAdd(cx + sn * r, cy - c * r)
        elseif iQuarter == 2 then PolyAdd(cx + c * r, cy + sn * r)
        else PolyAdd(cx - sn * r, cy + c * r) end
    end
end

local function MaskRounded(r, x, y, w, h, tl, tr, bl, br)
    r = math.max(0, math.min(r, w / 2, h / 2))
    iPolyN = 0
    if tl ~= false and r > 0 then PolyCorner(x + r, y + r, r, 0) else PolyAdd(x, y) end
    if tr ~= false and r > 0 then PolyCorner(x + w - r, y + r, r, 1) else PolyAdd(x + w, y) end
    if br ~= false and r > 0 then PolyCorner(x + w - r, y + h - r, r, 2) else PolyAdd(x + w, y + h) end
    if bl ~= false and r > 0 then PolyCorner(x + r, y + h - r, r, 3) else PolyAdd(x, y + h) end
    for i = #tPoly, iPolyN + 1, -1 do tPoly[i] = nil end
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(tPoly)
end

local function StencilEnd()
    render.SetStencilEnable(false)
    render.ClearStencil()
end

-- Découpe arrondie réutilisable (sans closure) :
--   SUI.ClipBegin(r, x, y, w, h) ... dessins découpés ... SUI.ClipEnd()
function SUI.ClipBegin(r, x, y, w, h, tl, tr, bl, br)
    StencilMask(false)
    MaskRounded(r, x, y, w, h, tl, tr, bl, br)
    StencilDraw(false)
end
SUI.ClipEnd = StencilEnd

-- Liseré seul (anneau via stencil) : pour les fonds translucides
function SUI.Outline(r, x, y, w, h, c, iThick)
    iThick = iThick or 1
    StencilMask(true)
    MaskRounded(math.max(r - iThick, 0), x + iThick, y + iThick, w - iThick * 2, h - iThick * 2)
    StencilDraw(true)
    draw.RoundedBox(r, x, y, w, h, c)
    StencilEnd()
end

-- Dégradé horizontal arrondi (base cMid, teinte cLeft/cRight aux bords)
function SUI.Gradient(r, x, y, w, h, cMid, cLeft, cRight, tCorners)
    if w <= 0 or h <= 0 then return end
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    local tl, tr, bl, br = true, true, true, true
    if tCorners then tl, tr, bl, br = tCorners[1], tCorners[2], tCorners[3], tCorners[4] end

    StencilMask(false)
    MaskRounded(r, x, y, w, h, tl, tr, bl, br)
    StencilDraw(false)
    surface.SetDrawColor(cMid)
    surface.DrawRect(x, y, w, h)
    if cLeft then
        surface.SetMaterial(mGradL)
        surface.SetDrawColor(cLeft)
        surface.DrawTexturedRect(x, y, w, h)
    end
    if cRight then
        surface.SetMaterial(mGradR)
        surface.SetDrawColor(cRight)
        surface.DrawTexturedRect(x, y, w, h)
    end
    StencilEnd()
end

-- Dégradé vertical arrondi (haut cTop -> bas cBot)
function SUI.GradientV(r, x, y, w, h, cTop, cBot, tCorners)
    if w <= 0 or h <= 0 then return end
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    local tl, tr, bl, br = true, true, true, true
    if tCorners then tl, tr, bl, br = tCorners[1], tCorners[2], tCorners[3], tCorners[4] end

    StencilMask(false)
    MaskRounded(r, x, y, w, h, tl, tr, bl, br)
    StencilDraw(false)
    surface.SetDrawColor(cBot)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradU)
    surface.SetDrawColor(cTop)
    surface.DrawTexturedRect(x, y, w, h)
    StencilEnd()
end

-- Dégradé d'accent des menus (orange -> corail -> rose)
function SUI.Accent(r, x, y, w, h, tCorners, iAlpha)
    if iAlpha and iAlpha < 255 then
        SUI.Gradient(r, x, y, w, h, SUI.Alpha(C.Acc2, iAlpha), SUI.Alpha(C.Acc1, iAlpha), SUI.Alpha(C.Acc3, iAlpha), tCorners)
        return
    end
    SUI.Gradient(r, x, y, w, h, C.Acc2, C.Acc1, C.Acc3, tCorners)
end

-- Ombre douce bon marché (quelques boîtes translucides)
local tShadowCols = { Color(0, 0, 0, 22), Color(0, 0, 0, 16), Color(0, 0, 0, 10), Color(0, 0, 0, 6) }
function SUI.Shadow(r, x, y, w, h, iSpread)
    iSpread = iSpread or SUI.R(0.35)
    for i = 1, 4 do
        local e = math.Round(iSpread * i / 2)
        draw.RoundedBox(r + e, x - e, y - e + iSpread, w + e * 2, h + e * 2, tShadowCols[i])
    end
end

-- Fond de fenêtre (dégradé vertical + liseré), opaque
function SUI.DrawWindow(r, x, y, w, h)
    draw.RoundedBox(r, x, y, w, h, C.StrokeO)
    SUI.GradientV(math.max(r - 1, 0), x + 1, y + 1, w - 2, h - 2, C.WinTop, C.WinBot)
end

function SUI.Disc(cx, cy, iRadius, c)
    Sunset:DrawDisc(cx, cy, iRadius, nil, c)
end

-- ---------------------------------------------------------------------------
-- Texte
-- ---------------------------------------------------------------------------
function SUI.Text(s, sFont, x, y, c, iAlignX, iAlignY)
    return draw.SimpleText(s, sFont, x, y, c, iAlignX or TEXT_ALIGN_LEFT, iAlignY or TEXT_ALIGN_TOP)
end

function SUI.TextSize(s, sFont)
    surface.SetFont(sFont)
    return surface.GetTextSize(s)
end

-- Texte tronqué avec "..." (résultat mis en cache par police / largeur)
local tEllipsis = {}
function SUI.Ellipsis(s, sFont, iMaxW)
    s = tostring(s or "")
    local tF = tEllipsis[sFont]
    if not tF then tF = {} tEllipsis[sFont] = tF end
    local tE = tF[s]
    if tE and tE[1] == iMaxW then return tE[2] end

    surface.SetFont(sFont)
    local sOut = s
    if surface.GetTextSize(s) > iMaxW then
        local iLo, iHi = 0, #s
        while iLo < iHi do
            local iMid = math.ceil((iLo + iHi) / 2)
            if surface.GetTextSize(s:sub(1, iMid) .. "...") <= iMaxW then iLo = iMid else iHi = iMid - 1 end
        end
        -- ne coupe pas au milieu d'un caractère UTF-8
        while iLo > 0 and s:byte(iLo + 1) and s:byte(iLo + 1) >= 128 and s:byte(iLo + 1) < 192 do iLo = iLo - 1 end
        sOut = s:sub(1, iLo) .. "..."
    end

    if table.Count(tF) > 512 then tEllipsis[sFont] = {} tF = tEllipsis[sFont] end
    tF[s] = { iMaxW, sOut }
    return sOut
end

-- Découpe en lignes tenant dans iMaxW (gère les \n). Résultat en cache.
local tWrapCache = {}
function SUI.Wrap(s, sFont, iMaxW, iMaxLines)
    s = tostring(s or "")
    local sKey = sFont .. "\1" .. iMaxW .. "\1" .. (iMaxLines or 0) .. "\1" .. s
    local tCached = tWrapCache[sKey]
    if tCached then return tCached end

    surface.SetFont(sFont)
    local tLines = {}
    for _, sPara in ipairs(string.Explode("\n", s)) do
        local sCur = ""
        for _, sWord in ipairs(string.Explode(" ", sPara)) do
            local sTry = (sCur == "") and sWord or (sCur .. " " .. sWord)
            if sCur ~= "" and surface.GetTextSize(sTry) > iMaxW then
                tLines[#tLines + 1] = sCur
                sCur = sWord
            else
                sCur = sTry
            end
        end
        tLines[#tLines + 1] = sCur
    end

    if iMaxLines and #tLines > iMaxLines then
        local sLast = tLines[iMaxLines]
        for i = #tLines, iMaxLines, -1 do tLines[i] = nil end
        tLines[iMaxLines] = SUI.Ellipsis(sLast .. " ...", sFont, iMaxW)
    end

    if table.Count(tWrapCache) > 256 then tWrapCache = {} end
    tWrapCache[sKey] = tLines
    return tLines
end

-- Dessine des lignes (renvoie la hauteur totale)
function SUI.DrawLines(tLines, sFont, x, y, c, iAlignX, fLineH)
    surface.SetFont(sFont)
    local _, iH = surface.GetTextSize("Ag")
    local iStep = math.Round(iH * (fLineH or 1.15))
    for i, sLine in ipairs(tLines) do
        draw.SimpleText(sLine, sFont, x, y + (i - 1) * iStep, c, iAlignX or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return #tLines * iStep
end

-- ---------------------------------------------------------------------------
-- Sons
-- ---------------------------------------------------------------------------
local tSounds = {
    click = "garrysmod/ui_click.wav",
    hover = "garrysmod/ui_hover.wav",
}

function SUI.Sound(sKey)
    local s = tSounds[sKey or "click"]
    if s then surface.PlaySound(s) end
end

-- ---------------------------------------------------------------------------
-- Animation : rapproche une valeur de sa cible (indépendant des FPS)
-- ---------------------------------------------------------------------------
function SUI.Approach(fCur, fTarget, fSpeed)
    local f = math.min(FrameTime() * (fSpeed or 12), 1)
    fCur = fCur + (fTarget - fCur) * f
    if math.abs(fTarget - fCur) < 0.002 then return fTarget end
    return fCur
end

-- ---------------------------------------------------------------------------
-- Images distantes (logos imgur, icônes de métiers...) -> Material
-- PNG / JPG uniquement. Fichier gardé dans data/sunset_ui/ (réutilisé aux
-- connexions suivantes), un seul téléchargement par URL et par session.
-- ---------------------------------------------------------------------------
local tWebMats, tWebPending = {}, {}

local function webFile(sUrl, sExt)
    return ("sunset_ui/%s.%s"):format(util.CRC(sUrl), sExt)
end

local function webResolve(sUrl, m)
    tWebMats[sUrl] = m or false
    local tCbs = tWebPending[sUrl]
    tWebPending[sUrl] = nil
    if not m or not tCbs then return end
    for _, fn in ipairs(tCbs) do ProtectedCall(function() fn(m) end) end
end

-- Renvoie le Material s'il est prêt, sinon lance le téléchargement et
-- appelle fnCallback(mat) quand il arrive. nil = indisponible.
function SUI.WebMaterial(sUrl, fnCallback)
    if not isstring(sUrl) then return end

    -- Image du jeu référencée façon HTML : asset://garrysmod/materials/<chemin>
    local sAsset = sUrl:match("^asset://garrysmod/materials/(.+)$")
    if sAsset then
        local m = tWebMats[sUrl]
        if m == nil then
            m = Material(sAsset, "smooth mips")
            if m:IsError() then m = false end
            tWebMats[sUrl] = m
        end
        if m and fnCallback then fnCallback(m) end
        return m or nil
    end

    if not sUrl:find("^https?://") then return end

    local m = tWebMats[sUrl]
    if m then
        if fnCallback then fnCallback(m) end
        return m
    end
    if m == false then return end

    if tWebPending[sUrl] then
        if fnCallback then table.insert(tWebPending[sUrl], fnCallback) end
        return
    end

    -- Déjà téléchargé lors d'une session précédente
    for _, sExt in ipairs({ "png", "jpg" }) do
        local sFile = webFile(sUrl, sExt)
        if file.Exists(sFile, "DATA") then
            local mat = Material("../data/" .. sFile, "smooth mips")
            if not mat:IsError() then
                tWebMats[sUrl] = mat
                if fnCallback then fnCallback(mat) end
                return mat
            end
        end
    end

    tWebPending[sUrl] = fnCallback and { fnCallback } or {}

    http.Fetch(sUrl, function(sBody, _, _, iCode)
        if (iCode and iCode ~= 200) or not isstring(sBody) or #sBody < 8 then return webResolve(sUrl, nil) end

        local sExt
        if sBody:sub(1, 4) == "\137PNG" then sExt = "png"
        elseif sBody:sub(1, 2) == "\255\216" then sExt = "jpg" end
        if not sExt then return webResolve(sUrl, nil) end

        if not file.IsDir("sunset_ui", "DATA") then file.CreateDir("sunset_ui") end
        local sFile = webFile(sUrl, sExt)
        file.Write(sFile, sBody)

        local mat = Material("../data/" .. sFile, "smooth mips")
        webResolve(sUrl, (not mat:IsError()) and mat or nil)
    end, function()
        webResolve(sUrl, nil)
    end)
end

-- Dessine un Material dans (x, y, w, h) en mode "contain" (ratio conservé)
function SUI.DrawMaterialContain(m, x, y, w, h, c)
    local tw, th = m:Width(), m:Height()
    if tw <= 0 or th <= 0 then return end
    local f = math.min(w / tw, h / th)
    local dw, dh = tw * f, th * f
    surface.SetMaterial(m)
    surface.SetDrawColor(c or color_white)
    surface.DrawTexturedRect(x + (w - dw) / 2, y + (h - dh) / 2, dw, dh)
end

-- Mode "cover" : remplit la zone, rogne le surplus (UV)
function SUI.DrawMaterialCover(m, x, y, w, h, c)
    local tw, th = m:Width(), m:Height()
    if tw <= 0 or th <= 0 or w <= 0 or h <= 0 then return end
    local fTex, fBox = tw / th, w / h
    local u0, v0, u1, v1 = 0, 0, 1, 1
    if fTex > fBox then
        local fCut = (1 - fBox / fTex) / 2
        u0, u1 = fCut, 1 - fCut
    else
        local fCut = (1 - fTex / fBox) / 2
        v0, v1 = fCut, 1 - fCut
    end
    surface.SetMaterial(m)
    surface.SetDrawColor(c or color_white)
    surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
end

-- ---------------------------------------------------------------------------
-- Menus ouverts : Échap ferme le dernier menu Lua au lieu d'ouvrir la pause
-- ---------------------------------------------------------------------------
SUI.tOpen = SUI.tOpen or {}

function SUI.PushMenu(v)
    table.insert(SUI.tOpen, v)
end

function SUI.PopMenu(v)
    for i = #SUI.tOpen, 1, -1 do
        if SUI.tOpen[i] == v then table.remove(SUI.tOpen, i) end
    end
end

-- Ferme le menu Lua du dessus. Renvoie true si Échap a été "consommé"
-- (menu fermé, ou menu verrouillé qui bloque la pause).
-- Appelé aussi par le menu Échap Sunset avant de s'ouvrir : l'ordre des
-- hooks OnPauseMenuShow n'est pas garanti.
function SUI.CloseTop()
    for i = #SUI.tOpen, 1, -1 do
        local v = SUI.tOpen[i]
        if not IsValid(v) or v.bClosing then
            table.remove(SUI.tOpen, i)
        else
            if v.bCloseOnEscape ~= false then v:Close() end
            return true
        end
    end
    return false
end

hook.Add("OnPauseMenuShow", "SunsetUI:EscapeCloses", function()
    if SUI.CloseTop() then return false end
end)

hook.Add("OnScreenSizeChanged", "SunsetUI:Units", function()
    updateUnits()
    tFontCache = {}
    tEllipsis = {}
    tWrapCache = {}
end)
]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/client/vgui/cl_cercleavatar.lua",[=[
local PANEL = {}

-- Initialize the panel
function PANEL:Init()
    
    self.vBase = vgui.Create("AvatarImage", self)
    self.vBase:Dock(FILL)
    self.vBase:SetPaintedManually(true)

end

-- Get the base avatar image
function PANEL:GetBase()
    return self.vBase
end

-- Set the player to get the avatar from
function PANEL:SetPlayer(pPlayer, iSize)
    self:GetBase():SetPlayer(pPlayer, iSize)
end

-- Set the steam ID to get the avatar from
function PANEL:SetSteamID(sID, iSize)
    self:GetBase():SetSteamID(sID, iSize)
end

-- Push the mask
function PANEL:PushMask(mask)

    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)

    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)

    mask(self)

    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)

end

-- Pop the mask
function PANEL:PopMask()

    render.SetStencilEnable(false)
    render.ClearStencil()

end

-- Draw the circle (SUNSET PERF 22/12/2026 : une seule fonction au lieu d'une neuve par image)
local function DrawCircle(self)

    draw.NoTexture()
    surface.SetDrawColor(color_white)
    surface.DrawPoly(self.tPoly)

end

-- Paint the circle mask for the avatar
function PANEL:Paint(w, h)

    -- Build the circle polygon only once per size instead of every frame (huge win when many avatars are shown)
    if not self.tPoly or self.iPolyW ~= w or self.iPolyH ~= h then

        self.tPoly = {}
        self.iPolyW, self.iPolyH = w, h

        local x, y = w / 2, h / 2
        for angPos = 1, 64 do -- 64 côtés : écart au cercle sous 0,15 pixel
            local rad = math.rad(angPos * 360 / 64)
            self.tPoly[angPos] = {
                x = x + math.cos(rad) * y,
                y = y + math.sin(rad) * y
            }
        end

    end

    self:PushMask(DrawCircle)

    self.vBase:PaintManual()
    self:PopMask()

end

vgui.Register("Sunset:CercleAvatar", PANEL)]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/client/vgui/cl_frame.lua",[=[
local PANEL = {}

-- Initialize the panel
function PANEL:Init()

    self.bAnimClose = false

    self.vHeader = self:Add("DPanel")
    self.vHeader:Dock(TOP)
    self.vHeader:SetTall(Sunset:RY(52))
    self.vHeader:SetText("")
    self.vHeader.Paint = function(pnl, w, h)

        local x, y = pnl:LocalToScreen(0, 0)

        if not SF5Menu.GlobalVars.bFPSActive then
            
            if not SHADOW.BeginShadow then shadow.Initialize() end
            if not SF5Menu.GlobalVars.bFPSActive then SHADOW:BeginShadow() end
                draw.RoundedBoxEx(8, x, y, w, h, Sunset:GetColor("blue_bg2"), true, true, false, false)
            if not SF5Menu.GlobalVars.bFPSActive then SHADOW:EndShadow(2, 1, 1, 255, 0, 0) end
            
        else
            draw.RoundedBoxEx(8, 0, 0, w, h, Sunset:GetColor("blue_bg2"), true, true, false, false)
        end

        if isfunction(self.CustomHeaderPaint) then
            self:CustomHeaderPaint(w, h)
        end

    end

    self.vHeader.vTitle = self.vHeader:Add("DLabel")
    self.vHeader.vTitle:Dock(LEFT)
    self.vHeader.vTitle:SetFont(Sunset:CreateFont("Bold", 25, 750))
    self.vHeader.vTitle:SetTextColor(color_white)
    self.vHeader.vTitle:SetTextInset(Sunset:RX(16), 0)

    -- Generate the close button on the frame
    self:GenerateCloseBut()

end

-- Custom remove the frame
function PANEL:CustomRemove()
    self:AlphaTo(0, 0.4, 0, function() self:Remove() end)
end

-- Custom Close the frame
PANEL.CustomClose = PANEL.CustomRemove

-- Set a title to the category
function PANEL:SetTitle(sText, sFont)

    sFont = sFont or nil

    self.vHeader.vTitle:SetText(sText)
    self.vHeader.vTitle:SizeToContents()

    if isstring(sFont) then
        self.vHeader.vTitle:SetFont(sFont)
    end

end

-- Change the color of the Header
function PANEL:SetHeaderColor(cColor)

    self.vHeader.Paint = function(pnl, w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, cColor, true, true, false, false)
    end

end

-- Change the color of the background
function PANEL:SetBackgroundColor(cColor)

    self.Paint = function(pnl, w, h)
        draw.RoundedBoxEx(8, 0, self.vHeader:GetTall(), w, h - self.vHeader:GetTall() - Sunset:RY(2), cColor, true, true, true, true)
    end

end

-- Active the animation opening
function PANEL:ActiveOpenAnim(bActive, iDuration)

    if bActive then
        self:SetAlpha(0)
        self:AlphaTo(255, iDuration or 0.4, 0)
    end

end

-- Active the animation closing
function PANEL:ActiveCloseAnim(bActive)
    self.bAnimClose = bActive
end

-- Generate a close button
function PANEL:GenerateCloseBut()

    if IsValid(self.vHeader.vClose) then return end

    self.vHeader.vClose = self.vHeader:Add("DButton")
    self.vHeader.vClose:SetSize(Sunset:RX(52), self.vHeader:GetTall())
    self.vHeader.vClose:Dock(RIGHT)
    self.vHeader.vClose:DockPadding(0, 0, RX(10), 0)
    self.vHeader.vClose:SetFont(Sunset:CreateFont("Bold", 26))
    self.vHeader.vClose:SetTextColor(color_white)
    self.vHeader.vClose:SetText("✕")
    self.vHeader.vClose:SetTextInset(0, 0)
    self.vHeader.vClose.Paint = nil
    self.vHeader.vClose.DoClick = function()

        if self.bAnimClose then

            self:AlphaTo(0, 0.4, 0, function()
                self:Remove()
            end)

        else            
            self:Remove()
        end

    end

end

-- Paint the background of the frame
function PANEL:Paint(w, h)

    local x, y = self:LocalToScreen(0, 0)
    
    if not SF5Menu.GlobalVars.bFPSActive then

        if not SHADOW.BeginShadow then shadow.Initialize() end
        if not SF5Menu.GlobalVars.bFPSActive then SHADOW:BeginShadow() end
            draw.RoundedBoxEx(8, x, y + self.vHeader:GetTall(), w, h - self.vHeader:GetTall() - Sunset:RY(2), Sunset:GetColor("blue_bg1"), false, false, true, true)
        if not SF5Menu.GlobalVars.bFPSActive then SHADOW:EndShadow(4, 1, 1, 255, 0, 0) end

    else
        draw.RoundedBoxEx(8, 0, self.vHeader:GetTall(), w, h - self.vHeader:GetTall() - Sunset:RY(2), Sunset:GetColor("blue_bg1"), false, false, true, true)
    end

    if isfunction(self.CustomPaint) then
        self:CustomPaint(w, h)
    end

end

-- Custom Paint
function PANEL:CustomPaint(w, h) end    

-- Custom Header Paint
function PANEL:CustomHeaderPaint(w, h) end

-- Show the close button or not
function PANEL:ShowCloseButton(bShow)

    if bShow then

        if IsValid(self.vHeader.vClose) then
            self.vHeader.vClose:Remove()
        end

    else
        self:GenerateCloseBut()
    end

end

-- Change the size of the header
function PANEL:ChangeHeaderSize(iSize)
    self.vHeader:SetTall(iSize)
    self.vHeader.vTitle:SizeToContents()
end

-- Register the frame as name "Sunset:Frame"
vgui.Register("Sunset:Frame", PANEL, "EditablePanel")]=])

