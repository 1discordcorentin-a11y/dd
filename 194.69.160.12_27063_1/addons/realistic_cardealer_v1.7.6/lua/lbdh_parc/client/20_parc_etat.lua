-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/client/20_parc_etat.lua
--[[----------------------------------------------------------------------------
    LBDH : le parc automobile (28/10) — menu du concessionnaire refait dans la DA
    de l'armoire, d'après l'ébauche v2 validée (Desktop\Claude code\CONCESSIONNAIRE-
    EBAUCHES-V2.html).

    - Plus d'achat, de vente ni d'essai : le poste suffit (RCD.PosteSuffit,
      sv_dealer.lua). Un seul bouton : Sortir / Rentrer le véhicule.
    - À gauche, les véhicules par groupe du catalogue ; ceux d'un autre poste en gris,
      sous « Autres postes », avec le poste qu'il faut.
    - Au centre, le véhicule en 3D (glisser = tourner, molette = zoom) ; « Fiche
      technique » écrit canon, blindage, moteur, équipage, vitesse sur le véhicule.
    - « Peinture » (chars du !camo) : quatre points sur le char, peinture, habillage,
      nom peint, logo ; mêmes choix que !camo (lbdh_blindes, mode garage), posés à la
      sortie. Le logo se pose dans l'atelier !camo, ouvert sur son onglet.
      Avions (24/12) : leurs peintures (RCD.PeintureDe), sans point ; plus rien dans Équipement.
    - Plafond affiché (« En jeu 1 / 1 », sv_parc.lua), sortie animée, son du moteur.
    - Décor (29/10) : un des quatre ateliers (halle, grange, usine bombardée, quai de gare), tiré au hasard à
      l'ouverture, version US ou ALL ; le véhicule tourne dessus, entre par le fond, repart en fumant.

    Réseau (11/11) : messages de la lib (shared/20_reseau.lua) : sortir, rentrer, rentrer_autour, etat_demander /
    etat, prevenir / place_libre, pieces_demander / pieces_choisir / pieces_etat.
    Interface refaite le 11/11 avec les composants de LimuleLib v3.
    Découpé le 11/11 (fichiers de moins de 48 Ko, addon lbdh_parc de la lib) : ici l'état, le catalogue, les
    modèles, roues, chenilles et pièces ; 24_parc_rendu (décor, logo, rendu, envois, sortie), 30_parc_ecran
    (liste, actions, pilules, boîte de droite), 34_parc_scene (scène, « Dehors », RCD.ParcMenu), 90_outils_staff.
    Ce que les fichiers se partagent passe par P.I (P.Partage, 10_style.lua).
------------------------------------------------------------------------------]]

local P = RCD.Parc
local S = P.S
P.I = P.Partage() -- partage entre les fichiers du parc (20_ à 34_, 90_) : voir P.Partage (10_style.lua)
local I = P.I
local A = Limule.GetAddon("lbdh_parc") -- messages réseau de la lib (shared/20_reseau.lua)

local E -- état du menu ouvert
I.Lier("E", function(v) E = v end)

local POINTS = {
    { nom = "Peinture", ico = "pinceau", ou = "flanc" },
    { nom = "Habillage", ico = "drapeau", ou = "arr_dessus" },
    { nom = "Nom peint", ico = "lettre", ou = "flanc_arr", plaque = true },
    { nom = "Logo", ico = "etoile", ou = "avant" },
}
local CAMP = { us = "US", ger = "ALL" }
local FOV = 40

