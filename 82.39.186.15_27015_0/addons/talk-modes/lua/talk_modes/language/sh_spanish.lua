-- oink.industries
-- lua source: addons/talk-modes/lua/talk_modes/language/sh_spanish.lua
--[[-------------------------------------------

    Talk Modes - whisper/talk/yell 

    Licensed to 76561198301234060
	Version: 1.1.1

	By: SaturdaysHeroes & Djuk
	Special thanks to CupCakeR

--]]-------------------------------------------

local LANGUAGE = {}
LANGUAGE["General"] = "General"
LANGUAGE["Theme"] = "Tema"
LANGUAGE["Modes"] = "Modos"
LANGUAGE["Whisper"] = "Susurro"
LANGUAGE["Whisper_Desc"] = "¿Qué distancia debe alcanzar Whisper?"
LANGUAGE["Yell"] = "Grito"
LANGUAGE["Yell_Desc"] = "¿Qué distancia debe alcanzar Yell?"
LANGUAGE["Talk"] = "Hablar"
LANGUAGE["Talk_Desc"] = "¿A qué distancia debe llegar Talk?"
LANGUAGE["3D Voice"] = "Voz 3D"
LANGUAGE["3D Voice_Desc"] = "¿Se debe activar 3D Voice?"
LANGUAGE["Language"] = "Idioma"
LANGUAGE["Language_Desc"] = "¿Qué idioma se debe usar?"
LANGUAGE["Selection Key"] = "Clave de selección"
LANGUAGE["Selection Key_Desc"] = "¿Qué tecla debería abrir el menú de selección?"
LANGUAGE["Talking Dead"] = "Hablando muerta"
LANGUAGE["Talking Dead_Desc"] = "¿Deberían las personas fallecidas poder hablar?"
LANGUAGE["Selection Menu Position"] = "Posición del menú de selección"
LANGUAGE["Selection Menu Position_Desc"] = "¿Dónde debe ubicarse el menú?"
LANGUAGE["Save"] = "Salvar"
LANGUAGE["Reset"] = "Reiniciar"
LANGUAGE["Preview"] = "Preestreno"
LANGUAGE["PreviewHeader"] = "PRESIONE [%s] PARA SALIR DE LA VISTA PREVIA"
LANGUAGE["PreviewText"] = "RANGO ACTUALMENTE PREVIO: %s UNIDADES"
LANGUAGE["Background"] = "Antecedentes"
LANGUAGE["Background_Desc"] = "¿Qué color debe usarse para el fondo?"
LANGUAGE["Foreground"] = "Primer plano"
LANGUAGE["Foreground_Desc"] = "¿Qué color debe usarse para el primer plano?"
LANGUAGE["Hover"] = "Acento"
LANGUAGE["Hover_Desc"] = "¿Qué color debe usarse para el acento?"
LANGUAGE["White"] = "Blanco"
LANGUAGE["White_Desc"] = "¿Qué color debe usarse como blanco?"
LANGUAGE["Gray"] = "Gris"
LANGUAGE["Gray_Desc"] = "¿Qué color debe usarse como gris?"
LANGUAGE["WelcomeMessage"] = "Este servidor está utilizando la secuencia de comandos de los modos de conversación, mantenga presionado %s para seleccionar su modo de conversación."
LANGUAGE["Turn Off"] = "Apagar"
LANGUAGE["Using Mode"] = "Modo activo"
LANGUAGE["Auto-Hide"] = "Auto Hide"
LANGUAGE["Auto-Hide_Desc"] = "Should selection menu automatically hide when unused?"
LANGUAGE["Mode Change Message"] = "Mode Notification"
LANGUAGE["Mode Change Message_Desc"] = "Should players be notified when their talk mode is changed?"

TalkModes.Languages:Register("Español", LANGUAGE)
