-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_1c9c69ca777a.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_taxi/lua/","sunseteasy_taxi/cl_taxi.lua",[=[
--[[
    SunsetEasyRP - Taxi
    Client : HUD des courses (chauffeurs de taxi seulement)

    Style "Epure" du serveur (13/12/2026) : pas de boite, textes contoures et
    trait de couleur (outils Sunset.Epure de la lib), jaune taxi.
      - recapitulatif en haut a gauche : client, prise en charge / destination,
        distance, temps restant, note du client (etoiles dessinees : Montserrat n'a
        pas le glyphe), prime, consigne ;
      - repere GPS sur le client puis sur la destination (colle au bord de l'ecran
        avec une fleche quand le lieu est hors champ) ;
      - zone d'arrivee dessinee au sol ;
      - bandeau a l'arrivee d'un client, a la fin et a l'echec d'une course.
    Masquable : convar client taxi_hud 0. Staff : taxi_points 1 affiche tous les points.
]]--

local C = SunsetTaxi.Config
local K = C.Couleurs

local cvHud = CreateClientConVar("taxi_hud", "1", true, false, "Récapitulatif des courses de taxi (0 = masqué)", 0, 1)
local cvPoints = CreateClientConVar("taxi_points", "0", false, false, "Staff : affiche les points des courses de taxi", 0, 1)

