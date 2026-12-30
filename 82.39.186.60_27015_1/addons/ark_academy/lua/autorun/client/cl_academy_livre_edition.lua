-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_livre_edition.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  LE LIVRE DE L'ACADÉMIE — ATELIER DE RÉDACTION (personnel de l'Académie)
--
--  À gauche les chapitres (ajouter, ordonner, supprimer), au centre le texte et
--  sa barre d'outils, à droite la VRAIE page telle qu'elle sortira dans le livre
--  (même mise en page, repeinte 0,35 s après la dernière frappe). Le serveur
--  revérifie tout : droits, longueurs, adresses d'images.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.Livre = ARK_ACADEMY.Livre or {}
local LIV = ARK_ACADEMY.Livre
local NET = LIV.NET

local function S(v) return math.max(1, math.floor(v * ScrH() / 1080)) end
-- 18/12 : chargées au premier dessin de l'atelier, mêmes chemins et réglages, et plus au
-- chargement chez tous les joueurs (le papier fait 1024 x 1024).
local MAT_PAPIER, MAT_PINCEAU
local function Mats()
    MAT_PAPIER  = Material("slayn/arkaia/arkaia_livre/arkaia_livre_papier.png", "smooth noclamp")
    MAT_PINCEAU = Material("slayn/arkaia/arkaia_livre/arkaia_livre_pinceau.png", "smooth")
end
local ENCRE, ENCRE_PALE = Color(38, 30, 24), Color(108, 92, 76)
local ROUGE = Color(158, 38, 34)
local _c = Color(0, 0, 0)
local function C(r, g, b, a) _c.r, _c.g, _c.b, _c.a = r, g, b, a or 255 return _c end

local function Polices()
    surface.CreateFont("ArkAtelier_T",  { font = "Chinese Rocks Rg", size = S(44), weight = 500, extended = true, antialias = true })
    surface.CreateFont("ArkAtelier_S",  { font = "Caveat", size = S(30), weight = 700, extended = true, antialias = true })
    surface.CreateFont("ArkAtelier_B",  { font = "Poppins", size = S(20), weight = 700, extended = true, antialias = true })
    surface.CreateFont("ArkAtelier_N",  { font = "Poppins", size = S(20), weight = 500, extended = true, antialias = true })
    surface.CreateFont("ArkAtelier_E",  { font = "Poppins", size = S(23), weight = 400, extended = true, antialias = true })
    surface.CreateFont("ArkAtelier_P",  { font = "Poppins", size = S(17), weight = 500, extended = true, antialias = true })
end
Polices()
hook.Add("OnScreenSizeChanged", "ARK_Atelier_Polices", Polices)

local function Papier(x, y, w, h, teinte)
    if not MAT_PAPIER then Mats() end
    surface.SetMaterial(MAT_PAPIER)
    surface.SetDrawColor(teinte or 255, teinte or 255, teinte or 255, 255)
    surface.DrawTexturedRectUV(x, y, w, h, 0, 0, w / 900, h / 900)
end

