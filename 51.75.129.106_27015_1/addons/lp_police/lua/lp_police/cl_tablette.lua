-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_tablette.lua
--[[-------------------------------------------------------------------------
    lp_police : tablette CAD (client)
    Pages : tableau de bord · affectations · appels 17 · situation · FPR · consultation · barème · effectifs · Vigipirate (1.13.0,
    commissaires / RAID, cl_vigipirate.lua ; une page peut avoir visible = function(ply) pour être réservée).
    FPR : cl_fpr.lua · Situation (carte des effectifs) : cl_situation.lua (pages ajoutées à T.Constructeurs).
    Appels 17 : données du téléphone maison (lp_telephone, LPTel.Centrale), en direct.
    Ouverture : menu C « Tablette police », commande lp_police_tablette,
    action G « Contrôler l'identité » (ouvre directement la fiche).
    Toutes les données viennent du serveur (réservées aux agents en service).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C = U.C
local S = U.S
local B = LPPolice.Bareme
local cfg = LPPolice.Config

local T = { donnees = {}, page = "accueil" }
LPPolice.TabletteUI = T

local PAGES = {
    { id = "accueil",      nom = "Tableau de bord", icone = "police" },
    { id = "affectations", nom = "Affectations",    icone = "job" },
    { id = "consultation", nom = "Consultation",    icone = "search" },
    { id = "siv",          nom = "SIV · Véhicules", icone = "card" },
    { id = "bareme",       nom = "Barème",          icone = "file" },
    { id = "effectifs",    nom = "Effectifs",       icone = "users" },
    { id = "hierarchie",   nom = "Hiérarchie",      icone = "admin" },   -- 1.14.7 : cl_hierarchie.lua
    { id = "appels",       nom = "Appels 17",       icone = "bell" },
    { id = "situation",    nom = "Situation",       icone = "target" },
    { id = "radio",        nom = "Radio",           icone = "mic" },
    { id = "fpr",          nom = "FPR",             icone = "warning" },
    { id = "vigipirate",   nom = "Vigipirate",      icone = "siren", visible = function(ply) return LPPolice.PeutVigipirate(ply) end },   -- cl_vigipirate.lua
    { id = "enquetes",     nom = "Enquêtes",        icone = "file", visible = function(ply) return LPPolice.AccesEnquetes(ply) end },      -- 1.18.0 : cl_pj.lua ; 1.18.1 : toute la PJ et les officiers PN
    { id = "heures",       nom = "Heures de service", icone = "users", visible = function(ply) return LPPolice.VoitHeures(ply) end },  -- 1.20.2 : Capitaine et plus + direction, cl_heures.lua
}

-- type d'entrée du casier → libellé, fond, texte
local TYPES = {
    pv = { "PV", C.AmbreF, C.Ambre }, ecrou = { "Écrou", C.RougeF, C.RougeC },
    points = { "Retrait de points", { 34, 56, 95 }, C.BleuC },
}

local function couleurSpe(id)
    local d = cfg.Specialites[id]
    return d and d.couleur or C.Gris
end
local function nomSpe(id) local d = cfg.Specialites[id] return d and d.nom or id end
local function spesListe(s) local l = {} for id in string.gmatch(s or "", "[^,]+") do l[#l + 1] = id end return l end
local function initiales(nom)
    local s = ""
    for mot in string.gmatch(nom or "", "%S+") do s = s .. string.upper(string.sub(mot, 1, 1)) end
    return string.sub(s, 1, 2)
end

-- en-tête de page
local function entete(p, titre, sous)
    p.PaintEntete = function(w)
        local P, LH = U.P, U.LH
        H.Texte(titre, P.Titre, 0, 0, C.Texte)
        if sous then H.Texte(sous, P.Petit, 0, LH.Titre + S(2), C.Gris) end
    end
end

-- carte animée (fond + bord)
local function carte(x, y, w, h, a) H.BoiteBord(x, y, w, h, S(14), C.Carte, C.Bord, a) end

-- chargement : trois points qui pulsent
local function chargement(w, h)
    for i = 0, 2 do
        local p = (math.sin(RealTime() * 5 - i * 0.7) + 1) / 2
        H.Rond(w / 2 + (i - 1) * S(16), h / 2, S(4), C.Gris, 80 + 175 * p)
    end
end

---------------------------------------------------------------- page : tableau de bord
local function pageAccueil(p)
    entete(p, "Tableau de bord", "Commissariat central · données en direct")
    local prochain = RealTime() + 15
    local debutAnimation
    U.Requete(1)
    local P, LH = U.P, U.LH
    p.Paint = function(self, w, h)
        self.PaintEntete(w)
        local d = T.donnees.accueil
        if not d then return chargement(w, h) end
        -- Une seule entrée par ouverture, même si les données sont déjà en cache.
        local maintenant = RealTime()
        debutAnimation = debutAnimation or maintenant
        local ecoule = maintenant - debutAnimation
        local pr = U.Sortie(ecoule / 0.4)
        local a = 255 * pr
        local y0 = S(58)
        -- quatre indicateurs
        local n = 4
        local gap = S(12)
        local cw = (w - gap * (n - 1)) / n
        local ch = S(104)
        local agents = d.agents or {}
        local parCorps = { police = 0, commissaire = 0, raid = 0 }
        for _, ag in ipairs(agents) do parCorps[ag.corps] = (parCorps[ag.corps] or 0) + 1 end
        local moi = d.moi or {}
        local stats = {
            { "AGENTS EN SERVICE", tostring(#agents), "Police " .. parCorps.police .. " · Commissaires " .. parCorps.commissaire .. " · RAID " .. parCorps.raid, C.Texte },
            { "EN CELLULE", tostring(#(d.detenus or {})), (d.libres or 0) .. " cellule(s) libre(s) sur " .. (d.cellules or 0), C.RougeC },
            { "PV RÉCENTS", tostring(#(d.pv or {})), "8 derniers affichés", C.Ambre },
            { "MON SERVICE", H.Duree(moi.temps or 0), moi.gradeNom or "", C.BleuC },
        }
        for i, s in ipairs(stats) do
            local x = (i - 1) * (cw + gap)
            local dy = (1 - U.Sortie((ecoule - i * 0.05) / 0.35)) * S(12)
            carte(x, y0 + dy, cw, ch, a)
            H.Texte(s[1], P.Label, x + S(16), y0 + dy + S(16), C.Doux, a)
            H.Texte(s[2], P.Grand, x + S(16), y0 + dy + S(16) + LH.Label + S(4), s[4], a)
            H.Texte(H.Couper(s[3], P.Petit, cw - S(32)), P.Petit, x + S(16), y0 + dy + ch - S(16) - LH.Petit, C.Gris, a)
        end
        -- progression vers le grade suivant (police)
        if moi.suivant and moi.suivantH then
            local x = 3 * (cw + gap)
            local pg = math.Clamp((moi.temps or 0) / (moi.suivantH * 3600), 0, 1)
            local bw = cw - S(32)
            H.Boite(x + S(16), y0 + ch - S(8), bw, S(3), S(2), C.Champ, a)
            H.Boite(x + S(16), y0 + ch - S(8), bw * pg * pr, S(3), S(2), C.Bleu, a)
        end

        -- colonnes
        local y1 = y0 + ch + S(16)
        local hCol = h - y1
        local gW = w * 0.56
        carte(0, y1, gW, hCol, a)
        H.Texte("Derniers PV et écrous", P.Moyen, S(18), y1 + S(16), C.Texte, a)
        local yy = y1 + S(16) + LH.Moyen + S(12)
        if #(d.pv or {}) == 0 then H.Texte("Aucun PV pour l'instant.", P.Texte, S(18), yy, C.Doux, a) end
        for i, pv in ipairs(d.pv or {}) do
            if yy + S(54) > y1 + hCol - S(8) then break end
            local ai = 255 * U.Sortie((ecoule - 0.15 - i * 0.04) / 0.3)
            H.Boite(S(14), yy, gW - S(28), S(50), S(10), C.Champ, ai)
            local ty = TYPES[pv.type] or TYPES.pv
            local pw = U.Pastille(ty[1], S(24), yy + S(15), ty[2], ty[3], ai)
            H.Texte(H.Couper(pv.nom or "", P.Gras, S(170)), P.Gras, S(34) + pw, yy + S(8), C.Texte, ai)
            H.Texte(H.Couper(pv.motif or "", P.Petit, gW - S(330) - pw), P.Petit, S(34) + pw, yy + S(8) + LH.Gras + S(2), C.Gris, ai)
            local droite = gW - S(28)
            H.Texte(pv.amende > 0 and H.Argent(pv.amende) or "—", P.Gras, droite, yy + S(8), C.Ambre, ai, 2)
            H.Texte(U.Date(pv.d) .. " · " .. H.Couper(pv.agent or "", P.Petit, S(100)), P.Petit, droite, yy + S(8) + LH.Gras + S(2), C.Doux, ai, 2)
            yy = yy + S(56)
        end

        local dX = gW + S(14)
        local dW = w - dX
        local hA = hCol * 0.55
        carte(dX, y1, dW, hA - S(7), a)
        H.Texte("Agents en service", P.Moyen, dX + S(18), y1 + S(16), C.Texte, a)
        yy = y1 + S(16) + LH.Moyen + S(10)
        for _, ag in ipairs(agents) do
            if yy + S(32) > y1 + hA - S(14) then break end
            local coul = ag.corps == "raid" and C.Blanc or (ag.corps == "commissaire" and C.Ambre or C.Bleu)
            H.Rond(dX + S(24), yy + S(12), S(4), coul, a)
            H.Texte(H.Couper(ag.nom, P.Gras, dW * 0.5), P.Gras, dX + S(36), yy + S(4), C.Texte, a)
            H.Texte(H.Couper(ag.grade, P.Petit, dW * 0.4), P.Petit, dX + dW - S(18), yy + S(6), C.Gris, a, 2)
            yy = yy + S(30)
        end
        local y2 = y1 + hA + S(7)
        carte(dX, y2, dW, hCol - hA - S(7), a)
        H.Texte("En cellule", P.Moyen, dX + S(18), y2 + S(16), C.Texte, a)
        yy = y2 + S(16) + LH.Moyen + S(10)
        if #(d.detenus or {}) == 0 then H.Texte("Personne en cellule.", P.Texte, dX + S(18), yy, C.Doux, a) end
        for _, de in ipairs(d.detenus or {}) do
            if yy + S(30) > y2 + hCol - hA - S(14) then break end
            local reste = math.max(0, de.reste - (maintenant - (T.accueilRecu or maintenant)))
            H.Texte(H.Couper(de.nom, P.Gras, dW * 0.55), P.Gras, dX + S(18), yy, C.Texte, a)
            H.Texte(string.format("%02d:%02d", math.floor(reste / 60), math.floor(reste % 60)) .. " · C" .. de.cellule, P.Gras, dX + dW - S(18), yy, C.RougeC, a, 2)
            yy = yy + S(28)
        end
    end
    p.Think = function(self)
        if T.panneau ~= self or RealTime() < prochain then return end
        prochain = RealTime() + 15
        U.Requete(1)
    end
end

---------------------------------------------------------------- page : consultation
local prochainHistoriqueSIV = 0
local function pageSIV(p)
    entete(p, "Registre des véhicules", "Recherche par plaque complète · Chaque consultation est enregistrée")
    local P, LH = U.P, U.LH
    local champ = U.Champ(p, "Immatriculation   ·   AB-123-CD ou SV-000001")
    champ:SetPos(0, S(60))
    local baux = vgui.Create("DPanel", p)
    baux.Paint = function() end
    baux:SetVisible(false)
    local dossier, attente, limite, message
    local liste=U.Defilement(p)
    local statut="Chargement des recherches…"
    local actualiser,expiration=true,nil
    local retour
    local ouvrir = U.Bouton(p, "Ouvrir la fiche", "neutre", function()
        if not dossier then return end
        U.Requete(3, function() net.WriteUInt(dossier.perso, 32) end)
    end)
    ouvrir:SetVisible(false)
    local function effacer(texte)
        dossier, attente, message = nil, nil, texte
        retour:SetVisible(false)
        liste:SetVisible(true)
        ouvrir:SetVisible(false)
        baux:SetVisible(false)
    end
    local function chercher()
        local brut = string.Trim(champ:GetText())
        local plaque = LPImmat and LPImmat.Normaliser(brut)
        if not plaque then return effacer("Saisis une plaque complète, par exemple AB-123-CD.") end
        if attente or (p.prochain and RealTime() < p.prochain) then return end
        effacer()
        attente, limite, p.prochain = plaque, RealTime() + 8, RealTime() + 1
        actualiser=true
        liste:SetVisible(false)
        net.Start("LPImmat")
        net.WriteString("siv")
        net.WriteString(plaque)
        net.SendToServer()
    end
    local bouton = U.Bouton(p, "Rechercher", "primaire", chercher)
    retour=U.Bouton(p,"Mes recherches","neutre",function()
        champ:SetText("")
        effacer()
        champ:RequestFocus()
    end)
    retour:SetVisible(false)
    local function disponible()
        return not attente and (not p.prochain or RealTime()>=p.prochain)
    end
    local function historique(d)
        expiration=nil
        liste:GetCanvas():Clear()
        statut=nil
        if #d.historique==0 then
            statut=type(d.erreur)=="string" and d.erreur or "Tu n’as encore recherché aucune plaque."
        end
        for _,r in ipairs(d.historique) do
            local ligne=liste:Add("DButton")
            ligne:Dock(TOP)
            ligne:DockMargin(0,0,S(8),S(8))
            ligne:SetTall(S(62))
            ligne:SetText("")
            ligne.Paint=function(self,w,h)
                local survol=self:IsHovered() and disponible()
                H.BoiteBord(0,0,w,h,S(12),survol and C.Survol or C.Carte,survol and C.Or or C.Bord,255)
                H.Icone("clock",S(28),h/2,S(18),C.BleuC)
                H.Texte(r.plaque,P.Moyen,S(54),(h-LH.Moyen)/2,C.Texte)
                H.Texte(r.date,P.Texte,w/2,(h-LH.Texte)/2,C.Gris,255,1)
                H.Texte("Rechercher",P.Gras,w-S(50),(h-LH.Gras)/2,disponible() and C.Ambre or C.Gris,255,2)
                H.Icone("right",w-S(26),h/2,S(18),disponible() and C.Ambre or C.Gris)
            end
            ligne.DoClick=function()
                if not disponible() then return end
                champ:SetText(r.plaque)
                chercher()
            end
        end
        liste:GetVBar():SetScroll(0)
    end
    champ.OnEnter = chercher
    champ.OnChange = function() effacer() end
    p.Think = function()
        if attente and RealTime() > limite then effacer("Le registre ne répond pas. Relance la recherche.") end
        bouton:SetActif(disponible())
        if actualiser and not dossier and not attente and RealTime()>=prochainHistoriqueSIV then
            actualiser=false
            prochainHistoriqueSIV=RealTime()+1.1
            expiration=RealTime()+8
            net.Start("LPImmat")
            net.WriteString("historique_siv")
            net.SendToServer()
        elseif expiration and RealTime()>expiration then
            historique({historique={},erreur="Historique indisponible. Tu peux toujours rechercher une plaque."})
        end
    end
    function p:ResultatSIV(d)
        if d.historique then return historique(d) end
        if not attente or attente ~= d.plaque then return end
        if d.erreur then return effacer(d.erreur) end
        attente, dossier = nil, d
        liste:SetVisible(false)
        retour:SetVisible(true)
        ouvrir:SetVisible(true)
        baux:SetTooltip(d.logements)
        baux:SetVisible(true)
        ouvrir.texte = d.service and "Voir la fiche de l’agent" or "Voir la fiche du titulaire"
    end
    p.PerformLayout = function(_, w)
        retour:SetPos(w-S(170),0)
        retour:SetSize(S(170),S(40))
        liste:SetPos(0,S(220))
        liste:SetSize(w,math.max(S(64),p:GetTall()-S(224)))
        champ:SetSize(w - S(182), S(44))
        bouton:SetPos(w - S(170), S(60))
        bouton:SetSize(S(170), S(44))
        local x=(w+S(16))/2+S(22)
        local l=(w-S(16))/2-S(44)
        baux:SetPos(x,S(432))
        baux:SetSize(l,S(50))
        ouvrir:SetPos(x,S(494))
        ouvrir:SetSize(l,S(44))
    end
    p.Paint = function(self, w)
        self.PaintEntete(w)
        local d = dossier
        if not d then
            if attente then
                carte(0,S(128),w,S(100),255)
                H.Texte("Recherche de "..attente.."…",P.Moyen,w/2,S(178)-LH.Moyen/2,C.BleuC,255,1)
            else
                H.Texte(message or "Les espaces et les tirets sont facultatifs. Appuie sur Entrée pour rechercher.",
                    P.Texte,0,S(120),message and C.RougeC or C.Gris)
                H.Texte("Mes recherches récentes",P.Moyen,0,S(176),C.Texte)
                H.Texte("10 dernières plaques distinctes",P.Texte,w-S(8),S(179),C.Gris,255,2)
                if statut then
                    carte(0,S(220),w,S(96),255)
                    H.Texte(statut,P.Texte,w/2,S(268)-LH.Texte/2,C.Gris,255,1)
                end
            end
            return
        end
        local largeur = (w - S(16)) / 2
        local droite = largeur + S(16)
        local function ligne(x, y, label, valeur, couleur)
            H.Texte(label, P.Texte, x + S(22), S(y), C.Gris)
            H.Texte(H.Couper(valeur or "Non renseigné", P.Moyen, largeur - S(44)), P.Moyen, x + S(22), S(y + 21), couleur or C.Texte)
        end
        -- La plaque, le modèle et la situation restent visibles ensemble.
        carte(0,S(126),w,S(100),255)
        H.Boite(S(22),S(151),S(228),S(50),S(7),C.BleuF)
        H.Rect(S(48),S(151),S(176),S(50),C.Blanc)
        H.Texte("F",P.Gras,S(35),S(176)-LH.Gras/2,C.Blanc,255,1)
        H.Texte("75",P.Gras,S(237),S(176)-LH.Gras/2,C.Blanc,255,1)
        local police=H.Largeur(d.plaque,P.Titre)>S(168) and P.Moyen or P.Titre
        H.Texte(d.plaque,police,S(136),S(176)-H.Hauteur(police)/2,C.Fond,255,1)
        local fourriere=d.etat=="En fourrière"
        local roule=d.etat=="En circulation"
        local couleur=fourriere and C.Ambre or roule and C.VertC or C.BleuC
        local fond=fourriere and C.AmbreF or roule and C.VertF or C.Actif
        local badge=H.Largeur(d.etat,P.Gras)+S(32)
        H.Boite(w-S(22)-badge,S(158),badge,S(36),S(18),fond)
        H.Texte(d.etat,P.Gras,w-S(38),S(176)-LH.Gras/2,couleur,255,2)
        H.Texte(H.Couper(d.modele,P.Titre,w-S(312)-badge),P.Titre,S(274),S(176)-LH.Titre/2,C.Texte)

        local function section(x,y,l,h,symbole,titre)
            carte(x,S(y),l,S(h),255)
            H.Icone(symbole,x+S(32),S(y+30),S(20),C.BleuC)
            H.Texte(titre,P.Moyen,x+S(54),S(y+30)-LH.Moyen/2,C.Texte)
            H.Rect(x+S(22),S(y+57),l-S(44),1,C.Bord)
        end
        section(0,242,largeur,316,"file","Véhicule")
        section(droite,242,largeur,316,"user",d.service and "Agent affecté" or "Titulaire")
        ligne(0,314,d.service and "Affectation" or "Carte grise",d.document,
            not d.service and (d.document=="Carte valide" and C.VertC or C.Ambre) or C.Texte)
        ligne(0,373,"Couleur enregistrée",d.couleur)
        ligne(0,432,d.service and "Dossier du véhicule" or "Numéro de série (VIN)",d.vin or d.dossier)
        ligne(0,491,"Date d’achat",d.service and "Véhicule de service" or d.achat)
        if d.recherche then
            H.Boite(w-S(140),S(256),S(118),S(32),S(8),C.RougeF)
            H.Texte("FPR ACTIF",P.Gras,w-S(81),S(272)-LH.Gras/2,C.RougeC,255,1)
        end
        ligne(droite,314,"Identité",d.titulaire,d.recherche and C.RougeC or C.Texte)
        ligne(droite,373,"Naissance",(d.naissance or "Inconnue")..(d.lieu and " · "..d.lieu or ""))
        ligne(droite,432,"Logements loués",d.logements)
        if d.service then return end
        local noms=d.conducteurs or {}
        section(0,574,w,#noms>2 and 148 or 112,"users","Conducteurs secondaires")
        if #noms==0 then
            H.Texte("Aucun conducteur secondaire déclaré",P.Texte,S(22),S(650),C.Gris)
        end
        for i,nom in ipairs(noms) do
            local x=(i-1)%2*droite+S(22)
            local y=S(649+math.floor((i-1)/2)*36)
            H.Texte(H.Couper(nom,P.Moyen,largeur-S(44)),P.Moyen,x,y,C.Texte)
        end
    end
end

LPPolice.Recu.siv = function(d)
    if T.page == "siv" and IsValid(T.voile) and IsValid(T.panneau) and T.panneau.ResultatSIV
        and LPPolice.EstAgent(LocalPlayer()) and not LPPolice.EstMenotte(LocalPlayer()) then
        T.panneau:ResultatSIV(d)
    end
end

local function pageConsultation(p)
    entete(p, "Consultation", "Identité, permis, antécédents · PV et écrous lisibles par tous les agents")
    local P, LH = U.P, U.LH
    p.Paint = function(self, w) self.PaintEntete(w) end

    local gW = S(300)
    local champ = U.Champ(p, "Nom ou prénom…")
    champ:SetPos(0, S(58))
    champ:SetSize(gW, S(40))
    champ.OnEnter = function(self) local t = string.Trim(self:GetText()) if #t >= 2 then U.Requete(2, function() net.WriteString(t) end) end end
    champ.OnChange = function(self)
        self.attente = RealTime() + 0.45   -- recherche après une courte pause de frappe
    end
    champ.Think = function(self)
        if self.attente and RealTime() > self.attente then
            self.attente = nil
            local t = string.Trim(self:GetText())
            if #t >= 2 then U.Requete(2, function() net.WriteString(t) end) end
        end
    end

    local res = U.Defilement(p)
    res:SetPos(0, S(110))

    local fiche = vgui.Create("EditablePanel", p)
    fiche:SetPos(gW + S(16), S(58))

    p.PerformLayout = function(self, w, h)
        res:SetSize(gW, h - S(110))
        fiche:SetSize(w - gW - S(16), h - S(58))
    end

    local function remplirResultats(d)
        res:Clear()
        for i, r in ipairs(d.resultats or {}) do
            local b = res:Add("DButton")
            b:SetText("")
            b:Dock(TOP)
            b:SetTall(S(56))
            b:DockMargin(0, 0, S(6), S(6))
            b.v = 0
            U.Echelonner(b, i)
            b.Paint = function(self, w, h)
                local pr = U.Progression(self)
                local a, dx = 255 * pr, (1 - pr) * S(12)
                local f = T.donnees.fiche
                self.v = U.Approche(self.v, (f and f.id == r.id) and 1 or (self:IsHovered() and 0.4 or 0), 14)
                H.Boite(dx, 0, w - dx, h, S(12), H.Melange(C.Carte, C.Actif, self.v), a)
                H.Rond(dx + S(30), h / 2, S(18), C.Actif, a)
                H.Texte(initiales(r.nom), P.Gras, dx + S(30), (h - LH.Gras) / 2, C.Gris, a, 1)
                H.Texte(H.Couper(r.nom, P.Gras, w - S(110)), P.Gras, dx + S(58), S(10), C.Texte, a)
                H.Texte("Né(e) le " .. (r.naissance or "?"), P.Petit, dx + S(58), S(10) + LH.Gras + S(3), C.Gris, a)
                if r.enLigne then H.Rond(w - S(18), h / 2, S(4), C.Vert, a) end
            end
            b.DoClick = function() U.Requete(3, function() net.WriteUInt(r.id, 32) end) surface.PlaySound("ui/buttonclick.wav") end
        end
        if #(d.resultats or {}) == 0 then
            local v = res:Add("DPanel") v:Dock(TOP) v:SetTall(S(50))
            v.Paint = function(_, w) H.Texte("Aucun résultat pour « " .. (d.texte or "") .. " ».", P.Texte, 0, S(14), C.Doux) end
        end
    end

    -- fiche d'un individu
    local retrait   -- formulaire de retrait de points (créé à la demande)
    local function construireFiche(f)
        fiche:Clear()
        retrait = nil
        if not f then return end
        local recu = RealTime()
        local haut = vgui.Create("EditablePanel", fiche)
        haut:Dock(TOP)
        haut:SetTall(S(170))
        haut.Paint = function(_, w, h)
            local pr = U.Sortie((RealTime() - recu) / 0.35)
            local a = 255 * pr
            local dy = (1 - pr) * S(10)
            local gw = w * 0.56
            carte(0, dy, gw, h, a)
            local av = S(96)
            H.Boite(S(18), dy + S(18), av * 0.8, av * 1.1, S(12), C.Actif, a)
            H.Texte(initiales(f.prenom .. " " .. f.nom), P.Grand, S(18) + av * 0.4, dy + S(18) + (av * 1.1 - LH.Grand) / 2, C.Gris, a, 1)
            local x = S(18) + av * 0.8 + S(18)
            H.Texte("NOM", P.Label, x, dy + S(18), C.Doux, a)
            H.Texte(H.Couper(string.upper(f.nom) .. " " .. f.prenom, P.Moyen, gw - x - S(14)), P.Moyen, x, dy + S(18) + LH.Label + S(2), C.Texte, a)
            local y = dy + S(18) + LH.Label + LH.Moyen + S(12)
            H.Texte("NÉ(E) LE", P.Label, x, y, C.Doux, a)
            H.Texte("LIEU", P.Label, x + S(120), y, C.Doux, a)
            H.Texte(f.naissance or "?", P.Gras, x, y + LH.Label + S(2), C.Texte, a)
            H.Texte(H.Couper(f.lieu or "?", P.Gras, gw - x - S(134)), P.Gras, x + S(120), y + LH.Label + S(2), C.Texte, a)
            local px = x
            local py = dy + h - S(18) - S(20)
            if f.enLigne then px = px + U.Pastille("En ville", px, py, C.VertF, C.VertC, a) + S(6) end
            if f.menotte then px = px + U.Pastille("Menotté", px, py, C.RougeF, C.RougeC, a) + S(6) end
            if f.cellule then px = px + U.Pastille("En cellule", px, py, C.RougeF, C.RougeC, a) + S(6) end
            if f.controle then px = px + U.Pastille("Contrôle en cours", px, py, C.AmbreF, C.Ambre, a) + S(6) end
            if f.fpr then
                local nv = (cfg.FPR.Niveaux[f.fpr.niveau] or cfg.FPR.Niveaux[1])
                local pulse = 0.75 + 0.25 * math.sin(RealTime() * 5)
                H.Boite(S(4), dy + S(14), S(5), h - 2 * S(14), S(2), C.Rouge, a * pulse)
                U.Pastille("FPR · " .. nv.nom, px, py, nv.fond, nv.texte, a)
            end

            -- permis
            local x2 = gw + S(14)
            local w2 = w - x2
            carte(x2, dy, w2, h, a)
            H.Texte("PERMIS B", P.Label, x2 + S(16), dy + S(18), C.Doux, a)
            local pm = f.permis or { points = 0, statut = "aucun", max = 12 }
            local statut = pm.statut == "valide" and "Valide" or (pm.statut == "suspendu" and "Suspendu" or "Non détenu")
            local sf, st = pm.statut == "valide" and C.VertF or C.RougeF, pm.statut == "valide" and C.VertC or C.RougeC
            local sw = H.Largeur(statut, P.Label) + S(16)
            U.Pastille(statut, x2 + w2 - S(16) - sw, dy + S(14), sf, st, a)
            H.Texte(pm.points .. " / " .. pm.max, P.Grand, x2 + S(16), dy + S(18) + LH.Label + S(6), C.BleuC, a)
            -- 12 segments
            local segW = (w2 - S(32) - (pm.max - 1) * S(3)) / pm.max
            local sy = dy + S(18) + LH.Label + LH.Grand + S(16)
            for i = 1, pm.max do
                local plein = i <= pm.points
                local ap = U.Sortie((RealTime() - recu - i * 0.03) / 0.3)
                H.Boite(x2 + S(16) + (i - 1) * (segW + S(3)), sy, segW, S(6), S(3), plein and C.Bleu or C.Bord, a * (plein and ap or 1))
            end
        end

        -- retrait de points
        local actions = vgui.Create("EditablePanel", fiche)
        actions:Dock(TOP)
        actions:SetTall(S(46))
        actions:DockMargin(0, S(10), 0, 0)
        local btnPoints = U.Bouton(actions, "Retirer des points", "neutre", function()
            if IsValid(retrait) then retrait:Remove() retrait = nil return end
            retrait = vgui.Create("EditablePanel", fiche)
            retrait:Dock(TOP)
            retrait:SetTall(S(108))
            retrait:DockMargin(0, S(8), 0, 0)
            retrait:MoveToAfter(actions)
            retrait:SetAlpha(0)
            retrait:AlphaTo(255, 0.18, 0)
            local n = 1
            -- ligne 1 : nombre de points · ligne 2 : motif + validation (largeur adaptée au panneau)
            retrait.Paint = function(_, w, h)
                H.Boite(0, 0, w, h, S(14), C.Champ)
                H.Texte("Points à retirer", P.Gras, S(14), S(12) + (S(36) - LH.Gras) / 2, C.Gris)
            end
            local puces = {}
            for i = 1, cfg.Permis.RetraitMax do
                local b = vgui.Create("DButton", retrait)
                b:SetText("")
                b:SetSize(S(36), S(36))
                b.v = 0
                b.Paint = function(self, w, h)
                    self.v = U.Approche(self.v, n == i and 1 or 0, 16)
                    H.Boite(0, 0, w, h, h / 2, H.Melange(C.Actif, C.Bleu, self.v))
                    H.Texte(tostring(i), P.Gras, w / 2, (h - LH.Gras) / 2, C.Texte, 255, 1)
                end
                b.DoClick = function() n = i surface.PlaySound("ui/buttonclick.wav") end
                puces[i] = b
            end
            local motif = U.Champ(retrait, "Motif du retrait (ex. excès de vitesse)")
            local ok = U.Bouton(retrait, "Retirer", "danger", function()
                local m = string.Trim(motif:GetText() or "")
                if m == "" then return H.Notifier("Indique le motif du retrait.", 1) end
                U.Requete(5, function() net.WriteUInt(f.id, 32) net.WriteUInt(n, 4) net.WriteString(string.sub(m, 1, 120)) end)
            end)
            retrait.PerformLayout = function(self, w)
                local x = S(14) + H.Largeur("Points à retirer", P.Gras) + S(14)
                for _, b in ipairs(puces) do b:SetPos(x, S(12)) x = x + S(42) end
                ok:SetSize(S(130), S(38))
                ok:SetPos(w - S(12) - S(130), S(58))
                motif:SetPos(S(12), S(58))
                motif:SetSize(w - S(12) - S(130) - S(22), S(38))
            end
        end)
        btnPoints:SetPos(0, S(2))
        btnPoints:SetSize(S(180), S(40))
        -- FPR : voir la fiche active ou inscrire la personne
        local btnFPR = U.Bouton(actions, f.fpr and ("Voir " .. f.fpr.numero) or "Inscrire au FPR", f.fpr and "danger" or "fantome", function()
            if f.fpr then T.fprOuvrir = f.fpr.id else T.fprPrefill = { perso = f.id, nom = f.prenom .. " " .. f.nom } end
            T.Aller("fpr")
        end)
        btnFPR:SetPos(S(188), S(2))
        btnFPR:SetSize(S(170), S(40))
        if f.permis and f.permis.statut ~= "valide" then btnPoints:SetActif(false) end
        actions.Paint = function(_, w, h)
            local t = f.metier and ("Métier déclaré : " .. f.metier) or "Personne hors ligne"
            H.Texte(t, P.Petit, w, (h - LH.Petit) / 2, C.Doux, 255, 2)
        end

        -- 1.16.0 : casier judiciaire (délits, crimes) puis rubriques repliées : contraventions, permis
        local liste = U.Defilement(fiche)
        liste:Dock(FILL)
        liste:DockMargin(0, S(12), 0, 0)
        local rang = 0
        local function titreRubrique(texte, n, ouvert, clic)
            local t = liste:Add("DButton")
            t:SetText("")
            t:Dock(TOP)
            t:SetTall(S(34))
            t:DockMargin(0, rang > 0 and S(10) or 0, S(6), S(4))
            t:SetCursor(clic and "hand" or "arrow")
            t.Paint = function(self, w, h)
                local x = 0
                if clic then
                    H.Texte(ouvert and "−" or "+", P.Moyen, 0, S(4), self:IsHovered() and C.Texte or C.Gris)
                    x = S(20)
                end
                H.Texte(texte, P.Moyen, x, S(4), clic and (self:IsHovered() and C.Texte or C.Gris) or C.Texte)
                H.Texte(n .. " entrée(s)", P.Petit, w, S(8), C.Doux, 255, 2)
            end
            t.DoClick = function() if clic then clic() surface.PlaySound("ui/buttonclick.wav") end end
        end
        local function entree(an, avecClasse)
            rang = rang + 1
            local l = liste:Add("DPanel")
            l:Dock(TOP)
            l:DockMargin(0, 0, S(6), S(6))
            local lignes = (an.precisions or "") ~= "" and H.Lignes(an.precisions, P.Petit, S(600), 2) or {}
            l:SetTall(S(58) + #lignes * (LH.Petit + S(2)))
            U.Echelonner(l, math.min(rang, 14))
            l.Paint = function(self, w, h)
                local pr = U.Progression(self)
                local a, dx = 255 * pr, (1 - pr) * S(14)
                H.Boite(dx, 0, w - dx, h, S(12), C.Carte, a)
                local pw
                if avecClasse and an.classe then
                    pw = U.PastilleClasse(an.classe, dx + S(14), S(12), a)
                    local ty = TYPES[an.type] or TYPES.pv
                    pw = pw + S(6) + U.Pastille(ty[1], dx + S(14) + pw + S(6), S(12), ty[2], ty[3], a)
                else
                    local ty = TYPES[an.type] or TYPES.pv
                    pw = U.Pastille(ty[1], dx + S(14), S(12), ty[2], ty[3], a)
                end
                local pay = ({ paye = { "Payé", C.VertF, C.VertC }, impaye = { "Impayé", C.RougeF, C.RougeC },
                    converti = { "Converti en cellule", C.Actif, C.Gris }, attente = { "En attente", C.Actif, C.Gris } })[an.paiement]
                if pay and (an.amende or 0) > 0 then pw = pw + S(6) + U.Pastille(pay[1], dx + S(14) + pw + S(6), S(12), pay[2], pay[3], a) end
                H.Texte(U.Date(an.d) .. " · n°" .. an.id .. " · " .. (an.agent or ""), P.Petit, w - S(14), S(14), C.Doux, a, 2)
                H.Texte(H.Couper(an.motif or "", P.Gras, w - S(260)), P.Gras, dx + S(14), S(12) + S(20) + S(6), C.Texte, a)
                local resume = {}
                if (an.amende or 0) > 0 then resume[#resume + 1] = H.Argent(an.amende) end
                if (an.cellule or 0) > 0 then resume[#resume + 1] = an.cellule .. " min" end
                if (an.points or 0) > 0 then resume[#resume + 1] = "−" .. an.points .. " pts" end
                H.Texte(table.concat(resume, " · "), P.Gras, w - S(14), S(12) + S(20) + S(6), C.Ambre, a, 2)
                for k, t in ipairs(lignes) do
                    H.Texte(t, P.Petit, dx + S(14), S(12) + S(20) + S(6) + LH.Gras + S(4) + (k - 1) * (LH.Petit + S(2)), C.Gris, a)
                end
            end
        end
        local function vide(texte, c)
            local v = liste:Add("DPanel") v:Dock(TOP) v:SetTall(S(60)) v:DockMargin(0, 0, S(6), 0)
            v.Paint = function(_, w, h) H.Boite(0, 0, w, h, S(12), C.Carte) H.Texte(texte, P.Texte, S(16), (h - LH.Texte) / 2, c) end
        end

        local casier = f.antecedents or {}
        titreRubrique("Casier judiciaire · délits et crimes", #casier)
        for _, an in ipairs(casier) do entree(an, true) end
        if #casier == 0 then vide("Casier judiciaire vierge.", C.VertC) end

        local contr, permisH = f.contraventions or {}, f.permisHist or {}
        local impayes = 0
        for _, an in ipairs(contr) do if an.paiement == "impaye" then impayes = impayes + 1 end end
        titreRubrique("Contraventions" .. (impayes > 0 and (" · " .. impayes .. " impayée(s)") or ""), #contr, T.ouvertContr,
            function() T.ouvertContr = not T.ouvertContr construireFiche(f) end)
        if T.ouvertContr then
            for _, an in ipairs(contr) do entree(an, false) end
            if #contr == 0 then vide("Aucune contravention.", C.Doux) end
        end
        titreRubrique("Permis · retraits de points", #permisH, T.ouvertPermis,
            function() T.ouvertPermis = not T.ouvertPermis construireFiche(f) end)
        if T.ouvertPermis then
            for _, an in ipairs(permisH) do entree(an, false) end
            if #permisH == 0 then vide("Aucun retrait de points.", C.Doux) end
        end
    end

    local vide = vgui.Create("DPanel", fiche)
    vide:Dock(FILL)
    vide.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
        H.Icone("search", w / 2, h / 2 - S(26), S(34), C.Doux)
        H.Texte("Cherche une personne ou contrôle son identité (G).", P.Texte, w / 2, h / 2 + S(4), C.Gris, 255, 1)
    end

    p.Maj = function(self, typ)
        if typ == "recherche" then remplirResultats(T.donnees.recherche) end
        if typ == "fiche" then construireFiche(T.donnees.fiche) end
    end
    if T.donnees.fiche then construireFiche(T.donnees.fiche) end
end

---------------------------------------------------------------- page : barème
local function pageBareme(p)
    entete(p, "Barème des infractions", "Contravention : amende · délit : casier, cellule courte si grave · crime : cellule · plafond " .. cfg.Prison.PlafondMin .. " min")
    local P, LH = U.P, U.LH
    local cat = "route"
    p.Paint = function(self, w) self.PaintEntete(w) end

    local regles = vgui.Create("DPanel", p)
    regles:SetPos(0, S(58))
    regles:SetTall(S(34))
    local textesRegles = {
        { "Version « avec arme » : remplace la version simple", C.Blanc },
        { "Casier : délits et crimes seulement", C.RougeC },
        { "Impayé : +" .. cfg.Prison.MinutesPar100 .. " min / " .. (cfg.Prison.TrancheImpaye or 100) .. " € à un écrou", C.Ambre },
        { "Amende prélevée d'office (poche puis banque)", C.Ambre },
        { "Permis : " .. cfg.Permis.Points .. " points, 0 = permis retiré", C.BleuC },
    }
    regles.Paint = function(_, w, h)
        local x = 0
        for _, r in ipairs(textesRegles) do
            local tw = H.Largeur(r[1], P.Petit) + S(32)
            if x + tw > w then break end
            H.Boite(x, 0, tw, h, h / 2, C.Carte)
            H.Rond(x + S(14), h / 2, S(3), r[2])
            H.Texte(r[1], P.Petit, x + S(24), (h - LH.Petit) / 2, C.Gris)
            x = x + tw + S(8)
        end
    end

    local onglets = vgui.Create("EditablePanel", p)
    onglets:SetPos(0, S(104))
    onglets:SetTall(S(32))
    for _, c in ipairs(B.Categories) do
        local o = vgui.Create("DButton", onglets)
        o:SetText("")
        o:Dock(LEFT)
        o:DockMargin(0, 0, S(6), 0)
        o:SetWide(H.Largeur(c.nom, P.Gras) + S(28))
        o.v = 0
        o.Paint = function(self, w, h)
            self.v = U.Approche(self.v, cat == c.id and 1 or (self:IsHovered() and 0.25 or 0), 14)
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.Blanc, self.v * 0.92))
            H.Texte(c.nom, P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, { 17, 17, 17 }, self.v), 255, 1)
        end
        o.DoClick = function() cat = c.id p:Remplir() surface.PlaySound("ui/buttonclick.wav") end
    end

    local liste = U.Defilement(p)
    liste:SetPos(0, S(148))
    p.PerformLayout = function(self, w, h)
        regles:SetWide(w)
        onglets:SetWide(w)
        liste:SetSize(w, h - S(148))
    end

    function p:Remplir()
        liste:Clear()
        local entete2 = liste:Add("DPanel")
        entete2:Dock(TOP) entete2:SetTall(S(26)) entete2:DockMargin(0, 0, S(8), S(4))
        entete2.Paint = function(_, w, h)
            H.Texte("INFRACTION", P.Label, S(16), S(6), C.Doux)
            H.Texte("CELLULE", P.Label, w - S(16), S(6), C.Doux, 255, 2)
            H.Texte("AMENDE", P.Label, w - S(110), S(6), C.Doux, 255, 2)
            H.Texte("POINTS", P.Label, w - S(220), S(6), C.Doux, 255, 2)
        end
        local rang = 0
        for _, inf in ipairs(B.Liste) do
            if inf.cat == cat then
                rang = rang + 1
                local l = liste:Add("DPanel")
                l:Dock(TOP) l:SetTall(S(44)) l:DockMargin(0, 0, S(8), S(4))
                U.Echelonner(l, rang)
                local montant = B.Montant(inf)
                l.Paint = function(self, w, h)
                    local pr = U.Progression(self)
                    local a, dx = 255 * pr, (1 - pr) * S(14)
                    H.Boite(dx, 0, w - dx, h, S(10), C.Carte, a)
                    local nx = H.Texte(H.Couper(inf.nom, P.Texte, w - S(500)), P.Texte, dx + S(16), (h - LH.Texte) / 2, C.Texte, a)
                    local px = dx + S(26) + nx
                    px = px + U.PastilleClasse(inf.classe, px, (h - S(20)) / 2, a) + S(6)   -- 1.16.0
                    if inf.saisie then U.Pastille("saisie", px, (h - S(20)) / 2, C.Actif, C.Gris, a) end
                    H.Texte(inf.cellule > 0 and (inf.cellule .. " min") or "—", P.Gras, w - S(16), (h - LH.Gras) / 2, inf.cellule > 0 and C.RougeC or C.Doux, a, 2)
                    H.Texte(montant > 0 and H.Argent(montant) or "—", P.Gras, w - S(110), (h - LH.Gras) / 2, montant > 0 and C.Ambre or C.Doux, a, 2)
                    H.Texte(inf.points > 0 and ("−" .. inf.points) or "—", P.Gras, w - S(220), (h - LH.Gras) / 2, inf.points > 0 and C.BleuC or C.Doux, a, 2)
                end
            end
        end
    end
    p:Remplir()
end

---------------------------------------------------------------- page : effectifs
local function pageEffectifs(p)
    entete(p, "Effectifs", "Police nationale et RAID · tout agent qui prend le métier apparaît ici")
    U.Requete(4)
    local P, LH = U.P, U.LH
    local filtre = "tous"
    local choisi
    p.Paint = function(self, w, h)
        self.PaintEntete(w)
        if not T.donnees.effectifs then chargement(w, h) end
    end

    local filtres = vgui.Create("EditablePanel", p)
    filtres:SetPos(0, S(58))
    filtres:SetTall(S(32))
    for _, f in ipairs({ { "tous", "Tous" }, { "police", "Police" }, { "commissaire", "Commissaires" }, { "raid", "RAID" } }) do
        local o = vgui.Create("DButton", filtres)
        o:SetText("")
        o:Dock(LEFT) o:DockMargin(0, 0, S(6), 0)
        o:SetWide(H.Largeur(f[2], P.Gras) + S(28))
        o.v = 0
        o.Paint = function(self, w, h)
            self.v = U.Approche(self.v, filtre == f[1] and 1 or (self:IsHovered() and 0.25 or 0), 14)
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.Blanc, self.v * 0.92))
            H.Texte(f[2], P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, { 17, 17, 17 }, self.v), 255, 1)
        end
        o.DoClick = function() filtre = f[1] p:Remplir() end
    end

    local liste = U.Defilement(p)
    liste:SetPos(0, S(102))
    local detail = vgui.Create("EditablePanel", p)
    p.PerformLayout = function(self, w, h)
        local dW = S(320)
        filtres:SetWide(w - dW - S(16))
        liste:SetSize(w - dW - S(16), h - S(102))
        detail:SetPos(w - dW, S(58))
        detail:SetSize(dW, h - S(58))
    end

    local function peutSpe(moi, id)
        local d = cfg.Specialites[id]
        if not d then return false end
        if moi.staff then return true end                        -- staff : toutes les spécialités (v1.6.3)
        if moi.chefRaid then return d.corps == "raid" end        -- 1.14.18 : le Chef du RAID ne gère que le RAID
        if moi.direction then return true end
        if moi.gereSpe and d.corps == "police" then return true end   -- 1.14.10 : Capitaine et plus
        if d.gestionOfficiers and moi.officierPN then return true end -- 1.18.0 : PJ gérée par tous les officiers PN
        return d.chef and moi.chef == id
    end

    local function construireDetail()
        detail:Clear()
        local d = T.donnees.effectifs
        if not d or not choisi then
            detail.Paint = function(_, w, h)
                H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
                local l = H.Lignes("Choisis un agent pour voir sa fiche, son grade et ses spécialités.", P.Texte, w - S(40), 3)
                for i, t in ipairs(l) do H.Texte(t, P.Texte, w / 2, h / 2 - S(20) + (i - 1) * (LH.Texte + S(3)), C.Gris, 255, 1) end
            end
            return
        end
        local ag, moi = choisi, d.moi or {}
        local recu = RealTime()
        local soi = ag.id == moi.id
        detail.Paint = function(_, w, h)
            local pr = U.Sortie((RealTime() - recu) / 0.3)
            local a = 255 * pr
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord, a)
            H.Rond(S(44), S(44), S(26), C.Actif, a)
            H.Texte(initiales(ag.nom), P.Moyen, S(44), S(44) - LH.Moyen / 2, C.Gris, a, 1)
            H.Texte(H.Couper(ag.nom, P.Moyen, w - S(96)), P.Moyen, S(82), S(24), C.Texte, a)
            H.Texte(ag.mat .. " · " .. H.Duree(ag.temps or 0) .. " de service", P.Petit, S(82), S(24) + LH.Moyen + S(3), C.Gris, a)
            H.Texte("GRADE", P.Label, S(18), S(96), C.Doux, a)
            local ins = U.Insigne(ag.corps, ag.grade, ag.chefRaid)
            local gx = S(18)
            if ins then
                U.Image(ins, gx, S(96) + LH.Label + S(2), S(32), S(32), a)
                if ag.corps == "raid" and not ag.chefRaid then U.MarqueRaid(gx, S(96) + LH.Label + S(2), S(32), a) end   -- 1.14.21
                gx = gx + S(40)
            end
            H.Texte(H.Couper(LPPolice.NomGrade(ag.corps, ag.grade, ag.chefRaid), P.Moyen, w - gx - S(110)), P.Moyen, gx, S(96) + LH.Label + S(4) + (ins and (S(32) - LH.Moyen) / 2 or 0),
                ag.chefRaid and C.Ambre or (ag.corps == "raid" and C.Blanc or C.Texte), a)
            if ag.bl then
                -- 1.22.0 : blacklist du métier de policier (une seule ligne tient ici : elle passe avant la mise à pied)
                local t = "Blacklisté du métier" .. ((ag.blPar or "") ~= "" and (" par " .. ag.blPar) or "") .. " · " .. os.date("%d/%m", ag.bl)
                H.Texte(H.Couper(t, P.Petit, w - S(36)), P.Petit, S(18), S(96) + LH.Label + S(2) + math.max(S(32), LH.Moyen) + S(8), C.RougeC, a)
            elseif ag.susp and ag.susp > (d.maintenant or os.time()) then
                -- sous la ligne du grade (insigne de 32 px)
                H.Texte("Mis à pied jusqu'au " .. os.date("%d/%m à %H:%M", ag.susp), P.Petit, S(18), S(96) + LH.Label + S(2) + math.max(S(32), LH.Moyen) + S(8), C.RougeC, a)
            end
            H.Texte("SPÉCIALITÉS", P.Label, S(18), S(180), C.Doux, a)
            if soi then H.Texte("C'est ta fiche : un supérieur doit la modifier.", P.Petit, S(18), h - S(28), C.Doux, a) end
        end
        local function envoyer(action, valeur)
            net.Start("LPPolice.Agent")
                net.WriteUInt(ag.id, 32)
                net.WriteUInt(action, 3)
                net.WriteString(valeur or "")
            net.SendToServer()
        end
        -- droits calculés comme sur le serveur (qui revérifie tout)
        local droits = soi and {} or LPPolice.Droits({ corps = moi.corps, grade = moi.grade, chefRaid = moi.chefRaid },
            { corps = ag.corps, grade = ag.grade, chefRaid = ag.chefRaid })
        local maintenant = d.maintenant or os.time()
        local suspendu = ag.susp and ag.susp > maintenant

        -- 1.22.0 : blacklist du métier de policier (Commandant et plus, commissaires, staff). Le serveur revérifie tout.
        local fermes = (cfg.Blacklist or {}).Corps or {}
        if not soi and fermes[ag.corps] and (moi.staff or LPPolice.PeutBlacklister(
                { corps = moi.corps, grade = moi.grade, chefRaid = moi.chefRaid }, { corps = ag.corps, grade = ag.grade })) then
            local noir = ag.bl ~= nil
            local repos = noir and "Lever la blacklist" or "Blacklister"
            local bl = vgui.Create("DButton", detail)
            bl:SetText("")
            bl.texte = repos
            bl.v = 0
            local function placer()
                local bw = H.Largeur(bl.texte, P.Gras) + S(26)
                bl:SetSize(bw, S(26))
                bl:SetPos(detail:GetWide() - S(18) - bw, S(66))
            end
            placer()
            bl:SetTooltip(noir and "Le personnage pourra de nouveau prendre le métier de policier."
                or "Le personnage ne pourra plus prendre le métier de policier. Sa fiche est conservée.")
            bl.Paint = function(self, w, h)
                self.v = U.Approche(self.v, self:IsHovered() and 1 or 0, 14)
                local arme = (self.armeJusqu or 0) > RealTime()
                H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.RougeF, arme and 1 or (noir and 0.2 or 0.45 + 0.55 * self.v)))
                H.Texte(self.texte, P.Gras, w / 2, (h - LH.Gras) / 2, (noir and not arme) and H.Melange(C.Gris, C.Texte, self.v) or C.RougeC, 255, 1)
            end
            bl.DoClick = function(self)
                surface.PlaySound("ui/buttonclick.wav")
                if noir or (self.armeJusqu or 0) > RealTime() then
                    net.Start("LPPolice.Blacklist")
                        net.WriteUInt(ag.id, 32)
                        net.WriteBool(not noir)
                    net.SendToServer()
                    self.armeJusqu = 0
                    return
                end
                self.armeJusqu = RealTime() + 4
                self.texte = "Confirmer ?"
                placer()
                timer.Simple(4, function()
                    if IsValid(self) and (self.armeJusqu or 0) <= RealTime() then self.texte = repos placer() end
                end)
            end
        end
        if droits.retrograder then
            local moins = U.Bouton(detail, "−", "neutre", function() envoyer(2) end)
            moins:SetPos(detail:GetWide() - S(18) - S(84), S(108)) moins:SetSize(S(40), S(36))
        end
        if droits.promouvoir then
            local plus = U.Bouton(detail, "+", "primaire", function() envoyer(1) end)
            plus:SetPos(detail:GetWide() - S(18) - S(40), S(108)) plus:SetSize(S(40), S(36))
        end

        -- mise à pied (bas du panneau)
        if droits.sanctionner then
            local yb = detail:GetTall() - S(128)
            local lab = vgui.Create("DPanel", detail)
            lab:SetPos(S(18), yb) lab:SetSize(detail:GetWide() - S(36), LH.Label + S(4))
            lab.Paint = function() H.Texte("MISE À PIED", P.Label, 0, 0, C.Doux) end
            yb = yb + LH.Label + S(10)
            if suspendu then
                local b = U.Bouton(detail, "Lever la mise à pied", "neutre", function() envoyer(6) end)
                b:SetPos(S(18), yb) b:SetSize(detail:GetWide() - S(36), S(40))
            else
                -- 1.22.0 : durées plafonnées selon le grade de l'agent qui sanctionne (LPPolice.MiseAPiedMax)
                local plafond = LPPolice.MiseAPiedMax(moi.corps, moi.grade)
                local durees = {}
                for _, h in ipairs(LPPolice.DureesMiseAPied) do
                    if not plafond or h <= plafond then durees[#durees + 1] = h end
                end
                local duree = durees[1]
                local x = S(18)
                local cw = (detail:GetWide() - S(36) - S(6) * (#durees - 1)) / math.max(#durees, 1)
                for _, h in ipairs(durees) do
                    local c = vgui.Create("DButton", detail)
                    c:SetText("")
                    c:SetPos(x, yb) c:SetSize(cw, S(32))
                    c.v = 0
                    local t = h >= 24 and ((h / 24) .. " j") or (h .. " h")
                    c.Paint = function(self, w, hh)
                        self.v = U.Approche(self.v, duree == h and 1 or 0, 14)
                        H.Boite(0, 0, w, hh, hh / 2, H.Melange(C.Champ, C.RougeF, self.v))
                        H.Texte(t, P.Gras, w / 2, (hh - LH.Gras) / 2, H.Melange(C.Gris, C.RougeC, self.v), 255, 1)
                    end
                    c.DoClick = function() duree = h surface.PlaySound("ui/buttonclick.wav") end
                    x = x + cw + S(6)
                end
                local b = U.Bouton(detail, "Mettre à pied", "danger", function() if duree then envoyer(5, tostring(duree)) end end)
                b:SetPos(S(18), yb + S(40)) b:SetSize(detail:GetWide() - S(36), S(40))
            end
        end

        -- staff (superadmin / lp_police_gerer) : grade au choix, dont Commissaire divisionnaire.
        -- Placé au-dessus de la mise à pied ; le serveur revérifie la permission.
        local grades = cfg.Grades[ag.corps]
        if moi.staff and grades and #grades > 1 then
            -- 1.22.0 : 13 grades de police → 7 par ligne (2 lignes, comme avant avec 9 grades), libellés en petit
            local parLigne = ag.corps == "commissaire" and 3 or (#grades > 10 and 7 or 5)
            local petit = parLigne > 5
            local lignes = math.ceil(#grades / parLigne)
            local bas = droits.sanctionner and (detail:GetTall() - S(128) - S(16)) or (detail:GetTall() - S(40))
            local yb = bas - lignes * S(32) - (lignes - 1) * S(6) - LH.Label - S(10)
            local lab = vgui.Create("DPanel", detail)
            lab:SetPos(S(18), yb) lab:SetSize(detail:GetWide() - S(36), LH.Label + S(4))
            lab.Paint = function() H.Texte("STAFF · FIXER LE GRADE", P.Label, 0, 0, C.Ambre) end
            yb = yb + LH.Label + S(10)
            local cw = (detail:GetWide() - S(36) - S(6) * (parLigne - 1)) / parLigne
            local NOMS_COM = { "Stagiaire", "Commissaire", "Divisionnaire" }   -- 1.22.0
            for n, def in ipairs(grades) do
                local col, ligne = (n - 1) % parLigne, math.floor((n - 1) / parLigne)
                local c = vgui.Create("DButton", detail)
                c:SetText("")
                c:SetPos(S(18) + col * (cw + S(6)), yb + ligne * S(38))
                c:SetSize(cw, S(32))
                c:SetTooltip(def.nom)
                local t = ag.corps == "commissaire" and NOMS_COM[n] or def.court
                c.v = 0
                c.Paint = function(self, w, hh)
                    local actuel = ag.grade == n
                    self.v = U.Approche(self.v, actuel and 1 or (self:IsHovered() and 0.35 or 0), 14)
                    H.Boite(0, 0, w, hh, hh / 2, H.Melange(C.Champ, C.AmbreF, self.v))
                    local pol, lh = petit and P.Label or P.Gras, petit and LH.Label or LH.Gras
                    H.Texte(t, pol, w / 2, (hh - lh) / 2, H.Melange(C.Gris, C.Ambre, self.v), 255, 1)
                end
                c.DoClick = function()
                    if ag.grade == n then return end
                    surface.PlaySound("ui/buttonclick.wav")
                    envoyer(7, tostring(n))
                end
            end
        end

        -- 1.18.2 : staff : retirer l'agent des effectifs (deux clics : le premier demande confirmation)
        if moi.staff then
            local bas = droits.sanctionner and (detail:GetTall() - S(128) - S(16)) or (detail:GetTall() - S(40))
            local haut = 0
            if grades and #grades > 1 then
                local lignes = math.ceil(#grades / (ag.corps == "commissaire" and 3 or (#grades > 10 and 7 or 5)))
                haut = lignes * S(38) - S(6) + LH.Label + S(10)
            end
            local sup = U.Bouton(detail, "Supprimer des effectifs", "danger")
            sup:SetPos(S(18), bas - haut - S(52)) sup:SetSize(detail:GetWide() - S(36), S(36))
            sup:SetTooltip("Efface la fiche : grade, spécialités, temps de service.")
            sup.DoClick = function(self)
                surface.PlaySound("ui/buttonclick.wav")
                if (self.armeJusqu or 0) > RealTime() then
                    self.armeJusqu = 0
                    self.texte = "Supprimer des effectifs"
                    envoyer(0)
                    choisi = nil
                    return
                end
                self.armeJusqu = RealTime() + 4
                self.texte = "Confirmer la suppression ?"
                timer.Simple(4, function() if IsValid(self) and (self.armeJusqu or 0) <= RealTime() then self.texte = "Supprimer des effectifs" end end)
            end
        end

        -- spécialités du corps de l'agent
        local y = S(180) + LH.Label + S(10)
        local x = S(18)
        local mesSpes = {}
        for _, id in ipairs(spesListe(ag.spes)) do mesSpes[id] = true end
        for _, id in ipairs(cfg.OrdreSpecialites) do
            local def = cfg.Specialites[id]
            if def.corps == (ag.corps == "commissaire" and "police" or ag.corps) and ag.corps ~= "commissaire" then
                local logo = U.LogoSpe(id)
                local tw = H.Largeur(def.nom, P.Gras) + S(30) + (logo and S(24) or 0)
                if x + tw > detail:GetWide() - S(18) then x = S(18) y = y + S(40) end
                local b = vgui.Create("DButton", detail)
                b:SetText("")
                b:SetPos(x, y) b:SetSize(tw, S(32))
                b.v = mesSpes[id] and 1 or 0
                local autorise = (moi.staff or not soi) and peutSpe(moi, id)
                b.Paint = function(self, w, h)
                    self.v = U.Approche(self.v, mesSpes[id] and 1 or 0, 14)
                    local c = def.couleur
                    H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, { c[1] * 0.35, c[2] * 0.35, c[3] * 0.35 }, self.v), autorise and 255 or 150)
                    local lg = U.LogoSpe(id)
                    if lg then
                        U.Image(lg, S(8), S(4), h - S(8), h - S(8), (autorise and 255 or 150) * (0.45 + 0.55 * self.v))
                        H.Texte(def.nom, P.Gras, S(8) + h - S(8) + S(6), (h - LH.Gras) / 2, H.Melange(C.Doux, c, self.v), autorise and 255 or 150)
                    else
                        H.Texte(def.nom, P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Doux, c, self.v), autorise and 255 or 150, 1)
                    end
                    if ag.chef == id then H.Rond(w - S(8), S(8), S(4), C.Ambre) end
                end
                b.DoClick = function() if autorise then envoyer(3, id) end end
                b:SetCursor(autorise and "hand" or "arrow")
                x = x + tw + S(6)
            end
        end
        -- chef de spécialité (direction)
        y = y + S(52)
        if (((moi.direction or moi.gereSpe) and not soi and not moi.chefRaid) or moi.staff) and ag.corps == "police" then
            local lab = vgui.Create("DPanel", detail)
            lab:SetPos(S(18), y) lab:SetSize(detail:GetWide() - S(36), LH.Label + S(4))
            lab.Paint = function() H.Texte("CHEF DE SPÉCIALITÉ", P.Label, 0, 0, C.Doux) end
            y = y + LH.Label + S(10)
            x = S(18)
            for _, id in ipairs(cfg.OrdreSpecialites) do
                local def = cfg.Specialites[id]
                if def.chef and mesSpes[id] then
                    local t = ag.chef == id and ("Chef " .. def.nom .. " ✓") or ("Nommer chef " .. def.nom)
                    local bw = H.Largeur(t, P.Bouton) + S(30)
                    local b = U.Bouton(detail, t, ag.chef == id and "succes" or "neutre", function() envoyer(4, ag.chef == id and "" or id) end)
                    b:SetPos(x, y) b:SetSize(bw, S(36))
                    y = y + S(42)
                end
            end
        end
        if ag.corps == "raid" and not moi.chefRaid and not moi.staff then
            local note = vgui.Create("DPanel", detail)
            note:SetPos(S(18), y) note:SetSize(detail:GetWide() - S(36), S(40))
            note.Paint = function()
                H.Texte("Grades et spécialités du RAID : gérés par le Chef du RAID.", P.Petit, 0, 0, C.Doux)
            end
        end
    end

    function p:Remplir()
        liste:Clear()
        local d = T.donnees.effectifs
        if not d then return end
        -- « Tous » : une seule ligne par personnage (une fiche existe par corps où il a déjà pris le métier).
        -- Fiche retenue : celle du corps où il est en service, sinon la plus récemment vue.
        local garder = nil
        if filtre == "tous" then
            garder = {}
            local meilleur = {}
            local function score(ag) return (ag.enService and 1e12 or 0) + (ag.vu or 0) end
            for _, ag in ipairs(d.agents or {}) do
                local m = meilleur[ag.perso]
                if not m or score(ag) > score(m) then meilleur[ag.perso] = ag end
            end
            for _, ag in ipairs(d.agents or {}) do
                if meilleur[ag.perso] == ag then garder[ag.id] = true end
            end
        end
        -- 1.14.21 : ordre commissaires → RAID (Chef du RAID en tête) → police, grade décroissant ; une section par corps
        local ORDRE = { commissaire = 1, raid = 2, police = 3 }
        local SECTIONS = { commissaire = { "COMMISSAIRES", C.Ambre }, raid = { "RAID", C.Blanc }, police = { "POLICE NATIONALE", C.Bleu } }
        local agents = {}
        for _, ag in ipairs(d.agents or {}) do
            if (garder and garder[ag.id]) or ag.corps == filtre then agents[#agents + 1] = ag end
        end
        table.sort(agents, function(x, y)
            local ox, oy = ORDRE[x.corps] or 9, ORDRE[y.corps] or 9
            if ox ~= oy then return ox < oy end
            if (x.chefRaid == true) ~= (y.chefRaid == true) then return x.chefRaid == true end
            if (x.grade or 0) ~= (y.grade or 0) then return (x.grade or 0) > (y.grade or 0) end
            return x.nom < y.nom
        end)
        local rang, section = 0, nil
        for _, ag in ipairs(agents) do
            if ag.corps ~= section then
                section = ag.corps
                local sec = SECTIONS[section] or { string.upper(section), C.Gris }
                local nb = 0
                for _, x in ipairs(agents) do if x.corps == section then nb = nb + 1 end end
                local t = liste:Add("DPanel")
                t:Dock(TOP) t:SetTall(LH.Label + S(16)) t:DockMargin(S(4), rang > 0 and S(10) or 0, S(8), S(2))
                t.Paint = function(_, w, h)
                    H.Boite(0, (h - S(10)) / 2, S(3), S(10), S(1), sec[2])
                    local tw = H.Texte(sec[1], P.Label, S(12), (h - LH.Label) / 2, sec[2])
                    H.Texte(nb .. " agent" .. (nb > 1 and "s" or ""), P.Label, S(22) + tw, (h - LH.Label) / 2, C.Doux)
                end
            end
            do
                rang = rang + 1
                local l = liste:Add("DButton")
                l:SetText("")
                l:Dock(TOP) l:SetTall(S(56)) l:DockMargin(0, 0, S(8), S(4))
                l.v = 0
                U.Echelonner(l, math.min(rang, 16))
                l.Paint = function(self, w, h)
                    local pr = U.Progression(self)
                    local a, dx = 255 * pr, (1 - pr) * S(14)
                    self.v = U.Approche(self.v, (choisi and choisi.id == ag.id) and 1 or (self:IsHovered() and 0.4 or 0), 14)
                    H.Boite(dx, 0, w - dx, h, S(12), H.Melange(C.Carte, C.Actif, self.v), a)
                    local coul = ag.corps == "raid" and C.Blanc or (ag.corps == "commissaire" and C.Ambre or C.Bleu)
                    H.Boite(dx, S(12), S(3), h - S(24), S(2), coul, a)
                    H.Texte(H.Couper(ag.nom, P.Gras, w * 0.3), P.Gras, dx + S(16), S(10), C.Texte, a)
                    H.Texte(ag.mat, P.Petit, dx + S(16), S(10) + LH.Gras + S(3), C.Doux, a)
                    local gx = dx + w * 0.32
                    local ins = U.Insigne(ag.corps, ag.grade, ag.chefRaid)
                    if ins then
                        U.Image(ins, gx, (h - S(30)) / 2, S(30), S(30), a)
                        if ag.corps == "raid" and not ag.chefRaid then U.MarqueRaid(gx, (h - S(30)) / 2, S(30), a) end   -- 1.14.21
                        gx = gx + S(38)
                    end
                    H.Texte(H.Couper(LPPolice.NomGrade(ag.corps, ag.grade, ag.chefRaid), P.Texte, w * 0.58 - gx + dx - S(8)), P.Texte, gx, (h - LH.Texte) / 2,
                        ag.chefRaid and C.Ambre or (ag.corps == "raid" and C.Blanc or C.Gris), a)
                    local px = dx + w * 0.58
                    for _, id in ipairs(spesListe(ag.spes)) do
                        px = px + U.PastilleSpe(id, px, (h - S(22)) / 2, a, ag.chef == id) + S(4)
                    end
                    if ag.bl then
                        local t = "Blacklisté"
                        U.Pastille(t, w - S(14) - H.Largeur(t, P.Label) - S(16), (h - S(20)) / 2, C.RougeF, C.RougeC, a)
                    elseif ag.susp and ag.susp > (d.maintenant or os.time()) then
                        local t = "Mis à pied"
                        U.Pastille(t, w - S(14) - H.Largeur(t, P.Label) - S(16), (h - S(20)) / 2, C.RougeF, C.RougeC, a)
                    elseif ag.enService then
                        H.Rond(w - S(20), h / 2, S(4), C.Vert, a)
                    else
                        H.Texte(ag.vu and U.Date(ag.vu) or "—", P.Petit, w - S(14), (h - LH.Petit) / 2, C.Doux, a, 2)
                    end
                end
                l.DoClick = function() choisi = ag construireDetail() surface.PlaySound("ui/buttonclick.wav") end
            end
        end
    end

    p.Maj = function(self, typ)
        if typ ~= "effectifs" then return end
        -- garde la sélection après une modification
        if choisi then
            for _, ag in ipairs(T.donnees.effectifs.agents or {}) do if ag.id == choisi.id then choisi = ag end end
        end
        self:Remplir()
        construireDetail()
    end
    p:InvalidateLayout(true)   -- tailles connues avant de placer les boutons du détail
    if T.donnees.effectifs then p:Maj("effectifs") else construireDetail() end
end

---------------------------------------------------------------- page : appels 17 (signalements du téléphone)
local function pageAppels(p)
    entete(p, "Appels 17", "Signalements reçus des téléphones · position jointe · tout agent en service peut prendre ou assigner")
    local P, LH = U.P, U.LH
    if not (LPTel and LPTel.Centrale and LPTel.CentraleAction) then
        p.Paint = function(self, w, h)
            self.PaintEntete(w)
            H.Texte("Le téléphone maison (lp_telephone v1.3 ou plus) n'est pas installé sur le serveur.", P.Texte, 0, S(70), C.Doux)
        end
        return
    end
    local CEN, URG = LPTel.CENTRALE, LPTel.URG
    local ETATS = { [URG.ENVOYE] = "À prendre", [URG.PRIS] = "Pris en charge", [URG.SUR_PLACE] = "Sur place" }
    local function couleur(s) return s.etat == URG.ENVOYE and C.Rouge or (s.etat == URG.PRIS and C.Ambre or C.Vert) end
    local choisi
    local function signalement(id)
        for _, s in ipairs(LPTel.Centrale.liste or {}) do if s.id == id then return s end end
    end
    p.Paint = function(self, w, h)
        self.PaintEntete(w)
        if #(LPTel.Centrale.liste or {}) == 0 then
            H.Texte("Aucun appel en cours.", P.Moyen, S(190), S(150), C.Texte, 255, 1)
            H.Texte("Les nouveaux signalements arrivent ici avec une alerte.", P.Petit, S(190), S(150) + LH.Moyen + S(6), C.Gris, 255, 1)
        end
    end

    local liste = U.Defilement(p)
    liste:SetPos(0, S(58))
    local detail = vgui.Create("EditablePanel", p)
    p.PerformLayout = function(self, w, h)
        liste:SetSize(S(380), h - S(58))
        detail:SetPos(S(396), S(58))
        detail:SetSize(w - S(396), h - S(58))
    end

    local function remplirListe()
        liste:Clear()
        for i, s in ipairs(LPTel.Centrale.liste or {}) do
            local b = liste:Add("DButton")
            b:SetText("")
            b:Dock(TOP)
            b:SetTall(S(84))
            b:DockMargin(0, 0, S(6), S(8))
            b.v = 0
            U.Echelonner(b, i)
            b.Paint = function(self, w, h)
                local pr = U.Progression(self)
                local a, dx = 255 * pr, (1 - pr) * S(12)
                self.v = U.Approche(self.v, choisi == s.id and 1 or (self:IsHovered() and 0.4 or 0), 14)
                H.Boite(dx, 0, w - dx, h, S(12), H.Melange(C.Carte, C.Actif, self.v), a)
                local c = couleur(s)
                if s.etat == URG.ENVOYE then H.Rond(dx + S(22), S(24), S(6) + S(4) * ((RealTime() * 1.2) % 1), c, 120 * a / 255) end
                H.Rond(dx + S(22), S(24), S(5), c, a)
                H.Texte("17 · " .. s.categorie, P.Gras, dx + S(38), S(14), C.Texte, a)
                H.Texte(os.date("%H:%M", s.cree), P.Petit, w - S(14), S(16), C.Gris, a, 2)
                H.Texte(H.Couper(s.texte, P.Petit, w - dx - S(52)), P.Petit, dx + S(38), S(14) + LH.Gras + S(4), { 214, 219, 228 }, a)
                local etat = ETATS[s.etat] .. (s.agent ~= "" and (" · " .. s.agent) or "")
                H.Texte(H.Couper(LPTel.Distance(s.x, s.y, s.z) .. " · " .. etat, P.Petit, w - dx - S(52)), P.Petit, dx + S(38), h - S(14) - LH.Petit, c, a)
            end
            b.DoClick = function() choisi = s.id p:Detail() surface.PlaySound("ui/buttonclick.wav") end
        end
    end

    local function empreinte(s)
        if not s then return "" end
        local d = LPTel.Centrale.droits or {}
        local pats = {}
        for _, pt in ipairs(LPTel.Centrale.patrouilles or {}) do pats[#pats + 1] = pt.id .. pt.n .. tostring(pt.engagee) end
        return s.id .. ":" .. s.etat .. ":" .. s.agent .. ":" .. #(s.fil or {}) .. ":" .. #(LPTel.Centrale.agents or {}) .. ":" .. table.concat(pats, ",")
            .. ":" .. tostring(d.prendre) .. tostring(d.attribuer) .. ":" .. (LPTel.Centrale.maPatrouille or "")
    end
    function p:Detail()
        local gardee = IsValid(self.saisie) and self.saisie:GetText() or ""
        detail:Clear()
        -- le panneau « detail » est réutilisé : on efface les fonctions de la construction précédente
        -- (sinon elles visent des panneaux supprimés : « Tried to use a NULL Panel »)
        detail.Think, detail.PerformLayout = nil, nil
        local s = choisi and signalement(choisi)
        self.empreinte = empreinte(s)
        if not s then
            detail.Paint = function(_, w, h)
                if #(LPTel.Centrale.liste or {}) == 0 then return end
                H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
                H.Texte("Choisis un signalement à gauche.", P.Texte, w / 2, h / 2 - LH.Texte / 2, C.Gris, 255, 1)
            end
            return
        end
        local recu = RealTime()
        local lignes = H.Lignes(s.texte, P.Texte, S(560), 4)
        detail.Paint = function(_, w, h)
            local sg = signalement(choisi) or s
            local a = 255 * U.Sortie((RealTime() - recu) / 0.3)
            carte(0, 0, w, S(196), a)
            H.Boite(S(18), S(18), S(44), S(44), S(12), H.Melange(C.Rouge, C.Voile, 0.15), a)
            H.Icone("siren", S(40), S(40), S(22), C.Blanc, a)
            H.Texte("Appel 17 · " .. sg.categorie, P.Moyen, S(76), S(18), C.Texte, a)
            H.Texte("Reçu à " .. os.date("%H:%M", sg.cree) .. " · ligne " .. LPTel.Formater(sg.numero), P.Petit, S(76), S(18) + LH.Moyen + S(4), C.Gris, a)
            local pastille = ETATS[sg.etat] .. (sg.agent ~= "" and (" · " .. sg.agent) or "")
            U.Pastille(pastille, w - S(18) - H.Largeur(pastille, U.P.Label) - S(20), S(24), H.Melange(couleur(sg), C.Voile, 0.65), couleur(sg), a)
            for i, l in ipairs(lignes) do H.Texte(l, P.Texte, S(18), S(80) + (i - 1) * (LH.Texte + S(3)), { 226, 230, 238 }, a) end
            H.Icone("target", S(26), S(196) - S(22), S(14), C.BleuC, a)
            H.Texte(LPTel.Distance(sg.x, sg.y, sg.z), P.Gras, S(40), S(196) - S(22) - LH.Gras / 2, C.BleuC, a)
            -- fil
            H.Texte("ÉCHANGES AVEC L'APPELANT", P.Label, 0, S(342), C.Doux, a)
        end
        -- actions
        local x = 0
        local function bouton(texte, style, fn, larg)
            local b = U.Bouton(detail, texte, style, fn)
            b:SetPos(x, S(206))
            b:SetSize(larg or S(150), S(38))
            x = x + (larg or S(150)) + S(8)
            return b
        end
        local droits = LPTel.Centrale.droits or { prendre = true, assigner = true }
        local maPat = LPTel.Centrale.maPatrouille or ""
        local defPat = maPat ~= "" and LPPolice.Patrouille(maPat)
        local prendre = bouton(defPat and ("Prendre (" .. defPat.nom .. ")") or "Prendre en charge", "succes",
            function() LPTel.CentraleAction(CEN.PRENDRE, function() net.WriteUInt(s.id, 32) end) end, S(200))
        prendre:SetActif(droits.prendre ~= false and s.agentUid ~= LocalPlayer():UserID() and not (maPat ~= "" and s.patrouille == maPat))
        local rep = bouton(LPTel.Suivis[s.id] and "Repère affiché" or "Afficher le repère", "neutre", function(self)
            LPTel.Suivis[s.id] = not LPTel.Suivis[s.id] or nil
            self.texte = LPTel.Suivis[s.id] and "Repère affiché" or "Afficher le repère"
        end, S(170))
        local motifs = vgui.Create("EditablePanel", detail)
        motifs:SetPos(0, S(252))
        motifs:SetSize(S(600), S(38))
        motifs:SetVisible(false)
        bouton("Clôturer", "danger", function() motifs:SetVisible(not motifs:IsVisible()) end, S(120))
        local mx = 0
        for i = 1, 3 do
            local b = U.Bouton(motifs, LPTel.MOTIF[i], i == 2 and "danger" or "neutre", function()
                LPTel.CentraleAction(CEN.CLORE, function() net.WriteUInt(s.id, 32) net.WriteUInt(i, 2) end)
            end)
            b:SetPos(mx, 0)
            b:SetSize(S(140), S(34))
            mx = mx + S(148)
        end
        -- attribuer : à une patrouille (TN750, ou officier sans TN750 — décision du 19/10) ; sinon à un agent (ancien mode)
        local assign = vgui.Create("EditablePanel", detail)
        assign:SetPos(0, S(252))
        local ax = S(96)
        if droits.attribuer and LPTel.Centrale.patrouilles then
            assign.Paint = function(_, w, h)
                H.Texte("ATTRIBUER À", P.Label, 0, (S(34) - U.LH.Label) / 2, C.Doux)
                if #LPTel.Centrale.patrouilles == 0 then H.Texte("Aucune patrouille formée (page Affectations).", P.Petit, S(96), (S(34) - U.LH.Petit) / 2, C.Doux) end
            end
            -- boutons sur deux lignes au plus (la largeur du détail est limitée)
            local ay, maxW, lignes = 0, detail:GetWide() > 0 and detail:GetWide() or S(640), 1
            for _, pt in ipairs(LPTel.Centrale.patrouilles) do
                if pt.id ~= s.patrouille then
                    local libelle = pt.nom .. " · " .. pt.n .. (pt.engagee and " · engagée" or (pt.pause and " · pause" or ""))
                    local bw = H.Largeur(libelle, U.P.Bouton) + S(28)
                    if ax + bw > maxW and lignes < 2 then ax, ay, lignes = S(96), ay + S(40), lignes + 1 end
                    local b = U.Bouton(assign, libelle, pt.engagee and "fantome" or "neutre", function()
                        LPTel.CentraleAction(CEN.ATTRIBUER, function() net.WriteUInt(s.id, 32) net.WriteString(pt.id) end)
                    end)
                    b:SetPos(ax, ay)
                    b:SetSize(bw, S(34))
                    ax = ax + bw + S(6)
                end
            end
            assign.hauteur = ay + S(34)
            ax = maxW
        elseif droits.assigner then
            assign.Paint = function(_, w, h) H.Texte("ASSIGNER À", P.Label, 0, (h - U.LH.Label) / 2, C.Doux) end
            for _, ag in ipairs(LPTel.Centrale.agents or {}) do
                if ag.uid ~= s.agentUid then
                    local b = U.Bouton(assign, ag.nom, "fantome", function()
                        LPTel.CentraleAction(CEN.ASSIGNER, function() net.WriteUInt(s.id, 32) net.WriteUInt(ag.uid, 16) end)
                    end)
                    local bw = H.Largeur(ag.nom, U.P.Bouton) + S(28)
                    b:SetPos(ax, 0)
                    b:SetSize(bw, S(34))
                    ax = ax + bw + S(6)
                end
            end
        else
            assign.Paint = function(_, w, h)
                H.Texte("Les appels sont attribués par TN750 ou, sans TN750, par un officier.", P.Petit, 0, (h - U.LH.Petit) / 2, C.Doux)
            end
            ax = S(600)
        end
        assign:SetSize(math.max(ax, S(100)), assign.hauteur or S(34))
        detail.Think = function()
            if IsValid(assign) and IsValid(motifs) then assign:SetVisible(not motifs:IsVisible()) end
        end

        -- échanges
        local fil = U.Defilement(detail)
        local saisie = U.Champ(detail, "Répondre à l'appelant (signé « Police nationale »)…")
        saisie:SetText(gardee)
        self.saisie = saisie
        local envoyer = U.Bouton(detail, "Envoyer", "primaire", function()
            local t = string.Trim(saisie:GetText())
            if t == "" then return end
            saisie:SetText("")
            LPTel.CentraleAction(CEN.MESSAGE, function() net.WriteUInt(s.id, 32) net.WriteString(t) end)
        end)
        saisie.OnEnter = function() envoyer:DoClick() end
        detail.PerformLayout = function(self, w, h)
            if not (IsValid(fil) and IsValid(saisie) and IsValid(envoyer)) then return end
            fil:SetPos(0, S(362))
            fil:SetSize(w, h - S(362) - S(52))
            saisie:SetPos(0, h - S(40))
            saisie:SetSize(w - S(130), S(40))
            envoyer:SetPos(w - S(120), h - S(40))
            envoyer:SetSize(S(120), S(40))
        end
        local messages = { { s = false, t = s.texte, d = s.cree } }
        for _, m in ipairs(s.fil or {}) do messages[#messages + 1] = m end
        for _, m in ipairs(messages) do
            local l = H.Lignes(m.t, P.Texte, S(460), 6)
            local pnl = fil:Add("DPanel")
            pnl:Dock(TOP)
            pnl:SetTall(#l * (LH.Texte + S(2)) + LH.Label + S(26))
            pnl:DockMargin(0, 0, S(8), S(6))
            pnl.Paint = function(_, w, h)
                local larg = S(40)
                for _, t in ipairs(l) do larg = math.max(larg, H.Largeur(t, P.Texte)) end
                larg = math.max(larg, H.Largeur(m.s and m.n or "Appelant", P.Label)) + S(28)
                local x = m.s and (w - larg) or 0
                H.Boite(x, 0, larg, h, S(14), m.s and C.BleuF or C.Champ)
                H.Texte(m.s and m.n or "Appelant", P.Label, x + S(14), S(8), m.s and C.BleuC or C.RougeC)
                for i, t in ipairs(l) do H.Texte(t, P.Texte, x + S(14), S(10) + LH.Label + (i - 1) * (LH.Texte + S(2)), C.Texte) end
            end
        end
        timer.Simple(0, function() if IsValid(fil) then fil:InvalidateLayout(true) fil:GetVBar():SetScroll(fil:GetCanvas():GetTall()) end end)
        detail:InvalidateLayout(true)
    end

    p.Centrale = function()
        if choisi and not signalement(choisi) then choisi = nil end
        remplirListe()
        -- le détail n'est reconstruit que si CE signalement a changé (la saisie en cours est gardée)
        if empreinte(choisi and signalement(choisi)) ~= p.empreinte or not choisi then p:Detail() end
    end
    hook.Add("LPTel_Centrale", p, function() if IsValid(p) then p.Centrale() end end)
    p.Centrale()
    LPTel.CentraleAction(CEN.LISTE)
end

---------------------------------------------------------------- page : affectations (patrouilles à indicatif)
local function pageAffectations(p)
    local P, LH = U.P, U.LH
    entete(p, "Affectations", "Patrouilles du service · TN750 attribue les appels 17")
    local function affect(action, ecrire)
        net.Start("LPPolice.Affect")
            net.WriteUInt(action, 3)
            if ecrire then ecrire() end
        net.SendToServer()
    end
    affect(0)
    local sel   -- uid de l'agent sélectionné (officiers)
    p.Paint = function(self, w, h)
        self.PaintEntete(w)
        local d = T.donnees.affectations
        if not d then return chargement(w, h) end
        -- bandeau du mode
        local moi = d.moi or {}
        local txt, c
        if moi.affecter then txt, c = "Tu es officier : sélectionne un agent puis « Affecter ici ».", C.BleuC
        elseif moi.libre then txt, c = "Aucun officier en service : choisis toi-même ta patrouille.", C.Ambre
        else txt, c = "Un officier est en service : c'est lui qui affecte les agents.", C.Gris end
        H.Texte(txt, P.Gras, w - S(4), S(8), c, 255, 2)
    end

    local zone = U.Defilement(p)
    zone:SetPos(0, S(58))
    local cote = vgui.Create("EditablePanel", p)
    p.PerformLayout = function(self, w, h)
        local cw = S(300)
        zone:SetSize(w - cw - S(16), h - S(58))
        cote:SetPos(w - cw, S(58))
        cote:SetSize(cw, h - S(58))
        if self.largeurConstruite ~= w then
            self.largeurConstruite = w
            self:Construire()
        end
    end

    local function profil(f) return { corps = f.corps, spes = LPPolice.LireSpes(f.spes) } end
    local function trouver(uid)
        local d = T.donnees.affectations
        if not d then return nil end
        for _, f in ipairs(d.libres or {}) do if f.uid == uid then return f, nil end end
        for _, pt in ipairs(d.patrouilles or {}) do
            for _, f in ipairs(pt.membres) do if f.uid == uid then return f, pt end end
        end
    end

    function p:Construire()
        zone:Clear()
        cote:Clear()
        local d = T.donnees.affectations
        if not d then return end
        local moi = d.moi or {}
        if sel and not trouver(sel) then sel = nil end
        local largeur = zone:GetWide() - S(10)
        if largeur <= 0 then return end
        local colW = (largeur - S(12)) / 2

        -- cartes des patrouilles, en deux colonnes (la plus courte reçoit la suivante)
        local toile = vgui.Create("EditablePanel")
        local hCol = { 0, 0 }
        for i, pt in ipairs(d.patrouilles or {}) do
            local def = LPPolice.Patrouille(pt.id)
            if def then
                local col = hCol[1] <= hCol[2] and 1 or 2
                local nb = math.max(1, #pt.membres)
                local hc = S(58) + nb * S(32) + S(50)
                local carteP = vgui.Create("EditablePanel", toile)
                carteP:SetPos((col - 1) * (colW + S(12)), hCol[col])
                carteP:SetSize(colW, hc)
                hCol[col] = hCol[col] + hc + S(12)
                U.Echelonner(carteP, i)
                local membre = pt.id == moi.patrouille
                carteP.Paint = function(self, w, h)
                    local pr = U.Progression(self)
                    local a = 255 * pr
                    H.BoiteBord(0, 0, w, h, S(14), membre and H.Melange(C.Carte, C.Actif, 0.6) or C.Carte, membre and C.Bleu or C.Bord, a)
                    H.Boite(0, S(14), S(4), S(26), S(2), def.couleur, a)
                    H.Texte(def.nom, P.Moyen, S(16), S(14), C.Texte, a)
                    local tx = S(16) + H.Largeur(def.nom, P.Moyen) + S(10)
                    tx = tx + U.Pastille(def.type, tx, S(17), H.Melange(def.couleur, C.Voile, 0.7), def.couleur, a) + S(6)
                    local st, fond, coul
                    if pt.engagee then st, fond, coul = "Engagée · " .. pt.appel, C.AmbreF, C.Ambre
                    elseif pt.pause then st, fond, coul = "Pause", C.Champ, C.Gris
                    elseif #pt.membres > 0 then st, fond, coul = "Disponible", C.VertF, C.VertC
                    else st, fond, coul = "Vide", C.Champ, C.Doux end
                    U.Pastille(st, w - S(14) - H.Largeur(st, U.P.Label) - S(20), S(17), fond, coul, a)
                    H.Texte(#pt.membres .. " / " .. def.places, P.Petit, w - S(14), S(40), C.Doux, a, 2)
                    if #pt.membres == 0 then H.Texte("Personne", P.Petit, S(16), S(62), C.Doux, a) end
                end
                -- membres (clic = sélection pour un officier)
                for j, f in ipairs(pt.membres) do
                    local l = vgui.Create("DButton", carteP)
                    l:SetText("")
                    l:SetPos(S(10), S(54) + (j - 1) * S(32))
                    l:SetSize(colW - S(20), S(30))
                    l.v = 0
                    l.Paint = function(self, w, h)
                        self.v = U.Approche(self.v, sel == f.uid and 1 or (self:IsHovered() and moi.affecter and 0.4 or 0), 14)
                        if self.v > 0.01 then H.Boite(0, 0, w, h, S(8), H.Melange(C.Champ, C.Actif, self.v)) end
                        H.Texte(H.Couper(f.nom, P.Gras, w * 0.5), P.Gras, S(8), (h - LH.Gras) / 2, f.uid == moi.uid and C.BleuC or C.Texte)
                        local droite = w - S(8)
                        if f.chef then
                            local lw = U.Pastille("Chef de bord", droite - H.Largeur("Chef de bord", U.P.Label) - S(20), (h - S(20)) / 2, C.AmbreF, C.Ambre)
                            droite = droite - lw - S(8)
                        end
                        H.Texte(H.Couper(f.grade, P.Petit, w * 0.3), P.Petit, droite, (h - LH.Petit) / 2, f.corps == "raid" and C.Blanc or C.Gris, 255, 2)   -- 1.14.21 : RAID en blanc
                    end
                    l.DoClick = function()
                        if not moi.affecter then return end
                        sel = (sel == f.uid) and nil or f.uid
                        surface.PlaySound("ui/buttonclick.wav")
                        p:Construire()
                    end
                end
                -- boutons de la carte
                local bx = S(12)
                local by = hc - S(42)
                local function bouton(texte, style, fn, actif)
                    local b = U.Bouton(carteP, texte, style, fn)
                    local bw = H.Largeur(texte, U.P.Bouton) + S(30)
                    b:SetPos(bx, by)
                    b:SetSize(bw, S(32))
                    if actif == false then b:SetActif(false) end
                    bx = bx + bw + S(6)
                    return b
                end
                local plein = #pt.membres >= def.places
                if moi.affecter and sel then
                    local f, ptSel = trouver(sel)
                    local ok = f and LPPolice.PeutEntrer(def, profil(f))
                    if not (ptSel and ptSel.id == pt.id) then
                        bouton("Affecter ici", "primaire", function() affect(1, function() net.WriteUInt(sel, 16) net.WriteString(pt.id) end) end, ok and not plein)
                    end
                elseif not membre and (moi.libre or moi.affecter) then
                    bouton("Rejoindre", "neutre", function() affect(3, function() net.WriteString(pt.id) end) end, not plein)
                end
                if membre then bouton("Quitter", "fantome", function() affect(4) end) end
                if (membre or moi.affecter) and #pt.membres > 0 then
                    bouton(pt.pause and "Reprendre" or "Pause", "fantome", function()
                        affect(5, function() net.WriteString(pt.id) net.WriteBool(not pt.pause) end)
                    end)
                end
            end
        end
        toile:SetSize(largeur, math.max(hCol[1], hCol[2]))
        zone:AddItem(toile)

        -- colonne : agents disponibles + sélection
        local hSel = (moi.affecter and sel) and S(150) or 0
        local titre = vgui.Create("EditablePanel", cote)
        titre:SetPos(0, 0)
        titre:SetSize(cote:GetWide(), S(44))
        titre.Paint = function(_, w)
            H.Texte("Agents disponibles", P.Moyen, 0, 0, C.Texte)
            H.Texte("En service, sans patrouille · " .. #(d.libres or {}), P.Petit, 0, LH.Moyen + S(2), C.Gris)
        end
        local liste = U.Defilement(cote)
        liste:SetPos(0, S(52))
        liste:SetSize(cote:GetWide(), cote:GetTall() - S(52) - hSel)
        for i, f in ipairs(d.libres or {}) do
            local b = liste:Add("DButton")
            b:SetText("")
            b:Dock(TOP)
            b:SetTall(S(50))
            b:DockMargin(0, 0, S(6), S(6))
            b.v = 0
            U.Echelonner(b, i)
            b.Paint = function(self, w, h)
                local pr = U.Progression(self)
                local a = 255 * pr
                self.v = U.Approche(self.v, sel == f.uid and 1 or (self:IsHovered() and moi.affecter and 0.4 or 0), 14)
                H.Boite(0, 0, w, h, S(10), H.Melange(C.Carte, C.Actif, self.v), a)
                H.Rond(S(24), h / 2, S(15), C.Actif, a)
                H.Texte(initiales(f.nom), P.Gras, S(24), (h - LH.Gras) / 2, C.Gris, a, 1)
                H.Texte(H.Couper(f.nom, P.Gras, w - S(60)), P.Gras, S(48), S(8), f.uid == moi.uid and C.BleuC or C.Texte, a)
                local spes = {}
                for _, id in ipairs(spesListe(f.spes)) do spes[#spes + 1] = nomSpe(id) end
                H.Texte(H.Couper(f.grade .. (#spes > 0 and (" · " .. table.concat(spes, ", ")) or ""), P.Petit, w - S(60)), P.Petit, S(48), S(8) + LH.Gras + S(2), f.corps == "raid" and C.Blanc or C.Gris, a)
            end
            b.DoClick = function()
                if not moi.affecter then return end
                sel = (sel == f.uid) and nil or f.uid
                surface.PlaySound("ui/buttonclick.wav")
                p:Construire()
            end
        end
        if #(d.libres or {}) == 0 then
            local v = liste:Add("DPanel") v:Dock(TOP) v:SetTall(S(40))
            v.Paint = function() H.Texte("Tout le monde est affecté.", P.Texte, 0, S(10), C.Doux) end
        end
        -- panneau de la sélection (officier)
        if hSel > 0 then
            local f, ptSel = trouver(sel)
            local bloc = vgui.Create("EditablePanel", cote)
            bloc:SetPos(0, cote:GetTall() - hSel + S(10))
            bloc:SetSize(cote:GetWide(), hSel - S(10))
            bloc.Paint = function(_, w, h)
                H.BoiteBord(0, 0, w, h, S(14), C.Carte, C.Bleu)
                H.Texte("SÉLECTION", P.Label, S(14), S(12), C.Doux)
                H.Texte(H.Couper(f and f.nom or "", P.Moyen, w - S(28)), P.Moyen, S(14), S(12) + LH.Label + S(2), C.Texte)
                H.Texte(ptSel and ("Dans " .. (LPPolice.Patrouille(ptSel.id) or {}).nom) or "Sans patrouille", P.Petit, S(14), S(12) + LH.Label + LH.Moyen + S(4), C.Gris)
            end
            if ptSel then
                local r = U.Bouton(bloc, "Retirer", "danger", function() affect(2, function() net.WriteUInt(sel, 16) end) sel = nil end)
                r:SetPos(S(14), bloc:GetTall() - S(46))
                r:SetSize(S(110), S(34))
                if not f.chef then
                    local c = U.Bouton(bloc, "Chef de bord", "neutre", function() affect(6, function() net.WriteUInt(sel, 16) end) end)
                    c:SetPos(S(132), bloc:GetTall() - S(46))
                    c:SetSize(S(140), S(34))
                end
            end
        end
    end
    p.Maj = function(self, typ) if typ == "affectations" then self:Construire() end end
end

local CONSTRUCTEURS = { accueil = pageAccueil, siv = pageSIV, consultation = pageConsultation, bareme = pageBareme, effectifs = pageEffectifs, appels = pageAppels,
    affectations = pageAffectations }
-- partagés avec cl_fpr.lua et cl_situation.lua (pages ajoutées ensuite)
T.Constructeurs = CONSTRUCTEURS
T.Outils = { entete = entete, carte = carte, chargement = chargement, initiales = initiales }

---------------------------------------------------------------- tablette
function LPPolice.OuvrirTablette(page)
    if not LPPolice.EstAgent(LocalPlayer()) then return H.Notifier("La tablette est réservée aux agents en service.", 1) end
    if LPPolice.EstMenotte(LocalPlayer()) then return H.Notifier("Impossible : tu as les mains attachées.", 1) end
    if IsValid(T.voile) then
        if page then T.Aller(page) end
        return
    end
    T.page = page or T.page or "accueil"
    if T.page == "vigipirate" and not LPPolice.PeutVigipirate(LocalPlayer()) then T.page = "accueil" end
    if T.page == "enquetes" and not LPPolice.AccesEnquetes(LocalPlayer()) then T.page = "accueil" end
    if T.page == "heures" and not LPPolice.VoitHeures(LocalPlayer()) then T.page = "accueil" end
    local P, LH = U.P, U.LH
    local voile, f = U.Ouvrir(S(1320), S(840), {
        garder = function() return LPPolice.EstAgent(LocalPlayer()) and not LPPolice.EstMenotte(LocalPlayer()) end,
        fermer = function()
            T.voile = nil
            if LPPolice.SituationAbonner then LPPolice.SituationAbonner(false) end
        end,
    })
    T.voile = voile
    local cadre = S(16)     -- bord de la tablette
    local W, Ht = f:GetWide(), f:GetTall()
    f.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(40), { 5, 7, 11 })
        H.Boite(1, 1, w - 2, h - 2, S(39), { 11, 20, 40 })
        H.Boite(cadre, cadre, w - cadre * 2, h - cadre * 2, S(26), C.Fond)
        H.Rond(w / 2, cadre / 2, S(3), { 27, 41, 66 })      -- caméra
    end

    local ecran = vgui.Create("EditablePanel", f)
    ecran:SetPos(cadre, cadre)
    ecran:SetSize(W - cadre * 2, Ht - cadre * 2)

    -- navigation
    local navW = S(250)
    local nav = vgui.Create("EditablePanel", ecran)
    nav:SetPos(0, 0)
    nav:SetSize(navW, ecran:GetTall())
    nav.ySel = nil
    nav.Paint = function(self, w, h)
        H.Boite(0, 0, w, h, S(26), C.Nav)
        H.Rect(w - S(26), 0, S(26), h, C.Nav)
        H.Rect(w - 1, 0, 1, h, { 27, 41, 66 })
        U.Embleme(S(20), S(22), S(44))
        H.Texte("CAD Police", P.Moyen, S(74), S(26), C.Texte)
        H.Texte("Liberty Paris", P.Petit, S(74), S(26) + LH.Moyen + S(2), C.Doux)
        -- grade et progression de l'agent (bas)
        U.CarteGrade(S(12), h - S(112), w - S(24), LocalPlayer(), 255)
        local px = S(14)
        for _, id in ipairs(spesListe(LocalPlayer():GetNW2String("LPPol_Spes", ""))) do
            px = px + U.PastilleSpe(id, px, h - S(142), 255, LocalPlayer():GetNW2String("LPPol_Chef", "") == id) + S(4)
        end
    end

    local contenu = vgui.Create("EditablePanel", ecran)
    contenu:SetPos(navW + S(28), S(26))
    contenu:SetSize(ecran:GetWide() - navW - S(56), ecran:GetTall() - S(52))

    local boutons = {}
    local y = S(96)
    -- 1.18.0 : pas des boutons réduit quand les pages visibles ne tiennent pas au-dessus du bouton panique
    local nVis = 0
    for _, pg in ipairs(PAGES) do if not pg.visible or pg.visible(LocalPlayer()) then nVis = nVis + 1 end end
    local pas = math.min(S(46), math.floor((nav:GetTall() - S(206) - y) / math.max(1, nVis)))
    for _, pg in ipairs(PAGES) do
      if not pg.visible or pg.visible(LocalPlayer()) then         -- pages réservées (Vigipirate : commissaires / RAID)
        local b = vgui.Create("DButton", nav)
        b:SetText("")
        b:SetPos(S(14), y)
        b:SetSize(navW - S(28), pas - S(4))
        b.v = 0
        b.Paint = function(self, w, h)
            local actif = T.page == pg.id
            self.v = U.Approche(self.v, actif and 1 or (self:IsHovered() and not pg.bientot and 0.45 or 0), 14)
            if self.v > 0.01 then H.Boite(0, 0, w, h, S(10), H.Melange(C.Nav, C.Actif, self.v)) end
            if actif then H.Boite(0, S(11), S(3), h - S(22), S(2), C.Bleu) end
            local col = pg.bientot and C.Doux or H.Melange(C.Gris, C.Texte, self.v)
            H.Icone(pg.icone, S(26), h / 2, S(16), col)
            H.Texte(pg.nom, P.Gras, S(46), (h - LH.Gras) / 2, col)
            if pg.bientot then H.Texte("bientôt", P.Petit, w - S(12), (h - LH.Petit) / 2, C.Doux, 255, 2) end
            if pg.id == "appels" and LPTel and LPTel.BadgeUrgences then
                local n = LPTel.BadgeUrgences()
                if n > 0 then
                    local t = tostring(n)
                    local bw = math.max(S(22), H.Largeur(t, P.Petit) + S(12))
                    H.Boite(w - S(10) - bw, (h - S(22)) / 2, bw, S(22), S(11), C.Rouge)
                    H.Texte(t, P.Petit, w - S(10) - bw / 2, (h - LH.Petit) / 2, C.Blanc, 255, 1)
                end
            end
        end
        b.DoClick = function() if not pg.bientot then T.Aller(pg.id) surface.PlaySound("ui/buttonclick.wav") end end
        if pg.bientot then b:SetCursor("arrow") end
        boutons[pg.id] = b
        y = y + pas
      end
    end

    -- bouton panique (bas de la barre, au-dessus des spécialités)
    if LPPolice.DeclencherPanique then
        local pb = vgui.Create("DButton", nav)
        pb:SetText("")
        pb:SetPos(S(14), nav:GetTall() - S(200))
        pb:SetSize(navW - S(28), S(44))
        pb.v = 0
        pb.Paint = function(self, w, h)
            local actif = LPPolice.PaniqueActive and LPPolice.PaniqueActive()
            self.v = U.Approche(self.v, self:IsHovered() and 1 or 0, 14)
            local pulse = actif and (0.5 + 0.5 * math.sin(RealTime() * 7)) or 0
            H.Boite(0, 0, w, h, S(12), H.Melange(C.RougeF, C.Rouge, math.max(self.v * 0.5, pulse * 0.6)))
            H.Icone("siren", S(26), h / 2, S(16), C.Blanc)
            H.Texte(actif and "Annuler la panique" or "Bouton panique", P.Gras, S(46), (h - LH.Gras) / 2, C.Blanc)
            if not actif and LPPolice.NomTouchePanique then
                H.Texte(LPPolice.NomTouchePanique(), P.Label, w - S(12), (h - U.LH.Label) / 2, C.RougeC, 255, 2)
            end
        end
        pb.DoClick = function()
            if LPPolice.PaniqueActive() then LPPolice.AnnulerPanique() else LPPolice.DeclencherPanique() end
        end
    end

    function T.Aller(id)
        if not CONSTRUCTEURS[id] then return end
        if id == "enquetes" and not LPPolice.AccesEnquetes(LocalPlayer()) then return end
        T.page = id
        local ancien = T.panneau
        if IsValid(ancien) then
            ancien:SetMouseInputEnabled(false)
            ancien:AlphaTo(0, 0.1, 0, function() if IsValid(ancien) then ancien:Remove() end end)
        end
        local p = vgui.Create("EditablePanel", contenu)
        p:SetSize(contenu:GetWide(), contenu:GetTall())
        p:SetPos(0, S(10))
        p:SetAlpha(0)
        p:AlphaTo(255, 0.22, 0.06)
        p:MoveTo(0, 0, 0.3, 0.06, 0.3)
        T.panneau = p
        CONSTRUCTEURS[id](p)
    end
    T.Aller(T.page)
end

-- arrivée de données : la page ouverte se met à jour ; une fiche (contrôle G) ouvre la tablette
for _, typ in ipairs({ "accueil", "recherche", "fiche", "effectifs", "affectations", "fpr_liste", "fpr_fiche", "fpr_maj" }) do
    LPPolice.Recu[typ] = function(d)
        T.donnees[typ] = d
        if typ == "accueil" then T.accueilRecu = RealTime() end
        if typ == "fiche" and not IsValid(T.voile) then
            LPPolice.OuvrirTablette("consultation")
            return
        end
        if typ == "fiche" and T.page ~= "consultation" then T.Aller("consultation") return end
        if IsValid(T.panneau) and T.panneau.Maj then T.panneau:Maj(typ) end
    end
end

