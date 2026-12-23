-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/74-kit-reparation.lua







local C = KAVEN.Charte
local I = KAVEN.Interface
local K = KAVEN.KitReparation

local ID = "kvn_kit_reparation"
local TEXTE = "Réparation du véhicule… reste à côté"
local INVITE = "Réparer le véhicule à côté"



local affichee, prochaine = false, 0

hook.Add("Think", "kaven_kit_reparation", function()
	local maintenant = CurTime()
	if maintenant < prochaine then return end
	prochaine = maintenant + 0.1
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local fin = ply:GetNW2Float("kvn_kit_fin", 0)
	if fin > 0 and maintenant < fin + 0.5 then
		local debut = ply:GetNW2Float("kvn_kit_debut", 0)
		local part = math.Clamp((maintenant - debut) / math.max(fin - debut, 0.1), 0, 1)
		notification.AddProgress(ID, TEXTE, part)
		affichee = true
	elseif affichee then
		notification.Kill(ID)
		affichee = false
	end
end)



local FOND = C.Alpha(C.Encre, 215)

hook.Add("HUDPaint", "kaven_kit_reparation", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return end
	if ply:GetNW2Float("kvn_kit_fin", 0) > 0 then return end
	local tr = ply:GetEyeTrace()
	local kit = tr.Entity
	if not (IsValid(kit) and kit:GetClass() == K.Classe) then return end
	if tr.HitPos:DistToSqr(tr.StartPos) > 110 * 110 then return end

	surface.SetFont("Kaven.Fort")
	local lt, ht = surface.GetTextSize(INVITE)
	local tk = I.E(30)
	local pad = I.E(8)
	local l = tk + pad * 3 + lt
	local h = tk + pad * 2
	local x = math.floor((ScrW() - l) / 2)
	local y = math.floor(ScrH() / 2 + I.E(70))
	draw.RoundedBox(math.floor(h / 2), x, y, l, h, FOND)
	draw.RoundedBox(I.E(8), x + pad, y + pad, tk, tk, C.Craie)
	draw.SimpleText("E", "Kaven.Gras", x + pad + tk / 2, y + pad + tk / 2, C.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(INVITE, "Kaven.Fort", x + pad * 2 + tk, y + math.floor((h - ht) / 2), C.Craie)
end)

