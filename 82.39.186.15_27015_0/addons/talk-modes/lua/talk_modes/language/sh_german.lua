-- oink.industries
-- lua source: addons/talk-modes/lua/talk_modes/language/sh_german.lua
--[[-------------------------------------------

    Talk Modes - whisper/talk/yell 

    Licensed to 76561198301234060
	Version: 1.1.1

	By: SaturdaysHeroes & Djuk
	Special thanks to CupCakeR

--]]-------------------------------------------s

local LANGUAGE = {}
LANGUAGE["General"] = "General"
LANGUAGE["Theme"] = "Theme"
LANGUAGE["Modes"] = "Modi"
LANGUAGE["Whisper"] = "Flüstern"
LANGUAGE["Whisper_Desc"] = "Wie weit hört man Flüstern?"
LANGUAGE["Yell"] = "Schreien"
LANGUAGE["Yell_Desc"] = "Wie weit hört man Schreien?"
LANGUAGE["Talk"] = "Sprechen"
LANGUAGE["Talk_Desc"] = "Wie weit hört man Sprechen?"
LANGUAGE["3D Voice"] = "3D Effekt"
LANGUAGE["3D Voice_Desc"] = "Soll der 3D Effekt aktiviert sein?"
LANGUAGE["Language"] = "Übersetzung"
LANGUAGE["Language_Desc"] = "Welche Übersetzung soll verwendet werden?"
LANGUAGE["Selection Key"] = "Auswahlmenü Keybind"
LANGUAGE["Selection Key_Desc"] = "Welcher Key soll das Auswahlmenü öffnen?"
LANGUAGE["Talking Dead"] = "Sprechende Tote"
LANGUAGE["Talking Dead_Desc"] = "Können tote Spieler sprechen?"
LANGUAGE["Selection Menu Position"] = "Position des Selektionsmenü"
LANGUAGE["Selection Menu Position_Desc"] = "Wo soll sich das Menü befinden?"
LANGUAGE["Save"] = "Speichern"
LANGUAGE["Reset"] = "Zurücksetzen"
LANGUAGE["Preview"] = "Vorschau"
LANGUAGE["PreviewHeader"] = "DRÜCKE [%s] UM DIE VORSCHAU ZU SCHLIEẞEN"
LANGUAGE["PreviewText"] = "´ZURZEITIGE REICHWEITE: %s UNITS"
LANGUAGE["Background"] = "Hintergrund"
LANGUAGE["Background_Desc"] = "Welche Farbe soll für den Hintergrund verwendet werden?"
LANGUAGE["Foreground"] = "Vordergrund"
LANGUAGE["Foreground_Desc"] = "Welche Farbe soll für den Vordergrund verwendet werden?"
LANGUAGE["Hover"] = "Akzentfarbe"
LANGUAGE["Hover_Desc"] = "Welche Akzentfarbe soll verwendet werden?"
LANGUAGE["White"] = "Weiß"
LANGUAGE["White_Desc"] = "Welche Farbe soll als Weiß verwendet werden?"
LANGUAGE["Gray"] = "Grau"
LANGUAGE["Gray_Desc"] = "Welche Farbe soll als Grau verwendet werden?"
LANGUAGE["WelcomeMessage"] = "Dieser Server benutzt Talk Modes, halte %s um deinen Sprachmodus zu ändern!"
LANGUAGE["Turn Off"] = "Ausschalten"
LANGUAGE["Using Mode"] = "Nutze Modus"
LANGUAGE["Auto-Hide"] = "Automatisch ausblenden"
LANGUAGE["Auto-Hide_Desc"] = "Soll die Auswahl bei inaktivität automatisch ausgeblendet werden?"
LANGUAGE["Mode Change Message"] = "Mode Notification"
LANGUAGE["Mode Change Message_Desc"] = "Should players be notified when their talk mode is changed?"

TalkModes.Languages:Register("Deutsch", LANGUAGE)
