-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/shared/sh_main.lua
Aeris.Phone.POSE = {
	LOWERED = 0,
	USE = 1,
	PHOTO = 2,
	SELFIE = 3,
	CALL = 4,
}

Aeris.Phone.KIND = {
	TEXT = 0,
	PHOTO = 1,
	CALL = 2,
}

Aeris.Phone.CALL_STATE = {
	NONE = 0,
	OUTGOING = 1,
	INCOMING = 2,
	ACTIVE = 3,
}

local CFG = Aeris.Phone.Config

function Aeris.Phone:GetBlockReason(ply)
	if ply:GetCharacterType() ~= "trainer" then return "Le téléphone Motisma est réservé aux dresseurs." end
	if not ply:Alive() then return "Vous êtes K.O." end
	if Aeris.Interaction.IsCuffed(ply) then return "Impossible avec les mains menottées." end

	if Aeris.Epreuve.IsInTrial(ply) and not Aeris.Bosses:IsPlayerInDungeon(ply) then
		return "Le téléphone est interdit pendant une épreuve."
	end

	if ply:IsFlagSet(FL_FROZEN) or ply:GetNW2Bool("Aeris:Carried") or ply:GetNW2Bool("Aeris:Carrying") then
		return "Impossible d'utiliser le téléphone maintenant."
	end

	if ply:InVehicle() or Aeris.Montures and Aeris.Montures:GetMount(ply) then
		return "Descendez d'abord pour utiliser le téléphone."
	end
end

function Aeris.Phone:GetWeapon(ply)
	local eWeapon = ply:GetActiveWeapon()
	if IsValid(eWeapon) and eWeapon:GetClass() == CFG.Weapon then return eWeapon end
end

function Aeris.Phone:FormatNumber(sNumber)
	return (string.gsub(sNumber, "(%d%d)", "%1 ", CFG.NumberDigits / 2 - 1))
end

function Aeris.Phone:CleanText(sText, iMaxLength)
	sText = string.gsub(sText, "[%z\1-\31\127]", " ")
	sText = string.gsub(sText, "[\240-\247][\128-\191]*", "")
	if not utf8.len(sText) then return "" end

	return string.Trim(utf8.sub(sText, 1, iMaxLength))
end

