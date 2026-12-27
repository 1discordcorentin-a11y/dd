-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_3f87f002a7f3.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_conteneur/lua/","sunseteasy_conteneur/sh_config.lua",[=[
--[[
    SunsetEasyRP - Braquage de conteneur
    Configuration (partagee serveur / client)

    L'adresse du webhook Discord n'est PAS ici (ce fichier est envoye aux
    joueurs) : elle est dans sv_config_prive.lua, lu par le serveur seulement.
]]--

SunsetConteneur = SunsetConteneur or {}
SunsetConteneur.Config = SunsetConteneur.Config or {}
local C = SunsetConteneur.Config

-- ---------------------------------------------------------------------------
-- Horaires : un conteneur toutes les 25 min, de 17h00 a minuit
-- (17h00, 17h25, 17h50 ... 23h40 ; aucun apres 00h00)
-- ---------------------------------------------------------------------------
C.HeureDebut = 17            -- heure du premier conteneur
C.HeureFin = 24              -- plus aucun conteneur a partir de cette heure (24 = minuit)
C.Intervalle = 25            -- minutes entre deux conteneurs
C.HeureDeParis = true        -- true : heure de Paris calculee depuis l'heure UTC (ete / hiver compris),
                             -- quelle que soit l'horloge du serveur (le serveur est en UTC : il affichait
                             -- 8h55 au lieu de 10h55 le 25/09/2026)
C.DecalageHoraire = 0        -- seulement si HeureDeParis = false : heures ajoutees a l'horloge du serveur
                             -- (verifier avec la commande conteneur_statut)
C.JoueursMin = 1             -- joueurs connectes minimum pour qu'un conteneur arrive
C.DureeVie = 20 * 60         -- conteneur jamais force : il repart au bout de 20 min
C.DureeVieOuvert = 5 * 60    -- conteneur ouvert mais mallette jamais prise : il repart au bout de 5 min
C.DelaiDisparition = 5 * 60  -- apres le pillage, le conteneur (ouvert, mallette vide) disparait au bout de 5 min

-- ---------------------------------------------------------------------------
-- Braquage
-- ---------------------------------------------------------------------------
C.DureeDecoupe = 15          -- secondes de disqueuse (E maintenu) pour couper le cadenas
C.DureeMallette = 3          -- secondes (E maintenu) pour forcer la mallette
C.GarderProgression = false  -- true : une decoupe interrompue repart d'ou elle en etait
C.PoliciersMin = 0           -- policiers connectes minimum pour pouvoir braquer (0 = aucun)
C.PlacerDecoupeur = true     -- le joueur est place face au cadenas (pose de la disqueuse)
C.CameraDecoupe = true       -- vue a la 3e personne pendant la decoupe (facon GTA)

