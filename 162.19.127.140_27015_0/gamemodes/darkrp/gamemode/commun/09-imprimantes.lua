-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/09-imprimantes.lua
































KAVEN.Imprimantes = KAVEN.Imprimantes or {}
local IM = KAVEN.Imprimantes

IM.Vue = 260
IM.Usage = 140

IM.PlafondParImprimante = 1150000






IM.ReserveesVIP = {}




IM.OverclockingLibre = 2
IM.ServeursLibres = 5

local function estVIP(ply)
	if not IsValid(ply) then return false end



	if KAVEN.VIP and KAVEN.VIP.A then return KAVEN.VIP.A(ply, "farm") end
	local KR = KAVEN.Roles
	if not (KR and KR.Grade) then return false end
	local g = KR.Grade(ply)
	return g.genre == "vip" or g.genre == "staff"
end





IM.SansPlafond = true

function IM.Plafond(ply)
	if IM.SansPlafond then return math.huge end


	if KAVEN.VIP and KAVEN.VIP.A(ply, "farm") then
		return math.floor(IM.PlafondParImprimante * 2 * 1.5)
	end
	return IM.PlafondParImprimante
end
























IM.SansVerrou = true

IM.AntiPiratage = { [6] = true, [8] = true }


function IM.Scellee(imprimante)
	return SERVER and KvnUrssaf ~= nil and isfunction(KvnUrssaf.EstScellee) and KvnUrssaf.EstScellee(imprimante) == true
end


local function refusScelle(imprimante, ply)
	if not (KvnUrssaf and isfunction(KvnUrssaf.Refus)) then return end
	local s = imprimante.KvnUrssafScelle
	if istable(s) and s.cible == ply:SteamID64() then
		KvnUrssaf.Refus(ply, "Scellés URSSAF. Règle ton reste dû avant d'y toucher.")
	else
		KvnUrssaf.Refus(ply, "Machine sous scellés URSSAF. On ne touche pas.")
	end
end







local function peutServir(self, ply)
	if not IsValid(ply) or self:GetPos():DistToSqr(ply:GetPos()) > IM.Usage * IM.Usage then return end
	if IM.Scellee(self) then
		refusScelle(self, ply)
		return false
	end
	if not self:IsLocked() then return true end
	if self:GetOwnerObject() == ply then return true end
	for _, v in pairs(self:GetUsers()) do
		if v == ply then return true end
	end
	return false
end



local function dessin(stock)
	local origine = stock.KavenDrawTranslucent or stock.DrawTranslucent
	if not isfunction(origine) then return end
	stock.KavenDrawTranslucent = origine



	stock.DrawTranslucent = function(self, ...)
		if CurTime() > (self.KavenMesure or 0) then
			self.KavenMesure = CurTime() + 1
			self.KavenProche = LocalPlayer():GetPos():DistToSqr(self:GetPos()) <= IM.Vue * IM.Vue
		end
		self.iLastCheck = CurTime()
		self.iDist = self.KavenProche and 0 or 10001
		local r = self.KavenDrawTranslucent(self, ...)

		IM.Veiller(self)
		return r
	end
end























IM.Relance = 0.35
IM.Abandon = 1.5
IM.Secours = 1
IM.TexteTropLoin = "Approche-toi de l'imprimante pour t'en servir."
IM.TexteRefus = "Tu ne peux pas te servir de cette imprimante."


local function ongletServeur(imprimante)
	local o = imprimante:GetCurrentTab() or 1
	if IM.SansVerrou and (o == 0 or o == 4) then return 1 end
	return o
end


function IM.Demander(op, ecran, onglet)
	local imprimante = IsValid(ecran) and ecran.eEntity
	if not (IsValid(imprimante) and OnePrint:IsValidTab(onglet)) then return end
	if ongletServeur(imprimante) == onglet then

		return IM.Onglet(op, ecran, onglet, false)
	end
	local d = ecran.KavenDemande
	if d and d.onglet == onglet then return end
	local permis = imprimante:CanPlayerUse(LocalPlayer())
	if not permis then

		OnePrint:Notify(imprimante, permis == nil and IM.TexteTropLoin or IM.TexteRefus, 1, 3)
		return
	end
	ecran.KavenDemande = { onglet = onglet, depuis = CurTime() }
	OnePrint:SyncTab(imprimante, onglet)
