-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_b1ccf23441d1.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_iphone/lua/","sunseteasy_iphone/sh_config.lua",[=[
--[[
    SunsetEasyRP - iPhone
    Configuration partagee (client + serveur)

    Le telephone est un SWEP (weapon_sunset_iphone). Pour le joueur qui le tient,
    aucune main n'est dessinee : l'ecran du telephone (DHTML) s'affiche en bas a
    droite de l'ecran. Le modele 3D ne sert qu'aux AUTRES joueurs, qui voient le
    telephone dans la main du porteur.

    Contenu (modele, icones, fonds d'ecran, sons) : addon sunseteasy_iphone_content
    a publier sur le workshop puis a ajouter dans lua/autorun/server/workshop.lua.
]]--

SunsetPhone = SunsetPhone or {}
SunsetPhone.Config = SunsetPhone.Config or {}

local C = SunsetPhone.Config

-- Logs detailles en console (appels, SMS, numeros). Mets a false une fois verifie.
C.Debug = true

-- Classe du SWEP.
C.WeaponClass = "weapon_sunset_iphone"

-- Donner le telephone a chaque (re)spawn ? Les metiers listes dans GiveExcludedJobs
-- (nom de team ou variable TEAM_XXX) n'en recoivent pas.
C.GiveOnSpawn = true
C.GiveExcludedJobs = {
    -- "Clochard",
}

-- Le joueur peut-il jeter le telephone (touche "lacher l'arme") ? false = impossible.
C.AllowDrop = false

-- Modele vu dans la main des AUTRES joueurs (iPhone X [Prop], workshop 1361470125).
-- Offset par rapport a l'os de la main droite (ValveBiped.Bip01_R_Hand) : a caler en
-- jeu si le telephone n'est pas bien place. pos = Vector(avant, gauche, haut).
C.WorldModel = "models/dk_props/iphonex/ipx.mdl"
C.WorldModelPos = Vector(4.4, 2.6, -2.2)
C.WorldModelAng = Angle(10, -30, 220)
C.HoldType = "slam"

-- Commande console et commandes de chat qui sortent/ouvrent le telephone.
C.OpenCommand = "sunset_iphone"
C.ChatCommands = { "!phone", "/phone", "!tel", "/tel", "!telephone", "/telephone" }

-- Touche qui ouvre le telephone directement (0 = desactive, sinon KEY_P par exemple).
-- Clic gauche avec le telephone en main l'ouvre de toute facon.
C.OpenKey = 0

-- Faut-il tenir le telephone en main pour l'ouvrir ? true = la commande sort d'abord
-- le telephone (les autres joueurs le voient), puis l'ecran s'affiche.
C.RequireWeapon = true

-- Taille de l'ecran : fraction de la hauteur de l'ecran du joueur, et marge (fraction).
C.ScreenHeight = 0.80
C.ScreenMargin = 0.02

-- Telephone en main mais ferme : il depasse du bas de l'ecran de cette fraction de sa
-- hauteur (on voit l'heure et les notifications). A l'ouverture il glisse vers le haut.
C.PeekFraction = 0.30

-- Vitesse du glissement (plus grand = plus rapide).
C.SlideSpeed = 9

-- Numeros : prefixe + chiffres aleatoires (06 + 8 chiffres = 10 chiffres au total).
C.NumberPrefix = "06"
C.NumberDigits = 8

-- Nom de l'operateur affiche dans la barre d'etat.
C.Carrier = "Sunset"

-- Fonds d'ecran disponibles dans Reglages (fichiers dans materials/sunseteasy_iphone/wallpapers/).
C.Wallpapers = {
    { id = "night",  name = "Nuit",   file = "night.jpg"  },
    { id = "sunset", name = "Sunset", file = "sunset.jpg" },
    { id = "dark",   name = "Sombre", file = "dark.jpg"   },
}
C.DefaultWallpaper = "night"

-- Sons (dans sound/sunseteasy_iphone/ du pack content).
C.Sounds = {
    ring   = "sunseteasy_iphone/ring.wav",   -- appel entrant (marimba, boucle de 3 s)
    dial   = "sunseteasy_iphone/dial.wav",   -- appel sortant (440 Hz, cadence FR, boucle de 5 s)
    sms    = "sunseteasy_iphone/sms.wav",
    unlock = "sunseteasy_iphone/unlock.wav",
    tap    = "sunseteasy_iphone/tap.wav",
}
-- Duree exacte des deux boucles (doit correspondre aux fichiers .wav)
C.RingLoop = 3.0
C.DialLoop = 5.0

-- Appels : duree de sonnerie avant "pas de reponse" (secondes) et voix par telephone
-- (les deux joueurs en appel s'entendent quelle que soit la distance).
C.RingDuration = 25
C.VoiceCalls = true

-- SMS : longueur max, delai mini entre deux SMS (secondes), messages gardes par
-- conversation lors de la synchronisation.
C.MaxSMSLength = 300
C.SMSCooldown = 1
C.SMSHistory = 60
C.MaxContacts = 100

-- Petites annonces : duree de vie avant retrait automatique (secondes).
C.AdsMaxAge = 7 * 24 * 3600

-- Application Printers : classe de l'entite a lire (addon Elegant Printers) et
-- rafraichissement automatique de l'ecran, en secondes.
C.PrinterClass = "sent_elegant_printer"
C.PrinterRefresh = 4

-- Envoyer les icones, sons et le modele aux clients (resource.AddFile).
-- A passer a false une fois le contenu publie sur le workshop.
C.SendResources = true

-- Zoom de l'appareil photo : bornes et pas de la molette.
C.ZoomMin = 1
C.ZoomMax = 3.2
C.ZoomStep = 0.15

-- Selfie : distance (unites) entre le joueur et la camera, et hauteur du bras.
C.SelfieDistance = 55
C.SelfieHeight = 4

-- Photos (app Camera) : qualite JPEG (1-100, 80 ~ 250 ko en 1080p), delai entre deux
-- photos (secondes), taille des morceaux envoyes au serveur (octets, < 64 ko) et
-- nombre max de photos par joueur. Le webhook Discord est dans sv_photos.lua.
C.PhotoQuality = 80
C.PhotoCooldown = 4
C.PhotoChunk = 30000
C.PhotoChunkDelay = 0.04
C.MaxPhotos = 300

-- Cache disque des photos (data/sunseteasy_iphone/photos/). A 0 : DESACTIVE, le
-- client affiche directement l'image depuis Discord et ne stocke rien. C'est le
-- reglage par defaut : les liens perimes sont rafraichis par le serveur, et on
-- evite d'accumuler des milliers de fichiers chez chaque joueur.
-- Une valeur > 0 garde les N dernieres photos vues (affichage instantane hors ligne).
-- Les avatars de contacts, eux, restent toujours en cache : ils sont peu nombreux.
C.PhotoCacheMax = 0
C.AvatarCacheMax = 40

-- AirDrop : portee (unites source ; 400 ~ 10 m) et duree d'une demande avant abandon.
-- Le destinataire doit avoir le telephone EN MAIN pour etre visible et recevoir.
C.AirdropRange = 400
C.AirdropTimeout = 30
C.AirdropCooldown = 3

-- Reprendre la commande de chat !911 a notre compte : les appels de service
-- passent par l'app Services du telephone, la commande n'a plus lieu d'etre.
C.Disable911Command = true

-- Services ajoutes a ceux de l'addon 911 (CONFIG_SERVICES). Chaque entree a la
-- meme forme : les metiers qui recoivent l'appel, la description et l'icone.
C.ExtraServices = {
    ["Taxi"] = { teams = { "TEAM_TAXI" }, desc = "Appelle un taxi !", icon = "services/sign.png", price = 0 },
    ["Pompiers"] = { teams = { "TEAM_POMPIER", "TEAM_CHEFPOMPIER" }, desc = "Appelle les sapeurs-pompiers !", icon = "services/siren.png", price = 0 },
}

-- Renommage des services existants (l'addon 911 garde son fichier intact).
C.ServiceRenames = {
    ["Secouriste"] = "Médecin",
}

-- Grades autorises a moderer l'app X (voir la publication, son auteur, la supprimer).
-- Liste des rangs staff du serveur, de Modérateur Stagiaire vers le haut.
C.StaffRanks = {
    ["superadmin"] = true, ["responsablestaff"] = true,
    ["adminsnr"] = true, ["admin"] = true, ["adminjnr"] = true,
    ["chefmodo"] = true, ["supermodo"] = true,
    ["modosnr"] = true, ["modo"] = true, ["modojnr"] = true, ["modostg"] = true,
}

-- Snap : duree (secondes) avant que l'image d'un snap ouvert soit effacee de Discord,
-- et nombre de messages gardes par conversation.
C.SnapDeleteDelay = 30
C.SnapHistory = 40
-- Flammes : il faut au moins un snap de CHAQUE cote dans cette fenetre (secondes)
-- pour que le compteur monte ; au-dela, il retombe a zero.
C.SnapStreakWindow = 24 * 3600
-- Flammes perdues : l'un des deux amis peut les rallumer en Suncoins, pour
-- les deux, pendant SnapRestoreWindow secondes apres la perte.
C.SnapRestorePrice = 3            -- Suncoins par jour de flamme
C.SnapRestoreWindow = 48 * 3600

-- Annuaire : l'app Telephone liste les joueurs connectes avec leur numero.
-- false = il faut connaitre le numero de quelqu'un pour le joindre (on se le
-- donne en jeu, par AirDrop ou de vive voix). Choix du serveur : pas d'annuaire.
C.PublicDirectory = false

-- Haut-parleur pendant un appel : les joueurs a moins de cette distance (unites
-- Source) de celui qui l'active entendent l'interlocuteur.
C.SpeakerRange = 220

-- Version affichee dans Reglages > A propos.
C.Version = "1.0.0"
]=])
A("addons/sunseteasy_iphone/lua/","sunseteasy_iphone/sh_services.lua",[=[
--[[
    SunsetEasyRP - iPhone
    Partage : lien avec l'addon d'appels d'urgence (opti_gms_911)

    CE FICHIER DOIT TOURNER DES DEUX COTES. `CONFIG_SERVICES` est declare dans le
    fichier partage de l'addon 911, donc chaque camp a SA copie : n'ajouter le
    taxi que cote serveur le rendait invisible dans l'app du telephone, qui lit
    la copie CLIENT.

    Deux choses :
      - on ajoute nos propres services (le taxi) a ceux de CONFIG_SERVICES, pour
        qu'ils apparaissent dans l'app Services du telephone ET que le serveur
        d'origine accepte l'appel ;
      - on retire la commande de chat !911 : les appels passent par le telephone.

    Rien n'est modifie dans l'addon 911 lui-meme : si ce fichier disparait, la
    commande et les services d'origine reviennent tels quels.
]]--

local C = SunsetPhone.Config

-- Les metiers sont declares en variables globales (TEAM_TAXI...) par DarkRP :
-- on les resout au dernier moment, une fois les metiers crees.
local function ResolveTeams(tNames)
    local tTeams = {}
    for _, vTeam in ipairs(tNames or {}) do
        local iTeam = isnumber(vTeam) and vTeam or _G[vTeam]
        if isnumber(iTeam) then tTeams[#tTeams + 1] = iTeam end
    end
    return tTeams
end

local function InstallExtraServices()
    if not istable(CONFIG_SERVICES) or not istable(CONFIG_SERVICES.Settings) then return false end

    -- Renommages : la nouvelle clef reprend exactement l'ancienne definition
    for sOld, sNew in pairs(C.ServiceRenames or {}) do
        local tOld = CONFIG_SERVICES.Settings[sOld]
        if tOld and not CONFIG_SERVICES.Settings[sNew] then
            CONFIG_SERVICES.Settings[sNew] = tOld
            CONFIG_SERVICES.Settings[sOld] = nil
            SunsetPhone:Log("Service %s renomme en %s", sOld, sNew)
        end
    end

    for sName, tService in pairs(C.ExtraServices or {}) do
        if not CONFIG_SERVICES.Settings[sName] then
            local tTeams = ResolveTeams(tService.teams)
            if #tTeams == 0 then
                SunsetPhone:Log("Service %s ignore : aucun metier valide", sName)
            else
                CONFIG_SERVICES.Settings[sName] = {
                    Teams       = tTeams,
                    Description = tService.desc or ("Appelle " .. sName),
                    icon        = tService.icon or "services/siren.png",
                    price       = tService.price or 0,
                    CustomCheck = function() return true end,
                    FailMessage = "Indisponible.",
                    plyOnline   = tService.plyOnline or 0,
                }
                SunsetPhone:Log("Service %s ajoute (%d metier(s))", sName, #tTeams)
            end
        end
    end
    return true
end

-- La config 911 est construite sur Initialize : on passe apres.
local function Install(iTry)
    if InstallExtraServices() then return end
    if (iTry or 0) > 10 then return end
    timer.Simple(3, function() Install((iTry or 0) + 1) end)
end

hook.Add("Initialize", "SunsetPhone:Services", function()
    timer.Simple(5, function() Install(0) end)
end)
timer.Simple(8, function() Install(0) end)

-- La commande de chat n'a plus lieu d'etre : tout passe par l'app Services.
if SERVER and C.Disable911Command then
    timer.Simple(10, function()
        if hook.GetTable()["PlayerSay"] and hook.GetTable()["PlayerSay"]["servicesCommand"] then
            hook.Remove("PlayerSay", "servicesCommand")
            SunsetPhone:Log("Commande !911 desactivee (les appels passent par le telephone)")
        end
    end)
end
]=])
A("addons/sunseteasy_jobperso/lua/","sunseteasy_jobperso/cl_admin.lua",[=[
--[[
    Job perso : le menu du staff (superadmin, /jobperso).
    À gauche les jobs, à droite la fiche. Rien ne part au serveur avant « Créer » ou « Enregistrer ».
]]--

local J = SunsetJobPerso
local Cfg = J.Config
local SUI, C

local iChoisi = 0               -- place ouverte, 0 = nouveau job
local b = {}                    -- la fiche en cours de modification
local tPacks = {}               -- [numéro Workshop] = { titre, taille }, "attente" ou "absent"
local fnInfo                    -- remet à jour la ligne d'information du skin affichée

local function Brouillon(p)
    local j = J.Jobs[p]
    iChoisi = j and p or 0
    if not j then
        b = { qui = "", nom = "", desc = "", salaire = Cfg.Salaires[1], licence = false, armes = {}, options = {}, wsid = "", skin = "",
            jours = Cfg.JoursDefaut }
        return
    end
    b = { nom = j.nom, desc = j.desc, salaire = j.salaire, licence = j.licence, armes = table.Copy(j.armes),
        options = table.Copy(j.options), wsid = j.wsid, skin = j.skin }
end

local function Action(sNom, t)
    net.Start("SunsetJobPerso:Action")
    net.WriteString(sNom)
    net.WriteUInt(iChoisi, 8)
    net.WriteString(util.TableToJSON(t or {}))
    net.SendToServer()
end

------------------------------------------------------------------------ armes du serveur
local tArmes
local tVendues = {}
for _, t in ipairs(Cfg.Armes) do tVendues[t[1]] = t[2] end
local function Armes()
    if tArmes then return tArmes end
    tArmes = {}
    for _, w in ipairs(weapons.GetList()) do
        local sClasse, sNom = w.ClassName, w.PrintName
        if sClasse and w.Spawnable and isstring(sNom) and sNom ~= "" and not tVendues[string.lower(sClasse)] then
            if sNom:sub(1, 1) == "#" then sNom = language.GetPhrase(sNom:sub(2)) end
            tArmes[#tArmes + 1] = { nom = sNom, valeur = string.lower(sClasse) }
        end
    end
    table.sort(tArmes, function(x, y) return string.lower(x.nom) < string.lower(y.nom) end)
    for i, t in ipairs(Cfg.Armes) do table.insert(tArmes, i, { nom = t[2], valeur = t[1] }) end     -- celles de la boutique d'abord
    return tArmes
end

local function NomArme(sClasse)
    if tVendues[sClasse] then return tVendues[sClasse] end
    local w = weapons.GetStored(sClasse)
    local s = w and isstring(w.PrintName) and w.PrintName ~= "" and w.PrintName or sClasse
    return s:sub(1, 1) == "#" and language.GetPhrase(s:sub(2)) or s
end

local function Joueurs()
    local t = {}
    for _, p in ipairs(player.GetHumans()) do t[#t + 1] = { nom = p:Nick(), valeur = p:SteamID64() } end
    return t
end

------------------------------------------------------------------------ la fiche
local function Remplir(vD, W, H, fRefaire)
    local y, iEcart, iCh = 0, SUI.R(0.5), SUI.R(2.4)
    local j = J.Jobs[iChoisi]

    local function Titre(s, x, c)
        local v = SUI.Label(vD, s, "Medium", 0.8, c or C.Muted)
        v:SetPos(x or 0, y)
        return v
    end
    local function Champ(sTitre, sCle, x, w, iMax, sExemple, fChange)
        Titre(sTitre, x)
        local v = vD:Add("SUI.Entry")
        v:SetPos(x, y + SUI.R(1.4))
        v:SetSize(w, iCh)
        v:SetMaxLength(iMax)
        v:SetPlaceholder(sExemple)
        v:SetValue(b[sCle])
        function v:OnChange(s) b[sCle] = s if fChange then fChange(s) end end
        return v
    end
    -- Des pastilles à la suite, avec retour à la ligne ; y avance tout seul
    local function Puces(vP, t, x0, iY, w)
        local x = x0
        for _, e in ipairs(t) do
            local v = vP:Add("SUI.Chip")
            v:SetData(e.nom)
            if e.icone then v:SetIcon(e.icone) end
            v:SetActive(e.actif)
            if x > x0 and x + v:GetWide() > x0 + w then x, iY = x0, iY + SUI.R(2.2) end
            v:SetPos(x, iY)
            v.DoClick = function() e.clic() timer.Simple(0, fRefaire) end
            x = x + v:GetWide() + iEcart
        end
        return iY + SUI.R(1.9)
    end
    -- Propositions sous un champ de recherche, sur une ligne
    local function Propositions(iY, tTout, sCherche, fClic)
        local v = SUI.Container(vD)
        v:SetPos(0, iY)
        v:SetSize(W, SUI.R(1.9))
        function v:Chercher(s)
            self:Clear()
            s = string.lower(string.Trim(s))
            local x = 0
            for _, e in ipairs(tTout) do
                if s == "" or string.find(string.lower(e.nom), s, 1, true) or string.find(e.valeur, s, 1, true) then
                    local vP = self:Add("SUI.Chip")
                    vP:SetData(e.nom)
                    if x + vP:GetWide() > W then vP:Remove() break end
                    vP:SetPos(x, 0)
                    vP.DoClick = function() fClic(e) timer.Simple(0, fRefaire) end
                    x = x + vP:GetWide() + iEcart
                end
            end
        end
        v:Chercher(sCherche)
        return v
    end

    -- joueur et durée
    if j then
        local vA = SUI.Avatar(vD, SUI.R(2.6), j.sid, j.pseudo ~= "" and j.pseudo or "?")
        vA:SetPos(0, y)
        local vN = SUI.Label(vD, j.pseudo ~= "" and j.pseudo or j.sid, "Bold", 1, C.Txt)
        vN:SetPos(SUI.R(3.3), y)
        local vF = SUI.Label(vD, "Job " .. J.Duree(j), "Medium", 0.8, j.actif and C.Muted or C.Red)
        vF:SetPos(SUI.R(3.3), y + SUI.R(1.4))
        for i, t in ipairs({ { "Sans fin", 0 }, { "+ 30 jours", 30 }, { "+ 7 jours", 7 } }) do
            local v = vD:Add("SUI.Button")
            v:SetLabel(t[1])
            v:SetStyle("ghost")
            v:SetFontSize(0.8)
            v:SetSize(SUI.R(7), iCh)
            v:SetPos(W - i * SUI.R(7) - (i - 1) * iEcart, y)
            v.DoClick = function() Action("prolonger", { jours = t[2] }) end
        end
        y = y + SUI.R(3.4)
    else
        local vP
        Champ("Joueur", "qui", 0, SUI.R(30), 40, "Pseudo ou SteamID", function(s) vP:Chercher(s) end)
        Titre("Durée", SUI.R(31.5))
        local t = {}
        for _, n in ipairs({ 7, 30, 90, 0 }) do
            t[#t + 1] = { nom = n == 0 and "Sans fin" or n .. " jours", actif = b.jours == n, clic = function() b.jours = n end }
        end
        Puces(vD, t, SUI.R(31.5), y + SUI.R(1.65), W - SUI.R(31.5))
        y = y + SUI.R(4.2)
        vP = Propositions(y, Joueurs(), b.qui, function(e) b.qui = e.valeur end)
        y = y + SUI.R(2.5)
    end

    -- le métier
    Champ("Nom du métier", "nom", 0, SUI.R(20), 32, "Chauffeur de maître")
    Champ("Description (dans le F4)", "desc", SUI.R(21), W - SUI.R(21), 200, "Ce que fait ce métier")
    y = y + SUI.R(4.4)

    Titre("Paie")
    Titre("Licence d'arme", SUI.R(21))
    local t = {}
    for _, n in ipairs(Cfg.Salaires) do t[#t + 1] = { nom = n .. " €", actif = b.salaire == n, clic = function() b.salaire = n end } end
    Puces(vD, t, 0, y + SUI.R(1.4), SUI.R(21))
    Puces(vD, { { nom = b.licence and "Oui" or "Non", actif = b.licence, clic = function() b.licence = not b.licence end } }, SUI.R(21), y + SUI.R(1.4), SUI.R(10))
    y = y + SUI.R(3.9)

    Titre("Options")
    t = {}
    for _, o in ipairs(Cfg.Options) do
        t[#t + 1] = { nom = o.nom, actif = b.options[o.cle] == true, clic = function() b.options[o.cle] = not b.options[o.cle] or nil end }
    end
    y = Puces(vD, t, 0, y + SUI.R(1.4), W) + SUI.R(0.6)

    -- armes
    Titre(#b.armes > 0 and ("Armes (%d)"):format(#b.armes) or "Armes")
    y = y + SUI.R(1.4)
    if #b.armes > 0 then
        t = {}
        for i, s in ipairs(b.armes) do t[i] = { nom = NomArme(s), icone = "x", actif = true, clic = function() table.remove(b.armes, i) end } end
        y = Puces(vD, t, 0, y + SUI.R(0.25), W) + SUI.R(0.35)
    end
    t = {}
    for _, e in ipairs(Armes()) do if not table.HasValue(b.armes, e.valeur) then t[#t + 1] = e end end
    local vE = vD:Add("SUI.Entry")
    vE:SetPos(0, y)
    vE:SetSize(W, iCh)
    vE:SetMaxLength(40)
    vE:SetPlaceholder("Chercher une arme à ajouter")
    local vProp = Propositions(y + SUI.R(2.8), t, "", function(e) b.armes[#b.armes + 1] = e.valeur end)
    function vE:OnChange(s) vProp:Chercher(s) end
    y = y + SUI.R(5.2)

    -- skin
    local vInfo
    local function Info()
        if not IsValid(vInfo) then return end
        local sId = b.wsid:match("[?&]id=(%d+)") or b.wsid:match("^%s*(%d+)%s*$")
        local tPack = sId and tPacks[sId]
        if sId and not tPack then
            tPack, tPacks[sId] = "attente", "attente"
            timer.Simple(0, function()
                steamworks.FileInfo(sId, function(r)
                    tPacks[sId] = r and r.title and { titre = r.title, taille = (tonumber(r.size) or 0) / 1000000 } or "absent"
                    fnInfo()
                end)
            end)
        end
        local s, c = "Sans pack : le modèle de base du serveur.", C.Muted
        if tPack == "attente" then
            s = "Recherche du pack…"
        elseif tPack == "absent" then
            s, c = "Pack introuvable sur le Workshop.", C.Red
        elseif tPack then
            local sPack = (("%s, %.1f Mo"):format(tPack.titre, tPack.taille):gsub("%.(%d Mo)$", ",%1"))
            if tPack.taille > Cfg.SkinMaxMo then
                s, c = sPack .. " : trop lourd (" .. Cfg.SkinMaxMo .. " Mo au maximum).", C.Red
            elseif j and j.wsid == sId and j.pret then
                s, c = sPack .. " : installé sur le serveur.", C.Green
            else
                s, c = sPack .. " : ajoute-le à la collection du serveur, il arrive au redémarrage.", C.Gold
            end
        end
        vInfo:SetText(SUI.Ellipsis(s, SUI.Font("Medium", 0.8), W))
        vInfo:SetTextColor(c)
        vInfo:SizeToContents()
    end
    fnInfo = Info
    Champ("Skin : lien ou numéro Workshop", "wsid", 0, SUI.R(24), 120, "https://steamcommunity.com/sharedfiles/…", function()
        timer.Create("SunsetJobPerso:Pack", 0.4, 1, Info)
    end)
    Champ("Modèle (trouvé tout seul)", "skin", SUI.R(25), W - SUI.R(25), 160, "models/…/nom.mdl")
    y = y + SUI.R(4.1)
    vInfo = Titre("")
    Info()
    y = y + SUI.R(1.7)
    if j and j.choix then
        t = {}
        for _, s in ipairs(j.choix) do t[#t + 1] = { nom = string.GetFileFromFilename(s), actif = b.skin == s, clic = function() b.skin = s end } end
        Puces(vD, t, 0, y, W)
    end

    -- en bas
    local iBas = H - iCh
    local vOk = vD:Add("SUI.Button")
    vOk:SetLabel(j and "Enregistrer" or "Créer le job")
    vOk:SetFontSize(0.9)
    vOk:SetSize(SUI.R(12), iCh)
    vOk:SetPos(W - vOk:GetWide(), iBas)
    function vOk:DoClick() Action("enregistrer", b) end
    if not j then return end

    local vS = vD:Add("SUI.Button")
    vS:SetLabel("Supprimer")
    vS:SetStyle("danger")
    vS:SetFontSize(0.85)
    vS:SetSize(SUI.R(12), iCh)
    vS:SetPos(0, iBas)
    function vS:DoClick()
        if (self.fConfirme or 0) > CurTime() then Action("supprimer") return end
        self.fConfirme = CurTime() + 3
        self:SetLabel("Cliquer encore")
        timer.Simple(3, function() if IsValid(self) then self:SetLabel("Supprimer") end end)
    end
    if j.options.spawn then
        local vP = vD:Add("SUI.Button")
        vP:SetLabel(j.pose and "Déplacer l'apparition ici" or "Poser l'apparition ici")
        vP:SetStyle(j.pose and "success" or "ghost")
        vP:SetFontSize(0.85)
        vP:SetSize(SUI.R(16), iCh)
        vP:SetPos(SUI.R(12.6), iBas)
        function vP:DoClick() Action("poser") end
    end
end

------------------------------------------------------------------------ la fenêtre
function J.MenuAdmin()
    if not LocalPlayer():IsSuperAdmin() then return end
    SUI = SunsetUI
    if not SUI or not SUI.CreateMenu then return end
    C = SUI.Col
    if IsValid(J.vAdmin) then J.vAdmin:Remove() end

    local vMenu, vWin = SUI.CreateMenu({ w = 78, h = 48, bNotice = false, bCloseOnDim = false })
    J.vAdmin, vMenu.vWin = vMenu, vWin
    local iM, W, H = SUI.R(1.6), vWin:GetWide(), vWin:GetTall()

    local vTitre = SUI.Label(vWin, "Jobs perso", "Bold", 1.35, C.Txt)
    vTitre:SetPos(iM, SUI.R(1.5))
    local vX = vWin:Add("SUI.Button")
    vX:SetStyle("close")
    vX:SetIcon("x")
    vX:SetSize(SUI.R(2.3), SUI.R(2.3))
    vX:SetPos(W - iM - vX:GetWide(), SUI.R(1.35))
    function vX:DoClick() vMenu:Close() end

    local y, wG = SUI.R(5), SUI.R(19)
    local vListe = vWin:Add("SUI.Scroll")
    vListe:SetPos(iM, y)
    vListe:SetSize(wG, H - y - SUI.R(4.6))
    local vNouveau = vWin:Add("SUI.Button")
    vNouveau:SetLabel("Nouveau job perso")
    vNouveau:SetStyle("ghost")
    vNouveau:SetFontSize(0.85)
    vNouveau:SetSize(wG, SUI.R(2.4))
    vNouveau:SetPos(iM, H - iM - vNouveau:GetTall())
    function vNouveau:DoClick() vMenu:Ouvrir(0) end

    local vFiche
    local function Fiche()
        if not IsValid(vMenu) then return end
        if IsValid(vFiche) then vFiche:Remove() end
        vFiche = SUI.Container(vWin)
        vFiche:SetPos(iM * 2 + wG, y)
        vFiche:SetSize(W - wG - iM * 3, H - y - iM)
        Remplir(vFiche, vFiche:GetWide(), vFiche:GetTall(), Fiche)
    end

    -- La liste seulement : un changement fait par un autre admin n'efface pas la fiche en cours
    function vMenu:Rafraichir()
        vListe:Clear()
        local n = 0
        for p = 1, Cfg.Places do
            local j = J.Jobs[p]
            if j then
                n = n + 1
                local v = vListe:AddRow("DButton", SUI.R(3.4), SUI.R(0.4))
                v:SetText("")
                function v:Paint(w, h)
                    local bOn = iChoisi == p
                    SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, (bOn or self:IsHovered()) and C.HoverO or C.RowO, bOn and C.Acc2 or C.StrokeO)
                    local iMax, f1, f2 = w - SUI.R(1.8), SUI.Font("Bold", 0.88), SUI.Font("Medium", 0.74)
                    draw.SimpleText(SUI.Ellipsis(j.nom, f1, iMax), f1, SUI.R(0.9), h * 0.33, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(SUI.Ellipsis((j.pseudo ~= "" and j.pseudo or j.sid) .. ", " .. J.Duree(j), f2, iMax), f2, SUI.R(0.9), h * 0.69,
                        j.actif and C.Muted or C.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    return true
                end
                function v:DoClick() vMenu:Ouvrir(p) end
            end
        end
        vTitre:SetText(("Jobs perso : %d sur %d"):format(n, Cfg.Places))
        vTitre:SizeToContents()
    end
    function vMenu:Ouvrir(p)
        Brouillon(p)
        Fiche()
    end
    vMenu:Rafraichir()
    vMenu:Ouvrir(J.Jobs[iChoisi] and iChoisi or 0)
end
concommand.Add("sunset_jobperso", function() J.MenuAdmin() end)

net.Receive("SunsetJobPerso:Reponse", function()
    local bOk, s, p = net.ReadBool(), net.ReadString(), net.ReadUInt(8)
    if not IsValid(J.vAdmin) then return end
    -- les jobs à jour sont arrivés juste avant ce message
    if bOk then J.vAdmin:Ouvrir(p) end
    SUI.Toast(J.vAdmin.vWin, s, bOk and 2.5 or 4, bOk and C.Green or C.Red)
end)
]=])
A("addons/sunseteasy_jobperso/lua/","sunseteasy_jobperso/cl_carte.lua",[=[
--[[
    Job perso : la carte pro (arme weapon_sunseteasy_carte_pro).
    Même carte en main que la carte de police, dont on reprend le placement et le fond
    (addon sunseteasy_cartepolice). Ici, seulement ce qu'il y a écrit dessus.
]]--

local J = SunsetJobPerso
local W, H = 600, 378

local cTexte, cGris, cGris2 = Color(238, 240, 255), Color(154, 160, 195), Color(98, 104, 138)
local cFond, cOrange, cJaune, cSombre = Color(17, 21, 44), Color(255, 122, 72), Color(255, 177, 85), Color(30, 18, 14)

local Carte = {}
J.Carte = setmetatable(Carte, { __index = function(_, k) return SunsetCartePolice and SunsetCartePolice[k] end })

-- Photo de profil Steam, peinte à la main
local tPhotos = {}
local function Photo(p)
    local v = tPhotos[p]
    if not IsValid(v) then
        v = vgui.Create("AvatarImage")
        v:SetPlayer(p, 184)
        v:SetPaintedManually(true)
        tPhotos[p] = v
    end
    return v
end
timer.Create("SunsetJobPerso:Photos", 30, 0, function()
    for p, v in pairs(tPhotos) do
        if not IsValid(p) then v:Remove() tPhotos[p] = nil end
    end
end)

local function Ecrire(s, sGraisse, iTaille, x, y, c, iMax, iAlign)
    local f = Sunset:Font3D2D(sGraisse, iTaille)
    if iMax then s = SunsetUI.Ellipsis(s, f, iMax) end
    draw.SimpleText(s, f, x, y, c, iAlign or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function Carte:DessinerCarte(p, bDos, mFond)
    if mFond then
        surface.SetMaterial(mFond)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, W, H)
    else
        draw.RoundedBox(28, 0, 0, W, H, cFond)
    end
    local j = J.JobDe(p)
    local sMetier = j and j.nom or p.getDarkRPVar and p:getDarkRPVar("job") or "Sans métier"
    if bDos then
        Ecrire(sMetier, "Bold", 46, W / 2, H / 2 - 16, cTexte, W - 90, TEXT_ALIGN_CENTER)
        Ecrire("Sunset EasyRP  ·  carte professionnelle", "Medium", 20, W / 2, H / 2 + 34, cGris, nil, TEXT_ALIGN_CENTER)
        return
    end

    Ecrire("SUNSET EASYRP", "SemiBold", 22, 36, 40, cGris)
    Ecrire("Carte professionnelle", "Bold", 36, 34, 78, cTexte)

    local x, y, r = 104, 200, 66
    SunsetUI.Disc(x, y, r, cOrange)
    SunsetUI.Disc(x, y, r - 5, cFond)
    r = r - 9
    SunsetUI.ClipBegin(r, x - r, y - r, r * 2, r * 2)
    local v = Photo(p)
    v:SetPos(x - r, y - r)
    v:SetSize(r * 2, r * 2)
    v:PaintManual()
    SunsetUI.ClipEnd()

    local tx = 200
    local sNom = p.getDarkRPVar and p:getDarkRPVar("rpname") or ""
    Ecrire("TITULAIRE", "SemiBold", 20, tx, 164, cGris2)
    Ecrire(sNom ~= "" and sNom or p:Nick(), "Bold", 38, tx, 200, cTexte, W - tx - 36)
    if j and j.desc ~= "" then Ecrire(j.desc, "Medium", 20, tx, 238, cGris, W - tx - 36) end

    draw.RoundedBox(29, 36, 292, W - 72, 58, cJaune)
    Ecrire(sMetier, "Bold", 30, W / 2, 321, cSombre, W - 130, TEXT_ALIGN_CENTER)
end

-- Dans la main des autres joueurs, tendue vers celui qui est en face
local function EnMain(p)
    local iOs = p:LookupBone("ValveBiped.Bip01_R_Hand")
    local vMain = iOs and p:GetBonePosition(iOs)
    if not vMain then return end
    local a = Angle(0, p:EyeAngles().y, 0)
    local vAvant, vDroite = a:Forward(), a:Right()
    J.Carte:CarteDansLEspace(p, vMain + vAvant * 4.5 - vDroite * 4 + a:Up() * 3.4, vAvant, -vDroite, 7.2)
end

-- SUNSET PERF 21/12/2026 : capture client du 21/12 (114 joueurs) : 0,06 ms par image pour ce tour des
-- joueurs. Les porteurs viennent de la liste commune SunsetPorteurs (zz_fix_darkrp_perf, 5 tours par
-- seconde pour tous les addons) ; tout le reste est toujours verifie a chaque image.
hook.Add("PostDrawTranslucentRenderables", "SunsetJobPerso:Carte", function(bProfondeur, bCiel)
    if bProfondeur or bCiel or not SunsetCartePolice then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    for _, p in ipairs(SunsetPorteurs and SunsetPorteurs.De("weapon_sunseteasy_carte_pro") or player.GetAll()) do
        local w = IsValid(p) and p:GetActiveWeapon()
        if IsValid(w) and w:GetClass() == "weapon_sunseteasy_carte_pro" and p:Alive() and not p:GetNoDraw() and not p:IsDormant()
            and (p ~= ply or ply:ShouldDrawLocalPlayer()) and p:GetPos():DistToSqr(ply:GetPos()) < 600 * 600 then
            EnMain(p)
        end
    end
end)
]=])
A("addons/sunseteasy_jobperso/lua/","sunseteasy_jobperso/cl_jobs.lua",[=[
--[[
    Job perso : réception des jobs, et le métier dans le menu F4 de son propriétaire (lui seul le voit).
]]--

local J = SunsetJobPerso
local C = J.Config

-- Le F4 ne montre que les métiers de sa liste, par nom
local sNomF4

function J.MajF4()
    local F, ply = SF4 and SF4.Config, LocalPlayer()
    if not F or not F.JobsList or not IsValid(ply) then return end
    local sNom
    for _, j in pairs(J.Jobs) do
        if j.sid == ply:SteamID64() and J.Actif(j) then sNom = j.nom end
    end
    if sNomF4 and sNomF4 ~= sNom then F.JobsList[sNomF4] = nil end
    sNomF4 = sNom
    local bRubrique = table.HasValue(F.CategoriesAvailable, C.CategorieF4)
    if sNom then
        F.JobsList[sNom] = C.CategorieF4
        if not bRubrique then table.insert(F.CategoriesAvailable, 1, C.CategorieF4) end
    elseif bRubrique then
        table.RemoveByValue(F.CategoriesAvailable, C.CategorieF4)
    end
end

net.Receive("SunsetJobPerso:Jobs", function()
    local t = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))) or "")
    if not istable(t) then return end
    local tJobs = {}
    for _, j in ipairs(t) do tJobs[j.p] = j end
    J.Appliquer(tJobs)
    J.MajF4()
    if IsValid(J.vAdmin) then J.vAdmin:Rafraichir() end
end)

local function Demander()
    net.Start("SunsetJobPerso:Pret")
    net.SendToServer()
end
hook.Add("InitPostEntity", "SunsetJobPerso:Demande", Demander)
]=])
A("addons/sunseteasy_jobperso/lua/","sunseteasy_jobperso/sh_config.lua",[=[
--[[
    Job perso : réglages (serveur + client)
]]--

SunsetJobPerso = SunsetJobPerso or {}
local J = SunsetJobPerso
J.Config = J.Config or {}
local C = J.Config

-- Nombre de jobs perso possibles en même temps. Le seul réglage qui demande un redémarrage.
C.Places = 40

-- Couleur du métier (HUD, tableau des scores) et rubrique du menu F4, visible du seul propriétaire
C.Couleur = Color(255, 177, 85)
C.CategorieF4 = "Job perso"

-- Catégorie DarkRP de chaque côté : d'autres addons s'en servent (le conteneur, par exemple)
C.CategorieCivil = "Légal"
C.CategorieIllegal = "Illégal"

-- Porté tant que le skin du Workshop n'est pas encore sur le serveur
C.SkinAttente = "models/player/group01/male_07.mdl"
C.SkinMaxMo = 20                        -- au-dessus, le menu le signale en rouge

C.Salaires = { 45, 100, 250, 500 }      -- choix du menu, par paie (toutes les 2 minutes)
C.SalaireMax = 500
C.Gilet = 100
C.GiletDelai = 120                      -- secondes avant de pouvoir recevoir un gilet neuf
C.JoursDefaut = 30                      -- durée proposée pour un nouveau job

-- Les armes vendues sur la boutique (mêmes classes que essais/job-perso-options.js) : proposées en premier dans le menu,
-- sous leur nom de vente. Le menu permet toujours d'en mettre une autre.
C.Armes = {
    { "tfa_ins2_arx160", "ARX 160" },
    { "weapon_neon_rifle", "Fusil Plasma" },
    { "tfa_ins2_warface_amp_dsr1_nikke_d", "DSR1" },
    { "tfa_glock", "Glock 18" },
    { "weapon_squid_knife", "Couteau Squid" },
    { "weapon_vape_balloon", "Ballon" },
    { "weapon_vape_american", "Vape américaine" },
    { "weapon_vape_juicy", "Vape juicy" },
    { "weapon_vape_hallucinogenic", "Vape hallucinogène" },
}

-- Les options vendues. Les clés sont aussi celles de la page de la boutique (essais/job-perso-options.js).
--   illegal : une seule suffit pour ranger le métier dans la catégorie DarkRP « Illégal »
--   entite  : objet du F4 (onglet Entités) ouvert au métier
--   armes   : données en plus des armes choisies
C.Options = {
    { cle = "munitions", nom = "Munitions illimitées" },
    { cle = "weed",      nom = "Cannabis",           illegal = true, entite = "mkweed_tent" },
    { cle = "cocaine",   nom = "Cocaïne",            illegal = true, entite = "mkcocaine_tent" },
    { cle = "meth",      nom = "Meth",               illegal = true, entite = "mkmeth_tent" },
    { cle = "braqueur",  nom = "Braqueur",           illegal = true },
    { cle = "cambriole", nom = "Kit de cambrioleur", illegal = true, armes = { "lockpick", "bkeypads_cracker" } },
    { cle = "gilet",     nom = "Gilet pare-balles" },
    { cle = "qg",        nom = "QG" },
    { cle = "spawn",     nom = "Point d'apparition" },
    { cle = "carte",     nom = "Carte pro",          armes = { "weapon_sunseteasy_carte_pro" } },
}

-- Les listes de métiers des autres addons où inscrire le nom du job (lues au moment de s'en servir)
--   vraie : table [nom] = true ; suite : liste de noms
C.Listes = {
    weed     = { { vraie = function() return MKWeed and MKWeed.Config and MKWeed.Config.JobsTablet end } },
    cocaine  = { { vraie = function() return MKCocaine and MKCocaine.Config and MKCocaine.Config.JobsTablet end } },
    meth     = { { vraie = function() return MKMeth and MKMeth.Config and MKMeth.Config.JobsTablet end } },
    braqueur = {
        { suite = function() return BR_RobberJobs end },                                        -- banque
        { vraie = function() return SNR and SNR.Config and SNR.Config.JobsRobbery end },        -- supérettes
    },
}
]=])
A("addons/sunseteasy_jobperso/lua/","sunseteasy_jobperso/sh_places.lua",[=[
--[[
    Job perso : les places de métier (serveur + client, à l'identique des deux côtés).

    Les places sont créées une seule fois, après tous les métiers de jobs.lua : les numéros des métiers
    existants ne bougent pas. Ensuite on ne fait que changer ce qu'il y a dedans.
]]--

local J = SunsetJobPerso
local C = J.Config

J.Jobs = J.Jobs or {}               -- [place] = job actif
J.ParNom = J.ParNom or {}           -- [nom du métier] = place
J.Equipes = J.Equipes or {}         -- [place] = numéro de métier DarkRP
J.ParEquipe = J.ParEquipe or {}     -- l'inverse
local tAnnuler = J.tAnnuler or {}   -- [place] = ce qu'il faut retirer des listes des autres addons
J.tAnnuler = tAnnuler

function J.NomLibre(p) return "Job perso " .. p .. " (libre)" end

-- Le job du métier que ce joueur exerce, ou nil
function J.JobDe(ply)
    local p = IsValid(ply) and J.ParEquipe[ply:Team()]
    return p and J.Actif(J.Jobs[p]) and J.Jobs[p] or nil
end

-- Décidé par le serveur : l'horloge des joueurs peut être fausse
function J.Actif(j) return j ~= nil and j.actif == true end

-- « sans fin », « jusqu'au 15/01/2027 » ou « terminé »
function J.Duree(j)
    if not j.actif then return "terminé" end
    return j.fin == 0 and "sans fin" or "jusqu'au " .. os.date("%d/%m/%Y", j.fin)
end

------------------------------------------------------------------------ création des places
function J.CreerPlaces()
    if not DarkRP or not DarkRP.createJob then return end
    -- Déjà là ? DarkRP rechargé en entier oublie tous les métiers : il faut alors les refaire
    local tPremier = RPExtraTeams[J.Equipes[1] or 0]
    if tPremier and tPremier.command == "jobperso1" then return end
    J.Equipes, J.ParEquipe = {}, {}
    for p, t in pairs(tAnnuler) do
        for _, f in ipairs(t) do f() end
        tAnnuler[p] = nil
    end
    for p = 1, C.Places do
        local iEquipe = DarkRP.createJob(J.NomLibre(p), {
            color = C.Couleur,
            model = { C.SkinAttente },
            description = "",
            weapons = {},
            command = "jobperso" .. p,
            max = 1,
            salary = 45,
            admin = 0,
            vote = false,
            hasLicense = false,
            candemote = false,
            category = C.CategorieCivil,
            customCheck = function(ply)
                local j = J.Jobs[p]
                return J.Actif(j) and IsValid(ply) and ply:SteamID64() == j.sid
            end,
            CustomCheckFailMsg = "Ce job perso appartient à un autre joueur.",
            PlayerSpawn = function(ply) if J.Equiper then J.Equiper(ply, J.Jobs[p]) end end,
        })
        if not iEquipe then return end
        J.Equipes[p] = iEquipe
        J.ParEquipe[iEquipe] = p
    end
    J.Appliquer(J.Jobs)
end
-- ProtectedCall : une erreur ici s'écrit dans la console, mais DarkRP finit de démarrer
hook.Add("loadCustomDarkRPItems", "SunsetJobPerso", function() ProtectedCall(J.CreerPlaces) end)

------------------------------------------------------------------------ remplir une place
-- Le skin demandé s'il est installé, sinon celui d'attente (jamais de « ERROR » en jeu)
function J.SkinInstalle(s) return isstring(s) and s ~= "" and file.Exists(s, "GAME") end

local function Armes(j)
    local t = {}
    for _, c in ipairs(j.armes) do t[#t + 1] = c end
    for _, o in ipairs(C.Options) do
        if o.armes and j.options[o.cle] then
            for _, c in ipairs(o.armes) do if not table.HasValue(t, c) then t[#t + 1] = c end end
        end
    end
    return t
end

-- Inscrit le métier dans les listes des autres addons. Peut être rappelé : ne fait que ce qui manque.
local function Inscrire(p, j)
    local t, iEquipe = tAnnuler[p], J.Equipes[p]
    local function Vraie(tListe, sNom)
        if not istable(tListe) or tListe[sNom] ~= nil then return end
        tListe[sNom] = true
        t[#t + 1] = function() tListe[sNom] = nil end
    end
    local function Suite(tListe, v)
        if not istable(tListe) or table.HasValue(tListe, v) then return end
        tListe[#tListe + 1] = v
        t[#t + 1] = function() table.RemoveByValue(tListe, v) end
    end
    if not j then
        -- une place vide ne doit pas apparaître dans les impôts du maire
        Vraie(Slawer and Slawer.Mayor and Slawer.Mayor.CFG and Slawer.Mayor.CFG.TaxesBlacklist, J.NomLibre(p))
        return
    end
    for _, o in ipairs(C.Options) do
        if j.options[o.cle] then
            for _, l in ipairs(C.Listes[o.cle] or {}) do
                if l.vraie then Vraie(l.vraie(), j.nom) else Suite(l.suite(), j.nom) end
            end
            if o.entite then
                for _, e in pairs(DarkRPEntities or {}) do
                    if e.ent == o.entite and istable(e.allowed) then Suite(e.allowed, iEquipe) end
                end
            end
        end
    end
end

local function Remplir(p)
    local iEquipe = J.Equipes[p]
    local tJob = iEquipe and RPExtraTeams[iEquipe]
    if not tJob then return end
    for _, f in ipairs(tAnnuler[p] or {}) do f() end
    tAnnuler[p] = {}

    local j = J.Actif(J.Jobs[p]) and J.Jobs[p] or nil
    local sNom = j and j.nom or J.NomLibre(p)
    local sCategorie = C.CategorieCivil
    for _, o in ipairs(C.Options) do
        if o.illegal and j and j.options[o.cle] then sCategorie = C.CategorieIllegal end
    end
    if tJob.category ~= sCategorie then
        DarkRP.removeFromCategory(tJob, "jobs")
        tJob.name = sNom
        DarkRP.addToCategory(tJob, "jobs", sCategorie)
    end
    tJob.name = sNom
    tJob.description = j and j.desc or ""
    tJob.model = { j and J.SkinInstalle(j.skin) and j.skin or C.SkinAttente }
    tJob.weapons = j and Armes(j) or {}
    tJob.salary = j and j.salaire or 45
    tJob.hasLicense = j ~= nil and j.licence == true
    team.SetUp(iEquipe, sNom, C.Couleur)
    if j then
        J.ParNom[sNom] = p
        util.PrecacheModel(tJob.model[1])
    end
    Inscrire(p, j)
end

-- tJobs : [place] = job. Remplace tout ce qui était en place.
function J.Appliquer(tJobs)
    J.Jobs, J.ParNom = tJobs, {}
    for p = 1, #J.Equipes do Remplir(p) end
    hook.Run("SunsetJobPerso.Change")
end

-- Un lua refresh d'un autre addon refait ses listes de métiers sans les nôtres : on les remet
timer.Create("SunsetJobPerso:Listes", 20, 0, function()
    for p in ipairs(J.Equipes) do
        if tAnnuler[p] then Inscrire(p, J.Actif(J.Jobs[p]) and J.Jobs[p] or nil) end
    end
    if CLIENT then J.MajF4() end
end)

------------------------------------------------------------------------ recherche d'un métier par son nom
-- Sunset:FindJobByName (menu F4) garde les noms en mémoire et ne voit pas les nôtres changer
function J.Envelopper()
    if not Sunset or not Sunset.FindJobByName or Sunset.FindJobByName == J.fnTrouver then return end
    local fnAvant = Sunset.FindJobByName
    J.fnTrouver = function(self, sNom)
        local p = isstring(sNom) and J.ParNom[sNom]
        if p then return J.Equipes[p], RPExtraTeams[J.Equipes[p]] end
        return fnAvant(self, sNom)
    end
    Sunset.FindJobByName = J.fnTrouver
end
hook.Add("InitPostEntity", "SunsetJobPerso:Envelopper", function() J.Envelopper() end)
J.Envelopper()
]=])
A("addons/sunseteasy_journaliste/lua/","sunseteasy_journal/cl_hud.lua",[=[
--[[
    SunsetEasyRP - Journaliste
    Client : recapitulatif en haut a gauche

    Style "Epure" du serveur (13/12/2026) : pas de boite, un trait de couleur,
    du texte contoure (outils Sunset.Epure de la lib), touches dessinees comme
    des touches. Range avec les autres affichages du haut gauche (E.Pile).
      - journaliste : pellicule, edition en vente (prix, ventes), delai avant la
        prochaine edition, puis les commandes de l'outil en main ;
      - autre joueur, journal en main : le numero et son titre, et les commandes.
    Masque dans le viseur de l'appareil (le viseur a ses propres indications).
    Masquable : convar client journal_hud 0.
]]--

local C = SunsetJournal.Config

local cvHud = CreateClientConVar("journal_hud", "1", true, false, "Récapitulatif du journaliste en haut à gauche (0 = masqué)", 0, 1)

local E     -- Sunset.Epure, pris a la premiere image (la lib peut se charger apres ce fichier)

-- coupe un texte trop long avec "..." sans couper un caractere accentue
local function Couper(s, sPolice, fMax)
    surface.SetFont(sPolice)
    if surface.GetTextSize(s) <= fMax then return s end
    while #s > 3 and surface.GetTextSize(s .. "...") > fMax do
        local iFin = #s - 1
        while iFin > 1 and (string.byte(s, iFin + 1) or 0) >= 128 and (string.byte(s, iFin + 1) or 0) < 192 do
            iFin = iFin - 1
        end
        s = string.sub(s, 1, iFin)
    end
    return s .. "..."
end

-- Commandes de l'outil en main
local function Commandes(wep, bJournaliste)
    local sClasse = IsValid(wep) and wep:GetClass() or ""
    if sClasse == "sunseteasy_appareil_photo" then
        return {
            { "Clic G", "Prendre une photo" },
            { "Clic D", "Viseur (molette : zoom)" },
            { "R", "Ouvrir la rédaction" },
        }
    elseif sClasse == "sunseteasy_journal_vente" then
        return {
            { "Clic G", "Vendre au joueur visé" },
            { "Clic D", "Choisir l'édition à vendre" },
            { "R", "Ouvrir la rédaction" },
        }
    elseif sClasse == "sunseteasy_journal" then
        return {
            { "Clic G", "Lire le journal" },
            { "Clic D", "Mes anciens numéros" },
            { "R", "Jeter le journal" },
        }
    elseif bJournaliste then
        return { { "!redaction", "Ouvrir la rédaction" } }
    end
    return {}
end

-- SUNSET PERF 22/12/2026 : textes du recapitulatif, refaits 4 fois par seconde ou quand
-- l'arme en main ou le metier change (avant : a chaque image)
local tInfos, sTitre, sSous, sEtat, colEtat, tCmd
local fProchain, wepVu, bVu = 0, nil, nil

local function Construire(lp, wep, bJournaliste)
    -- lignes d'information : { libelle, valeur, couleur }
    tInfos = {}
    sTitre, sSous, sEtat, colEtat = nil, nil, nil, nil
    if bJournaliste then
        sTitre = "JOURNALISTE"
        local tPell = SunsetJournal.MaPellicule
        if not tPell then SunsetJournal.DemanderPellicule() end
        local bPleine = tPell and #tPell >= C.PhotosMax
        tInfos[#tInfos + 1] = { "Pellicule", tPell and ("%d / %d"):format(#tPell, C.PhotosMax) or "...", bPleine and E.cRouge or E.cTexte }
        if SunsetJournal.EnvoiEnCours() then
            tInfos[#tInfos + 1] = { "Photo", "envoi en cours...", E.cAmbre }
        end
        local id = lp:GetNW2Int("SJ_Edition", 0)
        if id > 0 then
            tInfos[#tInfos + 1] = { "En vente", ("mon n°%d  ·  %s"):format(lp:GetNW2Int("SJ_Numero", 0), SunsetJournal.Prix(lp:GetNW2Int("SJ_Prix", 0))), E.cTexte }
            tInfos[#tInfos + 1] = { "Exemplaires vendus", tostring(lp:GetNW2Int("SJ_Ventes", 0)), E.cVert }
            sEtat, colEtat = "EN VENTE", E.cVert
        else
            tInfos[#tInfos + 1] = { "En vente", "aucune édition", E.cGris }
            sEtat, colEtat = "À PUBLIER", E.cAmbre
        end
        local fReste = lp:GetNW2Float("SJ_ProchainePub", 0) - CurTime()
        tInfos[#tInfos + 1] = { "Prochaine édition", fReste > 1 and ("dans " .. SunsetJournal.Duree(fReste)) or "possible", fReste > 1 and E.cGris or E.cVert }
        if IsValid(wep) and wep.IsSunsetAppareil then
            local tFiltre = C.Filtres[wep.iFiltre or 1]
            tInfos[#tInfos + 1] = { "Filtre", (tFiltre and tFiltre.nom or "Couleur") .. "  (R dans le viseur)", E.cTexte }
        end
    else
        local id = wep:GetEdition()
        local ed = id > 0 and SunsetJournal.Edition(id)
        sTitre = ed and ("JOURNAL N°%d"):format(ed.numero or id) or "JOURNAL"
        sSous = ed and ("« " .. SunsetJournal.Majuscules(ed.titre) .. " »" .. ((ed.auteur or "") ~= "" and ("  ·  " .. ed.auteur) or "")) or SunsetJournal.NOM
    end
    tCmd = Commandes(wep, bJournaliste)
end

hook.Add("HUDPaint", "SunsetJournal:HUD", function()
    if not cvHud:GetBool() then return end
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    local wep = lp:GetActiveWeapon()
    if IsValid(wep) and wep.IsSunsetAppareil and wep:GetViseur() then return end

    local bJournaliste = SunsetJournal.IsJournalist(lp)
    local bJournal = IsValid(wep) and wep:GetClass() == "sunseteasy_journal"
    if not bJournaliste and not bJournal then return end

    if RealTime() >= fProchain or wep ~= wepVu or bJournaliste ~= bVu then
        fProchain, wepVu, bVu = RealTime() + 0.25, wep, bJournaliste
        Construire(lp, wep, bJournaliste)
    end

    local U = E.U
    local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local hTitre, hLigne, hCmd = U(22), U(20), U(24)
    local h = hTitre + (sSous and hLigne or 0) + #tInfos * hLigne
    if #tCmd > 0 then h = h + U(4) + #tCmd * hCmd end

    -- place dans la pile du haut gauche (5 = recapitulatif du metier, 6 = journal en main)
    local x = U(25)
    local y = E.Pile("hg", bJournaliste and "journaliste" or "journal", bJournaliste and 5 or 6, h)

    local xT = x + E.Trait(x, y + U(2), h - U(4), bJournaliste and colEtat or E.cAmbre) + U(9)

    -- titre et etat
    local cy = y + hTitre / 2
    local tw = E.Texte(sTitre, pTitre, xT, cy, E.cTexte)
    if sEtat then E.Texte(sEtat, pPetit, xT + tw + U(9), cy, colEtat) end
    local ly = y + hTitre
    if sSous then
        E.Texte(Couper(sSous, pPetit, U(400)), pPetit, xT, ly + hLigne / 2, E.cGris)
        ly = ly + hLigne
    end

    -- informations : les libelles a gauche, les valeurs alignees sur une colonne
    local wLib = 0
    for _, t in ipairs(tInfos) do wLib = math.max(wLib, (E.Largeur(t[1], pPetit))) end
    for _, t in ipairs(tInfos) do
        local my = ly + hLigne / 2
        E.Texte(t[1], pPetit, xT, my, E.cGris)
        E.Texte(t[2], pVal, xT + wLib + U(14), my, t[3])
        ly = ly + hLigne
    end

    -- commandes : la touche puis son action
    if #tCmd > 0 then
        ly = ly + U(4)
        local wTouche = 0
        for _, t in ipairs(tCmd) do wTouche = math.max(wTouche, E.LargeurTouche(t[1], 12)) end
        for _, t in ipairs(tCmd) do
            local my = ly + hCmd / 2
            E.Touche(xT, my, t[1], 12)
            E.Texte(t[2], pPetit, xT + wTouche + U(8), my, E.cTexte)
            ly = ly + hCmd
        end
    end
end)
]=])
A("addons/sunseteasy_journaliste/lua/","sunseteasy_journal/cl_lecteur.lua",[=[
--[[
    SunsetEasyRP - Journaliste
    Client : editions (cache), lecture d'un journal, liste "mes numeros", theme des menus
]]--

local C = SunsetJournal.Config

---------------------------------------------------------------------------
-- Theme commun des menus (palette Sunset : bleu nuit + orange)
---------------------------------------------------------------------------
local T = {
    fond     = Color(16, 22, 38, 250),
    panneau  = Color(24, 32, 52),
    ligne    = Color(32, 42, 66),
    survol   = Color(46, 60, 92),
    accent   = Color(255, 138, 76),
    accent2  = Color(232, 104, 48),
    vert     = Color(46, 204, 113),
    rouge    = Color(231, 76, 60),
    texte    = Color(235, 240, 250),
    pale     = Color(150, 162, 185),
    voile    = Color(6, 8, 14, 225),
    carte    = Color(16, 22, 38, 225),
}
SunsetJournal.Theme = T

local tUI = {}
function SunsetJournal.FontUI(iTaille, bGras)
    local iPx = math.max(math.Round(iTaille * ScrH() / 1080), 10)
    local sName = ("SunsetJournal.UI.%d.%s"):format(iPx, bGras and "b" or "m")
    if not tUI[sName] then
        surface.CreateFont(sName, { font = bGras and "Montserrat Bold" or "Montserrat Medium", size = iPx, weight = bGras and 700 or 500, extended = true })
        tUI[sName] = true
    end
    return sName
end
local FontUI = SunsetJournal.FontUI

-- Bouton plat du theme
function SunsetJournal.Bouton(pParent, sText, colFond, fnClic)
    local b = vgui.Create("DButton", pParent)
    b:SetText("")
    b.sText = sText
    b.col = colFond or T.ligne
    b.Paint = function(self, w, h)
        local col = self.col
        if not self:IsEnabled() then col = T.ligne
        elseif self:IsHovered() then col = Color(math.min(col.r + 18, 255), math.min(col.g + 18, 255), math.min(col.b + 18, 255)) end
        draw.RoundedBox(6, 0, 0, w, h, col)
        draw.SimpleText(self.sText, FontUI(17, true), w / 2, h / 2, self:IsEnabled() and T.texte or T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function(self)
        surface.PlaySound("ui/buttonclick.wav")
        if fnClic then fnClic(self) end
    end
    return b
end

---------------------------------------------------------------------------
-- Cache des editions
---------------------------------------------------------------------------
SunsetJournal.Editions = SunsetJournal.Editions or {}
local tEditions = SunsetJournal.Editions
local tRefus, tDemandes = {}, {}

-- Renvoie l'edition (ou nil) et son etat : "ok", "attente", "interdite", "absente"
function SunsetJournal.Edition(id)
    if not id or id <= 0 then return nil, "absente" end
    local ed = tEditions[id]
    if ed then return ed, "ok" end
    local r = tRefus[id]
    if r and r.jusqua > RealTime() then return nil, r.etat end
    if (tDemandes[id] or 0) <= RealTime() then
        tDemandes[id] = RealTime() + 4
        net.Start("SunsetJournal:Edition:Demande")
            net.WriteUInt(id, 20)
        net.SendToServer()
    end
    return nil, "attente"
end

net.Receive("SunsetJournal:Edition", function()
    local id = net.ReadUInt(20)
    tDemandes[id] = nil
    if net.ReadBool() then
        local sBlob = net.ReadData(net.ReadUInt(16))
        local sJson = util.Decompress(sBlob)
        local t = sJson and util.JSONToTable(sJson)
        if istable(t) then
            local ed = SunsetJournal.Normaliser(t)
            ed.id = id
            ed.date = tonumber(t.date) or os.time()
            ed.auteur = isstring(t.auteur) and t.auteur or ""
            ed.auteurId = isstring(t.auteurId) and t.auteurId or ""
            ed.auteurSteam = isstring(t.auteurSteam) and t.auteurSteam or ""
            ed.prix = tonumber(t.prix) or C.PrixDefaut
            ed.numero = tonumber(t.numero) or id
            tEditions[id] = ed
            tRefus[id] = nil
        end
    else
        tRefus[id] = { etat = net.ReadBool() and "interdite" or "absente", jusqua = RealTime() + 8 }
    end
    hook.Run("SunsetJournal:Edition", id)
end)

---------------------------------------------------------------------------
-- Lecture (id d'une edition, ou directement une table : apercu de la redaction)
---------------------------------------------------------------------------
local tZooms = { 1, 1.45, 2 }

function SunsetJournal.OuvrirLecteur(id)
    if IsValid(SunsetJournal.pLecteur) then SunsetJournal.pLecteur:Remove() end

    local p = vgui.Create("EditablePanel")
    SunsetJournal.pLecteur = p
    p:SetSize(ScrW(), ScrH())
    p:SetPos(0, 0)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.iZoom = 1
    p.fZoom = 1
    p.fOuvert = RealTime()
    surface.PlaySound("physics/cardboard/cardboard_box_impact_soft" .. math.random(1, 3) .. ".wav")

    function p:Fermer()
        surface.PlaySound("physics/cardboard/cardboard_box_impact_soft1.wav")
        self:Remove()
    end

    function p:Think()
        if input.IsKeyDown(KEY_ESCAPE) then
            gui.HideGameUI()
            self:Fermer()
        end
        self.fZoom = Lerp(math.min(FrameTime() * 12, 1), self.fZoom, tZooms[self.iZoom])
        if math.abs(self.fZoom - tZooms[self.iZoom]) < 0.002 then self.fZoom = tZooms[self.iZoom] end
    end

    function p:OnMouseWheeled(iDelta)
        self.iZoom = math.Clamp(self.iZoom + (iDelta > 0 and 1 or -1), 1, #tZooms)
    end

    function p:OnMousePressed(iCode)
        if iCode == MOUSE_RIGHT then return self:Fermer() end
        if iCode == MOUSE_LEFT then self.iZoom = self.iZoom % #tZooms + 1 end
    end

    function p:Paint(w, h)
        local fAnim = math.min((RealTime() - self.fOuvert) / 0.25, 1)
        surface.SetDrawColor(T.voile.r, T.voile.g, T.voile.b, T.voile.a * fAnim)
        surface.DrawRect(0, 0, w, h)

        local ed, sEtat
        if istable(id) then ed, sEtat = id, "ok" else ed, sEtat = SunsetJournal.Edition(id) end
        if not ed then
            local sText = (sEtat == "attente" and "Chargement de l'édition…")
                or (sEtat == "interdite" and "Vous n'avez pas acheté cette édition.")
                or "Cette édition n'est plus disponible."
            draw.SimpleText(sText, FontUI(26, true), w / 2, h / 2, T.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local fBase = math.min(w * 0.94, h * 0.88 * 1.5)
            -- page dessinee en taille entiere de police : on arrondit la largeur
            local fW = math.Round(fBase * self.fZoom)
            local fH = fW / 1.5
            local mx, my = self:CursorPos()
            local x = fW <= w and (w - fW) / 2 or (w - fW) * math.Clamp(mx / w, 0, 1)
            local y = fH <= h * 0.92 and (h * 0.96 - fH) / 2 or (h - fH) * math.Clamp(my / h, 0, 1)
            local fGlisse = (1 - fAnim) * 60
            local px, py = math.Round(x), math.Round(y + fGlisse)
            -- SUNSET PERF 22/12/2026 : pendant le zoom, la page est dessinee a sa taille d'arrivee
            -- puis mise a l'echelle (avant : des dizaines de polices creees a chaque image)
            local fWc = math.Round(fBase * tZooms[self.iZoom])
            if fW == fWc then
                SunsetJournal.DessinerUne(ed, px, py, fW)
            else
                local m = Matrix()
                m:SetTranslation(Vector(px, py, 0))
                m:SetScale(Vector(fW / fWc, fW / fWc, 1))
                -- sans decoupe : elle couperait la page a l'ecran avant la mise a l'echelle
                local bAvant = DisableClipping(true)
                cam.PushModelMatrix(m, true)
                SunsetJournal.DessinerUne(ed, 0, 0, fWc)
                cam.PopModelMatrix()
                DisableClipping(bAvant)
            end
        end

        -- qui a ecrit ce journal (pour le signaler au staff s'il est troll)
        if ed and ed.auteur and ed.auteur ~= "" then
            local sQui = "Écrit par " .. ed.auteur
            if ed.auteurId and ed.auteurId ~= "" then sQui = sQui .. "  ·  " .. ed.auteurId end
            if ed.date and ed.id then sQui = sQui .. "  ·  publié le " .. os.date("%d/%m/%Y à %H:%M", ed.date) end
            if self.bStaff and ed.auteurSteam and ed.auteurSteam ~= "" then sQui = sQui .. "  ·  Steam : " .. ed.auteurSteam end
            local sFont = FontUI(16, true)
            surface.SetFont(sFont)
            local tw = surface.GetTextSize(sQui)
            local bh = math.Round(34 * ScrH() / 1080)
            draw.RoundedBox(8, 12, 8, tw + 28, bh, T.carte)
            draw.SimpleText(sQui, sFont, 26, 8 + bh / 2, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local sAide = "Clic gauche / molette : zoom      Clic droit / Échap : fermer"
        draw.SimpleText(sAide, FontUI(16), w / 2, h - 18, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end

    -- Staff : copier le SteamID de l'auteur, retirer l'edition
    p.bStaff = SunsetJournal.IsStaff(LocalPlayer()) and not istable(id)
    if p.bStaff then
        local k = ScrH() / 1080
        local function Edition() return (SunsetJournal.Edition(id)) end
        local bRetirer = SunsetJournal.Bouton(p, "Retirer cette édition", T.rouge, function()
            local ed = Edition()
            if not ed then return end
            SunsetJournal.Confirmer("RETIRER L'ÉDITION", ("Retirer le n°%d de %s (%s) ? Plus personne ne pourra le lire."):format(ed.numero, ed.auteur, ed.auteurId),
                "Retirer", function()
                    net.Start("SunsetJournal:Retirer")
                        net.WriteUInt(id, 20)
                    net.SendToServer()
                    if IsValid(p) then p:Remove() end
                end, T.rouge)
        end)
        bRetirer:SetSize(math.Round(220 * k), math.Round(34 * k))
        bRetirer:SetPos(ScrW() - bRetirer:GetWide() - 12, 8)
        local bCopier = SunsetJournal.Bouton(p, "Copier le SteamID", T.ligne, function()
            local ed = Edition()
            if not ed or ed.auteurId == "" then return end
            SetClipboardText(ed.auteurId)
            SunsetJournal.Notifier("SteamID copié : " .. ed.auteurId)
        end)
        bCopier:SetSize(math.Round(190 * k), math.Round(34 * k))
        bCopier:SetPos(ScrW() - bRetirer:GetWide() - bCopier:GetWide() - 22, 8)
    end
end

---------------------------------------------------------------------------
-- Mes numeros (achetes ou ecrits). bVendeur : seulement ses propres editions, avec
-- le bouton pour choisir celle que l'on vend.
---------------------------------------------------------------------------
function SunsetJournal.OuvrirMesEditions(bVendeur)
    if IsValid(SunsetJournal.pMes) then SunsetJournal.pMes:Remove() end
    net.Start("SunsetJournal:MesEditions:Demande")
    net.SendToServer()

    local f = vgui.Create("DFrame")
    SunsetJournal.pMes = f
    local fw, fh = math.min(ScrW() * 0.42, 680), math.min(ScrH() * 0.62, 620)
    f:SetSize(fw, fh)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    f.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, T.fond)
        draw.RoundedBoxEx(10, 0, 0, w, 54, T.panneau, true, true, false, false)
        draw.SimpleText(bVendeur and "MES ÉDITIONS" or "MES NUMÉROS", FontUI(22, true), 20, 27, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(SunsetJournal.NOM, FontUI(15), w - 56, 27, T.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        if not self.bRecu then
            draw.SimpleText("Chargement…", FontUI(18), w / 2, h / 2, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif self.bVide then
            draw.SimpleText(bVendeur and "Vous n'avez encore publié aucune édition." or "Vous n'avez encore aucun numéro.", FontUI(18), w / 2, h / 2, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    local bClose = SunsetJournal.Bouton(f, "×", T.ligne, function() f:Remove() end)
    bClose:SetSize(36, 36)
    bClose:SetPos(fw - 46, 9)

    local scroll = vgui.Create("DScrollPanel", f)
    scroll:Dock(FILL)
    scroll:DockMargin(14, 50, 14, 14)
    f.scroll = scroll

    hook.Add("SunsetJournal:MesEditions", f, function(self, tListe)
        if bVendeur then
            local tMiennes = {}
            for _, e in ipairs(tListe) do
                if e.auteurMoi then tMiennes[#tMiennes + 1] = e end
            end
            tListe = tMiennes
        end
        self.bRecu = true
        self.bVide = #tListe == 0
        for _, e in ipairs(tListe) do
            local row = self.scroll:Add("DButton")
            row:SetText("")
            row:Dock(TOP)
            row:DockMargin(0, 0, 0, 8)
            row:SetTall(math.Round(64 * ScrH() / 1080))
            row.Paint = function(pnl, w, h)
                draw.RoundedBox(8, 0, 0, w, h, pnl:IsHovered() and T.survol or T.ligne)
                draw.SimpleText("N° " .. e.numero, FontUI(22, true), 16, h / 2, T.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(SunsetJournal.Majuscules(e.titre), FontUI(17, true), 96, h * 0.36, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(SunsetJournal.Date(e.date) .. "  ·  " .. (e.auteurMoi and "écrit par vous" or ("par " .. e.auteur)),
                    FontUI(14), 96, h * 0.7, T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if e.auteurMoi and LocalPlayer():GetNW2Int("SJ_Edition", 0) == e.id then
                    draw.RoundedBox(6, w - 130, h / 2 - 15, 116, 30, T.vert)
                    draw.SimpleText("EN VENTE", FontUI(14, true), w - 72, h / 2, T.fond, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            if e.auteurMoi and SunsetJournal.IsJournalist(LocalPlayer()) then
                local bVendre = SunsetJournal.Bouton(row, "Vendre celle-ci", T.accent2, function()
                    net.Start("SunsetJournal:Vendre")
                        net.WriteUInt(e.id, 20)
                    net.SendToServer()
                end)
                bVendre:Dock(RIGHT)
                bVendre:DockMargin(0, 12, 14, 12)
                bVendre:SetWide(math.Round(150 * ScrH() / 1080))
                bVendre.Think = function(pnl) pnl:SetVisible(LocalPlayer():GetNW2Int("SJ_Edition", 0) ~= e.id) end
            end
            row.DoClick = function()
                surface.PlaySound("ui/buttonclick.wav")
                self:Remove()
                SunsetJournal.OuvrirLecteur(e.id)
            end
        end
    end)
end

net.Receive("SunsetJournal:MesEditions", function()
    local t = {}
    for i = 1, net.ReadUInt(8) do
        t[i] = { id = net.ReadUInt(20), numero = net.ReadUInt(16), titre = net.ReadString(), auteur = net.ReadString(), date = net.ReadUInt(32), auteurMoi = net.ReadBool() }
    end
    hook.Run("SunsetJournal:MesEditions", t)
end)
]=])
A("addons/sunseteasy_journaliste/lua/","sunseteasy_journal/cl_photos.lua",[=[
--[[
    SunsetEasyRP - Journaliste
    Client : photos (prise de vue, envoi au serveur, telechargement, cache disque)

    Prise de vue : la vue du joueur est redessinee dans une texture de
    Config.PhotoLargeur x Config.PhotoHauteur, sans HUD ni modele de vue, puis
    capturee en JPEG. La capture a lieu dans PostRender (render.Capture lit la
    cible de rendu courante, elle doit etre dessinee). Les filtres noir et blanc /
    sepia passent par une seconde texture (shader g_colourmodify, comme
    DrawColorModify).

    Cache : data/sunset_journal/<cle>.jpg (la cle contient un jeton aleatoire,
    deux photos differentes n'ont jamais le meme nom).
]]--

local C = SunsetJournal.Config
local CHUNK = SunsetJournal.CHUNK
local DIR = "sunset_journal"
file.CreateDir(DIR)

SunsetJournal.Photos = SunsetJournal.Photos or {}     -- cle -> { etat = "ok" / "attente" / "absent", mat }
local tPhotos = SunsetJournal.Photos

local function Chemin(sKey) return DIR .. "/" .. sKey .. ".jpg" end

local function Notifier(sText, bErreur)
    notification.AddLegacy(sText, bErreur and NOTIFY_ERROR or NOTIFY_GENERIC, 5)
    surface.PlaySound(bErreur and "buttons/button10.wav" or "buttons/button14.wav")
end
SunsetJournal.Notifier = Notifier

---------------------------------------------------------------------------
-- Telechargement (4 photos a la fois au plus)
---------------------------------------------------------------------------
local tAFaire, iEnCours = {}, 0

-- Largeur et hauteur lues dans l'en-tete du JPEG (marqueur SOF). Le materiau ne
-- convient pas : GMod agrandit l'image en puissances de 2 (1024 x 576 -> 1024 x 1024).
function SunsetJournal.TailleJpeg(s)
    if not s or #s < 10 or string.byte(s, 1) ~= 0xFF or string.byte(s, 2) ~= 0xD8 then return end
    local i, n = 3, #s
    while i + 8 <= n do
        if string.byte(s, i) ~= 0xFF then
            i = i + 1
        else
            local m = string.byte(s, i + 1)
            if m == 0xFF then
                i = i + 1
            elseif m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
                local h = string.byte(s, i + 5) * 256 + string.byte(s, i + 6)
                local w = string.byte(s, i + 7) * 256 + string.byte(s, i + 8)
                if w > 0 and h > 0 then return w, h end
                return
            elseif m == 0x01 or (m >= 0xD0 and m <= 0xD8) then
                i = i + 2
            else
                i = i + 2 + string.byte(s, i + 2) * 256 + string.byte(s, i + 3)
            end
        end
    end
end

local fRatioDefaut = C.PhotoLargeur / C.PhotoHauteur

local function ChargerFichier(sKey)
    if not file.Exists(Chemin(sKey), "DATA") then return nil end
    local mat = Material("../data/" .. Chemin(sKey), "smooth mips")
    if not mat or mat:IsError() then return nil end
    local w, h = SunsetJournal.TailleJpeg(file.Read(Chemin(sKey), "DATA"))
    return mat, (w and h) and w / h or fRatioDefaut
end

local iFrameCharge -- derniere image du jeu ou une photo du disque a ete chargee

-- Renvoie le materiau de la photo (ou nil tant qu'elle n'est pas arrivee), son etat
-- et son format (largeur / hauteur)
function SunsetJournal.Photo(sKey)
    if not SunsetJournal.IsPhotoKey(sKey) then return nil, "absent", fRatioDefaut end
    local t = tPhotos[sKey]
    if t then return t.mat, t.etat, t.ratio or fRatioDefaut end
    -- SUNSET PERF 22/12/2026 : une seule photo decodee par image du jeu (avant : toutes les
    -- vignettes visibles d'un coup). Les suivantes passent aux images d'apres.
    local mat, fRatio
    if file.Exists(Chemin(sKey), "DATA") then
        if iFrameCharge == FrameNumber() then return nil, "attente", fRatioDefaut end
        iFrameCharge = FrameNumber()
        mat, fRatio = ChargerFichier(sKey)
    end
    if mat then
        tPhotos[sKey] = { etat = "ok", mat = mat, ratio = fRatio }
        return mat, "ok", fRatio
    end
    tPhotos[sKey] = { etat = "attente" }
    tAFaire[#tAFaire + 1] = sKey
    return nil, "attente", fRatioDefaut
end

local function Termine(t, sEtat, mat, fRatio)
    if t.etat == "attente" and t.envoye then iEnCours = math.max(iEnCours - 1, 0) end
    t.etat, t.mat, t.ratio, t.parts, t.envoye = sEtat, mat, fRatio, nil, nil
end

hook.Add("Think", "SunsetJournal:Telechargements", function()
    while iEnCours < 4 and tAFaire[1] do
        local sKey = table.remove(tAFaire, 1)
        local t = tPhotos[sKey]
        if t and t.etat == "attente" and not t.envoye then
            t.envoye, t.depuis, t.parts, t.recu = true, RealTime(), {}, 0
            iEnCours = iEnCours + 1
            net.Start("SunsetJournal:Photo:Demande")
                net.WriteString(sKey)
            net.SendToServer()
        end
    end
    -- si plus rien n'arrive pendant 60 s, les photos en attente sont abandonnees
    -- (nouvel essai plus tard) ; tant que des morceaux arrivent, on attend
    if iEnCours > 0 then
        local fNow = RealTime()
        for sKey, t in pairs(tPhotos) do
            if t.envoye and fNow - t.depuis > 60 then
                Termine(t, "attente")
                tPhotos[sKey] = nil
            end
        end
    end
end)

net.Receive("SunsetJournal:Photo:Morceau", function()
    local sKey = net.ReadString()
    local iIndex = net.ReadUInt(8)
    local iTotal = net.ReadUInt(8)
    local iLen = net.ReadUInt(16)
    local sPart = iLen > 0 and net.ReadData(iLen) or ""
    -- accuse de reception d'abord (meme pour une photo qu'on n'attend plus) :
    -- le serveur n'envoie la suite qu'apres l'avoir recu
    if iTotal > 0 then
        net.Start("SunsetJournal:Photo:Ack")
        net.SendToServer()
    end
    local t = tPhotos[sKey]
    if not t or t.etat ~= "attente" or not t.parts then return end
    if iTotal == 0 then return Termine(t, "absent") end

    -- le flux avance : aucune des photos demandees n'est en panne
    local fNow = RealTime()
    for _, tAutre in pairs(tPhotos) do
        if tAutre.envoye then tAutre.depuis = fNow end
    end
    if not t.parts[iIndex] then
        t.parts[iIndex] = sPart
        t.recu = t.recu + 1
    end
    if t.recu < iTotal then return end
    for i = 1, iTotal do
        if not t.parts[i] then return Termine(t, "absent") end
    end
    file.Write(Chemin(sKey), table.concat(t.parts, "", 1, iTotal))
    local mat, fRatio = ChargerFichier(sKey)
    Termine(t, mat and "ok" or "absent", mat, fRatio)
end)

---------------------------------------------------------------------------
-- Pellicule du journaliste
---------------------------------------------------------------------------
SunsetJournal.MaPellicule = SunsetJournal.MaPellicule or nil

function SunsetJournal.DemanderPellicule(bForce)
    if not bForce and (SunsetJournal.fPelliculeDemande or 0) > RealTime() then return end
    SunsetJournal.fPelliculeDemande = RealTime() + 3
    net.Start("SunsetJournal:Pellicule:Demande")
    net.SendToServer()
end

function SunsetJournal.SupprimerPhoto(sKey)
    net.Start("SunsetJournal:Photo:Supprimer")
        net.WriteString(sKey)
    net.SendToServer()
end

net.Receive("SunsetJournal:Pellicule", function()
    local t = {}
    for i = 1, net.ReadUInt(8) do t[i] = net.ReadString() end
    SunsetJournal.MaPellicule = t
    hook.Run("SunsetJournal:Pellicule", t)
end)

---------------------------------------------------------------------------
-- Envoi d'une photo
---------------------------------------------------------------------------
function SunsetJournal.EnvoiEnCours()
    return SunsetJournal.sEnvoi ~= nil
end

-- Un morceau a la fois : le suivant part quand le serveur confirme (SunsetJournal:Photo:Suite)
local tEnvoi

local function EnvoyerSuivant()
    local e = tEnvoi
    if not e or e.i >= e.total then return end
    e.i = e.i + 1
    local sPart = string.sub(e.data, (e.i - 1) * CHUNK + 1, e.i * CHUNK)
    net.Start("SunsetJournal:Photo:Envoi")
        net.WriteUInt(e.i, 8)
        net.WriteUInt(e.total, 8)
        net.WriteUInt(#e.data, 24)
        net.WriteUInt(#sPart, 16)
        net.WriteData(sPart, #sPart)
    net.SendToServer()
end

function SunsetJournal.EnvoyerPhoto(sData)
    if SunsetJournal.sEnvoi then return false end
    SunsetJournal.sEnvoi = sData
    tEnvoi = { data = sData, total = math.ceil(#sData / CHUNK), i = 0 }
    EnvoyerSuivant()
    -- filet de securite si le serveur ne repond jamais
    timer.Create("SunsetJournal:EnvoiSecours", 60, 1, function()
        SunsetJournal.sEnvoi = nil
        tEnvoi = nil
    end)
    return true
end

net.Receive("SunsetJournal:Photo:Suite", function()
    EnvoyerSuivant()
end)

net.Receive("SunsetJournal:Photo:Resultat", function()
    local bOk = net.ReadBool()
    local sText = net.ReadString()
    local sData = SunsetJournal.sEnvoi
    SunsetJournal.sEnvoi = nil
    tEnvoi = nil
    timer.Remove("SunsetJournal:EnvoiSecours")
    if not bOk then return Notifier(sText, true) end
    if sData and SunsetJournal.IsPhotoKey(sText) then
        file.Write(Chemin(sText), sData)
        tPhotos[sText] = nil
    end
    local iNb = SunsetJournal.MaPellicule and (#SunsetJournal.MaPellicule + 1) or nil
    Notifier(iNb and ("Photo ajoutée à la pellicule (%d/%d)"):format(math.min(iNb, C.PhotosMax), C.PhotosMax) or "Photo ajoutée à la pellicule")
end)

---------------------------------------------------------------------------
-- Prise de vue
---------------------------------------------------------------------------
local W, H = C.PhotoLargeur, C.PhotoHauteur
local rtA, rtB, matCM

local function Cibles()
    if rtA then return end
    local iFlags = bit.bor(4, 8, 256, 512)   -- clamp S/T, sans mipmaps ni LOD
    rtA = GetRenderTargetEx("sunsetjournal_photo_a", W, H, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, iFlags, 0, IMAGE_FORMAT_RGB888)
    rtB = GetRenderTargetEx("sunsetjournal_photo_b", W, H, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, iFlags, 0, IMAGE_FORMAT_RGB888)
    matCM = CreateMaterial("sunsetjournal_photo_cm", "g_colourmodify", {
        ["$fbtexture"] = "sunsetjournal_photo_a",
        ["$ignorez"] = 1,
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
        ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    })
end

-- Derniere vue dessinee (position, angles, champ de vision zoom compris)
local tVue = {}
SunsetJournal.tVue = tVue
hook.Add("RenderScene", "SunsetJournal:Vue", function(vOrigin, aAngles, fFov)
    tVue[1], tVue[2], tVue[3] = vOrigin, aAngles, fFov
end)

-- Demande une photo pour la prochaine image ; fnFin(sJpeg ou nil)
function SunsetJournal.Capturer(tFiltre, fnFin)
    if SunsetJournal.tCapture then return false end
    SunsetJournal.tCapture = { frame = FrameNumber() + 1, filtre = tFiltre, fin = fnFin }
    return true
end

local function Teinte(col, iW, iH)
    cam.Start2D()
        render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
        surface.SetDrawColor(col.r, col.g, col.b, 255)
        surface.DrawRect(0, 0, iW, iH)
        render.OverrideBlend(false)
    cam.End2D()
end

local iPile = 0
local function Push(rt) render.PushRenderTarget(rt) iPile = iPile + 1 end
local function Pop() render.PopRenderTarget() iPile = iPile - 1 end

local function Prendre(tFiltre)
    Cibles()
    local tVue = tVue[1] and tVue or { EyePos(), EyeAngles(), LocalPlayer():GetFOV() }
    local tCap = { format = "jpeg", quality = C.PhotoQualite, x = 0, y = 0, w = W, h = H, alpha = false }

    Push(rtA)
        render.Clear(0, 0, 0, 255, true, true)
        render.RenderView({
            origin = tVue[1], angles = tVue[2], fov = tVue[3],
            x = 0, y = 0, w = W, h = H,
            drawhud = false, drawviewmodel = false, dopostprocess = false,
        })
        if not tFiltre or tFiltre.couleur == nil then
            local sData = render.Capture(tCap)
            Pop()
            return sData
        end
    Pop()

    Push(rtB)
        matCM:SetTexture("$fbtexture", rtA)
        matCM:SetFloat("$pp_colour_colour", tFiltre.couleur)
        matCM:SetFloat("$pp_colour_contrast", tFiltre.contraste or 1)
        matCM:SetFloat("$pp_colour_brightness", tFiltre.luminosite or 0)
        render.SetMaterial(matCM)
        render.DrawScreenQuad()
        if tFiltre.teinte then Teinte(tFiltre.teinte, math.max(W, ScrW()), math.max(H, ScrH())) end
        local sData = render.Capture(tCap)
    Pop()
    return sData
end

hook.Add("PostRender", "SunsetJournal:Capture", function()
    local p = SunsetJournal.tCapture
    if not p or FrameNumber() < p.frame then return end
    SunsetJournal.tCapture = nil

    SunsetJournal.bCapture = true
    local bOk, sData = pcall(Prendre, p.filtre)
    while iPile > 0 do Pop() end
    SunsetJournal.bCapture = false

    if not bOk then
        ErrorNoHalt("[Journal] Capture impossible : " .. tostring(sData) .. "\n")
        sData = nil
    end
    if not isstring(sData) or #sData < 100 then sData = nil end
    if p.fin then p.fin(sData) end
end)

---------------------------------------------------------------------------
-- Apercu du filtre dans le viseur + eclair blanc a l'ecran
---------------------------------------------------------------------------
local tCM = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
}

function SunsetJournal.AppareilEnMain()
    local pLocal = LocalPlayer()
    local wep = IsValid(pLocal) and pLocal:GetActiveWeapon()
    if IsValid(wep) and wep.IsSunsetAppareil then return wep end
end

hook.Add("RenderScreenspaceEffects", "SunsetJournal:Filtre", function()
    if SunsetJournal.bCapture then return end
    local wep = SunsetJournal.AppareilEnMain()
    if not wep or not wep:GetViseur() then return end
    local tFiltre = C.Filtres[wep.iFiltre or 1]
    if not tFiltre or tFiltre.couleur == nil then return end
    tCM["$pp_colour_colour"] = tFiltre.couleur
    tCM["$pp_colour_contrast"] = tFiltre.contraste or 1
    tCM["$pp_colour_brightness"] = tFiltre.luminosite or 0
    DrawColorModify(tCM)
    if tFiltre.teinte then Teinte(tFiltre.teinte, ScrW(), ScrH()) end
end)

hook.Add("PostDrawHUD", "SunsetJournal:Eclair", function()
    local f = SunsetJournal.fEclair
    if not f then return end
    local a = 1 - (RealTime() - f) / 0.35
    if a <= 0 then SunsetJournal.fEclair = nil return end
    surface.SetDrawColor(255, 255, 255, 230 * a)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end)
]=])
A("addons/sunseteasy_journaliste/lua/","sunseteasy_journal/cl_redaction.lua",[=[
--[[
    SunsetEasyRP - Journaliste
    Client : la redaction (mise en page de la une)

      - a gauche, la une telle qu'elle sera imprimee : clic sur un texte pour
        l'ecrire, clic sur un cadre photo puis sur une photo de la pellicule (ou
        glisser-deposer la photo sur le cadre), clic droit sur une photo pour la retirer ;
      - a droite, la pellicule (photos prises a l'appareil), le prix de vente et
        le bouton de publication.

    Le brouillon est garde sur le PC du journaliste (data/sunset_journal/brouillon.json).
    Le nom du journal ne fait pas partie du brouillon : il est fixe.
]]--

local C = SunsetJournal.Config
local T = SunsetJournal.Theme
local FontUI = SunsetJournal.FontUI
local Bouton = SunsetJournal.Bouton
local FICHIER = "sunset_journal/brouillon.json"
local DRAG = "SunsetJournalPhoto"

---------------------------------------------------------------------------
-- Brouillon
---------------------------------------------------------------------------
function SunsetJournal.Brouillon()
    if SunsetJournal.tBrouillon then return SunsetJournal.tBrouillon end
    local sRaw = file.Read(FICHIER, "DATA")
    local t = sRaw and util.JSONToTable(sRaw) or {}
    local b = SunsetJournal.Normaliser(t)
    b.prix = math.Clamp(math.floor(tonumber(t.prix) or C.PrixDefaut), C.PrixMin, C.PrixMax)
    SunsetJournal.tBrouillon = b
    return b
end

local function Sauver()
    timer.Create("SunsetJournal:Brouillon", 0.4, 1, function()
        if SunsetJournal.tBrouillon then file.Write(FICHIER, util.TableToJSON(SunsetJournal.tBrouillon)) end
    end)
end

local function PhotoUtilisee(b, sKey)
    for _, s in ipairs(SunsetJournal.PhotosDe(b)) do
        if s == sKey then return true end
    end
    return false
end

-- Une photo supprimee de la pellicule disparait aussi du brouillon
local function RetirerDuBrouillon(sKey)
    local b = SunsetJournal.Brouillon()
    if b.photo == sKey then b.photo = "" end
    for i = 1, 3 do
        if b.articles[i].photo == sKey then b.articles[i].photo = "" end
    end
    Sauver()
end

---------------------------------------------------------------------------
-- Fenetres du theme
---------------------------------------------------------------------------
local pModale

function SunsetJournal.ModaleOuverte()
    return IsValid(pModale)
end

local function Fenetre(fw, fh, sTitre)
    local f = vgui.Create("DFrame")
    pModale = f
    f:SetSize(fw, fh)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(true)
    f:MakePopup()
    f:DoModal()
    f.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, T.panneau)
        draw.RoundedBoxEx(10, 0, 0, w, 50, T.fond, true, true, false, false)
        draw.SimpleText(sTitre, FontUI(19, true), 18, 25, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return f
end

function SunsetJournal.Confirmer(sTitre, sTexte, sOk, fnOk, colOk)
    local k = ScrH() / 1080
    local f = Fenetre(math.Round(520 * k), math.Round(230 * k), sTitre)
    local lbl = vgui.Create("DLabel", f)
    lbl:SetFont(FontUI(17))
    lbl:SetTextColor(T.texte)
    lbl:SetText(sTexte)
    lbl:SetWrap(true)
    lbl:SetContentAlignment(7)
    lbl:Dock(FILL)
    lbl:DockMargin(18, 30, 18, 8)
    local bas = vgui.Create("DPanel", f)
    bas:Dock(BOTTOM)
    bas:SetTall(math.Round(44 * k))
    bas:DockMargin(14, 0, 14, 14)
    bas.Paint = nil
    local bOk = Bouton(bas, sOk, colOk or T.accent2, function() f:Remove() fnOk() end)
    bOk:Dock(RIGHT)
    bOk:SetWide(math.Round(170 * k))
    local bNon = Bouton(bas, "Annuler", T.ligne, function() f:Remove() end)
    bNon:Dock(RIGHT)
    bNon:DockMargin(0, 0, 10, 0)
    bNon:SetWide(math.Round(130 * k))
end

-- Saisie d'un texte de la une
local function EditerTexte(z, fnFin)
    local b = SunsetJournal.Brouillon()
    local k = ScrH() / 1080
    local f = Fenetre(math.Round(680 * k), math.Round((z.multiligne and 470 or 230) * k), SunsetJournal.Majuscules(z.libelle))

    local entry = vgui.Create("DTextEntry", f)
    entry:Dock(z.multiligne and FILL or TOP)
    entry:DockMargin(18, 26, 18, 8)
    if not z.multiligne then entry:SetTall(math.Round(44 * k)) end
    entry:SetMultiline(z.multiligne == true)
    entry:SetFont(FontUI(19))
    entry:SetUpdateOnType(true)
    entry:SetValue(SunsetJournal.GetChamp(b, z) or "")
    entry.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, T.ligne)
        self:DrawTextEntryText(T.texte, T.accent, T.texte)
    end
    -- longueur bornee, y compris pour un texte colle
    entry.AllowInput = function(self)
        return SunsetJournal.Longueur(self:GetValue()) >= z.limite
    end
    entry.OnValueChange = function(self, sVal)
        if SunsetJournal.Longueur(sVal) > z.limite then
            local sCut = string.sub(sVal, 1, utf8.offset(sVal, z.limite + 1) - 1)
            self:SetText(sCut)
            self:SetCaretPos(utf8.len(sCut) or #sCut)
        end
    end

    local bas = vgui.Create("DPanel", f)
    bas:Dock(BOTTOM)
    bas:SetTall(math.Round(44 * k))
    bas:DockMargin(14, 0, 14, 14)
    bas.Paint = function(self, w, h)
        local n = SunsetJournal.Longueur(entry:GetValue())
        draw.SimpleText(("%d / %d caractères"):format(n, z.limite), FontUI(15), 4, h / 2, n >= z.limite and T.accent or T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local function Valider()
        local sVal = SunsetJournal.Nettoyer(entry:GetValue(), z.limite, z.multiligne == true)
        SunsetJournal.SetChamp(b, z, sVal)
        Sauver()
        f:Remove()
        if fnFin then fnFin() end
    end
    local bOk = Bouton(bas, "Valider", T.accent2, Valider)
    bOk:Dock(RIGHT)
    bOk:SetWide(math.Round(150 * k))
    local bNon = Bouton(bas, "Annuler", T.ligne, function() f:Remove() end)
    bNon:Dock(RIGHT)
    bNon:DockMargin(0, 0, 10, 0)
    bNon:SetWide(math.Round(120 * k))
    local bVide = Bouton(bas, "Effacer", T.ligne, function() entry:SetValue("") entry:RequestFocus() end)
    bVide:Dock(RIGHT)
    bVide:DockMargin(0, 0, 10, 0)
    bVide:SetWide(math.Round(120 * k))

    if not z.multiligne then entry.OnEnter = Valider end
    entry:RequestFocus()
    entry:SetCaretPos(SunsetJournal.Longueur(entry:GetValue()))
end

---------------------------------------------------------------------------
-- Publication
---------------------------------------------------------------------------
local function Publier()
    local b = SunsetJournal.Brouillon()
    if b.titre == "" or b.photo == "" then
        return SunsetJournal.Notifier("Il faut au moins le grand titre et la photo principale.", true)
    end
    local fReste = LocalPlayer():GetNW2Float("SJ_ProchainePub", 0) - CurTime()
    if fReste > 1 then
        return SunsetJournal.Notifier(("Prochaine édition possible dans %s."):format(SunsetJournal.Duree(fReste)), true)
    end
    SunsetJournal.Confirmer("PUBLIER L'ÉDITION",
        ("Publier cette une au prix de %s l'exemplaire ?\nElle ne pourra plus être modifiée. Votre nom et votre SteamID sont imprimés dessus : un journal troll est sanctionné."):format(SunsetJournal.Prix(b.prix)),
        "Publier", function()
            local t = { titre = b.titre, photo = b.photo, cote = b.cote, articles = b.articles }
            local sBlob = util.Compress(util.TableToJSON(t))
            net.Start("SunsetJournal:Publier")
                net.WriteUInt(#sBlob, 16)
                net.WriteData(sBlob, #sBlob)
                net.WriteUInt(b.prix, 20)
            net.SendToServer()
        end)
end

net.Receive("SunsetJournal:Publier:Resultat", function()
    local bOk = net.ReadBool()
    local sText = net.ReadString()
    local id = net.ReadUInt(20)
    if bOk then
        SunsetJournal.Notifier("Édition publiée et mise en vente ! Pile de journaux en main, clic gauche sur un joueur pour la vendre.")
        surface.PlaySound("garrysmod/save_load1.wav")
    else
        SunsetJournal.Notifier(sText, true)
    end
end)

---------------------------------------------------------------------------
-- Fenetre de redaction
---------------------------------------------------------------------------
function SunsetJournal.OuvrirRedaction()
    if not SunsetJournal.IsJournalist(LocalPlayer()) then
        return SunsetJournal.Notifier("La rédaction est réservée aux journalistes.", true)
    end
    -- deja ouverte (R maintenu) : on ne la recree pas
    if IsValid(SunsetJournal.pRedaction) then return end
    SunsetJournal.DemanderPellicule(true)

    local b = SunsetJournal.Brouillon()
    local sw, sh = ScrW(), ScrH()
    local k = sh / 1080
    local iMarge = math.Round(18 * k)
    local iHaut = math.Round(64 * k)
    local iBarre = math.Round(380 * k)

    local f = vgui.Create("EditablePanel")
    SunsetJournal.pRedaction = f
    f:SetSize(sw, sh)
    f:MakePopup()       -- clavier compris : on ne marche pas pendant la redaction
    f.sChoix = nil      -- zone photo choisie
    f.tDeborde = {}

    function f:Think()
        local pFocus = vgui.GetKeyboardFocus()
        local bSaisie = IsValid(pFocus) and pFocus:GetClassName() == "TextEntry"
        if input.IsKeyDown(KEY_ESCAPE) and not IsValid(SunsetJournal.pLecteur) and not IsValid(pModale) and not bSaisie then
            gui.HideGameUI()
            self:Remove()
        end
    end

    f.Paint = function(self, w, h)
        surface.SetDrawColor(T.voile)
        surface.DrawRect(0, 0, w, h)
        draw.RoundedBox(0, 0, 0, w, iHaut, T.fond)
        draw.SimpleText("RÉDACTION", FontUI(26, true), iMarge, iHaut / 2, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetFont(FontUI(26, true))
        local tw = surface.GetTextSize("RÉDACTION")
        draw.SimpleText(SunsetJournal.NOM, FontUI(18), iMarge + tw + 14, iHaut / 2 + 2, T.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- etat : edition en vente / delai de publication / textes trop longs
        local pLocal = LocalPlayer()
        local tEtat = {}
        local iEd = pLocal:GetNW2Int("SJ_Edition", 0)
        if iEd > 0 then
            tEtat[#tEtat + 1] = ("En vente : n°%d à %s  ·  %d vendu(s)"):format(iEd, SunsetJournal.Prix(pLocal:GetNW2Int("SJ_Prix", 0)), pLocal:GetNW2Int("SJ_Ventes", 0))
        end
        local fReste = pLocal:GetNW2Float("SJ_ProchainePub", 0) - CurTime()
        tEtat[#tEtat + 1] = fReste > 1 and ("Prochaine édition dans " .. SunsetJournal.Duree(fReste)) or "Prêt à publier"
        if next(self.tDeborde) then tEtat[#tEtat + 1] = "Texte trop long dans un cadre (en rouge)" end
        draw.SimpleText(table.concat(tEtat, "      "), FontUI(16), w - iBarre - iMarge * 2, iHaut / 2, next(self.tDeborde) and T.rouge or T.pale, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local bFermer = Bouton(f, "×", T.ligne, function() f:Remove() end)
    bFermer:SetSize(iHaut - iMarge, iHaut - iMarge)
    bFermer:SetPos(sw - iHaut + iMarge / 2, iMarge / 2)

    -----------------------------------------------------------------------
    -- La une
    -----------------------------------------------------------------------
    local page = vgui.Create("DPanel", f)
    page:SetPos(iMarge, iHaut + iMarge)
    page:SetSize(sw - iBarre - iMarge * 3, sh - iHaut - iMarge * 2)
    page.sSurvol = nil

    function page:Geometrie()
        local w, h = self:GetSize()
        local fW = math.Round(math.min(w, (h - 30 * k) * 1.5))
        return math.Round((w - fW) / 2), 0, fW
    end

    function page:ZoneCurseur()
        local mx, my = self:CursorPos()
        local x, y, fW = self:Geometrie()
        return SunsetJournal.ZoneSous(mx, my, x, y, fW)
    end

    page.Paint = function(self, w, h)
        local x, y, fW = self:Geometrie()
        if self.sDrag and not dragndrop.IsDragging() then self.sDrag = nil end
        local z = (self:IsHovered() or self.sDrag) and self:ZoneCurseur()
        self.sSurvol = z and z.id or nil
        f.tDeborde = SunsetJournal.DessinerUne(b, x, y, fW, { redaction = true, survol = self.sSurvol, choix = f.sChoix,
            auteur = LocalPlayer():Nick(), auteurId = LocalPlayer():SteamID() })

        local sAide
        if f.sChoix then
            sAide = "Cliquez sur une photo de la pellicule pour la placer dans le cadre choisi."
        elseif z then
            sAide = z.type == "photo" and ("%s : cliquez puis choisissez une photo, ou glissez-en une ici. Clic droit : retirer."):format(z.libelle)
                or ("%s : cliquez pour écrire (%d caractères max)."):format(z.libelle, z.limite)
        else
            sAide = "Cliquez sur un texte pour l'écrire, glissez les photos de la pellicule dans les cadres. Le nom du journal est fixe."
        end
        draw.SimpleText(sAide, FontUI(16), w / 2, h - 4, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        self:SetCursor(z and "hand" or "arrow")
    end

    page.OnMousePressed = function(self, iCode)
        local z = self:ZoneCurseur()
        if not z then
            f.sChoix = nil
            return
        end
        if z.type == "texte" then
            if iCode == MOUSE_LEFT then
                f.sChoix = nil
                EditerTexte(z)
            elseif iCode == MOUSE_RIGHT and (SunsetJournal.GetChamp(b, z) or "") ~= "" then
                local m = DermaMenu()
                m:AddOption("Effacer ce texte", function() SunsetJournal.SetChamp(b, z, "") Sauver() end):SetIcon("icon16/cross.png")
                m:Open()
            end
            return
        end
        if iCode == MOUSE_RIGHT then
            if SunsetJournal.GetChamp(b, z) ~= "" then
                local m = DermaMenu()
                m:AddOption("Retirer la photo", function() SunsetJournal.SetChamp(b, z, "") Sauver() end):SetIcon("icon16/picture_delete.png")
                m:Open()
            end
            return
        end
        f.sChoix = (f.sChoix ~= z.id) and z.id or nil
        surface.PlaySound("ui/buttonclick.wav")
    end

    page:Receiver(DRAG, function(self, tPanels, bDepose)
        self.sDrag = not bDepose
        if not bDepose then return end
        local z = self:ZoneCurseur()
        local pThumb = tPanels and tPanels[1]
        if z and z.type == "photo" and IsValid(pThumb) and pThumb.sKey then
            SunsetJournal.SetChamp(b, z, pThumb.sKey)
            f.sChoix = nil
            Sauver()
            surface.PlaySound("physics/cardboard/cardboard_box_impact_soft2.wav")
        end
    end)

    -----------------------------------------------------------------------
    -- Barre de droite : pellicule, prix, publication
    -----------------------------------------------------------------------
    local barre = vgui.Create("DPanel", f)
    barre:SetPos(sw - iBarre - iMarge, iHaut + iMarge)
    barre:SetSize(iBarre, sh - iHaut - iMarge * 2)
    barre.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, T.fond)
        local tPell = SunsetJournal.MaPellicule
        draw.SimpleText("PELLICULE", FontUI(20, true), 16, 26 * k, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(("%d / %d"):format(tPell and #tPell or 0, C.PhotosMax), FontUI(17, true), w - 16, 26 * k, T.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local sAide = f.sChoix and "Choisissez la photo à placer" or "Glissez une photo sur un cadre"
        draw.SimpleText(sAide, FontUI(14), 16, 52 * k, f.sChoix and T.accent or T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if tPell and #tPell == 0 then
            draw.SimpleText("Aucune photo.", FontUI(16, true), w / 2, h * 0.3, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Appareil photo en main : clic gauche.", FontUI(14), w / 2, h * 0.3 + 24 * k, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local bas = vgui.Create("DPanel", barre)
    bas:Dock(BOTTOM)
    bas:SetTall(math.Round(196 * k))
    bas:DockMargin(14, 0, 14, 14)
    bas.Paint = function(self, w, h)
        draw.SimpleText("PRIX DE VENTE", FontUI(15, true), 0, 14 * k, T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(("%s - %s"):format(SunsetJournal.Prix(C.PrixMin), SunsetJournal.Prix(C.PrixMax)), FontUI(13), w, 14 * k, T.pale, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local prix = vgui.Create("DPanel", bas)
    prix:Dock(TOP)
    prix:DockMargin(0, math.Round(30 * k), 0, 0)
    prix:SetTall(math.Round(46 * k))
    prix.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, T.ligne)
        draw.SimpleText(SunsetJournal.Prix(b.prix), FontUI(22, true), w / 2, h / 2, T.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    prix.OnMouseWheeled = function(_, iDelta)
        b.prix = math.Clamp(b.prix + (iDelta > 0 and 50 or -50), C.PrixMin, C.PrixMax)
        Sauver()
    end
    local function Pas(iPas)
        return function()
            b.prix = math.Clamp(b.prix + iPas, C.PrixMin, C.PrixMax)
            Sauver()
        end
    end
    local bMoins = Bouton(prix, "-", T.panneau, Pas(-50))
    bMoins:Dock(LEFT)
    bMoins:SetWide(math.Round(46 * k))
    local bPlus = Bouton(prix, "+", T.panneau, Pas(50))
    bPlus:Dock(RIGHT)
    bPlus:SetWide(math.Round(46 * k))

    local bPublier = Bouton(bas, "PUBLIER L'ÉDITION", T.accent2, Publier)
    bPublier:Dock(BOTTOM)
    bPublier:SetTall(math.Round(50 * k))
    local ligne = vgui.Create("DPanel", bas)
    ligne:Dock(BOTTOM)
    ligne:DockMargin(0, 0, 0, math.Round(10 * k))
    ligne:SetTall(math.Round(40 * k))
    ligne.Paint = nil
    local bApercu = Bouton(ligne, "Aperçu", T.ligne, function()
        SunsetJournal.OuvrirLecteur(table.Merge(table.Copy(b), { auteur = LocalPlayer():Nick(), auteurId = LocalPlayer():SteamID() }))
    end)
    bApercu:Dock(LEFT)
    bApercu:SetWide(math.Round((iBarre - 28) / 2 - 5))
    local bVider = Bouton(ligne, "Nouvelle une", T.ligne, function()
        SunsetJournal.Confirmer("NOUVELLE UNE", "Effacer tous les textes et les photos de la une en cours ?", "Tout effacer", function()
            local iPrix = b.prix
            local tNeuf = SunsetJournal.Normaliser({})
            for k2 in pairs(b) do b[k2] = nil end
            table.Merge(b, tNeuf)
            b.prix = iPrix
            f.sChoix = nil
            Sauver()
        end, T.rouge)
    end)
    bVider:Dock(RIGHT)
    bVider:SetWide(math.Round((iBarre - 28) / 2 - 5))

    local scroll = vgui.Create("DScrollPanel", barre)
    scroll:Dock(FILL)
    scroll:DockMargin(12, math.Round(70 * k), 6, 12)
    local vbar = scroll:GetVBar()
    vbar:SetWide(6)
    vbar.Paint = nil
    vbar.btnUp.Paint, vbar.btnDown.Paint = nil, nil
    vbar.btnGrip.Paint = function(_, w, h) draw.RoundedBox(3, 0, 0, w, h, T.survol) end

    local grille = vgui.Create("DIconLayout", scroll)
    grille:Dock(FILL)
    grille:SetSpaceX(8)
    grille:SetSpaceY(8)

    local function Vignettes(tPell)
        grille:Clear()
        local iW = math.floor((iBarre - 12 - 6 - 6 - 8) / 2)
        local iH = math.floor(iW * C.PhotoHauteur / C.PhotoLargeur)
        for i = #tPell, 1, -1 do
            local sKey = tPell[i]
            local v = grille:Add("DButton")
            v:SetSize(iW, iH)
            v:SetText("")
            v.sKey = sKey
            v:Droppable(DRAG)
            v.Paint = function(self, w, h)
                local mat, sEtat = SunsetJournal.Photo(sKey)
                if mat then
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.SetMaterial(mat)
                    surface.DrawTexturedRect(0, 0, w, h)
                else
                    draw.RoundedBox(4, 0, 0, w, h, T.ligne)
                    draw.SimpleText(sEtat == "absent" and "Indisponible" or "Chargement…", FontUI(13), w / 2, h / 2, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                local bUtil = PhotoUtilisee(b, sKey)
                if bUtil then
                    draw.RoundedBox(4, 4, h - 22, 70, 18, T.accent2)
                    draw.SimpleText("À LA UNE", FontUI(12, true), 39, h - 13, T.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                if self:IsHovered() or f.sChoix then
                    surface.SetDrawColor(T.accent.r, T.accent.g, T.accent.b, self:IsHovered() and 255 or 120)
                    surface.DrawOutlinedRect(0, 0, w, h, 2)
                end
            end
            v.DoClick = function()
                if not f.sChoix then
                    return SunsetJournal.Notifier("Cliquez d'abord sur un cadre photo de la une (ou glissez la photo dessus).")
                end
                for _, z in ipairs(SunsetJournal.Zones()) do
                    if z.id == f.sChoix then SunsetJournal.SetChamp(b, z, sKey) end
                end
                f.sChoix = nil
                Sauver()
                surface.PlaySound("physics/cardboard/cardboard_box_impact_soft2.wav")
            end
            v.DoRightClick = function()
                local m = DermaMenu()
                m:AddOption("Agrandir", function() SunsetJournal.ApercuPhoto(sKey) end):SetIcon("icon16/zoom.png")
                m:AddOption("Supprimer de la pellicule", function()
                    SunsetJournal.Confirmer("SUPPRIMER LA PHOTO", "Supprimer définitivement cette photo de la pellicule ?" ..
                        (PhotoUtilisee(b, sKey) and "\nElle sera aussi retirée de la une en cours." or ""), "Supprimer", function()
                            RetirerDuBrouillon(sKey)
                            SunsetJournal.SupprimerPhoto(sKey)
                        end, T.rouge)
                end):SetIcon("icon16/delete.png")
                m:Open()
            end
        end
        grille:InvalidateLayout(true)
    end
    hook.Add("SunsetJournal:Pellicule", f, function(_, tPell) Vignettes(tPell) end)
    if SunsetJournal.MaPellicule then Vignettes(SunsetJournal.MaPellicule) end
end

-- Photo de la pellicule en grand
function SunsetJournal.ApercuPhoto(sKey)
    local p = vgui.Create("EditablePanel")
    p:SetSize(ScrW(), ScrH())
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.OnMousePressed = function(self) self:Remove() end
    p.Think = function(self)
        if input.IsKeyDown(KEY_ESCAPE) then gui.HideGameUI() self:Remove() end
    end
    p.Paint = function(self, w, h)
        surface.SetDrawColor(0, 0, 0, 235)
        surface.DrawRect(0, 0, w, h)
        local mat, _, fRatio = SunsetJournal.Photo(sKey)
        if not mat then return end
        local fW = math.min(w * 0.9, h * 0.85 * fRatio)
        local fH = fW / fRatio
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect((w - fW) / 2, (h - fH) / 2, fW, fH)
        draw.SimpleText("Cliquer pour fermer", FontUI(16), w / 2, h - 20, T.pale, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
end

-- !redaction / !journal dans le chat, ou la console : sunset_journal_redaction
concommand.Add("sunset_journal_redaction", function() SunsetJournal.OuvrirRedaction() end)
hook.Add("OnPlayerChat", "SunsetJournal:Commande", function(pPlayer, sText)
    if pPlayer ~= LocalPlayer() then return end
    local s = string.lower(string.Trim(sText))
    if s == "!redaction" or s == "/redaction" or s == "!rédaction" then
        SunsetJournal.OuvrirRedaction()
        return true
    end
    if s == "!journaux" or s == "/journaux" then
        SunsetJournal.OuvrirMesEditions()
        return true
    end
end)
]=])
A("addons/sunseteasy_journaliste/lua/","sunseteasy_journal/cl_rendu.lua",[=[
--[[
    SunsetEasyRP - Journaliste
    Client : dessin de la une (lecture et redaction)

    La page est mise en page sur 1536 x 1024 unites (SunsetJournal.Layout, calquee
    sur le modele) puis dessinee a l'echelle voulue. Les polices sont creees a la
    taille reelle en pixels (jamais de mise a l'echelle d'un texte deja rendu) et
    gardees en cache, comme le decoupage des textes en lignes.

    Le nom du journal est toujours l'image fixe materials/sunseteasy_journal/titre.png.
]]--

local C = SunsetJournal.Config
local L = SunsetJournal.Layout
local PW, PH = SunsetJournal.PAGE_W, SunsetJournal.PAGE_H

local INK = Color(22, 20, 18)
local INK_DOUX = Color(70, 66, 60)
local GRIS = Color(206, 204, 198)
local GRIS_LIGNE = Color(176, 174, 168)
local GRIS_TEXTE = Color(120, 118, 112)
local ORANGE = Color(255, 138, 40)
local ROUGE = Color(220, 40, 40)
local OMBRE = Color(0, 0, 0, 90)

local matPapier = Material("sunseteasy_journal/papier.jpg", "smooth")
local matTitre = Material("sunseteasy_journal/titre.png", "smooth mips")
local RATIO_TITRE = 1383 / 168      -- format reel de titre.png (la texture, elle, est agrandie en puissances de 2)

---------------------------------------------------------------------------
-- Polices (creees a la demande, par taille en pixels)
---------------------------------------------------------------------------
local tFamilles = {
    titre    = { font = "Times New Roman", weight = 900 },
    gras     = { font = "Times New Roman", weight = 700 },
    texte    = { font = "Georgia", weight = 400 },
    italique = { font = "Georgia", weight = 400, italic = true },
    ui       = { font = "Montserrat Medium", weight = 500 },
}
local tPolices = {}

function SunsetJournal.Police(sFamille, fTaille)
    local iTaille = math.Clamp(math.Round(fTaille), 6, 250)
    local sName = "SunsetJournal." .. sFamille .. "." .. iTaille
    if not tPolices[sName] then
        local f = tFamilles[sFamille]
        surface.CreateFont(sName, { font = f.font, size = iTaille, weight = f.weight, italic = f.italic, antialias = true, extended = true })
        tPolices[sName] = true
    end
    return sName
end
local Police = SunsetJournal.Police

---------------------------------------------------------------------------
-- Majuscules (accents compris)
---------------------------------------------------------------------------
local tMaj = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü",
    ["ç"] = "Ç", ["œ"] = "Œ", ["æ"] = "Æ", ["ÿ"] = "Ÿ",
}
local tMajCache = {}
function SunsetJournal.Majuscules(s)
    local r = tMajCache[s]
    if r then return r end
    r = string.upper(s)
    for k, v in pairs(tMaj) do r = string.gsub(r, k, v) end
    tMajCache[s] = r
    return r
end
local Maj = SunsetJournal.Majuscules

---------------------------------------------------------------------------
-- Decoupage en lignes (mots trop longs coupes), avec justification
---------------------------------------------------------------------------
local tLignesCache, iLignesCache = {}, 0

local function Couper(sWord, fLargeur)
    local tOut, sCur = {}, ""
    for _, iCode in utf8.codes(sWord) do
        local sChar = utf8.char(iCode)
        if sCur ~= "" and surface.GetTextSize(sCur .. sChar) > fLargeur then
            tOut[#tOut + 1] = sCur
            sCur = sChar
        else
            sCur = sCur .. sChar
        end
    end
    if sCur ~= "" then tOut[#tOut + 1] = sCur end
    return tOut
end

-- { { mots = { {s, w}, ... }, w = largeur, fin = derniere ligne du paragraphe } }
local function Lignes(sText, sFont, fLargeur)
    local sKey = sFont .. "\1" .. math.floor(fLargeur) .. "\1" .. sText
    local t = tLignesCache[sKey]
    if t then return t end

    surface.SetFont(sFont)
    local iEspace = surface.GetTextSize(" ")
    t = {}
    for sPara in string.gmatch(sText .. "\n", "(.-)\n") do
        local tLigne, fW = {}, 0
        local function Pousser(bFin)
            t[#t + 1] = { mots = tLigne, w = fW, fin = bFin }
            tLigne, fW = {}, 0
        end
        for sWord in string.gmatch(sPara, "%S+") do
            local tMorceaux = { sWord }
            if surface.GetTextSize(sWord) > fLargeur then tMorceaux = Couper(sWord, fLargeur) end
            for _, sMot in ipairs(tMorceaux) do
                local w = surface.GetTextSize(sMot)
                local fAvec = fW + (#tLigne > 0 and iEspace or 0) + w
                if #tLigne > 0 and fAvec > fLargeur then
                    Pousser(false)
                    fAvec = w
                end
                tLigne[#tLigne + 1] = { s = sMot, w = w }
                fW = fAvec
            end
        end
        Pousser(true)
    end

    iLignesCache = iLignesCache + 1
    if iLignesCache > 300 then tLignesCache, iLignesCache = {}, 0 end
    tLignesCache[sKey] = t
    return t
end

-- Texte dans un cadre ; renvoie true s'il deborde
local function Bloc(sText, sFont, x, y, w, h, col, fInterligne, bJustifie)
    local t = Lignes(sText, sFont, w)
    local iMax = math.max(math.floor(h / fInterligne), 1)
    surface.SetFont(sFont)
    surface.SetTextColor(col.r, col.g, col.b, col.a)
    local iEspace = surface.GetTextSize(" ")
    for i = 1, math.min(#t, iMax) do
        local tL = t[i]
        local fY = y + (i - 1) * fInterligne
        local n = #tL.mots
        local fGap = iEspace
        if bJustifie and not tL.fin and n > 1 and i < #t then
            local fMots = 0
            for _, m in ipairs(tL.mots) do fMots = fMots + m.w end
            fGap = (w - fMots) / (n - 1)
            if fGap > iEspace * 3 then fGap = iEspace end   -- ligne trop creuse : pas de justification
        end
        local fX = x
        for k, m in ipairs(tL.mots) do
            local s = m.s
            if i == iMax and #t > iMax and k == n then s = s .. "…" end
            surface.SetTextPos(math.Round(fX), math.Round(fY))
            surface.DrawText(s)
            fX = fX + m.w + fGap
        end
    end
    return #t > iMax
end
SunsetJournal.Bloc = Bloc

-- Plus grande taille (pas de 4) pour laquelle le texte tient sur une ligne
local tAjustCache, iAjustCache = {}, 0
local function Ajuster(sText, sFamille, fMax, fMin, fLargeur)
    local sKey = sFamille .. "\1" .. fMax .. "\1" .. fMin .. "\1" .. math.floor(fLargeur) .. "\1" .. sText
    local r = tAjustCache[sKey]
    if r then return r[1], r[2] end
    local sFont, fW
    for f = fMax, fMin, -4 do
        sFont = Police(sFamille, f)
        surface.SetFont(sFont)
        fW = surface.GetTextSize(sText)
        if fW <= fLargeur then break end
    end
    iAjustCache = iAjustCache + 1
    if iAjustCache > 200 then tAjustCache, iAjustCache = {}, 0 end
    tAjustCache[sKey] = { sFont, fW }
    return sFont, fW
end

-- Une ligne centree, a la plus grande taille qui tient dans la largeur
local function LigneCentree(sText, sFamille, fMax, fMin, x, y, w, h, col)
    local sFont, fW = Ajuster(sText, sFamille, fMax, fMin, w)
    surface.SetFont(sFont)
    local _, fH = surface.GetTextSize(sText)
    surface.SetTextColor(col.r, col.g, col.b, col.a)
    surface.SetTextPos(math.Round(x + (w - fW) / 2), math.Round(y + (h - fH) / 2))
    surface.DrawText(sText)
end

---------------------------------------------------------------------------
-- Elements
---------------------------------------------------------------------------
local function Rect(x, y, w, h, col)
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    surface.DrawRect(x, y, w, h)
end

local function Cadre(x, y, w, h, col, e)
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    for i = 0, (e or 1) - 1 do surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2) end
end

-- Barres grises "texte a venir" du modele
local function FausseLignes(x, y, w, h, fPas, fEp)
    local n = math.floor(h / fPas)
    for i = 0, n - 1 do
        local fW = (i % 5 == 4) and w * 0.62 or w
        Rect(x, y + i * fPas, fW, fEp, GRIS_LIGNE)
    end
end

local function Photo(sKey, x, y, w, h, s, sVide, bRedaction)
    if sKey == "" then
        if bRedaction then
            Rect(x, y, w, h, GRIS)
            Cadre(x, y, w, h, INK_DOUX)
            draw.SimpleText(sVide, Police("texte", 24 * s), x + w / 2, y + h / 2, INK_DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    local mat, sEtat, fImg = SunsetJournal.Photo(sKey)
    if mat then
        -- recadrage (jamais d'image ecrasee) d'apres le vrai format de la photo
        local fCadre = w / h
        local u0, v0, u1, v1 = 0, 0, 1, 1
        if fImg > fCadre then
            local k = fCadre / fImg
            u0, u1 = (1 - k) / 2, (1 + k) / 2
        else
            local k = fImg / fCadre
            v0, v1 = (1 - k) / 2, (1 + k) / 2
        end
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
    else
        Rect(x, y, w, h, GRIS)
        draw.SimpleText(sEtat == "absent" and "Photo indisponible" or "Chargement de la photo…", Police("italique", 18 * s),
            x + w / 2, y + h / 2, GRIS_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    Cadre(x, y, w, h, INK)
end

local function Publicite(iNum, x, y, w, h, s)
    local tPub = C.Publicites[(iNum - 1) % #C.Publicites + 1]
    if not tPub then return end
    local m = 10 * s
    Cadre(x + m, y + m, w - m * 2, h - m * 2, INK, math.max(math.Round(3 * s), 1))
    Cadre(x + m * 1.8, y + m * 1.8, w - m * 3.6, h - m * 3.6, INK, 1)
    LigneCentree(Maj(tPub.titre), "titre", 40 * s, 12 * s, x + m * 3, y + h * 0.22, w - m * 6, h * 0.22, INK)
    draw.SimpleText("— PUBLICITÉ —", Police("gras", 13 * s), x + w / 2, y + h * 0.16, INK_DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    Bloc(tPub.texte, Police("italique", 19 * s), x + m * 4, y + h * 0.5, w - m * 8, h * 0.4, INK, 24 * s, false)
end

---------------------------------------------------------------------------
-- La une
--   ed   : edition (titre, photo, cote, articles + id, date, auteur, prix si publiee)
--   x, y : coin haut gauche, w : largeur (hauteur = w / 1.5)
--   o    : { redaction = true (cadres vides visibles), survol = id de zone, choix = id de zone,
--            auteur / auteurId = signature si l'edition n'en a pas encore (brouillon) }
-- Renvoie la table des zones dont le texte deborde.
---------------------------------------------------------------------------
function SunsetJournal.DessinerUne(ed, x, y, w, o)
    o = o or {}
    local s = w / PW
    local h = PH * s
    local bRed = o.redaction == true
    local tDeborde = {}
    local function R(r) return x + r.x * s, y + r.y * s, r.w * s, r.h * s end
    local function Trait(x0, y0, x1, y1, e)
        local fE = math.max(math.Round(e * s), 1)
        if y0 == y1 then Rect(x + x0 * s, y + y0 * s, (x1 - x0) * s, fE, INK) else Rect(x + x0 * s, y + y0 * s, fE, (y1 - y0) * s, INK) end
    end

    -- papier + ombre
    Rect(x + 6 * s, y + 8 * s, w, h, OMBRE)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(matPapier)
    surface.DrawTexturedRect(x, y, w, h)

    -- nom du journal (fixe) et filets
    do
        local nx, ny, nw, nh = R(L.nom)
        local fRatio = RATIO_TITRE
        local fW = math.min(nw, nh * fRatio)
        local fH = fW / fRatio
        surface.SetDrawColor(INK.r, INK.g, INK.b, 255)
        surface.SetMaterial(matTitre)
        surface.DrawTexturedRect(nx + (nw - fW) / 2, ny + (nh - fH) / 2, fW, fH)
    end
    Trait(30, 94, 1506, 94, 2)
    Trait(30, 99, 1506, 99, 1)
    Trait(30, 122, 1506, 122, 1)

    local ix, iy, iw, ih = R(L.info)
    local sInfo = ed.id and ("N° %d  —  %s"):format(ed.numero or ed.id, Maj(SunsetJournal.Date(ed.date))) or "N° —  —  ÉDITION EN PRÉPARATION"
    local fInfo = Police("gras", 15 * s)
    draw.SimpleText(sInfo, fInfo, ix, iy + ih / 2, INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("PRIX : " .. SunsetJournal.Prix(ed.prix or C.PrixDefaut), fInfo, ix + iw, iy + ih / 2, INK, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText("L'INFORMATION DE TOUTE LA VILLE", fInfo, ix + iw / 2, iy + ih / 2, INK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- grand titre
    do
        local tx, ty, tw, th = R(L.titre)
        if ed.titre ~= "" then
            LigneCentree(Maj(ed.titre), "titre", 112 * s, 36 * s, tx, ty, tw, th, INK)
        elseif bRed then
            LigneCentree("VOTRE GRAND TITRE ICI", "titre", 112 * s, 36 * s, tx, ty, tw, th, GRIS_TEXTE)
        end
    end

    -- photo principale
    do
        local px, py, pw, ph = R(L.photo)
        Photo(ed.photo, px, py, pw, ph, s, "IMAGE PRINCIPALE", bRed)
    end
    Trait(1086, 250, 1086, 680, 1)

    -- colonne de droite
    do
        local tCote = ed.cote
        local cx, cy, cw, ch = R(L.cote_titre)
        local bx, by, bw, bh = R(L.cote_texte)
        if tCote.titre == "" and tCote.texte == "" and not bRed then
            Publicite(1, cx, cy, cw, bh + (by - cy), s)
        else
            if tCote.titre ~= "" then
                local sFont = Ajuster(Maj(tCote.titre), "titre", 44 * s, 16 * s, cw)
                draw.SimpleText(Maj(tCote.titre), sFont, cx, cy + ch / 2, INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            elseif bRed then
                draw.SimpleText("VOTRE TEXTE ICI", Ajuster("VOTRE TEXTE ICI", "titre", 44 * s, 26 * s, cw), cx, cy + ch / 2, GRIS_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if tCote.texte ~= "" then
                if Bloc(tCote.texte, Police("texte", 19 * s), bx, by, bw, bh, INK, 24 * s, true) then tDeborde.cote_texte = true end
            elseif bRed then
                FausseLignes(bx, by + 4 * s, bw, bh - 8 * s, 22 * s, 11 * s)
            end
        end
    end

    -- articles du bas
    Trait(30, 692, 1506, 692, 2)
    for i = 1, 3 do
        local A = L.articles[i]
        local a = ed.articles[i]
        if i > 1 then Trait(A.col.x - 4, 708, A.col.x - 4, 972, 1) end
        local bVide = a.titre == "" and a.sous == "" and a.texte == "" and a.photo == ""
        if bVide and not bRed then
            local px, py, pw, ph = R(A.col)
            Publicite(i + 1, px, py + 4 * s, pw, ph - 8 * s, s)
        else
            local tx, ty, tw, th = R(A.titre)
            if a.titre ~= "" then
                LigneCentree(Maj(a.titre), "titre", 34 * s, 14 * s, tx, ty, tw, th, INK)
            elseif bRed then
                LigneCentree("TITRE " .. i, "titre", 34 * s, 20 * s, tx, ty, tw, th, GRIS_TEXTE)
            end
            local px, py, pw, ph = R(A.photo)
            Photo(a.photo, px, py, pw, ph, s, "IMAGE " .. i, bRed)
            local sx, sy, sw, sh = R(A.sous)
            local bx, by, bw, bh = R(A.texte)
            if a.photo == "" and not bRed then
                -- pas de photo : le texte prend toute la colonne
                local fDecal = (A.sous.x - A.photo.x) * s
                sx, sw, bx, bw = sx - fDecal, sw + fDecal, bx - fDecal, bw + fDecal
            end
            if a.sous ~= "" then
                local sFont = Ajuster(Maj(a.sous), "gras", 22 * s, 10 * s, sw)
                draw.SimpleText(Maj(a.sous), sFont, sx, sy + sh / 2, INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            elseif bRed then
                draw.SimpleText("VOTRE TEXTE", Police("gras", 22 * s), sx, sy + sh / 2, GRIS_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if a.texte ~= "" then
                if Bloc(a.texte, Police("texte", 15 * s), bx, by, bw, bh, INK, 19 * s, true) then tDeborde["art" .. i .. "_texte"] = true end
            elseif bRed then
                FausseLignes(bx, by + 4 * s, bw, bh - 30 * s, 22 * s, 11 * s)
            end
        end
    end
    Trait(30, 984, 1506, 984, 2)

    -- pied de page
    local fx, fy, fw, fh = R(L.pied)
    local fPied = Police("italique", 14 * s)
    draw.SimpleText(SunsetJournal.NOM .. " — reproduction interdite", fPied, fx, fy + fh / 2, INK_DOUX, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    -- auteur toujours imprime, avec son SteamID : un journal troll se signale au staff
    local sAuteur = (ed.auteur and ed.auteur ~= "") and ed.auteur or o.auteur
    local sAuteurId = (ed.auteurId and ed.auteurId ~= "") and ed.auteurId or o.auteurId
    if sAuteur and sAuteur ~= "" then
        local sSigne = "Rédaction : " .. sAuteur .. ((sAuteurId and sAuteurId ~= "") and ("  ·  " .. sAuteurId) or "")
        draw.SimpleText(sSigne, fPied, fx + fw, fy + fh / 2, INK_DOUX, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- redaction : zone survolee / choisie
    if bRed then
        for _, z in ipairs(SunsetJournal.Zones()) do
            if z.id == o.survol or z.id == o.choix then
                local zx, zy, zw, zh = R(z.rect)
                local bChoix = z.id == o.choix
                surface.SetDrawColor(ORANGE.r, ORANGE.g, ORANGE.b, bChoix and 60 or 32)
                surface.DrawRect(zx, zy, zw, zh)
                Cadre(zx - 2, zy - 2, zw + 4, zh + 4, ORANGE, bChoix and 3 or 2)
            end
            if tDeborde[z.id] then
                local zx, zy, zw, zh = R(z.rect)
                Cadre(zx - 2, zy - 2, zw + 4, zh + 4, ROUGE, 2)
            end
        end
    end
    return tDeborde
end

-- Zone de redaction sous le curseur (coordonnees ecran)
function SunsetJournal.ZoneSous(mx, my, x, y, w)
    local s = w / PW
    local u, v = (mx - x) / s, (my - y) / s
    local tZones = SunsetJournal.Zones()
    for i = #tZones, 1, -1 do
        local z = tZones[i]
        local r = z.rect
        if u >= r.x and u <= r.x + r.w and v >= r.y and v <= r.y + r.h then return z end
    end
end

---------------------------------------------------------------------------
-- SWEPs : modele tenu dans la main droite (troisieme personne) et eclair du flash
---------------------------------------------------------------------------
-- Le modele du monde est un modele cote client place sur l'os de la main droite,
-- avec un decalage calcule sur l'animation du joueur (voir chaque SWEP).
function SunsetJournal.ModeleEnMain(wep, vPos, aAng, iPile)
    local pOwner = wep:GetOwner()
    local m
    if IsValid(pOwner) then
        local iBone = pOwner:LookupBone("ValveBiped.Bip01_R_Hand")
        m = iBone and pOwner:GetBoneMatrix(iBone)
    end
    if not m then
        if iPile and wep:GetBodygroup(1) ~= iPile then wep:SetBodygroup(1, iPile) end
        wep:DrawModel()
        return wep:GetPos(), wep:GetAngles()
    end
    local c = wep.cModeleMonde
    if not IsValid(c) then
        c = ClientsideModel(wep.WorldModel, RENDERGROUP_OPAQUE)
        if not IsValid(c) then return end
        c:SetNoDraw(true)
        wep.cModeleMonde = c
    end
    local vP, aA = LocalToWorld(vPos, aAng, m:GetTranslation(), m:GetAngles())
    c:SetPos(vP)
    c:SetAngles(aA)
    if iPile and c:GetBodygroup(1) ~= iPile then c:SetBodygroup(1, iPile) end
    c:SetupBones()
    c:DrawModel()
    return vP, aA
end

local matLueur = Material("sprites/light_glow02_add")
local colLueur = Color(255, 255, 255)

-- Lumiere et halo du flash pendant 0,15 s apres SetDernierFlash
function SunsetJournal.EclairFlash(wep, vPos)
    local fFlash = wep.GetDernierFlash and wep:GetDernierFlash() or 0
    local fAge = CurTime() - fFlash
    if fFlash <= 0 or fAge > 0.15 or fAge < 0 then return end
    if wep.fFlashVu ~= fFlash then
        wep.fFlashVu = fFlash
        local dl = DynamicLight(wep:EntIndex())
        if dl then
            dl.pos = vPos
            dl.r, dl.g, dl.b = 255, 250, 240
            dl.brightness = 4
            dl.Decay = 3000
            dl.Size = 520
            dl.DieTime = CurTime() + 0.2
        end
    end
    local a = 1 - fAge / 0.15
    colLueur.a = 255 * a
    render.SetMaterial(matLueur)
    render.DrawSprite(vPos, 10 + 46 * a, 10 + 46 * a, colLueur)
end
]=])
A("addons/sunseteasy_journaliste/lua/","sunseteasy_journal/cl_vente.lua",[=[
--[[
    SunsetEasyRP - Journaliste
    Client : offre d'achat recue d'un journaliste

    La fenetre prend la souris mais laisse le clavier au jeu : on peut continuer
    a marcher pendant qu'on decide.
]]--

local T = SunsetJournal.Theme
local FontUI = SunsetJournal.FontUI
local matIcone = Material("entities/sunseteasy_journal.png", "smooth mips")

local function Repondre(id, bAccepte)
    net.Start("SunsetJournal:Vente:Reponse")
        net.WriteUInt(id, 32)
        net.WriteBool(bAccepte)
    net.SendToServer()
end

net.Receive("SunsetJournal:Vente:Offre", function()
    local id = net.ReadUInt(32)
    local pVendeur = net.ReadEntity()
    net.ReadUInt(20)                        -- edition (interne)
    local iNumero = net.ReadUInt(16)
    local sTitre = net.ReadString()
    local iPrix = net.ReadUInt(20)
    local fDuree = net.ReadFloat()

    if IsValid(SunsetJournal.pOffre) then SunsetJournal.pOffre:Remove() end
    local k = ScrH() / 1080
    local fw, fh = math.Round(500 * k), math.Round(170 * k)

    local p = vgui.Create("EditablePanel")
    SunsetJournal.pOffre = p
    p:SetSize(fw, fh)
    p:SetPos((ScrW() - fw) / 2, ScrH() - fh - math.Round(150 * k))
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.fFin = CurTime() + fDuree
    p.fDebut = CurTime()
    surface.PlaySound("physics/cardboard/cardboard_box_impact_soft3.wav")

    local sVendeur = IsValid(pVendeur) and pVendeur:Nick() or "Un journaliste"
    p.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, T.fond)
        local iIco = math.Round(110 * k)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matIcone)
        surface.DrawTexturedRect(math.Round(12 * k), math.Round(8 * k), iIco, iIco)
        local x = math.Round(132 * k)
        draw.SimpleText(sVendeur .. " vous propose le journal", FontUI(16), x, 22 * k, T.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("« " .. sTitre .. " »", FontUI(20, true), x, 52 * k, T.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(("%s n°%d  ·  %s"):format(SunsetJournal.NOM, iNumero, SunsetJournal.Prix(iPrix)), FontUI(17, true), x, 82 * k, T.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local f = math.Clamp((self.fFin - CurTime()) / (self.fFin - self.fDebut), 0, 1)
        draw.RoundedBox(2, 0, h - 4, w * f, 4, T.accent)
    end
    p.Think = function(self)
        if CurTime() > self.fFin then self:Remove() end
    end

    local bas = vgui.Create("DPanel", p)
    bas:Dock(BOTTOM)
    bas:SetTall(math.Round(42 * k))
    bas:DockMargin(math.Round(132 * k), 0, math.Round(14 * k), math.Round(14 * k))
    bas.Paint = nil
    local bOui = SunsetJournal.Bouton(bas, "Acheter", Color(39, 174, 96), function()
        Repondre(id, true)
        p:Remove()
    end)
    bOui:Dock(LEFT)
    bOui:SetWide(math.Round(170 * k))
    local bNon = SunsetJournal.Bouton(bas, "Refuser", T.ligne, function()
        Repondre(id, false)
        p:Remove()
    end)
    bNon:Dock(RIGHT)
    bNon:SetWide(math.Round(160 * k))
end)
]=])
A("addons/sunseteasy_journaliste/lua/","sunseteasy_journal/sh_config.lua",[=[
--[[
    SunsetEasyRP - Journaliste
    Configuration (partagee serveur / client)
]]--

SunsetJournal.Config = SunsetJournal.Config or {}
local C = SunsetJournal.Config

-- Metiers journalistes : noms des globales DarkRP (resolues a la lecture)
C.JournalistTeams = { "TEAM_JOURNALISTE" }

-- Rangs qui peuvent lire toutes les editions et en retirer une (sunset_journal_retirer <n>)
C.StaffRanks = {
    superadmin = true, responsablestaff = true, adminsnr = true, admin = true, adminjnr = true,
    chefmodo = true, supermodo = true, modosnr = true, modo = true, modojnr = true, modostg = true,
}

---------------------------------------------------------------------------
-- Appareil photo
---------------------------------------------------------------------------
C.PhotoLargeur  = 1024      -- taille des photos (16:9). Plus grand = plus lourd a envoyer
C.PhotoHauteur  = 576
C.PhotoQualite  = 72        -- qualite JPEG (1-100)
C.PhotoTailleMax = 350 * 1024   -- octets, une photo plus lourde est refusee
C.PhotosMax     = 24        -- taille de la pellicule d'un journaliste
C.PhotoDelai    = 1.5       -- secondes entre deux photos
C.PhotoConservation = 7 * 24 * 3600   -- une photo jamais publiee est effacee apres 7 jours
C.Flash         = true      -- eclair du flash (lumiere + son) a chaque photo
C.ZoomMax       = 4         -- zoom maxi du viseur (x4)
C.ViewModelFOV  = 54

-- Filtres du viseur (R dans le viseur)
C.Filtres = {
    { nom = "Couleur" },
    { nom = "Noir & blanc", couleur = 0, contraste = 1.12, luminosite = -0.02 },
    { nom = "Sépia", couleur = 0, contraste = 1.05, luminosite = 0.0, teinte = Color(255, 226, 178) },
}

---------------------------------------------------------------------------
-- Redaction / editions
---------------------------------------------------------------------------
C.PublicationDelai  = 300   -- secondes entre deux editions d'un meme journaliste
C.EditionsConservees = 30   -- au-dela, les plus anciennes sont retirees (et leurs photos effacees)
C.AnnoncePublication = true -- message dans le chat du staff (StaffRanks) quand une edition sort

-- Longueur maxi de chaque texte (en caracteres)
C.Limites = {
    titre        = 40,      -- grand titre
    cote_titre   = 30,      -- titre de la colonne de droite
    cote_texte   = 600,     -- texte de la colonne de droite
    art_titre    = 22,      -- titre d'un article du bas
    art_sous     = 24,      -- sous-titre (accroche) d'un article du bas
    art_texte    = 220,     -- texte d'un article du bas
}

-- Une colonne laissee vide affiche une de ces publicites
C.Publicites = {
    { titre = "SUNSET MOTORS", texte = "Vos véhicules au meilleur prix !\nConcession du centre-ville" },
    { titre = "BANQUE DE SUNSET", texte = "Votre argent en sécurité.\nOuvert 24h/24" },
    { titre = "CHEZ SUNSET", texte = "Le restaurant de la ville.\nPlat du jour, desserts maison" },
    { titre = "RECRUTEMENT", texte = "La mairie recrute !\nPolice, pompiers, médecins" },
}

---------------------------------------------------------------------------
-- Vente
---------------------------------------------------------------------------
C.PrixMin      = 100
C.PrixMax      = 5000
C.PrixDefaut   = 500
C.PrimeVente   = 0          -- le journaliste touche 100% du prix ; prime de la ville en plus a chaque vente (0 = aucune)
C.VenteDistance = 140       -- distance maxi journaliste -> acheteur
C.VenteDelaiCible = 8       -- secondes avant de pouvoir relancer le meme joueur
C.OffreDuree   = 20         -- secondes pour accepter une offre

---------------------------------------------------------------------------
-- Contenu
---------------------------------------------------------------------------
C.SendResources = false     -- le contenu est dans le pack workshop "Sunset EasyRP - Content V2" (true = FastDL)
]=])
A("addons/sunseteasy_journaliste/lua/","sunseteasy_journal/sh_journal.lua",[=[
--[[
    SunsetEasyRP - Journaliste
    Partage : metier, nettoyage des textes, mise en page de la une, format d'une edition
]]--

local C = SunsetJournal.Config

SunsetJournal.NOM = "Sunset Easy RP"     -- nom du journal : fixe, dessine depuis materials/sunseteasy_journal/titre.png
SunsetJournal.CHUNK = 16000               -- octets par message reseau pour les photos
SunsetJournal.FENETRE = 2                 -- morceaux envoyes a un joueur sans accuse de reception

SunsetJournal.MODEL_APPAREIL_V = "models/sunseteasy_journal/c_appareil_photo.mdl"
SunsetJournal.MODEL_APPAREIL_W = "models/sunseteasy_journal/w_appareil_photo.mdl"
SunsetJournal.MODEL_JOURNAL_V  = "models/sunseteasy_journal/c_journal.mdl"
SunsetJournal.MODEL_JOURNAL_W  = "models/sunseteasy_journal/w_journal.mdl"

SunsetJournal.NET = {
    "SunsetJournal:Photo:Envoi", "SunsetJournal:Photo:Resultat",
    "SunsetJournal:Photo:Demande", "SunsetJournal:Photo:Morceau", "SunsetJournal:Photo:Supprimer",
    "SunsetJournal:Photo:Ack", "SunsetJournal:Photo:Suite",
    "SunsetJournal:Pellicule", "SunsetJournal:Pellicule:Demande",
    "SunsetJournal:Edition:Demande", "SunsetJournal:Edition",
    "SunsetJournal:Publier", "SunsetJournal:Publier:Resultat",
    "SunsetJournal:MesEditions:Demande", "SunsetJournal:MesEditions",
    "SunsetJournal:Vente:Offre", "SunsetJournal:Vente:Reponse",
    "SunsetJournal:Vendre", "SunsetJournal:Jeter", "SunsetJournal:Retirer",
}

---------------------------------------------------------------------------
-- Metier
---------------------------------------------------------------------------
function SunsetJournal.IsJournalist(pPlayer)
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return false end
    local iTeam = pPlayer:Team()
    for _, sGlobal in ipairs(C.JournalistTeams) do
        if _G[sGlobal] ~= nil and _G[sGlobal] == iTeam then return true end
    end
    return false
end

function SunsetJournal.IsStaff(pPlayer)
    return IsValid(pPlayer) and C.StaffRanks[pPlayer:GetUserGroup()] == true
end

function SunsetJournal.Prix(iMontant)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(iMontant) end
    return string.Comma(iMontant) .. "€"
end

-- "12_a3f9c2" : numero de la photo + jeton aleatoire (sert aussi de nom de fichier)
function SunsetJournal.IsPhotoKey(s)
    return isstring(s) and #s <= 24 and string.match(s, "^%d+_%x+$") ~= nil
end

---------------------------------------------------------------------------
-- Textes : caracteres de controle retires, UTF-8 valide, longueur bornee
---------------------------------------------------------------------------
function SunsetJournal.Nettoyer(s, iMax, bMultiligne)
    if not isstring(s) then return "" end
    s = string.gsub(s, "\r\n", "\n")
    s = string.gsub(s, "\r", "\n")
    if not bMultiligne then s = string.gsub(s, "\n", " ") end
    s = string.gsub(s, "[%z\1-\9\11-\31\127]", "")
    if not utf8.len(s) then s = string.gsub(s, "[\128-\255]", "") end
    s = string.gsub(s, "\n\n\n+", "\n\n")
    s = string.gsub(s, "  +", " ")
    s = string.Trim(s)
    local iLen = utf8.len(s) or #s
    if iLen > iMax then
        s = string.Trim(string.sub(s, 1, utf8.offset(s, iMax + 1) - 1))
    end
    return s
end

function SunsetJournal.Longueur(s)
    return utf8.len(s or "") or #(s or "")
end

---------------------------------------------------------------------------
-- Edition : { titre, photo, cote = { titre, texte }, articles = { { titre, sous, photo, texte } x3 } }
-- (le serveur ajoute id, numero, date, auteur (nom RP), auteurId (SteamID), auteurSteam (nom Steam), prix)
-- id : numero interne unique ; numero : numero affiche, propre a chaque journaliste (son n°1, n°2...)
---------------------------------------------------------------------------
function SunsetJournal.Normaliser(t)
    t = istable(t) and t or {}
    local L = C.Limites
    local function Photo(s) return SunsetJournal.IsPhotoKey(s) and s or "" end
    local tCote = istable(t.cote) and t.cote or {}
    local tOut = {
        titre = SunsetJournal.Nettoyer(t.titre, L.titre, false),
        photo = Photo(t.photo),
        cote = {
            titre = SunsetJournal.Nettoyer(tCote.titre, L.cote_titre, false),
            texte = SunsetJournal.Nettoyer(tCote.texte, L.cote_texte, true),
        },
        articles = {},
    }
    local tArt = istable(t.articles) and t.articles or {}
    for i = 1, 3 do
        local a = istable(tArt[i]) and tArt[i] or {}
        tOut.articles[i] = {
            titre = SunsetJournal.Nettoyer(a.titre, L.art_titre, false),
            sous = SunsetJournal.Nettoyer(a.sous, L.art_sous, false),
            photo = Photo(a.photo),
            texte = SunsetJournal.Nettoyer(a.texte, L.art_texte, true),
        }
    end
    return tOut
end

function SunsetJournal.PhotosDe(ed)
    local t = {}
    if ed.photo ~= "" then t[#t + 1] = ed.photo end
    for i = 1, 3 do
        local a = ed.articles and ed.articles[i]
        if a and a.photo ~= "" then t[#t + 1] = a.photo end
    end
    return t
end

---------------------------------------------------------------------------
-- Mise en page de la une (page virtuelle 1536 x 1024, comme le modele)
---------------------------------------------------------------------------
SunsetJournal.PAGE_W, SunsetJournal.PAGE_H = 1536, 1024

local tLayout = {
    nom      = { x = 430, y = 8, w = 676, h = 82 },        -- "Sunset Easy RP" (image fixe)
    info     = { x = 30, y = 102, w = 1476, h = 18 },
    titre    = { x = 30, y = 128, w = 1476, h = 112 },
    photo    = { x = 30, y = 250, w = 1040, h = 430 },
    cote_titre = { x = 1102, y = 258, w = 404, h = 56 },
    cote_texte = { x = 1102, y = 322, w = 404, h = 358 },
    articles = {},
    pied     = { x = 30, y = 990, w = 1476, h = 22 },
}
for i = 1, 3 do
    local x = 30 + (i - 1) * 492
    tLayout.articles[i] = {
        col   = { x = x, y = 700, w = 492, h = 278 },
        titre = { x = x + 14, y = 704, w = 464, h = 40 },
        photo = { x = x + 28, y = 752, w = 206, h = 204 },
        sous  = { x = x + 256, y = 760, w = 222, h = 30 },
        texte = { x = x + 256, y = 796, w = 222, h = 160 },
    }
end
SunsetJournal.Layout = tLayout

-- Zones cliquables de la redaction : { id, rect, type, champ, libelle, limite, multiligne }
-- SUNSET PERF 22/12/2026 : liste gardee (elle ne change jamais, les appelants ne font que la lire)
local tZones
function SunsetJournal.Zones()
    if tZones then return tZones end
    local L, Lim = tLayout, C.Limites
    local t = {
        { id = "titre", rect = L.titre, type = "texte", libelle = "Grand titre", limite = Lim.titre },
        { id = "photo", rect = L.photo, type = "photo", libelle = "Photo principale" },
        { id = "cote_titre", rect = L.cote_titre, type = "texte", libelle = "Titre de la colonne", limite = Lim.cote_titre },
        { id = "cote_texte", rect = L.cote_texte, type = "texte", libelle = "Texte de la colonne", limite = Lim.cote_texte, multiligne = true },
    }
    for i = 1, 3 do
        local A = L.articles[i]
        t[#t + 1] = { id = "art" .. i .. "_titre", art = i, champ = "titre", rect = A.titre, type = "texte", libelle = "Titre " .. i, limite = Lim.art_titre }
        t[#t + 1] = { id = "art" .. i .. "_photo", art = i, champ = "photo", rect = A.photo, type = "photo", libelle = "Photo " .. i }
        t[#t + 1] = { id = "art" .. i .. "_sous", art = i, champ = "sous", rect = A.sous, type = "texte", libelle = "Accroche " .. i, limite = Lim.art_sous }
        t[#t + 1] = { id = "art" .. i .. "_texte", art = i, champ = "texte", rect = A.texte, type = "texte", libelle = "Texte " .. i, limite = Lim.art_texte, multiligne = true }
    end
    tZones = t
    return t
end

-- Lecture / ecriture d'un champ d'edition par identifiant de zone
function SunsetJournal.GetChamp(ed, z)
    if z.art then return ed.articles[z.art][z.champ] end
    if z.id == "cote_titre" then return ed.cote.titre end
    if z.id == "cote_texte" then return ed.cote.texte end
    return ed[z.id]
end

function SunsetJournal.SetChamp(ed, z, v)
    if z.art then ed.articles[z.art][z.champ] = v
    elseif z.id == "cote_titre" then ed.cote.titre = v
    elseif z.id == "cote_texte" then ed.cote.texte = v
    else ed[z.id] = v end
end

---------------------------------------------------------------------------
-- Date en francais
---------------------------------------------------------------------------
local tJours = { "Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi" }
local tMois = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }

function SunsetJournal.Duree(fSecondes)
    local i = math.max(math.ceil(fSecondes), 0)
    if i < 60 then return i .. " s" end
    return ("%d min %02d s"):format(math.floor(i / 60), i % 60)
end

function SunsetJournal.Date(iTime)
    local d = os.date("*t", iTime or os.time())
    return ("%s %d %s %d"):format(tJours[d.wday], d.day, tMois[d.month], d.year)
end
]=])
A("addons/sunseteasy_kitreparation/lua/","sunseteasy_kitreparation/cl_menu.lua",[=[
--[[
    SunsetEasyRP - Kit de reparation
    Client : menu du PNJ en DHTML (theme Sunset F4, comme le PPA / le marketplace)

    Une fiche produit : vitrine ou tourne le VRAI modele de la caisse (DModelPanel
    pose par-dessus la page, a l'emplacement que le JS donne via gmod.Zone), points
    forts, prix et bouton d'achat. En pied de page : mecaniciens en service et
    delais de remorquage des vehicules en panne (config du concessionnaire).
    Les donnees sont injectees a l'ouverture (__DATA__), le JS rappelle Lua par
    gmod.Acheter / gmod.Close / gmod.Zone.
]]--

SunsetKitRepa = SunsetKitRepa or {}
local C = SunsetKitRepa.Config

local tSons = {
    click = "garrysmod/ui_click.wav",
    hover = "garrysmod/ui_hover.wav",
}

local sHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
  --txt:#eef0ff;--muted:#9aa0c3;--muted2:#6e7494;
  --stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);
  --card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);
  --acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
  --green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;display:flex;align-items:center;justify-content:center}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
#win{position:relative;z-index:1;width:60rem;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards;padding:1.6rem 1.8rem 1.4rem}
@keyframes popIn{0%{opacity:0;transform:scale(.94)}100%{opacity:1;transform:scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-16rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-18rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #win{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:scale(.95)}}

/* ---------- En-tete ---------- */
#head{position:relative;z-index:2;display:flex;align-items:center;gap:1.2rem;padding-bottom:1.2rem;border-bottom:1px solid var(--stroke)}
#logo{height:3.6rem;width:11rem;object-fit:cover;flex-shrink:0}
#logo.off{display:none}
#htxt b{display:block;font-size:1.45rem;font-weight:800;letter-spacing:.02em}
#htxt span{display:block;font-size:.78rem;color:var(--muted);font-weight:600;margin-top:.15rem}
#close{margin-left:auto;width:2.6rem;height:2.6rem;border-radius:.7rem;display:flex;align-items:center;justify-content:center;background:var(--card);border:1px solid var(--stroke);color:var(--muted);transition:all .15s ease}
#close:hover{background:rgba(255,93,108,.14);color:var(--red);border-color:rgba(255,93,108,.45)}
#close svg{width:1rem;height:1rem}

/* ---------- Fiche produit ---------- */
#prod{position:relative;z-index:2;display:grid;grid-template-columns:22rem 1fr;gap:1.6rem;margin-top:1.3rem}
#vitrine{position:relative;height:21rem;border-radius:1.1rem;border:1px solid var(--stroke);overflow:hidden;
  background:radial-gradient(circle at 50% 58%,rgba(255,122,72,.26),rgba(255,77,109,.08) 42%,transparent 70%),
    repeating-linear-gradient(115deg,rgba(255,177,85,.025) 0 .06rem,transparent .06rem .9rem),
    linear-gradient(155deg,rgba(255,255,255,.06),rgba(255,255,255,.015) 60%)}
#vitrine:after{content:'';position:absolute;left:18%;right:18%;bottom:2.4rem;height:1.6rem;border-radius:50%;background:radial-gradient(ellipse,rgba(0,0,0,.55),transparent 70%)}
.tag{position:absolute;left:1rem;top:1rem;z-index:2;padding:.35rem .7rem;border-radius:.5rem;background:rgba(13,16,36,.75);border:1px solid var(--stroke2);font-size:.62rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--acc1)}
#infos{display:flex;flex-direction:column}
.kick{font-size:.6rem;font-weight:800;letter-spacing:.22em;text-transform:uppercase;color:var(--muted2)}
.name{font-size:2.5rem;line-height:1.05;font-weight:800;text-transform:uppercase;letter-spacing:.02em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;margin-top:.35rem}
.desc{font-size:.84rem;color:var(--muted);font-weight:600;margin-top:.45rem;line-height:1.45}
.pts{list-style:none;display:grid;gap:.55rem;margin-top:1.1rem}
.pts li{display:flex;align-items:center;gap:.75rem;padding:.6rem .8rem;border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);font-size:.8rem;font-weight:600;color:#cfd3ef}
.pts li b{color:#fff;font-weight:800}
.pts i{width:1.9rem;height:1.9rem;border-radius:.55rem;flex-shrink:0;display:flex;align-items:center;justify-content:center;background:rgba(255,122,72,.13);color:var(--acc1)}
.pts svg{width:1rem;height:1rem}
.act{display:flex;align-items:center;gap:1rem;margin-top:auto;padding-top:1.1rem}
.price{font-size:1.9rem;font-weight:800;color:var(--gold);white-space:nowrap}
#btn{margin-left:auto}
.go{display:flex;align-items:center;gap:.55rem;padding:.85rem 1.45rem;border-radius:.7rem;font-weight:800;font-size:.82rem;letter-spacing:.07em;text-transform:uppercase;background:var(--grad);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.32);transition:all .15s ease}
.go:hover{filter:brightness(1.08);transform:translateY(-.1rem)}
.go svg{width:1.05rem;height:1.05rem}
.go.off{background:var(--card2);color:var(--muted2);box-shadow:none;cursor:default;border:1px solid var(--stroke)}
.go.off:hover{filter:none;transform:none}

#foot{position:relative;z-index:2;display:flex;align-items:center;gap:1.4rem;margin-top:1.3rem;padding-top:1rem;border-top:1px solid var(--stroke);font-size:.74rem;color:var(--muted2);font-weight:700}
#foot>span{display:flex;align-items:center;gap:.45rem}
#foot svg{width:.95rem;height:.95rem;color:var(--acc2)}
#foot b{color:#cfd3ef}
#meca i{width:.55rem;height:.55rem;border-radius:50%;background:var(--muted2)}
#meca.on i{background:var(--green);box-shadow:0 0 0 0 rgba(46,230,168,.6);animation:ping 1.6s infinite}
@keyframes ping{70%{box-shadow:0 0 0 .55rem rgba(46,230,168,0)}100%{box-shadow:0 0 0 0 rgba(46,230,168,0)}}
</style>
</head>
<body>
<div id="dim" onclick="closeMenu()"></div>
<div id="win">
  <div id="head">
    <img id="logo" src="__LOGO__" onerror="this.className='off'">
    <div id="htxt"><b>Kit de réparation</b><span>Ta voiture est en panne loin du garage ? Répare-la toi-même, sans attendre de mécanicien</span></div>
    <button id="close" onclick="closeMenu()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></button>
  </div>
  <div id="prod">
    <div id="vitrine"><span class="tag" id="tag"></span></div>
    <div id="infos">
      <div class="kick">Garage Sunset &middot; Réf. KR-50</div>
      <div class="name">Caisse à outils</div>
      <div class="desc">Clé, tournevis, marteau et pince : tout ce qu'il faut pour remettre ton véhicule en état, où qu'il soit.</div>
      <ul class="pts" id="pts"></ul>
      <div class="act"><div class="price" id="price"></div><span id="btn"></span></div>
    </div>
  </div>
  <div id="foot">
    <span id="meca"><i></i><b id="mecaTxt"></b></span>
    <span id="remorque"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg><span id="remTxt"></span></span>
  </div>
</div>
<script>
var DATA=__DATA__;
function snd(k){try{gmod.PlaySound(k||'click');}catch(e){}}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
var IC={
  cle:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14.7 6.3a4 4 0 0 0-5.4 5.2L3 17.8V21h3.2l6.3-6.3a4 4 0 0 0 5.2-5.4l-2.6 2.6-2.4-.6-.6-2.4z"/></svg>',
  horloge:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>',
  boite:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M3 9h18v11H3z"/><path d="M8 9V6h8v3M3 13h18"/></svg>',
  voiture:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 16V11l2-5h10l2 5v5"/><path d="M3 16h18v3H3z"/><circle cx="7.5" cy="13" r=".6"/><circle cx="16.5" cy="13" r=".6"/></svg>',
  panier:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 4h2l2.4 11h10.2L20 8H6.2"/><circle cx="9" cy="19.5" r="1.3"/><circle cx="17" cy="19.5" r="1.3"/></svg>'
};
function render(){
  var u=DATA.util, s=u>1?'s':'';
  document.getElementById('tag').textContent=u+' utilisation'+s;
  var pts=[
    [IC.cle,'<b>Réparation complète</b> de ton véhicule, même en flammes'],
    [IC.horloge,'Vise-le et maintiens <b>clic gauche '+esc(DATA.duree)+' s</b>'],
    [IC.boite,'<b>'+u+' utilisation'+s+'</b> : la caisse disparaît une fois vide'],
    [IC.voiture,'Uniquement <b>tes véhicules</b>, vides, à portée de main']
  ];
  var h='';
  for(var i=0;i<pts.length;i++)h+='<li onmouseenter="snd(\'hover\')"><i>'+pts[i][0]+'</i><span>'+pts[i][1]+'</span></li>';
  document.getElementById('pts').innerHTML=h;
  document.getElementById('price').textContent=DATA.prix;
  var b;
  if(DATA.possede){b='<button class="go off">Déjà sur toi</button>';}
  else if(!DATA.assez){b='<button class="go off">Fonds insuffisants</button>';}
  else{b='<button class="go" onclick="acheter()">Acheter'+IC.panier+'</button>';}
  document.getElementById('btn').innerHTML=b;
  var m=DATA.mecanos;
  document.getElementById('mecaTxt').textContent=m>0?(m+' mécanicien'+(m>1?'s':'')+' en service'):'Aucun mécanicien en service';
  if(m>0)document.getElementById('meca').className='on';
  if(DATA.sans>0){document.getElementById('remTxt').innerHTML='Véhicule en panne non réparé : remorqué après <b>'+esc(DATA.sans)+' min</b>, <b>'+esc(DATA.avec)+' min</b> si un mécanicien est en service';}
  else{document.getElementById('remorque').style.display='none';}
}
function zone(){
  var r=document.getElementById('vitrine').getBoundingClientRect();
  try{gmod.Zone(Math.round(r.left),Math.round(r.top),Math.round(r.width),Math.round(r.height));}catch(e){}
}
function acheter(){snd();try{gmod.Acheter();}catch(e){}closeMenu(true);}
function closeMenu(silent){
  if(document.body.classList.contains('closing'))return;
  if(!silent)snd();
  document.body.classList.add('closing');
  try{gmod.Cacher();}catch(e){}
  setTimeout(function(){try{gmod.Close();}catch(e){}},180);
}
document.addEventListener('keydown',function(e){if(e.keyCode===27)closeMenu();});
window.addEventListener('resize',zone);
window.KitClose=function(){document.body.classList.add('closing');};
render();
setTimeout(zone,380);
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- Donnees du menu (injectees dans la page a l'ouverture)
local function DonneesTable()
    local ply = LocalPlayer()
    local G = RCD and RCD.SunsetGarage
    return {
        prix = SunsetKitRepa:Argent(C.Prix),
        assez = not (IsValid(ply) and ply.canAfford) or ply:canAfford(C.Prix),
        possede = (C.UnSeulKit and IsValid(ply) and ply:HasWeapon(C.Arme)) and true or false,
        util = C.Utilisations,
        duree = C.DureeReparation,
        mecanos = SunsetKitRepa:NombreMecanos(),
        avec = G and math.Round((G.DelaiAvecMecano or 0) / 60) or 0,
        sans = G and math.Round((G.DelaiSansMecano or 0) / 60) or 0,
    }
end

local function Donnees()
    return (string.gsub(util.TableToJSON(DonneesTable()), "<", "\\u003c"))
end

function SunsetKitRepa:FermerMenu()
    if IsValid(self.vMenuLua) then self.vMenuLua:Close() end
    if IsValid(self.vModele) then self.vModele:SetVisible(false) end
    if IsValid(self.vHTML) then self.vHTML:QueueJavascript("window.KitClose && KitClose();") end
    local vCadre = self.vCadre
    self.vCadre, self.vHTML, self.vModele = nil, nil, nil
    timer.Simple(0.22, function() if IsValid(vCadre) then vCadre:Remove() end end)
end

-- Caisse qui tourne dans la vitrine (invisible tant que la page n'a pas donne sa place)
local function Vitrine(vParent)
    local v = vgui.Create("DModelPanel", vParent)
    v:SetZPos(10)
    v:SetVisible(false)
    v:SetMouseInputEnabled(false)
    v:SetModel(C.Modele)
    v:SetFOV(30)
    v:SetAmbientLight(Color(70, 72, 95))
    v:SetDirectionalLight(BOX_TOP, Color(255, 244, 230))
    v:SetDirectionalLight(BOX_FRONT, Color(255, 190, 140))
    v:SetDirectionalLight(BOX_RIGHT, Color(120, 130, 255))
    local e = v:GetEntity()
    if IsValid(e) then
        local vMin, vMax = e:GetRenderBounds()
        local vCentre = (vMin + vMax) * 0.5
        v:SetLookAt(vCentre)
        v:SetCamPos(vCentre + Vector(40, -30, 22))
    end
    function v:LayoutEntity(ent)
        ent:SetAngles(Angle(0, (RealTime() * 28) % 360, 0))
    end
    function v:Think()
        if self.fApparition then
            self:SetAlpha(math.Clamp((RealTime() - self.fApparition) / 0.25, 0, 1) * 255)
        end
    end
    return v
end

-- ---------------------------------------------------------------------------
-- SUNSET 22/12/2026 : meme fiche en Lua (kit SunsetUI) pour les clients 32 bits :
-- le DHTML plein ecran y epuise la memoire et fait planter le jeu
-- ---------------------------------------------------------------------------
function SunsetKitRepa:OuvrirMenuLua(eNpc)
    local SUI = SunsetUI
    local K = SUI.Col
    if IsValid(self.vMenuLua) then self.vMenuLua:Remove() end

    local tD = DonneesTable()
    local sTitre, sTexte = SUI.Font("Bold", 1.45), SUI.Font("SemiBold", 0.8)
    local sMini, sNom, sPrix = SUI.Font("Bold", 0.6), SUI.Font("Bold", 2.4), SUI.Font("Bold", 1.9)
    local sGras, sPied = SUI.Font("Bold", 0.8), SUI.Font("Bold", 0.72)
    local function H(sPolice) return draw.GetFontHeight(sPolice) end

    local vMenu, vWin = SUI.CreateMenu({ w = 60, h = 40 })
    self.vMenuLua = vMenu
    function vMenu:OnMousePressed(iCode)
        if iCode ~= MOUSE_LEFT then return end
        SUI.Sound("click")
        self:Close()
    end

    local iPadT, iPadX, iPadB = SUI.R(1.6), SUI.R(1.8), SUI.R(1.4)
    vWin:DockPadding(iPadX, iPadT, iPadX, iPadB)

    -- ----- En-tete : logo, titre, croix -----
    local iLogoH = SUI.R(3.6)
    local vTete = vWin:Add("DPanel")
    vTete:Dock(TOP)
    vTete:SetTall(iLogoH + SUI.R(1.2))
    local vLogo = vTete:Add("SUI.Image")
    vLogo:SetURL(tostring(C.LogoURL or ""), "cover")
    vLogo:SetPos(0, 0)
    vLogo:SetSize(SUI.R(11), iLogoH)
    local vFermer = vTete:Add("SUI.Button")
    vFermer:SetStyle("close")
    vFermer:SetIcon("x")
    vFermer:SetSize(SUI.R(2.6), SUI.R(2.6))
    function vFermer:DoClick() SunsetKitRepa:FermerMenu() end
    function vTete:PerformLayout(w, h)
        vFermer:SetPos(w - vFermer:GetWide(), math.floor((iLogoH - vFermer:GetTall()) / 2))
    end
    function vTete:Paint(w, h)
        local x = vLogo:HasImage() and (SUI.R(11) + SUI.R(1.2)) or 0
        local iMax = math.max(0, vFermer:GetX() - SUI.R(1.2) - x)
        draw.SimpleText("Kit de réparation", sTitre, x, iLogoH / 2 + SUI.R(0.1), K.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis("Ta voiture est en panne loin du garage ? Répare-la toi-même, sans attendre de mécanicien", sTexte, iMax),
            sTexte, x, iLogoH / 2 + SUI.R(0.25), K.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(K.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- ----- Fiche : vitrine a gauche, infos a droite -----
    local iVitrineW, iVitrineH, iEcart = SUI.R(22), SUI.R(21), SUI.R(1.6)
    local iInfosW = vWin:GetWide() - iPadX * 2 - iVitrineW - iEcart
    local sUtil = tD.util .. " utilisation" .. (tD.util > 1 and "s" or "")
    local tDesc = SUI.Wrap("Clé, tournevis, marteau et pince : tout ce qu'il faut pour remettre ton véhicule en état, où qu'il soit.", sTexte, iInfosW, 3)

    local vFiche = SUI.Container(vWin)
    vFiche:Dock(TOP)
    vFiche:DockMargin(0, SUI.R(1.3), 0, 0)

    local vVitrine = vFiche:Add("DPanel")
    vVitrine:SetPos(0, 0)
    vVitrine:SetSize(iVitrineW, iVitrineH)
    local sTag = SUI.Upper(sUtil)
    function vVitrine:Paint(w, h)
        SUI.BoxStroke(SUI.R(1.1), 0, 0, w, h, K.CardO, K.StrokeO)
        local tw = SUI.TextSize(sTag, sMini)
        local iTagH = H(sMini) + SUI.R(0.7)
        SUI.BoxStroke(SUI.R(0.5), SUI.R(1), SUI.R(1), tw + SUI.R(1.4), iTagH, K.Bg1, K.Stroke2O)
        draw.SimpleText(sTag, sMini, SUI.R(1.7), SUI.R(1) + iTagH / 2, K.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local vModele = Vitrine(vVitrine)
    vModele:SetPos(0, 0)
    vModele:SetSize(iVitrineW, iVitrineH)
    vModele:SetAlpha(0)
    vModele.fApparition = RealTime()
    vModele:SetVisible(true)
    function vMenu:OnClose()
        if IsValid(vModele) then vModele:SetVisible(false) end
    end

    local vInfos = SUI.Container(vFiche)
    vInfos:SetPos(iVitrineW + iEcart, 0)
    local iLigne = H(sTexte)
    local yNom = H(sMini) + SUI.R(0.35)
    local yDesc = yNom + H(sNom) + SUI.R(0.45)
    function vInfos:Paint(w, h)
        draw.SimpleText(SUI.Upper("Garage Sunset · Réf. KR-50"), sMini, 0, 0, K.Muted2)
        draw.SimpleText(SUI.Upper("Caisse à outils"), sNom, 0, yNom, K.Acc2)
        for i, s in ipairs(tDesc) do draw.SimpleText(s, sTexte, 0, yDesc + (i - 1) * iLigne, K.Muted) end
    end

    -- { icone, morceaux du texte (gras une fois sur deux, en commencant par le 1er) }
    local tPoints = {
        { "tool", "Réparation complète", " de ton véhicule, même en flammes" },
        { "clock", "", "Vise-le et maintiens ", "clic gauche " .. tostring(tD.duree) .. " s" },
        { "box", sUtil, " : la caisse disparaît une fois vide" },
        { "car", "", "Uniquement ", "tes véhicules", ", vides, à portée de main" },
    }
    local y, iPointH = yDesc + #tDesc * iLigne + SUI.R(1.1), SUI.R(3.1)
    for _, t in ipairs(tPoints) do
        local v = vInfos:Add("DPanel")
        v:SetPos(0, y)
        v:SetSize(iInfosW, iPointH)
        function v:OnCursorEntered() SUI.Sound("hover") end
        function v:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, K.CardO, K.StrokeO)
            local iB, iI = SUI.R(1.9), SUI.R(1)
            local x = SUI.R(0.8)
            draw.RoundedBox(SUI.R(0.55), x, (h - iB) / 2, iB, iB, K.Card2O)
            SUI.DrawIcon(t[1], x + (iB - iI) / 2, (h - iI) / 2, iI, K.Acc1)
            x = x + iB + SUI.R(0.75)
            for i = 2, #t do
                local bGras = i % 2 == 0
                if t[i] ~= "" then
                    x = x + draw.SimpleText(t[i], bGras and sGras or sTexte, x, h / 2, bGras and K.White or K.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
        end
        y = y + iPointH + SUI.R(0.55)
    end
    y = y - SUI.R(0.55) + SUI.R(1.1)

    local iBtnH = SUI.R(2.7)
    y = math.max(y, iVitrineH - iBtnH)
    local vPrix = vInfos:Add("DPanel")
    vPrix:SetPos(0, y)
    vPrix:SetSize(math.floor(iInfosW / 2), iBtnH)
    function vPrix:Paint(w, h)
        draw.SimpleText(tD.prix, sPrix, 0, h / 2, K.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local vBtn = vInfos:Add("SUI.Button")
    local bAchat = not tD.possede and tD.assez
    vBtn:SetFontSize(0.8)
    vBtn:SetLabel(SUI.Upper(tD.possede and "Déjà sur toi" or (tD.assez and "Acheter" or "Fonds insuffisants")))
    vBtn:SetStyle(bAchat and "accent" or "ghost")
    if bAchat then vBtn:SetIcon("cart") end
    vBtn:SetEnabled(bAchat and true or false)
    vBtn:SizeToLabel()
    vBtn:SetTall(iBtnH)
    vBtn:SetPos(iInfosW - vBtn:GetWide(), y)
    function vBtn:DoClick()
        if not bAchat then return end
        if IsValid(eNpc) then
            net.Start("SunsetKitRepa:Acheter")
                net.WriteEntity(eNpc)
            net.SendToServer()
        end
        SunsetKitRepa:FermerMenu()
    end
    vInfos:SetSize(iInfosW, y + iBtnH)
    vFiche:SetTall(math.max(iVitrineH, y + iBtnH))

    -- ----- Pied : mecaniciens en service, remorquage -----
    local vPied = vWin:Add("DPanel")
    vPied:Dock(TOP)
    vPied:DockMargin(0, SUI.R(1.3), 0, 0)
    vPied:SetTall(SUI.R(1) + math.max(H(sPied), SUI.R(0.95)))
    vPied:SetMouseInputEnabled(false)
    local m = tD.mecanos
    local sMeca = m > 0 and (m .. " mécanicien" .. (m > 1 and "s" or "") .. " en service") or "Aucun mécanicien en service"
    local sRemorque = tD.sans > 0 and ("Véhicule en panne non réparé : remorqué après %s min, %s min si un mécanicien est en service"):format(tD.sans, tD.avec)
    function vPied:Paint(w, h)
        surface.SetDrawColor(K.StrokeO)
        surface.DrawRect(0, 0, w, 1)
        local cy, iD, iI = SUI.R(1) + (h - SUI.R(1)) / 2, SUI.R(0.55), SUI.R(0.95)
        draw.RoundedBox(math.floor(iD / 2), 0, cy - iD / 2, iD, iD, m > 0 and K.Green or K.Muted2)
        local x = iD + SUI.R(0.45)
        x = x + draw.SimpleText(sMeca, sPied, x, cy, K.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + SUI.R(1.4)
        if not sRemorque then return end
        SUI.DrawIcon("clock", x, cy - iI / 2, iI, K.Acc2)
        x = x + iI + SUI.R(0.45)
        draw.SimpleText(SUI.Ellipsis(sRemorque, sPied, w - x), sPied, x, cy, K.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local iH = iPadT + vTete:GetTall() + SUI.R(1.3) + vFiche:GetTall() + SUI.R(1.3) + vPied:GetTall() + iPadB
    vWin:SetTall(math.min(iH, ScrH() - SUI.R(1)))
    vWin:Center()
end

function SunsetKitRepa:OuvrirMenu(eNpc)
    if IsValid(self.vCadre) then self.vCadre:Remove() end

    if SunsetUI and SunsetUI.UseLua and SunsetUI.UseLua() then
        return self:OuvrirMenuLua(eNpc)
    end

    local vCadre = vgui.Create("DPanel")
    vCadre:SetSize(ScrW(), ScrH())
    vCadre:SetPos(0, 0)
    vCadre:MakePopup()
    vCadre.Paint = function() end
    vCadre.OnKeyCodePressed = function(_, iKey)
        if iKey == KEY_ESCAPE then SunsetKitRepa:FermerMenu() end
    end
    self.vCadre = vCadre

    local vHTML = vgui.Create("DHTML", vCadre)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    self.vHTML = vHTML

    local vModele = Vitrine(vCadre)
    self.vModele = vModele

    vHTML:AddFunction("gmod", "Close", function() SunsetKitRepa:FermerMenu() end)
    vHTML:AddFunction("gmod", "Cacher", function() if IsValid(vModele) then vModele:SetVisible(false) end end)
    vHTML:AddFunction("gmod", "Ready", function() if IsValid(vHTML) then vHTML:RequestFocus() end end)
    vHTML:AddFunction("gmod", "PlaySound", function(sCle)
        if tSons[sCle] then surface.PlaySound(tSons[sCle]) end
    end)
    vHTML:AddFunction("gmod", "Zone", function(x, y, w, h)
        if not IsValid(vModele) or not isnumber(x) or not isnumber(w) or w <= 0 then return end
        vModele:SetPos(x, y)
        vModele:SetSize(w, h)
        if not vModele:IsVisible() then
            vModele:SetAlpha(0)
            vModele.fApparition = RealTime()
            vModele:SetVisible(true)
        end
    end)
    vHTML:AddFunction("gmod", "Acheter", function()
        if not IsValid(eNpc) then return end
        net.Start("SunsetKitRepa:Acheter")
            net.WriteEntity(eNpc)
        net.SendToServer()
    end)

    local sLogo = string.gsub(tostring(C.LogoURL or ""), "[\"<>]", "")
    local sPage = sHTML
    sPage = string.gsub(sPage, "__LOGO__", function() return sLogo end, 1)
    sPage = string.gsub(sPage, "__DATA__", function() return Donnees() end, 1)
    vHTML:SetHTML(sPage)
    -- pas de MakePopup sur la page : elle passerait au-dessus de la vitrine 3D
    -- (le cadre est deja un popup, la page prend le focus dans gmod.Ready)
    vHTML:RequestFocus()
end

net.Receive("SunsetKitRepa:Menu", function()
    SunsetKitRepa:OuvrirMenu(net.ReadEntity())
end)
]=])
A("addons/sunseteasy_kitreparation/lua/","sunseteasy_kitreparation/sh_config.lua",[=[
--[[
    SunsetEasyRP - Kit de reparation
    Configuration partagee (serveur + client)
]]--

SunsetKitRepa = SunsetKitRepa or {}
SunsetKitRepa.Config = SunsetKitRepa.Config or {}
local C = SunsetKitRepa.Config

-- Prix d'un kit au PNJ ($)
C.Prix = 50000

-- Reparations possibles avec un kit : il disparait des qu'il est vide
C.Utilisations = 1

-- Temps a maintenir clic gauche pour reparer (secondes)
C.DureeReparation = 12

-- Portee : distance max entre les yeux du joueur et le point vise du vehicule
C.Portee = 110

-- true = uniquement ses propres vehicules (proprietaire, ou cles DarkRP donnees)
C.SeulementSesVehicules = true

-- true = impossible d'acheter un kit si on en a deja un sur soi
C.UnSeulKit = true

-- PNJ vendeur (entite sunseteasy_kitreparation_npc)
C.ModelePNJ = "models/Humans/Group02/male_02.mdl"
C.DistancePNJ = 150

-- Logo du serveur en haut du menu (meme image que le F4 / la Zone GF / le PPA)
C.LogoURL = "https://i.imgur.com/o0W9WLl.png"

-- Ne pas toucher
C.Arme = "weapon_sunseteasy_kitreparation"
C.Modele = "models/sunseteasy_kitreparation/caisse_outils.mdl"
]=])
A("addons/sunseteasy_kitreparation/lua/","sunseteasy_kitreparation/sh_kitreparation.lua",[=[
--[[
    SunsetEasyRP - Kit de reparation
    Fonctions partagees : vehicule vise, etat, proprietaire, conditions de reparation
]]--

SunsetKitRepa = SunsetKitRepa or {}
local C = SunsetKitRepa.Config

function SunsetKitRepa:Argent(n)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    return string.Comma(n) .. " $"
end

-- Vehicule SVMod (siege conducteur) correspondant a une entite : un siege
-- passager renvoie sa voiture.
function SunsetKitRepa:Vehicule(ent)
    if not IsValid(ent) or not SVMOD or not SVMOD.IsVehicle or not SVMOD:IsVehicle(ent) then return end
    if ent.SV_IsPassengerSeat and ent:SV_IsPassengerSeat() then
        local eConducteur = ent:SV_GetDriverSeat()
        if IsValid(eConducteur) then return eConducteur end
    end
    return ent
end

-- Etat du vehicule en % (0 = detruit, 100 = neuf)
function SunsetKitRepa:Etat(veh)
    local iMax = veh:SV_GetMaxHealth()
    if not iMax or iMax <= 0 then return 100 end
    return math.Clamp(veh:SV_GetHealth() / iMax * 100, 0, 100)
end

-- Le joueur peut-il reparer ce vehicule avec SON kit ?
-- Serveur : proprietaire du concessionnaire (RCDOwner). Partout : cles DarkRP
-- (proprietaire ou co-proprietaire) ou proprietaire CPPI.
function SunsetKitRepa:EstAMoi(ply, veh)
    if not C.SeulementSesVehicules then return true end
    if veh.RCDOwner == ply then return true end
    if veh.isKeysOwnedBy and veh:isKeysOwnedBy(ply) then return true end
    if veh.CPPIGetOwner and veh:CPPIGetOwner() == ply then return true end
    return false
end

-- Vehicule vise a portee de main (nil + message sinon)
function SunsetKitRepa:Cible(ply)
    local vOeil = ply:GetShootPos()
    local tr = util.TraceLine({ start = vOeil, endpos = vOeil + ply:GetAimVector() * C.Portee, filter = ply })
    local veh = self:Vehicule(tr.Entity)
    if not veh then return nil, "Visez votre véhicule, de près, pour le réparer." end
    return veh
end

function SunsetKitRepa:PeutReparer(ply, veh)
    if not self:EstAMoi(ply, veh) then return false, "Ce n'est pas votre véhicule." end
    if veh.SV_GetAllPlayers and #veh:SV_GetAllPlayers() > 0 then return false, "Le véhicule doit être vide." end
    if self:Etat(veh) >= 100 then return false, "Ce véhicule est déjà en parfait état." end
    return true
end

-- Mecaniciens en service (meme liste de metiers que le remorquage du concessionnaire)
function SunsetKitRepa:NombreMecanos()
    local tMetiers = (RCD and RCD.SunsetGarage and RCD.SunsetGarage.MetiersMecano)
        or (MKMecanic and MKMecanic.Config and MKMecanic.Config.MechanicsJobs) or {}
    local n = 0
    for _, p in ipairs(player.GetAll()) do
        if tMetiers[team.GetName(p:Team())] then n = n + 1 end
    end
    return n
end
]=])

