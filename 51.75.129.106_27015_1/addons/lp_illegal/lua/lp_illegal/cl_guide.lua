-- oink.industries
-- lua source: addons/lp_illegal/lua/lp_illegal/cl_guide.lua
--[[-------------------------------------------------------------------------
    lp_illegal : guide du producteur / du chimiste / du dealer (client)
    Fenêtre au style lp_hud : les étapes du métier, illustrées. Ouverte :
    - automatiquement à chaque prise du métier ;
    - depuis le menu C (« Guide du producteur » / « Guide du dealer ») ou la commande lp_guide.
---------------------------------------------------------------------------]]
local D = LPIllegal.Config.Drogue
local H = LPHud
if not H then return end
local C = H.Config.Couleurs
local S = H.S
local AMBRE = C.Faim

local GUIDES = {
    producteur = {
        titre = "Guide du producteur",
        sous = "Un cycle complet prend environ 8 minutes. Ton matériel s'achète avec la tablette de culture.",
        etapes = {
            { "Acheter le matériel", "Sors la tablette de culture et fais clic droit pour ouvrir la boutique. Le kit : pot, sac de terre, graines, lampe LED, batterie, réservoir d'eau, corde de séchage." },
            { "Planter", "Pose le pot. Appuie sur E sur le sac de terre puis vise le pot. Fais de même avec la boîte de graines (10 graines par boîte)." },
            { "Éclairer et arroser", "Pose la lampe LED au-dessus des pots et lance-lui une batterie (environ 40 min de lumière). Appuie sur E sur le réservoir et choisis le pot : un seul arrosage suffit." },
            { "Laisser pousser", "Environ 5 min 30. Sans lumière ou sans eau, la plante recule puis meurt : surveille l'icône au-dessus du pot." },
            { "Récolter et sécher", "E sur la plante mûre : tu récupères une branche. Tends la corde de séchage entre deux points et accroche-y les branches : 30 secondes." },
            { "Mettre en bocal et vendre", "E sur une branche sèche, découpe-la : elle part dans un bocal. Range tes bocaux dans le sac à dos (weed) et vends au PNJ (" .. D.TauxProducteur .. " % du prix)" .. (LPIllegal.DealerPochons() and "." or " ou confie tes bocaux à un dealer, qui les revend au détail dans la rue : négociez votre part.") },
        },
        astuce = "Après une vente au PNJ, un témoin peut appeler la police. VIP : " .. D.PotsVIP .. " pots au lieu de " .. D.Pots .. ", pousse 20 % plus rapide, -" .. D.ReductionVIP .. " % sur le matériel et la variété Liberty Gold.",
    },
    chimiste = {
        titre = "Guide du chimiste",
        sous = "Une fournée de meth prend environ 10 minutes. Tout se passe dans ta tente-laboratoire.",
        etapes = {
            { "Monter le labo", "Achète au F4 la tente et la caisse d'équipement. Pose la tente (moyenne ou ronde : 7 machines), puis E sur la caisse d'équipement pour construire dans la tente : stockage, four, mélangeur, filtre, remplisseuse, congélateur, table d'emballage." },
            { "Acheter les produits", "E sur le stockage : 3 bidons d'acide, la méthylamine et l'aluminium (selon la variété), une bouteille d'oxygène liquide et une caisse de transport." },
            { "Chauffer l'acide", "Pose les 3 acides dans le four et lance-le (" .. LPIllegal.Config.Meth.Four .. " s). Garde la température entre 25 et 75 : c'est elle qui fait la qualité. Trop chaud, ça brûle ; bien trop chaud, ça explose." },
            { "Mélanger et filtrer", "Relie le four au mélangeur (E puis vise la machine), ajoute méthylamine et aluminium, choisis la variété. Réussis les incidents (ils montent la qualité), ventile, puis envoie au filtre. Après chaque machine, un E pour la nettoyer." },
            { "Congeler", "Envoie le filtre vers la remplisseuse : elle remplit les plateaux du congélateur (4 plateaux de 500 g). Mets l'oxygène liquide dans le congélateur et lance-le (1 min)." },
            { "Emballer et vendre", "Pose les plateaux sur la table d'emballage, casse la glace, la meth part dans la caisse. Pose la caisse à côté du PNJ acheteur et parle-lui : " .. D.TauxProducteur .. " % du prix pour toi" .. (LPIllegal.DealerPochons() and "." or ", ou confie-la à un dealer qui la revend au détail dans la rue.") },
        },
        astuce = "Variétés : Meth (facile), Blue Sky (plus longue, plus chère), Kalaxienne (VIP). Après une vente, un témoin peut appeler la police. VIP : -" .. LPIllegal.Config.Meth.ReductionVIP .. " % sur tout le labo.",
    },
    dealer = {
        titre = "Guide du dealer",
        sous = "Tu vends au détail dans la rue. Plus rentable que le grossiste, mais la police n'est jamais loin.",
        etapes = {
            { "Avoir de la marchandise", "Rachète la récolte d'un producteur (bocaux dans ton sac à dos weed) ou la meth d'un chimiste (caisses), en négociant ton prix. Sinon, le fournisseur vend des lots, plus chers : la weed arrive en bocal dans ton sac à dos (weed), la meth en caisse posée à côté de toi." },
            { "Mettre en sachets", "Téléphone jetable en main, clic droit : « Conditionner » les bocaux de ton sac ou les caisses de meth posées à côté de toi. Ton stock de rue : " .. LPIllegal.Config.Deal.Stock.weed .. " g de weed et " .. LPIllegal.Config.Deal.Stock.meth .. " g de meth au maximum." },
            { "Ouvrir le four", "Installe-toi dans un coin (pas près du commissariat ni d'un point d'apparition), clic gauche avec le téléphone. Reste dans le cercle : si tu en sors, le four est fermé." },
            { "Servir les clients", "Un client arrive à pied, sa demande s'affiche au-dessus de lui. E pour lui vendre (3 s d'échange, tu ne bouges plus), R pour le renvoyer. Tu touches environ " .. math.floor(LPIllegal.Config.Deal.Prix * 100) .. " % de la valeur, au comptant." },
            { "Bouger", "Plus tu vends au même endroit, plus un témoin risque d'appeler le 17. Les clients ne viennent pas si un policier est proche. Change de coin régulièrement." },
        },
        astuce = "Méfie-toi des clients trop curieux : certains sont des policiers en civil. Ton stock est perdu si tu meurs et la police peut le saisir à la fouille. Pour écouler en gros, le PNJ fixe reste un grossiste : " .. D.TauxDealer .. " % du prix. Points de deal des organisations : plus de clients, meilleur prix.",
    },
}

