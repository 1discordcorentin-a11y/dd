-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_blocnotes.lua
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
--  LE BLOC-NOTES (client) — noter vite pendant un oral, une négociation, un cours
--
--  Un bloc à spirale posé sur le côté de l'écran : la scène reste visible (aucun
--  voile). Plusieurs feuillets, un titre chacun, écrits à la main (Caveat).
--  ÉPINGLER le rend au jeu : le bloc reste affiché, plus petit, sans prendre ni la
--  souris ni le clavier — on bouge, on parle, on relit. La même touche (menu des
--  touches) ou !notes le reprend pour écrire.
--
--  Chaque frappe est gardée : le bloc part au serveur 2,5 s après la dernière, et
--  à chaque fermeture ou épinglage. Il appartient au PERSONNAGE.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.Livre = ARK_ACADEMY.Livre or {}
local LIV = ARK_ACADEMY.Livre
local NET = LIV.NET
local BLOC = LIV.BLOC

local function S(v) return math.max(1, math.floor(v * ScrH() / 1080)) end
-- 08/12 (chargement du jeu) : ces images etaient decodees par chaque joueur au chargement. Chacune l'est
-- maintenant a son premier dessin.
local CHEMINS_PARESSEUX = {
    MAT_PAPIER = { "slayn/arkaia/arkaia_livre/arkaia_livre_papier.png", "smooth noclamp" },
    MAT_CUIR = { "slayn/arkaia/arkaia_livre/arkaia_livre_cuir.png", "smooth noclamp" },
    MAT_PINCEAU = { "slayn/arkaia/arkaia_livre/arkaia_livre_pinceau.png", "smooth" },
}
local MATS_PARESSEUX = setmetatable({}, { __index = function(t, k)
    local c = CHEMINS_PARESSEUX[k]
    if not c then return nil end
    local m = Material(c[1], c[2])
    rawset(t, k, m)
    return m
end })
local ENCRE, ENCRE_PALE = Color(38, 30, 24), Color(108, 92, 76)
local ROUGE, OR = Color(158, 38, 34), Color(214, 176, 98)
local BLEU_LIGNE = Color(70, 110, 160)
local _c = Color(0, 0, 0)
local function C(r, g, b, a) _c.r, _c.g, _c.b, _c.a = r, g, b, a or 255 return _c end

local function Polices()
    surface.CreateFont("ArkBloc_T", { font = "Chinese Rocks Rg", size = S(34), weight = 500, extended = true, antialias = true })
    surface.CreateFont("ArkBloc_Titre", { font = "Poppins", size = S(19), weight = 700, extended = true, antialias = true })
    surface.CreateFont("ArkBloc_E", { font = "Caveat", size = S(30), weight = 700, extended = true, antialias = true })
    surface.CreateFont("ArkBloc_B", { font = "Poppins", size = S(17), weight = 700, extended = true, antialias = true })
    surface.CreateFont("ArkBloc_N", { font = "Poppins", size = S(17), weight = 500, extended = true, antialias = true })
    surface.CreateFont("ArkBloc_P", { font = "Poppins", size = S(15), weight = 500, extended = true, antialias = true })
end
Polices()
hook.Add("OnScreenSizeChanged", "ARK_BlocNotes_Polices", Polices)

-- ── Le contenu ─────────────────────────────────────────────────────────────
local Bloc = { feuillets = nil, sale = false }   -- feuillets = nil : pas encore reçu du serveur
LIV.Bloc = Bloc
local Panneau                                    -- le bloc à l'écran

