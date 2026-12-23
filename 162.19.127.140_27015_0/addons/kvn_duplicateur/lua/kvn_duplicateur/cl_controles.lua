-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/cl_controles.lua






local D = KvnDupe
local S = D.Style



local BOUTON = {}

function BOUTON:Init()
	self:SetText("")
	self:SetTall(S.E(32))
	self:SetCursor("hand")
	self.texte = ""
	self.genre = "second"
	self.police = "KvnDupe.Fort"
end

function BOUTON:Regler(texte, genre, action)
	self.texte = texte
	self.genre = genre or self.genre
	if action then self.DoClick = function() if self:Actif() then surface.PlaySound("ui/buttonclick.wav") action(self) end end end
	return self
end


function BOUTON:Actif()
	return self.Permis == nil or self.Permis(self) == true
end

function BOUTON:Paint(l, h)
	local actif = self:Actif()
	local survol = actif and self:IsHovered()
	local choisi = self.Choisi and self.Choisi(self)
	local fond, texte = S.Piste, S.Craie
	if self.genre == "principal" or choisi then
		fond, texte = survol and S.Menthe or S.Lagon, S.Noir
	elseif self.genre == "discret" then
		fond, texte = survol and S.Piste or nil, survol and S.Craie or S.Craie66
	elseif self.genre == "danger" then
		fond, texte = survol and S.Corail or nil, survol and S.Noir or S.Corail
	elseif survol then
		fond = S.PisteClaire
	end
	if not actif then
		fond = (self.genre == "discret" or self.genre == "danger") and nil or S.Piste
		texte = S.Craie46
	end
	if fond then S.Boite(S.E(8), 0, 0, l, h, fond) end
	surface.SetFont(self.police)
	local _, ht = surface.GetTextSize(self.texte)
	S.Texte(self.texte, self.police, l / 2, (h - ht) / 2, texte, TEXT_ALIGN_CENTER)
	return true
end

vgui.Register("KvnDupeBouton", BOUTON, "DButton")



local BASCULE = {}

function BASCULE:Init()
	self:SetTall(S.E(30))
	self:SetCursor("hand")
	self.texte, self.variable = "", nil
end

function BASCULE:Regler(texte, variable)
	self.texte, self.variable = texte, variable
	return self
end

function BASCULE:Actif()
	return self.Permis == nil or self.Permis(self) == true
end

function BASCULE:Valeur()
	return self:Actif() and D.Lire(self.variable) ~= 0
end

function BASCULE:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self:Actif() then return end
	D.Regler(self.variable, D.Lire(self.variable) ~= 0 and 0 or 1)
	surface.PlaySound("ui/buttonclick.wav")
end

function BASCULE:Paint(l, h)
	local actif = self:Actif()
	local oui = self:Valeur()
	surface.SetFont("KvnDupe.Texte")
	local _, ht = surface.GetTextSize(self.texte)
	S.Texte(self.texte, "KvnDupe.Texte", 0, (h - ht) / 2, actif and S.Craie or S.Craie46)
	local bl, bh = S.E(38), S.E(20)
	local bx, by = l - bl, math.floor((h - bh) / 2)
	S.Boite(bh / 2, bx, by, bl, bh, oui and S.Lagon or S.Piste)
	local r = bh - S.E(6)
	S.Boite(r / 2, oui and (bx + bl - r - S.E(3)) or (bx + S.E(3)), by + S.E(3), r, r, oui and S.Noir or (actif and S.Craie66 or S.Craie46))
end

vgui.Register("KvnDupeBascule", BASCULE, "Panel")



local CURSEUR = {}

function CURSEUR:Init()
	self:SetTall(S.E(46))
	self:SetCursor("hand")
	self.texte, self.variable = "", nil
	self.mini, self.maxi, self.pas, self.defaut = 0, 1, 1, 0
	self.unite = ""
	self.tire = false
end

function CURSEUR:Regler(texte, variable, mini, maxi, pas, defaut, unite)
	self.texte, self.variable = texte, variable
	self.mini, self.maxi, self.pas, self.defaut = mini, maxi, pas or 1, defaut or 0
	self.unite = unite or ""
	return self
end

function CURSEUR:Actif()
	return self.Permis == nil or self.Permis(self) == true
end