-- 1.12.0 — nouveau parcours du dealer (lp_dealer installé) : colis du fournisseur, pochons faits à la main, vente au four.
if LPIllegal.DealerPochons() then
    local KD = LPIllegal.Config.Deal
    local prix = KD.Pochons.Prix
    local mini, maxi = math.huge, 0
    for _, v in pairs(prix) do mini, maxi = math.min(mini, v), math.max(maxi, v) end
    GUIDES.dealer = {
        titre = "Guide du dealer",
        sous = "Tu achètes la marchandise brute, tu la mets en pochons toi-même et tu la vends dans la rue. La police n'est jamais loin.",
        etapes = {
            { "Acheter ta table", "F4, onglet Entités, catégorie Dealer : la table de conditionnement. Pose-la à l'abri des regards, chez toi de préférence. Une seule table par dealer." },
            { "Trouver le fournisseur", "Téléphone jetable en main, clic droit, puis « Localiser » : un repère orange te guide jusqu'à lui. Il vend des colis de weed, de résine, de meth et de cocaïne. Un colis donne " .. ((LPDealer.Config and LPDealer.Config.PochonsParColis) or 10) .. " pochons." },
            { "Faire tes pochons", "E sur ta table : le colis de ton sac se pose. Coupe ou effrite le produit en cliquant sur le repère, maintiens le clic sur la balance pour verser, relâche au bon poids, puis E pour ensacher et maintiens le clic pour fermer le zip." },
            { "Bien peser", "Plus tu es près du poids demandé, mieux c'est. Un pochon mal dosé se vend " .. math.floor((1 - KD.Pochons.Rate) * 100) .. " % moins cher. Clic droit retire une pincée si tu as trop versé ; si ça déborde, la dose est perdue." },
            { "Ouvrir le four", "Installe-toi dans un coin (pas près du commissariat ni d'un point d'apparition), clic gauche avec le téléphone. Reste dans le cercle : si tu en sors, le four est fermé. Il faut au moins " .. (KD.PoliceMin or 0) .. " policiers en ville." },
            { "Servir les clients", "Un client arrive à pied, sa demande s'affiche au-dessus de lui. E pour lui vendre (3 s d'échange, tu ne bouges plus), R pour le renvoyer. Un pochon se vend de " .. mini .. " à " .. maxi .. " € selon le produit." },
        },
        astuce = "Méfie-toi des clients trop curieux : certains sont des policiers en civil. Plus tu vends au même endroit, plus un témoin risque d'appeler le 17, et aucun client ne vient si un policier est proche : change de coin. Tes colis et tes pochons sont dans ton sac, la police peut les trouver à la fouille.",
    }
end

local P, L = {}, {}
local function polices()
    -- 1.6.9 : guide agrandi (demande du 05/11) : polices et largeur ≈ +35 %
    P.Titre = H.Police("IllTitre", 800, 25)
    P.Etape = H.Police("IllEtape", 700, 17)
    P.Texte = H.Police("IllTexte", 500, 16)
    P.Petit = H.Police("IllPetit", 600, 14)
    P.Num   = H.Police("IllNum", 800, 18)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPIllegal.Guide", polices)

local function metier()
    local t = LocalPlayer():Team()
    if TEAM_PRODUCTEUR and t == TEAM_PRODUCTEUR then return "producteur" end
    if TEAM_DEALER and t == TEAM_DEALER then return "dealer" end
    if TEAM_CHIMISTE and t == TEAM_CHIMISTE then return "chimiste" end