--------------------------------------------------------------------------------
-- Catalogue : véhicules du PNJ ouvert (RCD.ClientTable.vehiclesTable)
--------------------------------------------------------------------------------
local function Raison(groupe, v)
    local ja = istable(groupe) and groupe.jobAccess or {}
    local ra = istable(groupe) and groupe.rankAccess or {}
    local lp = LocalPlayer()
    if not ra["*"] and not ra[lp:GetUserGroup()] then return "Réservé à certains grades" end
    -- véhicule d'escouade (shared/40_escouades.lua) : l'escouade remplace le poste
    if RCD.LBDH_EscouadesDe(v) then
        local _, raison = RCD.LBDH_AccesEscouade(lp, v)
        return raison or "Réservé à certaines escouades"
    end
    if not ja["*"] then
        local postes = {}
        for k, v in pairs(ja) do if v then postes[#postes + 1] = tostring(k) end end
        table.sort(postes)
        if #postes > 0 then return P.RaisonPostes(postes) end
    end
    return "Indisponible pour ton poste"
end

-- trouvée une fois par véhicule (l'outil du staff reconstruit ses listes à chaque réponse : file.Exists en série figeait le client)
local icones = {}
local function ChercherIcone(classe, modele, infos)
    local propre = istable(infos) and isstring(infos.Icon) and string.gsub(string.gsub(infos.Icon, "^materials/", ""), "%.png$", "") .. ".png" or nil
    -- d'abord les icônes du parc, toutes dans le même style (détouré, 3/4 avant : MS1 lbdh/parc/vehicules, 29/10),
    -- puis celles des addons (photos, icônes de spawn sombres : styles mélangés)
    for _, chemin in ipairs({ "lbdh/parc/vehicules/" .. classe .. ".png", propre or "", "entities/" .. classe .. ".png", "vgui/entities/" .. classe .. ".png",
        "spawnicons/" .. string.gsub(modele or "", "%.mdl$", "") .. ".png" }) do
        -- chemin vide (fiche sans Icon) : file.Exists trouve le DOSSIER materials/ et Material("") rend nil
        -- (erreur à chaque clic dans l'outil du staff, vue sur le serveur de test le 29/10)
        if chemin ~= "" and file.Exists("materials/" .. chemin, "GAME") then
            local m = Material(chemin, "smooth mips")
            if m and not m:IsError() then return m end
        end
    end
    return nil
end

local function IconeVehicule(classe, modele, infos)
    local cle = tostring(classe) .. "|" .. tostring(modele)
    local m = icones[cle]
    if m == nil then m = ChercherIcone(classe, modele, infos) or false icones[cle] = m end
    return m or nil
end

P.IconeVehicule = IconeVehicule

local function Catalogue()
    local lp = LocalPlayer()
    local groupes = RCD.AdvancedConfiguration and RCD.AdvancedConfiguration["groupsList"] or {}
    local liste = {}
    for id, v in pairs(RCD.ClientTable["vehiclesTable"] or {}) do
        local infos = istable(RCD.VehiclesList) and RCD.VehiclesList[v.class] or {}
        local modele = isstring(infos.Model) and infos.Model or ""
        if modele == "" then continue end
        local ok = lp:RCDCanAccessVehicle(id)
        local g = groupes[v.groupId] or {}
        local fiche, ecrite = P.FicheDe(v.class, modele, infos)
        local vid = P.VidDe(modele)
        liste[#liste + 1] = {
            id = id, v = v, nom = v.name or v.class, classe = v.class, modele = modele, infos = infos,
            groupe = isstring(g.name) and g.name or "Véhicules", gid = tonumber(v.groupId) or 0,
            acces = ok == true, raison = ok ~= true and Raison(g, v) or nil, vid = vid,
            camp = vid and LBDH_Blindes.Vehicules[vid] and CAMP[LBDH_Blindes.Vehicules[vid].camp] or nil,
            fiche = fiche, ecrite = ecrite, etiquettes = ecrite and P.Etiquettes(fiche) or {},
            icone = IconeVehicule(v.class, modele, infos),
        }
    end
    table.sort(liste, function(a, b)
        if a.acces ~= b.acces then return a.acces end
        if a.gid ~= b.gid then return a.gid < b.gid end
        return a.nom < b.nom
    end)
    return liste
end

local function Courant()
    for _, e in ipairs(E.liste) do if e.id == E.sel then return e end end
    return E.liste[1]
end
local function Sorti(e) return RCD.LocalPlayer and RCD.LocalPlayer:RCDIsVehicleSpawned(e.id) end
local function Peignable(e) return e.vid ~= nil and LBDH_Blindes ~= nil and LBDH_Blindes.DessinerApercu ~= nil end
local function Garage(e) return e.vid and LBDH_Blindes and LBDH_Blindes.Garage and LBDH_Blindes.Garage[e.vid] or nil end

--------------------------------------------------------------------------------
-- Son du moteur au ralenti (fiche simfphys), bas
--------------------------------------------------------------------------------
local function CouperMoteur(fondu)
    if E and E.son then
        E.son:FadeOut(fondu or 0.3)
        local s = E.son
        timer.Simple((fondu or 0.3) + 0.05, function() if s then s:Stop() end end)
        E.son = nil
    end
end
local function LancerMoteur(e)
    CouperMoteur(0.25)
    if not e.acces then return end
    local m = istable(e.infos.Members) and e.infos.Members or {}
    local chemin = m.snd_idle or m.Sound_Idle or m.snd_low
    if not isstring(chemin) or chemin == "" then return end
    local s = CreateSound(LocalPlayer(), chemin)
    if not s then return end
    s:PlayEx(0, 100)
    s:ChangeVolume(0.2, 0.6)
    E.son = s
end

--------------------------------------------------------------------------------
-- Bas VISIBLE d'un modèle : la boîte de rendu de certains modèles (chars Gredwitch) descend bien sous les
-- chenilles, et le véhicule flottait au-dessus du sol du décor (vu en jeu le 29/10, M10 sur le quai de gare).
-- Sommet le plus bas du maillage (LOD 0, bodygroups de base), gardé par modèle.
--------------------------------------------------------------------------------
local basVisibles = {}
local function BasVisible(modele)
    local b = basVisibles[modele]
    if b ~= nil then return b or nil end
    b = false
    local ok, maillages = pcall(util.GetModelMeshes, modele, 0, 0)
    if ok and istable(maillages) then
        -- comme BasRendu : sur les chenilles s'il y en a
        local chenilles = false
        for _, m in ipairs(maillages) do
            local n = string.lower(tostring(m.material or ""))
            if string.find(n, "track", 1, true) or string.find(n, "chenille", 1, true) then chenilles = true break end
        end
        local z
        for _, m in ipairs(maillages) do
            local n = string.lower(tostring(m.material or ""))
            if not chenilles or string.find(n, "track", 1, true) or string.find(n, "chenille", 1, true) then
                for _, v in ipairs(m.verticies or m.triangles or {}) do
                    if v.pos and (not z or v.pos.z < z) then z = v.pos.z end
                end
            end
        end
        b = z or false
    end
    basVisibles[modele] = b
    return b or nil
end
P.BasVisible = BasVisible

-- Même chose, sommets posés par les os du rendu (matrices relevées pendant un rendu, modèle posé à l'origine) :
-- le M10 a des sommets 57 u sous ce qu'on voit, que ses os remontent (diagnostic du 29/10). Gardé par modèle.
local basRendus = {}
local function BasRendu(modele, mats)
    local b = basRendus[modele]
    if b ~= nil then return b or nil end
    if not istable(mats) or not next(mats) then return nil end
    b = false
    local ok, maillages, liaison = pcall(util.GetModelMeshes, modele, 0, 0)
    if ok and istable(maillages) then
        local poses = {}
        local function Pose(os)
            local M = poses[os]
            if M == nil then
                M = (mats[os] and istable(liaison) and liaison[os] and liaison[os].matrix) and (mats[os] * liaison[os].matrix) or false
                poses[os] = M
            end
            return M
        end
        -- un véhicule à chenilles repose sur ses chenilles : un morceau de caisse du M10 descend à -57 sans se voir
        local chenilles = false
        for _, m in ipairs(maillages) do
            local n = string.lower(tostring(m.material or ""))
            if string.find(n, "track", 1, true) or string.find(n, "chenille", 1, true) then chenilles = true break end
        end
        local z
        for _, m in ipairs(maillages) do
            local n = string.lower(tostring(m.material or ""))
            if not chenilles or string.find(n, "track", 1, true) or string.find(n, "chenille", 1, true) then
                for _, v in ipairs(m.verticies or m.triangles or {}) do
                    if v.pos then
                        -- pondération de tous les os du sommet (pas seulement le premier)
                        local pz, total = 0, 0
                        for _, w in ipairs(v.weights or {}) do
                            local M = Pose(w.bone or 0)
                            pz = pz + (M and (M * v.pos).z or v.pos.z) * (w.weight or 0)
                            total = total + (w.weight or 0)
                        end
                        pz = total > 0 and pz / total or v.pos.z
                        if not z or pz < z then z = pz end
                    end
                end
            end
        end
        b = z or false
    end
    basRendus[modele] = b
    return b or nil
end

-- Roues de l'aperçu : les chars Gredwitch roulent sur des roues fantômes invisibles (cubes, barils) : on ne les
-- dessine jamais (leurs galets sont dans la caisse) ; les Panpito gardent leurs vraies roues.
local function RouesFantomes(e)
    local g = gred and istable(gred.simfphys) and gred.simfphys[e.classe]
    return istable(g) and not string.find(string.lower(e.modele), "models/panpito/", 1, true)
end

-- Chenilles séparées des chars Gredwitch (gred.TankInitTracks : deux modèles posés à l'origine du char)
local function PistesSeparees(classe)
    local g = gred and istable(gred.simfphys) and gred.simfphys[classe]
    local t = istable(g) and g.Tracks
    if istable(t) and t.SeparateTracks and isstring(t.LeftTrackModel) and isstring(t.RightTrackModel) then
        return { t.LeftTrackModel, t.RightTrackModel }
    end
    return nil
end

--------------------------------------------------------------------------------
-- Modèles d'aperçu (véhicules hors !camo) : un modèle client par véhicule, roues simfphys
--------------------------------------------------------------------------------
local modeles = {}
local function ViderModeles()
    for _, m in pairs(modeles) do
        if IsValid(m.ent) then
            for _, r in pairs(m.ent.wheels or {}) do if IsValid(r) then r:Remove() end end
            for _, p in ipairs(m.ent.pistes or {}) do if IsValid(p) then p:Remove() end end
            m.ent:Remove()
        end
    end
    modeles = {}
end
local function ModeleDe(e)
    local m = modeles[e.id]
    if m and IsValid(m.ent) then return m end
    local ent = ClientsideModel(e.modele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return nil end
    ent:SetNoDraw(true)
    ent:SetPos(Vector(0, 0, 0))
    ent:SetAngles(Angle(0, 0, 0))
    local opt = istable(e.v.options) and e.v.options or {}
    if isnumber(opt.skin) then ent:SetSkin(opt.skin) end
    if istable(opt.defaultBodygroups) then
        for k, v in pairs(opt.defaultBodygroups) do if isnumber(k) and isnumber(v) then ent:SetBodygroup(k, v) end end
    end
    ent:SetupBones()
    local mb = istable(e.infos.Members) and e.infos.Members or nil
    if mb and RCD.GenerateWheels and not RouesFantomes(e) then
        ent.wheels = {}
        pcall(RCD.GenerateWheels, ent, e.classe)
        -- RCD ne pose que 4 roues : l'essieu du milieu (camions 6 x 6) manquait
        if mb.CustomWheels and ent.wheels[1] and IsValid(ent.wheels[1]) then
            for i, pos in pairs({ [5] = mb.CustomWheelPosML, [6] = mb.CustomWheelPosMR }) do
                if isvector(pos) then
                    local r = ClientsideModel(ent.wheels[1]:GetModel(), RENDERGROUP_OPAQUE)
                    if IsValid(r) then
                        local ref = ent.wheels[i == 5 and 3 or 4] or ent.wheels[1]
                        r:SetPos(ent:LocalToWorld(pos * ent:GetModelScale()) + (mb.CustomMassCenter or Vector(0, 0, 0)))
                        r:SetAngles(IsValid(ref) and ref:GetAngles() or ent.wheels[1]:GetAngles())
                        r:SetModelScale(ent:GetModelScale())
                        r:SetParent(ent)
                        ent.wheels[i] = r
                    end
                end
            end
        end
        -- semi-chenillés Panpito : roues arrière fantômes (cachées en jeu, la chenille est dans la caisse)
        local g = gred and istable(gred.simfphys) and gred.simfphys[e.classe]
        if istable(g) and g.Tracks and string.find(string.lower(e.modele), "models/panpito/", 1, true) then
            for _, i in ipairs({ 3, 4 }) do
                if IsValid(ent.wheels[i]) then ent.wheels[i]:Remove() end
                ent.wheels[i] = nil
            end
        end
        for _, r in pairs(ent.wheels or {}) do if IsValid(r) then r:SetNoDraw(true) end end
    end
    -- chenilles séparées des chars Gredwitch
    for _, mdl in ipairs(PistesSeparees(e.classe) or {}) do
        local p = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
        if IsValid(p) then
            p:SetNoDraw(true)
            p:SetPos(ent:GetPos())
            p:SetAngles(ent:GetAngles())
            p:SetParent(ent)
            ent.pistes = ent.pistes or {}
            ent.pistes[#ent.pistes + 1] = p
        end
    end
    -- point le plus bas VISIBLE (maillage du châssis, roues, chenilles) : le véhicule se pose là sur le sol du décor
    local mn = ent:GetRenderBounds()
    local sol = BasVisible(e.modele) or mn.z
    for _, r in pairs(ent.wheels or {}) do
        if IsValid(r) then
            local a, b = r:GetRenderBounds()
            for _, x in ipairs({ a.x, b.x }) do for _, y in ipairs({ a.y, b.y }) do for _, z in ipairs({ a.z, b.z }) do
                sol = math.min(sol, r:LocalToWorld(Vector(x, y, z)).z)
            end end end
        end
    end
    for _, p in ipairs(ent.pistes or {}) do
        local b = BasVisible(p:GetModel())
        if b then sol = math.min(sol, b) end
    end
    m = { ent = ent, couleur = istable(opt.defaultColor) and opt.defaultColor or nil, sol = sol }
    modeles[e.id] = m
    return m
end

--------------------------------------------------------------------------------
-- Équipement : pièces au choix (sh_parc_pieces.lua). Choix renvoyés par le serveur (net RCD:LBDH:Pieces),
-- posés sur l'aperçu à chaque image ; points accrochés au centre de chaque pièce.
--------------------------------------------------------------------------------
P.PiecesChoix = P.PiecesChoix or {} -- [id du véhicule] = { [clé] = valeur }

-- modèle d'aperçu du véhicule (modèle client, ou celui du !camo)
local function ApercuDe(e)
    if Peignable(e) then
        local a = LBDH_Blindes.Apercus and LBDH_Blindes.Apercus[e.vid]
        if a and IsValid(a.char) then return a.char end
        -- avant le premier rendu du !camo : un modèle client du même modèle (mêmes index de pièces)
    end
    local m = ModeleDe(e)
    return m and m.ent or nil
end

-- peintures d'un véhicule hors !camo (les avions), pour l'onglet Peinture ; nil s'il n'y en a pas
local function PeintureSimple(e)
    if e.peinture == nil then e.peinture = RCD.PeintureDe and RCD.PeintureDe(e.modele, e.classe) or false end
    return e.peinture or nil
end

-- l'onglet Peinture a quelque chose à montrer
local function APeindre(e) return Peignable(e) or PeintureSimple(e) ~= nil end

-- pièces présentes sur ce modèle (nil s'il n'y en a pas) ; les peintures n'en sont pas (onglet Peinture, 24/12)
local function PiecesDe(e)
    if e.pieces ~= nil then return e.pieces or nil end
    -- avions : le chargement (mode Armement), propre à la classe, sans bodygroup
    local arme = RCD.ArmementDe and RCD.ArmementDe(e.classe)
    local ent = ApercuDe(e)
    local liste = RCD.PiecesDe and RCD.PiecesDe(e.modele, ent) or nil
    if not liste then
        if arme then e.pieces = { arme } return e.pieces end
        if not string.find(string.lower(e.modele), "models/panpito/", 1, true) or ent then e.pieces = false end
        return nil
    end
    if not ent then return nil end
    local ok = {}
    if arme then ok[1] = arme end
    for _, pc in ipairs(liste) do
        local i = RCD.IndexPiece(ent, pc)
        if i then ok[#ok + 1] = { bg = pc.bg, idx = pc.idx, nom = pc.nom, ico = pc.ico, choix = pc.choix, i = i, cle = RCD.ClePiece(pc) } end
    end
    e.pieces = #ok > 0 and ok or false
    return e.pieces or nil
end

-- le véhicule n'a que son armement : la pilule et la boîte s'appellent « Armement »
local function SeulementArme(e)
    local l = PiecesDe(e)
    return l ~= nil and #l == 1 and l[1].arme ~= nil
end

local function ValeurPiece(e, pc)
    local t = P.PiecesChoix[e.id]
    if pc.arme then
        -- un chargement retiré depuis (HVAR, 23/12) ne compte plus : même repli que le serveur
        for _, c in ipairs(pc.choix) do if t and t[pc.cle] == c.v then return c.v end end
        return RCD.ArmementDefaut(e.classe)
    end
    if t and t[pc.cle] then return t[pc.cle] end
    local ent = ApercuDe(e)
    if pc.peinture then return pc.defaut or (ent and ent:GetSkin() or 0) end
    return ent and ent:GetBodygroup(pc.i) or pc.choix[1].v
end

local function PoserPieces(e, ent)
    local t = P.PiecesChoix[e.id]
    if not t or not IsValid(ent) then return end
    local pt = PeintureSimple(e)
    if pt then
        local v = t[pt.cle] or pt.defaut   -- avion sans choix : sa peinture de sortie (R-2 tropical, C-47 J8)
        if v and ent:GetSkin() ~= v then ent:SetSkin(v) end
    end
    for _, pc in ipairs(PiecesDe(e) or {}) do
        if not pc.arme and t[pc.cle] and ent:GetBodygroup(pc.i) ~= t[pc.cle] then ent:SetBodygroup(pc.i, t[pc.cle]) end
    end
end

local function ChoisirPiece(e, pc, v)
    P.PiecesChoix[e.id] = P.PiecesChoix[e.id] or {}
    if P.PiecesChoix[e.id][pc.cle] == v then return end
    P.PiecesChoix[e.id][pc.cle] = v
    P.Son("piece")
    A.Net.SendToServer("pieces_choisir", { id = e.id, cle = pc.cle, valeur = v })
end

-- clic sur un point : choix suivant
local function PieceSuivante(e, pc)
    local v = ValeurPiece(e, pc)
    for k, c in ipairs(pc.choix) do
        if c.v == v then ChoisirPiece(e, pc, pc.choix[k % #pc.choix + 1].v) return end
    end
    ChoisirPiece(e, pc, pc.choix[1].v)
end

A.Net.Receive("pieces_etat", function(d)
    local t = {}
    for _, c in ipairs(d.choix) do t[c.cle] = c.valeur end
    P.PiecesChoix[d.id] = t
end)

-- Point d'accroche d'une pièce : centre des sommets qui n'existent qu'avec elle (util.GetModelMeshes par jeu de
-- bodygroups). Les sommets peuvent être tournés de 90° par rapport au modèle : le repère est recalé sur les
-- bornes de rendu. Calculé une pièce par image, gardé par modèle.
local ancres, ancresFile = {}, {}
local function Masque(bgs, valeurs)
    local m, mult = 0, 1
    for _, b in ipairs(bgs) do
        m = m + (valeurs[b.id] or 0) * mult
        mult = mult * math.max(1, b.num)
    end
    return m
end
local function Sommets(modele, masque)
    local set, liste = {}, {}
    for _, ms in ipairs(util.GetModelMeshes(modele, 0, masque) or {}) do
        for _, t in ipairs(ms.triangles or {}) do
            local p = t.pos
            local k = (math.Round(p.x * 4) * 65536 + math.Round(p.y * 4)) * 65536 + math.Round(p.z * 4)
            if not set[k] then set[k] = true liste[#liste + 1] = p end
        end
    end
    return set, liste
end
local REPERES = { function(p) return p end, function(p) return Vector(-p.y, p.x, p.z) end,
    function(p) return Vector(p.y, -p.x, p.z) end, function(p) return Vector(-p.x, -p.y, p.z) end }
local function AncrePiece(e, pc)
    if pc.arme then return nil end -- pas de point : chargement d'un avion
    local a = ancres[e.modele]
    if a and a[pc.cle] ~= nil then return a[pc.cle] or nil end
    local cle = e.modele .. "|" .. pc.cle
    if not ancresFile[cle] then ancresFile[cle] = true ancresFile[#ancresFile + 1] = { e = e, pc = pc } end
    return nil
end
local bases = {} -- [modèle] = { set, bgs, base, R } : sommets sans les pièces, calculés une fois
local function CalculerUneAncre()
    local job = ancresFile[1]
    if not job then return end
    local e, pc = job.e, job.pc
    local ent = ApercuDe(e)
    ancres[e.modele] = ancres[e.modele] or {}
    if not IsValid(ent) then table.remove(ancresFile, 1) ancres[e.modele][pc.cle] = false return end
    local B = bases[e.modele]
    if not B then
        -- base : chaque pièce sur « Sans » (sinon son premier choix) ; une image pour elle seule
        local bgs = ent:GetBodyGroups() or {}
        table.sort(bgs, function(x, y) return x.id < y.id end)
        local base = {}
        for _, b in ipairs(bgs) do base[b.id] = ent:GetBodygroup(b.id) end
        for _, q in ipairs(PiecesDe(e) or {}) do
            if q.i then
                local v = q.choix[1].v
                for _, c in ipairs(q.choix) do if c.nom == "Sans" then v = c.v end end
                base[q.i] = v
            end
        end
        local set, liste = Sommets(e.modele, Masque(bgs, base))
        -- repère : celui qui fait coller les bornes des sommets aux bornes de rendu
        local mn, mx = ent:GetRenderBounds()
        local meilleur, ecart = REPERES[1], math.huge
        for _, R in ipairs(REPERES) do
            local lo, hi = Vector(math.huge, math.huge, 0), Vector(-math.huge, -math.huge, 0)
            for k = 1, #liste, math.max(1, math.floor(#liste / 4000)) do
                local q = R(liste[k])
                lo.x, lo.y, hi.x, hi.y = math.min(lo.x, q.x), math.min(lo.y, q.y), math.max(hi.x, q.x), math.max(hi.y, q.y)
            end
            local d = math.abs(lo.x - mn.x) + math.abs(lo.y - mn.y) + math.abs(hi.x - mx.x) + math.abs(hi.y - mx.y)
            if d < ecart then meilleur, ecart = R, d end
        end
        bases[e.modele] = { set = set, bgs = bgs, base = base, R = meilleur, vide = #liste == 0 }
        return
    end
    table.remove(ancresFile, 1)
    local avec = table.Copy(B.base)
    for _, c in ipairs(pc.choix) do
        if c.v ~= B.base[pc.i] and c.nom ~= "Sans" then avec[pc.i] = c.v break end
    end
    if B.vide or avec[pc.i] == B.base[pc.i] then ancres[e.modele][pc.cle] = false return end
    local _, listeA = Sommets(e.modele, Masque(B.bgs, avec))
    local somme, n = Vector(0, 0, 0), 0
    for _, p in ipairs(listeA) do
        local k = (math.Round(p.x * 4) * 65536 + math.Round(p.y * 4)) * 65536 + math.Round(p.z * 4)
        if not B.set[k] then somme = somme + p n = n + 1 end
    end
    ancres[e.modele][pc.cle] = n > 0 and B.R(somme / n) or false
end

-- Partagé avec les fichiers suivants du parc
I.POINTS, I.FOV, I.Catalogue, I.Courant, I.Sorti, I.Peignable = POINTS, FOV, Catalogue, Courant, Sorti, Peignable
I.Garage, I.CouperMoteur, I.LancerMoteur, I.BasVisible, I.BasRendu, I.PistesSeparees = Garage, CouperMoteur, LancerMoteur, BasVisible, BasRendu, PistesSeparees
I.ViderModeles, I.ModeleDe, I.ApercuDe, I.PiecesDe, I.SeulementArme, I.ValeurPiece = ViderModeles, ModeleDe, ApercuDe, PiecesDe, SeulementArme, ValeurPiece
I.PeintureSimple, I.APeindre = PeintureSimple, APeindre
I.PoserPieces, I.ChoisirPiece, I.PieceSuivante, I.AncrePiece, I.CalculerUneAncre = PoserPieces, ChoisirPiece, PieceSuivante, AncrePiece, CalculerUneAncre