--- Octets occupés par les n premiers caractères (le curseur compte des caractères).
local function Octets(v, n)
    local o, k = 0, 0
    while k < n and o < #v do
        local b = string.byte(v, o + 1)
        o = o + ((b >= 240 and 4) or (b >= 224 and 3) or (b >= 192 and 2) or 1)
        k = k + 1
    end
    return math.min(o, #v)
end

local function Envoyer()
    timer.Remove("ARK_BlocNotes_Ecrire")
    if not Bloc.feuillets or not Bloc.sale then return end
    local blob = util.Compress(util.TableToJSON({ feuillets = Bloc.feuillets }) or "{}") or ""
    if #blob == 0 or #blob > LIV.BLOB_MAX then
        if IsValid(Panneau) then Panneau.etat, Panneau.etatOk = "Bloc trop plein : retirez un feuillet", false end
        return
    end
    net.Start(NET.BlocNotes)
        net.WriteUInt(1, 2)
        net.WriteUInt(#blob, 17)
        net.WriteData(blob, #blob)
    net.SendToServer()
    Bloc.sale = false
    if IsValid(Panneau) then Panneau.etat, Panneau.etatOk = "Enregistré", true end
end
local function PlusTard()
    Bloc.sale = true
    timer.Create("ARK_BlocNotes_Ecrire", 2.5, 1, Envoyer)
end

local function Feuillet()
    local t = os.time()
    return { titre = "Notes du " .. os.date("%d/%m", t), texte = "", cree = t, maj = t }
end

--- Toujours relu au serveur : le bloc suit le PERSONNAGE joué, pas le joueur.
function LIV.BlocRelire()
    Envoyer()
    Bloc.feuillets = nil
    net.Start(NET.BlocNotes)
        net.WriteUInt(0, 2)
    net.SendToServer()
end
-- le cahier ninja (ark_cahier) montre et écrit ces mêmes feuillets, par ces mêmes portes
LIV.BlocEnvoyer, LIV.BlocPlusTard, LIV.BlocFeuillet = Envoyer, PlusTard, Feuillet

net.Receive(NET.BlocNotes, function()
    local n = net.ReadUInt(17)
    local t = (n and n > 0) and util.JSONToTable(util.Decompress(net.ReadData(n) or "", 400000) or "") or {}
    local liste = {}
    for _, f in ipairs(istable(t) and istable(t.feuillets) and t.feuillets or {}) do
        if istable(f) then
            liste[#liste + 1] = { titre = tostring(f.titre or ""), texte = tostring(f.texte or ""),
                                  cree = tonumber(f.cree) or os.time(), maj = tonumber(f.maj) or os.time() }
        end
    end
    if #liste == 0 then liste[1] = Feuillet() end
    Bloc.feuillets, Bloc.sale = liste, false
    if IsValid(Panneau) then Panneau:Charger(true) end
end)

-- ── Le bloc à l'écran ──────────────────────────────────────────────────────
local function Bouton(parent, texte, fn, opts)
    opts = opts or {}
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    surface.SetFont(opts.gras and "ArkBloc_B" or "ArkBloc_N")
    local tw, th = surface.GetTextSize(texte)
    b:SetSize(opts.w or (tw + S(18)), opts.h or (th + S(14)))
    b.s = 0
    b.texte = texte
    b.Paint = function(self, w, h)
        self.s = Lerp(FrameTime() * 14, self.s, self:IsHovered() and 1 or 0)
        local c = opts.couleur or ENCRE
        draw.SimpleText(self.texte, opts.gras and "ArkBloc_B" or "ArkBloc_N", w / 2, h / 2, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if self.s > 0.01 then
            surface.SetMaterial(MATS_PARESSEUX.MAT_PINCEAU)
            surface.SetDrawColor(c.r, c.g, c.b, 190 * self.s)
            surface.DrawTexturedRect(S(6), h - S(7), (w - S(12)) * self.s, S(6))
        end
    end
    b.DoClick = function() if fn then fn(b) end end
    return b
end

--- Le bouton prend la largeur de son texte (le texte est dessiné à la main).
local function Elargir(b)
    surface.SetFont("ArkBloc_N")
    b:SetWide(surface.GetTextSize(b.texte) + S(18))
end

local PANEL = {}
local HAUT_TETE = 86            -- bandeau de cuir et spirale (avant mise à l'échelle)

function PANEL:Init()
    self.W, self.H = S(520), math.min(ScrH() - S(140), S(760))
    self.Hepingle = S(380)
    self:SetSize(self.W, self.H)
    local x, y = ScrW() - self.W - S(48), math.floor((ScrH() - self.H) / 2)
    local pos = cookie.GetString("ark_blocnotes_pos", "")
    local cx, cy = string.match(pos, "^(%-?%d+),(%-?%d+)$")
    if cx then x, y = tonumber(cx), tonumber(cy) end
    self:SetPos(math.Clamp(x, 0, ScrW() - self.W), math.Clamp(y, 0, ScrH() - self.H))
    self:MakePopup()
    self.mode = "ecriture"
    self.i = 1
    self.t0 = RealTime()
    self.etat, self.etatOk = "", true
    self.echap = input.IsKeyDown(KEY_ESCAPE)
    self:Construire()
    if Bloc.feuillets then self:Charger(true) end
end

function PANEL:Construire()
    local W, H = self.W, self.H
    local th = S(HAUT_TETE)
    local m = S(26)
    -- navigation entre feuillets
    self.prec = Bouton(self, "‹", function() self:Aller(-1) end, { gras = true, couleur = ENCRE_PALE, w = S(34) })
    self.prec:SetPos(m, th + S(14))
    self.suiv = Bouton(self, "›", function() self:Aller(1) end, { gras = true, couleur = ENCRE_PALE, w = S(34) })
    self.suiv:SetPos(W - m - S(34) - S(120), th + S(14))
    self.nouveau = Bouton(self, "+ Feuillet", function() self:Nouveau() end, { gras = true, couleur = ROUGE, w = S(120) })
    self.nouveau:SetPos(W - m - S(120), th + S(14))

    self.titre = vgui.Create("DTextEntry", self)
    self.titre:SetPos(m + S(40), th + S(12))
    self.titre:SetSize(W - m * 2 - S(40) - S(34) - S(126), S(34))
    self.titre:SetFont("ArkBloc_Titre")
    self.titre:SetPaintBackground(false)
    self.titre.Paint = function(s, w, h)
        surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 60)
        surface.DrawRect(0, h - 2, w, 2)
        s:DrawTextEntryText(ENCRE, ROUGE, ENCRE)
        if s:GetValue() == "" then draw.SimpleText("Titre du feuillet", "ArkBloc_Titre", S(4), h / 2, C(108, 92, 76, 120), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end
    self.titre.AllowInput = function(s) return (utf8.len(s:GetValue() or "") or 0) >= BLOC.TITRE_MAX end
    self.titre.OnChange = function() self:Modifie() end

    -- la page
    local ty = th + S(80)
    self.texte = vgui.Create("DTextEntry", self)
    self.texte:SetPos(m + S(34), ty)
    self.texte:SetSize(W - m * 2 - S(34), H - ty - S(62))
    self.texte:SetMultiline(true)
    self.texte:SetFont("ArkBloc_E")
    self.texte:SetVerticalScrollbarEnabled(true)
    self.texte:SetPaintBackground(false)
    self.texte.Paint = function(s, w, h)
        s:DrawTextEntryText(ENCRE, ROUGE, ENCRE)
        if s:GetValue() == "" and not s:HasFocus() and self.mode == "ecriture" then
            draw.SimpleText("Écrivez ici…", "ArkBloc_E", S(4), S(2), C(108, 92, 76, 110))
        end
    end
    self.texte.AllowInput = function(s) return (utf8.len(s:GetValue() or "") or 0) >= BLOC.TEXTE_MAX end
    self.texte.OnChange = function() self:Modifie() end

    -- pied
    self.suppr = Bouton(self, "Supprimer", function(b) self:Supprimer(b) end, { couleur = ROUGE })
    self.suppr:SetPos(m - S(6), H - S(50))
    self.fermer = Bouton(self, "Fermer", function() self:Fermer() end)
    self.fermer:SetPos(W - m - self.fermer:GetWide() + S(6), H - S(50))
    self.epingler = Bouton(self, "Épingler", function() self:Epingler() end, { gras = true, couleur = ROUGE })
    self.epingler:SetPos(W - m - self.fermer:GetWide() - self.epingler:GetWide() - S(4), H - S(50))
    self.boutons = { self.prec, self.suiv, self.nouveau, self.suppr, self.fermer, self.epingler }
end

--- Remplit les champs avec le feuillet courant (le code écrit : rien n'est « modifié »).
function PANEL:Charger(versLaFin)
    local f = Bloc.feuillets and Bloc.feuillets[self.i]
    if not f then self.i = 1 f = Bloc.feuillets and Bloc.feuillets[1] end
    if not f then return end
    self.remplir = true
    self.titre:SetText(f.titre)
    self.texte:SetText(f.texte)
    self.remplir = nil
    self.txtDate = "Feuillet " .. self.i .. " / " .. #Bloc.feuillets .. "  ·  " .. os.date("%d/%m à %H:%M", f.cree)
    if versLaFin then
        self.texte:SetCaretPos(utf8.len(f.texte) or #f.texte)
        if self.mode == "ecriture" then self.texte:RequestFocus() end
    end
end

--- Une frappe : on garde le feuillet, et il part au serveur un peu plus tard.
function PANEL:Modifie()
    if self.remplir or not Bloc.feuillets then return end
    local f = Bloc.feuillets[self.i]
    if not f then return end
    local t, x = self.titre:GetValue() or "", self.texte:GetValue() or ""
    -- un collage trop long est coupé (jamais au milieu d'une lettre accentuée)
    if (utf8.len(x) or #x) > BLOC.TEXTE_MAX then
        x = string.sub(x, 1, Octets(x, BLOC.TEXTE_MAX))
        self.remplir = true self.texte:SetText(x) self.remplir = nil
    end
    if (utf8.len(t) or #t) > BLOC.TITRE_MAX then
        t = string.sub(t, 1, Octets(t, BLOC.TITRE_MAX))
        self.remplir = true self.titre:SetText(t) self.remplir = nil
    end
    f.titre, f.texte, f.maj = t, x, os.time()
    self.etat, self.etatOk = "…", true
    PlusTard()
end

function PANEL:Aller(d)
    if not Bloc.feuillets then return end
    self.i = math.Clamp(self.i + d, 1, #Bloc.feuillets)
    self.confirmer = nil
    self:Charger(true)
end

function PANEL:Nouveau()
    if not Bloc.feuillets then return end
    if #Bloc.feuillets >= BLOC.FEUILLETS_MAX then
        self.etat, self.etatOk = BLOC.FEUILLETS_MAX .. " feuillets au plus", false
        return
    end
    Bloc.feuillets[#Bloc.feuillets + 1] = Feuillet()
    self.i = #Bloc.feuillets
    self:Charger(true)
    PlusTard()
    LIV.SonBloc("plume")
end

--- Retirer un feuillet demande deux clics : le premier arme, le second retire.
function PANEL:Supprimer(b)
    if not Bloc.feuillets then return end
    if not self.confirmer or RealTime() > self.confirmer then
        self.confirmer = RealTime() + 3
        b.texte = "Retirer ce feuillet ?"
        Elargir(b)
        return
    end
    self.confirmer = nil
    table.remove(Bloc.feuillets, self.i)
    if #Bloc.feuillets == 0 then Bloc.feuillets[1] = Feuillet() end
    self.i = math.Clamp(self.i, 1, #Bloc.feuillets)
    self:Charger(true)
    PlusTard()
    LIV.SonBloc("feuille")
end

--- Rend le jeu au joueur : le bloc reste affiché, plus petit, sans souris ni clavier.
function PANEL:Epingler()
    Envoyer()
    self.mode = "epingle"
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    self.texte:KillFocus()
    self.titre:KillFocus()
    for _, b in ipairs(self.boutons) do b:SetVisible(false) end
    self.titre:SetEditable(false)
    self.texte:SetEditable(false)
    self:SetTall(self.Hepingle)
    self.texte:SetTall(self.Hepingle - (S(HAUT_TETE) + S(80)) - S(40))
    -- épinglé, on ne fait pas défiler : la barre (grise, hors de la couverture de papier) disparaît
    self.texte:SetVerticalScrollbarEnabled(false)
    self.texte:GotoTextEnd()
    LIV.SonBloc("feuille")
end

--- Reprend la main pour écrire.
function PANEL:Ecrire()
    self.mode = "ecriture"
    self:SetTall(self.H)
    self.texte:SetTall(self.H - (S(HAUT_TETE) + S(80)) - S(62))
    self.texte:SetVerticalScrollbarEnabled(true)
    for _, b in ipairs(self.boutons) do b:SetVisible(true) end
    self.titre:SetEditable(true)
    self.texte:SetEditable(true)
    self:MakePopup()
    self:SetKeyboardInputEnabled(true)
    self:SetMouseInputEnabled(true)
    self.echap = input.IsKeyDown(KEY_ESCAPE)
    self:Charger(true)
end

function PANEL:Fermer()
    if self.fin then return end
    Envoyer()
    self.fin = RealTime()
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    -- le fond s'efface en fondu ; les champs (dessinés par le moteur) partent tout de suite
    for _, c in ipairs(self:GetChildren()) do c:SetVisible(false) end
    LIV.SonBloc("feuille")
end

function PANEL:OnMousePressed(code)
    if code ~= MOUSE_LEFT or self.mode ~= "ecriture" then return end
    local _, my = self:CursorPos()
    if my <= S(HAUT_TETE) then
        local mx2, my2 = input.GetCursorPos()
        local x, y = self:GetPos()
        self.tire = { dx = mx2 - x, dy = my2 - y }
        self:MouseCapture(true)
    end
end

function PANEL:OnMouseReleased(code)
    if not self.tire then return end
    self.tire = nil
    self:MouseCapture(false)
    local x, y = self:GetPos()
    cookie.Set("ark_blocnotes_pos", x .. "," .. y)
end

function PANEL:Think()
    if self.fin then
        if RealTime() - self.fin > 0.18 then self:Remove() end
        return
    end
    if self.tire then
        local mx, my = input.GetCursorPos()
        self:SetPos(math.Clamp(mx - self.tire.dx, 0, ScrW() - self:GetWide()), math.Clamp(my - self.tire.dy, 0, ScrH() - self:GetTall()))
    end
    if self.mode == "ecriture" then
        local e = input.IsKeyDown(KEY_ESCAPE)
        if e and not self.echap then self:Fermer() end
        self.echap = e
        if gui.IsGameUIVisible() then gui.HideGameUI() end
    end
    if self.confirmer and RealTime() > self.confirmer then
        self.confirmer = nil
        self.suppr.texte = "Supprimer"
        Elargir(self.suppr)
    end
end

-- les anneaux de la spirale (positions calculées une fois par taille)
local ANNEAUX = {}
function PANEL:Paint(w, h)
    local o = math.Clamp((RealTime() - self.t0) / 0.18, 0, 1)
    if self.fin then o = o * (1 - math.Clamp((RealTime() - self.fin) / 0.18, 0, 1)) end
    local epingle = self.mode == "epingle"
    local a = (epingle and 0.9 or 1) * o
    local th = S(HAUT_TETE)
    -- ombre portée, dos de cuir, feuille
    draw.RoundedBox(S(14), S(8), S(12), w - S(4), h - S(6), C(0, 0, 0, 130 * a))
    surface.SetMaterial(MATS_PARESSEUX.MAT_CUIR)
    surface.SetDrawColor(64, 40, 28, 255 * a)
    surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, w / S(420), h / S(420))
    surface.SetMaterial(MATS_PARESSEUX.MAT_PAPIER)
    surface.SetDrawColor(255, 252, 240, 255 * a)
    surface.DrawTexturedRectUV(S(8), th - S(18), w - S(16), h - th + S(10), 0, 0, w / S(700), h / S(700))
    -- marge rouge et lignes bleues claires (le texte n'y est pas calé : elles restent discrètes)
    local mx = S(26) + S(26)
    surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 110 * a)
    surface.DrawRect(mx, th - S(18), 2, h - th + S(6))
    local pas = S(34)
    surface.SetDrawColor(BLEU_LIGNE.r, BLEU_LIGNE.g, BLEU_LIGNE.b, 26 * a)
    for y = th + S(80) + pas - S(4), h - S(30), pas do surface.DrawRect(S(14), y, w - S(28), 1) end
    -- spirale : anneaux posés sur le haut de la feuille
    local n = math.floor((w - S(60)) / S(30))
    if ANNEAUX.n ~= n or ANNEAUX.w ~= w then
        ANNEAUX.n, ANNEAUX.w = n, w
        for i = 1, n do ANNEAUX[i] = S(30) + (i - 1) * ((w - S(60)) / math.max(n - 1, 1)) end
    end
    for i = 1, n do
        local x = ANNEAUX[i]
        draw.RoundedBox(S(5), x - S(5), th - S(28), S(10), S(10), C(28, 20, 14, 230 * a))
        draw.RoundedBox(S(3), x - S(3), th - S(40), S(6), S(26), C(196, 190, 178, 255 * a))
        draw.RoundedBox(S(2), x - S(1), th - S(38), S(2), S(20), C(250, 248, 240, 200 * a))
    end
    -- en-tête : titre doré, l'aide en dessous
    draw.SimpleText("BLOC-NOTES", "ArkBloc_T", S(26), S(12), C(OR.r, OR.g, OR.b, 255 * a))
    draw.SimpleText(epingle and "épinglé  ·  !notes ou votre touche pour écrire" or "personnel  ·  glissez l'en-tête pour le déplacer",
        "ArkBloc_P", w - S(24), S(26), C(236, 222, 196, 170 * a), TEXT_ALIGN_RIGHT)
    if not Bloc.feuillets then
        draw.SimpleText("Ouverture du bloc…", "ArkBloc_E", w / 2, h / 2, C(108, 92, 76, 200 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    draw.SimpleText(self.txtDate or "", "ArkBloc_P", S(26) + S(40), th + S(52), C(108, 92, 76, 210 * a))
    if not epingle and self.etat ~= "" then
        local c = self.etatOk and C(44, 108, 62, 200 * a) or C(158, 38, 34, 230 * a)
        draw.SimpleText(self.etat, "ArkBloc_P", w / 2, h - S(34), c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

--- Par-dessus les enfants : la barre de défilement du champ (dessinée par le moteur, noire) est
--- recouverte du même papier, lignes comprises. Elle reste là, invisible : la molette défile toujours.
function PANEL:PaintOver(w, h)
    if not IsValid(self.texte) or not self.texte:IsVisible() then return end
    local o = math.Clamp((RealTime() - self.t0) / 0.18, 0, 1)
    if self.fin then o = o * (1 - math.Clamp((RealTime() - self.fin) / 0.18, 0, 1)) end
    local a = (self.mode == "epingle" and 0.9 or 1) * o
    local tx, ty = self.texte:GetPos()
    local tw, th2 = self.texte:GetSize()
    local bw = S(20)
    local x = tx + tw - bw
    local px, py, k = S(8), S(HAUT_TETE) - S(18), S(700)
    surface.SetMaterial(MATS_PARESSEUX.MAT_PAPIER)
    surface.SetDrawColor(255, 252, 240, 255 * a)
    surface.DrawTexturedRectUV(x, ty, bw, th2, (x - px) / k, (ty - py) / k, (x + bw - px) / k, (ty + th2 - py) / k)
    local pas = S(34)
    surface.SetDrawColor(BLEU_LIGNE.r, BLEU_LIGNE.g, BLEU_LIGNE.b, 26 * a)
    for y = S(HAUT_TETE) + S(80) + pas - S(4), h - S(30), pas do
        if y >= ty and y < ty + th2 then surface.DrawRect(x, y, bw, 1) end
    end
end

vgui.Register("ArkBlocNotes", PANEL, "EditablePanel")

-- ── Ouvrir, épingler, reprendre ─────────────────────────────────────────────
local SONS = { plume = "slayn/arkaia/arkaia_papier/plume_1.wav", feuille = "slayn/arkaia/arkaia_papier/feuille_1.wav" }
function LIV.SonBloc(nom)
    local lp = LocalPlayer()
    if IsValid(lp) and SONS[nom] then lp:EmitSound(SONS[nom], 60, math.random(96, 104), 0.45, CHAN_STATIC) end
end

function LIV.PanneauBloc() return Panneau end

--- Ouvre le bloc pour écrire (ou le reprend s'il est épinglé).
function LIV.OuvrirBloc()
    if IsValid(Panneau) and not Panneau.fin then
        if Panneau.mode == "epingle" then Panneau:Ecrire() else Panneau.texte:RequestFocus() end
        return Panneau
    end
    LIV.BlocRelire()
    Panneau = vgui.Create("ArkBlocNotes")
    LIV.SonBloc("feuille")
    return Panneau
end

--- La touche du menu des touches : ouvrir, puis épingler / reprendre à chaque appui.
concommand.Add("ark_blocnotes", function(_, _, args)
    if args[1] == "ouvrir" then LIV.OuvrirBloc() return end
    if IsValid(Panneau) and not Panneau.fin and Panneau.mode == "ecriture" then Panneau:Epingler() return end
    LIV.OuvrirBloc()
end)