end

-- découpe un texte en lignes qui tiennent dans « largeur » (mesure réelle avec la police)
local function decouper(texte, police, largeur)
    surface.SetFont(police)
    local lignes, cur = {}, ""
    for mot in string.gmatch(texte, "%S+") do
        local essai = cur == "" and mot or (cur .. " " .. mot)
        if cur ~= "" and surface.GetTextSize(essai) > largeur then
            lignes[#lignes + 1] = cur
            cur = mot
        else
            cur = essai
        end
    end
    if cur ~= "" then lignes[#lignes + 1] = cur end
    return lignes
end

local fond
function LPIllegal.OuvrirGuide(quel)
    quel = quel or metier() or "producteur"
    local g = GUIDES[quel]
    if IsValid(fond) then fond:Remove() end
    local W = math.min(S(880), ScrW() - S(40))
    local pad = S(28)
    local largeurTexte = W - pad * 2 - S(60)
    -- mise en page calculée une fois : titres, lignes de texte, astuce
    local y = S(20) + L.Titre + S(4) + L.Petit + S(16)
    local etapes = {}
    for i, e in ipairs(g.etapes) do
        local l = decouper(e[2], P.Texte, largeurTexte)
        etapes[i] = { y = y, titre = e[1], lignes = l }
        y = y + L.Etape + S(4) + #l * (L.Texte + S(3)) + S(18)
    end
    local astuce = decouper(g.astuce, P.Petit, W - pad * 2 - S(24))
    local astuceY, astuceH = y, #astuce * (L.Petit + S(2)) + S(14)
    y = y + astuceH + S(14)
    local boutonY = y
    local Ht = boutonY + S(46) + S(22)

    fond = vgui.Create("EditablePanel")
    fond:SetSize(ScrW(), ScrH())
    fond:MakePopup()
    fond.Paint = function(_, w, h) surface.SetDrawColor(6, 7, 9, 160) surface.DrawRect(0, 0, w, h) end
    fond.OnMousePressed = function() fond:Remove() end
    fond.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE then fond:Remove() end end
    local cadre = vgui.Create("EditablePanel", fond)
    cadre:SetSize(W, Ht)
    cadre:Center()
    cadre.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.F4Fond, C.F4Bord)
        H.Texte(g.titre, P.Titre, pad, S(20), C.Texte)
        H.Texte(H.Couper(g.sous, P.Petit, w - pad * 2), P.Petit, pad, S(20) + L.Titre + S(4), C.TexteDoux)
        for i, e in ipairs(etapes) do
            local cx, cy = pad + S(19), e.y + S(16)
            if i < #etapes then H.Rect(cx, cy + S(21), 1, etapes[i + 1].y - e.y - S(42), C.F4Ligne) end
            H.Boite(cx - S(19), cy - S(19), S(38), S(38), S(19), C.Actif)
            H.Texte(tostring(i), P.Num, cx, cy - L.Num / 2, AMBRE, 255, 1)
            H.Texte(e.titre, P.Etape, pad + S(60), e.y, C.Texte)
            for k, ligne in ipairs(e.lignes) do
                H.Texte(ligne, P.Texte, pad + S(60), e.y + L.Etape + S(4) + (k - 1) * (L.Texte + S(3)), C.TexteGris)
            end
        end
        H.Boite(pad, astuceY, w - pad * 2, astuceH, S(10), C.Carte)
        for k, ligne in ipairs(astuce) do
            H.Texte(ligne, P.Petit, pad + S(12), astuceY + S(7) + (k - 1) * (L.Petit + S(2)), C.TexteGris)
        end
    end
    local fb = vgui.Create("DButton", cadre)
    fb:SetText("")
    fb:SetSize(W - pad * 2, S(46))
    fb:SetPos(pad, boutonY)
    fb.Paint = function(self, bw, bh)
        H.Boite(0, 0, bw, bh, bh / 2, self:IsHovered() and C.ActifBord or C.Champ)
        H.Texte("Compris", P.Etape, bw / 2, (bh - L.Etape) / 2, C.Texte, 255, 1)
    end
    fb.DoClick = function() fond:Remove() end
end
concommand.Add("lp_guide", function(_, _, a) LPIllegal.OuvrirGuide(a[1]) end)

-- menu C : seulement pour le producteur et le dealer
hook.Add("LPHud_MenuC", "LPIllegal.Guide", function(items)
    local m = metier()
    if not m then return end
    items[#items + 1] = { label = GUIDES[m].titre, icone = "info", fn = function() LPIllegal.OuvrirGuide(m) end }
end)

-- à chaque prise du métier (producteur ou dealer), le guide s'affiche
local dernier
timer.Create("LPIllegal.Guide", 1, 0, function()
    if not IsValid(LocalPlayer()) then return end
    local m = metier()
    if m == dernier then return end
    dernier = m
    if m then timer.Simple(1.5, function() if metier() == m then LPIllegal.OuvrirGuide(m) end end) end
end)

