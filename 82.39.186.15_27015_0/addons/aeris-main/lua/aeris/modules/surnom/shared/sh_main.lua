-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surnom/shared/sh_main.lua
local PLAYER = FindMetaTable("Player")
local CFG = Aeris.Surnom.Config

local MAX_BYTES = 128
local OTHER_CHARS = {[" "] = true, ["'"] = true, ["-"] = true}
local NOT_LETTERS = {["×"] = true, ["÷"] = true}

local function isLetter(sChar)
	if string.match(sChar, "^%a$") then return true end

	local iCode = utf8.codepoint(sChar)

	return iCode >= 0xC0 and iCode <= 0x17F and not NOT_LETTERS[sChar]
end

function Aeris.Surnom:GetLengthText()
	return Aeris.CharacterCreator.Config.Trainer.MinNameLength .. " à " .. CFG.MaxLength .. " caractères"
end

function Aeris.Surnom:Validate(sText)
	local sLengthError = "Le surnom doit faire " .. self:GetLengthText() .. "."
	if #sText > MAX_BYTES then return nil, sLengthError end
	if not utf8.len(sText) then return nil, "Ce surnom contient un caractère interdit." end

	local sSurnom = string.Trim((string.gsub(sText, " +", " ")))
	for _, iCode in utf8.codes(sSurnom) do
		local sChar = utf8.char(iCode)
		if not isLetter(sChar) and not OTHER_CHARS[sChar] and not string.match(sChar, "^%d$") then
			return nil, "Seuls les lettres, chiffres, espaces, tirets et apostrophes sont autorisés."
		end
	end

	if not Aeris.CharacterCreator:IsValidTrainerName(sSurnom) or utf8.len(sSurnom) > CFG.MaxLength then
		return nil, sLengthError
	end

	if not isLetter(utf8.char(utf8.codepoint(sSurnom))) then
		return nil, "Le surnom doit commencer par une lettre."
	end

	return sSurnom
end

function Aeris.Surnom:Format(sSurnom, sSpecies)
	return sSurnom ~= "" and sSurnom .. " (" .. sSpecies .. ")" or sSpecies
end

function PLAYER:GetSurnom()
	return self:GetCharacterType() == "pokemon" and self:GetNWString("AerisSurnom", "") or ""
end

function PLAYER:GetPokemonName()
	local tPokemon = self:GetCharacterPokemon()
	if not tPokemon then return end

	return Aeris.Surnom:Format(self:GetSurnom(), tPokemon.name)
end