end


function IM.Veiller(imprimante)
	local ecran = imprimante.dPrinter
	if not IsValid(ecran) or ecran.KavenImage == FrameNumber() then return end
	ecran.KavenImage = FrameNumber()
	local maintenant, serveur = CurTime(), ongletServeur(imprimante)
	local d = ecran.KavenDemande
	if d then
		if serveur == d.onglet or maintenant - d.depuis > IM.Abandon then
			ecran.KavenDemande, d = nil, nil
		elseif not d.relance and maintenant - d.depuis > IM.Relance then
			d.relance = true
			OnePrint:SyncTab(imprimante, d.onglet)
		end
	end

	if d or (IsValid(ecran.ActiveTab) and (ecran.KavenOnglet == serveur or ecran.KavenOnglet == 4)) then
		ecran.KavenEcart = nil
		return
	end


	ecran.KavenEcart = ecran.KavenEcart or maintenant
	if maintenant - ecran.KavenEcart < IM.Secours or (ecran.KavenEssais or 0) >= 3 then return end
	ecran.KavenEcart = nil
	ecran.KavenEssais = (ecran.KavenEssais or 0) + 1
	IM.Onglet(OnePrint, ecran, serveur, false)
end

local function crochet(evenement, nom)
	local t = hook.GetTable()[evenement]
	return t and t[nom]
end

if CLIENT then


	hook.Add("PlayerBindPress", "kaven_imprimantes_clic", function(ply, bind, presse)
		if not presse or bind ~= "+attack" then return end
		local ent = ply:GetEyeTrace().Entity
		if not (IsValid(ent) and ent:GetClass() == "oneprint" and IsValid(ent.dPrinter)) then return end


		if not (ent.dPrinter.Origin and ent.dPrinter.Normal) then return end
		if not (vgui.IsPointingPanel and vgui.IsPointingPanel(ent.dPrinter)) then return end

		local appui = crochet("KeyPress", "VGUI3D2DMousePress")
		local relache = crochet("KeyRelease", "VGUI3D2DMouseRelease")
		if not appui then return end
		appui(ply, IN_USE)
		if relache then timer.Simple(0.05, function() relache(ply, IN_USE) end) end
		return true
	end)
end



local function cle()
	return "kaven_imprimantes_" .. os.date("%Y%m%d")
end


function IM.Reste(ply)
	return math.max(0, IM.Plafond(ply) - (tonumber(ply:GetPData(cle(), 0)) or 0))
end

function IM.Retirer(self, ply, imprimante, ...)
	if not (IsValid(ply) and IsValid(imprimante) and imprimante.GetMoney) then
		return IM.OrigineRetrait(self, ply, imprimante, ...)
	end
	local argent = imprimante:GetMoney() or 0
	if argent <= 0 then return IM.OrigineRetrait(self, ply, imprimante, ...) end
	local reste = IM.Reste(ply)
	if reste <= 0 then
		DarkRP.notify(ply, 1, 6, string.format("Plafond du jour atteint : %s retirés des imprimantes. Le reste t'attend demain.",
			DarkRP.formatMoney(IM.Plafond(ply))))
		return
	end
	local retire = math.min(argent, reste)


	imprimante:SetMoney(retire)
	if KAVEN.Ledger and KAVEN.Ledger.Motif then KAVEN.Ledger.Motif("imprimante") end
	IM.OrigineRetrait(self, ply, imprimante, ...)
	if not IsValid(imprimante) then return end
	if imprimante:GetMoney() == 0 then
		ply:SetPData(cle(), (tonumber(ply:GetPData(cle(), 0)) or 0) + retire)
		if argent > retire then
			imprimante:SetMoney(argent - retire)
			DarkRP.notify(ply, 0, 6, string.format("Plafond du jour atteint : %s restent dans l'imprimante jusqu'à demain.",
				DarkRP.formatMoney(argent - retire)))
		end
	else


		imprimante:SetMoney(argent)
	end
end






