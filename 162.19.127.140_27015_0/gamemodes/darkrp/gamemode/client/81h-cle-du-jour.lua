-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81h-cle-du-jour.lua










local C = KAVEN.Caisses
if not C then return end

local TEXTE = "Ta clé du jour t'attend"
local TOUCHE = "F9"
local OR = Color(255, 209, 102)
local ECLAT = Color(255, 246, 214)

local largeurTexte, hauteurTexte, echelle
local nee

local function polices()
	echelle = ScrH() / 1080
	surface.CreateFont("KvnCle.Texte", { font = "Kaven Texte Fort", size = math.max(8, math.Round(15 * 1.251 * echelle)),
		weight = 400, antialias = true, extended = true })
	largeurTexte = nil
end
polices()
hook.Add("OnScreenSizeChanged", "kaven_cle_du_jour_polices", function() polices() end)

local ech = 1
local function S(v) return math.Round(v * ech) end
local function sortieCube(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t end



function C.PastilleCle(e)
	local A = KAVEN.Annonces
	if not (A and A.VerreFond and A.VerreTouche and A.VerreGlyphe) then return false end
	local j = istable(C.EtatJoueur) and C.EtatJoueur.jour
	if (C.Ouvert and C.Ouvert()) or not (istable(j) and j.etat == "dispo")
		or hook.Run("HUDShouldDraw", "KavenCleDuJour") == false then
		nee = nil
		return true
	end
	if echelle ~= ScrH() / 1080 then polices() end
	ech = e
	if not largeurTexte then
		surface.SetFont("KvnCle.Texte")
		largeurTexte, hauteurTexte = surface.GetTextSize(TEXTE)
	end
	surface.SetFont("KvnAnnonce.V.Touche")
	local lTouche = math.max(S(20) + S(4), surface.GetTextSize(TOUCHE) + S(14))



	local h = S(34)
	local w = S(13) + S(16) + S(8) + largeurTexte + S(11) + lTouche + S(8)
	nee = nee or RealTime()
	local t = RealTime() - nee
	local entree = sortieCube(t / 0.35)
	local x = ScrW() - w - S(40) + math.Round((1 - entree) * S(12))
	local y = S(124)

	surface.SetAlphaMultiplier(math.Clamp(t / 0.2, 0, 1))
	local kx, ky = x + S(13), y + math.floor((h - S(16)) / 2)
	A.VerreFond(x, y, w, h, true)
	A.VerreGlyphe("cle", kx, ky, S(16), OR)

	if t > 0.45 and t < 1.25 then
		local p = math.sin((t - 0.45) / 0.8 * math.pi)
		ECLAT.a = math.floor(200 * p)
		A.VerreGlyphe("cle", kx, ky, S(16), ECLAT)
	end
	local tx = kx + S(16) + S(8)
	surface.SetFont("KvnCle.Texte")
	surface.SetTextColor(244, 247, 243, 255)
	surface.SetTextPos(tx, math.Round(y + h / 2 - hauteurTexte / 2))
	surface.DrawText(TEXTE)
	A.VerreTouche(tx + largeurTexte + S(11), y + math.floor((h - S(20)) / 2), TOUCHE, S(20))
	surface.SetAlphaMultiplier(1)
	return true
end

