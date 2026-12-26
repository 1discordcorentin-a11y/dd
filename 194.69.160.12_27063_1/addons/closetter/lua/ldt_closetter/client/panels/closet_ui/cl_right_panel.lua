-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/panels/closet_ui/cl_right_panel.lua
--[[----------------------------------------------------------------------------
    LBDH : panneau de droite de l'armoire, les options du point ouvert.
    Une boîte flottante : le nom du groupe, la pièce portée, une croix, puis les
    pièces permises en vignettes sur deux colonnes. Chaque vignette montre la
    pièce seule (cl_pieces.lua), ou « Sans » ; pour « Modèle » et « Variante »,
    c'est le soldat. Survoler l'essaie sur le grand soldat, cliquer l'enfile.
    Caché tant qu'aucun point n'est ouvert.
------------------------------------------------------------------------------]]
-- rechargement à chaud : ce panneau peut être relu avant cl_style.lua / cl_noms.lua
if not LDT_Closetter.Arm then include("ldt_closetter/client/cl_style.lua") end
if not LDT_Closetter.InfoGroupe then include("ldt_closetter/client/cl_noms.lua") end
if not LDT_Closetter.Pieces then include("ldt_closetter/client/cl_pieces.lua") end
local A = LDT_Closetter.Arm
local S, C = A.S, A.C
local PZ = LDT_Closetter.Pieces

local COLONNES, HAUTEUR, ENTETE = 2, 190, 96

local PANEL = {}