function IM.Acheter(self, ply, imprimante, rang, ...)
	local raison = IM.ReserveesVIP[rang]
	if not estVIP(ply) and IsValid(imprimante) then
		if rang == 5 and imprimante.GetOverclocking and imprimante:GetOverclocking() >= IM.OverclockingLibre then
			raison = "au-delà de " .. IM.OverclockingLibre .. " crans, l'overclocking est réservé : jusqu'à +30 % de revenu"
		elseif rang == 1 and imprimante.GetServers and imprimante:GetServers() >= IM.ServeursLibres then
			raison = "le 6e serveur est réservé : un sixième de revenu en plus"
		end
	end
	if raison and not estVIP(ply) then
		if KAVEN.Boutique and KAVEN.Boutique.Proposer then
			KAVEN.Boutique.Proposer(ply, { "farm" }, "Dans le VIP : " .. raison .. ".", "prop:imprimante")
		else
			DarkRP.notify(ply, 1, 8, "Dans le VIP : " .. raison .. ". Sur kavenrp.fr/boutique")
		end
		return false
	end
	return IM.OrigineAchat(self, ply, imprimante, rang, ...)
end




local SUFFIXE = " · VIP"
function IM.Etiqueter()
	if not (OnePrint and istable(OnePrint.Upgrade)) then return end
	local vip = estVIP(LocalPlayer())
	for rang in pairs(IM.ReserveesVIP) do
		local u = OnePrint.Upgrade[rang]
		if istable(u) and isstring(u.name) then
			local propre = string.gsub(u.name, SUFFIXE, "", 1)
			u.name = vip and propre or (propre .. SUFFIXE)
		end
	end

	local srv = OnePrint.Upgrade[1]
	local suffixeSrv = " · 6e en VIP"
	if istable(srv) and isstring(srv.name) then
		local propre = string.gsub(srv.name, suffixeSrv, "", 1)
		srv.name = vip and propre or (propre .. suffixeSrv)
	end

	local oc = OnePrint.Upgrade[5]
	local suffixeOC = " · VIP au-delà de " .. IM.OverclockingLibre
	if istable(oc) and isstring(oc.name) then
		local propre = string.gsub(oc.name, suffixeOC, "", 1)
		propre = string.gsub(propre, SUFFIXE, "", 1)
		oc.name = vip and propre or (propre .. suffixeOC)
	end
end








function IM.MaxServeurs(imprimante)
	if CLIENT then return IM.ServeursLibres + 1 end
	local proprio = imprimante.GetOwnerObject and imprimante:GetOwnerObject()
	return (IsValid(proprio) and estVIP(proprio)) and IM.ServeursLibres + 1 or IM.ServeursLibres
end



local function jamaisVerrouillee() return false end
local function securiteFermee() return 0 end



function IM.PeutAmeliorer(self, rang, ...)
	if IM.SansVerrou and IM.AntiPiratage[rang] then return false end
	return IM.OrigineAmelioration(self, rang, ...)
end
IM.EnveloppeAmelioration = IM.EnveloppeAmelioration or function(...) return IM.PeutAmeliorer(...) end


if SERVER then
	function IM.Onglet(self, ply, imprimante, onglet, ...)
		if IM.SansVerrou and (onglet == 0 or onglet == 4) then onglet = 1 end
		return IM.OrigineOnglet(self, ply, imprimante, onglet, ...)
	end
else






	function IM.Onglet(self, ecran, onglet, sync, ...)
		if IM.SansVerrou and (onglet == 0 or onglet == 4) then onglet, sync = 1, false end
		if sync then return IM.Demander(self, ecran, onglet) end
		local r = IM.OrigineOnglet(self, ecran, onglet, sync, ...)
		if IsValid(ecran) and IsValid(ecran.ActiveTab) and OnePrint:IsValidTab(onglet) then
			ecran.KavenOnglet, ecran.KavenDemande, ecran.KavenEssais = onglet, nil, nil
		end
		return r
	end
end
IM.EnveloppeOnglet = IM.EnveloppeOnglet or function(...) return IM.Onglet(...) end


function IM.Creation(self, ...)
	IM.OrigineCreation(self, ...)
	if IM.SansVerrou and IsValid(self) and self.SetCurrentTab then self:SetCurrentTab(1) end
end
IM.EnveloppeCreation = IM.EnveloppeCreation or function(...) return IM.Creation(...) end