local tCourse                   -- { etape, depart, arrivee, nom, fin, client, veh } (index d'entites)
local fProchain = 0
local tBandeau, fBandeauFin = nil, 0

local math_sqrt, math_abs, math_min, math_max, math_sin, math_cos, math_atan2 =
    math.sqrt, math.abs, math.min, math.max, math.sin, math.cos, math.atan2

-- ---------------------------------------------------------------------------
-- Outils de dessin
-- ---------------------------------------------------------------------------
-- Polices Montserrat du HUD du serveur (lib Sunset si presente, sinon equivalent local),
-- tailles donnees pour un ecran de 1920 de large
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "SunsetTaxi_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "SunsetTaxi:Polices", function() tPolices = {} end)
local function X(v) return math.Round(v / 1920 * ScrW()) end

local function Metres(fUnites) return math.floor(fUnites * 0.01905 + 0.5) end

local function Distance(fUnites)
    local m = Metres(fUnites)
    if m >= 1000 then
        local s = string.gsub(string.format("%.1f km", m / 1000), "%.", ",")
        return s
    end
    return m .. " m"
end

local function Argent(n)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    return tostring(n) .. " €"
end

local function Duree(f)
    f = math_max(0, math.floor(f))
    return string.format("%d:%02d", math.floor(f / 60), f % 60)
end

-- Style "Epure" du serveur (13/12/2026) : outils Sunset.Epure de la lib, pris a la
-- premiere image (la lib peut se charger apres ce fichier)
local E

-- coupe un texte trop long avec "..." (sans couper un caractere accentue en deux)
local function Couper(s, sPolice, fMax)
    surface.SetFont(sPolice)
    if surface.GetTextSize(s) <= fMax then return s end
    while #s > 3 and surface.GetTextSize(s .. "...") > fMax do
        local iFin = #s - 1
        while iFin > 1 and string.byte(s, iFin + 1) and string.byte(s, iFin + 1) >= 128 and string.byte(s, iFin + 1) < 192 do
            iFin = iFin - 1
        end
        s = string.sub(s, 1, iFin)
    end
    return s .. "..."
end

-- Enseigne "TAXI" (l'icone du metier) de largeur w (pixels) centree sur x, y
local colEnseigne, colEnseigneTexte = Color(255, 255, 255), Color(20, 20, 30)
local function Enseigne(x, y, w, a)
    local h = math.Round(w * 0.46)
    colEnseigne.r, colEnseigne.g, colEnseigne.b, colEnseigne.a = K.Jaune.r, K.Jaune.g, K.Jaune.b, 255 * (a or 1)
    colEnseigneTexte.a = colEnseigne.a
    draw.RoundedBox(math.Round(h * 0.3), x - w / 2, y - h / 2, w, h, colEnseigne)
    -- taille de police donnee pour 1920 de large : on repasse de pixels a cette base
    draw.SimpleText("TAXI", Police("Bold", math_max(8, math.Round(w * 0.34 * 1920 / ScrW()))), x, y, colEnseigneTexte,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Etoile (Montserrat n'a pas le glyphe) : pentagone central + 5 pointes,
-- polygones convexes dans le sens horaire
local tDir = {}
for k = 0, 9 do tDir[k] = { math_cos(math.rad(-90 + k * 36)), math_sin(math.rad(-90 + k * 36)) } end
local tPenta = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local tPointe = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Etoile(cx, cy, R, col)
    local r = R * 0.45
    surface.SetDrawColor(col)
    draw.NoTexture()
    for i = 1, 5 do
        local k = i * 2 - 1
        tPenta[i].x, tPenta[i].y = cx + tDir[k][1] * r, cy + tDir[k][2] * r
    end
    surface.DrawPoly(tPenta)
    for k = 0, 8, 2 do
        local kp, kn = (k + 9) % 10, k + 1
        tPointe[1].x, tPointe[1].y = cx + tDir[kp][1] * r, cy + tDir[kp][2] * r
        tPointe[2].x, tPointe[2].y = cx + tDir[k][1] * R, cy + tDir[k][2] * R
        tPointe[3].x, tPointe[3].y = cx + tDir[kn][1] * r, cy + tDir[kn][2] * r
        surface.DrawPoly(tPointe)
    end
end

-- Note du client : iMax etoiles alignees a droite sur xDroite (les perdues en gris,
-- en rouge qui clignote juste apres un accident) ; renvoie la largeur
local colVide, colPerdue = Color(120, 126, 150), Color(K.Rouge.r, K.Rouge.g, K.Rouge.b)
local colEtoileOmbre = Color(0, 0, 0, 170)
local fDernierAccident = 0
local function Etoiles(xDroite, cy, iNote, fRayon)
    local iMax = C.Note and C.Note.Etoiles or 5
    local fPas = fRayon * 2.15
    local fDepuis = CurTime() - fDernierAccident
    for i = iMax, 1, -1 do
        local col = K.Jaune
        if i > iNote then
            col = colVide
            if fDepuis < 2.5 then
                colPerdue.a = 90 + 165 * math_abs(math_sin(fDepuis * 7))
                col = colPerdue
            end
        end
        local ex = xDroite - fRayon - (iMax - i) * fPas
        Etoile(ex + 1, cy + 2, fRayon * 1.12, colEtoileOmbre)
        Etoile(ex, cy, fRayon, col)
    end
    return iMax * fPas
end

local function Ent(i)
    if not i or i <= 0 then return end
    local e = Entity(i)
    if IsValid(e) then return e end
end

local function Point(i)
    local tPts = SunsetTaxi:Points()
    return tPts and tPts[i]
end

-- Dans la voiture du client ? (pour la consigne seulement)
local function DansVoiture(eVeh)
    local lp = LocalPlayer()
    if not IsValid(eVeh) or not lp:InVehicle() then return false end
    local eSiege = lp:GetVehicle()
    return eSiege == eVeh or (IsValid(eSiege) and eSiege:GetParent() == eVeh)
end

-- ---------------------------------------------------------------------------
-- Reception
-- ---------------------------------------------------------------------------
local SON_CLIENT, SON_FIN, SON_ECHEC, SON_ACCIDENT =
    "buttons/bell1.wav", "ambient/levels/labs/coinslot1.wav", "buttons/button10.wav", "buttons/button8.wav"

local function Bandeau(sTitre, sInfo, col, fDuree, iEtoiles)
    tBandeau = { titre = sTitre, info = sInfo, col = col, recu = CurTime(), etoiles = iEtoiles }
    fBandeauFin = CurTime() + (fDuree or 6)
end

local function Chat(...)
    chat.AddText(K.Jaune, "[Taxi] ", color_white, ...)
end

net.Receive("SunsetTaxi:Course", function()
    local iEvenement = net.ReadUInt(3)
    local iEtape = net.ReadUInt(3)
    if iEtape == 0 then
        tCourse = nil
        fProchain = net.ReadFloat()
    else
        tCourse = {
            etape = iEtape, depart = net.ReadUInt(8), arrivee = net.ReadUInt(8), nom = net.ReadString(),
            fin = net.ReadFloat(), client = net.ReadUInt(16), veh = net.ReadUInt(16), etoiles = net.ReadUInt(3),
        }
    end
    local xInfo, iNoteFin
    if iEvenement == 3 then
        xInfo, iNoteFin = net.ReadUInt(32), net.ReadUInt(3)
    elseif iEvenement == 4 then
        xInfo = net.ReadString()
    end
    local iMax = C.Note and C.Note.Etoiles or 5

    local lp = LocalPlayer()
    if iEvenement == 1 and tCourse then
        local tDep = Point(tCourse.depart)
        local sLieu = tDep and tDep.nom or "?"
        local sDist = (tDep and IsValid(lp)) and ("  ·  " .. Distance(lp:GetPos():Distance(tDep.pos))) or ""
        Bandeau("NOUVEAU CLIENT", tCourse.nom .. "  ·  " .. sLieu .. sDist, K.Jaune, 7)
        surface.PlaySound(SON_CLIENT)
        Chat(tCourse.nom .. " attend un taxi : " .. sLieu .. ". Suivez le repère et arrêtez-vous à côté du client.")
    elseif iEvenement == 2 and tCourse then
        local tArr = Point(tCourse.arrivee)
        local sDest = tArr and tArr.nom or "?"
        Bandeau("CLIENT À BORD", "Destination : " .. sDest, K.Jaune, 6)
        Chat(K.Gris, tCourse.nom .. " : ", color_white, "« " .. string.format(C.Phrases[math.random(#C.Phrases)], sDest) .. " »")
    elseif iEvenement == 3 then
        local bNote = C.Note and C.Note.Actif
        Bandeau("COURSE TERMINÉE", (bNote and ("Note " .. iNoteFin .. "/" .. iMax .. "  ·  ") or "") .. "+ " .. Argent(xInfo or 0),
            K.Vert, 6, bNote and iNoteFin or nil)
        surface.PlaySound(SON_FIN)
        local tMerci = (bNote and iNoteFin < iMax - 1) and C.MerciMoyen or C.Merci
        Chat(K.Gris, "Le client : ", color_white, "« " .. tMerci[math.random(#tMerci)] .. " »")
    elseif iEvenement == 4 then
        Bandeau("COURSE ANNULÉE", xInfo ~= "" and xInfo or "Le client est parti.", K.Rouge, 6)
        surface.PlaySound(SON_ECHEC)
    elseif iEvenement == 5 and tCourse then
        fDernierAccident = CurTime()
        Bandeau("ACCIDENT", "Une étoile en moins  ·  prime : " .. Argent(SunsetTaxi:Prime(tCourse.etoiles)), K.Rouge, 4, tCourse.etoiles)
        surface.PlaySound(SON_ACCIDENT)
        Chat(K.Gris, tCourse.nom .. " : ", color_white, "« " .. C.PhrasesAccident[math.random(#C.PhrasesAccident)] .. " »")
    end
end)

-- ---------------------------------------------------------------------------
-- Repere GPS
-- ---------------------------------------------------------------------------
local tFleche = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Fleche(x, y, fAng, fTaille)
    local c, s = math_cos(fAng), math_sin(fAng)
    local function P(t, fx, fy) t.x, t.y = x + fx * c - fy * s, y + fx * s + fy * c end
    P(tFleche[1], fTaille, 0)
    P(tFleche[2], -fTaille * 0.6, fTaille * 0.75)
    P(tFleche[3], -fTaille * 0.6, -fTaille * 0.75)
    draw.NoTexture()
    surface.DrawPoly(tFleche)
end

local vLeve = Vector(0, 0, 90)

local function Repere(vPos, sTitre, fDist, fPouls)
    local w, h = ScrW(), ScrH()
    local vEye, aEye = EyePos(), EyeAngles()
    local vF, vR, vU = aEye:Forward(), aEye:Right(), aEye:Up()
    local vCible = vPos + vLeve
    local vRel = vCible - vEye
    local sc = vCible:ToScreen()
    local x, y = sc.x, sc.y
    local iMarge = 70
    local fAngle

    if vRel:Dot(vF) <= 0 or x < iMarge or x > w - iMarge or y < iMarge or y > h - iMarge then
        local dx, dy = vRel:Dot(vR), -vRel:Dot(vU)
        local fLong = math_sqrt(dx * dx + dy * dy)
        if fLong < 0.001 then dx, dy, fLong = 0, 1, 1 end
        dx, dy = dx / fLong, dy / fLong
        local cx, cy = w * 0.5, h * 0.5
        local k = math_min((cx - iMarge) / math_max(math_abs(dx), 0.0001), (cy - iMarge) / math_max(math_abs(dy), 0.0001))
        x, y = cx + dx * k, cy + dy * k
        fAngle = math_atan2(dy, dx)
    end

    local iTaille = X(46)
    Enseigne(x, y, iTaille, 0.75 + 0.25 * fPouls)
    if fAngle then
        local ax, ay = x + math_cos(fAngle) * X(36), y + math_sin(fAngle) * X(36)
        surface.SetDrawColor(0, 0, 0, 150)
        Fleche(ax + 1, ay + 2, fAngle, X(11))
        surface.SetDrawColor(K.Jaune.r, K.Jaune.g, K.Jaune.b, 240)
        Fleche(ax, ay, fAngle, X(11))
    end

    local iTexteY = y > h - X(120) and (y - iTaille / 2 - X(40)) or (y + iTaille * 0.23 + X(6))
    local sPolice = Police("Bold", 15)
    E.Texte(sTitre, sPolice, x, iTexteY, E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    E.Texte(Distance(fDist), sPolice, x, iTexteY + X(18), K.Jaune, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- Cible du repere : le client (ou son point) puis la destination
local function Cible()
    if not tCourse then return end
    if tCourse.etape == 3 then
        local tArr = Point(tCourse.arrivee)
        if tArr then return tArr.pos, tArr.nom end
        return
    end
    local tDep = Point(tCourse.depart)
    local eClient = Ent(tCourse.client)
    if eClient and not eClient:IsDormant() then return eClient:GetPos(), tCourse.nom end
    if tDep then return tDep.pos, tCourse.nom end
end

-- ---------------------------------------------------------------------------
-- Recapitulatif en haut a gauche, style "Epure" : pas de boite, le trait jaune
-- du taxi, des lignes "libelle  valeur". Range avec les autres affichages du
-- haut gauche (E.Pile, 5 = recapitulatif du metier).
-- ---------------------------------------------------------------------------
local function Recapitulatif(lp, fNow)
    local vMoi = lp:GetPos()

    -- contenu selon l'etape : lignes { libelle, valeur, couleur de la valeur }
    local sTitre, sSous, sEtat, colEtat
    local tLignes = {}
    local sConsigne
    if not tCourse then
        sTitre, sEtat, colEtat = "TAXI EN SERVICE", "LIBRE", E.cVert
        local fReste = fProchain - fNow
        sSous = fReste > 1 and ("Prochain client dans " .. math.ceil(fReste) .. " s") or "Recherche d'un client..."
        tLignes[1] = { "Paie par course", Argent(C.Paie), K.Jaune }
    else
        local tDep, tArr = Point(tCourse.depart), Point(tCourse.arrivee)
        local sDep, sArr = tDep and tDep.nom or "?", tArr and tArr.nom or "?"
        if tCourse.etape == 3 then
            sTitre, sEtat, colEtat = "COURSE EN COURS", "EN COURSE", E.cOrange
            sSous = "Client : " .. tCourse.nom
            tLignes[1] = { "Destination", sArr .. (tArr and ("  ·  " .. Distance(vMoi:Distance(tArr.pos))) or ""), E.cTexte }
            tLignes[2] = { "Temps restant", Duree(tCourse.fin - fNow), (tCourse.fin - fNow) < 60 and E.cRouge or E.cTexte }
            if C.Note and C.Note.Actif then
                local iPaie = SunsetTaxi:Prime(tCourse.etoiles)
                tLignes[3] = { "Note du client", etoiles = tCourse.etoiles }
                tLignes[4] = { "Prime", Argent(iPaie) .. (iPaie < C.Paie and ("  (" .. math.floor(iPaie / C.Paie * 100 + 0.5) .. " %)") or ""),
                    iPaie < C.Paie and E.cOrange or K.Jaune }
            else
                tLignes[3] = { "Paie", Argent(C.Paie), K.Jaune }
            end
            sConsigne = DansVoiture(Ent(tCourse.veh)) and "Arrêtez-vous dans la zone d'arrivée"
                or "Remontez au volant de la voiture du client"
        else
            local eClient = Ent(tCourse.client)
            local vClient = (eClient and not eClient:IsDormant()) and eClient:GetPos() or (tDep and tDep.pos)
            sTitre = "CLIENT EN ATTENTE"
            sEtat, colEtat = tCourse.etape == 2 and "IL MONTE" or "À PRENDRE", E.cAmbre
            sSous = "Client : " .. tCourse.nom
            tLignes[1] = { "Prise en charge", sDep .. (vClient and ("  ·  " .. Distance(vMoi:Distance(vClient))) or ""), E.cTexte }
            tLignes[2] = { "Destination", sArr, E.cTexte }
            if tCourse.etape == 1 then
                tLignes[3] = { "Il attend encore", Duree(tCourse.fin - fNow), (tCourse.fin - fNow) < 60 and E.cRouge or E.cTexte }
                if not lp:InVehicle() then
                    sConsigne = C.TaxiSeulement and ("Montez dans votre " .. C.NomTaxi) or "Montez dans votre véhicule"
                else
                    local eVeh = lp:GetVehicle()
                    if IsValid(eVeh) and IsValid(eVeh:GetParent()) then eVeh = eVeh:GetParent() end
                    sConsigne = SunsetTaxi:EstUnTaxi(eVeh) and "Arrêtez-vous à côté du client"
                        or ("Le client ne monte que dans une " .. C.NomTaxi)
                end
            else
                sConsigne = "Le client monte à bord, ne bougez pas"
            end
        end
    end

    local pTitre, pPetit, pVal = Police("Bold", 15), Police("Bold", 13), Police("Bold", 14)
    local hTitre, hLigne = X(22), X(20)
    local h = hTitre + hLigne + #tLignes * hLigne + (sConsigne and hLigne or 0)

    local x = X(25)
    local y = E.Pile("hg", "taxi", 5, h)
    local xT = x + E.Trait(x, y + X(2), h - X(4), K.Jaune) + X(9)

    -- titre, etat, puis le client
    local cy = y + hTitre / 2
    local tw = E.Texte(sTitre, pTitre, xT, cy, E.cTexte)
    E.Texte(sEtat, pPetit, xT + tw + X(9), cy, colEtat)
    local ly = y + hTitre
    E.Texte(Couper(sSous, pPetit, X(400)), pPetit, xT, ly + hLigne / 2, E.cGris)
    ly = ly + hLigne

    -- lignes : libelles a gauche, valeurs alignees sur une colonne
    local wLib = 0
    for _, t in ipairs(tLignes) do wLib = math_max(wLib, (E.Largeur(t[1], pPetit))) end
    local xVal = xT + wLib + X(14)
    for _, t in ipairs(tLignes) do
        local my = ly + hLigne / 2
        E.Texte(t[1], pPetit, xT, my, E.cGris)
        if t.etoiles then
            local fRayon = X(7)
            Etoiles(xVal + (C.Note and C.Note.Etoiles or 5) * fRayon * 2.15, my, t.etoiles, fRayon)
        else
            E.Texte(Couper(t[2], pVal, X(300)), pVal, xVal, my, t[3])
        end
        ly = ly + hLigne
    end

    if sConsigne then E.Texte(sConsigne, pVal, xT, ly + hLigne / 2, K.Jaune) end
end

-- Bandeau d'evenement, style "Epure" : pas de capsule, un trait qui bat, le titre
-- en couleur. Range en haut au centre avec les autres annonces (E.Pile, zone "hc",
-- 6 = alerte de metier).
local function DessinerBandeau(fNow, w)
    local t = tBandeau
    local a = math_min(1, fBandeauFin - fNow) * math_min(1, (fNow - t.recu) / 0.25 + 0.001)
    local pTitre, pInfo = Police("Bold", 22), Police("Bold", 16)
    local tw, iw = E.Largeur(t.titre, pTitre), E.Largeur(t.info, pInfo)
    local fRayon = X(8)
    local fLargeurEtoiles = t.etoiles and (C.Note and C.Note.Etoiles or 5) * fRayon * 2.15 or 0
    local hT, hI = X(28), X(22)
    local bh = hT + hI
    local by = E.Pile("hc", "alerte_metier", 6, bh)
    local wTexte = math_max(tw + (t.etoiles and (X(12) + fLargeurEtoiles) or 0), iw)
    local bx = math.Round((w - (X(12) + wTexte)) / 2)

    local fPouls = math_abs(math_sin(fNow * 5))
    E.Trait(bx, by + X(3), bh - X(6), t.col, a * (0.5 + 0.5 * fPouls))
    local tx = bx + X(12)
    E.Texte(t.titre, pTitre, tx, by + hT / 2, t.col, nil, nil, a)
    if t.etoiles then
        surface.SetAlphaMultiplier(a)
        Etoiles(tx + tw + X(12) + fLargeurEtoiles, by + hT / 2, t.etoiles, fRayon)
        surface.SetAlphaMultiplier(1)
    end
    E.Texte(t.info, pInfo, tx, by + hT + hI / 2, E.cTexte, nil, nil, a)
end

hook.Add("HUDPaint", "SunsetTaxi:HUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not SunsetTaxi:EstChauffeur(lp) or not SunsetTaxi:Points() then return end
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local fNow = CurTime()

    if tBandeau and fNow < fBandeauFin then DessinerBandeau(fNow, ScrW()) end
    if not lp:Alive() or not cvHud:GetBool() then return end

    local vCible, sTitre = Cible()
    if vCible then
        local fDist = lp:GetPos():Distance(vCible)
        if fDist > 250 then Repere(vCible, sTitre, fDist, math_abs(math_sin(fNow * 3))) end
    end
    Recapitulatif(lp, fNow)
end)

-- ---------------------------------------------------------------------------
-- Zone d'arrivee au sol (et points pour le staff)
-- ---------------------------------------------------------------------------
local tSol = {}             -- [index du point] = position recalee au sol
local function PointAuSol(i, vPos)
    if tSol[i] then return tSol[i] end
    local tr = util.TraceLine({ start = vPos + Vector(0, 0, 80), endpos = vPos - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    tSol[i] = (tr.Hit and not tr.StartSolid) and tr.HitPos or vPos
    return tSol[i]
end

-- Anneau plat (cam 3D2D), en quadrilateres dans le sens horaire
local SEGMENTS = 48
local tCos, tSin = {}, {}
for i = 0, SEGMENTS do
    tCos[i], tSin[i] = math_cos(i / SEGMENTS * math.pi * 2), math_sin(i / SEGMENTS * math.pi * 2)
end
local tQuad = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Anneau(fRayon, fEpaisseur, col)
    local r1, r2 = fRayon - fEpaisseur, fRayon
    surface.SetDrawColor(col)
    draw.NoTexture()
    for i = 0, SEGMENTS - 1 do
        tQuad[1].x, tQuad[1].y = tCos[i] * r1, tSin[i] * r1
        tQuad[2].x, tQuad[2].y = tCos[i] * r2, tSin[i] * r2
        tQuad[3].x, tQuad[3].y = tCos[i + 1] * r2, tSin[i + 1] * r2
        tQuad[4].x, tQuad[4].y = tCos[i + 1] * r1, tSin[i + 1] * r1
        surface.DrawPoly(tQuad)
    end
end

local aSol = Angle(0, 0, 0)
local vLeger = Vector(0, 0, 3)
hook.Add("PostDrawTranslucentRenderables", "SunsetTaxi:Zone", function(bProfondeur, bCiel)
    if bProfondeur or bCiel then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local tPts = SunsetTaxi:Points()
    if not tPts then return end

    if tCourse and tCourse.etape == 3 and SunsetTaxi:EstChauffeur(lp) then
        local tArr = tPts[tCourse.arrivee]
        if tArr then
            local vSol = PointAuSol(tCourse.arrivee, tArr.pos)
            if lp:GetPos():DistToSqr(vSol) < 5000 * 5000 then
                local fPouls = math_abs(math_sin(CurTime() * 2.5))
                cam.Start3D2D(vSol + vLeger, aSol, 1)
                    Anneau(C.RayonArrivee, 14, Color(K.Jaune.r, K.Jaune.g, K.Jaune.b, 120 + 100 * fPouls))
                    Anneau(C.RayonArrivee - 14, C.RayonArrivee - 14, Color(K.Jaune.r, K.Jaune.g, K.Jaune.b, 18))
                cam.End3D2D()
            end
        end
    end

    -- staff : tous les points avec leur numero
    if cvPoints:GetBool() and SunsetTaxi:PeutEditer(lp) then
        local vMoi = lp:GetPos()
        local aFace = Angle(0, EyeAngles().y - 90, 90)
        for i, pt in ipairs(tPts) do
            local vSol = PointAuSol(i, pt.pos)
            if vMoi:DistToSqr(vSol) < 6000 * 6000 then
                cam.Start3D2D(vSol + vLeger, aSol, 1)
                    Anneau(40, 6, K.Jaune)
                    local fRad = math.rad(pt.ang or 0)
                    surface.SetDrawColor(K.Jaune)
                    surface.DrawLine(0, 0, math_cos(fRad) * 60, -math_sin(fRad) * 60)
                cam.End3D2D()
                cam.Start3D2D(vSol + Vector(0, 0, 95), aFace, 0.25)
                    draw.SimpleTextOutlined(i .. ". " .. pt.nom, Police("Bold", 40), 0, 0, K.Jaune, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
                cam.End3D2D()
            end
        end
    end
end)
]=])
A("addons/sunseteasy_taxi/lua/","sunseteasy_taxi/sh_config.lua",[=[
--[[
    SunsetEasyRP - Taxi
    Configuration (partagee client / serveur)

    Distances en unites Source (1 unite ~ 1,9 cm), delais en secondes.
]]--

SunsetTaxi = SunsetTaxi or {}
local C = {}
SunsetTaxi.Config = C

-- Metiers qui recoivent des courses (noms des globales DarkRP, resolues a la lecture)
C.Metiers = { "TEAM_TAXI" }

-- ---------------------------------------------------------------------------
-- Courses
-- ---------------------------------------------------------------------------
C.Paie = 5000                   -- par course terminee (avec 5 etoiles, voir C.Note)

-- Note du client : il monte avec 5 etoiles, chaque accident pendant la course lui en
-- retire une, et la prime depend des etoiles qui restent a l'arrivee.
-- Accident = la voiture percute quelque chose (mur, voiture, poteau, pieton...) a plus de
-- ChocMin unites/s dans la direction du choc (~15 km/h) ; se faire percuter a l'arret ne compte pas.
C.Note = {
    Actif = true,
    Etoiles = 5,
    ParAccident = 1,            -- etoiles perdues par accident
    -- part de la prime selon les etoiles restantes (-20 % par etoile perdue)
    Prime = { [5] = 1, [4] = 0.8, [3] = 0.6, [2] = 0.4, [1] = 0.2, [0] = 0 },
    ChocMin = 220,
    Intervalle = 2,             -- un meme accident ne compte qu'une fois (secondes entre deux)
    DescendAZero = true,        -- plus aucune etoile : le client descend sans payer
}

C.DelaiPremierClient = 10       -- apres la prise du metier
C.DelaiEntreCourses = 15        -- apres une course terminee
C.DelaiEchec = 30               -- apres une course ratee (client parti, vehicule perdu, mort...)
C.DelaiAnnulation = 60          -- apres !annulercourse (evite de "relancer" un client jusqu'a en avoir un pratique)

C.DelaiPrise = 8 * 60           -- le client attend 8 min, puis appelle un autre taxi
C.DelaiCourse = 8 * 60          -- temps pour l'amener a destination une fois a bord
C.DelaiEmbarquement = 12        -- s'il n'arrive pas a la portiere (obstacle), il monte quand meme

-- Le client est choisi entre DistancePrise[1] et [2] du chauffeur (si un point s'y trouve)
C.DistancePrise = { 600, 9000 }
-- Distance minimale entre le depart et l'arrivee ; [2] = maximale (0 = pas de maximum)
C.DistanceCourse = { 3500, 0 }

C.RayonPrise = 400              -- s'arreter a moins de 400 unites (~7,5 m) du client
C.RayonArrivee = 450            -- zone d'arrivee autour du point de destination (~8,5 m)
C.VitesseArret = 150            -- en dessous de ~10 km/h, la voiture est consideree a l'arret

-- Vehicule : le client ne monte que dans la Peugeot 406 Taxi (false = n'importe quelle voiture).
-- Reconnue par sa classe de vehicule (posee par le Marketplace / RCD / les voitures de gang),
-- ou par son modele si un spawner ne pose pas la classe.
C.TaxiSeulement = true
C.NomTaxi = "Peugeot 406 Taxi"
C.VehiculesTaxi = { ["crsk_peugeot_406_taxi"] = true }
C.ModelesTaxi = { ["models/crsk_autos/peugeot/406_taxi.mdl"] = true }

-- ---------------------------------------------------------------------------
-- Client (PNJ)
-- ---------------------------------------------------------------------------
C.VitesseMarche = 85            -- unites/s
-- Assis dans la voiture : meme animation que les passagers SVMod, posee sur
-- l'attache "vehicle_feet_passenger0" du siege (decalage en plus si besoin)
C.SequenceAssis = "sit_rollercoaster"
C.DecalageAssis = Vector(0, 0, 0)
C.SonPortiere = "doors/door_metal_thin_close2.wav"

-- Modeles des clients : { modele, "h" ou "f" } (pour le prenom)
C.Clients = {
    { "models/player/group01/male_01.mdl", "h" }, { "models/player/group01/male_02.mdl", "h" },
    { "models/player/group01/male_03.mdl", "h" }, { "models/player/group01/male_04.mdl", "h" },
    { "models/player/group01/male_05.mdl", "h" }, { "models/player/group01/male_06.mdl", "h" },
    { "models/player/group01/male_07.mdl", "h" }, { "models/player/group01/male_08.mdl", "h" },
    { "models/player/group01/male_09.mdl", "h" }, { "models/player/group02/male_02.mdl", "h" },
    { "models/player/group02/male_04.mdl", "h" }, { "models/player/group02/male_06.mdl", "h" },
    { "models/player/group02/male_08.mdl", "h" }, { "models/player/magnusson.mdl", "h" },
    { "models/player/breen.mdl", "h" }, { "models/player/odessa.mdl", "h" },
    { "models/player/group01/female_01.mdl", "f" }, { "models/player/group01/female_02.mdl", "f" },
    { "models/player/group01/female_03.mdl", "f" }, { "models/player/group01/female_04.mdl", "f" },
    { "models/player/group01/female_05.mdl", "f" }, { "models/player/group01/female_06.mdl", "f" },
    { "models/player/mossman.mdl", "f" }, { "models/player/alyx.mdl", "f" },
}

C.PrenomsH = { "Julien", "Thomas", "Nicolas", "Kevin", "Mehdi", "Lucas", "Hugo", "Antoine", "Karim", "Maxime",
    "Bruno", "Patrick", "Sofiane", "Yann", "Romain", "Gérard", "Enzo", "Théo", "Samir", "Alexandre" }
C.PrenomsF = { "Julie", "Sarah", "Camille", "Léa", "Inès", "Manon", "Chloé", "Nadia", "Emma", "Sophie",
    "Laura", "Yasmine", "Clara", "Élodie", "Martine", "Jade", "Océane", "Amandine", "Lina", "Pauline" }
C.Noms = { "Martin", "Bernard", "Dubois", "Moreau", "Laurent", "Girard", "Roux", "Fournier", "Morel", "Garnier",
    "Benali", "Lefebvre", "Mercier", "Blanc", "Guerin", "Muller", "Fontaine", "Chevalier", "Robin", "Masson" }

-- Ce que dit le client en montant (%s = destination) et en descendant
C.Phrases = {
    "Bonjour ! Direction %s, s'il vous plaît.",
    "Bonsoir. %s, s'il vous plaît.",
    "Direction %s, et vite, je suis en retard !",
    "Salut ! Vous pouvez m'emmener vers %s ?",
    "Je dois aller vers %s, prenez votre temps.",
}
C.Merci = {
    "Merci, bonne journée !",
    "Parfait, merci beaucoup !",
    "Super trajet, merci chauffeur !",
    "Merci, à la prochaine !",
}
C.MerciMoyen = {
    "Bon... on est arrivés, c'est l'essentiel.",
    "Merci. Vous devriez repasser votre permis.",
    "Je n'ai jamais eu aussi peur dans un taxi.",
}
C.PhrasesAccident = {
    "Aïe ! Regardez la route !",
    "Hé ! Doucement, je tiens à la vie !",
    "Mais faites attention, enfin !",
    "Ma nuque... Vous êtes sérieux ?",
    "Vous avez eu votre permis dans un paquet de céréales ?",
}

-- ---------------------------------------------------------------------------
-- Staff : !taxipoint (affiche la ligne de config de sa position dans la console)
-- et taxi_points 1 (affiche tous les points en jeu)
-- ---------------------------------------------------------------------------
C.EditRanks = { ["superadmin"] = true, ["fondateur"] = true, ["responsablestaff"] = true }

-- Couleurs du HUD (charte Sunset, comme le HUD des pompiers) + jaune taxi
C.Couleurs = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Jaune = Color(255, 204, 0),
    Ambre = Color(255, 177, 85),
    Orange = Color(255, 122, 72),
    Rouge = Color(255, 77, 109),
    Vert = Color(46, 230, 168),
}

-- ---------------------------------------------------------------------------
-- Points de prise en charge / depose, par carte : { nom, pos (sur le trottoir,
-- ~55 unites du bord de la route, a l'air libre), ang (lacet : le client regarde la route) }.
-- rp_rockford_v2b : places a partir de la BSP (trottoirs au bord des routes
-- principales, portes nommees de la carte pour les lieux). La hauteur est recalee
-- au sol en jeu.
-- ---------------------------------------------------------------------------
C.Points = {
    ["rp_rockford_v2b"] = {
        -- Centre-ville
        { nom = "Mairie",                        pos = Vector(-4648, -6536, 8),   ang = -90 },
        { nom = "Commissariat",                  pos = Vector(-8984, -5784, 8),   ang = 180 },
        { nom = "Banque",                        pos = Vector(-2680, -2920, 8),   ang = 0 },
        { nom = "Caserne des pompiers",          pos = Vector(-6408, -3224, 8),   ang = 180 },
        { nom = "Bureaux du centre-ville",       pos = Vector(-2680, -5240, 8),   ang = 0 },
        { nom = "Hôpital",                       pos = Vector(-1010, -5750, 2),   ang = 180 },
        { nom = "Concessionnaire",               pos = Vector(-4100, -1990, 8),   ang = -90 },
        { nom = "Grand carrefour",               pos = Vector(-6280, -2680, 8),   ang = 122 },
        { nom = "Centre-ville sud",              pos = Vector(-3432, -6536, 0),   ang = -90 },
        { nom = "Sortie sud de la ville",        pos = Vector(-2120, -7240, 0),   ang = 180 },
        -- Avenue Ouest
        { nom = "Garage",                        pos = Vector(-7010, 650, 0),     ang = 0 },
        { nom = "Garage Customs",                pos = Vector(-8120, -2056, 4),   ang = -90 },
        { nom = "Boîte de nuit",                 pos = Vector(-9512, -1000, 8),   ang = 0 },
        { nom = "Boutiques de l'avenue Ouest",   pos = Vector(-8728, 1208, 8),    ang = 180 },
        { nom = "Commerces de l'avenue Ouest",   pos = Vector(-8744, -3160, 8),   ang = 180 },
        { nom = "Entrepôts",                     pos = Vector(-8184, 4664, 5),    ang = 90 },
        { nom = "Centrale électrique",           pos = Vector(-7992, 5304, 8),    ang = -90 },
        { nom = "Entrée ouest de la ville",      pos = Vector(-11240, -2072, 8),  ang = -90 },
        -- Quartier Nord
        { nom = "Cinéma",                        pos = Vector(-568, 2328, 544),   ang = 0 },
        { nom = "Restaurant",                    pos = Vector(620, 2440, 536),    ang = 90 },
        { nom = "Galerie marchande",             pos = Vector(2600, 2700, 544),   ang = 0 },
        { nom = "Bar",                           pos = Vector(-1384, 5304, 536),  ang = -90 },
        { nom = "Boutiques du quartier Nord",    pos = Vector(-1496, 6904, 536),  ang = 90 },
        { nom = "Supermarché",                   pos = Vector(1912, 5288, 536),   ang = -90 },
        { nom = "Résidence Nord",                pos = Vector(424, 7480, 544),    ang = -90 },
        { nom = "Immeubles du Nord",             pos = Vector(-2312, 9160, 544),  ang = 180 },
        -- Les Hauteurs (lotissement a l'est)
        { nom = "Les Hauteurs - allée Ouest",    pos = Vector(7544, 7704, 1544),  ang = 180 },
        { nom = "Les Hauteurs - pavillons",      pos = Vector(8040, 4792, 1544),  ang = -90 },
        { nom = "Parc des Hauteurs",             pos = Vector(7560, 3512, 1544),  ang = 180 },
        { nom = "Villa des Hauteurs",            pos = Vector(10840, 6776, 1544), ang = -90 },
        { nom = "Les Hauteurs - maison Est",     pos = Vector(10248, 4920, 1544), ang = 180 },
        { nom = "Les Hauteurs - maison Sud",     pos = Vector(8280, 1912, 1544),  ang = 90 },
    },
}

-- ---------------------------------------------------------------------------
-- Fonctions partagees
-- ---------------------------------------------------------------------------
function SunsetTaxi:EstChauffeur(pPlayer, iTeam)
    iTeam = iTeam or pPlayer:Team()
    for _, sTeam in ipairs(C.Metiers) do
        if _G[sTeam] == iTeam then return true end
    end
    return false
end

-- Prime d'une course selon les etoiles restantes
function SunsetTaxi:Prime(iEtoiles)
    local N = C.Note
    if not N or not N.Actif then return C.Paie end
    return math.floor(C.Paie * (N.Prime[iEtoiles] or 0) + 0.5)
end

-- Vehicule accepte par les clients (classe de vehicule, sinon modele)
function SunsetTaxi:EstUnTaxi(eVeh)
    if not C.TaxiSeulement then return true end
    if not IsValid(eVeh) then return false end
    local sClasse = eVeh.GetVehicleClass and eVeh:GetVehicleClass()
    if sClasse and C.VehiculesTaxi[sClasse] then return true end
    if eVeh.VehicleName and C.VehiculesTaxi[eVeh.VehicleName] then return true end
    return C.ModelesTaxi[string.lower(eVeh:GetModel() or "")] == true
end

function SunsetTaxi:Points()
    return C.Points[game.GetMap()]
end

function SunsetTaxi:PeutEditer(pPlayer)
    return IsValid(pPlayer) and (C.EditRanks[pPlayer:GetUserGroup()] == true or pPlayer:IsSuperAdmin())
end
]=])
A("addons/sunseteasy_textures_hd/lua/","sunseteasy_textures_hd/cartes/rp_rockford_v2b.lua",[=[
-- GENERE par _sources/sunseteasy_textures_hd/build.py a partir de la BSP : ne pas modifier a la main.
-- Textures de la carte remplacees cote client par leur version plus nette (la carte n'est pas modifiee).

SunsetTexturesHD = SunsetTexturesHD or {}
SunsetTexturesHD.Cartes = SunsetTexturesHD.Cartes or {}

SunsetTexturesHD.Cartes["rp_rockford_v2b"] = {
    -- texture en place (d'origine, ou texture d'hiver posee par les saisons) -> texture de remplacement
    textures = {
        ["ajacks/ajacks_grass01"] = "sunseteasy_textures_hd/rockford/ajacks_grass01_v7",
        ["brick/brick_floor_01"] = "sunseteasy_textures_hd/rockford/brick_floor_01_v7",
        ["concrete/concretefloor015a"] = "sunseteasy_textures_hd/rockford/concretefloor015a_v7",
        ["concrete/roadcrosswalk_overlay"] = "sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_v7",
        ["concrete/roadcrosswalk_overlay_2"] = "sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_2_v7",
        ["concrete/urban_sidewalk_02a"] = "sunseteasy_textures_hd/rockford/urban_sidewalk_02a_v7",
        ["cs_assault/pavement001a"] = "sunseteasy_textures_hd/rockford/pavement001a_v7",
        ["nature/gravelfloor002a"] = "sunseteasy_textures_hd/rockford/gravelfloor002a_v7",
        ["nature/ground_grass03"] = "sunseteasy_textures_hd/rockford/ground_grass03_v7",
        ["nature/milrock001"] = "sunseteasy_textures_hd/rockford/milrock001_v7",
        ["nature/r_dirt1"] = "sunseteasy_textures_hd/rockford/r_dirt1_v7",
        ["ocrp/urban/road03-1"] = "sunseteasy_textures_hd/rockford/road03_1_v7",
        ["ocrp/urban/road03-2"] = "sunseteasy_textures_hd/rockford/road03_2_v7",
        ["ocrp/urban/road03-3"] = "sunseteasy_textures_hd/rockford/road03_3_v7",
        ["ocrp/urban/road04a"] = "sunseteasy_textures_hd/rockford/road04a_v7",
        ["ocrp/urban/road04b"] = "sunseteasy_textures_hd/rockford/road04b_v7",
        ["ocrp/urban/road04c"] = "sunseteasy_textures_hd/rockford/road04c_v7",
        ["ocrp/urban/sidewalk2"] = "sunseteasy_textures_hd/rockford/sidewalk2_v7",
        ["realworldtextures/newer/1/brick_1_05"] = "sunseteasy_textures_hd/rockford/brick_1_05_v7",
        ["realworldtextures/walls/westernwhite"] = "sunseteasy_textures_hd/rockford/westernwhite_v7",
        ["sunseteasy_saisons/rockford_hiver/pavement001a"] = "sunseteasy_textures_hd/rockford/hiver_pavement001a_v7",
        ["sunseteasy_saisons/rockford_hiver/sidewalk2"] = "sunseteasy_textures_hd/rockford/hiver_sidewalk2_v7",
        ["sunseteasy_saisons/rockford_hiver/urban_sidewalk_02a"] = "sunseteasy_textures_hd/rockford/hiver_urban_sidewalk_02a_v7",
    },
    -- anciens noms de nos textures -> texture de depart (joueur encore connecte pendant une mise a jour)
    anciens = {
        ["sunseteasy_textures_hd/rockford/ajacks_grass01"] = "ajacks/ajacks_grass01",
        ["sunseteasy_textures_hd/rockford/ajacks_grass01_v2"] = "ajacks/ajacks_grass01",
        ["sunseteasy_textures_hd/rockford/ajacks_grass01_v3"] = "ajacks/ajacks_grass01",
        ["sunseteasy_textures_hd/rockford/ajacks_grass01_v4"] = "ajacks/ajacks_grass01",
        ["sunseteasy_textures_hd/rockford/ajacks_grass01_v5"] = "ajacks/ajacks_grass01",
        ["sunseteasy_textures_hd/rockford/ajacks_grass01_v6"] = "ajacks/ajacks_grass01",
        ["sunseteasy_textures_hd/rockford/brick_1_05"] = "realworldtextures/newer/1/brick_1_05",
        ["sunseteasy_textures_hd/rockford/brick_1_05_v2"] = "realworldtextures/newer/1/brick_1_05",
        ["sunseteasy_textures_hd/rockford/brick_1_05_v3"] = "realworldtextures/newer/1/brick_1_05",
        ["sunseteasy_textures_hd/rockford/brick_1_05_v4"] = "realworldtextures/newer/1/brick_1_05",
        ["sunseteasy_textures_hd/rockford/brick_1_05_v5"] = "realworldtextures/newer/1/brick_1_05",
        ["sunseteasy_textures_hd/rockford/brick_1_05_v6"] = "realworldtextures/newer/1/brick_1_05",
        ["sunseteasy_textures_hd/rockford/brick_floor_01"] = "brick/brick_floor_01",
        ["sunseteasy_textures_hd/rockford/brick_floor_01_v2"] = "brick/brick_floor_01",
        ["sunseteasy_textures_hd/rockford/brick_floor_01_v3"] = "brick/brick_floor_01",
        ["sunseteasy_textures_hd/rockford/brick_floor_01_v4"] = "brick/brick_floor_01",
        ["sunseteasy_textures_hd/rockford/brick_floor_01_v5"] = "brick/brick_floor_01",
        ["sunseteasy_textures_hd/rockford/brick_floor_01_v6"] = "brick/brick_floor_01",
        ["sunseteasy_textures_hd/rockford/concretefloor015a"] = "concrete/concretefloor015a",
        ["sunseteasy_textures_hd/rockford/concretefloor015a_v2"] = "concrete/concretefloor015a",
        ["sunseteasy_textures_hd/rockford/concretefloor015a_v3"] = "concrete/concretefloor015a",
        ["sunseteasy_textures_hd/rockford/concretefloor015a_v4"] = "concrete/concretefloor015a",
        ["sunseteasy_textures_hd/rockford/concretefloor015a_v5"] = "concrete/concretefloor015a",
        ["sunseteasy_textures_hd/rockford/concretefloor015a_v6"] = "concrete/concretefloor015a",
        ["sunseteasy_textures_hd/rockford/gravelfloor002a"] = "nature/gravelfloor002a",
        ["sunseteasy_textures_hd/rockford/gravelfloor002a_v2"] = "nature/gravelfloor002a",
        ["sunseteasy_textures_hd/rockford/gravelfloor002a_v3"] = "nature/gravelfloor002a",
        ["sunseteasy_textures_hd/rockford/gravelfloor002a_v4"] = "nature/gravelfloor002a",
        ["sunseteasy_textures_hd/rockford/gravelfloor002a_v5"] = "nature/gravelfloor002a",
        ["sunseteasy_textures_hd/rockford/gravelfloor002a_v6"] = "nature/gravelfloor002a",
        ["sunseteasy_textures_hd/rockford/ground_grass03"] = "nature/ground_grass03",
        ["sunseteasy_textures_hd/rockford/ground_grass03_v2"] = "nature/ground_grass03",
        ["sunseteasy_textures_hd/rockford/ground_grass03_v3"] = "nature/ground_grass03",
        ["sunseteasy_textures_hd/rockford/ground_grass03_v4"] = "nature/ground_grass03",
        ["sunseteasy_textures_hd/rockford/ground_grass03_v5"] = "nature/ground_grass03",
        ["sunseteasy_textures_hd/rockford/ground_grass03_v6"] = "nature/ground_grass03",
        ["sunseteasy_textures_hd/rockford/hiver_pavement001a"] = "sunseteasy_saisons/rockford_hiver/pavement001a",
        ["sunseteasy_textures_hd/rockford/hiver_pavement001a_v2"] = "sunseteasy_saisons/rockford_hiver/pavement001a",
        ["sunseteasy_textures_hd/rockford/hiver_pavement001a_v3"] = "sunseteasy_saisons/rockford_hiver/pavement001a",
        ["sunseteasy_textures_hd/rockford/hiver_pavement001a_v4"] = "sunseteasy_saisons/rockford_hiver/pavement001a",
        ["sunseteasy_textures_hd/rockford/hiver_pavement001a_v5"] = "sunseteasy_saisons/rockford_hiver/pavement001a",
        ["sunseteasy_textures_hd/rockford/hiver_pavement001a_v6"] = "sunseteasy_saisons/rockford_hiver/pavement001a",
        ["sunseteasy_textures_hd/rockford/hiver_sidewalk2"] = "sunseteasy_saisons/rockford_hiver/sidewalk2",
        ["sunseteasy_textures_hd/rockford/hiver_sidewalk2_v2"] = "sunseteasy_saisons/rockford_hiver/sidewalk2",
        ["sunseteasy_textures_hd/rockford/hiver_sidewalk2_v3"] = "sunseteasy_saisons/rockford_hiver/sidewalk2",
        ["sunseteasy_textures_hd/rockford/hiver_sidewalk2_v4"] = "sunseteasy_saisons/rockford_hiver/sidewalk2",
        ["sunseteasy_textures_hd/rockford/hiver_sidewalk2_v5"] = "sunseteasy_saisons/rockford_hiver/sidewalk2",
        ["sunseteasy_textures_hd/rockford/hiver_sidewalk2_v6"] = "sunseteasy_saisons/rockford_hiver/sidewalk2",
        ["sunseteasy_textures_hd/rockford/hiver_urban_sidewalk_02a"] = "sunseteasy_saisons/rockford_hiver/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/hiver_urban_sidewalk_02a_v2"] = "sunseteasy_saisons/rockford_hiver/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/hiver_urban_sidewalk_02a_v3"] = "sunseteasy_saisons/rockford_hiver/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/hiver_urban_sidewalk_02a_v4"] = "sunseteasy_saisons/rockford_hiver/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/hiver_urban_sidewalk_02a_v5"] = "sunseteasy_saisons/rockford_hiver/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/hiver_urban_sidewalk_02a_v6"] = "sunseteasy_saisons/rockford_hiver/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/milrock001"] = "nature/milrock001",
        ["sunseteasy_textures_hd/rockford/milrock001_v2"] = "nature/milrock001",
        ["sunseteasy_textures_hd/rockford/milrock001_v3"] = "nature/milrock001",
        ["sunseteasy_textures_hd/rockford/milrock001_v4"] = "nature/milrock001",
        ["sunseteasy_textures_hd/rockford/milrock001_v5"] = "nature/milrock001",
        ["sunseteasy_textures_hd/rockford/milrock001_v6"] = "nature/milrock001",
        ["sunseteasy_textures_hd/rockford/pavement001a"] = "cs_assault/pavement001a",
        ["sunseteasy_textures_hd/rockford/pavement001a_v2"] = "cs_assault/pavement001a",
        ["sunseteasy_textures_hd/rockford/pavement001a_v3"] = "cs_assault/pavement001a",
        ["sunseteasy_textures_hd/rockford/pavement001a_v4"] = "cs_assault/pavement001a",
        ["sunseteasy_textures_hd/rockford/pavement001a_v5"] = "cs_assault/pavement001a",
        ["sunseteasy_textures_hd/rockford/pavement001a_v6"] = "cs_assault/pavement001a",
        ["sunseteasy_textures_hd/rockford/r_dirt1"] = "nature/r_dirt1",
        ["sunseteasy_textures_hd/rockford/r_dirt1_v2"] = "nature/r_dirt1",
        ["sunseteasy_textures_hd/rockford/r_dirt1_v3"] = "nature/r_dirt1",
        ["sunseteasy_textures_hd/rockford/r_dirt1_v4"] = "nature/r_dirt1",
        ["sunseteasy_textures_hd/rockford/r_dirt1_v5"] = "nature/r_dirt1",
        ["sunseteasy_textures_hd/rockford/r_dirt1_v6"] = "nature/r_dirt1",
        ["sunseteasy_textures_hd/rockford/road03_1"] = "ocrp/urban/road03-1",
        ["sunseteasy_textures_hd/rockford/road03_1_v2"] = "ocrp/urban/road03-1",
        ["sunseteasy_textures_hd/rockford/road03_1_v3"] = "ocrp/urban/road03-1",
        ["sunseteasy_textures_hd/rockford/road03_1_v4"] = "ocrp/urban/road03-1",
        ["sunseteasy_textures_hd/rockford/road03_1_v5"] = "ocrp/urban/road03-1",
        ["sunseteasy_textures_hd/rockford/road03_1_v6"] = "ocrp/urban/road03-1",
        ["sunseteasy_textures_hd/rockford/road03_2"] = "ocrp/urban/road03-2",
        ["sunseteasy_textures_hd/rockford/road03_2_v2"] = "ocrp/urban/road03-2",
        ["sunseteasy_textures_hd/rockford/road03_2_v3"] = "ocrp/urban/road03-2",
        ["sunseteasy_textures_hd/rockford/road03_2_v4"] = "ocrp/urban/road03-2",
        ["sunseteasy_textures_hd/rockford/road03_2_v5"] = "ocrp/urban/road03-2",
        ["sunseteasy_textures_hd/rockford/road03_2_v6"] = "ocrp/urban/road03-2",
        ["sunseteasy_textures_hd/rockford/road03_3"] = "ocrp/urban/road03-3",
        ["sunseteasy_textures_hd/rockford/road03_3_v2"] = "ocrp/urban/road03-3",
        ["sunseteasy_textures_hd/rockford/road03_3_v3"] = "ocrp/urban/road03-3",
        ["sunseteasy_textures_hd/rockford/road03_3_v4"] = "ocrp/urban/road03-3",
        ["sunseteasy_textures_hd/rockford/road03_3_v5"] = "ocrp/urban/road03-3",
        ["sunseteasy_textures_hd/rockford/road03_3_v6"] = "ocrp/urban/road03-3",
        ["sunseteasy_textures_hd/rockford/road04a"] = "ocrp/urban/road04a",
        ["sunseteasy_textures_hd/rockford/road04a_v2"] = "ocrp/urban/road04a",
        ["sunseteasy_textures_hd/rockford/road04a_v3"] = "ocrp/urban/road04a",
        ["sunseteasy_textures_hd/rockford/road04a_v4"] = "ocrp/urban/road04a",
        ["sunseteasy_textures_hd/rockford/road04a_v5"] = "ocrp/urban/road04a",
        ["sunseteasy_textures_hd/rockford/road04a_v6"] = "ocrp/urban/road04a",
        ["sunseteasy_textures_hd/rockford/road04b"] = "ocrp/urban/road04b",
        ["sunseteasy_textures_hd/rockford/road04b_v2"] = "ocrp/urban/road04b",
        ["sunseteasy_textures_hd/rockford/road04b_v3"] = "ocrp/urban/road04b",
        ["sunseteasy_textures_hd/rockford/road04b_v4"] = "ocrp/urban/road04b",
        ["sunseteasy_textures_hd/rockford/road04b_v5"] = "ocrp/urban/road04b",
        ["sunseteasy_textures_hd/rockford/road04b_v6"] = "ocrp/urban/road04b",
        ["sunseteasy_textures_hd/rockford/road04c"] = "ocrp/urban/road04c",
        ["sunseteasy_textures_hd/rockford/road04c_v2"] = "ocrp/urban/road04c",
        ["sunseteasy_textures_hd/rockford/road04c_v3"] = "ocrp/urban/road04c",
        ["sunseteasy_textures_hd/rockford/road04c_v4"] = "ocrp/urban/road04c",
        ["sunseteasy_textures_hd/rockford/road04c_v5"] = "ocrp/urban/road04c",
        ["sunseteasy_textures_hd/rockford/road04c_v6"] = "ocrp/urban/road04c",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay"] = "concrete/roadcrosswalk_overlay",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_2"] = "concrete/roadcrosswalk_overlay_2",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_2_v2"] = "concrete/roadcrosswalk_overlay_2",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_2_v3"] = "concrete/roadcrosswalk_overlay_2",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_2_v4"] = "concrete/roadcrosswalk_overlay_2",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_2_v5"] = "concrete/roadcrosswalk_overlay_2",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_2_v6"] = "concrete/roadcrosswalk_overlay_2",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_v2"] = "concrete/roadcrosswalk_overlay",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_v3"] = "concrete/roadcrosswalk_overlay",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_v4"] = "concrete/roadcrosswalk_overlay",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_v5"] = "concrete/roadcrosswalk_overlay",
        ["sunseteasy_textures_hd/rockford/roadcrosswalk_overlay_v6"] = "concrete/roadcrosswalk_overlay",
        ["sunseteasy_textures_hd/rockford/sidewalk2"] = "ocrp/urban/sidewalk2",
        ["sunseteasy_textures_hd/rockford/sidewalk2_v2"] = "ocrp/urban/sidewalk2",
        ["sunseteasy_textures_hd/rockford/sidewalk2_v3"] = "ocrp/urban/sidewalk2",
        ["sunseteasy_textures_hd/rockford/sidewalk2_v4"] = "ocrp/urban/sidewalk2",
        ["sunseteasy_textures_hd/rockford/sidewalk2_v5"] = "ocrp/urban/sidewalk2",
        ["sunseteasy_textures_hd/rockford/sidewalk2_v6"] = "ocrp/urban/sidewalk2",
        ["sunseteasy_textures_hd/rockford/urban_sidewalk_02a"] = "concrete/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/urban_sidewalk_02a_v2"] = "concrete/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/urban_sidewalk_02a_v3"] = "concrete/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/urban_sidewalk_02a_v4"] = "concrete/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/urban_sidewalk_02a_v5"] = "concrete/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/urban_sidewalk_02a_v6"] = "concrete/urban_sidewalk_02a",
        ["sunseteasy_textures_hd/rockford/westernwhite"] = "realworldtextures/walls/westernwhite",
        ["sunseteasy_textures_hd/rockford/westernwhite_v2"] = "realworldtextures/walls/westernwhite",
        ["sunseteasy_textures_hd/rockford/westernwhite_v3"] = "realworldtextures/walls/westernwhite",
        ["sunseteasy_textures_hd/rockford/westernwhite_v4"] = "realworldtextures/walls/westernwhite",
        ["sunseteasy_textures_hd/rockford/westernwhite_v5"] = "realworldtextures/walls/westernwhite",
        ["sunseteasy_textures_hd/rockford/westernwhite_v6"] = "realworldtextures/walls/westernwhite",
    },
    -- materiaux (monde et patchs de cubemap) qui utilisent ces textures
    materiaux = {
        "ajacks/ajacks_grass01",
        "brick/brick_floor_01",
        "concrete/concretefloor015a",
        "concrete/roadcrosswalk_overlay",
        "concrete/roadcrosswalk_overlay_2",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-14070_2656_456",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-14444_2652_464",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-1919_6177_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-2561_4970_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-277_1021_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-288_2937_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-323_5033_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-4345_-2326_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-5124_-3333_48",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-558_-6262_136",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-5976_-3236_48",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-6657_4958_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-6710_-4143_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-7410_3755_80",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-756_-5414_136",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-7979_4378_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-8000_5009_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-8589_3760_80",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-9001_-6589_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-9266_4963_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_1018_6024_646",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_2317_5959_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_447_3964_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_827_3945_616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-10952_-4302_-168",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-1120_-6978_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-11784_5106_773",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-13062_2955_454",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-13212_-622_234",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-1362_-4872_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-14070_2656_456",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-14444_2652_464",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-1639_-5767_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-1919_6177_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-2405_-2336_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-2416_-6813_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-2437_-5159_71",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-2561_4970_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-288_2937_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-3257_-5256_216",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-3536_-5103_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-3938_-1607_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-492_427_4952",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-5004_-3276_312",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-5111_-4121_48",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-5566_-5308_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-558_-6262_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-6710_-4143_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-756_-5414_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-7891_-2374_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-7979_4378_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8004_-1493_48",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8008_6528_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8033_-5783_40",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8255_-3155_80",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8340_-805_48",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-8473_1595_80",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-9209_1733_72",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_-9720_-4120_869",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_10553_2228_1640",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_1068_-6928_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_11119_7305_1640",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_12339_6480_1608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_1443_-4978_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_1762_8567_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_2317_5959_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_259_-4849_136",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_447_3964_608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_540_1895_616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_7223_6160_1608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_7589_906_1616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_8237_5259_1616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_8307_7220_1640",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_8493_2211_1608",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_8633_1002_1616",
        "maps/rp_rockford_v2b/cs_assault/pavement001a_9964_3562_1608",
        "maps/rp_rockford_v2b/statua/nature/rockfordgrass1_noprop_wvt_patch",
        "maps/rp_rockford_v2b/statua/nature/rockfordgrass1_wvt_patch",
        "models/ocrp/3dsky/brick_1_05",
        "models/ocrp/3dsky/gravelfloor002a",
        "models/ocrp/3dsky/ground_grass03",
        "models/ocrp/3dsky/r_dirt1",
        "models/ocrp/3dsky/road03-1",
        "models/ocrp/3dsky/road03-2",
        "models/ocrp/3dsky/road04a",
        "models/ocrp/3dsky/urban_sidewalk_02a",
        "models/ocrp/3dsky/westernwhite",
        "models/ocrp/tacobell/gravelfloor002a",
        "models/ocrp/tacobell/urban_sidewalk_02a",
        "models/ocrp/tacobell/westernwhite",
        "nature/gravelfloor002a",
        "nature/ground_grass03",
        "nature/milrock001",
        "nature/r_dirt1",
        "ocrp/urban/road03-1",
        "ocrp/urban/road03-2",
        "ocrp/urban/road03-3",
        "ocrp/urban/road04a",
        "ocrp/urban/road04b",
        "ocrp/urban/road04c",
        "ocrp/urban/sidewalk2",
        "realworldtextures/newer/1/brick_1_05",
        "realworldtextures/walls/westernwhite",
        "statua/nature/blendgrasssand01",
        "statua/nature/rockfordgrass1",
        "statua/nature/rockfordgrass1_noprop",
    },
    -- passages pietons dessines au sol : texture d'une bande, puis { ax, ay, az, bx, by, bz, largeur }
    passage = "sunseteasy_textures_hd/rockford/passage_v1",
    passages = {
        { -5312, -7104, 0, -4544, -7104, 0, 128 },
        { -3600, -6528, 0, -2752, -6528, 0, 128 },
        { -7040, -6464, 0, -7040, -5312, 0, 128 },
        { -5400, -2048, 0, -2752, -2048, 0, 128 },
    },
    -- bordure beton le long du contour des trottoirs (bordures.py) : texture, puis lignes { x, y, z, x, y, z... },
    -- le trottoir a gauche du sens de parcours ; une ligne fermee repete son premier point a la fin
    bordure = "sunseteasy_textures_hd/rockford/bordure_v1",
    bordures = {
        { -8800.0, -160.0, 8, -9024, -480.0, 8, -9024, -1984, 8, -9020, -2017.0, 8, -9007.0, -2048.0, 8, -8987.0, -2075, 8, -8960.0, -2095.0, 8, -8929.0, -2108.0, 8, -8896, -2112.0, 8, -8128, -2112, 8, -8128, -1984, 8, -8896, -1984, 8, -8896, -512.0, 8, -8672, -192, 8, -8672, 1840, 8, -8800, 1840, 8, -8800.0, -160.0, 8 },
        { -6976.0, -1984, 8, -7872, -1984, 8, -7872, -2112, 8, -7104, -2112, 8, -7071.0, -2108, 8, -7040.0, -2095.0, 8, -7013.0, -2075.0, 8, -6993.0, -2048.0, 8, -6980.0, -2017.0, 8, -6976.0, -1984, 8 },
        { -10768, -1984, 8, -11264, -1984, 8, -11264, -2112, 8, -9600, -2112, 8, -9567.0, -2108, 8, -9536.0, -2095.0, 8, -9509.0, -2075, 8, -9489.0, -2048.0, 8, -9476, -2017.0, 8, -9472, -1984, 8, -9472, 1152, 8, -9584, 1152, 8, -9584, 1104, 8, -9600, 1104, 8, -9600, -1984, 8, -10768, -1984, 8 },
        { -5840, -1984, 8, -6336, -1984, 8, -6336, 4736, 8, -6369.0, 4732, 8, -6400.0, 4719, 8, -6427, 4699, 8, -6447.0, 4672.0, 8, -6460.0, 4641.0, 8, -6464.0, 4608, 8, -6464.0, -1984.0, 8, -6460.0, -2017.0, 8, -6447.0, -2048.0, 8, -6427, -2075.0, 8, -6400.0, -2095.0, 8, -6369.0, -2108.0, 8, -6336, -2112, 8, -5312, -2112, 8, -5312, -1984, 8, -5840, -1984, 8 },
        { -9600, -7168, 8, -9600, -7024, 8, -9244, -7024, 8, -9244, -7168, 8, -9600, -7168, 8 },
        { -9600, -3840, 8, -9600, -5504, 8, -10496, -5504, 8, -10496, -7168, 8, -10368, -7168, 8, -10368, -8064, 8, -7888, -8064, 8, -7888, -7664, 8, -6400, -7664, 8, -6400, -7168, 8, -5312, -7168, 8, -5312, -7040, 8, -8384, -7040, 8, -8596.0, -7020, 8, -8800.0, -6958.0, 8, -8988.0, -6856.0, 8, -9154.0, -6722.0, 8, -9288, -6556, 8, -9390.0, -6368.0, 8, -9452.0, -6164.0, 8, -9472.0, -5952, 8, -9472, -3840, 8, -9600, -3840, 8 },
        { -9600, -3248, 8, -9600, -3456, 8, -9472, -3456, 8, -9472.0, -2752, 8, -9476.0, -2719.0, 8, -9489.0, -2688.0, 8, -9509.0, -2661.0, 8, -9536.0, -2641.0, 8, -9567.0, -2628.0, 8, -9600, -2624.0, 8, -11264, -2624, 8, -11264, -2752, 8, -9600, -2752, 8, -9600, -3248, 8 },
        { -4736, -6000, 8, -4736, -6016, 8, -5120, -6016, 8, -5120, -6000, 8, -5312, -6000, 8, -5312, -6016, 8, -5504, -6016, 8, -5504, -6464, 8, -6336, -6464, 8, -6336, -3328, 8, -6208, -3328, 8, -6208, -3200, 8, -6336, -3200, 8, -6336, -2752, 8, -5760, -2752, 8, -5760, -2848, 8, -4480, -2848, 8, -4480, -2752, 8, -3008, -2752, 8, -2752, -3008, 8, -2752, -6464, 8, -3200.0, -6464, 8, -3225.5, -6464, 0, -3225.5, -6592, 0, -3200.0, -6592, 8, -2752, -6592, 8, -2719.0, -6588.0, 8, -2688.0, -6575.0, 8, -2661.0, -6555.0, 8, -2641.0, -6528.0, 8, -2628.0, -6497.0, 8, -2624.0, -6464, 8, -2624.0, -2752, 8, -2628.0, -2719.0, 8, -2641.0, -2688.0, 8, -2661.0, -2661.0, 8, -2688.0, -2641.0, 8, -2719.0, -2628.0, 8, -2752, -2624.0, 8, -4256.0, -2624, 8, -4448.0, -2624, 0, -5792.0, -2624, 0, -5984.0, -2624, 8, -6336, -2624, 8, -6369.0, -2628, 8, -6400.0, -2641.0, 8, -6427, -2661.0, 8, -6447.0, -2688.0, 8, -6460.0, -2719.0, 8, -6464.0, -2752, 8, -6464, -4352.0, 8, -6464, -4416, 0, -6464, -4800, 0, -6464, -4864, 8, -6464.0, -6464, 8, -6460.0, -6497.0, 8, -6447.0, -6528.0, 8, -6427.0, -6555.0, 8, -6400.0, -6575.0, 8, -6369.0, -6588.0, 8, -6336, -6592, 8, -3584.0, -6592, 8, -3456.0, -6592, -32, -3456.0, -6464, -32, -3584.0, -6464, 8, -3776, -6464, 8, -3776, -6016, 8, -3968, -6016, 8, -3968, -6000, 8, -4160, -6000, 8, -4160, -6016, 8, -4544, -6016, 8, -4544, -6000, 8, -4736, -6000, 8 },
        { -4544, -7040, 8, -4544, -7168, 8, -2624.0, -7168, 8, -2628.0, -7135.0, 8, -2641.0, -7104, 8, -2661.0, -7077.0, 8, -2688.0, -7057.0, 8, -2719.0, -7044.0, 8, -2752, -7040.0, 8, -4544, -7040, 8 },
        { -8896, 4608, 8, -8192, 4608, 8, -8096, 4608, -32, -8096, 4736, -32, -8192, 4736, 8, -8896, 4736, 8, -8929.0, 4732, 8, -8960.0, 4719, 8, -8987.0, 4699, 8, -9007.0, 4672.0, 8, -9020.0, 4641.0, 8, -9024.0, 4608, 8, -9024, 2048, 8, -8896, 2048, 8, -8896, 4608, 8 },
        { -7680.0, 4608, 8, -7104, 4608, 8, -7104, 2048, 8, -6976, 2048, 8, -6976.0, 4608, 8, -6980.0, 4641, 8, -6993.0, 4672, 8, -7013, 4699, 8, -7040.0, 4719.0, 8, -7071.0, 4732, 8, -7104, 4736, 8, -7680.0, 4736, 8, -7776, 4736, -32, -7776, 4608, -32, -7680.0, 4608, 8 },
        { -8896, -5050, 8, -8896.0, -4560.0, 8, -8672.0, -4240, 8, -8672, -2752, 8, -7264, -2752, 8, -7264.0, -4304.0, 8, -7104, -4608, 8, -7104, -6136, 8, -7080, -6136, 8, -7080, -6144, 8, -6976, -6144, 8, -6976.0, -4576, 8, -7136.0, -4288, 8, -7136, -2976, 8, -7008, -2745.5, 8, -7008, -2720.0, 8, -7072.0, -2656.0, 8, -7136.0, -2624, 8, -8864, -2624, 8, -8928, -2656.0, 8, -8992, -2720.0, 8, -8992, -2752.0, 8, -8800, -2944, 8, -8800.0, -4208.0, 8, -9024, -4528, 8, -9024.0, -5952, 8, -9012, -6076.0, 8, -8976, -6196, 8, -8916.0, -6308, 8, -8836.0, -6404, 8, -8740, -6484.0, 8, -8628.0, -6544, 8, -8508.0, -6580, 8, -8384, -6592, 8, -7104, -6592.0, 8, -7071.0, -6588.0, 8, -7040.0, -6575.0, 8, -7013.0, -6555.0, 8, -6993.0, -6528.0, 8, -6980.0, -6497.0, 8, -6976, -6464, 8, -6976, -6400, 8, -7104, -6400, 8, -7104, -6464, 8, -8384, -6464, 8, -8484.0, -6454, 8, -8580.0, -6426, 8, -8668.0, -6378.0, 8, -8746.0, -6314.0, 8, -8810.0, -6236.0, 8, -8858.0, -6148, 8, -8886, -6052.0, 8, -8888.0, -6052.5, 8, -8886, -6052.0, 8, -8893.5, -5976, 8, -8920, -5976, 8, -8920, -5944, 8, -8896, -5944, 8, -8896, -5050, 8 },
        { -6912.0, 5376, 8, -9024, 5376, 8, -9020, 5343, 8, -9007.0, 5312, 8, -8987.0, 5285, 8, -8960.0, 5265.0, 8, -8929.0, 5252, 8, -8896, 5248, 8, -7040, 5248, 8, -7007.0, 5252, 8, -6976.0, 5265, 8, -6949.0, 5285, 8, -6929.0, 5312.0, 8, -6916.0, 5343.0, 8, -6912.0, 5376, 8 },
        { -2048, -2752, 8, -1920, -2752, 8, -1792, -2752, 20, -896, -2720, 220, -768, -2720.0, 232, -450.0, -2656.0, 232, -180.0, -2476.0, 232, 0, -2206.0, 232, 64, -1888, 232, 64, -1760, 240, 64, 128, 536, 64, 256, 544.0, 64, 576, 544, 31, 572, 544, 0.0, 559.0, 544, -27.0, 539.0, 544, -47.0, 512.0, 544, -60.0, 481.0, 544, -64, 448, 544, -64, 256, 544, -64, 128, 536, -64, -1760, 240, -64, -1888, 232, -118.0, -2158.0, 232, -270.0, -2386.0, 232, -498.0, -2538.0, 232, -768, -2592, 232, -896, -2592, 220, -1792, -2624, 20, -1920, -2624, 8, -2048, -2624.0, 8, -2081.0, -2628.0, 8, -2112.0, -2641.0, 8, -2139, -2661.0, 8, -2159.0, -2688.0, 8, -2172.0, -2719.0, 8, -2176.0, -2752, 8, -2176, -4480, 8, -2048, -4480, 8, -2048, -2752, 8 },
        { -7104, -4608, 8, -7080.0, -4602.0, 8, -7104, -4608, 8 },
        { -8920.0, -6058.5, 8, -9012, -6076.0, 8, -8920, -6058.5, 8 },
        { -384, -5664, 64, -512, -5664, 64, -1024, -5664, 0, -1024, -6048, 0, -512, -6048, 64, -384, -6048, 64, -384, -5664, 64 },
        { -8064, 6144, 64, -8064, 6016, 64, -7808, 6016, 64, -7808, 6144, 64, -8064, 6144, 64 },
        { -64, 3328, 544, -64, 2960, 544, 64, 2960, 544, 64, 3328, 544, -64, 3328, 544 },
        { -64, 4608, 544, -64, 4352, 544, 64, 4352, 544, 64, 4608, 544, 256, 4608, 544, 256, 4736, 544, 64, 4736, 544, -64, 4608, 544 },
        { 2240, 1664, 544, 2240, 1536, 544, 2416, 1536, 544, 2416, 1280, 544, 2608, 1280, 544, 2608, 4224, 544, 2416, 4224, 544, 2416, 3968, 544, 2240, 3968, 544, 2240, 3840, 544, 2416, 3840, 544, 2416, 3584, 544, 2240, 3584, 544, 2240, 3456, 544, 2416, 3456, 544, 2416, 3200, 544, 2240, 3200, 544, 2240, 3072, 544, 2416, 3072, 544, 2416, 2816, 544, 2240, 2816, 544, 2240, 2688, 544, 2416, 2688, 544, 2416, 2432, 544, 2240, 2432, 544, 2240, 2304, 544, 2416, 2304, 544, 2416, 2048, 544, 2240, 2048, 544, 2240, 1920, 544, 2416, 1920, 544, 2416, 1664, 544, 2240, 1664, 544 },
        { -2816.0, 1664, 544, -2880, 1664, 544, -2858, 1440, 544, -2792, 1224, 544, -2686.0, 1024, 544, -2542.0, 850, 544, -2368.0, 706, 544, -2168.0, 600, 544, -1952.0, 534, 544, -1728, 512, 544, -512, 512, 544, -576.0, 576, 544, -1728, 576, 544, -1940.0, 596, 544, -2144.0, 658, 544, -2332, 760, 544, -2498.0, 894, 544, -2632.0, 1060, 544, -2734, 1248, 544, -2796, 1452, 544, -2816.0, 1664, 544 },
        { -640, 2816, 544, -960, 2816, 544, -960, 2176, 544, -640, 2176, 544, -640, 1152, 544, -1728, 1152, 544, -1828.0, 1162, 544, -1924.0, 1190, 544, -2012.0, 1238, 544, -2090.0, 1302, 544, -2154.0, 1380, 544, -2202.0, 1468, 544, -2230.0, 1564, 544, -2240, 1664, 544, -2240, 3072, 544, -2368, 3072, 544, -2368, 1664, 544, -2356.0, 1540, 544, -2320.0, 1420, 544, -2260.0, 1308, 544, -2180, 1212, 544, -2084.0, 1132, 544, -1972, 1072, 544, -1852.0, 1036, 544, -1728, 1024, 544, -640, 1024, 544, -607.0, 1028, 544, -576.0, 1041, 544, -549.0, 1061, 544, -529.0, 1088.0, 544, -516.0, 1119.0, 544, -512.0, 1152, 544, -512, 3072, 544, -640, 3072, 544, -640, 2816, 544 },
        { 576, 3584, 544, 1088, 3584, 544, 1088, 3648, 544, 640, 3648, 544, 640, 4224, 544, 1088, 4224, 544, 1088, 4288, 544, 576, 4288, 544, 576, 3584, 544 },
        { -640, 3456, 544, -512, 3456, 544, -512.0, 4608, 544, -516, 4641, 544, -529.0, 4672, 544, -549.0, 4699, 544, -576.0, 4719.0, 544, -607.0, 4732, 544, -640, 4736, 544, -704, 4672, 544, -704, 4544, 544, -640, 4608, 544, -640, 3456, 544 },
        { -2368, 3456, 544, -2240, 3456, 544, -2240, 4608, 544, -2176, 4544, 544, -2176, 4672, 544, -2240, 4736, 544, -2273.0, 4732, 544, -2304, 4719.0, 544, -2331, 4699, 544, -2351.0, 4672, 544, -2364, 4641, 544, -2368, 4608, 544, -2368, 3456, 544 },
        { -2273.0, 7428, 544, -2240, 7424, 544, 1344, 7424, 544, 1344, 9984, 544, 1216, 9984, 544, 1216, 7552, 544, -448, 7552, 544, -448, 8512, 544, -576, 8512, 544, -576, 7552, 544, -2240, 7552, 544, -2240, 10240, 544, -2368, 10240, 544, -2368, 7552, 544, -2364.0, 7519.0, 544, -2351.0, 7488.0, 544, -2331.0, 7461.0, 544, -2304.0, 7441.0, 544, -2273.0, 7428, 544 },
        { -1360, 4224, 544, -1024, 4224, 544, -960, 4288, 544, -960, 4416, 544, -1024, 4352, 544, -1856, 4352, 544, -1920, 4416, 544, -1920, 4288, 544, -1856, 4224, 544, -1360, 4224, 544 },
        { -1152, 4736, 544, -1728, 4736, 544, -1600, 4608, 544, -1280.0, 4608, 544, -1152, 4736, 544 },
        { 1176, 4736, 544, 640, 4736, 544, 640, 4608, 544, 1176, 4608, 544, 1176, 4736, 544 },
        { 1888, 5696, 574, 1888, 5952, 574, 1888, 5760, 536, 2016, 5760, 536, 2016, 5952, 574, 2016, 6144, 574, 2016, 6336, 536, 1888, 6336, 536, 1888, 6144, 574, 1888, 6416, 574, 1760, 6416, 574, 1760, 5696, 574, 1888, 5696, 574 },
        { -14720, 2368, 392, -14720, 2304, 392, -14208.0, 2304, 392, -14208, 3008, 392, -14720, 3008, 392, -14720, 2944, 392, -14272, 2944, 392, -14272, 2368, 392, -14720, 2368, 392 },
        { 256, 8512, 552, 256, 8448, 552, 512, 8448, 552, 512, 8512, 552, 256, 8512, 552 },
        { -1536, 8960, 552, -1536, 8896, 552, -1280, 8896, 552, -1280, 8960, 552, -1536, 8960, 552 },
        { 10240, 2688, 1544, 10182, 2394, 1544, 10016, 2144, 1544, 9766, 1978, 1544, 9472, 1920, 1544, 8096, 1920, 1544, 8096, 1792, 1544, 9472.0, 1792, 1544, 9814, 1860, 1544, 10106, 2054, 1544, 10300, 2346, 1544, 10368, 2688, 1544, 10368, 2752, 1544, 10240, 2752, 1544, 10240, 2688, 1544 },
        { 7552, 2688, 1544, 9664, 2688, 1544, 9664, 4224, 1544, 9664, 4288, 1536, 9536, 4288, 1536, 9536, 4224, 1544, 7680, 4224, 1544, 7680, 4288, 1536, 7552, 4288, 1536, 7552, 4224, 1544, 7552, 2688, 1544 },
        { 10240, 3504, 1544, 10240, 3008, 1544, 10368, 3008, 1544, 10368, 4928, 1544, 10240, 4928, 1544, 10176, 4928, 1536, 10176, 4800, 1536, 10240, 4800, 1544, 10240, 3504, 1544 },
        { 11144, 5504, 1544, 10952, 5696, 1544, 11008, 5792, 1544, 11104, 5888, 1544, 11264, 6016, 1544, 11328, 6144, 1544, 11328, 6272, 1536, 10816, 6272, 1536, 10816, 6144.0, 1544, 10752, 6016, 1544, 10592, 5888, 1544, 10496, 5792, 1544, 10440, 5696, 1544, 10440, 5504, 1544, 10952, 5504, 1544, 10952, 5488, 1544, 11144, 5488, 1544, 11144, 5504, 1544 },
        { 8080, 5512, 1544, 8080, 5736, 1544, 8072, 5736, 1544, 8072, 5744, 1544, 8064, 5744, 1544, 7872, 5512, 1544, 8080, 5512, 1544 },
        { 7552, 5512, 1544, 7680, 5512, 1544, 7680, 7552, 1544, 7552, 7552, 1544, 7552, 5512, 1544 },
        { 11264, 6912, 1544, 10816, 6912, 1544, 10566, 6888, 1544, 10326, 6814, 1544, 10104, 6696, 1544, 9910, 6538, 1544, 9752, 6344, 1544, 9634, 6122, 1544, 9560, 5882, 1544, 9536, 5632, 1544, 9536, 4928, 1544, 7680, 4928, 1544, 7680, 4992, 1544, 7552, 4992, 1544, 7552, 4800, 1544, 7552, 4736, 1536, 7680, 4736, 1536, 7680, 4800, 1544, 9536, 4800, 1544, 9536, 4736, 1536, 9664, 4736, 1536, 9664, 4800, 1544, 9728, 4800, 1536, 9728, 4928, 1536, 9664, 4928, 1544, 9664, 5632, 1544, 9686, 5856, 1544, 9752, 6072, 1544, 9858, 6272, 1544, 10002, 6446, 1544, 10176, 6590, 1544, 10376, 6696, 1544, 10592, 6762, 1544, 10816, 6784, 1544, 11264, 6784, 1544, 11264, 6912, 1544 },
        { 7552, 8192, 1544, 7552, 7808, 1544, 7680, 7808, 1544, 7680, 8192, 1544, 7552, 8192, 1544 },
        { 7680, 3728, 1544, 7680, 4096, 1544, 9536, 4096, 1544, 9536, 2816, 1544, 7680, 2816, 1544, 7680, 3728, 1544 },
        { -8192, -13248, 32, -8192, -13632, 144, -8128, -13632, 144, -8128, -13248, 32, -8192, -13248, 32 },
        { -118, 414, 4958.0, -118, 406, 4958.0, -98.0, 410, 4958.0, -81.5, 421.0, 4958.0, -70.0, 438.0, 4958.0, -66, 458, 4958.0, -66, 466, 4958.5, -66, 584, 4977.0, -66, 592, 4977.5, -66, 604, 4977.5, -74, 604, 4977.5, -74, 592, 4977.5, -74, 584, 4977.0, -74, 466, 4958.5, -74.0, 458, 4958.0, -77.5, 441.0, 4958.0, -87.0, 427.0, 4958.0, -101.0, 417.5, 4958.0, -118, 414, 4958.0 },
        { -126, 414, 4957.0, -182, 412, 4944.5, -190.0, 412, 4944.0, -199.5, 412, 4944.0, -202.0, 411.0, 4944.0, -203.5, 409.5, 4944.0, -205.5, 407.0, 4944.0, -206.0, 404, 4944.0, -190, 404, 4944.0, -182, 404, 4944.5, -126, 406, 4957.0, -126, 414, 4957.0 },
        { 10952, 5488, 1552, 10952, 5472, 1552, 11144, 5472, 1552, 11144, 5488, 1552, 10952, 5488, 1552 },
        { 8080, 5512, 1552, 8096, 5512, 1552, 8096, 5744, 1552, 8088, 5744, 1552, 8088, 5736, 1552, 8080, 5736, 1552, 8080, 5512, 1552 },
        { -3277.0, -6464, -16, -3328.0, -6464, -32, -3328.0, -6592, -32, -3277.0, -6592, -16, -3277.0, -6464, -16 },
        { 10952, 5472, 1560, 10952, 5456, 1560, 11144, 5456, 1560, 11144, 5472, 1560, 10952, 5472, 1560 },
        { 8096, 5512, 1560, 8112, 5512, 1560, 8112, 5744, 1560, 8096, 5744, 1560, 8096, 5512, 1560 },
        { 10784, 2624, 1568, 10784, 2560, 1568, 10880, 2560, 1568, 10880, 2624, 1568, 10784, 2624, 1568 },
        { 10976, 2048, 1568, 10976, 1920, 1568, 11104, 1920, 1568, 11104, 2048, 1568, 10976, 2048, 1568 },
        { 10528, 2048, 1568, 10400, 2048, 1568, 10400, 1952, 1568, 10528, 1952, 1568, 10528, 2048, 1568 },
        { 10528, 1728, 1568, 10528, 1632, 1568, 10656, 1632, 1568, 10656, 1728, 1568, 10528, 1728, 1568 },
        { 10952, 5456, 1568, 10952, 5376, 1568, 11144, 5376, 1568, 11144, 5456, 1568, 10952, 5456, 1568 },
        { 8112, 5512, 1568, 8192, 5512, 1568, 8192, 5744, 1568, 8112, 5744, 1568, 8112, 5512, 1568 },
        { 11248.0, 6144.0, 1544, 11328, 6144, 1544, 11248, 6144, 1544 },
        { -1504, 5980, 544, -1504, 5312, 544, -1376, 5312, 544, -1376.0, 6208.0, 544, -1360.0, 6224.0, 544, -688, 6224, 544, -688, 6832, 544, -1360.0, 6832, 544, -1376.0, 6848, 544, -1504, 6848, 544, -1504, 5980, 544 },
    },
    -- materiaux dont on aplatit le relief et coupe reflets et grain de detail (memes paves partout)
    plat = "sunseteasy_textures_hd/rockford/relief_plat_v2",
    aplatir = {
        "brick/brick_floor_01",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-14070_2656_456",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-14444_2652_464",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-1919_6177_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-2561_4970_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-277_1021_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-288_2937_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-323_5033_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-4345_-2326_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-5124_-3333_48",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-558_-6262_136",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-5976_-3236_48",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-6657_4958_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-6710_-4143_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-7410_3755_80",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-756_-5414_136",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-7979_4378_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-8000_5009_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-8589_3760_80",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-9001_-6589_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_-9266_4963_72",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_1018_6024_646",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_2317_5959_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_447_3964_608",
        "maps/rp_rockford_v2b/concrete/urban_sidewalk_02a_827_3945_616",
        "models/ocrp/3dsky/urban_sidewalk_02a",
        "models/ocrp/tacobell/urban_sidewalk_02a",
    },
    -- memes reglages, mais relief en carte de normales : normale plate
    plat_n = "sunseteasy_textures_hd/rockford/normale_plate_v1",
    aplatir_n = {
        "models/ocrp/3dsky/gravelfloor002a",
        "models/ocrp/tacobell/gravelfloor002a",
        "nature/gravelfloor002a",
    },
    -- essai : texture d'origine (ou materiau aplati) -> groupe ; sunset_textures_hd_essai(_<groupe>) 0 pour revenir
    essai = {
        ["ajacks/ajacks_grass01"] = "herbe",
        ["nature/gravelfloor002a"] = "gravier",
        ["nature/ground_grass03"] = "herbe",
        ["nature/milrock001"] = "falaises",
        ["nature/r_dirt1"] = "herbe",
        ["realworldtextures/newer/1/brick_1_05"] = "murs",
        ["realworldtextures/walls/westernwhite"] = "murs",
        ["models/ocrp/3dsky/gravelfloor002a"] = "gravier",
        ["models/ocrp/tacobell/gravelfloor002a"] = "gravier",
        ["nature/gravelfloor002a"] = "gravier",
    },
}
]=])
A("addons/sunseteasy_textures_hd/lua/","sunseteasy_textures_hd/cl_textures_hd.lua",[=[
--[[
    SunsetEasyRP - Textures HD
    Client : remplacement des textures de la carte

    Pour chaque materiau liste dans cartes/<carte>.lua, la texture d'origine ($basetexture /
    $basetexture2) est remplacee en memoire par sa version plus nette, et remise a l'identique si
    le joueur coupe l'option (sunset_textures_hd 0).
    Une texture absente du jeu du joueur n'est jamais appliquee (pas de damier violet).

    Cohabitation avec sunseteasy_saisons : la saison pose ses textures d'hiver, on remplace
    ensuite celle qu'elle a posee par notre version (la table de la carte a donc deux sortes de
    cles : textures d'origine et textures d'hiver des saisons). Depuis le 13/12/2026 notre version
    d'hiver des trottoirs et du parking est la meme image que hors saison, sans neige (choix de
    Maxime) ; elle garde un fichier a part pour qu'on reconnaisse l'etat de la saison a son nom.
    Quand la saison rend la texture, on repasse. Pour que la saison reconnaisse nos textures, on
    les declare dans ses tables comme des synonymes de l'origine.

    Une texture dont l'aspect change est livree sous un nouveau nom (suffixe _v2, _v3...) : on garde
    donc la trace de tous nos noms deja poses pour savoir revenir a la texture de depart.

    Textures : aucun hook par image, on ne travaille qu'a l'arrivee du joueur et aux changements
    d'option. Les passages pietons et les bordures de trottoir (fin du fichier) ont chacun un hook
    de dessin, pose seulement s'il y a quelque chose a dessiner.
]]--

SunsetTexturesHD = SunsetTexturesHD or {}

local CLES = { "$basetexture", "$basetexture2" }
local cvActif = CreateClientConVar("sunset_textures_hd", "1", true, false, "Routes et trottoirs plus nets (0 = carte d'origine)", 0, 1)

-- Gardes d'un rechargement a chaud a l'autre (lua refresh) :
SunsetTexturesHD.Depart = SunsetTexturesHD.Depart or {}     -- [materiau][cle][nom] = ITexture qu'on a remplacee
SunsetTexturesHD.Inverse = SunsetTexturesHD.Inverse or {}   -- [une de nos textures, version actuelle ou ancienne] = texture de depart
local tDepart, tInverse = SunsetTexturesHD.Depart, SunsetTexturesHD.Inverse
local tPresent = {}     -- [texture de remplacement] = le fichier existe chez ce joueur

local function Normaliser(s)
    return string.lower(string.gsub(s or "", "\\", "/"))
end

local function Carte()
    return SunsetTexturesHD.Cartes and SunsetTexturesHD.Cartes[game.GetMap()]
end

-- Essai (herbe, terre, gravier, falaises, murs) : tout l'essai se coupe d'un coup, ou groupe par groupe ;
-- on revient alors a la version d'avant l'essai. Les groupes viennent du fichier de carte.
local cvEssai = CreateClientConVar("sunset_textures_hd_essai", "1", true, false, "Essai des textures du pack hors routes et trottoirs (0 = sans)", 0, 1)
local tCvGroupes = {}
do
    local tC = Carte()
    for _, sGroupe in pairs(tC and tC.essai or {}) do
        if not tCvGroupes[sGroupe] then
            tCvGroupes[sGroupe] = CreateClientConVar("sunset_textures_hd_essai_" .. sGroupe, "1", true, false, "Essai : " .. sGroupe .. " (0 = version d'avant)", 0, 1)
        end
    end
end

-- La texture (ou le materiau) peut-elle etre remplacee selon les reglages d'essai ?
local function EssaiOK(tCarte, sCle)
    local sGroupe = tCarte.essai and tCarte.essai[sCle]
    if not sGroupe then return true end
    local cv = tCvGroupes[sGroupe]
    return cvEssai:GetBool() and (not cv or cv:GetBool())
end

-- On ne retient que les fichiers trouves : un fichier arrive en cours de partie sera vu au passage suivant
local function Present(sTex)
    if tPresent[sTex] then return true end
    if file.Exists("materials/" .. sTex .. ".vtf", "GAME") then
        tPresent[sTex] = true
        return true
    end
    return false
end

-- Les tables de saison sont indexees par la texture d'origine : on y ajoute nos textures comme
-- synonymes, sinon la neige ne se poserait plus sur un trottoir deja remplace.
local function DeclarerAuxSaisons(tCarte)
    if not SunsetSaisons or not SunsetSaisons.Cartes then return end
    local tSaison = SunsetSaisons.Cartes[game.GetMap()]
    if not tSaison then return end
    for _, t in ipairs({ tSaison.textures, tSaison.hiver and tSaison.hiver.textures }) do
        for sOrigine, sHD in pairs(tCarte.textures) do
            if t[sOrigine] and not t[sHD] then t[sHD] = t[sOrigine] end
        end
    end
end

-- Relief, reflets et grain de detail de certains materiaux de trottoir (briques, dalles) : ils restaient sous nos
-- paves et les rendaient plus clairs et bosseles que les autres trottoirs. On les neutralise quand l'option est
-- active, et on rend les valeurs d'origine quand elle est coupee.
SunsetTexturesHD.Plats = SunsetTexturesHD.Plats or {}     -- [materiau] = { bump = ITexture, tint = Vector, detail = nombre }
local tPlats = SunsetTexturesHD.Plats
local VNUL

local function AplatirListe(tCarte, tListe, sPlat, bVoulu)
    if not tListe or not sPlat then return end
    local bPresent = bVoulu and Present(sPlat)
    VNUL = VNUL or Vector(0, 0, 0)
    for _, sNom in ipairs(tListe) do
        local mat = Material(sNom)
        if mat and not mat:IsError() then
            local t = tPlats[sNom]
            local bPlat = bPresent and EssaiOK(tCarte, sNom)
            if bPlat then
                if not t then
                    local tex = mat:GetTexture("$bumpmap")
                    t = { bump = (tex and not tex:IsError()) and tex or nil, tint = mat:GetVector("$envmaptint"), detail = mat:GetFloat("$detailblendfactor") }
                    tPlats[sNom] = t
                end
                if t.bump and Normaliser(t.bump:GetName()) ~= sPlat then mat:SetTexture("$bumpmap", sPlat) end
                if t.tint then mat:SetVector("$envmaptint", VNUL) end
                if t.detail then mat:SetFloat("$detailblendfactor", 0) end
            elseif t then
                if t.bump then mat:SetTexture("$bumpmap", t.bump) end
                if t.tint then mat:SetVector("$envmaptint", t.tint) end
                if t.detail then mat:SetFloat("$detailblendfactor", t.detail) end
                tPlats[sNom] = nil
            end
        end
    end
end

local function Aplatir(tCarte, bVoulu)
    -- un materiau aplati qui n'est plus dans les listes (mise a jour en direct) : on lui rend son relief
    local tListe = {}
    for _, s in ipairs(tCarte.aplatir or {}) do tListe[s] = true end
    for _, s in ipairs(tCarte.aplatir_n or {}) do tListe[s] = true end
    for sNom, t in pairs(tPlats) do
        if not tListe[sNom] then
            local mat = Material(sNom)
            if mat and not mat:IsError() then
                if t.bump then mat:SetTexture("$bumpmap", t.bump) end
                if t.tint then mat:SetVector("$envmaptint", t.tint) end
                if t.detail then mat:SetFloat("$detailblendfactor", t.detail) end
            end
            tPlats[sNom] = nil
        end
    end
    AplatirListe(tCarte, tCarte.aplatir, tCarte.plat, bVoulu)
    AplatirListe(tCarte, tCarte.aplatir_n, tCarte.plat_n, bVoulu)
end

local function MettreAJour()
    local tCarte = Carte()
    if not tCarte then return end
    for sDepart, sHD in pairs(tCarte.textures) do tInverse[sHD] = sDepart end
    for sAncien, sDepart in pairs(tCarte.anciens or {}) do
        if not tInverse[sAncien] then tInverse[sAncien] = sDepart end
    end
    DeclarerAuxSaisons(tCarte)

    local bVoulu = cvActif:GetBool()
    local iPoses, iRendus = 0, 0
    for _, sNom in ipairs(tCarte.materiaux) do
        local mat = Material(sNom)
        if mat and not mat:IsError() then
            for _, sCle in ipairs(CLES) do
                local tex = mat:GetTexture(sCle)
                if tex and not tex:IsError() then
                    local sActuelle = Normaliser(tex:GetName())
                    -- texture de depart : celle en place, ou celle qu'une de nos textures remplace
                    local sDepart = tInverse[sActuelle] or sActuelle
                    local sHD = tCarte.textures[sDepart]
                    if bVoulu and sHD and Present(sHD) and EssaiOK(tCarte, sDepart) then
                        if sActuelle ~= sHD then
                            if sActuelle == sDepart then    -- on memorise la vraie texture, pas une des notres
                                tDepart[sNom] = tDepart[sNom] or {}
                                tDepart[sNom][sCle] = tDepart[sNom][sCle] or {}
                                tDepart[sNom][sCle][sDepart] = tex
                            end
                            mat:SetTexture(sCle, sHD)
                            iPoses = iPoses + 1
                        end
                    elseif sActuelle ~= sDepart then
                        -- une de nos textures en place alors que l'option est coupee (ou que le
                        -- fichier n'existe plus) : on rend la texture de depart
                        local texDepart = tDepart[sNom] and tDepart[sNom][sCle] and tDepart[sNom][sCle][sDepart]
                        mat:SetTexture(sCle, texDepart or sDepart)
                        iRendus = iRendus + 1
                    end
                    -- sinon : deja la bonne, ou une texture qu'on ne remplace pas
                end
            end
        end
    end
    Aplatir(tCarte, bVoulu)
    if iPoses > 0 or iRendus > 0 then
        print(string.format("[Textures HD] %d texture(s) posee(s), %d rendue(s)", iPoses, iRendus))
    end
    return iPoses, iRendus
end

-- Plusieurs passages groupes : la saison applique ou rend ses textures de son cote, on repasse apres elle
local function Planifier(nDelai)
    timer.Create("SunsetTexturesHD:MAJ", nDelai or 0.5, 1, MettreAJour)
end

local PreparerPassages, PreparerBordures   -- definis plus bas

cvars.AddChangeCallback("sunset_textures_hd", function() MettreAJour() PreparerPassages() PreparerBordures() end, "SunsetTexturesHD")
cvars.AddChangeCallback("saisons_textures", function() Planifier(0.5) end, "SunsetTexturesHD")
cvars.AddChangeCallback("sunset_textures_hd_essai", function() MettreAJour() end, "SunsetTexturesHD")
for sGroupe in pairs(tCvGroupes) do
    cvars.AddChangeCallback("sunset_textures_hd_essai_" .. sGroupe, function() MettreAJour() end, "SunsetTexturesHD")
end
hook.Add("SunsetSaisons.Etat", "SunsetTexturesHD", function() Planifier(0.5) end)

hook.Add("InitPostEntity", "SunsetTexturesHD", function()
    MettreAJour()
    PreparerPassages()
    PreparerBordures()
    timer.Simple(20, MettreAJour)   -- apres le second passage des textures de saison (15 s)
end)

--[[------------------------------------------------------------------------------------------
    Passages pietons

    Bandes blanches dessinees au sol la ou le trottoir s'interrompt (entree d'un parking...).
    Chaque passage va d'un bout A a un bout B, donnes au milieu de sa largeur. Il est pose sur le
    sol par des traces, reduit tout seul aux parties basses (entre les bordures de trottoir, entre
    les jardinieres : une ligne peut donc donner plusieurs troncons) et eclaire comme le sol : lumiere lue a chaque sommet, meme formule que les tags.
    Un maillage fixe par passage, refait de temps en temps pour suivre la lumiere ; rien n'est
    calcule ni dessine tant que le joueur est loin.

    Passages de la carte : cartes/<carte>.lua (champs passage et passages).
    Passages poses par le joueur avec la commande sunset_passage : fichier
    data/sunset_textures_hd/passages_<carte>.json de son PC (lui seul les voit).
]]--

local PERIODE = 48          -- une bande + un vide, en unites (environ 90 cm)
local DISTANCE = 6000       -- au-dela, le passage n'est pas dessine
local RAFRAICHIR = 12       -- secondes entre deux lectures de la lumiere d'un passage proche
local cvPassages = CreateClientConVar("sunset_textures_hd_passages", "1", true, false, "Passages pietons ajoutes sur la carte (0 = sans)", 0, 1)

SunsetTexturesHD.PassagesActifs = SunsetTexturesHD.PassagesActifs or {}   -- garde pour detruire les maillages au lua refresh
local tAFaire = {}          -- passages demandes, pas encore poses sur le sol : { ax, ay, az, bx, by, bz, largeur }
local tPassages = {}        -- troncons poses : { pts, n, centre, mesh, lum }
local matPassage, sMatPassage, vHaut, vDecalage, mDecalage
local vPremierBout

local function FichierPassages()
    return "sunset_textures_hd/passages_" .. game.GetMap() .. ".json"
end

local function PassagesPerso()
    local s = file.Read(FichierPassages(), "DATA")
    local t = s and util.JSONToTable(s)
    return istable(t) and t or {}
end

-- lumiere lineaire -> ecran : x2 comme les lightmaps du moteur, puis gamma (comme sunseteasy_tags)
local function Canal(v)
    return math.Clamp((math.max(v, 0) * 2) ^ (1 / 2.2), 0.06, 1) * 255
end

-- SUNSET PERF 21/12/2026 (passages, bordures, congeres) : capture client du 21/12 : 0,45 ms par image et
-- 180 Ko/s a elles trois. Quatre choses changent, le dessin reste le meme :
--  - a chaque image, seuls les morceaux a portee sont regardes (liste refaite 4 fois par seconde ou quand la
--    camera a bouge de 256 unites) au lieu de tous ceux de la carte ;
--  - un morceau entierement derriere la camera n'est plus dessine ;
--  - la lumiere est toujours relue de temps en temps, mais le maillage n'est refait que si elle a change ;
--  - les points sont gardes en nombres : les congeres gardaient ~100 000 Vector en memoire toute la session,
--    que le ramasse-miettes devait reparcourir a chaque passage.
local LUM_ECART = 3        -- ecart de couleur (sur 255) a partir duquel un maillage est refait
local PROCHES_MARGE = 512
local vLum = Vector(0, 0, 0)

-- E : etat garde par l'appelant ({ liste = {}, nb = 0 }). Chaque morceau a cx, cy, cz (centre).
local function Proches(E, tTous, nPortee, ex, ey, ez, nMaintenant, nLiberer, fcLiberer)
    if E.tous == tTous and E.n == #tTous and nMaintenant < E.fin then
        local dx, dy, dz = ex - E.x, ey - E.y, ez - E.z
        if dx * dx + dy * dy + dz * dz < 65536 then return E.liste, E.nb end
    end
    E.tous, E.n, E.fin, E.x, E.y, E.z = tTous, #tTous, nMaintenant + 0.25, ex, ey, ez
    local nR2 = (nPortee + PROCHES_MARGE) ^ 2
    local nL2 = nLiberer and nLiberer * nLiberer
    local t, n = E.liste, 0
    for i = 1, #tTous do
        local tC = tTous[i]
        local dx, dy, dz = tC.cx - ex, tC.cy - ey, tC.cz - ez
        local d2 = dx * dx + dy * dy + dz * dz
        if d2 < nR2 then
            n = n + 1
            t[n] = tC
        elseif nL2 and tC.mesh and d2 > nL2 then
            fcLiberer(tC)
        end
    end
    for i = E.nb, n + 1, -1 do t[i] = nil end
    E.nb = n
    return t, n
end

-- Couleur lue 4 unites au-dessus d'un point
local function LumPoint(x, y, z)
    vLum:SetUnpacked(x, y, z + 4)
    local l = render.GetLightColor(vLum)
    return Canal(l.x), Canal(l.y), Canal(l.z)
end

-- Hauteur du sol : la carte seulement (ni barriere, ni porte, ni voiture)
local function SansEntite() return false end
local function Sol(x, y, zHaut)
    local tr = util.TraceLine({ start = Vector(x, y, zHaut), endpos = Vector(x, y, zHaut - 160), mask = MASK_SOLID_BRUSHONLY, filter = SansEntite })
    if tr.Hit and not tr.StartSolid then return tr.HitPos.z end
end

-- Pose un passage sur le sol. On suit son axe tous les 4 unites et on garde chaque troncon qui reste
-- au niveau le plus bas : les bouts qui montent sur le trottoir sont retires, et une ligne qui longe
-- tout le devant d'un parking donne un passage dans chaque ouverture (entre les jardinieres...).
-- Chaque troncon : grille de (n + 1) x 3 points.
local function Poser(d)
    local ax, ay, bx, by = d[1], d[2], d[4], d[5]
    local nLargeur = d[7] or 128
    local zHaut = math.max(d[3], d[6]) + 40
    local dx, dy = bx - ax, by - ay
    local nLong = math.sqrt(dx * dx + dy * dy)
    if nLong < 16 then return end
    dx, dy = dx / nLong, dy / nLong

    local tZ, zBas = {}, math.huge
    local iPas = math.floor(nLong / 4)
    for i = 0, iPas do
        local z = Sol(ax + dx * i * 4, ay + dy * i * 4, zHaut)
        tZ[i] = z
        if z and z < zBas then zBas = z end
    end
    if zBas == math.huge then return end

    local iCourant
    for i = 0, iPas + 1 do
        if i <= iPas and tZ[i] and tZ[i] <= zBas + 3 then
            iCourant = iCourant or i
        elseif iCourant then
            local t0, t1 = iCourant * 4, (i - 1) * 4
            iCourant = nil
            if t1 - t0 >= PERIODE then
                local n = math.max(1, math.floor((t1 - t0) / PERIODE + 0.5))
                local tPts = {}
                for k = 0, n do
                    tPts[k] = {}
                    local t = t0 + (t1 - t0) * k / n
                    for j = 0, 2 do
                        local s = (j - 1) * nLargeur * 0.5
                        local x, y = ax + dx * t - dy * s, ay + dy * t + dx * s
                        local z = Sol(x, y, zHaut)
                        if not z or z > zBas + 3 then z = zBas end
                        tPts[k][j] = Vector(x, y, z + 0.3)
                    end
                end
                tPassages[#tPassages + 1] = { pts = tPts, n = n,
                    cx = ax + dx * (t0 + t1) * 0.5, cy = ay + dy * (t0 + t1) * 0.5, cz = zBas,
                    rayon = math.sqrt((t1 - t0) ^ 2 + nLargeur ^ 2) * 0.5 + 32 }
            end
        end
    end
end

-- (Re)construit le maillage avec la lumiere du moment, si elle a change. A appeler pendant le rendu.
local tColLibre = {}
local function Construire(p)
    local tPts, n = p.pts, p.n
    local tCol, tAvant = tColLibre, p.col
    local bChange, k = not (p.mesh and tAvant), 0
    for i = 0, n do
        for j = 0, 2 do
            local v = tPts[i][j]
            local cr, cg, cb = LumPoint(v.x, v.y, v.z)
            if not bChange and (math.abs(cr - tAvant[k + 1]) > LUM_ECART or math.abs(cg - tAvant[k + 2]) > LUM_ECART
                or math.abs(cb - tAvant[k + 3]) > LUM_ECART) then bChange = true end
            tCol[k + 1], tCol[k + 2], tCol[k + 3] = cr, cg, cb
            k = k + 3
        end
    end
    if not bChange then return end
    tColLibre = tAvant or {}
    p.col = tCol

    if p.mesh then p.mesh:Destroy() p.mesh = nil end
    local function Sommet(i, j)
        local o = (i * 3 + j) * 3
        mesh.Position(tPts[i][j])
        mesh.TexCoord(0, i, j * 0.5)        -- une bande par case dans la longueur, toute l'image dans la largeur
        mesh.Color(tCol[o + 1], tCol[o + 2], tCol[o + 3], 255)
        mesh.AdvanceVertex()
    end
    local m = Mesh(matPassage)
    mesh.Begin(m, MATERIAL_TRIANGLES, n * 4)
    for i = 0, n - 1 do
        for j = 0, 1 do
            Sommet(i, j) Sommet(i + 1, j) Sommet(i + 1, j + 1)
            Sommet(i, j) Sommet(i + 1, j + 1) Sommet(i, j + 1)
        end
    end
    mesh.End()
    p.mesh = m
end

local tPasEtat = { liste = {}, nb = 0 }

local function DessinerPassages(bDepth, bSkybox, bSky3D)
    if bDepth or bSkybox or bSky3D then return end
    if not matPassage then
        matPassage = CreateMaterial("sunset_passage_" .. string.gsub(sMatPassage, "[^%w]", "_"), "UnlitGeneric", {
            ["$basetexture"] = sMatPassage,
            ["$translucent"] = 1,
            ["$vertexcolor"] = 1,
            ["$vertexalpha"] = 1,
            ["$nocull"] = 1
        })
        vHaut, vDecalage, mDecalage = Vector(0, 0, 4), Vector(0, 0, 0), Matrix()
    end
    if tAFaire[1] then     -- premiere image : on pose tout sur le sol, une fois
        for _, d in ipairs(tAFaire) do Poser(d) end
        tAFaire = {}
        print(string.format("[Textures HD] passages pietons : %d troncon(s) pose(s) sur le sol", #tPassages))
    end
    local vOeil, vAvant, nMaintenant = EyePos(), EyeVector(), RealTime()
    local ex, ey, ez, fx, fy, fz = vOeil.x, vOeil.y, vOeil.z, vAvant.x, vAvant.y, vAvant.z
    local tP, nP = Proches(tPasEtat, tPassages, DISTANCE, ex, ey, ez, nMaintenant)
    if nP == 0 then return end
    render.SetMaterial(matPassage)
    for i = 1, nP do
        local p = tP[i]
        local dx, dy, dz = p.cx - ex, p.cy - ey, p.cz - ez
        local nDist = math.sqrt(dx * dx + dy * dy + dz * dz)
        if nDist < DISTANCE then
            if not p.mesh or nMaintenant > p.lum then
                Construire(p)
                p.lum = nMaintenant + RAFRAICHIR + math.random() * 4
            end
            if dx * fx + dy * fy + dz * fz > -p.rayon then
                -- decolle du sol, un peu plus de loin (precision du z-buffer)
                vDecalage.z = nDist * 0.0006
                mDecalage:SetTranslation(vDecalage)
                cam.PushModelMatrix(mDecalage)
                p.mesh:Draw()
                cam.PopModelMatrix()
            end
        end
    end
end

function PreparerPassages()
    for _, p in ipairs(SunsetTexturesHD.PassagesActifs) do
        if p.mesh then p.mesh:Destroy() p.mesh = nil end
    end
    tPassages, tAFaire = {}, {}
    SunsetTexturesHD.PassagesActifs = tPassages
    hook.Remove("PostDrawOpaqueRenderables", "SunsetTexturesHD:Passages")

    local tCarte = Carte()
    if not tCarte or not tCarte.passage or not cvActif:GetBool() or not cvPassages:GetBool() then return end
    if not Present(tCarte.passage) then return end
    for _, d in ipairs(tCarte.passages or {}) do tAFaire[#tAFaire + 1] = d end
    for _, d in ipairs(PassagesPerso()) do tAFaire[#tAFaire + 1] = d end
    if #tAFaire == 0 then return end
    if sMatPassage ~= tCarte.passage then sMatPassage, matPassage = tCarte.passage, nil end
    hook.Add("PostDrawOpaqueRenderables", "SunsetTexturesHD:Passages", DessinerPassages)
    return #tAFaire
end

cvars.AddChangeCallback("sunset_textures_hd_passages", function() PreparerPassages() end, "SunsetTexturesHD")

local function DirePassage(sTexte)
    print("[Passages] " .. sTexte)
    if chat and chat.AddText then chat.AddText(Color(255, 255, 255), "[Passages] " .. sTexte) end
end

-- Pose d'un passage par le joueur : la commande une fois a chaque bout (debout au milieu du trottoir).
-- sunset_passage [largeur] ; la largeur ne compte qu'au second appel (128 par defaut = un trottoir).
concommand.Add("sunset_passage", function(_, _, tArgs)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local v = ply:GetPos()
    if not vPremierBout then
        vPremierBout = v
        DirePassage("premier bout note. Va a l'autre bout et refais sunset_passage (sunset_passage_annuler pour abandonner).")
        return
    end
    local a, b = vPremierBout, v
    vPremierBout = nil
    -- presque dans l'axe de la carte : on aligne
    local dx, dy = math.abs(b.x - a.x), math.abs(b.y - a.y)
    if dx < dy * 0.2 then b.x = a.x elseif dy < dx * 0.2 then b.y = a.y end
    local t = PassagesPerso()
    t[#t + 1] = { math.Round(a.x), math.Round(a.y), math.Round(a.z), math.Round(b.x), math.Round(b.y), math.Round(b.z),
        math.Clamp(math.Round(tonumber(tArgs[1]) or 128), 32, 512) }
    file.CreateDir("sunset_textures_hd")
    file.Write(FichierPassages(), util.TableToJSON(t))
    PreparerPassages()
    DirePassage("passage n " .. #t .. " pose (sunset_passage_annuler pour retirer le dernier).")
end)

concommand.Add("sunset_passage_annuler", function()
    if vPremierBout then
        vPremierBout = nil
        DirePassage("premier bout oublie.")
        return
    end
    local t = PassagesPerso()
    if #t == 0 then DirePassage("aucun passage pose par toi sur cette carte.") return end
    t[#t] = nil
    file.Write(FichierPassages(), util.TableToJSON(t))
    PreparerPassages()
    DirePassage("dernier passage retire, il en reste " .. #t .. ".")
end)


--[[------------------------------------------------------------------------------------------
    Bordures beton des trottoirs

    Les trottoirs sont en paves (texture remplacee). La bordure beton est une bande de 11 unites
    dessinee le long du vrai contour des trottoirs (calcule hors jeu dans la BSP : champ bordures
    du fichier de carte), y compris dans les angles arrondis et autour des comblages, ou une
    bordure mise dans la texture tombait en travers du trottoir.
    Bandes regroupees par cases de 1024 unites : un maillage par case, fait et eclaire seulement
    pres du joueur (lumiere relue de temps en temps, comme les passages).
]]--

local BORD_LARGEUR = 11
local BORD_PAS = 64           -- un point tous les 64 unites au plus (lumiere par sommet)
local BORD_CASE = 1024
local BORD_DISTANCE = 4000
local BORD_PAR_IMAGE = 2      -- maillages refaits au plus par image

SunsetTexturesHD.BorduresActives = SunsetTexturesHD.BorduresActives or {}
local tBordLignes             -- lignes a poser (premiere image), puis nil
-- Une case : q = 12 nombres par morceau de bande (exterieur A x y z, exterieur B x y z, interieur A x y,
-- interieur B x y, u debut, u fin), n morceaux, zi = hauteur des points interieurs (tracee au premier maillage)
local tBordCases = {}         -- { q, n, zi, cx, cy, cz, rayon, mesh, lum, col }
local tBordEtat = { liste = {}, nb = 0 }
local matBordure, sMatBordure

local function Gauche(ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    local l = math.sqrt(dx * dx + dy * dy)
    if l < 0.001 then return 0, 0 end
    return -dy / l, dx / l
end

local function PoserBordures(tLignes)
    local tCases = {}
    local nQuads = 0
    local PX, PY, PZ, IX, IY = {}, {}, {}, {}, {}
    for _, t in ipairs(tLignes) do
        -- points de la ligne, recoupes tous les BORD_PAS
        local n = 0
        local nPts = math.floor(#t / 3)
        for i = 0, nPts - 1 do
            local x, y, z = t[i * 3 + 1], t[i * 3 + 2], t[i * 3 + 3]
            if n > 0 then
                local qx, qy, qz = PX[n], PY[n], PZ[n]
                local dx, dy, dz = x - qx, y - qy, z - qz
                local l = math.sqrt(dx * dx + dy * dy)
                local nc = math.ceil(l / BORD_PAS)
                for k = 1, nc - 1 do
                    n = n + 1
                    PX[n], PY[n], PZ[n] = qx + dx * k / nc, qy + dy * k / nc, qz + dz * k / nc
                end
            end
            n = n + 1
            PX[n], PY[n], PZ[n] = x, y, z
        end
        local bFermee = n > 2 and (PX[1] - PX[n]) ^ 2 + (PY[1] - PY[n]) ^ 2 + (PZ[1] - PZ[n]) ^ 2 < 1
        if bFermee then n = n - 1 end
        if n >= 2 then
            -- point interieur de chaque sommet : onglet entre les deux cotes voisins
            for j = 1, n do
                local a = j > 1 and j - 1 or (bFermee and n) or nil
                local c = j < n and j + 1 or (bFermee and 1) or nil
                local bx, by = PX[j], PY[j]
                local n1x, n1y, n2x, n2y = 0, 0, 0, 0
                if a then n1x, n1y = Gauche(PX[a], PY[a], bx, by) end
                if c then n2x, n2y = Gauche(bx, by, PX[c], PY[c]) end
                if not a then n1x, n1y = n2x, n2y end
                if not c then n2x, n2y = n1x, n1y end
                local mx, my = n1x + n2x, n1y + n2y
                local ml = math.sqrt(mx * mx + my * my)
                if ml < 0.01 then mx, my, ml = n2x, n2y, 1 end
                mx, my = mx / ml, my / ml
                local k = BORD_LARGEUR / math.max(mx * n2x + my * n2y, 0.35)
                IX[j], IY[j] = bx + mx * k, by + my * k
            end
            local s = 0
            local iDer = bFermee and n or n - 1
            for j = 1, iDer do
                local j2 = j % n + 1
                local ax, ay, az, bx, by, bz = PX[j], PY[j], PZ[j], PX[j2], PY[j2], PZ[j2]
                local l = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
                local cx, cy = (ax + bx) * 0.5, (ay + by) * 0.5
                local sCle = math.floor(cx / BORD_CASE) .. ":" .. math.floor(cy / BORD_CASE) .. ":" .. math.floor(az / 256)
                local tC = tCases[sCle]
                if not tC then
                    tC = { q = {}, n = 0, sx = 0, sy = 0, sz = 0 }
                    tCases[sCle] = tC
                end
                local q, o = tC.q, tC.n * 12
                q[o + 1], q[o + 2], q[o + 3], q[o + 4], q[o + 5], q[o + 6] = ax, ay, az, bx, by, bz
                q[o + 7], q[o + 8], q[o + 9], q[o + 10] = IX[j], IY[j], IX[j2], IY[j2]
                q[o + 11], q[o + 12] = s / 128, (s + l) / 128
                tC.n = tC.n + 1
                tC.sx, tC.sy, tC.sz = tC.sx + cx, tC.sy + cy, tC.sz + az
                s = s + l
                nQuads = nQuads + 1
            end
        end
    end
    for _, tC in pairs(tCases) do
        local n, q = tC.n, tC.q
        local cx, cy, cz = tC.sx / n, tC.sy / n, tC.sz / n
        tC.cx, tC.cy, tC.cz, tC.sx, tC.sy, tC.sz = cx, cy, cz, nil, nil, nil
        -- rayon : le point le plus loin du centre (les points interieurs sont a ~30 unites au plus)
        local r2 = 0
        for o = 0, (n - 1) * 12, 12 do
            r2 = math.max(r2, (q[o + 1] - cx) ^ 2 + (q[o + 2] - cy) ^ 2 + (q[o + 3] - cz) ^ 2,
                (q[o + 4] - cx) ^ 2 + (q[o + 5] - cy) ^ 2 + (q[o + 6] - cz) ^ 2)
        end
        tC.rayon = math.sqrt(r2) + 64
        tBordCases[#tBordCases + 1] = tC
    end
    print(string.format("[Textures HD] bordures : %d morceau(x) en %d case(s)", nQuads, #tBordCases))
end

-- La lumiere a-t-elle change depuis le dernier maillage ? (un point sur quatre)
local function BordureChangee(tC)
    local q, tCol = tC.q, tC.col
    for k = 0, tC.n - 1, 4 do
        local o = k * 12
        local cr, cg, cb = LumPoint(q[o + 1], q[o + 2], q[o + 3])
        o = k * 3
        if math.abs(cr - tCol[o + 1]) > LUM_ECART or math.abs(cg - tCol[o + 2]) > LUM_ECART
            or math.abs(cb - tCol[o + 3]) > LUM_ECART then return true end
    end
    return false
end

-- Hauteur d'un point interieur : le sol, s'il est a moins de 6 unites de la bordure
local function SolBordure(x, y, z)
    local zSol = Sol(x, y, z + 12)
    if not zSol or math.abs(zSol - z) > 6 then return z end
    return zSol
end

local function ConstruireBordure(tC)
    if tC.mesh then tC.mesh:Destroy() tC.mesh = nil end
    local q, n = tC.q, tC.n

    -- Points interieurs poses sur le sol, une seule fois. (Avant : toute la carte d'un coup a la premiere
    -- image, 43 ms.) Le point B d'un morceau est le point A du suivant.
    local zi = tC.zi
    if not zi then
        zi = {}
        local px, py, pz
        for k = 0, n - 1 do
            local o = k * 12
            local x, y = q[o + 7], q[o + 8]
            zi[k * 2 + 1] = (x == px and y == py) and pz or SolBordure(x, y, q[o + 3])
            px, py = q[o + 9], q[o + 10]
            pz = SolBordure(px, py, q[o + 6])
            zi[k * 2 + 2] = pz
        end
        tC.zi = zi
    end

    local tCol = tC.col or {}
    tC.col = tCol
    local v = vLum
    local bx, by, ibx, iby                                  -- fin du morceau precedent
    local b1, b2, b3, ib1, ib2, ib3
    local m = Mesh(matBordure)
    mesh.Begin(m, MATERIAL_QUADS, n)
    for k = 0, n - 1 do
        local o = k * 12
        local ax, ay, az, iax, iay, iaz = q[o + 1], q[o + 2], q[o + 3], q[o + 7], q[o + 8], zi[k * 2 + 1]
        local a1, a2, a3, ia1, ia2, ia3
        if ax == bx and ay == by and iax == ibx and iay == iby then
            a1, a2, a3, ia1, ia2, ia3 = b1, b2, b3, ib1, ib2, ib3
        else
            a1, a2, a3 = LumPoint(ax, ay, az)
            ia1, ia2, ia3 = LumPoint(iax, iay, iaz)
        end
        local bz, ibz = q[o + 6], zi[k * 2 + 2]
        bx, by, ibx, iby = q[o + 4], q[o + 5], q[o + 9], q[o + 10]
        b1, b2, b3 = LumPoint(bx, by, bz)
        ib1, ib2, ib3 = LumPoint(ibx, iby, ibz)
        tCol[k * 3 + 1], tCol[k * 3 + 2], tCol[k * 3 + 3] = a1, a2, a3
        local u1, u2 = q[o + 11], q[o + 12]

        -- ordre exterieur A, interieur A, interieur B, exterieur B : sens horaire vu de dessus = face visible
        v:SetUnpacked(ax, ay, az)
        mesh.Position(v) mesh.TexCoord(0, u1, 0) mesh.Color(a1, a2, a3, 255) mesh.AdvanceVertex()
        v:SetUnpacked(iax, iay, iaz)
        mesh.Position(v) mesh.TexCoord(0, u1, 1) mesh.Color(ia1, ia2, ia3, 255) mesh.AdvanceVertex()
        v:SetUnpacked(ibx, iby, ibz)
        mesh.Position(v) mesh.TexCoord(0, u2, 1) mesh.Color(ib1, ib2, ib3, 255) mesh.AdvanceVertex()
        v:SetUnpacked(bx, by, bz)
        mesh.Position(v) mesh.TexCoord(0, u2, 0) mesh.Color(b1, b2, b3, 255) mesh.AdvanceVertex()
    end
    mesh.End()
    tC.mesh = m
end

local function DessinerBordures(bDepth, bSkybox, bSky3D)
    if bDepth or bSkybox or bSky3D then return end
    if not matBordure then
        matBordure = CreateMaterial("sunset_bordure_" .. string.gsub(sMatBordure, "[^%w]", "_"), "UnlitGeneric", {
            ["$basetexture"] = sMatBordure,
            ["$vertexcolor"] = 1
        })
        vHaut, vDecalage, mDecalage = vHaut or Vector(0, 0, 4), vDecalage or Vector(0, 0, 0), mDecalage or Matrix()
    end
    if tBordLignes then
        PoserBordures(tBordLignes)
        tBordLignes = nil
    end
    local vOeil, vAvant, nMaintenant = EyePos(), EyeVector(), RealTime()
    local ex, ey, ez, fx, fy, fz = vOeil.x, vOeil.y, vOeil.z, vAvant.x, vAvant.y, vAvant.z
    local tP, nP = Proches(tBordEtat, tBordCases, BORD_DISTANCE, ex, ey, ez, nMaintenant)
    if nP == 0 then return end
    local iRefaits = 0
    render.SetMaterial(matBordure)
    for i = 1, nP do
        local tC = tP[i]
        local dx, dy, dz = tC.cx - ex, tC.cy - ey, tC.cz - ez
        local nDist = math.sqrt(dx * dx + dy * dy + dz * dz)
        if nDist < BORD_DISTANCE then
            if (not tC.mesh or nMaintenant > tC.lum) and iRefaits < BORD_PAR_IMAGE then
                if not tC.mesh or BordureChangee(tC) then ConstruireBordure(tC) end
                tC.lum = nMaintenant + RAFRAICHIR + math.random() * 4
                iRefaits = iRefaits + 1
            end
            if tC.mesh and dx * fx + dy * fy + dz * fz > -tC.rayon then
                vDecalage.z = 0.25 + nDist * 0.0006
                mDecalage:SetTranslation(vDecalage)
                cam.PushModelMatrix(mDecalage)
                tC.mesh:Draw()
                cam.PopModelMatrix()
            end
        end
    end
end

function PreparerBordures()
    for _, tC in ipairs(SunsetTexturesHD.BorduresActives) do
        if tC.mesh then tC.mesh:Destroy() tC.mesh = nil end
    end
    tBordCases, tBordLignes = {}, nil
    SunsetTexturesHD.BorduresActives = tBordCases
    hook.Remove("PostDrawOpaqueRenderables", "SunsetTexturesHD:Bordures")

    local tCarte = Carte()
    if not tCarte or not tCarte.bordure or not tCarte.bordures or not cvActif:GetBool() then return end
    if not Present(tCarte.bordure) then return end
    tBordLignes = tCarte.bordures
    if sMatBordure ~= tCarte.bordure then sMatBordure, matBordure = tCarte.bordure, nil end
    hook.Add("PostDrawOpaqueRenderables", "SunsetTexturesHD:Bordures", DessinerBordures)
    return #tBordLignes
end

-- Rechargement a chaud du fichier (lua refresh) : on repasse tout de suite
if IsValid(LocalPlayer()) then
    Planifier(0.2)
    print(string.format("[Textures HD] %d passage(s) pieton(s) a dessiner", PreparerPassages() or 0))
    print(string.format("[Textures HD] %d ligne(s) de bordure a dessiner", PreparerBordures() or 0))
end

concommand.Add("sunset_textures_hd_etat", function()
    local tCarte = Carte()
    if not tCarte then print("[Textures HD] rien de prevu pour cette carte") return end
    local iPresentes, iTotal = 0, 0
    for _, sHD in pairs(tCarte.textures) do
        iTotal = iTotal + 1
        tPresent[sHD] = nil
        if Present(sHD) then iPresentes = iPresentes + 1 end
    end
    local iPoses, iRendus = MettreAJour()
    print(string.format("[Textures HD] option %s, %d/%d textures presentes sur ce PC, %d posee(s) et %d rendue(s) a l'instant",
        cvActif:GetBool() and "active" or "coupee", iPresentes, iTotal, iPoses or 0, iRendus or 0))
    local tG = {}
    for sGroupe, cv in pairs(tCvGroupes) do tG[#tG + 1] = sGroupe .. "=" .. (cv:GetBool() and "1" or "0") end
    table.sort(tG)
    print(string.format("[Textures HD] essai %s (%s)", cvEssai:GetBool() and "actif" or "coupe", table.concat(tG, ", ")))
    local iMesh = 0
    for _, p in ipairs(tPassages) do
        if p.mesh then iMesh = iMesh + 1 end
    end
    print(string.format("[Textures HD] passages pietons : %d troncon(s) pose(s) sur le sol, %d dessine(s) pres de toi", #tPassages, iMesh))
    local iCases = 0
    for _, tC in ipairs(tBordCases) do
        if tC.mesh then iCases = iCases + 1 end
    end
    print(string.format("[Textures HD] bordures : %d case(s), %d dessinee(s) pres de toi", #tBordCases, iCases))
end)


--[[------------------------------------------------------------------------------------------
    Congeres de deneigement (essai sur le DEV du 13/12/2026, pour l'event de Noel)

    En hiver, la route reste propre mais un bourrelet de neige longe les trottoirs, comme apres le
    passage des chasse-neige : neige poussee contre la bordure et un peu sur le bord du trottoir
    (trottoir deblaye a la pelle), voile de neige qui s'efface sur le trottoir, et neige grise et
    tassee du cote de la chaussee.
    Ligne de depart : le contour des trottoirs (champ bordures du fichier de carte), seulement
    la ou le sol est plus bas a droite du sens de parcours (la route) ; rien contre un mur, une
    pelouse ou un parking au meme niveau. La neige s'ouvre aux passages pietons (ceux d'origine de
    la carte, ceux du fichier de carte et ceux poses par le joueur).
    Purement visuel : aucune collision, rien cote serveur. Bosses tirees sans hasard (a partir de la
    position) : tout le monde voit la meme neige.
    Couts : les traces sont faites une seule fois, en tache de fond (2 ms par image au plus), les
    lignes proches du joueur d'abord. Maillages par morceaux d'environ 1000 unites, faits et
    eclaires seulement pres du joueur, detruits quand il s'eloigne.
    Ne depend pas de l'option sunset_textures_hd : convar sunset_congeres (0 = sans), et suit
    saisons_textures (sols de saison). Commande sunset_congeres_etat.
]]--

do
    local CG_PAS = 24              -- un profil tous les 24 unites le long du trottoir
    local CG_MORCEAU = 40          -- profils par maillage
    local CG_DISTANCE = 3500       -- au-dela, rien n'est dessine
    local CG_LIBERER = 5500        -- au-dela, le maillage est detruit (refait en revenant)
    local CG_PAR_IMAGE = 2         -- maillages faits au plus par image
    local CG_BUDGET = 0.002        -- secondes de preparation (traces) par image
    local CG_FONDU = 40            -- les bouts s'amincissent sur cette longueur
    local CG_RAFRAICHIR = 20       -- secondes entre deux lectures de la lumiere
    -- Neiges de Half-Life 2 (presentes chez tous les joueurs) : blanches et neutres. Bourrelet = neige grumeleuse,
    -- voile = neige fine. (La neige des pelouses des saisons, essayee d'abord, est bleutee et tachee d'herbe.)
    local CG_TEX_CORPS = "nature/snowfloor003a"
    local CG_TEX_VOILE = "nature/snowfloor002a"
    local CG_TUILE = 128           -- taille de la texture au sol, en unites (echelle des sols de HL2)
    local CG_AMBIANT, CG_DIRECT = 0.68, 0.44   -- ombrage : part fixe + part qui suit l'angle du soleil
    local CG_COULEUR = 0.3         -- part de la couleur de la lumiere gardee (0 = gris pur) : le ciel bleu ne bleuit pas la neige
    -- assombrissement par point du profil : voile trottoir, pied trottoir, flanc, sommet, flanc route, pied route, voile route
    local CG_SALE = { 1, 1, 1, 1, 0.96, 0.88, 0.82 }
    local CG_ALPHA = { 0, 185, 255, 255, 255, 150, 0 }
    -- passages pietons d'origine de la carte (overlays concrete/roadcrosswalk_overlay et _2) : centre de chaque dalle,
    -- sortis de la BSP par _sources/sunseteasy_textures_hd/overlays.py. La neige s'ouvre a moins de CG_RAYON d'une dalle.
    local CG_RAYON = 85
    local CG_PASSAGES = {
        rp_rockford_v2b = {
            -9397, -1936, 0, -9248, -1936, 0, -9098, -1936, 0, -9640, -2176, 0, -9640, -2304, 0, -9640, -2560, 0,
            -9640, -2432, 0, -8856, -2560, 0, -8856, -2432, 0, -8856, -2304, 0, -8856, -2176, 0, -8989, -2792, 0,
            -9127, -2792, 0, -9265, -2792, 0, -9403, -2792, 0, -6296, -2176, 0, -6296, -2304, 0, -6296, -2432, 0,
            -6296, -2560, 0, -7144, -2574, 0, -7144, -2442, 0, -7144, -2310, 0, -7144, -2178, 0, -6528, -1944, 0,
            -6656, -1944, 0, -6784, -1944, 0, -6912, -1944, 0, -6989, -2792, 0, -6839, -2792, 0, -6689, -2792, 0,
            -6539, -2792, 0, -4032, -2176, 0, -4032, -2304, 0, -4032, -2560, 0, -4032, -2432, 0, -736, 4576, 536,
            -928, 4384, 536, -832, 4480, 536, -2144, 4576, 536, -2048, 4480, 536, -1952, 4384, 536, -2528, -4416, 2,
            -2400, -4416, 2, -2272, -4416, 2,
        },
    }

    -- true = seulement sur le serveur DEV (nom du serveur qui contient "dev", comme les autres addons). Essai sur le DEV
    -- le 13/12/2026, ouvert a la prod (false) a la demande de Maxime pour le reboot du 14/12 a 6 h.
    local CG_DEV_SEULEMENT = false

    local cvCongeres = CreateClientConVar("sunset_congeres", "1", true, false, "Neige poussee le long des trottoirs en hiver (0 = sans)", 0, 1)

    SunsetTexturesHD.CongeresActives = SunsetTexturesHD.CongeresActives or {}
    -- Un morceau : d = 11 nombres par point de la ligne (x, y, z trottoir, direction de la route rx ry, z route,
    -- largeur route R, largeur trottoir S, distance le long de la ligne s, finesse f, u de la texture), n points
    local tCgCases = {}            -- { d, n, iLigne, cx, cy, cz, rayon, mesh, voile, lum, col }
    local tCgEtat = { liste = {}, nb = 0 }
    local coCg                     -- preparation en cours (coroutine)
    local fCgFin = 0
    local iCgLignes, iCgFaites = 0, 0
    local matCorps, matVoile, mCgDecalage, vCgDecalage
    local vSoleil

    -- Bruit doux et sans hasard le long d'une ligne : une valeur tiree tous les nPas unites, lissee entre deux
    local function Hache(a, b)
        local v = math.sin(a * 12.9898 + b * 78.233) * 43758.5453
        return v - math.floor(v)
    end
    local function Bruit(iLigne, s, nPas, iCanal)
        local k = s / nPas
        local k0 = math.floor(k)
        local f = k - k0
        f = f * f * (3 - 2 * f)
        local g = iLigne * 7.13 + iCanal * 31.7
        local a, b = Hache(g, k0), Hache(g, k0 + 1)
        return a + (b - a) * f
    end

    -- Zones ou la neige s'ouvre : dalles de passage (cercles) et passages ajoutes (rectangles, parties basses seulement)
    local function Ouvertures(tCarte)
        local tO = { cercles = {}, rects = {} }
        local t = CG_PASSAGES[game.GetMap()] or {}
        for i = 1, #t, 3 do tO.cercles[#tO.cercles + 1] = { t[i], t[i + 1], t[i + 2] } end
        local tListe = {}
        for _, d in ipairs(tCarte.passages or {}) do tListe[#tListe + 1] = d end
        for _, d in ipairs(PassagesPerso()) do tListe[#tListe + 1] = d end
        for _, d in ipairs(tListe) do
            -- comme le dessin des passages : on ne garde que les troncons au niveau le plus bas (la chaussee)
            local ax, ay, bx, by = d[1], d[2], d[4], d[5]
            local nDemi = (d[7] or 128) * 0.5
            local zHaut = math.max(d[3], d[6]) + 40
            local dx, dy = bx - ax, by - ay
            local nLong = math.sqrt(dx * dx + dy * dy)
            if nLong >= 16 then
                dx, dy = dx / nLong, dy / nLong
                local tZ, zBas = {}, math.huge
                local iPas = math.floor(nLong / 8)
                for i = 0, iPas do
                    local z = Sol(ax + dx * i * 8, ay + dy * i * 8, zHaut)
                    tZ[i] = z
                    if z and z < zBas then zBas = z end
                end
                local iCourant
                for i = 0, iPas + 1 do
                    if i <= iPas and tZ[i] and tZ[i] <= zBas + 3 then
                        iCourant = iCourant or i
                    elseif iCourant then
                        tO.rects[#tO.rects + 1] = { ax, ay, dx, dy, iCourant * 8, (i - 1) * 8, nDemi, zBas }
                        iCourant = nil
                    end
                end
            end
        end
        return tO
    end

    local function Ouvert(tO, x, y, z)
        local r2 = CG_RAYON * CG_RAYON
        for _, c in ipairs(tO.cercles) do
            local dx, dy = x - c[1], y - c[2]
            if dx * dx + dy * dy < r2 and math.abs(z - c[3]) < 80 then return true end
        end
        for _, r in ipairs(tO.rects) do
            local px, py = x - r[1], y - r[2]
            local u = px * r[3] + py * r[4]            -- le long du passage
            local v = -px * r[4] + py * r[3]           -- en travers
            if u > r[5] - 24 and u < r[6] + 24 and math.abs(v) < r[7] + 24 and math.abs(z - r[8]) < 80 then return true end
        end
        return false
    end

    -- Hauteur du sommet au-dessus du trottoir. f : 1 = plein, 0 = bout aminci.
    local function Hauteur(iLigne, s, f)
        return (6 + 7 * Bruit(iLigne, s, 64, 3) + 2.5 * (Bruit(iLigne, s, 17, 4) - 0.5)) * f
    end

    -- Profils en travers d'un morceau, 7 points par point de la ligne, de gauche (trottoir) a droite (route) :
    -- voile, pied, flanc, sommet, flanc, pied, voile. Refaits a chaque maillage (Bruit est sans hasard, donc
    -- toujours les memes) dans des tableaux communs : rien ne reste en memoire.
    -- PX, PY, PZ : positions ; PR : distance en travers ; PK : ombrage.
    local PX, PY, PZ, PR, PK = {}, {}, {}, {}, {}
    local tR, tZ, tNr, tNz = {}, {}, {}, {}
    local function Profils(tC)
        local d, iLigne = tC.d, tC.iLigne
        local sx, sy, sz = vSoleil.x, vSoleil.y, vSoleil.z
        local nPlat = CG_AMBIANT + CG_DIRECT * math.max(0, sz)
        for k = 1, tC.n do
            local o = (k - 1) * 11
            local x, y, zs, rx, ry, zr, s, f = d[o + 1], d[o + 2], d[o + 3], d[o + 4], d[o + 5], d[o + 6], d[o + 9], d[o + 10]
            local H = Hauteur(iLigne, s, f)
            local S = d[o + 8] * (0.3 + 0.7 * f)
            local R = 8 + (d[o + 7] - 8) * f
            local cr = 5 * f                       -- sommet un peu cote route
            local zc = zs + H
            tR[1] = -S - (8 + 22 * Bruit(iLigne, s, 56, 5)) * f - 2
            tR[2] = -S
            tR[3] = -S * 0.45
            tR[4] = cr
            tR[5] = cr + (R - cr) * 0.5
            tR[6] = R
            tR[7] = R + (6 + 14 * Bruit(iLigne, s, 48, 6)) * f + 2
            tZ[1] = zs + 0.5
            tZ[2] = zs + 0.6
            tZ[3] = zs + 0.6 + H * (0.5 + 0.25 * Bruit(iLigne, s, 40, 7))
            tZ[4] = zc + 0.6
            tZ[5] = zr + (zc - zr) * (0.45 + 0.2 * Bruit(iLigne, s, 40, 8))
            tZ[6] = zr + 0.6
            tZ[7] = zr + 0.5
            o = (k - 1) * 7
            for j = 1, 7 do
                PX[o + j], PY[o + j], PZ[o + j], PR[o + j] = x + rx * tR[j], y + ry * tR[j], tZ[j], tR[j]
            end
            -- normales du corps (points 2 a 6) : moyenne des pentes voisines, dans le plan en travers
            tNr[1], tNz[1], tNr[6], tNz[6] = 0, 1, 0, 1
            for j = 2, 5 do
                local dr, dz = tR[j + 1] - tR[j], tZ[j + 1] - tZ[j]
                local l = math.sqrt(dr * dr + dz * dz)
                if l < 0.001 then tNr[j], tNz[j] = 0, 1 else tNr[j], tNz[j] = -dz / l, dr / l end
            end
            for j = 2, 6 do
                local nr, nz = tNr[j - 1] + tNr[j], tNz[j - 1] + tNz[j]
                local l = math.sqrt(nr * nr + nz * nz)
                if l < 0.001 then nr, nz, l = 0, 1, 1 end
                nr, nz = nr / l, nz / l
                PK[o + j] = (CG_AMBIANT + CG_DIRECT * math.max(0, rx * nr * sx + ry * nr * sy + nz * sz)) * CG_SALE[j]
            end
            PK[o + 1], PK[o + 7] = nPlat * CG_SALE[1], nPlat * CG_SALE[7]
        end
    end

    -- Point ou la lumiere est lue : 8 unites au-dessus du sommet
    local function PointLum(tC, k)
        local d, o = tC.d, (k - 1) * 11
        local cr = 5 * d[o + 10]
        return d[o + 1] + d[o + 4] * cr, d[o + 2] + d[o + 5] * cr, d[o + 3] + Hauteur(tC.iLigne, d[o + 9], d[o + 10]) + 8
    end

    -- Une suite de points cote route sans coupure -> morceaux a dessiner
    local function Troncon(tSuite, bBoucle, iLigne)
        local n = #tSuite
        if n < 2 then return end
        local tD = { 0 }
        for k = 2, n do
            local a, b = tSuite[k - 1], tSuite[k]
            tD[k] = tD[k - 1] + math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
        end
        local nTotal = tD[n]
        if not bBoucle and nTotal < 40 then return end
        local k = 1
        while k < n do
            local k2 = math.min(n, k + CG_MORCEAU)
            local m = k2 - k + 1
            local d = {}
            local tC = { d = d, n = m, iLigne = iLigne }
            for q = k, k2 do
                local f = 1
                if not bBoucle then
                    f = math.Clamp(math.min(tD[q], nTotal - tD[q]) / CG_FONDU, 0, 1)
                    f = f * f * (3 - 2 * f)
                end
                local p, o = tSuite[q], (q - k) * 11
                d[o + 1], d[o + 2], d[o + 3], d[o + 4], d[o + 5], d[o + 6] = p.x, p.y, p.z, p.rx, p.ry, p.zr
                d[o + 7], d[o + 8], d[o + 9], d[o + 10], d[o + 11] = p.R, p.S, p.s, f, tD[q] / CG_TUILE
            end
            local sx, sy, sz = 0, 0, 0
            for q = 1, m do
                local x, y, z = PointLum(tC, q)
                sx, sy, sz = sx + x, sy + y, sz + z
            end
            local cx, cy, cz = sx / m, sy / m, sz / m
            local r2 = 0
            for q = 1, m do
                local o = (q - 1) * 11
                r2 = math.max(r2, (d[o + 1] - cx) ^ 2 + (d[o + 2] - cy) ^ 2 + (d[o + 3] - cz) ^ 2)
            end
            -- la neige deborde de ~70 unites au plus autour de la ligne
            tC.cx, tC.cy, tC.cz, tC.rayon = cx, cy, cz, math.sqrt(r2) + 128
            tCgCases[#tCgCases + 1] = tC
            k = k2
            if SysTime() > fCgFin then coroutine.yield() end
        end
    end

    -- Une ligne de bordure : points tous les CG_PAS, cote route ou non, puis troncons
    local function TraiterLigne(t, iLigne, tO)
        local tP = {}
        local s = 0
        for i = 0, math.floor(#t / 3) - 1 do
            local x, y, z = t[i * 3 + 1], t[i * 3 + 2], t[i * 3 + 3]
            local q = tP[#tP]
            if q then
                local dx, dy, dz = x - q.x, y - q.y, z - q.z
                local l = math.sqrt(dx * dx + dy * dy)
                local nc = math.ceil(l / CG_PAS)
                for k = 1, nc - 1 do
                    tP[#tP + 1] = { x = q.x + dx * k / nc, y = q.y + dy * k / nc, z = q.z + dz * k / nc, s = s + l * k / nc }
                end
                s = s + l
            end
            tP[#tP + 1] = { x = x, y = y, z = z, s = s }
        end
        local bFermee = #tP > 2 and math.abs(tP[1].x - tP[#tP].x) + math.abs(tP[1].y - tP[#tP].y) < 1
        if bFermee then tP[#tP] = nil end
        local n = #tP
        if n < 2 then return end

        for i = 1, n do
            local p = tP[i]
            local a = tP[i - 1] or (bFermee and tP[n]) or p
            local c = tP[i + 1] or (bFermee and tP[1]) or p
            local tx, ty = c.x - a.x, c.y - a.y
            local l = math.sqrt(tx * tx + ty * ty)
            if l > 0.001 and not Ouvert(tO, p.x, p.y, p.z) then
                tx, ty = tx / l, ty / l
                local rx, ry = ty, -tx                 -- a droite du sens de parcours : la route
                local zr = Sol(p.x + rx * 14, p.y + ry * 14, p.z + 12)
                if zr and zr < p.z - 3 and zr > p.z - 48 then
                    local R = 24 + 16 * Bruit(iLigne, p.s, 80, 1)
                    local z2 = Sol(p.x + rx * R, p.y + ry * R, p.z + 12)
                    if not z2 or math.abs(z2 - zr) > 3 then R = 16 end
                    local S = 14 + 12 * Bruit(iLigne, p.s, 72, 2)
                    local z3 = Sol(p.x - rx * S, p.y - ry * S, p.z + 12)
                    if not z3 or math.abs(z3 - p.z) > 3 then S = 6 end
                    p.rx, p.ry, p.zr, p.R, p.S, p.ok = rx, ry, zr, R, S, true
                end
            end
            if SysTime() > fCgFin then coroutine.yield() end
        end

        -- troncons : suites de points valides (une ligne fermee repart juste apres un point non valide)
        local iDebut = 1
        if bFermee then
            local k
            for i = 1, n do
                if not tP[i].ok then k = i break end
            end
            if not k then
                local tSuite = {}
                for i = 1, n do tSuite[i] = tP[i] end
                tSuite[n + 1] = tP[1]
                Troncon(tSuite, true, iLigne)
                return
            end
            iDebut = k
        end
        local tSuite = {}
        for m = 0, n - 1 do
            local p = tP[(iDebut - 1 + m) % n + 1]
            if p.ok then
                tSuite[#tSuite + 1] = p
            elseif #tSuite > 0 then
                Troncon(tSuite, false, iLigne)
                tSuite = {}
            end
        end
        if #tSuite > 0 then Troncon(tSuite, false, iLigne) end
    end

    local function Travail(tLignes, tO)
        -- lignes les plus proches du joueur d'abord (centre de chaque ligne)
        local ply = LocalPlayer()
        local vJ = IsValid(ply) and ply:GetPos() or Vector(0, 0, 0)
        local tOrdre = {}
        for i, t in ipairs(tLignes) do
            local sx, sy, nb = 0, 0, 0
            for k = 1, #t - 2, 3 do sx, sy, nb = sx + t[k], sy + t[k + 1], nb + 1 end
            local d = nb > 0 and ((sx / nb - vJ.x) ^ 2 + (sy / nb - vJ.y) ^ 2) or 0
            tOrdre[#tOrdre + 1] = { i = i, d = d }
        end
        table.sort(tOrdre, function(a, b) return a.d < b.d end)
        for _, o in ipairs(tOrdre) do
            TraiterLigne(tLignes[o.i], o.i, tO)
            iCgFaites = iCgFaites + 1
        end
    end

    local function Canal01(v) return math.Clamp((math.max(v, 0) * 2) ^ (1 / 2.2), 0.06, 1) end

    -- Lumiere d'un point de la ligne, avec sa couleur attenuee
    local function LumNeige(tC, k)
        vLum:SetUnpacked(PointLum(tC, k))
        local l = render.GetLightColor(vLum)
        local br, bg, bb = Canal01(l.x), Canal01(l.y), Canal01(l.z)
        local nMoy = (br + bg + bb) / 3
        return (nMoy + (br - nMoy) * CG_COULEUR) * 255, (nMoy + (bg - nMoy) * CG_COULEUR) * 255, (nMoy + (bb - nMoy) * CG_COULEUR) * 255
    end

    -- La lumiere a-t-elle change depuis le dernier maillage ? (un point sur quatre)
    local function NeigeChangee(tC)
        local tCol = tC.col
        for k = 1, tC.n, 4 do
            local br, bg, bb = LumNeige(tC, k)
            local o = (k - 1) * 3
            if math.abs(br - tCol[o + 1]) > LUM_ECART or math.abs(bg - tCol[o + 2]) > LUM_ECART
                or math.abs(bb - tCol[o + 3]) > LUM_ECART then return true end
        end
        return false
    end

    local function Construire(tC)
        if tC.mesh then tC.mesh:Destroy() tC.mesh = nil end
        if tC.voile then tC.voile:Destroy() tC.voile = nil end
        local n, d = tC.n, tC.d
        Profils(tC)
        local tCol = tC.col or {}
        tC.col = tCol
        for k = 1, n do
            local o = (k - 1) * 3
            tCol[o + 1], tCol[o + 2], tCol[o + 3] = LumNeige(tC, k)
        end
        local v = vLum
        local function Sommet(k, j)
            local o, oc = (k - 1) * 7 + j, (k - 1) * 3
            local k2 = PK[o]
            v:SetUnpacked(PX[o], PY[o], PZ[o])
            mesh.Position(v)
            mesh.TexCoord(0, d[(k - 1) * 11 + 11], PR[o] / CG_TUILE)
            mesh.Color(math.min(255, tCol[oc + 1] * k2), math.min(255, tCol[oc + 2] * k2), math.min(255, tCol[oc + 3] * k2), CG_ALPHA[j])
            mesh.AdvanceVertex()
        end
        -- ordre (k, j) (k+1, j) (k+1, j+1) : sens horaire vu de dessus = face visible
        local m = Mesh(matCorps)
        mesh.Begin(m, MATERIAL_TRIANGLES, (n - 1) * 8)
        for k = 1, n - 1 do
            for j = 2, 5 do
                Sommet(k, j) Sommet(k + 1, j) Sommet(k + 1, j + 1)
                Sommet(k, j) Sommet(k + 1, j + 1) Sommet(k, j + 1)
            end
        end
        mesh.End()
        tC.mesh = m
        m = Mesh(matVoile)
        mesh.Begin(m, MATERIAL_TRIANGLES, (n - 1) * 4)
        for k = 1, n - 1 do
            for j = 1, 6, 5 do
                Sommet(k, j) Sommet(k + 1, j) Sommet(k + 1, j + 1)
                Sommet(k, j) Sommet(k + 1, j + 1) Sommet(k, j + 1)
            end
        end
        mesh.End()
        tC.voile = m
    end

    local function Liberer(tC)
        if tC.mesh then tC.mesh:Destroy() tC.mesh = nil end
        if tC.voile then tC.voile:Destroy() tC.voile = nil end
        tC.lum = nil
    end

    local tVus, tVusZ = {}, {}
    local function Dessiner(bDepth, bSkybox, bSky3D)
        if bDepth or bSkybox or bSky3D then return end
        if not matCorps then
            matCorps = CreateMaterial("sunset_congere_" .. string.gsub(CG_TEX_CORPS, "[^%w]", "_"), "UnlitGeneric", {
                ["$basetexture"] = CG_TEX_CORPS,
                ["$vertexcolor"] = 1
            })
            matVoile = CreateMaterial("sunset_congere_voile_" .. string.gsub(CG_TEX_VOILE, "[^%w]", "_"), "UnlitGeneric", {
                ["$basetexture"] = CG_TEX_VOILE,
                ["$vertexcolor"] = 1,
                ["$vertexalpha"] = 1,
                ["$translucent"] = 1
            })
            mCgDecalage, vCgDecalage = Matrix(), Vector(0, 0, 0)
        end
        if not vSoleil then
            local tSoleil = util.GetSunInfo and util.GetSunInfo()
            vSoleil = (tSoleil and tSoleil.direction) and tSoleil.direction:GetNormalized() or Vector(0.45, 0.3, 0.84):GetNormalized()
            if vSoleil.z < 0.2 then vSoleil = Vector(vSoleil.x, vSoleil.y, 0.2):GetNormalized() end
        end
        local vOeil, vAvant, nMaintenant = EyePos(), EyeVector(), RealTime()
        local ex, ey, ez, fx, fy, fz = vOeil.x, vOeil.y, vOeil.z, vAvant.x, vAvant.y, vAvant.z
        local tP, nP = Proches(tCgEtat, tCgCases, CG_DISTANCE, ex, ey, ez, nMaintenant, CG_LIBERER, Liberer)
        if nP == 0 then return end
        local iFaits, bRelu, nVus = 0, false, 0
        render.SetMaterial(matCorps)
        for i = 1, nP do
            local tC = tP[i]
            local dx, dy, dz = tC.cx - ex, tC.cy - ey, tC.cz - ez
            local nDist = math.sqrt(dx * dx + dy * dy + dz * dz)
            if nDist < CG_DISTANCE then
                if not tC.mesh then
                    if iFaits < CG_PAR_IMAGE then
                        Construire(tC)
                        tC.lum = nMaintenant + CG_RAFRAICHIR + math.random() * 6
                        iFaits = iFaits + 1
                    end
                elseif not bRelu and nMaintenant > tC.lum then
                    if NeigeChangee(tC) then Construire(tC) end
                    tC.lum = nMaintenant + CG_RAFRAICHIR + math.random() * 6
                    bRelu = true
                end
                if tC.mesh and dx * fx + dy * fy + dz * fz > -tC.rayon then
                    nVus = nVus + 1
                    tVus[nVus], tVusZ[nVus] = tC, 0.2 + nDist * 0.0006
                    vCgDecalage.z = tVusZ[nVus]
                    mCgDecalage:SetTranslation(vCgDecalage)
                    cam.PushModelMatrix(mCgDecalage)
                    tC.mesh:Draw()
                    cam.PopModelMatrix()
                end
            end
        end
        if nVus == 0 then return end
        render.SetMaterial(matVoile)
        for i = 1, nVus do
            vCgDecalage.z = tVusZ[i]
            mCgDecalage:SetTranslation(vCgDecalage)
            cam.PushModelMatrix(mCgDecalage)
            tVus[i].voile:Draw()
            cam.PopModelMatrix()
            tVus[i] = nil
        end
    end

    local function Voulu()
        if not cvCongeres:GetBool() then return false end
        if CG_DEV_SEULEMENT and not string.find(string.lower(GetHostName and GetHostName() or ""), "dev", 1, true) then return false end
        if not (SunsetSaisons and SunsetSaisons.bHiver) then return false end
        local cv = GetConVar("saisons_textures")
        if cv and not cv:GetBool() then return false end
        local tCarte = Carte()
        if not tCarte or not tCarte.bordures then return false end
        return file.Exists("materials/" .. CG_TEX_CORPS .. ".vtf", "GAME") and file.Exists("materials/" .. CG_TEX_VOILE .. ".vtf", "GAME")
    end

    local function Arreter()
        for _, tC in ipairs(SunsetTexturesHD.CongeresActives) do Liberer(tC) end
        tCgCases, coCg = {}, nil
        SunsetTexturesHD.CongeresActives = tCgCases
        hook.Remove("PostDrawOpaqueRenderables", "SunsetTexturesHD:Congeres")
        hook.Remove("Think", "SunsetTexturesHD:Congeres")
    end

    local function Preparer()
        if not Voulu() then
            Arreter()
            return false
        end
        if coCg or #tCgCases > 0 then return true end    -- deja prete ou en cours
        Arreter()
        local tCarte = Carte()
        local tO = Ouvertures(tCarte)
        iCgLignes, iCgFaites = #tCarte.bordures, 0
        local nDebut = SysTime()
        coCg = coroutine.create(function() Travail(tCarte.bordures, tO) end)
        hook.Add("Think", "SunsetTexturesHD:Congeres", function()
            if not coCg then hook.Remove("Think", "SunsetTexturesHD:Congeres") return end
            fCgFin = SysTime() + CG_BUDGET
            local bOk, sErreur = coroutine.resume(coCg)
            if not bOk then
                ErrorNoHalt("[Congeres] " .. tostring(sErreur) .. "\n")
                coCg = nil
            elseif coroutine.status(coCg) == "dead" then
                coCg = nil
                print(string.format("[Congeres] %d morceau(x) de neige le long des trottoirs (%d ligne(s), %.1f s)",
                    #tCgCases, iCgLignes, SysTime() - nDebut))
            end
        end)
        hook.Add("PostDrawOpaqueRenderables", "SunsetTexturesHD:Congeres", Dessiner)
        return true
    end

    -- tout refaire (passage ajoute, option remise...)
    local function Refaire()
        Arreter()
        Preparer()
    end

    cvars.AddChangeCallback("sunset_congeres", Refaire, "SunsetTexturesHD:Congeres")
    cvars.AddChangeCallback("saisons_textures", function() timer.Simple(0.5, Preparer) end, "SunsetTexturesHD:Congeres")
    hook.Add("SunsetSaisons.Etat", "SunsetTexturesHD:Congeres", function() timer.Simple(1, Preparer) end)
    hook.Add("InitPostEntity", "SunsetTexturesHD:Congeres", function() timer.Simple(5, Preparer) end)

    concommand.Add("sunset_congeres_etat", function()
        local iMesh = 0
        for _, tC in ipairs(tCgCases) do
            if tC.mesh then iMesh = iMesh + 1 end
        end
        print(string.format("[Congeres] %s ; hiver %s, option %s ; preparation %s (%d/%d lignes) ; %d morceau(x), %d dessine(s) pres de toi",
            Voulu() and "actives" or "coupees", (SunsetSaisons and SunsetSaisons.bHiver) and "oui" or "non",
            cvCongeres:GetBool() and "1" or "0", coCg and "en cours" or "finie", iCgFaites, iCgLignes, #tCgCases, iMesh))
    end)
    concommand.Add("sunset_congeres_refaire", Refaire)

    -- Rechargement a chaud (lua refresh) : on detruit les anciens maillages et on repart
    if IsValid(LocalPlayer()) then Refaire() end
end
]=])
A("addons/sunseteasy_tirbut/lua/","sunseteasy_tirbut/cl_tirbut.lua",[=[
--[[
    SunsetEasyRP - Tir au but / Combos (retourne, marteau, Shoryuken, suplex, home run)
    Client : pantins (tireur, et victime des combos), accessoire en main,
    camera exterieure, polices

    Les pantins sont des modeles client que chaque joueur anime a partir de la
    meme horloge (CurTime). Leur posture est construite os par os en
    coordonnees du monde (sh_tirbut.lua), a partir du repere du pantin, donc
    sans dependre des axes locaux des os du modele.
]]--

SunsetTirBut = SunsetTirBut or {}
SunsetTirBut.ScenesClient = SunsetTirBut.ScenesClient or {}
local C = SunsetTirBut.Config
local K = SunsetTirBut.Combo
local Scenes = SunsetTirBut.ScenesClient

local vHaut = Vector(0, 0, 1)
local vCouleurDefaut = Vector(62 / 255, 88 / 255, 106 / 255)

surface.CreateFont("SunsetTirBut_Titre", { font = "Roboto", size = 17, weight = 800, extended = true })
surface.CreateFont("SunsetTirBut_Texte", { font = "Roboto", size = 16, weight = 500, extended = true })

--------------------------------------------------------------------------------
-- Squelette des pantins (appele a chaque construction de leurs os)
--------------------------------------------------------------------------------
local function Descendants(ent)
    if ent.SunsetTirBut_Descendants then return ent.SunsetTirBut_Descendants end
    local n = ent:GetBoneCount()
    local tEnfants = {}
    for i = 0, n - 1 do
        local p = ent:GetBoneParent(i)
        if p and p >= 0 then
            tEnfants[p] = tEnfants[p] or {}
            table.insert(tEnfants[p], i)
        end
    end
    local tRes = {}
    local function Collecter(i, t)
        t[#t + 1] = i
        for _, e in ipairs(tEnfants[i] or {}) do Collecter(e, t) end
    end
    for i = 0, n - 1 do
        tRes[i] = {}
        Collecter(i, tRes[i])
    end
    ent.SunsetTirBut_Descendants = tRes
    return tRes
end

local function TournerOs(ent, sOs, axe, de, vers, deg)
    if math.abs(deg) < 0.01 then return end
    local i = ent:LookupBone(sOs)
    if not i then return end
    local m0 = ent:GetBoneMatrix(i)
    if not m0 then return end
    local Rot = SunsetTirBut.Tourner(axe, de, vers, deg, m0:GetTranslation())
    for _, b in ipairs(Descendants(ent)[i]) do
        local m = ent:GetBoneMatrix(b)
        if m then ent:SetBoneMatrix(b, Rot * m) end
    end
end

-- { champ de posture, os, axe, sens positif de -> vers } ; dans le repere du
-- pantin (av = devant lui, dr = sa droite, haut). Buste d'abord (il emporte
-- bras et tete), puis bras, puis jambes.
local tSquelette = {
    { "buste",   "ValveBiped.Bip01_Spine",      "dr", "haut", "-av" }, -- + = en arriere
    { "torsion", "ValveBiped.Bip01_Spine1",     "haut", "av", "-dr" }, -- + = tourne a gauche
    { "tete",    "ValveBiped.Bip01_Head1",      "dr", "haut", "av" },  -- + = baisse la tete
    { "brasAvG", "ValveBiped.Bip01_L_UpperArm", "dr", "bas",  "av" },  -- bras leve devant
    { "brasG",   "ValveBiped.Bip01_L_UpperArm", "av", "bas",  "-dr" }, -- bras ecarte
    { "coudeG",  "ValveBiped.Bip01_L_Forearm",  "dr", "bas",  "av" },
    { "brasAvD", "ValveBiped.Bip01_R_UpperArm", "dr", "bas",  "av" },
    { "brasD",   "ValveBiped.Bip01_R_UpperArm", "av", "bas",  "dr" },
    { "coudeD",  "ValveBiped.Bip01_R_Forearm",  "dr", "bas",  "av" },
    { "hanche",  "ValveBiped.Bip01_R_Thigh",    "dr", "bas",  "av" },  -- jambe vers l'avant
    { "genou",   "ValveBiped.Bip01_R_Calf",     "dr", "bas",  "-av" }, -- flexion du genou
    { "hancheG", "ValveBiped.Bip01_L_Thigh",    "dr", "bas",  "av" },
    { "genouG",  "ValveBiped.Bip01_L_Calf",     "dr", "bas",  "-av" },
}

local function ConstruireOs(ent)
    local p = ent.SunsetTirBut_Pose
    if not p then return end
    local ang = ent:GetAngles()
    local av, dr, haut = ang:Forward(), ang:Right(), ang:Up()
    local tDir = { av = av, ["-av"] = -av, dr = dr, ["-dr"] = -dr, haut = haut, bas = -haut }
    for _, def in ipairs(tSquelette) do
        local deg = p[def[1]]
        if deg then TournerOs(ent, def[2], tDir[def[3]], tDir[def[4]], tDir[def[5]], deg) end
    end
end

--------------------------------------------------------------------------------
-- Pantins
--------------------------------------------------------------------------------
local function Sequence(ent, sNom, ...)
    local seq = ent:LookupSequence(sNom)
    if seq and seq >= 0 then return seq end
    for _, iAct in ipairs({ ... }) do
        seq = ent:SelectWeightedSequence(iAct)
        if seq and seq >= 0 then return seq end
    end
    return 0
end

local function CreerPantin(sModele, ent, yaw)
    if not sModele or sModele == "" then
        sModele = IsValid(ent) and ent:GetModel() or "models/player/kleiner.mdl"
    end
    local pantin = ClientsideModel(sModele, RENDERGROUP_OPAQUE)
    if not IsValid(pantin) then return end
    pantin:SetAngles(Angle(0, yaw, 0))
    if IsValid(ent) then
        pantin:SetSkin(ent:GetSkin())
        for _, bg in ipairs(ent:GetBodyGroups() or {}) do
            pantin:SetBodygroup(bg.id, ent:GetBodygroup(bg.id))
        end
        if ent.GetPlayerColor then
            local col = ent:GetPlayerColor()
            pantin.GetPlayerColor = function() return col end
        end
    end
    pantin:AddCallback("BuildBonePositions", ConstruireOs)
    pantin.seqRepos = Sequence(pantin, "idle_all_01", ACT_HL2MP_IDLE, ACT_IDLE)
    pantin.seqCourse = Sequence(pantin, "run_all_01", ACT_HL2MP_RUN, ACT_RUN)
    return pantin
end

-- Place et anime un pantin ; bCourse : animation de course, sinon debout
local function Animer(pantin, pos, ang, bCourse, t, pose)
    local seq = bCourse and pantin.seqCourse or pantin.seqRepos
    pantin:SetPos(pos)
    pantin:SetAngles(ang)
    if pantin:GetSequence() ~= seq then pantin:ResetSequence(seq) end
    local cycle = 0
    if bCourse or not pose then
        cycle = (t / math.max(pantin:SequenceDuration(seq), 0.1)) % 1
    end
    pantin:SetCycle(cycle)
    pantin:SetPoseParameter("move_x", bCourse and 1 or 0)
    pantin:SetPoseParameter("move_y", 0)
    pantin.SunsetTirBut_Pose = pose
    pantin:InvalidateBoneCache()
end

local function PoserAuSol(pos)
    local tr = util.TraceLine({
        start = pos + vHaut * 30,
        endpos = pos - vHaut * 60,
        mask = MASK_PLAYERSOLID_BRUSHONLY,
    })
    return tr.Hit and tr.HitPos or pos
end

--------------------------------------------------------------------------------
-- Scenes
--------------------------------------------------------------------------------
local function Supprimer(id)
    local s = Scenes[id]
    if not s then return end
    if IsValid(s.pantin) then s.pantin:Remove() end
    if IsValid(s.pantinV) then s.pantinV:Remove() end
    if IsValid(s.accessoire) then s.accessoire:Remove() end
    Scenes[id] = nil
end


-- SUNSET PERF 22/12/2026 : hors scene, la camera, les mains et les commandes ne lisent plus le NW2Bool a chaque
-- image. bVeille est vrai tant que le joueur local n'est dans aucune scene : le message de debut le leve,
-- CalcView le remet 2 s apres (le NW2Bool a eu le temps d'arriver). Faux au chargement : meme etat qu'avant.
SunsetTirBut.bVeille = false
local fVeilleApres = 0

net.Receive("SunsetTirBut_Debut", function()
    local s = { evenements = {} }
    s.id = net.ReadUInt(16)
    s.type = net.ReadString()
    s.tireur = net.ReadEntity()
    s.victime = net.ReadEntity()
    if s.tireur == LocalPlayer() or s.victime == LocalPlayer() then
        SunsetTirBut.bVeille = false
        fVeilleApres = RealTime() + 2
    end
    local sModeleT = net.ReadString()
    local sModeleV = net.ReadString()
    s.iRag = net.ReadUInt(16)
    s.yaw = net.ReadFloat()
    s.t0 = net.ReadFloat()
    s.depart = net.ReadVector()
    local def = K.Types[s.type]
    if def then
        s.prise = net.ReadVector()
        s.dureeApproche = net.ReadFloat()
        K.Preparer(s)
        local cfg = def.cfg
        s.camCote, s.camDistance, s.camPlongee = cfg.CameraCote, cfg.DistanceCamera, cfg.CameraPlongee
        s.evenements = def.Evenements and def.Evenements(s.T) or {}
    else
        s.appui = net.ReadVector()
        s.posTete = net.ReadVector()
        s.dureeCourse = net.ReadFloat()
        s.T = SunsetTirBut.Temps(s.dureeCourse)
        s.camCote, s.camDistance, s.camPlongee = C.CameraCote, C.DistanceCamera, C.CameraPlongee
        s.evenements = { { t = s.T.frappe + C.Armer, son = C.SonFrappe, pos = s.appui + vHaut * 30, ton = 95 } }
    end

    local ang = Angle(0, s.yaw, 0)
    s.angles = ang
    s.avant = ang:Forward()
    s.droite = ang:Right()

    -- Une scene precedente des memes joueurs ne doit pas rester affichee
    for id, autre in pairs(Scenes) do
        if autre.tireur == s.tireur or autre.victime == s.victime then Supprimer(id) end
    end

    s.pantin = CreerPantin(sModeleT, s.tireur, s.yaw)
    if not IsValid(s.pantin) then return end
    s.pantin:SetPos(s.depart)
    if def then
        s.pantinV = CreerPantin(sModeleV, s.victime, s.yaw + def.yawVictime)
        -- Objet tenu en main droite : simple modele, rien n'est donne au joueur
        if def.Accessoire then
            s.accessoire = ClientsideModel(def.Accessoire.modele, RENDERGROUP_OPAQUE)
            if IsValid(s.accessoire) then s.accessoire:SetNoDraw(true) end
        end
    end

    Scenes[s.id] = s
end)

net.Receive("SunsetTirBut_Fin", function()
    Supprimer(net.ReadUInt(16))
end)

-- Tir au but : placement, course, frappe (la victime est deja un ragdoll)
local function MajTirBut(s, t)
    local T = s.T
    local pos, bCourse, pose
    if t < T.course then
        pos = s.depart
    elseif t < T.frappe then
        local f = (t - T.course) / math.max(s.dureeCourse, 0.01)
        pos, bCourse = LerpVector(f, s.depart, s.appui), true
        t = t - T.course
    else
        pos = s.appui
        pose = SunsetTirBut.Pose(t - T.frappe, s.pose)
        pose.hancheG = pose.genouG * 0.5
        s.pose = pose
    end
    Animer(s.pantin, PoserAuSol(pos), s.angles, bCourse, t, pose)
    s.cibleT = s.pantin:GetPos() + vHaut * 40

    local rag = Entity(s.iRag)
    s.cibleV = IsValid(rag) and rag:WorldSpaceCenter() or s.posTete
end

-- Objet en main droite : dans le prolongement de l'avant-bras, tenu au point
-- acc.prise du modele (le pied-de-biche est dans l'axe Y de son modele)
local function PlacerAccessoire(s, t)
    local acc, prop = s.def.Accessoire, s.accessoire
    if not IsValid(prop) then return end
    local bVisible = t >= s.T[acc.de] and t <= s.T[acc.a]
    prop:SetNoDraw(not bVisible)
    if not bVisible then return end

    local pantin = s.pantin
    local iMain = pantin:LookupBone("ValveBiped.Bip01_R_Hand")
    local iAvantBras = pantin:LookupBone("ValveBiped.Bip01_R_Forearm")
    if not iMain or not iAvantBras then return end
    pantin:SetupBones()
    local mMain, mAvantBras = pantin:GetBoneMatrix(iMain), pantin:GetBoneMatrix(iAvantBras)
    if not mMain or not mAvantBras then return end

    local pMain = mMain:GetTranslation()
    local vAxe = (pMain - mAvantBras:GetTranslation()):GetNormalized()
    local vHautObjet = pantin:GetUp() - vAxe * pantin:GetUp():Dot(vAxe)
    if vHautObjet:LengthSqr() < 0.01 then vHautObjet = pantin:GetForward() - vAxe * pantin:GetForward():Dot(vAxe) end
    vHautObjet:Normalize()
    -- Repere du modele : Y (gauche) = axe de l'avant-bras, Z = vers le haut
    local ang = vAxe:Cross(vHautObjet):AngleEx(vHautObjet)
    local g = acc.prise
    local pPrise = pMain + vAxe * 3
    prop:SetPos(pPrise - ang:Forward() * g.x + ang:Right() * g.y - ang:Up() * g.z)
    prop:SetAngles(ang)
end

-- Combos : approche, puis images cles des deux pantins ; la victime reste un
-- pantin jusqu'a ce que son ragdoll apparaisse au moment du coup
local function MajCombo(s, t)
    local T = s.T

    -- Tireur
    if t < T.saisie then
        local f = T.saisie > 0 and t / T.saisie or 1
        local pos = LerpVector(f, s.depart, s.prise)
        Animer(s.pantin, PoserAuSol(pos), s.angles, T.saisie > 0.15, t, nil)
        s.cibleT = s.pantin:GetPos() + vHaut * 40
    else
        local bassin, ang, pose = K.Tireur(s, t, s.poseT)
        s.poseT = pose
        Animer(s.pantin, K.Origine(bassin, ang), ang, false, t, pose)
        s.cibleT = bassin
    end
    if s.def.Accessoire then PlacerAccessoire(s, t) end

    -- Victime
    local rag = Entity(s.iRag)
    local bRagVisible = IsValid(rag) and not rag:GetNoDraw()
    if IsValid(s.pantinV) and not s.bVictimeCachee then
        if t >= T.impact and (bRagVisible or t > T.impact + 1) then
            s.bVictimeCachee = true
            s.pantinV:SetNoDraw(true)
        else
            local bassin, ang, pose = K.Victime(s, t, s.poseV)
            s.poseV = pose
            Animer(s.pantinV, K.Origine(bassin, ang), ang, false, t, t >= T.saisie and pose or nil)
            s.cibleV = bassin
        end
    end
    if bRagVisible then s.cibleV = rag:WorldSpaceCenter() end
end

hook.Add("Think", "SunsetTirBut_Pantins", function()
    if next(Scenes) == nil then return end
    local tNow = CurTime()
    for id, s in pairs(Scenes) do
        local t = tNow - s.t0

        if t > s.T.finTireur + 0.2 or not IsValid(s.pantin) then
            Supprimer(id)
        else
            -- Couleur du joueur sur son ragdoll
            local rag = Entity(s.iRag)
            if IsValid(rag) and not rag.GetPlayerColor then
                rag.GetPlayerColor = function(self)
                    return self:GetNW2Vector("SunsetTirBut_Couleur", vCouleurDefaut)
                end
            end

            if s.def then MajCombo(s, t) else MajTirBut(s, t) end

            -- Sons (et secousses) aux instants prevus
            for _, ev in ipairs(s.evenements) do
                if not ev.bFait and t >= ev.t then
                    ev.bFait = true
                    if t < ev.t + 0.5 then
                        -- qui : "T" = sur le tireur, "V" = sur la victime ; sinon ev.pos
                        local pos = ev.pos
                        if ev.qui == "T" then pos = s.cibleT elseif ev.qui == "V" then pos = s.cibleV end
                        if pos then
                            sound.Play(ev.son, pos, ev.volume or 75, ev.ton or 100)
                            if ev.secousse then util.ScreenShake(pos, ev.secousse, 10, 0.25, 250) end
                        end
                    end
                end
            end
        end
    end
end)

--------------------------------------------------------------------------------
-- Camera exterieure des deux joueurs
--------------------------------------------------------------------------------
local function SceneDe(ply)
    for _, s in pairs(Scenes) do
        if s.tireur == ply or s.victime == ply then return s end
    end
end

-- Le joueur est gele (Freeze) : le moteur recopie son ancien regard a chaque
-- commande, la souris ne tourne donc plus la vue. La camera a ses propres
-- angles, pilotes directement par la souris, et la molette regle la distance.
local angCamera
local fDistance

local cvSensi = GetConVar("sensitivity")
local cvYaw = GetConVar("m_yaw")
local cvPitch = GetConVar("m_pitch")

hook.Add("InputMouseApply", "SunsetTirBut_Camera", function(cmd, x, y)
    if not angCamera or not SunsetTirBut.Occupe(LocalPlayer()) then return end
    local fSensi = cvSensi and cvSensi:GetFloat() or 3
    angCamera.p = math.Clamp(angCamera.p + y * fSensi * (cvPitch and cvPitch:GetFloat() or 0.022), -89, 89)
    angCamera.y = angCamera.y - x * fSensi * (cvYaw and cvYaw:GetFloat() or 0.022)
    return true
end)

hook.Add("PlayerBindPress", "SunsetTirBut_Camera", function(ply, sBind, bAppui)
    if not bAppui or not angCamera or not SunsetTirBut.Occupe(ply) then return end
    if sBind:find("invprev", 1, true) then
        fDistance = math.max((fDistance or C.DistanceCamera) - 20, 60)
        return true
    elseif sBind:find("invnext", 1, true) then
        fDistance = math.min((fDistance or C.DistanceCamera) + 20, 400)
        return true
    end
end)

hook.Add("CalcView", "SunsetTirBut_Camera", function(ply, origin, angles, fov)
    if SunsetTirBut.bVeille then return end
    if not SunsetTirBut.Occupe(ply) then
        angCamera, fDistance = nil, nil
        if RealTime() >= fVeilleApres then SunsetTirBut.bVeille = true end
        return
    end
    local s = SceneDe(ply)
    if not s then return end

    -- Depart : regard du joueur, decale sur le cote et un peu plus haut
    if not angCamera then
        angCamera = Angle(math.Clamp(angles.p + s.camPlongee, -89, 89), angles.y + s.camCote, 0)
        fDistance = s.camDistance
    end

    local cible
    if s.tireur == ply then
        cible = s.cibleT or s.depart + vHaut * 40
    else
        cible = s.cibleV or s.depart + vHaut * 40
    end

    local angCam = Angle(angCamera.p, angCamera.y, 0)

    local tr = util.TraceHull({
        start = cible,
        endpos = cible - angCam:Forward() * (fDistance or s.camDistance),
        mins = Vector(-5, -5, -5),
        maxs = Vector(5, 5, 5),
        mask = MASK_SOLID_BRUSHONLY,
    })
    return { origin = tr.HitPos, angles = angCam, fov = fov, drawviewer = false }
end)

hook.Add("PreDrawViewModel", "SunsetTirBut_Camera", function()
    if SunsetTirBut.bVeille then return end
    if SunsetTirBut.Occupe(LocalPlayer()) then return true end
end)
]=])
A("addons/sunseteasy_tirbut/lua/","sunseteasy_tirbut/sh_combo_homerun.lua",[=[
--[[
    SunsetEasyRP - Combo : home run
    Le tireur attrape la victime par les epaules, flechit et la lance en l'air
    devant lui (elle fait un salto arriere). Un pied-de-biche apparait dans sa
    main (modele seul, aucune arme donnee) : il arme sur l'epaule, frappe a
    l'horizontale quand elle redescend, et l'envoie en cloche sur sa gauche.
]]--

local K = SunsetTirBut.Combo
local CH = SunsetTirBut.Config.HomeRun
local HB = K.HauteurBassin
local Cle = K.Cle

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.empoigne = T.saisie + CH.Empoigne
    T.lacher = T.empoigne + CH.Soulever
    T.impact = T.lacher + CH.Vol               -- la batte touche la victime
    T.garde = T.lacher + 0.25                  -- batte armee sur l'epaule
    T.elan = math.max(T.garde, T.impact - CH.Elan)
    T.finSwing = T.impact + CH.Accompagner
    T.pose = T.finSwing + CH.Pose
    T.debout = T.pose + CH.Retour
    T.finTireur = T.debout + CH.PoseApres
    return T
end

local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)
    -- Empoigne les epaules, flechit, lance vers le haut
    Cle(c, T.empoigne, { brasAv = 60, coude = 30, buste = -8 })
    Cle(c, T.empoigne + CH.Soulever * 0.4, { hz = HB - 6, jambes = { 30, 60 }, brasAv = 55, coude = 60, buste = -12 })
    Cle(c, T.lacher, { hz = HB + 2, jambes = { 0, 0 }, brasAv = 150, coude = 10, buste = 8 })
    -- Garde : buste tourne a droite, batte sur l'epaule droite, bras gauche en travers
    Cle(c, T.garde, { hz = HB - 2, jambes = { 15, 25 }, buste = -5, torsion = -80,
        brasAvD = 60, coudeD = 110, brasD = 0, brasAvG = 70, coudeG = 100, brasG = -35 })
    Cle(c, T.elan, {})
    -- Frappe : le buste pivote, les bras se tendent devant
    Cle(c, T.impact, { mode = "lineaire", torsion = 0, brasAvD = 90, coudeD = 0, brasAvG = 85, coudeG = 10, brasG = -20, buste = 0 })
    -- Accompagne vers la gauche, puis admire son coup
    Cle(c, T.finSwing, { mode = "freine", torsion = 100, brasAvD = 75, coudeD = 20, brasAvG = 70, coudeG = 30, brasG = -10, buste = 5 })
    Cle(c, T.pose, {})
    Cle(c, T.debout, { hz = HB, torsion = 0, brasAv = 0, bras = 0, coude = 0, jambes = { 0, 0 }, buste = 0 })
    Cle(c, T.finTireur, {})
    return c
end

-- Victime face au tireur : lancee en l'air, salto arriere, redescend sur la batte
local function ClesVictime(T)
    local D = CH.DistancePrise
    local c = {}
    K.Debout(c, 0, D)
    Cle(c, T.saisie, {})
    Cle(c, T.empoigne, { hx = D - 1, buste = -15, brasAv = 25, coude = 30 })
    Cle(c, T.empoigne + CH.Soulever * 0.4, { hz = HB - 2 })
    Cle(c, T.lacher, { hx = D + 2, hz = HB + 24, p = -15, buste = 0, brasAv = 60, bras = 30, jambes = { 10, 30 } })
    -- En boule au moment de la frappe, apres un tour complet
    Cle(c, T.impact, { p = -360, brasAv = 40, bras = 50, coude = 20, jambes = { 30, 60 } })
    Cle(c, T.finTireur + 1, {})
    return c
end

-- La batte (bras droit tendu devant, depuis l'epaule droite) passe la
local function PointFrappe(s)
    return K.Point(s, CH.PointFrappe.av, CH.PointFrappe.gauche, CH.PointFrappe.haut, 0)
end

K.Enregistrer("homerun", {
    cfg = CH,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    vol = "lacher",
    PointFrappe = PointFrappe,
    -- La batte balaie de droite a gauche : la victime part sur la gauche, en cloche
    Vitesse = function(s) return K.Vecteur(s, CH.Vitesse.av, CH.Vitesse.gauche, CH.Vitesse.haut) end,
    Place = {},
    Accessoire = { modele = CH.Batte, de = "garde", a = "debout", prise = CH.PriseBatte },
    Evenements = function(T)
        return {
            { t = T.empoigne, son = CH.SonEmpoigne, qui = "V" },
            { t = T.lacher, son = CH.SonLancer, qui = "V", ton = 90 },
            { t = T.impact - 0.12, son = SunsetTirBut.Config.SonFrappe, qui = "T", ton = 80 },
            { t = T.impact, son = CH.SonBatte, qui = "V", volume = 90, ton = 95, secousse = 4 },
        }
    end,
})
]=])
A("addons/sunseteasy_tirbut/lua/","sunseteasy_tirbut/sh_combo_marteau.lua",[=[
--[[
    SunsetEasyRP - Combo : lancer du marteau
    Le tireur se baisse, attrape la victime par les chevilles et la bascule tete
    en bas, puis tourne sur lui-meme de plus en plus vite : la victime monte a
    l'horizontale autour de lui. Il la lache : elle part en spirale, sur sa
    gauche (sens de rotation).
]]--

local K = SunsetTirBut.Combo
local CM = SunsetTirBut.Config.Marteau
local HB = K.HauteurBassin
local Cle = K.Cle

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.attrape = T.saisie + CM.Attrape
    T.bascule = T.attrape + CM.Bascule
    T.impact = T.bascule + CM.DureeTours       -- lacher
    T.finTours = T.impact + CM.Freinage
    T.finTireur = T.finTours + CM.PoseApres
    return T
end

-- Rotation sur place : acceleree jusqu'au lacher, puis un dernier tour freine
-- qui le ramene face a son axe de depart
local function Tour(T, t)
    local fTours = 360 * CM.Tours
    if t <= T.bascule then return 0 end
    if t <= T.impact then
        local f = (t - T.bascule) / CM.DureeTours
        return fTours * f * f
    end
    if t <= T.finTours then
        local f = (t - T.impact) / CM.Freinage
        return fTours + 360 * (1 - (1 - f) * (1 - f))
    end
    return fTours + 360
end

local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)
    -- Accroupi, les mains aux chevilles
    Cle(c, T.attrape, { hx = 8, hz = HB - 8, buste = -45, brasAv = 35, coude = 0, jambes = { 40, 70 } })
    -- Se redresse en levant les chevilles au-dessus de ses epaules
    Cle(c, T.bascule, { hx = 0, hz = HB, buste = 8, brasAv = 110, jambes = { 0, 0 } })
    -- Pendant les tours : bras tendus, penche en arriere pour faire contrepoids
    Cle(c, T.bascule + CM.DureeTours * 0.4, { brasAv = 85, buste = 15, p = -5, jambes = { 10, 20 } })
    Cle(c, T.impact, { brasAv = 80, buste = 18, p = -8 })
    -- Lacher : bras qui s'ouvrent, puis retour au calme
    Cle(c, T.impact + 0.15, { brasAv = 60, bras = 50, buste = 5, p = 0 })
    Cle(c, T.finTours, { brasAv = 0, bras = 0, buste = 0, jambes = { 0, 0 } })
    Cle(c, T.finTireur, {})
    return c
end

-- Victime face au tireur ; basculee en arriere elle a la tete vers l'exterieur,
-- les pieds dans les mains du tireur
local function ClesVictime(T)
    local c = {}
    K.Debout(c, 0, CM.DistancePrise)
    Cle(c, T.saisie, {})
    Cle(c, T.attrape, { brasAv = 40, coude = 30, buste = -5 })
    -- Pendue tete en bas
    Cle(c, T.bascule, { hx = 33, hz = HB - 8, p = -160, brasAv = 160, bras = 20, coude = 10, buste = 0, tete = -20 })
    -- Monte a l'horizontale avec la vitesse
    Cle(c, T.bascule + CM.DureeTours * 0.4, { hx = 52, hz = HB + 14, p = -105, brasAv = 170 })
    Cle(c, T.impact, { hx = 52, hz = HB + 22, p = -90, brasAv = 175, bras = 15 })
    Cle(c, T.finTireur + 1, {})
    return c
end

-- Place autour de lui pour faire tourner la victime
local tPlace = {}
for i = 0, 7 do
    local a = math.rad(i * 45)
    tPlace[#tPlace + 1] = { av = math.cos(a) * CM.Rayon, gauche = math.sin(a) * CM.Rayon, haut = 50,
        msg = "Pas assez de place autour de toi pour faire tourner ce joueur." }
end

K.Enregistrer("marteau", {
    cfg = CM,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    Tour = Tour,
    victimeTourne = true,
    -- Au lacher, la rotation est revenue a l'axe de depart : la victime est
    -- devant et file vers la gauche
    Vitesse = function(s) return K.Vecteur(s, CM.Vitesse.av, CM.Vitesse.gauche, CM.Vitesse.haut) end,
    Place = tPlace,
    Evenements = function(T)
        local tEv = { { t = T.attrape, son = CM.SonAttrape, qui = "V" } }
        for n = 1, CM.Tours - 1 do
            tEv[#tEv + 1] = { t = T.bascule + CM.DureeTours * math.sqrt(n / CM.Tours), son = CM.SonTour, qui = "V", ton = 85 + n * 10 }
        end
        tEv[#tEv + 1] = { t = T.impact - 0.05, son = CM.SonLacher, qui = "V", volume = 80, ton = 110 }
        return tEv
    end,
})
]=])
A("addons/sunseteasy_tirbut/lua/","sunseteasy_tirbut/sh_combo_retourne.lua",[=[
--[[
    SunsetEasyRP - Combo : coup de pied retourne
    Saisie par les epaules, deux genoux dans le ventre, lancer juste au-dessus
    du tireur, retourne acrobatique : la victime part derriere lui.
]]--

local K = SunsetTirBut.Combo
local CR = SunsetTirBut.Config.Retourne
local HB = K.HauteurBassin
local Cle = K.Cle

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.genou1 = T.saisie + CR.Saisie
    T.genou2 = T.genou1 + CR.Genou
    T.soulever = T.genou2 + CR.Genou
    T.lacher = T.soulever + CR.Soulever
    T.impact = T.lacher + CR.Vol
    T.saut = math.max(T.lacher, T.impact - CR.Saut)
    T.chute = T.impact + CR.Accompagner
    T.sol = T.chute + CR.Chute
    T.releve = T.sol + CR.AuSol
    T.debout = T.releve + CR.Releve
    T.finTireur = T.debout + CR.PoseApres
    T.impactsGenou = { T.genou1 + CR.GenouImpact, T.genou2 + CR.GenouImpact }
    return T
end

local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)

    -- Saisie puis deux coups de genou droit, les mains sur les epaules
    for _, Tg in ipairs({ T.genou1, T.genou2 }) do
        local Ti = Tg + CR.GenouImpact
        Cle(c, Tg, { hz = HB, hanche = 0, genou = 0, genouG = 5, buste = -8, brasAv = 60, coude = 30 })
        Cle(c, Ti, { hz = HB + 2, hanche = 95, genou = 115, genouG = 12, buste = 4, brasAv = 50, coude = 45 })
        Cle(c, Ti + 0.06, {})
        Cle(c, Tg + CR.Genou, { hz = HB, hanche = 0, genou = 0, genouG = 5, buste = -8, brasAv = 60, coude = 30 })
    end

    -- Flexion, puis lancer au-dessus de la tete
    Cle(c, T.soulever + CR.Soulever * 0.4, { hz = HB - 6, jambes = { 30, 60 }, brasAv = 55, coude = 60, buste = -12 })
    Cle(c, T.lacher, { hz = HB + 2, jambes = { 0, 0 }, brasAv = 165, coude = 10, buste = 12 })

    -- Appel, saut en basculant en arriere : jambe gauche d'abord, puis la droite
    -- fouette par-dessus (ciseau)
    Cle(c, T.saut, { hz = HB - 6, jambes = { 35, 70 }, brasAv = 25, bras = 30, coude = 30, buste = -10 })
    Cle(c, T.saut + (T.impact - T.saut) * 0.5, { hx = -3, hz = HB + 16, p = -45, hanche = 5, genou = 30,
        hancheG = 100, genouG = 25, brasAv = 20, bras = 60, coude = 20, buste = 0 })
    Cle(c, T.impact, { hx = -6, hz = HB + 24, p = -95, hanche = 125, genou = 5, hancheG = 40, genouG = 30,
        brasAv = 0, bras = 80, coude = 15, buste = 5 })
    Cle(c, T.chute, { hx = -8, hz = HB + 21, p = -100, hanche = 145, genou = 5, hancheG = 25, genouG = 20 })

    -- Retombe sur le dos, puis se releve d'un coup de reins
    Cle(c, T.sol, { mode = "chute", hx = -10, hz = 10, p = -90, jambes = { 25, 30 }, bras = 65, buste = 0 })
    Cle(c, T.releve, {})
    Cle(c, T.releve + CR.Releve * 0.4, { hz = 14, p = -110, jambes = { 115, 110 }, brasAv = 150, bras = 20, coude = 60 })
    Cle(c, T.releve + CR.Releve * 0.75, { hz = HB + 4, p = -20, jambes = { 45, 80 }, brasAv = 40, bras = 30, coude = 30 })
    Cle(c, T.debout, { hz = HB, p = 0, jambes = { 0, 0 }, brasAv = 0, bras = 0, coude = 0, buste = 0 })
    Cle(c, T.finTireur, {})
    return c
end

-- Victime tournee vers le tireur : pour elle, p > 0 = penchee vers lui
local function ClesVictime(T)
    local D = CR.DistancePrise
    local c = {}
    K.Debout(c, 0, D)
    Cle(c, T.saisie, {})

    -- Tiree vers le tireur et pliee en avant ; chaque genou la souleve et la plie
    Cle(c, T.genou1, { hx = D - 1, buste = -40, tete = 15, brasAv = 15, coude = 10 })
    for _, Tg in ipairs({ T.genou1, T.genou2 }) do
        local Ti = Tg + CR.GenouImpact
        Cle(c, Ti - 0.02, {})
        Cle(c, Ti + 0.05, { hx = D + 1, hz = HB + 5, buste = -62, tete = 25, jambes = { 25, 45 }, brasAv = 45, coude = 85 })
        Cle(c, Tg + CR.Genou, { hx = D - 1, hz = HB, buste = -48, tete = 18, jambes = { 10, 20 }, brasAv = 35, coude = 75 })
    end

    -- Soulevee puis lancee : elle bascule tete la premiere au-dessus du tireur
    Cle(c, T.soulever + CR.Soulever * 0.4, { hz = HB - 2, p = 5 })
    Cle(c, T.lacher, { hx = 14, hz = 72, p = 35, buste = -20, tete = 10, brasAv = 20, coude = 40, jambes = { 15, 30 } })
    -- Au moment du retourne : a plat, face vers le sol, corps droit (c'est la
    -- pose que reprend le ragdoll)
    Cle(c, T.impact, { p = 90, buste = 0, tete = 0, brasAv = 0, bras = 30, coude = 10, jambes = { 0, 0 } })
    Cle(c, T.finTireur + 1, {})
    return c
end

-- Le pied du tireur, d'apres sa pose au moment du retourne
local function PointFrappe(s)
    local e = K.Etat(s.clesT, s.T.impact)
    local bassin = K.Point(s, e.hx, e.hy, e.hz, 0)
    return bassin + K.DirectionJambe(s, e) * CR.LongueurJambe + Vector(0, 0, CR.EpaisseurVictime)
end

K.Enregistrer("retourne", {
    cfg = CR,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    vol = "lacher",
    PointFrappe = PointFrappe,
    Vitesse = function(s) return K.Vecteur(s, -CR.ForceArriere, 0, CR.ForceHaut) end,
    Place = {
        { av = -CR.PlaceDerriere, haut = 100, depuis = 90, msg = "Pas assez de place derriere toi." },
    },
    Evenements = function(T)
        local tEv = {}
        for _, Ti in ipairs(T.impactsGenou) do
            tEv[#tEv + 1] = { t = Ti, son = CR.SonsGenou[math.random(#CR.SonsGenou)], qui = "V", volume = 80, ton = math.random(95, 105), secousse = 3 }
        end
        tEv[#tEv + 1] = { t = T.lacher, son = CR.SonLancer, qui = "V", ton = 90 }
        tEv[#tEv + 1] = { t = T.impact - 0.08, son = SunsetTirBut.Config.SonFrappe, qui = "T", ton = 90 }
        tEv[#tEv + 1] = { t = T.sol, son = CR.SonChute, qui = "T", secousse = 2 }
        return tEv
    end,
})
]=])
A("addons/sunseteasy_tirbut/lua/","sunseteasy_tirbut/sh_combo_shoryuken.lua",[=[
--[[
    SunsetEasyRP - Combo : Shoryuken
    Garde, direct du gauche, direct du droit (la tete de la victime part en
    arriere a chaque coup), puis accroupi et uppercut saute en vrille, genou
    gauche leve : la victime part a la verticale et retombe du ciel plus loin.
]]--

local K = SunsetTirBut.Combo
local CS = SunsetTirBut.Config.Shoryuken
local HB = K.HauteurBassin
local Cle = K.Cle

local GARDE = { hz = HB - 2, brasAv = 55, coude = 115, bras = 10, buste = -5, jambes = { 15, 25 }, torsion = 0 }
local function Garde(v)
    local t = table.Copy(GARDE)
    for k, x in pairs(v or {}) do t[k] = x end
    return t
end

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.coup1 = T.saisie + CS.Garde
    T.coup2 = T.coup1 + CS.Coup
    T.accroupi = T.coup2 + CS.Coup
    T.impact = T.accroupi + CS.Accroupi       -- le poing touche le menton
    T.sommet = T.impact + CS.Montee
    T.sol = T.sommet + CS.Chute
    T.debout = T.sol + CS.Reception
    T.finTireur = T.debout + CS.PoseApres
    T.impactsCoups = { T.coup1 + CS.CoupImpact, T.coup2 + CS.CoupImpact }
    return T
end

-- Vrille : un tour complet pendant la montee
local function Tour(T, t)
    if t <= T.impact then return 0 end
    if t >= T.sommet then return 360 end
    local f = (t - T.impact) / (T.sommet - T.impact)
    return 360 * (1 - (1 - f) * (1 - f))
end

local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)
    Cle(c, T.coup1, Garde())
    -- Direct du gauche : l'epaule droite recule
    Cle(c, T.coup1 + CS.CoupImpact, Garde({ brasAvG = 100, coudeG = 0, brasG = -10, torsion = -15 }))
    Cle(c, T.coup2, Garde())
    -- Direct du droit
    Cle(c, T.coup2 + CS.CoupImpact, Garde({ brasAvD = 100, coudeD = 0, brasD = -10, torsion = 25 }))
    Cle(c, T.accroupi, Garde())
    -- Accroupi, bras droit arme en bas, buste tourne pour prendre de l'elan
    Cle(c, T.impact - 0.06, { hz = HB - 11, jambes = { 55, 95 }, brasAvD = -25, coudeD = 30, torsion = -35, buste = -18 })
    -- Le poing monte dans le menton, genou gauche leve
    Cle(c, T.impact, { hz = HB + 6, hanche = 5, genou = 10, hancheG = 70, genouG = 100,
        brasAvD = 80, coudeD = 10, brasD = -15, torsion = 0, buste = 0 })
    -- Sommet : bras droit tendu vers le ciel
    Cle(c, T.sommet, { mode = "freine", hz = HB + 45, brasAvD = 178, coudeD = 0, brasD = 0, brasAvG = 20, coudeG = 90,
        hanche = 10, genou = 15, hancheG = 80, genouG = 110 })
    -- Retombe accroupi
    Cle(c, T.sol, { mode = "chute", hz = HB - 6, jambes = { 40, 70 }, brasAvD = 40, coudeD = 30, brasAvG = 20, coudeG = 60 })
    Cle(c, T.debout, { hz = HB, jambes = { 0, 0 }, brasAv = 0, bras = 0, coude = 0 })
    Cle(c, T.finTireur, {})
    return c
end

local function ClesVictime(T)
    local D = CS.DistancePrise
    local c = {}
    K.Debout(c, 0, D)
    Cle(c, T.saisie, {})
    Cle(c, T.coup1, { brasAv = 20, coude = 50 })
    -- Chaque coup : la tete part en arriere, le buste suit
    for _, Tc in ipairs({ T.coup1, T.coup2 }) do
        local Ti = Tc + CS.CoupImpact
        Cle(c, Ti - 0.02, {})
        Cle(c, Ti + 0.05, { hx = D + 2, tete = -35, buste = 12 })
        Cle(c, Tc + CS.Coup, { hx = D + 1, tete = -8, buste = 3 })
    end
    -- Sonnee, bras baisses : c'est cette pose que reprend le ragdoll
    Cle(c, T.impact - 0.06, { tete = -10, buste = 0, brasAv = 10, coude = 30, jambes = { 5, 10 } })
    Cle(c, T.finTireur + 1, {})
    return c
end

K.Enregistrer("shoryuken", {
    cfg = CS,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    Tour = Tour,
    Vitesse = function(s) return K.Vecteur(s, CS.Vitesse.av, CS.Vitesse.gauche, CS.Vitesse.haut) end,
    Place = {},
    Evenements = function(T)
        local tEv = {}
        for _, Ti in ipairs(T.impactsCoups) do
            tEv[#tEv + 1] = { t = Ti, son = CS.SonsCoup[math.random(#CS.SonsCoup)], qui = "V", volume = 80, ton = math.random(100, 115), secousse = 2 }
        end
        tEv[#tEv + 1] = { t = T.impact - 0.1, son = CS.SonUppercut, qui = "T", ton = 120 }
        tEv[#tEv + 1] = { t = T.sol, son = CS.SonReception, qui = "T" }
        return tEv
    end,
})
]=])
A("addons/sunseteasy_tirbut/lua/","sunseteasy_tirbut/sh_combo_suplex.lua",[=[
--[[
    SunsetEasyRP - Combo : suplex allemand
    Le tireur passe derriere la victime (elle lui tourne le dos), la ceinture
    par la taille, flechit, la souleve et bascule en pont arriere : la tete de
    la victime est plantee dans le sol derriere lui, et elle rebondit au loin
    comme une balle. Il tient le pont un instant, puis se releve.
]]--

local K = SunsetTirBut.Combo
local CX = SunsetTirBut.Config.Suplex
local HB = K.HauteurBassin
local Cle = K.Cle

local function Temps(dureeApproche)
    local T = {}
    T.saisie = dureeApproche
    T.ceinture = T.saisie + CX.Ceinture
    T.flexion = T.ceinture + CX.Flexion
    T.p1 = T.flexion + CX.Pont / 3
    T.p2 = T.p1 + CX.Pont / 3
    T.impact = T.p2 + CX.Pont / 3             -- la tete touche le sol
    T.tenu = T.impact + CX.Tenu
    T.debout = T.tenu + CX.Releve
    T.finTireur = T.debout + CX.PoseApres
    return T
end

-- Pour garder les pieds a plat quand le corps bascule de p degres, la hanche
-- se plie d'autant (jambes a la verticale)
local function ClesTireur(T)
    local c = {}
    K.Debout(c, T.saisie, 0)
    -- Bras autour de la taille
    Cle(c, T.ceinture, { brasAv = 45, coude = 15, bras = -8, buste = -5 })
    Cle(c, T.flexion, { hz = HB - 6, jambes = { 35, 70 }, buste = -10 })
    -- Souleve (sur la pointe des pieds), puis cambre en arriere jusqu'au sol
    Cle(c, T.p1, { mode = "lineaire", hz = HB + 6, p = -15, hanche = -15, hancheG = -15, genou = 0, genouG = 0, buste = 5 })
    Cle(c, T.p2, { mode = "lineaire", hz = HB + 4, p = -60, hanche = -60, hancheG = -60, genou = 20, genouG = 20, buste = 30 })
    Cle(c, T.impact, { mode = "lineaire", hx = -5, hz = HB - 8, p = -120, hanche = -95, hancheG = -95, genou = 60, genouG = 60, buste = 45 })
    -- Tient le pont, lache, puis se redresse
    Cle(c, T.tenu, { brasAv = 20, bras = 30, coude = 10 })
    Cle(c, T.tenu + CX.Releve * 0.5, { hx = -3, hz = HB - 4, p = -55, hanche = -50, hancheG = -50, genou = 30, genouG = 30, buste = 20 })
    Cle(c, T.debout, { hx = 0, hz = HB, p = 0, jambes = { 0, 0 }, buste = 0, brasAv = 0, bras = 0, coude = 0 })
    Cle(c, T.finTireur, {})
    return c
end

-- Victime dos au tireur (meme orientation que lui) : p < 0 = basculee en
-- arriere, par-dessus lui
local function ClesVictime(T)
    local c = {}
    K.Debout(c, 0, CX.DistancePrise)
    Cle(c, T.saisie, {})
    Cle(c, T.ceinture, { brasAv = 25, coude = 40, tete = -10 })
    Cle(c, T.flexion, {})
    -- Arc au-dessus du tireur, dos en premier, jusqu'a la tete au sol
    Cle(c, T.p1, { mode = "lineaire", hx = CX.DistancePrise - 2, hz = HB + 14, p = -12, jambes = { 10, 25 }, brasAv = 50, bras = 30 })
    Cle(c, T.p2, { mode = "lineaire", hx = 0, hz = HB + 34, p = -75, brasAv = 100, bras = 40 })
    Cle(c, T.impact, { mode = "lineaire", hx = -30, hz = HB - 7, p = -150, brasAv = 150, bras = 30, jambes = { 10, 20 }, tete = 0 })
    Cle(c, T.finTireur + 1, {})
    return c
end

K.Enregistrer("suplex", {
    cfg = CX,
    yawVictime = 0,
    Temps = Temps,
    ClesTireur = ClesTireur,
    ClesVictime = ClesVictime,
    -- Rebondit vers l'arriere du tireur, et vers le haut
    Vitesse = function(s) return K.Vecteur(s, CX.Vitesse.av, CX.Vitesse.gauche, CX.Vitesse.haut) end,
    Place = {
        { av = -CX.PlaceDerriere, haut = 20, msg = "Pas assez de place derriere toi pour le suplex." },
    },
    Evenements = function(T)
        return {
            { t = T.ceinture, son = CX.SonCeinture, qui = "V" },
            { t = T.p1, son = CX.SonSouleve, qui = "V", ton = 90 },
            { t = T.impact, son = CX.SonSol, qui = "T", volume = 90, ton = 90, secousse = 6 },
        }
    end,
})
]=])