function PANEL:Init()
    self:Dock(RIGHT)
    self:SetWide(S(430))
    self:DockMargin(0, S(96), S(60), S(30))
    self.parent = self:GetParent()
    self.boite = self:Add("DPanel")
    self.boite:SetVisible(false)
    self.boite.Paint = function(me, w, h) A.Arrondi(me, 0, 0, w, h, S(12), C.boite) end
    self.entete = self.boite:Add("DPanel")
    self.entete:Dock(TOP)
    self.entete:SetTall(S(ENTETE))
    self.entete.Paint = function(_, w, h)
        local p = self.point
        if not p then return end
        -- pastille avec le glyphe du point, nom du groupe, pièce portée
        -- v3 : pastille or opaque, comme le rond d'icône des bulles
        A.Arrondi(_, S(20), S(20), S(44), S(44), S(22), A.V3 and C.tuileOr or C.verre2)
        A.Texte(p.glyphe or "", "LBDHArm_FaG", S(42), S(42), C.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        -- coupé avant la croix (un nom d'ajout long passait dessous)
        A.Texte(A.Couper(p.nom or "", "LBDHArm_Titre", w - S(76) - S(60)), "LBDHArm_Titre", S(76), S(14), C.texte)
        if A.V3 then
            -- badge doré de la lib : la pièce portée ; fond opaque (l'or translucide sortait trop doré, texte peu lisible)
            local v = A.Couper(self:Portee(), "LBDHArm_Mini", w - S(150))
            if v ~= "" then
                surface.SetFont("LBDHArm_Mini")
                local bw = surface.GetTextSize(v) + S(20)
                A.Arrondi(_, S(78), S(52), bw, S(26), S(13), A.Mix(C.boite, C.or_, 0.16))
                A.Texte(v, "LBDHArm_Mini", S(78) + bw / 2, S(65), C.orClair, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return
        end
        local lignes = A.Lignes(self:Portee(), "LBDHArm_Petit", w - S(130), 2)
        for i, l in ipairs(lignes) do A.Texte(l, "LBDHArm_Petit", S(78), S(48) + (i - 1) * S(19), C.dim) end
    end
    self.fermer = self.boite:Add("DButton")
    self.fermer:SetText("")
    self.fermer:SetCursor("hand")
    -- v3 : même bouton rond contouré que la croix de l'armoire, en plus petit
    self.fermer:SetSize(A.V3 and S(36) or S(40), A.V3 and S(36) or S(40))
    self.fermer.Paint = function(me, w, h)
        if A.V3 then A.Contour(me, 0, 0, w, h, h / 2, me:IsHovered() and C.survol or C.panel, C.ligne, 1) end
        -- flèche de retour quand la croix ramène à la liste « Autres réglages »
        A.Texte(self.retour and A.G.gauche or A.G.x, "LBDHArm_Fa", w / 2, h / 2, me:IsHovered() and C.texte or (A.V3 and C.dim or C.mute), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self.fermer.DoClick = function()
        -- réglage ouvert depuis la bulle « Autres réglages » : la croix revient à la liste, un 2e clic ferme
        if self.retour then
            local liste = self.retour
            A.Son("retour")
            self:Montrer(liste, false)
            return
        end
        self.parent:Ouvrir(self.parent.pointOuvert or self.point)
    end
    self.scroll = A.Defilement(self.boite)
    self.scroll:Dock(FILL)
    self.scroll:DockMargin(S(16), 0, S(16), S(16))
    -- caché tant qu'aucune boîte n'est ouverte : le soldat et ses étiquettes ont alors toute la largeur
    self:SetVisible(false)
end

-- Nom de la pièce portée pour le point ouvert
function PANEL:Portee()
    local p, t = self.point, self.parent.tenue
    if not p then return "" end
    if p.sous then return #p.sous .. " réglages" end
    if p.gr then return p.gr.noms[t.bg[p.gr.g.id] or 0] or "" end
    if p.multi then
        local n = 0
        for _, g in ipairs(p.multi) do if (t.bg[g.g.id] or 0) ~= g.vide then n = n + 1 end end
        return n == 0 and "Aucune portée" or (n .. " portée" .. (n > 1 and "s" or ""))
    end
    if p.ajout or p.ajoutMulti then return LBDH_Ajouts and LBDH_Ajouts.Armoire and LBDH_Ajouts.Armoire.Portee(self.parent, p) or "" end
    if p.skins then return (p.visage == "visage" and "Visage " or "Variante ") .. ((t.skin or 0) + 1) end
    if p.modeles then
        for i, m in ipairs(p.modeles) do if string.lower(m) == string.lower(t.modele or "") then return LDT_Closetter.NomModele(p.modeles, i) end end
    end
    return ""
end

function PANEL:Cacher()
    self.point = nil
    self.retour = nil
    self.boite:SetVisible(false)
    self:SetVisible(false)
    self.parent:InvalidateLayout()
end

-- Les vignettes d'un point (pièces d'un groupe, décorations, variantes, modèles) : une table par vignette, pour
-- LDT_Closetter_Tuile. Sert aussi à la préparation en tâche de fond (cl_style.lua, A.Prechauffer), qui rend ces
-- images avant qu'on ouvre la boîte. d.cle : clé stable de l'image (16/12) ; piece(sc), maillage(sc), icone(sc) :
-- sc = vrai en tâche de fond (rien n'est mis en file de calcul) ; nomVig : nom du PNG gardé de la pièce seule.
function PANEL:Donnees(point)
    local par = self.parent
    local liste = {}
    if point.gr then
        local gr = point.gr
        local modele = par.tenue.modele
        for _, v in ipairs(gr.permis) do
            local vide = (v == gr.vide)
            local autre = gr.vide or PZ.Autres(gr.g.num, v)
            local function piece(sc) return (sc and PZ.ObtenirPret or PZ.Obtenir)(modele, gr.g.id, v, autre) end
            liste[#liste + 1] = { armoire = par, legende = gr.noms[v], vide = vide, cadrage = "buste",
                cle = "g|" .. gr.g.id .. "|" .. v,
                piece = (not vide) and piece or nil,
                -- 10/11 : la pièce seule, par son propre maillage (plus de main ni de fusil autour)
                maillage = (not vide) and function(sc) return (sc and PZ.MaillagePret or PZ.Maillage)(modele, gr.g.id, v, autre) end or nil,
                nomVig = (not vide) and function() return PZ.NomFichier(modele, gr.g.id, v, autre) end or nil,
                icone = (not vide and ((gr.info.ordre >= 20 and gr.info.ordre < 30) or gr.info.ordre >= 50)) and function(sc)
                    local k = A.CleIconePiece(gr.g.submodels and gr.g.submodels[v], piece(sc))
                    if k and A.Icone(k) then return k end
                    -- pas d'icône à elle : celle du même grade / du même insigne (galons du manteau US…)
                    return A.CleIconeLibelle(gr.info.libelle, gr.noms[v]) or k
                end or nil,
                essai = par:Essai(gr, v),
                choisi = function() return par.tenue.bg[gr.g.id] == v end,
                clic = function() par:Choisir(gr, v) end,
                survol = function(entre) if entre then par:Apercevoir(par:Essai(gr, v)) else par:Apercevoir(nil) end end }
        end
    elseif point.multi then
        -- une vignette par pièce : « avec » d'un groupe avec / sans, chaque valeur d'un groupe à plusieurs
        -- (croix de fer 1re / 2e classe) ; cliquer la porte, ou l'enlève si elle l'est déjà
        local modele = par.tenue.modele
        for _, gr in ipairs(point.multi) do
            local valeurs = {}
            for _, v in ipairs(gr.permis) do if v ~= gr.vide then valeurs[#valeurs + 1] = v end end
            for _, v in ipairs(valeurs) do
                local nomV = gr.noms[v]
                local legende = (#valeurs == 1 or not nomV or nomV == "Aucun") and gr.info.libelle or nomV
                local id = gr.g.id
                local function bascule() return (par.tenue.bg[id] or 0) == v and gr.vide or v end
                local function piece(sc) return (sc and PZ.ObtenirPret or PZ.Obtenir)(modele, id, v, gr.vide) end
                liste[#liste + 1] = { armoire = par, legende = legende, cadrage = "buste",
                    cle = "d|" .. id .. "|" .. v,
                    piece = piece,
                    maillage = function(sc) return (sc and PZ.MaillagePret or PZ.Maillage)(modele, id, v, gr.vide) end,
                    nomVig = function() return PZ.NomFichier(modele, id, v, gr.vide) end,
                    icone = function(sc)
                        local k = A.CleIconePiece(gr.g.submodels and gr.g.submodels[v], piece(sc))
                        if k and A.Icone(k) then return k end
                        -- 08/11 : les grades regroupés dans « Insignes » gardent leur icône PNG par libellé (galons du manteau)
                        return A.CleIconeLibelle(gr.info.libelle, gr.noms[v]) or k
                    end,
                    essai = par:Essai(gr, v),
                    choisi = function() return (par.tenue.bg[id] or 0) == v end,
                    clic = function() par:Choisir(gr, bascule()) end,
                    survol = function(entre) if entre then par:Apercevoir(par:Essai(gr, bascule())) else par:Apercevoir(nil) end end }
            end
        end
    elseif point.skins then
        for _, s in ipairs(point.skins) do
            -- 08/11 : visage seul si la variante ne change que le visage ; tête et épaules (« tete ») si la tenue ou la
            -- coiffure changent aussi ; jamais le buste entier (son retour : « on doit voir juste la tête »)
            local cadrage = point.visage == "visage" and "visage" or (point.visage and "tete" or "buste")
            liste[#liste + 1] = { armoire = par, cadrage = cadrage,
                cle = "s|" .. s .. "|" .. cadrage,
                tete = point.visage == "visage" or nil, lacet = point.visage and 18 or nil,
                legende = (point.visage == "visage" and "Visage " or "Variante ") .. (s + 1),
                essai = function(t) t.skin = s end,
                choisi = function() return par.tenue.skin == s end,
                clic = function() par:SetNewSkin(s) end,
                survol = function(entre) if entre then par:Apercevoir(function(t) t.skin = s end) else par:Apercevoir(nil) end end }
        end
    elseif point.modeles then
        local modeles = point.modeles
        for i, m in ipairs(modeles) do
            liste[#liste + 1] = { armoire = par, cadrage = "portrait", legende = LDT_Closetter.NomModele(modeles, i),
                cle = "m|" .. string.lower(m),
                essai = function(t) t.modele = m t.bg = {} t.skin = 0 end,
                choisi = function() return string.lower(par.tenue.modele) == string.lower(m) end,
                clic = function() par:SetNewModel(m) end }
        end
    end
    return liste
end

-- retour : la bulle « Autres réglages » d'où vient ce point (la croix y revient) ; false = on y est revenu ; nil =
-- inchangé si le même point est simplement réaffiché (ajouts de tenue), effacé pour un autre point
function PANEL:Montrer(point, retour)
    local par = self.parent
    if retour ~= nil then self.retour = retour or nil elseif point ~= self.point then self.retour = nil end
    self.point = point
    local sc = self.scroll
    sc:Clear()
    local n
    local hauteurListe
    if point.sous then
        -- 10/11 : bulle de débordement (au-delà de 10 bulles) : la liste de ses réglages, un clic ouvre le réglage
        local centre = par.center
        n = 0
        for _, sp in ipairs(point.sous) do
            local dep = sp.depend
            if not (dep and (par.tenue.bg[dep.g.id] or 0) == dep.vide) then
                n = n + 1
                local b = sc:Add("DButton")
                b:Dock(TOP)
                b:DockMargin(0, 0, 0, S(8))
                b:SetTall(S(60))
                b:SetText("")
                b:SetCursor("hand")
                b.Paint = function(me, w, h)
                    local survol = me:IsHovered()
                    if A.V3 then
                        A.Contour(me, 0, 0, w, h, h / 2, survol and C.panel2 or C.tuile, survol and C.or_ or C.ligne, 1)
                    else
                        A.Arrondi(me, 0, 0, w, h, S(8), survol and C.panel2 or C.tuile)
                    end
                    local rr = h / 2 - S(8)
                    A.Arrondi(me, S(8), h / 2 - rr, rr * 2, rr * 2, rr, A.V3 and C.tuileOr or C.verre2)
                    A.Texte(sp.glyphe or "", "LBDHArm_FaG", S(8) + rr, h / 2, C.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    local tx = S(8) + rr * 2 + S(14)
                    local v = IsValid(centre) and A.Couper(centre:ValeurPoint(sp), "LBDHArm_Mini", w - tx - S(44)) or ""
                    if v ~= "" then
                        A.Texte(A.Couper(sp.nom or "", "LBDHArm_Etiq", w - tx - S(44)), "LBDHArm_Etiq", tx, h / 2 - S(10), C.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        A.Texte(v, "LBDHArm_Mini", tx, h / 2 + S(11), survol and C.orClair or C.or_, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    else
                        A.Texte(A.Couper(sp.nom or "", "LBDHArm_Etiq", w - tx - S(44)), "LBDHArm_Etiq", tx, h / 2, C.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                    A.Texte(A.G.droite, "LBDHArm_Fa", w - S(24), h / 2, survol and C.or_ or C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                b.OnCursorEntered = function() A.Son("survol") end
                b.DoClick = function() A.Son("page") self:Montrer(sp, point) end
            end
        end
        hauteurListe = S(ENTETE) + n * S(68) + S(16)
    elseif point.gr or point.multi or point.skins or point.modeles then
        local liste = self:Donnees(point)
        n = #liste
        A.Grille(sc, COLONNES, S(HAUTEUR), n, function(g, i)
            local vig = g:Add("LDT_Closetter_Tuile")
            vig:SetDonnees(liste[i])
            return vig
        end)
    elseif point.ajout or point.ajoutMulti then
        -- ajouts de tenue (addon lbdh_ajouts_tenue) : l'insigne seul en vignettes
        local AJ = LBDH_Ajouts and LBDH_Ajouts.Armoire
        n = AJ and AJ.Montrer(self, sc, point, COLONNES, S(HAUTEUR)) or 0
    end
    local lignes = math.ceil((n or 0) / COLONNES)
    self.hauteur = hauteurListe or (S(ENTETE) + lignes * S(HAUTEUR) + math.max(0, lignes - 1) * S(10) + S(16))
    self:SetVisible(true)
    self.parent:InvalidateLayout()
    self.boite:SetVisible(true)
    self.boite:SetAlpha(0)
    self.boite:AlphaTo(255, 0.18, 0)
    self:InvalidateLayout()
end

function PANEL:PerformLayout(w, h)
    if not self.point then return end
    local bh = math.min(self.hauteur or h, h)
    self.boite:SetSize(w, bh)
    self.boite:SetPos(0, math.floor((h - bh) / 2))
    -- même centre quelle que soit la taille de la croix
    local b = self.fermer:GetWide()
    self.fermer:SetPos(w - S(36) - b / 2, S(42) - b / 2)
end

function PANEL:Paint(w, h) end

vgui.Register("LDT_Closetter_Options_Panel", PANEL, "DPanel")

