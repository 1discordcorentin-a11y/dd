-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/43-bitminers.lua









KAVEN.Bitminers = KAVEN.Bitminers or {}
local B = KAVEN.Bitminers

B.Textes = {
	["MINER HEALTH"] = "ÉTAT DE LA BAIE",
	["BITCOINS MINED"] = "BITCOINS MINÉS",
	["CAPACITY"] = "CAPACITÉ",
	["Generated"] = "Produits",
	["Required"] = "Requis",
	["MINERS"] = "CARTES",
	["POWER SUPPLIES"] = "ALIMENTATIONS",
	["TEMPERATURE"] = "TEMPÉRATURE",

	["LOW"] = "FAIBLE",
	["FULL"] = "PLEINE",
	["POWER"] = "PUISSANCE",
}

local function traduire(texte)
	if not isstring(texte) then return texte end
	local t = B.Textes[texte]
	if t then return t end
	local n = string.match(texte, "^Sell Bitcoins %((.-) BTC%)$")
	if n then return "Vendre (" .. n .. " BTC)" end
	return texte
end



function B.Poser()
	local stock = scripted_ents.GetStored("ch_bitminer_shelf")
	local t = stock and stock.t
	if not t then return false end
	if t.DrawTranslucent ~= B.Enveloppe then B.Original = t.DrawTranslucent end
	if not B.Original then return false end



	local dessiner
	local function dessinerTraduit(texte, ...) return dessiner(traduire(texte), ...) end
	B.Enveloppe = B.Enveloppe or function(self, ...)
		local cfg = CH_Bitminers and CH_Bitminers.Config
		local lp = LocalPlayer()
		if cfg and cfg.ShowScreenDistance and IsValid(lp) and lp:GetPos():DistToSqr(self:GetPos()) > cfg.ShowScreenDistance then
			self:DrawModel()
			return
		end
		dessiner = draw.DrawText
		draw.DrawText = dessinerTraduit
		local ok, err = pcall(B.Original, self, ...)
		draw.DrawText = dessiner
		if not ok then ErrorNoHalt(tostring(err) .. "\n") end
	end
	t.DrawTranslucent = B.Enveloppe

	for _, e in ipairs(ents.FindByClass("ch_bitminer_shelf")) do e.DrawTranslucent = B.Enveloppe end
	return true
end

hook.Add("InitPostEntity", "kaven_bitminers", function() B.Poser() end)
hook.Add("OnReloaded", "kaven_bitminers", function() B.Poser() end)

