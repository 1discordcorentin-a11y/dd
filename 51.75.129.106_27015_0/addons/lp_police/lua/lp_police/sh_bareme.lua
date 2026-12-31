-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_bareme.lua
--[[-------------------------------------------------------------------------
    lp_police : barème des infractions (partagé : le client affiche, le
    serveur recalcule TOUJOURS lui-même à partir des identifiants reçus).

    Ligne : { id, catégorie, nom, amende (€), cellule (min), points, saisie, groupe, classe }
      1.16.0 (08/12, validé par l'utilisateur) : classe = contravention | delit | crime
        contravention : amende seule, jamais de cellule, pas au casier judiciaire (PV de rue)
        delit         : amende + casier ; cellule courte (1 à 3 min) seulement pour les délits graves
        crime         : cellule longue (4 à 8 min), casier ; écrou seulement
      cellule = minutes réelles (plus de coefficient Config.Prison.CoefCellule depuis la 1.16.0).
      groupe : infractions qui ne se cumulent pas (ex. « Braquage » et
               « Braquage avec arme ») : seule la plus lourde est retenue.
    Référence : revenu actif ≈ 3 000 €/h. Config.Amendes.Coefficient
    recalcule tout si l'économie change.
---------------------------------------------------------------------------]]
local B = {}
LPPolice.Bareme = B

-- 1.16.0 : minutes de cellule écrites directement dans le barème (une contravention n'en a jamais)
local function minutesCellule(m, classe)
    m = math.floor(tonumber(m) or 0)
    if m <= 0 or classe == "contravention" then return 0 end
    return m
end

-- 1.16.0 : classes d'infraction (rang : la plus grave l'emporte pour classer un PV / écrou)
B.Classes = {
    contravention = { rang = 1, nom = "Contravention", court = "Contravention", fond = { 46, 52, 64 },  texte = { 170, 178, 192 } },
    delit         = { rang = 2, nom = "Délit",         court = "Délit",         fond = { 74, 58, 28 },  texte = { 227, 182, 92 } },
    crime         = { rang = 3, nom = "Crime",         court = "Crime",         fond = { 82, 34, 38 },  texte = { 240, 126, 130 } },
}

B.Categories = {
    { id = "route",  nom = "Route",          couleur = { 91, 141, 239 } },
    { id = "ordre",  nom = "Ordre public",   couleur = { 180, 140, 240 } },
    { id = "armes",  nom = "Armes",          couleur = { 229, 231, 235 } },
    { id = "stups",  nom = "Stupéfiants",    couleur = { 79, 196, 186 } },
    { id = "divers", nom = "Diverses",       couleur = { 227, 182, 92 } },
    { id = "crimes", nom = "Crimes graves",  couleur = { 240, 126, 130 } },
}

local L = {
    -- route
    -- vitesse (28/10) : par tranche, ne se cumulent pas (groupe « vitesse ») ; montants PROVISOIRES
    -- 1.14.23 (21/11) : points de permis allégés (environ moitié moins), demande « trop sévère »
    { "route_vitesse_20", "route", "Excès de vitesse de moins de 20 km/h", 140, 0, 1, false, "vitesse", "contravention" },
    { "route_vitesse", "route", "Excès de vitesse de 20 à 49 km/h", 300, 0, 2, false, "vitesse", "contravention" },
    { "route_vitesse_50", "route", "Grand excès de vitesse (50 km/h et plus)", 750, 0, 3, false, "vitesse", "contravention" },
    { "route_panneaux", "route", "Non-respect des panneaux de signalisation", 150, 0, 1, false, nil, "contravention" },
    { "route_feu", "route", "Non-respect d'un feu rouge", 250, 0, 2, false, nil, "contravention" },
    { "route_dangereuse", "route", "Conduite dangereuse", 600, 0, 2, false, nil, "contravention" },
    { "route_stationnement", "route", "Stationnement gênant", 150, 0, 0, false, nil, "contravention" },
    { "route_sanspermis", "route", "Conduite sans permis", 800, 0, 0, true, nil, "delit" },
    -- 1.20.1 (19/12) : alcool au volant en deux tranches (groupe « alcool » : ne se cumulent pas), d'après l'éthylotest (lp_bar) ;
    -- stupéfiants au volant séparés. L'identifiant route_alcool est gardé pour la tranche délit (anciens PV).
    { "route_alcool_05", "route", "Conduite avec un taux d'alcool de 0,5 à 0,8 g/L", 400, 0, 2, false, "alcool", "contravention" },
    { "route_alcool", "route", "Conduite en état d'ivresse (0,8 g/L et plus)", 1000, 0, 3, false, "alcool", "delit" },
    { "route_stups", "route", "Conduite après usage de stupéfiants", 1000, 0, 3, false, nil, "delit" },
    { "route_fuite", "route", "Délit de fuite après un accident", 1200, 2, 3, false, nil, "delit" },
    { "route_obtemperer", "route", "Refus d'obtempérer", 1500, 3, 4, false, nil, "delit" },
    { "route_course", "route", "Course automobile illégale", 1500, 2, 3, true, nil, "delit" },
    { "route_vole", "route", "Conduite d'un véhicule volé", 1500, 2, 0, false, nil, "delit" },
    { "route_immat", "route", "Défaut d'immatriculation", 300, 0, 0, false, nil, "contravention" },
    { "route_gyrophares", "route", "Utilisation abusive des gyrophares", 500, 0, 1, false, nil, "contravention" },
    { "route_priorite", "route", "Refus de priorité à un véhicule d'urgence", 400, 0, 2, false, nil, "contravention" },
    { "route_barrage", "route", "Non-respect d'un barrage de police", 1200, 2, 3, false, nil, "delit" },
    -- ordre public
    { "ordre_trouble", "ordre", "Trouble à l'ordre public", 300, 0, 0, false, nil, "contravention" },
    { "ordre_tapage", "ordre", "Tapage et nuisances sonores", 150, 0, 0, false, nil, "contravention" },
    { "ordre_insultes", "ordre", "Insultes envers un citoyen", 200, 0, 0, false, nil, "contravention" },
    { "ordre_outrage", "ordre", "Outrage à agent", 500, 0, 0, false, nil, "delit" },
    { "ordre_menaces", "ordre", "Menaces envers une personne", 600, 0, 0, false, "menace", "delit" },
    { "ordre_degradation", "ordre", "Dégradation de biens publics ou privés", 500, 0, 0, false, nil, "delit" },
    { "ordre_intrusion", "ordre", "Intrusion dans une propriété privée", 600, 0, 0, false, nil, "delit" },
    { "ordre_entrave", "ordre", "Entrave à une intervention policière", 800, 1, 0, false, nil, "delit" },
    { "ordre_papiers", "ordre", "Refus de présenter ses papiers", 300, 0, 0, false, nil, "contravention" },
    { "ordre_controle", "ordre", "Refus de se soumettre à un contrôle", 600, 0, 0, false, nil, "delit" },
    { "ordre_perimetre", "ordre", "Non-respect d'un périmètre de sécurité", 400, 0, 0, false, nil, "contravention" },
    { "ordre_appel", "ordre", "Appel abusif aux services d'urgence", 400, 0, 0, false, nil, "contravention" },
    { "ordre_danger", "ordre", "Mise en danger d'autrui", 1000, 2, 0, false, nil, "delit" },
    { "ordre_tenue", "ordre", "Port d'une tenue de policier", 1500, 2, 0, true, "usurpation", "delit" },
    -- armes
    { "armes_legere", "armes", "Possession d'une arme légère", 1500, 2, 0, true, nil, "delit" },
    { "armes_lourde", "armes", "Possession d'une arme lourde", 3500, 3, 0, true, nil, "delit" },
    { "armes_intimider", "armes", "Usage d'une arme pour intimider", 1200, 2, 0, false, "menace", "delit" },
    { "armes_menace", "armes", "Menace avec une arme", 1500, 3, 0, false, "menace", "delit" },
    { "armes_agression", "armes", "Agression avec arme", 2000, 5, 0, false, "agression", "crime" },
    { "armes_braquage", "armes", "Braquage avec arme", 3000, 6, 0, false, "braquage", "crime" },
    { "armes_otage", "armes", "Prise d'otage avec arme", 0, 8, 0, false, "otage", "crime" },
    { "armes_homicide", "armes", "Tentative d'homicide avec arme", 0, 7, 0, false, "homicide", "crime" },
    -- stupéfiants
    { "stups_possession", "stups", "Possession de stupéfiants", 500, 0, 0, true, "stups_detention", "delit" },
    { "stups_quantite", "stups", "Possession d'une quantité importante", 1500, 2, 0, true, "stups_detention", "delit" },
    { "stups_conso", "stups", "Consommation sur la voie publique", 250, 0, 0, false, nil, "contravention" },
    { "stups_vente", "stups", "Vente de stupéfiants", 2000, 3, 0, true, nil, "delit" },
    { "stups_trafic", "stups", "Trafic de stupéfiants", 3000, 5, 0, true, nil, "crime" },
    { "stups_fabrication", "stups", "Fabrication de substances illicites", 3000, 5, 0, true, nil, "crime" },
    { "stups_materiel", "stups", "Possession de matériel destiné au trafic", 1200, 1, 0, true, nil, "delit" },
    -- diverses
    { "divers_vol", "divers", "Vol simple", 600, 1, 0, false, "vol", "delit" },
    { "divers_tentative", "divers", "Tentative de vol", 400, 0, 0, false, "vol", "delit" },
    { "divers_cambriolage", "divers", "Cambriolage", 1500, 3, 0, false, nil, "delit" },
    { "divers_volvehicule", "divers", "Vol de véhicule", 1200, 2, 0, false, nil, "delit" },
    { "divers_escroquerie", "divers", "Escroquerie", 1200, 0, 0, false, nil, "delit" },
    { "divers_faux", "divers", "Falsification de documents", 1500, 2, 0, false, nil, "delit" },
    { "divers_usurpation", "divers", "Usurpation de fonction", 1500, 2, 0, false, "usurpation", "delit" },
    { "divers_fraude", "divers", "Fraude commerciale", 1000, 0, 0, false, nil, "delit" },
    { "divers_batiment", "divers", "Intrusion dans un bâtiment public", 800, 1, 0, false, nil, "delit" },
    { "divers_secours_mat", "divers", "Dégradation de matériel de secours", 800, 0, 0, false, nil, "delit" },
    { "divers_secours_ent", "divers", "Entrave à l'intervention des secours", 800, 1, 0, false, nil, "delit" },
    { "divers_fausse", "divers", "Fausse alerte aux secours", 500, 0, 0, false, nil, "contravention" },
    -- crimes graves
    { "crime_braquage", "crimes", "Braquage", 2500, 5, 0, false, "braquage", "crime" },
    { "crime_sequestration", "crimes", "Séquestration", 0, 5, 0, false, nil, "crime" },
    { "crime_enlevement", "crimes", "Enlèvement", 0, 6, 0, false, nil, "crime" },
    { "crime_otage", "crimes", "Prise d'otage", 0, 7, 0, false, "otage", "crime" },
    { "crime_agression", "crimes", "Agression grave", 1500, 4, 0, false, "agression", "crime" },
    { "crime_tentative", "crimes", "Tentative d'homicide", 0, 7, 0, false, "homicide", "crime" },
    { "crime_homicide", "crimes", "Homicide", 0, 8, 0, false, nil, "crime" },
    { "crime_incendie", "crimes", "Incendie volontaire", 2000, 5, 0, false, nil, "crime" },
    { "crime_association", "crimes", "Association de malfaiteurs", 0, 4, 0, false, nil, "crime" },
    { "crime_attaque", "crimes", "Attaque contre un bâtiment public", 0, 8, 0, false, nil, "crime" },
}

B.Liste, B.ParId = {}, {}
for i, l in ipairs(L) do
    local inf = {
        id = l[1], cat = l[2], nom = l[3], amende = l[4] or 0,
        points = l[6] or 0, saisie = l[7] == true, groupe = l[8], ordre = i,
        classe = B.Classes[l[9]] and l[9] or "delit",
    }
    inf.cellule = minutesCellule(l[5], inf.classe)
    B.Liste[i] = inf
    B.ParId[inf.id] = inf
end

-- montant après coefficient et arrondi
function B.Montant(inf)
    local c = LPPolice.Config.Amendes
    local m = (inf.amende or 0) * (c.Coefficient or 1)
    local a = c.Arrondi or 10
    return math.floor(m / a + 0.5) * a
end

local function lourdeur(inf) return inf.cellule * 100000 + B.Montant(inf) end

--[[ Calcul d'un PV ou d'un écrou.
     ids : liste d'identifiants (doublons et inconnus ignorés)
     Renvoie { retenues = { inf… }, amende, cellule (min, plafonnée), cellulePleine (sans plafond),
               points, saisie, route (bool) } ]]
function B.Calculer(ids)
    local vus, parGroupe, retenues = {}, {}, {}
    for _, id in ipairs(ids or {}) do
        local inf = B.ParId[id]
        if inf and not vus[id] then
            vus[id] = true
            if inf.groupe then
                local actuel = parGroupe[inf.groupe]
                if not actuel or lourdeur(inf) > lourdeur(actuel) then parGroupe[inf.groupe] = inf end
            else
                retenues[#retenues + 1] = inf
            end
        end
    end
    for _, inf in pairs(parGroupe) do retenues[#retenues + 1] = inf end
    table.sort(retenues, function(a, b) return a.ordre < b.ordre end)

    local r = { retenues = retenues, amende = 0, cellulePleine = 0, points = 0, saisie = false, route = false, classe = nil }
    local cellules, points = {}, {}
    for _, inf in ipairs(retenues) do
        r.amende = r.amende + B.Montant(inf)
        if inf.cellule > 0 then cellules[#cellules + 1] = inf.cellule end
        if inf.points > 0 then points[#points + 1] = inf.points end
        if inf.saisie then r.saisie = true end
        if inf.cat == "route" then r.route = true end
        if not r.classe or B.Classes[inf.classe].rang > B.Classes[r.classe].rang then r.classe = inf.classe end
    end
    r.casier = r.classe == "delit" or r.classe == "crime"   -- 1.16.0 : inscrit au casier judiciaire
    -- 1.14.23 : cumul dégressif — l'infraction la plus lourde compte entière, chacune des autres seulement pour
    -- Config.Cumul.Autres (½ par défaut) ; puis plafonds (cellule : Prison.PlafondMin ; points : Permis.MaxParControle)
    local cu = LPPolice.Config.Cumul or {}
    local part = cu.Autres or 0.5
    local function cumul(l)
        table.sort(l, function(a, b) return a > b end)
        local t = 0
        for i, v in ipairs(l) do t = t + (i == 1 and v or v * part) end
        return math.floor(t + 0.5)
    end
    r.cellulePleine = cumul(cellules)
    r.points = math.min(cumul(points), LPPolice.Config.Permis.MaxParControle or 99)
    r.cellule = math.min(r.cellulePleine, LPPolice.Config.Prison.PlafondMin)
    return r
end

-- 1.16.0 : classe la plus grave d'une liste d'identifiants « a,b,c » (colonne infractions d'un PV / écrou) ;
-- nil si aucune infraction connue (anciennes lignes, retraits de points)
function B.ClasseDe(liste)
    local meilleure
    for id in string.gmatch(liste or "", "[^,]+") do
        local inf = B.ParId[id]
        if inf and (not meilleure or B.Classes[inf.classe].rang > B.Classes[meilleure].rang) then meilleure = inf.classe end
    end
    return meilleure
end

-- minutes de cellule pour une amende impayée
function B.Conversion(montant)
    local c = LPPolice.Config.Prison
    return math.ceil((tonumber(montant) or 0) / (c.TrancheImpaye or 100)) * (c.MinutesPar100 or 1)
end

-- texte court d'un motif (« Vol simple, Refus d'obtempérer »)
function B.Motif(retenues, max)
    local t = {}
    for i, inf in ipairs(retenues) do t[i] = inf.nom end
    local s = table.concat(t, ", ")
    if max and #s > max then s = LPCore.Couper(s, max - 3) .. "..." end
    return s
end