local function upvalue(f, nom)
	if not (isfunction(f) and debug and isfunction(debug.getupvalue)) then return nil end
	for i = 1, 100 do
		local n, v = debug.getupvalue(f, i)
		if n == nil then return nil end
		if n == nom then return v end
	end
end





function IM.FermerEcran()
	if not (OnePrint and istable(OnePrint.Tabs)) then return 0 end
	local fait = 0
	local accueil = OnePrint.Tabs[1]
	local boutons = upvalue(upvalue(accueil and accueil.Run, "drawPrinterMenu"), "tMenuButtons")
	if istable(boutons) then


		local noms = { ["VÉROUILLER"] = true, ["VERROUILLER"] = true, ["LOCK"] = true }
		if isfunction(OnePrint.L) and isstring(OnePrint:L("Lock")) then noms[string.upper(OnePrint:L("Lock"))] = true end
		for k, b in pairs(boutons) do
			local icone = istable(b) and b.icon
			local chemin = (icone and not isstring(icone) and icone.GetName) and string.lower(icone:GetName() or "") or ""
			if istable(b) and (string.find(chemin, "oneprint/lock", 1, true) or noms[b.name]) then
				boutons[k] = nil
				fait = fait + 1
			end
		end
	end
	local magasin = OnePrint.Tabs[2]
	local cases = upvalue(magasin and magasin.Run, "tUpgrades")
	if istable(cases) then
		for rang in pairs(IM.AntiPiratage) do

			if istable(cases[rang]) then
				cases[rang].iMax = function() return 0 end
				fait = fait + 1
			end
		end
	end
	return fait
end






local function appliquer(t)
	t.CanPlayerUse = peutServir
	t.GetMaxServers = function(self) return IM.MaxServeurs(self) end
	if IM.SansVerrou then
		t.IsLocked = jamaisVerrouillee
		t.GetMaxSecurity = securiteFermee
		if isfunction(t.CanUpgrade) and t.CanUpgrade ~= IM.EnveloppeAmelioration then
			IM.OrigineAmelioration = t.CanUpgrade
			t.CanUpgrade = IM.EnveloppeAmelioration
		end
	end
	if CLIENT then dessin(t) end
end

function IM.Poser()
	local stock = scripted_ents.GetStored("oneprint")
	if stock and stock.t then
		appliquer(stock.t)
		if SERVER and IM.SansVerrou and isfunction(stock.t.Initialize) and stock.t.Initialize ~= IM.EnveloppeCreation then
			IM.OrigineCreation = stock.t.Initialize
			stock.t.Initialize = IM.EnveloppeCreation
		end
	end
	for _, e in ipairs(ents.FindByClass("oneprint")) do
		appliquer(e:GetTable())
		if SERVER and IM.SansVerrou and (e:GetCurrentTab() == 0 or e:GetCurrentTab() == 4) then e:SetCurrentTab(1) end
	end

	if (CLIENT or IM.SansVerrou) and OnePrint and isfunction(OnePrint.SetTab) and OnePrint.SetTab ~= IM.EnveloppeOnglet then
		IM.OrigineOnglet = OnePrint.SetTab
		OnePrint.SetTab = IM.EnveloppeOnglet
	end
	if SERVER and OnePrint and isfunction(OnePrint.Withdraw) and OnePrint.Withdraw ~= IM.EnveloppeRetrait then

		IM.OrigineRetrait = OnePrint.Withdraw
		IM.EnveloppeRetrait = function(...) return IM.Retirer(...) end
		OnePrint.Withdraw = IM.EnveloppeRetrait
	end
	if SERVER and OnePrint and isfunction(OnePrint.BuyUpgrade) and OnePrint.BuyUpgrade ~= IM.EnveloppeAchat then
		IM.OrigineAchat = OnePrint.BuyUpgrade
		IM.EnveloppeAchat = function(...) return IM.Acheter(...) end
		OnePrint.BuyUpgrade = IM.EnveloppeAchat
	end
	if CLIENT then
		if IM.SansVerrou then IM.FermerEcran() end
		timer.Simple(2, IM.Etiqueter)
	end
end



hook.Add("InitPostEntity", "kaven_imprimantes", function() timer.Simple(2, IM.Poser) end)
hook.Add("OnReloaded", "kaven_imprimantes", function() IM.Poser() end)