function CURSEUR:Poser(v)
	v = math.Clamp(math.Round(v / self.pas) * self.pas, self.mini, self.maxi)
	if v ~= D.Lire(self.variable) then D.Regler(self.variable, v) end
end

function CURSEUR:Rail()
	local m = S.E(8)
	return m, self:GetWide() - m * 2
end

function CURSEUR:DepuisSouris()
	local x = self:CursorPos()
	local debut, long = self:Rail()
	self:Poser(self.mini + math.Clamp((x - debut) / long, 0, 1) * (self.maxi - self.mini))
end

function CURSEUR:OnMousePressed(code)
	if not self:Actif() then return end
	if code == MOUSE_RIGHT then
		self:Poser(self.defaut)
		return
	end
	if code ~= MOUSE_LEFT then return end
	self.tire = true
	self:MouseCapture(true)
	self:DepuisSouris()
end

function CURSEUR:OnMouseReleased()
	if not self.tire then return end
	self.tire = false
	self:MouseCapture(false)
end

function CURSEUR:Think()
	if self.tire then
		if not input.IsMouseDown(MOUSE_LEFT) then self:OnMouseReleased() return end
		self:DepuisSouris()
	end
end

function CURSEUR:OnMouseWheeled(delta)
	if not self:Actif() then return end
	self:Poser(D.Lire(self.variable) + delta * self.pas)
	return true
end

function CURSEUR:Paint(l, h)
	local actif = self:Actif()
	local v = math.Clamp(D.Lire(self.variable), self.mini, self.maxi)
	S.Texte(self.texte, "KvnDupe.Texte", 0, 0, actif and S.Craie66 or S.Craie46)
	if self.dernier ~= v then
		self.dernier = v
		self.affiche = (self.pas < 1 and string.format("%.1f", v) or tostring(math.Round(v))) .. self.unite
	end
	S.Texte(self.affiche, "KvnDupe.Fort", l, 0, actif and S.Craie or S.Craie46, TEXT_ALIGN_RIGHT)

	local debut, long = self:Rail()
	local ry, rh = h - S.E(13), S.E(6)
	local part = (v - self.mini) / (self.maxi - self.mini)
	S.Boite(rh / 2, debut, ry, long, rh, S.Piste)

	if self.mini < 0 and self.maxi > 0 then
		local zx = debut + long * (-self.mini) / (self.maxi - self.mini)
		local gx, dx = math.min(zx, debut + long * part), math.max(zx, debut + long * part)
		if dx - gx >= 1 and actif then
			surface.SetDrawColor(S.Lagon.r, S.Lagon.g, S.Lagon.b, 255)
			surface.DrawRect(math.floor(gx), ry, math.ceil(dx - gx), rh)
		end
	elseif part > 0 and actif then
		S.Boite(rh / 2, debut, ry, math.max(rh, math.floor(long * part)), rh, S.Lagon)
	end
	local b = S.E(16)
	S.Boite(b / 2, math.floor(debut + long * part - b / 2), ry + rh / 2 - b / 2, b, b, actif and S.Craie or S.Craie46)
end

vgui.Register("KvnDupeCurseur", CURSEUR, "Panel")



local CHAMP = {}

function CHAMP:Init()
	self:SetTall(S.E(32))
	self:SetFont("KvnDupe.Texte")
	self:SetPaintBackground(false)
	self:SetUpdateOnType(true)
	self:SetTextColor(S.Craie)
	self:SetCursorColor(S.Menthe)
	self:SetHighlightColor(Color(34, 201, 190, 110))
	self.invite = ""
end

function CHAMP:Paint(l, h)
	S.Boite(S.E(8), 0, 0, l, h, self:HasFocus() and S.Lagon or S.Piste)
	S.Boite(S.E(7), 1, 1, l - 2, h - 2, S.Noir)
	if self:GetText() == "" and not self:HasFocus() then
		surface.SetFont("KvnDupe.Texte")
		local _, ht = surface.GetTextSize(self.invite)
		S.Texte(self.invite, "KvnDupe.Texte", S.E(9), (h - ht) / 2, S.Craie46)
	end
	self:DrawTextEntryText(S.Craie, self:GetHighlightColor(), self:GetCursorColor())
end

vgui.Register("KvnDupeChamp", CHAMP, "DTextEntry")