--- Petit bouton à l'encre : texte, soulignement au pinceau au survol.
local function Bouton(parent, texte, fn, opts)
    opts = opts or {}
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    surface.SetFont(opts.gras and "ArkAtelier_B" or "ArkAtelier_N")
    local tw, th = surface.GetTextSize(texte)
    b:SetSize(opts.w or (tw + S(22)), opts.h or (th + S(16)))
    b.s = 0
    b.Paint = function(self, w, h)
        self.s = Lerp(FrameTime() * 14, self.s, self:IsHovered() and 1 or 0)
        if opts.plein then
            draw.RoundedBox(S(6), 0, 0, w, h, C(opts.plein.r, opts.plein.g, opts.plein.b, 220 + 35 * self.s))
            draw.SimpleText(texte, "ArkAtelier_B", w / 2, h / 2, C(250, 240, 222), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        draw.SimpleText(texte, opts.gras and "ArkAtelier_B" or "ArkAtelier_N", w / 2, h / 2, opts.couleur or ENCRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if self.s > 0.01 then
            if not MAT_PINCEAU then Mats() end
            surface.SetMaterial(MAT_PINCEAU)
            local c = opts.couleur or ROUGE
            surface.SetDrawColor(c.r, c.g, c.b, 200 * self.s)
            surface.DrawTexturedRect(S(8), h - S(8), (w - S(16)) * self.s, S(7))
        end
    end
    b.DoClick = function() if fn then fn(b) end end
    return b
end

-- octets occupés par les n premiers caractères (utf8.offset de GMod lève une erreur en fin de chaîne)
local function Octets(v, n)
    local o, k = 0, 0
    while k < n and o < #v do
        local b = string.byte(v, o + 1)
        o = o + ((b >= 240 and 4) or (b >= 224 and 3) or (b >= 192 and 2) or 1)
        k = k + 1
    end
    return math.min(o, #v)
end
-- longueur maximale d'un champ (DTextEntry n'en a pas) : la frappe s'arrête au plafond, un collage trop
-- long est coupé (en caractères, jamais au milieu d'une lettre accentuée)
local function Limiter(e, max)
    e.AllowInput = function(s) return (utf8.len(s:GetValue() or "") or 0) >= max end
end
local function Couper(e, max)
    local v = e:GetValue() or ""
    if (utf8.len(v) or #v) <= max then return end
    e:SetText(string.sub(v, 1, Octets(v, max)))
    e:SetCaretPos(max)
end

-- Tous les champs se remplissent par SetText : DTextEntry:SetValue ne fait RIEN tant que le champ a le
-- focus clavier (la barre d'outils, le changement de chapitre en pleine frappe resteraient sans effet).
local ATELIER = {}

function ATELIER:Init()
    local W, H = math.min(ScrW() - S(80), S(1560)), math.min(ScrH() - S(80), S(880))
    self:SetSize(W, H)
    self:Center()
    self:MakePopup()
    self.brouillons = {}       -- [id] = { titre, couleur, texte, sale }
    self.apercu = { pages = {}, i = 1 }
    self.msg = ""
    self.txtSous = "Académie de " .. (LIV.Etat.faction or "Konoha") .. "  ·  ce que vous écrivez ici, tout le village le lit"
    self:Construire()
    self:Selectionner(LIV.Etat.chapitres[1] and LIV.Etat.chapitres[1].id)
    LIV.SurReponse = function(ok, msg)
        if not IsValid(self) then return end
        self.msg, self.msgOk, self.msgT = msg, ok, RealTime()
    end
end

function ATELIER:OnRemove()
    LIV.SurReponse = nil
    hook.Remove("Think", "ARK_Atelier_Suivre")
end

function ATELIER:Paint(w, h)
    draw.RoundedBox(S(14), S(6), S(10), w, h, C(0, 0, 0, 140))
    Papier(0, 0, w, h)
    surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 160)
    surface.DrawOutlinedRect(S(10), S(10), w - S(20), h - S(20), 2)
    draw.SimpleText("ATELIER DU MANUEL", "ArkAtelier_T", S(34), S(22), ENCRE)
    draw.SimpleText(self.txtSous, "ArkAtelier_S", S(36), S(68), ENCRE_PALE)
    -- séparations à l'encre
    surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 50)
    surface.DrawRect(self.xMilieu - S(14), S(110), 1, h - S(140))
    surface.DrawRect(self.xDroite - S(14), S(110), 1, h - S(140))
    -- message du serveur (jamais de refus muet)
    if self.msg ~= "" and RealTime() - (self.msgT or 0) < 6 then
        local c = self.msgOk and C(44, 108, 62) or C(158, 38, 34)
        draw.SimpleText(self.msg, "ArkAtelier_B", w - S(40), S(30), c, TEXT_ALIGN_RIGHT)
    end
    -- aperçu de la vraie page
    local ax, ay, aw, ah = self.ax, self.ay, self.aw, self.ah
    draw.RoundedBox(S(4), ax + S(5), ay + S(7), aw, ah, C(0, 0, 0, 70))
    local p = self.apercu.pages[self.apercu.i]
    if p and self.apercu.mat then
        surface.SetMaterial(self.apercu.mat)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(ax, ay, aw, ah)
    else
        Papier(ax, ay, aw, ah, 240)
    end
    draw.SimpleText(self.txtApercu or "", "ArkAtelier_P", ax + aw / 2, ay + ah + S(10), ENCRE_PALE, TEXT_ALIGN_CENTER)
end

function ATELIER:Construire()
    local W, H = self:GetSize()
    local haut = S(118)
    -- ── colonne de gauche : les chapitres ──
    local gw = S(300)
    self.liste = vgui.Create("DScrollPanel", self)
    self.liste:SetPos(S(30), haut)
    self.liste:SetSize(gw, H - haut - S(150))
    local barre = self.liste:GetVBar()
    barre:SetWide(S(6))
    barre.Paint = function() end
    barre.btnUp.Paint, barre.btnDown.Paint = function() end, function() end
    barre.btnGrip.Paint = function(_, w, h) draw.RoundedBox(S(3), 0, 0, w, h, C(158, 38, 34, 170)) end

    local y = H - S(146)
    Bouton(self, "+ Nouveau chapitre", function() self.attendreNouveau = true self:Envoyer("creer", { titre = "Nouveau chapitre", couleur = (#LIV.Etat.chapitres % #LIV.COULEURS) + 1, texte = "" }) end,
        { gras = true, couleur = ROUGE }):SetPos(S(30), y)
    local bMonter = Bouton(self, "Monter", function() self:Deplacer(-1) end)
    bMonter:SetPos(S(30), y + S(44))
    local bDesc = Bouton(self, "Descendre", function() self:Deplacer(1) end)
    bDesc:SetPos(S(30) + bMonter:GetWide() + S(6), y + S(44))
    Bouton(self, "Supprimer", function() self:Supprimer() end, { couleur = ROUGE }):SetPos(S(30), y + S(88))

    -- ── centre : titre, couleur, outils, texte ──
    self.xMilieu = S(30) + gw + S(40)
    local mx = self.xMilieu
    self.xDroite = math.floor(W - S(30) - S(430))
    local mw = self.xDroite - S(40) - mx
    self.titre = vgui.Create("DTextEntry", self)
    self.titre:SetPos(mx, haut)
    self.titre:SetSize(mw - S(300), S(42))
    self.titre:SetFont("ArkAtelier_B")
    self.titre:SetPaintBackground(false)
    self.titre.Paint = function(s, w, h)
        surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 70)
        surface.DrawRect(0, h - 2, w, 2)
        s:DrawTextEntryText(ENCRE, ROUGE, ENCRE)
        if s:GetValue() == "" then draw.SimpleText("Titre du chapitre", "ArkAtelier_B", S(4), h / 2, C(108, 92, 76, 120), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end
    Limiter(self.titre, LIV.TITRE_MAX)
    self.titre.OnChange = function(e) if self.remplir then return end Couper(e, LIV.TITRE_MAX) self:Sale() end

    -- couleurs du chapitre
    self.pastilles = {}
    for i, k in ipairs(LIV.COULEURS) do
        local p = vgui.Create("DButton", self)
        p:SetText("")
        p:SetSize(S(28), S(28))
        p:SetPos(mx + mw - S(290) + (i - 1) * S(36), haut + S(8))
        p.Paint = function(s, w, h)
            local sel = self.couleur == i
            draw.RoundedBox(w / 2, 0, 0, w, h, C(k[1], k[2], k[3]))
            if sel then
                surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 255)
                surface.DrawOutlinedRect(-2, -2, w + 4, h + 4, 2)
            elseif s:IsHovered() then
                draw.RoundedBox(w / 2, 0, 0, w, h, C(255, 255, 255, 40))
            end
        end
        p.DoClick = function() self.couleur = i self:Sale() end
        self.pastilles[i] = p
    end

    -- barre d'outils : insère la syntaxe au curseur
    local outils = {
        { "Titre", "# " }, { "Sous-titre", "## " }, { "Liste", "- " }, { "Numérotée", "1. " }, { "Citation", "> " },
        { "À retenir", "!! " }, { "Image / vidéo", "mediatheque" }, { "Pinceau", "---" }, { "Page", "===" },
    }
    local ox = mx
    for _, o in ipairs(outils) do
        local b = Bouton(self, o[1], function()
            if o[2] == "mediatheque" then self:Mediatheque() else self:Inserer(o[2]) end
        end, { couleur = o[2] == "mediatheque" and ROUGE or ENCRE_PALE, gras = o[2] == "mediatheque" })
        b:SetPos(ox, haut + S(54))
        ox = ox + b:GetWide()
    end

    self.texte = vgui.Create("DTextEntry", self)
    self.texte:SetPos(mx, haut + S(98))
    self.texte:SetSize(mw, H - haut - S(98) - S(60))
    self.texte:SetMultiline(true)
    self.texte:SetFont("ArkAtelier_E")
    self.texte:SetVerticalScrollbarEnabled(true)
    Limiter(self.texte, LIV.TEXTE_MAX)
    self.texte.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, C(255, 252, 244, 150))
        surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 60)
        surface.DrawRect(S(2), 0, 1, h)
        s:DrawTextEntryText(ENCRE, ROUGE, ENCRE)
    end
    self.texte.OnChange = function(e) if self.remplir then return end Couper(e, LIV.TEXTE_MAX) self:Sale() end
    self.compteur = vgui.Create("DLabel", self)
    self.compteur:SetPos(mx, H - S(52))
    self.compteur:SetSize(mw, S(24))
    self.compteur:SetFont("ArkAtelier_P")
    self.compteur:SetTextColor(ENCRE_PALE)

    -- ── droite : l'aperçu, la navigation, enregistrer ──
    local dx = self.xDroite
    self.aw = S(400)
    self.ah = math.floor(self.aw * LIV.PAGE_H / LIV.PAGE_W)
    if self.ah > H - haut - S(150) then
        self.ah = H - haut - S(150)
        self.aw = math.floor(self.ah * LIV.PAGE_W / LIV.PAGE_H)
    end
    self.ax, self.ay = dx + (S(430) - self.aw) / 2, haut
    local prec = Bouton(self, "‹ page", function() self:Feuilleter(-1) end, { couleur = ENCRE_PALE })
    prec:SetPos(self.ax, self.ay + self.ah + S(30))
    local suiv = Bouton(self, "page ›", function() self:Feuilleter(1) end, { couleur = ENCRE_PALE })
    suiv:SetPos(self.ax + self.aw - suiv:GetWide(), self.ay + self.ah + S(30))
    local enr = Bouton(self, "ENREGISTRER", function() self:Enregistrer() end, { plein = ROUGE, w = S(200), h = S(46) })
    enr:SetPos(W - S(30) - S(200), H - S(70))
    local fer = Bouton(self, "Fermer", function() self:Fermer() end)
    fer:SetPos(W - S(30) - S(200) - fer:GetWide() - S(10), H - S(64))
    self:RemplirListe()
end

function ATELIER:RemplirListe()
    self.liste:Clear()
    -- la colonne des numéros prend la largeur du plus long (VIII, XXVIII…)
    surface.SetFont("ArkAtelier_S")
    local large = 0
    for i = 1, #LIV.Etat.chapitres do large = math.max(large, (surface.GetTextSize(LIV.Romain(i)))) end
    local tx = S(16) + large + S(14)
    for i, ch in ipairs(LIV.Etat.chapitres) do
        local l = self.liste:Add("DButton")
        l:Dock(TOP)
        l:DockMargin(0, 0, S(8), S(4))
        l:SetTall(S(46))
        l:SetText("")
        local k = LIV.COULEURS[ch.couleur] or LIV.COULEURS[1]
        local titre = ch.titre
        local num = LIV.Romain(i)
        l.Paint = function(s, w, h)
            local sel = self.selection == ch.id
            if sel or s:IsHovered() then draw.RoundedBox(S(6), 0, 0, w, h, C(k[1], k[2], k[3], sel and 40 or 18)) end
            draw.RoundedBox(S(3), 0, S(8), S(5), h - S(16), C(k[1], k[2], k[3]))
            draw.SimpleText(num, "ArkAtelier_S", S(16), h / 2, C(k[1], k[2], k[3]), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(titre, sel and "ArkAtelier_B" or "ArkAtelier_N", tx, h / 2, ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if self.brouillons[ch.id] and self.brouillons[ch.id].sale then
                draw.SimpleText("•", "ArkAtelier_B", w - S(14), h / 2, ROUGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        l.DoClick = function() self:Selectionner(ch.id) end
    end
end

--- La barre de défilement native du grand champ (noire) est recouverte du papier du champ ;
--- invisible, elle défile toujours à la molette.
function ATELIER:PaintOver(w, h)
    local e = self.texte
    if not IsValid(e) or not e:IsVisible() then return end
    local tx, ty = e:GetPos()
    local tw, th = e:GetSize()
    local bw = S(20)
    Papier(tx + tw - bw, ty + S(4), bw - S(2), th - S(8))
    surface.SetDrawColor(255, 252, 244, 150)
    surface.DrawRect(tx + tw - bw, ty + S(4), bw - S(2), th - S(8))
end

function ATELIER:Chapitre(id)
    for i, c in ipairs(LIV.Etat.chapitres) do if c.id == id then return c, i end end
end

function ATELIER:Selectionner(id)
    -- on garde le brouillon du chapitre qu'on quitte (rien n'est perdu en changeant)
    self:Garder()
    local ch = self:Chapitre(id)
    self.selection = id
    -- remplissage par le code : les champs ne doivent pas se croire modifiés à moitié (titre neuf, texte ancien)
    self.remplir = true
    if not ch then
        self.titre:SetText("") self.texte:SetText("") self.couleur = 1
        self.remplir = nil
        self:Apercu()
        return
    end
    local b = self.brouillons[id]
    self.titre:SetText(b and b.titre or ch.titre or "")
    self.texte:SetText(b and b.texte or ch.texte or "")
    self.couleur = b and b.couleur or ch.couleur or 1
    self.remplir = nil
    self.apercu.i = 1
    self:Apercu()
end

function ATELIER:Garder()
    if not self.selection then return end
    local ch = self:Chapitre(self.selection)
    if not ch then return end
    local t, x, c = self.titre:GetValue(), self.texte:GetValue(), self.couleur
    local sale = t ~= ch.titre or x ~= ch.texte or c ~= ch.couleur
    self.brouillons[self.selection] = sale and { titre = t, texte = x, couleur = c, sale = true } or nil
end

function ATELIER:Sale()
    self:Garder()
    timer.Create("ARK_Atelier_Apercu", 0.35, 1, function() if IsValid(self) then self:Apercu() end end)
end

function ATELIER:Apercu()
    local ch = { titre = self.titre:GetValue(), couleur = self.couleur or 1, texte = self.texte:GetValue() }
    local _, idx = self:Chapitre(self.selection)
    self.apercu.pages = LIV.ApercuPages and LIV.ApercuPages(ch, idx or 1) or {}
    self.apercu.i = math.Clamp(self.apercu.i, 1, math.max(1, #self.apercu.pages))
    local p = self.apercu.pages[self.apercu.i]
    if p and LIV.DemanderApercu then self.apercu.mat = LIV.DemanderApercu(p) end
    self.txtApercu = "Aperçu  ·  page " .. self.apercu.i .. " / " .. #self.apercu.pages .. " du chapitre"
    local n = #(self.texte:GetValue() or "")
    self.compteur:SetText(n .. " / " .. LIV.TEXTE_MAX .. " caractères  ·  # titre   ## sous-titre   - liste   > citation   !! à retenir   --- pinceau   === page")
end

function ATELIER:Feuilleter(d)
    self.apercu.i = math.Clamp(self.apercu.i + d, 1, math.max(1, #self.apercu.pages))
    self:Apercu()
end

function ATELIER:Inserer(s)
    local e = self.texte
    local v = e:GetValue() or ""
    -- le curseur compte des caractères, la chaîne des octets (é, à, û en prennent deux)
    local n = utf8.len(v) or #v
    local pos = math.Clamp(e:GetCaretPos() or n, 0, n)
    local octet = Octets(v, pos)
    -- les marques de ligne vont en début de ligne
    local avant, apres = string.sub(v, 1, octet), string.sub(v, octet + 1)
    if string.match(s, "^[#%-!>1=]") and avant ~= "" and string.sub(avant, -1) ~= "\n" then s = "\n" .. s end
    e:SetText(avant .. s .. apres)
    e:SetCaretPos(pos + (utf8.len(s) or #s))
    e:RequestFocus()
    self:Sale()
end

function ATELIER:Envoyer(op, d)
    local blob = util.Compress(util.TableToJSON(d) or "{}") or ""
    if #blob == 0 or #blob > 65000 then self.msg, self.msgOk, self.msgT = "Texte trop long.", false, RealTime() return end
    net.Start(NET.Edition)
        net.WriteString(op)
        net.WriteUInt(#blob, 17)
        net.WriteData(blob, #blob)
    net.SendToServer()
end

function ATELIER:Enregistrer()
    if not self.selection then return end
    self:Garder()
    local b = self.brouillons[self.selection]
    if not b then self.msg, self.msgOk, self.msgT = "Rien à enregistrer.", true, RealTime() return end
    self:Envoyer("modifier", { id = self.selection, titre = b.titre, couleur = b.couleur, texte = b.texte })
    b.sale = false
    surface.PlaySound("slayn/arkaia/arkaia_papier/cachet_1.wav")
end

function ATELIER:Deplacer(d)
    local _, i = self:Chapitre(self.selection)
    if not i then return end
    local j = i + d
    local liste = LIV.Etat.chapitres
    if j < 1 or j > #liste then return end
    local ids = {}
    for k, c in ipairs(liste) do ids[k] = c.id end
    ids[i], ids[j] = ids[j], ids[i]
    self:Envoyer("ordre", { ids = ids })
end

function ATELIER:Supprimer()
    local ch = self:Chapitre(self.selection)
    if not ch then return end
    local W, H = self:GetSize()
    local v = vgui.Create("DPanel", self)
    v:SetSize(W, H)
    local question = "Retirer « " .. ch.titre .. " » du livre ?"
    v.Paint = function(_, w, h)
        surface.SetDrawColor(20, 14, 8, 170)
        surface.DrawRect(0, 0, w, h)
        local bw, bh = S(560), S(200)
        Papier(w / 2 - bw / 2, h / 2 - bh / 2, bw, bh)
        draw.SimpleText(question, "ArkAtelier_B", w / 2, h / 2 - S(50), ENCRE, TEXT_ALIGN_CENTER)
        draw.SimpleText("Tout le village le perdra.", "ArkAtelier_S", w / 2, h / 2 - S(16), ENCRE_PALE, TEXT_ALIGN_CENTER)
    end
    local oui = Bouton(v, "RETIRER", function() self:Envoyer("supprimer", { id = ch.id }) v:Remove() end, { plein = ROUGE, w = S(170), h = S(42) })
    oui:SetPos(W / 2 + S(20), H / 2 + S(30))
    local non = Bouton(v, "Annuler", function() v:Remove() end)
    non:SetPos(W / 2 - S(20) - non:GetWide(), H / 2 + S(34))
end

function ATELIER:Fermer()
    self:Garder()
    LIV.Brouillons = self.brouillons    -- on retrouve ses brouillons en rouvrant l'atelier
    self:Remove()
end

function ATELIER:Think()
    local e = input.IsKeyDown(KEY_ESCAPE)
    if e and not self.echap then
        if IsValid(self.media) then self.media:Remove() else self:Fermer() end
    end
    self.echap = e
    if gui.IsGameUIVisible() then gui.HideGameUI() end
end

-- ── LA MÉDIATHÈQUE : les images et vidéos de la page Cours du hub ─────────────
-- L'Académie y dépose déjà ses schémas et ses vidéos pour le tableau de classe. On choisit
-- ici par la vignette au lieu de recopier une adresse ; une adresse d'image du hub collée à
-- la main reste possible en bas (images de la Gazette, des examens…).
local TRI = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }   -- triangle de lecture, réutilisé

local function Raccourcir(txt, police, largeur)
    surface.SetFont(police)
    if surface.GetTextSize(txt) <= largeur then return txt end
    local car = {}
    for c in string.gmatch(txt, utf8.charpattern) do car[#car + 1] = c end
    for n = #car - 1, 1, -1 do
        local s = table.concat(car, "", 1, n) .. "…"
        if surface.GetTextSize(s) <= largeur then return s end
    end
    return "…"
end

--- Un titre de cours devient une légende : sans crochets ni parenthèses (ils fermeraient la syntaxe).
local function Legende(t) return string.Trim((tostring(t or ""):gsub("[%[%]%(%)]", " "):gsub("%s+", " "))) end

function ATELIER:Mediatheque()
    if IsValid(self.media) then self.media:Remove() end
    local W, H = self:GetSize()
    local v = vgui.Create("DPanel", self)
    v:SetSize(W, H)
    self.media = v
    v.filtre = "tout"
    local bx, by, bw, bh = S(70), S(46), W - S(140), H - S(92)
    v.Paint = function(_, w, h)
        surface.SetDrawColor(20, 14, 8, 200)
        surface.DrawRect(0, 0, w, h)
        draw.RoundedBox(S(12), bx + S(6), by + S(10), bw, bh, C(0, 0, 0, 120))
        Papier(bx, by, bw, bh)
        surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 150)
        surface.DrawOutlinedRect(bx + S(8), by + S(8), bw - S(16), bh - S(16), 2)
        draw.SimpleText("MÉDIATHÈQUE DU HUB", "ArkAtelier_T", bx + S(34), by + S(20), ENCRE)
        draw.SimpleText("Les images et les vidéos de la page Cours du hub  ·  un clic les place dans le chapitre",
            "ArkAtelier_S", bx + S(36), by + S(68), ENCRE_PALE)
        local etat = not LIV.Medias and "Chargement de la médiathèque..."
            or (#(v.liste or {}) == 0 and (v.filtre == "tout" and "Rien sur la page Cours du hub pour l'instant." or "Rien dans cette catégorie."))
        if etat then draw.SimpleText(etat, "ArkAtelier_B", bx + bw / 2, by + bh / 2, ENCRE_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
        draw.SimpleText("Pour en ajouter : hub  ›  Cours  ›  déposer une image ou une vidéo. Elle arrive ici quelques minutes après.",
            "ArkAtelier_P", bx + S(36), by + bh - S(104), ENCRE_PALE)
        if v.msg and RealTime() - v.msgT < 5 then
            draw.SimpleText(v.msg, "ArkAtelier_B", bx + bw - S(36), by + S(30), C(158, 38, 34), TEXT_ALIGN_RIGHT)
        end
    end

    -- filtres
    local fx = bx + bw - S(36)
    for i = 3, 1, -1 do
        local nom = ({ "tout", "image", "video" })[i]
        local b = Bouton(v, ({ "Tout", "Images", "Vidéos" })[i], function() v.filtre = nom v:Remplir() end, { couleur = ENCRE_PALE })
        fx = fx - b:GetWide()
        b:SetPos(fx, by + S(66))
        local p0 = b.Paint
        b.Paint = function(s, w, h)
            if v.filtre == nom then draw.RoundedBox(S(5), 0, 0, w, h, C(158, 38, 34, 34)) end
            p0(s, w, h)
        end
    end

    -- la grille
    local gx, gy = bx + S(34), by + S(118)
    local gw, gh = bw - S(68), bh - S(118) - S(116)
    local sc = vgui.Create("DScrollPanel", v)
    sc:SetPos(gx, gy)
    sc:SetSize(gw, gh)
    local barre = sc:GetVBar()
    barre:SetWide(S(6))
    barre.Paint = function() end
    barre.btnUp.Paint, barre.btnDown.Paint = function() end, function() end
    barre.btnGrip.Paint = function(_, w, h) draw.RoundedBox(S(3), 0, 0, w, h, C(158, 38, 34, 170)) end
    local grille = vgui.Create("DIconLayout", sc)
    grille:Dock(FILL)
    grille:SetSpaceX(S(14))
    grille:SetSpaceY(S(14))
    local nCol = math.max(1, math.floor((gw - S(10) + S(14)) / (S(250) + S(14))))
    local cw = math.floor((gw - S(10) - (nCol - 1) * S(14)) / nCol)
    local ih = math.floor(cw * 9 / 16)
    local ch = ih + S(46)

    local atelier = self
    local function Placer(txt)
        atelier:Inserer(txt)
        v:Remove()
    end

    function v:Remplir()
        grille:Clear()
        self.liste = {}
        for _, m in ipairs(LIV.Medias or {}) do
            local _, genre = LIV.MediaCours(m.url)
            if genre and (self.filtre == "tout" or self.filtre == genre) then self.liste[#self.liste + 1] = m end
        end
        for _, m in ipairs(self.liste) do
            local _, genre = LIV.MediaCours(m.url)
            local carte = grille:Add("DButton")
            carte:SetText("")
            carte:SetSize(cw, ch)
            local titre = Raccourcir(m.titre ~= "" and m.titre or "Sans titre", "ArkAtelier_N", cw - S(16))
            local video = genre == "video"
            carte.s = 0
            carte.Paint = function(s, w, h)
                s.s = Lerp(FrameTime() * 14, s.s, s:IsHovered() and 1 or 0)
                draw.RoundedBox(S(6), 0, 0, w, h, C(255, 252, 244, 200 + 55 * s.s))
                local im = LIV.ChargerImage and LIV.ChargerImage(m.url, true)
                local x0, y0, iw = S(6), S(6), w - S(12)
                local ihh = ih - S(6)
                if im and im.etat == "ok" and im.mat then
                    surface.SetMaterial(im.mat)
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.DrawTexturedRect(x0, y0, iw, ihh)
                else
                    draw.RoundedBox(S(3), x0, y0, iw, ihh, C(228, 216, 192))
                    draw.SimpleText(im and im.etat == "ko" and "aperçu indisponible" or "...", "ArkAtelier_P",
                        x0 + iw / 2, y0 + ihh / 2, ENCRE_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                if video then
                    local cx, cy, r = x0 + iw / 2, y0 + ihh / 2, S(22)
                    draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, C(250, 244, 230, 225))
                    draw.NoTexture()
                    surface.SetDrawColor(158, 38, 34, 255)
                    TRI[1].x, TRI[1].y = cx - S(7), cy - S(11)
                    TRI[2].x, TRI[2].y = cx + S(12), cy
                    TRI[3].x, TRI[3].y = cx - S(7), cy + S(11)
                    surface.DrawPoly(TRI)
                    draw.RoundedBox(S(4), x0 + S(8), y0 + S(8), S(64), S(24), C(158, 38, 34, 235))
                    draw.SimpleText("VIDÉO", "ArkAtelier_P", x0 + S(40), y0 + S(20), C(250, 240, 222), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                draw.SimpleText(titre, s:IsHovered() and "ArkAtelier_B" or "ArkAtelier_N", S(8), ih + S(20), ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if s.s > 0.01 then
                    surface.SetDrawColor(158, 38, 34, 220 * s.s)
                    surface.DrawOutlinedRect(0, 0, w, h, 2)
                end
            end
            carte.DoClick = function()
                Placer("![" .. Legende(m.titre) .. "](" .. m.url .. ")")
            end
        end
        grille:InvalidateLayout(true)
    end

    -- une adresse d'image du hub collée à la main
    local ex = bx + S(36)
    local ey = by + bh - S(72)
    local entree = vgui.Create("DTextEntry", v)
    entree:SetPos(ex, ey)
    entree:SetSize(bw - S(36) * 2 - S(420), S(40))
    entree:SetFont("ArkAtelier_N")
    entree.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, C(255, 252, 244, 170))
        s:DrawTextEntryText(ENCRE, ROUGE, ENCRE)
        if s:GetValue() == "" and not s:HasFocus() then
            draw.SimpleText("ou collez l'adresse d'une image du hub (https://hub.arkaia-community.com/...)", "ArkAtelier_N",
                S(10), h / 2, C(108, 92, 76, 140), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    local ins = Bouton(v, "Insérer l'adresse", function()
        local url = LIV.ImageOK(entree:GetValue())
        if not url then v.msg, v.msgT = "Adresse refusée : seulement le hub de l'Académie.", RealTime() return end
        Placer("![](" .. url .. ")")
    end, { gras = true, couleur = ROUGE })
    ins:SetPos(ex + entree:GetWide() + S(12), ey + S(2))
    local fer = Bouton(v, "Fermer", function() v:Remove() end)
    fer:SetPos(bx + bw - S(36) - fer:GetWide(), ey + S(4))

    v:Remplir()
    net.Start(NET.Medias)
    net.SendToServer()
end

vgui.Register("ArkLivreAtelier", ATELIER, "EditablePanel")

--- Appelé par le bouton « Rédiger » du livre.
function LIV.OuvrirAtelier()
    if IsValid(LIV.AtelierOuvert) then LIV.AtelierOuvert:Remove() end
    local a = vgui.Create("ArkLivreAtelier")
    a.brouillons = LIV.Brouillons or a.brouillons
    a:Selectionner(a.selection)
    LIV.AtelierOuvert = a
    a.versionVue = LIV.Etat.version
    -- le livre a été republié : l'atelier recharge sa liste (sans perdre les brouillons) ; hook
    -- posé le temps que l'atelier est ouvert
    hook.Add("Think", "ARK_Atelier_Suivre", function()
        if not IsValid(a) then hook.Remove("Think", "ARK_Atelier_Suivre") return end
        if a.versionVue ~= LIV.Etat.version then
            a.versionVue = LIV.Etat.version
            a:RemplirListe()
            if a.attendreNouveau or not a:Chapitre(a.selection) then
                a.attendreNouveau = nil
                local dernier = LIV.Etat.chapitres[#LIV.Etat.chapitres]
                a:Selectionner(dernier and dernier.id)
            end
        end
    end)
end

-- la médiathèque reçue du serveur (images et vidéos de la page Cours du hub)
net.Receive(NET.Medias, function()
    local n = net.ReadUInt(17)
    local liste = {}
    if n and n > 0 then
        liste = util.JSONToTable(util.Decompress(net.ReadData(n) or "", 400000) or "") or {}
    end
    local propre = {}
    for _, m in ipairs(istable(liste) and liste or {}) do
        local url = istable(m) and LIV.ImageOK(m.url)
        if url and LIV.MediaCours(url) then
            propre[#propre + 1] = { titre = tostring(m.titre or ""), matiere = tostring(m.matiere or ""), url = url }
        end
    end
    LIV.Medias = propre
    local a = LIV.AtelierOuvert
    if IsValid(a) and IsValid(a.media) then a.media:Remplir() end
end)

