-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/language/sh_turkish.lua
--[[-------------------------------------------

    Suggestions - give your players a voice! 

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

--]]-------------------------------------------
local LANGUAGE = {}
LANGUAGE["Active"] = "Aktif"
LANGUAGE["Denied"] = "Reddedildi"
LANGUAGE["Accepted"] = "Kabul Edildi"
LANGUAGE["Accept"] = "Kabul Et"
LANGUAGE["Edit"] = "Düzenle"
LANGUAGE["Remove"] = "Kaldır"
LANGUAGE["Deny"] = "Reddet"
LANGUAGE["Submit"] = "Öner"
LANGUAGE["Title"] = "Başlık"
LANGUAGE["Description"] = "Açıklama"
LANGUAGE["Upvote"] = "Yukarı Oyla"
LANGUAGE["Downvote"] = "Aşağıya Oyla"
LANGUAGE["Attachment"] = "Ek Dosya"
LANGUAGE["Add Attachment"] = "Ek Dosya Ekle"
LANGUAGE["By"] = "Tarafından"
LANGUAGE["Status"] = "Durum"
LANGUAGE["New Suggestion"] = "Yeni Öneri"
LANGUAGE["Edit Suggestion"] = "Öneriyi Düzenle"
LANGUAGE["Suggestions Menu"] = "Öneri Menüsü"
LANGUAGE["Welcome Message"] = "Bu sunucu öneri eklentisine sahip, %s komutuyla menüye ulaşabilirsin!"
LANGUAGE["Suggestion Created"] = "Önerin yaratıldı!"
LANGUAGE["Suggestion Upvote"] = "Bu öneriyi yukarıya oyladın!"
LANGUAGE["Suggestion Downvote"] = "Bu öneriyi aşağıya oyladın!"
LANGUAGE["Suggestion Removed"] = "Öneri kaldırıldı!"
LANGUAGE["Suggestion Status"] = "Önerinin durumu başarıyla %s olarak ayarlandı!"
LANGUAGE["Suggestion Cant"] = "Daha fazla öneri oluşturamazsın!"
LANGUAGE["Suggestion Identical"] = "Özdeş bir öneri zaten bulunmakta!"
LANGUAGE["Suggestion Edited"] = "Öneriniz düzenlendi!"
LANGUAGE["Valid URL"] = "Lütfen geçerli bir URL koyunuz!"
LANGUAGE["Cant Add Attachment"] = "%s’dan daha fazla ek dosya koyamazsın!"
LANGUAGE["Too Long"] = "Başlık ya da açıklama çok uzun!"
LANGUAGE["Too Short"] = "Başlık ya da açıklama çok kısa!"
LANGUAGE["Cooldown"] = "Soğuma süresindesiniz, lütfen bekleyiniz."
LANGUAGE["Self Vote"] = "Kendi önerini oylayamazsın!"
LANGUAGE["Inactive Suggestion"] = "%s’yı %s öneriler!"
LANGUAGE["Already Voted"] = "Zaten oyladınız!"
LANGUAGE["Already Upvoted"] = "Zaten öneriyi yukarıya oyladınız!"
LANGUAGE["Already Downvoted"] = "Zaten öneriyi aşağıya oyladınız!"
LANGUAGE["Empty"] = "Bir öner seçin veya bir öneri paylaşın."

Suggestions.Languages:Register("Turkish", LANGUAGE)