-- Qui est concerne par le conteneur : annonces (chat, barre d'infos, capsule du bas, GPS F2)
-- ET droit de le braquer. Categories du menu F4 (SF4.Config.JobsList) ; pour un metier absent
-- du F4, sa categorie DarkRP. Demande du user (25/09/2026) : rien pour Mairie, Police & Pompier,
-- Services Publics, Fun et Legal, SAUF le Citoyen (range dans "Légal" au F4).
C.CategoriesExclues = {
    ["Mairie"] = true,
    ["Police & Pompier"] = true, ["Police"] = true,
    ["Services Publics"] = true, ["Service Publique"] = true,   -- ancien nom, au cas ou
    ["Fun"] = true,
    ["Légal"] = true,
}
C.MetiersToujoursInclus = { ["Citoyen"] = true }   -- noms exacts, prioritaires sur les categories
C.MetiersExclus = {}                               -- noms exacts a exclure en plus
C.AlerteBraquage = true      -- les joueurs concernes voient "BRAQUAGE EN COURS" quand la decoupe commence
C.GagnantPourTous = true     -- true : tout le serveur voit dans le chat qui a gagne et son gain
                             -- false : seulement les joueurs concernes (+ le gagnant)
-- Metiers comptes comme policiers pour C.PoliciersMin
C.MetiersPolice = { ["Policier"] = true, ["*VIP* Chef de Police"] = true }

-- ---------------------------------------------------------------------------
-- Lots (tires au moment ou la mallette s'ouvre, jamais avant)
-- poids = chance en % ; argent = { min, max } (arrondi a 500) ; suncoins = en plus
-- ---------------------------------------------------------------------------
C.Raretes = {
    { id = "commun",     nom = "Commun",     poids = 62,   argent = { 25000, 50000 },   couleur = Color(190, 200, 218) },
    { id = "rare",       nom = "Rare",       poids = 28.2, argent = { 50000, 100000 },  couleur = Color(84, 156, 255) },
    { id = "epique",     nom = "Épique",     poids = 9,    argent = { 100000, 150000 }, couleur = Color(182, 102, 255) },
    { id = "legendaire", nom = "Légendaire", poids = 0.8,  argent = { 100000, 100000 }, suncoins = 100, couleur = Color(255, 196, 64) },
}

-- ---------------------------------------------------------------------------
-- Outil et commandes staff
-- ---------------------------------------------------------------------------
C.EditRanks = { ["superadmin"] = true, ["fondateur"] = true, ["responsablestaff"] = true }
C.PointsFile = "sunseteasy_conteneur/points_%s.json"   -- dans data/, %s = nom de la carte

-- ---------------------------------------------------------------------------
-- HUD
-- ---------------------------------------------------------------------------
C.ToucheGPS = KEY_F2         -- touche pour mettre / retirer le GPS vers le conteneur
C.GPSCacheDistance = 250     -- le repere GPS disparait une fois sur place
C.HUDOuvertDuree = 25        -- secondes pendant lesquelles la capsule du bas est depliee
C.DelaiPopup = 1.4           -- le pop-up du gain attend que la mallette soit grande ouverte (secondes)
C.DureePopup = 5             -- duree maximale d'affichage du pop-up de gain, en secondes

-- Couleurs du HUD (charte Sunset : bleu nuit + degrade orange / rose)
C.Couleurs = {
    Fond = Color(13, 16, 36, 228),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Ambre = Color(255, 177, 85),
    Orange = Color(255, 122, 72),
    Rouge = Color(255, 77, 109),
    Vert = Color(46, 230, 168),
    Vide = Color(52, 55, 72),
}

-- ---------------------------------------------------------------------------
-- Modeles (faits maison, signes SUNSET EASYRP)
-- ---------------------------------------------------------------------------
C.Modele = "models/sunseteasy_conteneur/conteneur.mdl"
C.ModeleMallette = "models/sunseteasy_conteneur/mallette.mdl"
C.ModeleCadenas = "models/sunseteasy_conteneur/cadenas.mdl"
C.ModeleDisqueuse = "models/sunseteasy_conteneur/disqueuse.mdl"
]=])
A("addons/sunseteasy_conteneur/lua/","sunseteasy_conteneur/sh_conteneur.lua",[=[
--[[
    SunsetEasyRP - Braquage de conteneur
    Partage : reperes du modele, etats, visee, pose du joueur a la disqueuse

    Tous les reperes sont dans le repere du conteneur (X = cote des portes,
    origine au sol au centre) et correspondent au modele genere par
    _sources/sunseteasy_conteneur/build_modeles.py (atlas.py) : a changer
    ensemble si le modele change.
]]--

local C = SunsetConteneur.Config

SunsetConteneur.CLASSE = "sunseteasy_conteneur"

-- Etats du conteneur
SunsetConteneur.FERME = 0        -- cadenas en place
SunsetConteneur.OUVERTURE = 1    -- cadenas coupe, les portes s'ouvrent
SunsetConteneur.OUVERT = 2       -- la mallette est a prendre
SunsetConteneur.PILLE = 3        -- mallette ouverte, le conteneur va repartir

local FERME, OUVERTURE, OUVERT, PILLE = 0, 1, 2, 3

-- Reperes (repere local du conteneur)
SunsetConteneur.P = {
    Cadenas = Vector(50.9, 17.3, 40.0),       -- origine du cadenas (haut interieur de l'anse)
    CadenasVisee = Vector(51.0, 17.3, 36.2),  -- point a viser pour decouper
    Coupe = Vector(50.9, 15.6, 37.6),         -- jambe de l'anse que la disqueuse attaque
    Decoupeur = Vector(76.0, 9.0, 0.0),       -- ou le joueur est place pour decouper
    Mallette = Vector(-34.0, 0.0, 33.6),      -- mallette posee sur la table (dessous)
    MalletteVisee = Vector(-34.0, 0.0, 36.5),
    Lampe = Vector(-12.0, 0.0, 84.6),
    Centre = Vector(0, 0, 48),
}
SunsetConteneur.MINS = Vector(-48, -44, 0)
SunsetConteneur.MAXS = Vector(48, 44, 96)

-- Chronologie de l'ouverture (secondes apres la coupe du cadenas)
SunsetConteneur.T = {
    BarresD = { 0.35, 0.85 }, PorteD = { 0.9, 2.6 },
    BarresG = { 1.2, 1.7 }, PorteG = { 1.8, 3.6 },
    Ouvert = 3.8,
}

-- Boites de collision (repere local) : le conteneur est creux, on peut y entrer
-- une fois les portes ouvertes. Ces boites servent a PhysicsInitMultiConvex.
local BOITES = {
    { Vector(-48, -44, 0), Vector(48, 44, 5.8) },           -- plancher
    { Vector(-48, -44, 91.5), Vector(48, 44, 96) },         -- toit
    { Vector(-48, 42, 5.8), Vector(48, 44, 91.5) },         -- flanc +Y
    { Vector(-48, -44, 5.8), Vector(48, -42, 91.5) },       -- flanc -Y
    { Vector(-48, -44, 5.8), Vector(-45.8, 44, 91.5) },     -- fond
    { Vector(43.5, 39.5, 5.8), Vector(48, 42, 91.5) },      -- poteaux avant
    { Vector(43.5, -42, 5.8), Vector(48, -39.5, 91.5) },
    { Vector(43.5, -39.5, 88), Vector(48, 39.5, 91.5) },    -- linteau
    { Vector(-43, -17, 32.4), Vector(-25, 17, 33.6) },      -- plateau de la table
    { Vector(-45.5, -40, 5.8), Vector(-29.5, -22, 23.8) },  -- caisse
    { Vector(-45, 23.5, 5.8), Vector(-31, 38.5, 19.8) },    -- cartons
}
local PORTES = { Vector(45.8, -39.5, 5.5), Vector(48.3, 39.5, 88) }

-- Rampe invisible devant l'ouverture (portes ouvertes seulement) : du sol jusqu'au plancher, pour
-- entrer en marchant (retour en jeu du 25/09/2026 : il fallait sauter). Elle commence sous le niveau
-- du sol (enterree sur un sol plat) pour rattraper un terrain plus bas devant le conteneur.
-- Pente : 15,8 u sur 40 u = 21,6 degres (un joueur monte jusqu'a ~45 degres).
SunsetConteneur.RAMPE = { x0 = 48.0, x1 = 88.0, zBas = -10.0, zHaut = 5.8, y = 39.5 }   -- zHaut = dessus du plancher
local RP = SunsetConteneur.RAMPE

-- Liste des sommets (8 coins par boite) pour PhysicsInitMultiConvex
function SunsetConteneur.Convexes(bPortes)
    local t = {}
    local function Ajout(a, b)
        t[#t + 1] = {
            Vector(a.x, a.y, a.z), Vector(b.x, a.y, a.z), Vector(a.x, b.y, a.z), Vector(b.x, b.y, a.z),
            Vector(a.x, a.y, b.z), Vector(b.x, a.y, b.z), Vector(a.x, b.y, b.z), Vector(b.x, b.y, b.z),
        }
    end
    for _, b in ipairs(BOITES) do Ajout(b[1], b[2]) end
    if bPortes then
        Ajout(PORTES[1], PORTES[2])
    else
        -- prisme triangulaire : arete haute au ras du plancher, arete basse devant, sous le sol
        t[#t + 1] = {
            Vector(RP.x0, -RP.y, RP.zHaut), Vector(RP.x0, RP.y, RP.zHaut),
            Vector(RP.x0, -RP.y, RP.zBas), Vector(RP.x0, RP.y, RP.zBas),
            Vector(RP.x1, -RP.y, RP.zBas), Vector(RP.x1, RP.y, RP.zBas),
        }
    end
    return t
end

-- ---------------------------------------------------------------------------
-- Registre des conteneurs (des deux cotes) : un seul a la fois en principe
-- ---------------------------------------------------------------------------
SunsetConteneur.Liste = SunsetConteneur.Liste or {}

function SunsetConteneur:Actif()
    for ent in pairs(self.Liste) do
        if IsValid(ent) and ent:GetEtat() < PILLE then return ent end
    end
end

-- SUNSET PERF 21/12/2026 : quelqu'un decoupe-t-il en ce moment ? Cherche une fois par tick (par image chez le joueur). Une
-- decoupe dure 15 s : le reste du temps, les hooks par joueur (pose, commandes, dessin) s'arretent la au lieu de chercher
-- chacun de leur cote (0,14 ms par tick des qu'un conteneur etait en ville).
local fCherche, bDecoupe = -1, false
function SunsetConteneur:QuelquunDecoupe()
    -- (pas CurTime() : sur le serveur il change d'un joueur a l'autre pendant qu'il traite leurs commandes)
    local f = SERVER and engine.TickCount() or FrameNumber()
    if f ~= fCherche then
        fCherche, bDecoupe = f, false
        for ent in pairs(self.Liste) do
            if IsValid(ent) and ent:GetEtat() == FERME and IsValid(ent:GetDecoupeur()) then
                bDecoupe = true
                break
            end
        end
    end
    return bDecoupe
end

function SunsetConteneur:EstDecoupeur(p)
    for ent in pairs(self.Liste) do
        if IsValid(ent) and ent:GetEtat() == FERME and ent:GetDecoupeur() == p then return ent end
    end
end

-- Progression de la decoupe (0..1)
function SunsetConteneur:Progression(ent)
    local f = ent:GetAcquis()
    if IsValid(ent:GetDecoupeur()) then
        f = f + (CurTime() - ent:GetDebutDecoupe()) / C.DureeDecoupe
    end
    return math.Clamp(f, 0, 1)
end

function SunsetConteneur:ProgressionMallette(ent)
    if not IsValid(ent:GetOuvreur()) then return 0 end
    return math.Clamp((CurTime() - ent:GetDebutMallette()) / C.DureeMallette, 0, 1)
end

function SunsetConteneur:Rarete(i)
    return C.Raretes[i]
end

-- ---------------------------------------------------------------------------
-- Droits
-- ---------------------------------------------------------------------------
function SunsetConteneur:PeutEditer(p)
    if not IsValid(p) then return true end   -- console serveur
    if p:IsSuperAdmin() then return true end
    return C.EditRanks[p:GetUserGroup()] == true
end

-- Categorie du metier telle que le joueur la voit : celle du menu F4, sinon celle de DarkRP
function SunsetConteneur:CategorieMetier(p)
    local iTeam = p:Team()
    local tJob = RPExtraTeams and RPExtraTeams[iTeam]
    local sNom = tJob and tJob.name or team.GetName(iTeam) or ""
    local tF4 = SF4 and SF4.Config and SF4.Config.JobsList
    return (tF4 and tF4[sNom]) or (tJob and tJob.category) or "", sNom
end

-- Le joueur est-il concerne par le conteneur (annonces, HUD, GPS, droit de braquer) ?
function SunsetConteneur:Concerne(p)
    if not IsValid(p) then return false end
    local sCat, sNom = self:CategorieMetier(p)
    if C.MetiersToujoursInclus[sNom] then return true end
    if C.MetiersExclus[sNom] then return false end
    return not C.CategoriesExclues[sCat]
end

function SunsetConteneur:MetierInterdit(p)
    return not self:Concerne(p)
end

function SunsetConteneur:EstPolicier(p)
    local tJob = RPExtraTeams and RPExtraTeams[p:Team()]
    local sNom = tJob and tJob.name or team.GetName(p:Team())
    return C.MetiersPolice[sNom] == true
end

-- ---------------------------------------------------------------------------
-- Visee : "cadenas" / "mallette" / nil (le rayon du regard passe pres du point)
-- ---------------------------------------------------------------------------
local tTrace = { mask = MASK_SOLID_BRUSHONLY }
-- SUNSET PERF 30/10/2026 : appele a chaque image par le HUD du conteneur (SunsetConteneur:HUD, 152 Ko/s a
-- la capture joueur du 30/10) : vCible - vOeil calcule dans un Vector reutilise (meme soustraction
-- composante par composante, seuls Length et Dot le lisent).
local vTo = Vector(0, 0, 0)
local function PresDuRayon(vOeil, vDir, vCible, fMax, fTol)
    vTo:Set(vCible)
    vTo:Sub(vOeil)
    local fD = vTo:Length()
    if fD > fMax then return false end
    local fProj = vTo:Dot(vDir)
    if fProj <= 0 then return false end
    local fPerp = math.sqrt(math.max(0, fD * fD - fProj * fProj))
    if fPerp > fTol then return false end
    tTrace.start, tTrace.endpos = vOeil, vCible
    return not util.TraceLine(tTrace).Hit, fD
end

function SunsetConteneur:Vise(p, ent, fMarge)
    if not IsValid(ent) then return end
    fMarge = fMarge or 0
    local iEtat = ent:GetEtat()
    local vOeil, vDir = p:EyePos(), p:GetAimVector()
    local P = self.P
    if iEtat == FERME then
        -- seulement devant les portes
        if ent:WorldToLocal(vOeil).x < 47 then return end
        if PresDuRayon(vOeil, vDir, ent:LocalToWorld(P.CadenasVisee), 95 + fMarge, 11 + fMarge) then return "cadenas" end
    elseif iEtat == OUVERT then
        if PresDuRayon(vOeil, vDir, ent:LocalToWorld(P.MalletteVisee), 110 + fMarge, 13 + fMarge) then return "mallette" end
    end
end

-- ---------------------------------------------------------------------------
-- Le joueur qui decoupe : pose "disqueuse a deux mains", immobile, sans tirer
-- ---------------------------------------------------------------------------
local tPose = {
    [ACT_MP_STAND_IDLE] = ACT_HL2MP_IDLE_SMG1,
    [ACT_MP_WALK] = ACT_HL2MP_IDLE_SMG1,
    [ACT_MP_RUN] = ACT_HL2MP_IDLE_SMG1,
    [ACT_MP_CROUCH_IDLE] = ACT_HL2MP_IDLE_CROUCH_SMG1,
    [ACT_MP_CROUCHWALK] = ACT_HL2MP_IDLE_CROUCH_SMG1,
    [ACT_MP_JUMP] = ACT_HL2MP_JUMP_SMG1,
}

hook.Add("TranslateActivity", "SunsetConteneur:Pose", function(p, iAct)
    if next(SunsetConteneur.Liste) == nil or not SunsetConteneur:QuelquunDecoupe() then return end
    if SunsetConteneur:EstDecoupeur(p) then return tPose[iAct] or ACT_HL2MP_IDLE_SMG1 end
end)

local BLOQUES = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_JUMP, IN_DUCK, IN_SPEED, IN_WALK)
hook.Add("StartCommand", "SunsetConteneur:Immobile", function(p, cmd)
    if next(SunsetConteneur.Liste) == nil or not SunsetConteneur:QuelquunDecoupe() then return end
    if not SunsetConteneur:EstDecoupeur(p) then return end
    cmd:ClearMovement()
    cmd:RemoveKey(BLOQUES)
end)

hook.Add("SetupMove", "SunsetConteneur:Immobile", function(p, mv)
    if next(SunsetConteneur.Liste) == nil or not SunsetConteneur:QuelquunDecoupe() then return end
    if not SunsetConteneur:EstDecoupeur(p) then return end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    local v = mv:GetVelocity()
    mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
end)

-- Personne ne deplace le conteneur (physgun, outils, proprietes)
local function EstConteneur(ent) return IsValid(ent) and ent:GetClass() == SunsetConteneur.CLASSE end
hook.Add("PhysgunPickup", "SunsetConteneur:Fixe", function(_, ent) if EstConteneur(ent) then return false end end)
hook.Add("GravGunPickupAllowed", "SunsetConteneur:Fixe", function(_, ent) if EstConteneur(ent) then return false end end)
hook.Add("CanProperty", "SunsetConteneur:Fixe", function(_, _, ent) if EstConteneur(ent) then return false end end)
hook.Add("CanTool", "SunsetConteneur:Fixe", function(_, tr)
    if tr and EstConteneur(tr.Entity) then return false end
end)

-- Majuscules qui gardent les accents
local tAccents = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç", ["ô"] = "Ô", ["î"] = "Î", ["û"] = "Û" }
function SunsetConteneur.Maj(s)
    s = string.upper(s or "")
    for a, b in pairs(tAccents) do s = string.gsub(s, a, b) end
    return s
end

function SunsetConteneur:Log(sFormat, ...)
    MsgC(Color(255, 150, 60), "[Conteneur] ", color_white, string.format(sFormat, ...) .. "\n")
end
]=])
A("addons/sunseteasy_easybuild/lua/","sunseteasy_easybuild/cl_easybuild.lua",[=[
--[[
    Sunset EasyRP - EASY BUILD : cote client

    - materiaux "etires" des plaques (texture repetee a chaque case)
    - le dessin en cours : 1er coin, apercu en direct, envoi au serveur au 2e coin
    - apercu (fantome, contour, points d'aimant) et texte sous le viseur (style Epure)
]]--

SunsetEB = SunsetEB or {}
local EB = SunsetEB

local NET_POSER, NET_RESULTAT, NET_CLIC = 1, 2, 3
local MAT_PLAQUE = "hunter/myplastic"

-- ---------------------------------------------------------------------------
-- Materiaux : copie du materiau avec la texture repetee a chaque case
-- ---------------------------------------------------------------------------
local tMateriaux = {}
local tCopier = {
    "$basetexture", "$bumpmap", "$normalmap", "$envmap", "$envmapmask", "$envmaptint",
    "$envmapcontrast", "$envmapsaturation", "$basealphaenvmapmask", "$normalmapalphaenvmapmask",
    "$phong", "$phongexponent", "$phongboost", "$phongfresnelranges", "$phongexponenttexture",
    "$halflambert", "$selfillum", "$translucent", "$alphatest", "$alphatestreference", "$alpha",
    "$color", "$color2", "$nocull", "$vertexcolor", "$vertexalpha", "$additive",
    "$rimlight", "$rimlightexponent", "$rimlightboost", "$surfaceprop",
}

function EB.MateriauEtire(sMat, sx, sy)
    if not sMat or sMat == "" then sMat = MAT_PLAQUE end
    -- plate2x2 : u suit la longueur (Y), v la largeur (X) ; 2 repetitions sur le modele
    local su, sv = math.Round(sy / EB.BASE, 2), math.Round(sx / EB.BASE, 2)
    local sCle = sMat .. "|" .. su .. "|" .. sv
    local mat = tMateriaux[sCle]
    if mat then return mat end

    local src = Material(sMat)
    if not src or src:IsError() then src = Material(MAT_PLAQUE) end
    local sShader = string.lower(src:GetShader() or "")
    sShader = string.find(sShader, "unlit", 1, true) and "UnlitGeneric" or "VertexLitGeneric"

    local t = { ["$model"] = "1" }
    for _, k in ipairs(tCopier) do
        local v = src:GetString(k)
        if v and v ~= "" then t[k] = v end
    end
    if not t["$basetexture"] then t["$basetexture"] = "hunter/myplastic" end
    local sTransfo = string.format("center 0 0 scale %s %s rotate 0 translate 0 0", su, sv)
    t["$basetexturetransform"] = sTransfo
    if t["$bumpmap"] or t["$normalmap"] then t["$bumptransform"] = sTransfo end

    mat = CreateMaterial("sunset_eb_" .. util.CRC(sCle), sShader, t)
    tMateriaux[sCle] = mat
    return mat
end

-- ---------------------------------------------------------------------------
-- Le dessin en cours
-- ---------------------------------------------------------------------------
EB.Etat = nil      -- { A, psi, theta } apres le 1er coin
EB.Res = nil       -- derniere plaque calculee (ce que montre l'apercu)
EB.Vise = nil      -- dernier point vise
EB.Attente = nil   -- envoi au serveur en cours (jusqu'a cette heure)

local cvForme, cvDiag, cvGrille, cvAimant
-- forme, 45 degres, arrondi des tailles, aimant actif (case cochee et Alt pas tenu)
local function Reglages()
    cvForme = cvForme or GetConVar("sunset_easybuild_forme")
    cvDiag = cvDiag or GetConVar("sunset_easybuild_diag")
    cvGrille = cvGrille or GetConVar("sunset_easybuild_grille")
    cvAimant = cvAimant or GetConVar("sunset_easybuild_aimant")
    local iForme = cvForme and math.Clamp(cvForme:GetInt(), 1, 3) or EB.MUR
    local ply = LocalPlayer()
    local bAimant = (not cvAimant or cvAimant:GetBool()) and not (IsValid(ply) and ply:KeyDown(IN_WALK))
    return iForme, cvDiag and cvDiag:GetBool() or false, cvGrille and math.max(cvGrille:GetFloat(), 0) or 0, bAimant
end
EB.Reglages = Reglages

function EB.OutilActif(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    local wep = ply:GetActiveWeapon()
    return IsValid(wep) and wep:GetClass() == "gmod_tool" and wep.GetMode and wep:GetMode() == "sunset_easybuild"
end

local function Erreur(s)
    notification.AddLegacy(s, NOTIFY_ERROR, 3)
    surface.PlaySound("buttons/button10.wav")
end

-- La plaque de l'apercu, avec les memes refus que le serveur (map traversee, joueur coince) :
-- vert = elle sera creee.
function EB.CalculerApercu(ply, vise, iForme, bDiag, nGrille)
    local res = EB.Calculer(EB.Etat, vise, iForme, bDiag, ply:KeyDown(IN_SPEED), nGrille)
    if res.ok then
        local sObstacle = EB.Obstacle(ply, res.pos, res.ang, res.sx, res.sy, vise.S, res.A)
        if sObstacle then res.ok, res.raison = false, sObstacle end
    end
    return res
end

-- 1 = clic gauche, 2 = clic droit, 3 = R
function EB.Action(iBouton)
    local ply = LocalPlayer()
    local iForme, bDiag, nGrille, bAimant = Reglages()

    if iBouton == 2 then
        RunConsoleCommand("sunset_easybuild_forme", tostring(iForme % 3 + 1))
        surface.PlaySound("buttons/lightswitch2.wav")
        return
    end

    if iBouton == 3 then
        if EB.Etat then
            EB.Etat, EB.Res = nil, nil
            surface.PlaySound("buttons/button16.wav")
        else
            RunConsoleCommand("sunset_easybuild_diag", bDiag and "0" or "1")
            surface.PlaySound("buttons/lightswitch2.wav")
        end
        return
    end

    if EB.Attente and EB.Attente > CurTime() then return end
    local bOk, sRaison = EB.PeutUtiliser(ply)
    if not bOk then return Erreur(sRaison or EB.MSG_RESERVE) end

    if not EB.Etat then
        local vise = EB.Vise or EB.Viser(ply, nGrille, not bAimant)
        if not vise.H then return Erreur("Vise une surface pour poser le 1er coin.") end
        EB.Etat = EB.NouvelEtat(vise, ply, bDiag)
        surface.PlaySound("buttons/lightswitch2.wav")
        return
    end

    -- Validation : on envoie exactement ce que montre l'apercu, quel que soit l'endroit vise
    -- (dans le vide, sur un joueur, sur le prop d'un autre...) tant qu'il est vert ou orange
    local res = EB.Res or EB.CalculerApercu(ply, EB.Viser(ply, nGrille, not bAimant), iForme, bDiag, nGrille)
    if not res.ok then return Erreur(res.raison or "Impossible ici.") end

    net.Start("sunset_easybuild")
    net.WriteUInt(NET_POSER, 3)
    net.WriteFloat(res.pos.x) net.WriteFloat(res.pos.y) net.WriteFloat(res.pos.z)
    net.WriteFloat(res.ang.p) net.WriteFloat(res.ang.y) net.WriteFloat(res.ang.r)
    net.WriteFloat(res.sx) net.WriteFloat(res.sy)
    net.WriteFloat(res.A.x) net.WriteFloat(res.A.y) net.WriteFloat(res.A.z)
    net.SendToServer()
    EB.Attente = CurTime() + 2
end

net.Receive("sunset_easybuild", function()
    local iType = net.ReadUInt(3)
    if iType == NET_RESULTAT then
        local bOk = net.ReadBool()
        EB.Attente = nil
        if bOk then
            EB.Etat, EB.Res = nil, nil
            surface.PlaySound("buttons/button14.wav")
        else
            surface.PlaySound("buttons/button10.wav")
        end
    elseif iType == NET_CLIC then
        -- solo : KeyPress n'existe que cote serveur, il nous renvoie les clics
        EB.Action(net.ReadUInt(2))
    end
end)

-- Les clics sont pris ici, et plus par le toolgun : celui-ci n'appelle le tool que si son rayon
-- touche quelque chose (et que CanTool accepte ce qui est vise), alors qu'on doit pouvoir
-- valider en visant le vide. On ecoute les vraies touches de tir (KeyPress) et pas les binds :
-- le clic qui choisit une arme dans la roue des armes est mange par celle-ci et n'arrive
-- jamais ici (avec PlayerBindPress on le volait, et on ne pouvait plus changer d'arme).
-- Le toolgun recoit aussi le clic, mais nos TOOL:LeftClick etc. ne font rien.
local tBoutons = { [IN_ATTACK] = 1, [IN_ATTACK2] = 2, [IN_RELOAD] = 3 }
hook.Add("KeyPress", "SunsetEB.Clics", function(ply, iTouche)
    local iBouton = tBoutons[iTouche]
    if not iBouton or not IsFirstTimePredicted() or ply ~= LocalPlayer() or not EB.OutilActif(ply) then return end
    EB.Action(iBouton)
end)

-- ---------------------------------------------------------------------------
-- Apercu
-- ---------------------------------------------------------------------------
local matFantome = Material("models/debug/debugwhite")
local matPoint = Material("sprites/sent_ball")
local cVert, cAmbre, cRouge = Color(46, 230, 168), Color(255, 177, 85), Color(255, 93, 108)
local cPoint, cAimant, cBlanc = Color(255, 255, 255, 140), Color(255, 213, 138), Color(255, 255, 255)

local csFantome
local function Fantome()
    if not IsValid(csFantome) then
        csFantome = ClientsideModel(EB.MODELE, RENDERGROUP_OPAQUE)
        if not IsValid(csFantome) then return end
        csFantome:SetNoDraw(true)
        csFantome:DrawShadow(false)
    end
    return csFantome
end

local function CouleurRes(res)
    if not res.ok then return cRouge end
    return res.max and cAmbre or cVert
end

local function DessinerPlaque(res)
    local cs = Fantome()
    local c = CouleurRes(res)
    if cs then
        local m = Matrix()
        m:Scale(Vector(res.dx / EB.BASE, res.dy / EB.BASE, 1))
        cs:EnableMatrix("RenderMultiply", m)
        cs:SetPos(res.pos)
        cs:SetAngles(res.ang)
        render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
        render.SetBlend(0.45)
        render.MaterialOverride(matFantome)
        cs:DrawModel()
        render.MaterialOverride()
        render.SetBlend(1)
        render.SetColorModulation(1, 1, 1)
    end
    local co = res.coins
    for i = 1, 4 do render.DrawLine(co[i], co[i % 4 + 1], c, false) end
    render.SetMaterial(matPoint)
    render.DrawSprite(res.A, 6, 6, cBlanc)
end

local function DessinerAimants(vise, bAimant)
    if not bAimant then return end
    local pCentre = vise.H or (vise.S + vise.v * 200)
    render.SetMaterial(matPoint)
    for _, ent in ipairs(ents.FindInSphere(pCentre, 220)) do
        if ent:GetClass() == EB.CLASSE then
            for _, p in ipairs((EB.Points(ent))) do
                render.DrawSprite(p, 3, 3, cPoint)
            end
        end
    end
    if vise.aimant then
        cam.IgnoreZ(true)
        render.DrawSprite(vise.H, 9, 9, cAimant)
        cam.IgnoreZ(false)
    end
end

hook.Add("PostDrawTranslucentRenderables", "SunsetEB.Apercu", function(bProfondeur, bCiel)
    if bProfondeur or bCiel then return end
    local ply = LocalPlayer()
    if not EB.OutilActif(ply) or not EB.PeutUtiliser(ply) then
        EB.Etat, EB.Res, EB.Vise = nil, nil, nil
        return
    end

    local iForme, bDiag, nGrille, bAimant = Reglages()
    local vise = EB.Viser(ply, nGrille, not bAimant)
    EB.Vise = vise

    if EB.Etat then
        EB.Res = EB.CalculerApercu(ply, vise, iForme, bDiag, nGrille)
        if EB.Res.pos then DessinerPlaque(EB.Res) end
    else
        EB.Res = nil  -- rien avant le 1er clic, a part les points d'aimant
    end
    DessinerAimants(vise, bAimant)
end)

-- ---------------------------------------------------------------------------
-- Texte sous le viseur (style Epure, repli simple si la lib n'est pas la)
-- ---------------------------------------------------------------------------
local function Cases(n)
    local s = string.format("%.1f", n / EB.CASE)
    s = string.gsub(s, "%.0$", "")
    return (string.gsub(s, "%.", ","))
end

local function Metres(n)
    return (string.gsub(string.format("%.1f", n * 0.01905), "%.", ","))
end

local function Ecrire(s, iTaille, x, y, c)
    local E = Sunset and Sunset.Epure
    if E and E.Texte and Sunset.CreateFont then
        local _, h = E.Texte(s, Sunset:CreateFont("Bold", iTaille), x, y, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        return h
    end
    draw.SimpleTextOutlined(s, iTaille >= 18 and "DermaLarge" or "DermaDefaultBold", x, y, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 200))
    return iTaille >= 18 and 30 or 16
end

function EB.DessinerHUD()
    local ply = LocalPlayer()
    if not EB.OutilActif(ply) then return end
    local E = Sunset and Sunset.Epure
    local cTexte = E and E.cTexte or cBlanc
    local cGris = E and E.cGris or Color(204, 209, 232)
    local U = (E and E.U) or function(v) return math.Round(v / 1920 * ScrW()) end

    local iForme, bDiag, _, bAimant = Reglages()
    local sForme = EB.NomsFormes[iForme]
    if bDiag then sForme = sForme .. " à 45°" end
    if not bAimant then sForme = sForme .. "  ·  sans aimant" end

    local x, y = ScrW() / 2, ScrH() / 2 + U(34)
    local res, vise = EB.Res, EB.Vise

    local bOk, sRaison = EB.PeutUtiliser(ply)
    if not bOk then
        Ecrire(sRaison or EB.MSG_RESERVE, 15, x, y, cGris)
        return
    end

    if not EB.Etat or not res then
        y = y + Ecrire(sForme .. "  ·  vise le 1er coin", 15, x, y, cTexte) + U(3)
        if vise and vise.aimant then Ecrire("Aimanté", 13, x, y, cVert) end
        return
    end

    if res.pos then
        y = y + Ecrire(Cases(res.sx) .. " × " .. Cases(res.sy) .. " cases", 20, x, y, CouleurRes(res)) + U(2)
        local s = Metres(res.sx) .. " × " .. Metres(res.sy) .. " m  ·  " .. sForme
        if iForme == EB.MUR and ply:KeyDown(IN_SPEED) then s = s .. "  ·  direction bloquée" end
        y = y + Ecrire(s, 13, x, y, cGris) + U(3)
    end
    if not res.ok then
        Ecrire(res.raison or "Impossible ici", 13, x, y, cRouge)
    elseif res.max then
        Ecrire("Taille max : " .. Cases(EB.Config.TailleMax) .. " cases", 13, x, y, cAmbre)
    elseif res.aimant then
        Ecrire("Aimanté", 13, x, y, cVert)
    end
end
]=])
A("addons/sunseteasy_easybuild/lua/","sunseteasy_easybuild/sh_config.lua",[=[
--[[
    Sunset EasyRP - EASY BUILD : reglages
    (le tool : Q > Outils > Construction > EasyBuild - Exclusif EasyRP)
]]--

SunsetEB = SunsetEB or {}
SunsetEB.Config = {
    -- Anti-troll : un cote de plaque ne depasse jamais cette longueur (en unites).
    -- 1 case = 47,45 unites (une plaque 1x1). 285 = 6 cases, environ 5,4 m.
    TailleMax = 285,

    -- Plus petit cote accepte (en dessous, la plaque est refusee).
    TailleMin = 16,

    -- Distance max entre le joueur et le point vise.
    Portee = 500,

    -- Pas de limite a part : chaque plaque compte comme un prop (limite de props normale).

    -- Les plaques posees sont figees : personne ne peut les deplacer (physgun, gravity gun,
    -- degel, Drive, tool Precision, E). Groupes qui peuvent quand meme les deplacer
    -- (elles se refigent des qu'on les lache). Exemple : Deplacer = { superadmin = true },
    Deplacer = {},

    -- QUI A ACCES (demande du 14/12/2026) : les VIP Diamant et Legendaire, pas le VIP Or. Le
    -- grade de staff ne donne rien : un staff sans VIP n'a pas acces, un staff qui a pris le VIP
    -- l'a comme un joueur. Le VIP vient de l'addon sunseteasy_vip (a part du grade SAM) :
    -- niveau 1 = Or, 2 = Diamant, 3 = Legendaire.
    VIPNiveauMin = 2,

    -- Pas pendant l'essai gratuit du VIP pris sur la boutique (anti-troll, comme AdvDupe2).
    -- false = l'essai y a droit aussi.
    PasEnEssai = true,

    -- Grades SAM qui ont acces dans tous les cas, VIP ou pas.
    GradesToujours = { superadmin = true },

    -- Temps minimum entre deux plaques (secondes).
    Delai = 0.5,

    -- Rayon de l'aimant (unites) : un point d'une plaque deja posee attire le viseur
    -- s'il passe a moins de cette distance (un peu plus quand on vise loin).
    Aimant = 10,
}
]=])
A("addons/sunseteasy_easybuild/lua/","sunseteasy_easybuild/sh_geometrie.lua",[=[
--[[
    Sunset EasyRP - EASY BUILD : calcul de la plaque (partage)

    Une plaque est une boite de 3 unites d'epaisseur (comme models/hunter/plates/plate2x2.mdl).
    Repere local : X = largeur (TailleX), Y = longueur (TailleY), Z = epaisseur.
    Le centre de l'entite est au milieu de la plaque ; les points d'aimant sont pris
    sur son plan du milieu : 4 coins, 4 milieux des bords, le centre, puis les bords eux-memes.

    Le joueur pose deux coins opposes A et B. Le plan de la plaque depend de la forme :
      Mur   : plan vertical ; sa direction suit A -> point vise, arrondie a 45 degres.
      Sol   : plan horizontal a la hauteur de A ; bords alignes sur la grille (R : 45 degres).
      Rampe : pente a 45 degres dans la direction ou l'on regarde (montee ou descente).
    La grille d'angles part de ce qu'on vise au 1er point : plaque Easy Build, mur de la map,
    prop, sinon les axes de la map.
]]--

SunsetEB = SunsetEB or {}
local EB = SunsetEB

EB.CLASSE    = "sunset_easybuild"
EB.MODELE    = "models/hunter/plates/plate2x2.mdl"
EB.BASE      = 94.9       -- cote du modele plate2x2 (la texture s'y repete 2 fois)
EB.CASE      = 47.45      -- une case = une plaque 1x1
EB.EPAISSEUR = 3

EB.MUR, EB.SOL, EB.RAMPE = 1, 2, 3
EB.NomsFormes = { "Mur", "Sol", "Rampe" }

local HAUT = Vector(0, 0, 1)
local mathAbs, mathClamp, mathRound = math.abs, math.Clamp, math.Round

function EB.Dir(lacet)
    local r = math.rad(lacet)
    return Vector(math.cos(r), math.sin(r), 0)
end

function EB.Lacet(v)
    return math.deg(math.atan2(v.y, v.x))
end

-- Angle arrondi au multiple de "pas" le plus proche, en comptant a partir de "base"
function EB.Arrondir(a, base, pas)
    return base + mathRound(math.NormalizeAngle(a - base) / pas) * pas
end

function EB.Borner(n)
    n = tonumber(n) or 0
    if n ~= n then n = 0 end
    return mathClamp(n, EB.Config.TailleMin, EB.Config.TailleMax)
end

-- Centre, axes (X, Y, Z) et tailles d'une plaque posee
function EB.Repere(ent)
    local ang = ent:GetAngles()
    return ent:GetPos(), ang:Forward(), -ang:Right(), ang:Up(),
        EB.Borner(ent.GetTailleX and ent:GetTailleX()), EB.Borner(ent.GetTailleY and ent:GetTailleY())
end

-- Points d'aimant (coins, milieux, centre) et bords d'une plaque
-- SUNSET PERF 21/12/2026 : chez le joueur, gardes sur la plaque tant qu'elle ne bouge pas (vides par Construire et par le
-- Think de la plaque) : avec l'outil en main, une vingtaine de Vector etaient recrees deux fois par image et par plaque proche.
-- Les tables renvoyees sont partagees : ne pas les modifier.
function EB.Points(ent)
    if CLIENT and ent.ebPts then return ent.ebPts, ent.ebBords end
    local c, ex, ey, _, sx, sy = EB.Repere(ent)
    local hx, hy = ex * (sx / 2), ey * (sy / 2)
    local tPts = {}
    for i = -1, 1 do
        for j = -1, 1 do
            tPts[#tPts + 1] = c + hx * i + hy * j
        end
    end
    local p1, p2, p3, p4 = c - hx - hy, c + hx - hy, c + hx + hy, c - hx + hy
    local tBords = { { p1, p2 }, { p2, p3 }, { p3, p4 }, { p4, p1 } }
    if CLIENT and ent.ebPret then ent.ebPts, ent.ebBords = tPts, tBords end
    return tPts, tBords
end

-- Point d'un segment [P0, P1] le plus proche d'un rayon (S, v), v unitaire.
-- grille > 0 : le point glisse par pas de "grille" depuis P0.
-- Renvoie le point, sa distance le long du rayon et son ecart au rayon.
function EB.PlusProcheSegment(S, v, P0, P1, grille)
    local u = P1 - P0
    local w0 = P0 - S
    local a, b, d, e = u:Dot(u), u:Dot(v), u:Dot(w0), v:Dot(w0)
    local den = a - b * b
    local s = 0
    if a > 1e-6 and mathAbs(den) > 1e-6 then s = (b * e - d) / den end
    s = mathClamp(s, 0, 1)
    if grille and grille > 0 and a > 1e-6 then
        local L = math.sqrt(a)
        s = mathClamp(mathRound(s * L / grille) * grille / L, 0, 1)
    end
    local p = P0 + u * s
    local t = (p - S):Dot(v)
    return p, t, (S + v * t):Distance(p)
end

-- Aimant : le point de plaque le plus proche du rayon. Les coins / milieux / centre passent
-- avant les bords. tMax = distance du point vise (rien au-dela : pas d'aimant a travers un mur).
function EB.Aimanter(S, v, tMax, grille)
    local cfg = EB.Config
    local rMax = cfg.Aimant + tMax * 0.02
    local vBoite = Vector(rMax, rMax, rMax)
    local pMeilleur, eMeilleur, sMeilleur
    for _, ent in ipairs(ents.FindAlongRay(S, S + v * (tMax + rMax), -vBoite, vBoite)) do
        if IsValid(ent) and ent:GetClass() == EB.CLASSE then
            local tPts, tBords = EB.Points(ent)
            for _, p in ipairs(tPts) do
                local t = (p - S):Dot(v)
                if t > 0 and t <= tMax + rMax then
                    local r = cfg.Aimant + t * 0.02
                    local d = (S + v * t):Distance(p)
                    if d < r and (not sMeilleur or d / r < sMeilleur) then
                        pMeilleur, eMeilleur, sMeilleur = p, ent, d / r
                    end
                end
            end
            for _, bord in ipairs(tBords) do
                local p, t, d = EB.PlusProcheSegment(S, v, bord[1], bord[2], grille)
                if t > 0 and t <= tMax + rMax then
                    local r = (cfg.Aimant + t * 0.02) * 0.6
                    if d < r and (not sMeilleur or 1 + d / r < sMeilleur) then
                        pMeilleur, eMeilleur, sMeilleur = p, ent, 1 + d / r
                    end
                end
            end
        end
    end
    return pMeilleur, eMeilleur
end

-- Ce que vise le joueur : rayon, point touche, aimant (sauf bSansAimant : Alt tenu ou case decochee)
function EB.Viser(ply, grille, bSansAimant)
    local S, v = ply:GetShootPos(), ply:GetAimVector()
    local tr = util.TraceLine({
        start = S,
        endpos = S + v * EB.Config.Portee,
        filter = ply,
        mask = MASK_SOLID,
    })
    local vise = { S = S, v = v, tr = tr }
    if tr.Hit and not tr.HitSky then
        vise.H, vise.tH = tr.HitPos, tr.Fraction * EB.Config.Portee
    end
    if bSansAimant then return vise end
    local pA, eA = EB.Aimanter(S, v, vise.tH or EB.Config.Portee, grille)
    if pA then
        vise.H, vise.tH, vise.aimant, vise.entAimant = pA, (pA - S):Dot(v), true, eA
    end
    return vise
end

-- Grille d'angles (lacet de depart) selon ce qui est vise au 1er point
function EB.LacetDeBase(vise)
    local ent = vise.entAimant
    if not IsValid(ent) and IsValid(vise.tr.Entity) then ent = vise.tr.Entity end
    if IsValid(ent) and ent:GetClass() == EB.CLASSE then
        local _, ex, ey, ez = EB.Repere(ent)
        local meilleur, l = ex, ex:Length2D()
        if ey:Length2D() > l + 0.01 then meilleur, l = ey, ey:Length2D() end
        if ez:Length2D() > l + 0.01 then meilleur = ez end
        return EB.Lacet(meilleur)
    end
    local tr = vise.tr
    if not vise.aimant and tr.HitWorld and mathAbs(tr.HitNormal.z) < 0.7 then
        return EB.Lacet(tr.HitNormal)
    end
    if IsValid(ent) and not ent:IsPlayer() then return ent:GetAngles().y end
    return 0
end

-- Grille d'angles du dessin : celle de ce qui est vise au 1er point, tournee de 45 degres
-- avec R (toutes les formes). Les plaques suivent cette grille de 90 en 90 degres.
local function Grille(psi, diag) return psi + (diag and 45 or 0) end

-- Etat du dessin au 1er point
function EB.NouvelEtat(vise, ply, diag)
    local psi = EB.LacetDeBase(vise)
    return {
        A = vise.H,
        psi = psi,
        -- direction du mur avant tout mouvement : face au joueur
        theta = EB.Arrondir(ply:EyeAngles().y + 90, Grille(psi, diag), 90),
    }
end

-- Rampe : la direction de la grille la plus proche de la vue (a l'horizontale)
local function SensRampe(base, v)
    local vh = Vector(v.x, v.y, 0)
    local g, gd
    for k = 0, 3 do
        local c = EB.Dir(base + k * 90)
        local d = c:Dot(vh)
        if not gd or d > gd then g, gd = c, d end
    end
    return g
end

local function Intersection(S, v, P, n)
    local den = v:Dot(n)
    if mathAbs(den) < 1e-4 then return end
    local t = (P - S):Dot(n) / den
    if t <= 0 or t > EB.Config.Portee then return end
    return S + v * t, t
end

-- Point B dans le plan (P, n) : point aimante projete, sinon le rayon coupe le plan
-- (s'il le coupe avant de toucher quelque chose), sinon le point touche projete.
local function PointSurPlan(vise, P, n)
    if vise.aimant then return vise.H - n * (vise.H - P):Dot(n) end
    local I, t = Intersection(vise.S, vise.v, P, n)
    if I and (not vise.H or t <= vise.tH + 0.5) then return I end
    if vise.H then return vise.H - n * (vise.H - P):Dot(n) end
    return I
end

--[[ Calcule la plaque entre A (etat.A) et ce que vise le joueur.
    etat   : { A, psi, theta } (theta est mis a jour en mode Mur)
    forme  : EB.MUR / EB.SOL / EB.RAMPE
    diag   : grille tournee de 45 degres (R, toutes les formes)
    verrou : Maj tenu, le mur garde sa direction (pour monter dans le vide)
    grille : arrondi des tailles (0 = libre)
    Renvoie { ok, raison, pos, ang, sx, sy, coins, A, B, aimant, max }
]]--
function EB.Calculer(etat, vise, forme, diag, verrou, grille)
    local cfg = EB.Config
    local A, psi, H = etat.A, etat.psi, vise.H
    local u, w, B

    if forme == EB.SOL then
        u = EB.Dir(Grille(psi, diag))
        w = HAUT:Cross(u)
        B = PointSurPlan(vise, A, HAUT)

    elseif forme == EB.RAMPE then
        local g = SensRampe(Grille(psi, diag), vise.v)
        local sens = (H and H.z < A.z - 1) and -1 or 1
        u = HAUT:Cross(g)
        w = (g + HAUT * sens):GetNormalized()
        B = PointSurPlan(vise, A, u:Cross(w))

    else -- Mur
        local bProche = false
        if H and not verrou then
            local d = H - A
            d.z = 0
            local L = d:Length()
            bProche = L <= cfg.TailleMax * 1.5
            if L > 2 and bProche then etat.theta = EB.Arrondir(EB.Lacet(d), Grille(psi, diag), 90) end
        end
        u, w = EB.Dir(etat.theta), HAUT
        local n = u:Cross(w)
        if H and (vise.aimant or bProche) then
            B = H - n * (H - A):Dot(n)
        else
            B = PointSurPlan(vise, A, n)
        end
    end

    if not B then return { ok = false, raison = "Vise un point plus proche" } end

    local d = B - A
    local du, dw = d:Dot(u), d:Dot(w)
    if grille and grille > 0 and not vise.aimant then
        du, dw = mathRound(du / grille) * grille, mathRound(dw / grille) * grille
    end
    local bMax = mathAbs(du) > cfg.TailleMax or mathAbs(dw) > cfg.TailleMax
    du, dw = mathClamp(du, -cfg.TailleMax, cfg.TailleMax), mathClamp(dw, -cfg.TailleMax, cfg.TailleMax)

    local res = { A = A, aimant = vise.aimant, max = bMax, sx = mathAbs(du), sy = mathAbs(dw) }
    res.ok = res.sx >= cfg.TailleMin and res.sy >= cfg.TailleMin
    if not res.ok then res.raison = "Trop petit : étire encore" end

    -- Pour l'apercu, une plaque trop petite reste visible (au moins 1 unite)
    du = (du < 0 and -1 or 1) * math.max(mathAbs(du), 1)
    dw = (dw < 0 and -1 or 1) * math.max(mathAbs(dw), 1)
    res.B = A + u * du + w * dw
    res.pos = A + u * (du / 2) + w * (dw / 2)
    res.ang = u:AngleEx(u:Cross(w))
    res.coins = { A, A + u * du, res.B, A + w * dw }
    res.dx, res.dy = math.max(res.sx, 1), math.max(res.sy, 1)
    return res
end

-- Test de recouvrement de deux boites orientees (axes separateurs).
-- c : centre, ax : { X, Y, Z } unitaires, e : { demi-tailles }
function EB.BoitesSeTouchent(c1, ax1, e1, c2, ax2, e2)
    local T = c2 - c1
    local tAxes = { ax1[1], ax1[2], ax1[3], ax2[1], ax2[2], ax2[3] }
    for i = 1, 3 do
        for j = 1, 3 do
            local c = ax1[i]:Cross(ax2[j])
            if c:LengthSqr() > 1e-6 then
                c:Normalize()
                tAxes[#tAxes + 1] = c
            end
        end
    end
    for _, L in ipairs(tAxes) do
        local r1 = e1[1] * mathAbs(ax1[1]:Dot(L)) + e1[2] * mathAbs(ax1[2]:Dot(L)) + e1[3] * mathAbs(ax1[3]:Dot(L))
        local r2 = e2[1] * mathAbs(ax2[1]:Dot(L)) + e2[2] * mathAbs(ax2[2]:Dot(L)) + e2[3] * mathAbs(ax2[3]:Dot(L))
        if mathAbs(T:Dot(L)) > r1 + r2 then return false end
    end
    return true
end

-- Ce qui empeche de poser la plaque, pour l'apercu (il passe au rouge) comme pour le serveur.
-- S = position des yeux du joueur, A = 1er coin. Renvoie la raison, ou nil si rien ne gene.
function EB.Obstacle(ply, pos, ang, sx, sy, S, A)
    local ex, ey, ez = ang:Forward(), -ang:Right(), ang:Up()

    -- Le 1er coin : pas trop loin, et toujours visible (pas de plaque commencee a travers un mur)
    if S:Distance(A) > EB.Config.Portee + 40 then return "Trop loin du 1er coin." end
    local trA = util.TraceLine({ start = S, endpos = A, mask = MASK_SOLID_BRUSHONLY })
    if trA.Hit and trA.HitPos:Distance(A) > 12 then return "Tu ne vois plus le 1er coin." end

    -- Une arete (ou diagonale) passe dans un mur ou un sol de la map ? On teste un peu a
    -- l'interieur des bords et du cote du joueur : une plaque posee a plat contre un mur ou
    -- sur le sol passe ; un mur qui coupe la plaque, non.
    local mx, my = math.min(8, sx / 4), math.min(8, sy / 4)
    local hx, hy = sx / 2 - mx, sy / 2 - my
    local vDecal = ez * (((S - pos):Dot(ez) >= 0) and 1.2 or -1.2)
    local c = {
        pos - ex * hx - ey * hy + vDecal,
        pos + ex * hx - ey * hy + vDecal,
        pos + ex * hx + ey * hy + vDecal,
        pos - ex * hx + ey * hy + vDecal,
    }
    for _, s in ipairs({ { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 }, { 1, 3 }, { 2, 4 } }) do
        local tr = util.TraceLine({ start = c[s[1]], endpos = c[s[2]], mask = MASK_SOLID_BRUSHONLY })
        if tr.StartSolid or (tr.Hit and mathAbs(tr.HitNormal:Dot(ez)) < 0.7) then
            return "La plaque traverse un mur ou le sol."
        end
    end

    -- Personne (ni aucun vehicule) coince dans la plaque
    local ax1, e1 = { ex, ey, ez }, { sx / 2, sy / 2, EB.EPAISSEUR / 2 }
    for _, ent in ipairs(ents.FindInSphere(pos, math.sqrt(sx * sx + sy * sy) / 2 + 120)) do
        local bJoueur = ent:IsPlayer() and ent:Alive()
        if bJoueur or ent:IsVehicle() then
            local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
            local c2, ax2
            if bJoueur then
                c2, ax2 = ent:GetPos() + (mins + maxs) / 2, { Vector(1, 0, 0), Vector(0, 1, 0), Vector(0, 0, 1) }
            else
                local a = ent:GetAngles()
                c2, ax2 = ent:LocalToWorld((mins + maxs) / 2), { a:Forward(), -a:Right(), a:Up() }
            end
            local e2 = { (maxs.x - mins.x) / 2 + 1, (maxs.y - mins.y) / 2 + 1, (maxs.z - mins.z) / 2 + 1 }
            if EB.BoitesSeTouchent(pos, ax1, e1, c2, ax2, e2) then
                if not bJoueur then return "Un véhicule est sur le passage." end
                return ent == ply and "Tu es sur le passage de la plaque." or "Un joueur est sur le passage."
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Plaques figees : personne ne les attrape au physgun, sauf les groupes de Config.Deplacer.
-- Partage : le physgun « predit » la prise cote client. Si le client croit l'attraper alors
-- que le serveur refuse, la plaque saute et revient en continu sur son ecran.
-- ---------------------------------------------------------------------------
function EB.Figee(ply, ent)
    if not IsValid(ent) or ent:GetClass() ~= EB.CLASSE then return false end
    local tGroupes = EB.Config.Deplacer
    return not (IsValid(ply) and tGroupes and tGroupes[ply:GetUserGroup()])
end

hook.Add("PhysgunPickup", "SunsetEB.Figee", function(ply, ent)
    if EB.Figee(ply, ent) then return false end
end)

-- gProtect repond « oui » au physgun pour le proprietaire (et les groupes qui ont le droit),
-- des deux cotes, et l'ordre des hooks n'est pas garanti : on lui fait dire « non » lui-meme.
local function BrancherGProtect()
    if not gProtect or not isfunction(gProtect.HandlePermissions) then return end
    if gProtect.HandlePermissions == EB.gPEnveloppe then return end
    local fOrigine = gProtect.HandlePermissions
    EB.gPEnveloppe = function(ply, ent, sPerm, ...)
        if sPerm == "weapon_physgun" and EB.Figee(ply, ent) then return false end
        return fOrigine(ply, ent, sPerm, ...)
    end
    gProtect.HandlePermissions = EB.gPEnveloppe
end
BrancherGProtect()
hook.Add("InitPostEntity", "SunsetEB.gProtect", BrancherGProtect)
timer.Simple(5, BrancherGProtect)

-- Acces au tool : VIP Diamant ou Legendaire hors essai gratuit (staff compris, s'il a pris le
-- VIP), ou superadmin (sh_config.lua). Renvoie vrai, ou faux et la phrase a montrer au joueur.
EB.MSG_RESERVE = "EasyBuild est réservé aux VIP Diamant et Légendaire."
EB.MSG_ESSAI = "EasyBuild n'est pas inclus dans l'essai gratuit du VIP."
function EB.PeutUtiliser(ply)
    if not IsValid(ply) then return false, EB.MSG_RESERVE end
    local cfg = EB.Config
    local sGrade = ply:GetUserGroup()
    if cfg.GradesToujours and cfg.GradesToujours[sGrade] then return true end
    if not (SunsetVIP and SunsetVIP.Niveau) then return false, EB.MSG_RESERVE end
    if SunsetVIP.Niveau(ply) < (cfg.VIPNiveauMin or 2) then return false, EB.MSG_RESERVE end
    if cfg.PasEnEssai ~= false and SunsetVIP.Essai and SunsetVIP.Essai(ply) then return false, EB.MSG_ESSAI end
    return true
end
]=])
A("addons/sunseteasy_event/lua/","sam/modules/sunset_event.lua",[=[
if SAM_LOADED then return end

-- Les commandes SAM de l'accès event (sunseteasy_event, 16/12/2026). SAM charge tout seul ce dossier.
-- Permission « event » : superadmin par défaut, à donner à un autre grade dans le menu SAM (Ranks > Permissions).

local sam, command = sam, sam.command

local function nomDe(ply)
  return sam.isconsole(ply) and "console" or (ply:Nick() .. " " .. ply:SteamID64())
end

command.new("event")
  :SetCategory("Event")
  :SetPermission("event", "superadmin")
  :AddArg("player", { single_target = true })
  :AddArg("length", { optional = true, default = 1440, min = 0, hint = "durée (12h, 3d, 1w, 0 = sans fin)" })
  :Help("Donne l'accès event : AdvDupe2 et 300 props. Le joueur garde son grade et son VIP.")
  :OnExecute(function(ply, cibles, duree)
    local cible = cibles[1]
    local ok, texte, ecrit = SunsetEvent.Donner(cible, duree, nomDe(ply))
    if not ok then return ply:sam_send_message("Accès event refusé : {S Red}.", { S = texte }) end
    ply:sam_send_message("{S Blue} a l'accès event {S_2 Green}.", { S = cible:Nick(), S_2 = texte })
    if not ecrit then
      ply:sam_send_message("{S Red}", { S = "Attention : pas enregistré sur le disque, l'accès sera perdu au redémarrage." })
    end
  end)
:End()

command.new("unevent")
  :SetCategory("Event")
  :SetPermission("event", "superadmin")
  :AddArg("player", { single_target = true })
  :Help("Retire l'accès event. Les props déjà posés restent.")
  :OnExecute(function(ply, cibles)
    local cible = cibles[1]
    local ok = SunsetEvent.Retirer(cible:SteamID64(), nomDe(ply))
    ply:sam_send_message(ok and "{S Blue} n'a plus l'accès event." or "{S Blue} n'avait pas l'accès event.", { S = cible:Nick() })
  end)
:End()

command.new("uneventid")
  :SetCategory("Event")
  :SetPermission("event", "superadmin")
  :AddArg("steamid", { allow_higher_target = true })
  :Help("Retire l'accès event à un joueur déconnecté, avec son SteamID.")
  :OnExecute(function(ply, steamid)
    local ok, nom = SunsetEvent.Retirer(util.SteamIDTo64(steamid), nomDe(ply))
    ply:sam_send_message(ok and "{S Blue} n'a plus l'accès event." or "{S Blue} n'avait pas l'accès event.", { S = nom or steamid })
  end)
:End()

command.new("eventliste")
  :SetCategory("Event")
  :SetPermission("event", "superadmin")
  :Help("Qui a l'accès event, et pour combien de temps.")
  :OnExecute(function(ply)
    local n = 0
    for id64, a in pairs(SunsetEvent.Acces) do
      local reste = SunsetEvent.Reste(id64)
      if reste then
        n = n + 1
        ply:sam_send_message("{S Blue} ({S_2}) : {S_3 Green}", { S = a.nom, S_2 = util.SteamIDFrom64(id64), S_3 = reste })
      end
    end
    if n == 0 then ply:sam_send_message("Personne n'a l'accès event.") end
  end)
:End()
]=])
A("addons/sunseteasy_event/lua/","sunseteasy_event/sh_event.lua",[=[
--[[
  sunseteasy_event : l'accès « event » (16/12/2026), pour ceux qui construisent les events du serveur.

  Ce n'est PAS un grade SAM : comme le VIP, il s'ajoute au grade (joueur, modo, VIP…) et n'en retire rien.
  Il donne ce qui est réglé juste en dessous : l'AdvDupe2 et 300 props.

  LE DONNER (dans le chat, ou menu SAM > Commands > Event ; permission SAM « event », superadmin par défaut) :
    !event <joueur> [durée]      durée : 12h, 3d, 1w ; 0 = sans fin ; rien = Config.dureeDefaut
    !unevent <joueur>            le retirer
    !uneventid <steamid>         le retirer à un joueur déconnecté
    !eventliste                  qui l'a, et pour combien de temps
  Les commandes sont dans lua/sam/modules/sunset_event.lua, l'enregistrement dans sv_event.lua.

  COMMENT ÇA MARCHE. sunseteasy_vip enveloppe déjà les deux fonctions de SAM (HasPermission et GetLimit) : il demande
  ici en plus (PermissionSAM et LimiteSAM de sh_vip.lua). Ne pas les envelopper une 2e fois : les deux addons se
  remettraient l'un sur l'autre sans fin. Sans sunseteasy_vip, l'accès event ne donne donc rien.
]]

SunsetEvent = SunsetEvent or {}

SunsetEvent.Config = {
  permissions = { advdupe2 = true },   -- permissions SAM données (le nom d'un tool = sa permission)
  limites = { props = 300 },           -- limites SAM ; la plus grande gagne (un superadmin reste sans limite)
  dureeDefaut = 1440,                  -- minutes, quand !event est tapé sans durée (1440 = 1 jour ; 0 = sans fin)
}

--- Le joueur a-t-il l'accès event ?
function SunsetEvent.Est(ply)
  return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool("SunsetEvent", false)
end

function SunsetEvent.Permission(ply, perm)
  return SunsetEvent.Config.permissions[perm] == true and SunsetEvent.Est(ply)
end

--- Sa limite event pour ce genre (« props »…), ou nil
function SunsetEvent.Limite(ply, genre)
  local n = SunsetEvent.Config.limites[genre]
  return n and SunsetEvent.Est(ply) and n or nil
end
]=])

