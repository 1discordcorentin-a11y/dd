-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/language/sh_polish.lua
--[[-------------------------------------------

    Suggestions - give your players a voice! 

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

--]]-------------------------------------------
local LANGUAGE = {}
LANGUAGE["Active"] = "Aktywny"
LANGUAGE["Denied"] = "Odrzucony"
LANGUAGE["Accepted"] = "Akcept"
LANGUAGE["Accept"] = "Zaakceptuj"
LANGUAGE["Edit"] = "Edytuj"
LANGUAGE["Remove"] = "Usuń"
LANGUAGE["Deny"] = "Odrzuć"
LANGUAGE["Submit"] = "Stwórz"
LANGUAGE["Title"] = "Tytuł"
LANGUAGE["Description"] = "Opis"
LANGUAGE["Upvote"] = "Za"
LANGUAGE["Downvote"] = "Przeciw"
LANGUAGE["Attachment"] = "Załącznik"
LANGUAGE["Add Attachment"] = "Dodaj załącznik"
LANGUAGE["By"] = "Utworzone przez"
LANGUAGE["Status"] = "Stan"
LANGUAGE["New Suggestion"] = "Nowa sugestia"
LANGUAGE["Edit Suggestion"] = "Edytowanie sugestii"
LANGUAGE["Suggestions Menu"] = "Menu Sugestii"
LANGUAGE["Welcome Message"] = "Ten serwer korzysta ze skryptu sugestii, użyj komendy %s, aby otworzyć menu!"
LANGUAGE["Suggestion Created"] = "Twoja sugestia została stworzona!"
LANGUAGE["Suggestion Upvote"] = "Zagłosowałeś pozytywnie na sugestię!"
LANGUAGE["Suggestion Downvote"] = "Zagłosowałeś negatywnie na sugestię!"
LANGUAGE["Suggestion Removed"] = "Sugestia została usunięta"
LANGUAGE["Suggestion Status"] = "Pozytywnie ustawiono stan sugestii na %s!"
LANGUAGE["Suggestion Cant"] = "Nie możesz stworzyć więcej sugestii!"
LANGUAGE["Suggestion Identical"] = "Identyczna sugestia już istnieje!"
LANGUAGE["Suggestion Edited"] = "Sugestia została edytowana"
LANGUAGE["Valid URL"] = "Wprowadź poprawny adres URL"
LANGUAGE["Cant Add Attachment"] = "Nie możesz dodać więcej załączników niż %s"
LANGUAGE["Too Long"] = "Tytuł albo opis jest za długi!"
LANGUAGE["Too Short"] = "Tytuł albo opis jest za krótki!"
LANGUAGE["Cooldown"] = "Odczekaj chwilę!"
LANGUAGE["Self Vote"] = "Nie możesz zagłosować na własną sugestię!"
LANGUAGE["Inactive Suggestion"] = "Nie możesz %s %s sugestię"
LANGUAGE["Already Voted"] = "Już zagłosowałes na tą sugestię!"
LANGUAGE["Already Upvoted"] = "Już zagłosowałeś pozytywnie na tą sugestię!"
LANGUAGE["Already Downvoted"] = "Już zagłosowałeś negatywnie na tą sugestię!"
LANGUAGE["Empty"] = "Wybierz sugestię, albo stwórz swoją"

Suggestions.Languages:Register("Polish", LANGUAGE)
