-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_service.lua
--[[-------------------------------------------------------------------------
    lp_moderation : mode service (client)
    - Haut-gauche (staff uniquement) : joueurs, staffs, staffs en service,
      staffs nécessaires.
    - Bas-droite (en service) : « Mode staff » + noclip / invisible / invincible.
    - En service : infos des joueurs proches au-dessus de leur tête (argent,
      vie, armure, kills / morts, métier, pseudo Steam).
    - Menu C (staff uniquement) : entrer / quitter le service, puis basculer
      noclip, invisibilité, invincibilité.
    - TAB (staff) : aller vers, ramener, observer, geler, dégeler, fiche staff.
---------------------------------------------------------------------------]]
-- Projecteur local, sans entité ni faisceau transmis aux autres joueurs.
local lampe
local function eteindreLampe()
    if IsValid(lampe) then lampe:Remove() end
    lampe = nil
end

net.Receive("LPMod.Lampe", function()
    if IsValid(lampe) then return eteindreLampe() end
    lampe = ProjectedTexture()
    if not IsValid(lampe) then return end
    lampe:SetTexture("effects/flashlight001")
    lampe:SetFOV(55)
    lampe:SetFarZ(900)
    lampe:SetBrightness(2)
    lampe:SetEnableShadows(true)
end)

hook.Add("PreRender", "LPMod.Lampe", function()
    if not lampe then return end
    local ply = LocalPlayer()
    if not IsValid(lampe) or not LPMod.EnService(ply) or not ply:Alive()
        or ply:GetNW2Bool("LPMod_Observation", false) then
        eteindreLampe()
        return
    end
    lampe:SetPos(ply:EyePos())
    lampe:SetAngles(ply:EyeAngles())
    lampe:Update()
end)
hook.Add("ShutDown", "LPMod.Lampe", eteindreLampe)

local H = LPHud
if not H then return end
local cfg = LPMod.Config
local A   = LPMod.Acces
local C   = H.Config.Couleurs
local S   = H.S
local floor, max = math.floor, math.max

local P, L = {}, {}
local function polices()
    P.Titre = LPMod.Police("SvcTitre", 700, 11)
    P.Ligne = LPMod.Police("SvcLigne", 600, 12)
    P.Val   = LPMod.Police("SvcVal", 700, 12)
    P.Info  = LPMod.Police("SvcInfo", 600, 11)
    P.InfoG = LPMod.Police("SvcInfoG", 700, 12)
    P.Repere = LPMod.Police("SvcRepere", 700, 12)
    P.RepereNom = LPMod.Police("SvcRepereNom", 800, 13)
    P.RepereInfo = LPMod.Police("SvcRepereInfo", 600, 11)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPMod.Service", polices)

local function moi() return LocalPlayer() end
local function staffLocal() return IsValid(moi()) and LPMod.Peut(moi(), A.panel) end
local function envoyer(action)
    net.Start("LPMod.Service") net.WriteUInt(action, 3) net.SendToServer()
end
LPMod.ServiceAction = envoyer

---------------------------------------------------------------- HUD
local VERT = { 70, 190, 110 }
local ROUGE = { 229, 72, 77 }

local cache = { t = 0 }
local function compter()
    if RealTime() < cache.t then return cache end
    cache.t = RealTime() + 1
    local humains = player.GetHumans()
    local j, s, e = GetGlobalInt("LPMod.Humains", #humains), 0, 0
    for _, p in ipairs(humains) do
        if LPMod.EstStaff(p) then
            s = s + 1
            if LPMod.EnService(p) then e = e + 1 end
        end
    end
    cache.joueurs, cache.staffs, cache.service = j, s, e
    cache.besoin = floor(j / max(1, cfg.Service.JoueursParStaff or 10))
    return cache
end

-- haut-gauche : compteurs
local function compteurs()
    local c = compter()
    local lignes = {
        { "Joueurs", c.joueurs },
        { "Staffs", c.staffs },
        { "En service", c.service, c.service < c.besoin and ROUGE or VERT },
        { "Nécessaires", c.besoin },
    }
    if LPMod.Tickets and LPMod.Tickets.EnAttente and LPMod.Peut(moi(), A.tickets) then
        local n = LPMod.Tickets.EnAttente()
        lignes[#lignes + 1] = { "Tickets en attente", n, n > 0 and { 224, 162, 74 } or nil }
    end
    local x, y = S(28), S(24)
    local w = S(170)
    for _, l in ipairs(lignes) do w = max(w, S(14) + H.Largeur(l[1], P.Ligne) + S(24) + H.Largeur(tostring(l[2]), P.Val) + S(14)) end
    local lh = L.Ligne + S(6)
    local h = S(12) + L.Titre + S(8) + #lignes * lh + S(6)
    local disposition = LPHud and LPHud.Disposition
    local px, py, zoom = x, y, 1
    if disposition then px, py, zoom = disposition.Debut("staff", x, y, w, h, 0, 0) end
    H.BoiteBord(x, y, w, h, S(12), C.Fond, C.Bord)
    H.Texte("STAFF", P.Titre, x + S(14), y + S(12), C.TexteGris)
    local ly = y + S(12) + L.Titre + S(8)
    for _, l in ipairs(lignes) do
        H.Texte(l[1], P.Ligne, x + S(14), ly, C.TexteGris)
        H.Texte(tostring(l[2]), P.Val, x + w - S(14), ly, l[3] or C.Texte, 255, 2)
        ly = ly + lh
    end
    if disposition then disposition.Fin() end
    -- bas de la zone haut-gauche occupée : les autres addons (lp_police) se placent dessous
    if px < S(220) and py < S(80) then
        H.HautGaucheBas = { bas = py + h*zoom, t = RealTime() }
    else
        H.HautGaucheBas = nil
    end
end

-- bas-droite : état du mode service
local function etatService()
    local p = moi()
    local puces = {
        { "Noclip", p:GetNW2Bool("LPMod_Noclip", false) or p:GetMoveType() == MOVETYPE_NOCLIP },
        { "Invisible", p:GetNW2Bool("LPMod_Cloak", false) },
        { "Invincible", p:GetNW2Bool("LPMod_God", false) },
    }
    local h = S(34)
    local titre = "Mode staff"
    local tw = H.Largeur(titre, P.InfoG)
    local w = S(14) + S(7) + S(8) + tw + S(14)
    for _, pu in ipairs(puces) do w = w + S(8) + H.Largeur(pu[1], P.Info) + S(22) end
    w = w + S(6)
    local x, y = ScrW() - S(28) - w, ScrH() - S(28) - h
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("service", x, y, w, h, 1, 1) end
    H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Bord)
    H.Rond(x + S(14) + S(3.5), y + h / 2, S(3.5), ROUGE)
    H.Texte(titre, P.InfoG, x + S(14) + S(7) + S(8), y + (h - L.InfoG) / 2, C.Texte)
    local px = x + S(14) + S(7) + S(8) + tw + S(14)
    for _, pu in ipairs(puces) do
        local pw = H.Largeur(pu[1], P.Info) + S(22)
        local ph = S(22)
        local c = pu[2] and VERT or ROUGE
        H.Boite(px, y + (h - ph) / 2, pw, ph, ph / 2, { c[1] * 0.25 + C.Fond[1] * 0.75, c[2] * 0.25 + C.Fond[2] * 0.75, c[3] * 0.25 + C.Fond[3] * 0.75 })
        H.Rond(px + S(9), y + h / 2, S(3), c)
        H.Texte(pu[1], P.Info, px + S(15), y + (h - L.Info) / 2, C.Texte)
        px = px + pw + S(8)
    end
    if disposition then disposition.Fin() end
end

local reperes, expiration = {}, 0
net.Receive("LPMod.Reperes", function()
    if not LPMod.EnService(moi()) then return end
    local positions = {}
    for _ = 1, net.ReadUInt(9) do
        local id = net.ReadUInt(32)
        if net.ReadBool() then positions[id] = net.ReadVector() end
    end
    reperes, expiration = positions, RealTime() + 2.5
end)

local fondNom, secondaire = { 11, 20, 40 }, { 221, 231, 244 }
local prioritaire
-- Éviter de remesurer et tronquer les mêmes noms à chaque image dans une foule.
local noms = setmetatable({}, { __mode = "k" })
hook.Add("LPHud_Echelle", "LPMod.Reperes", function()
    noms = setmetatable({}, { __mode = "k" })
end)

local function nomRepere(j, police, largeur)
    local nom = j:Nick()
    local cache = noms[j]
    if not cache or cache.nom ~= nom or cache.police ~= police or cache.largeur ~= largeur then
        local texte = H.Couper(nom, police, largeur)
        cache = { nom = nom, police = police, largeur = largeur, texte = texte, taille = H.Largeur(texte, police) }
        noms[j] = cache
    end
    return cache.texte, cache.taille
end

local function ordreReperes(a, b)
    if a.vise ~= b.vise then return a.vise end
    if a.proche ~= b.proche then return a.proche end
    if a.score ~= b.score then return a.score < b.score end
    return a.j:UserID() < b.j:UserID()
end

local function etiquette(e, service, niveau)
    local j = e.j
    local police = niveau == 3 and P.RepereNom or P.Repere
    local limite = S(niveau == 3 and 196 or 144)
    local distance = service and ("  " .. math.Round(e.distance * 0.01905) .. " m") or ""
    local distanceW = H.Largeur(distance, P.RepereInfo)
    local nom, nomW = nomRepere(j, police, limite - distanceW)
    local largeur = nomW + distanceW
    local hauteur = niveau == 3 and L.RepereNom or L.Repere
    local b = { nom = nom, police = police, distance = distance, plus = 0, titreH = hauteur }
    if niveau >= 2 then
        local metier = tostring(j.getDarkRPVar and j:getDarkRPVar("job") or team.GetName(j:Team()))
        if niveau == 3 then
            local steam = j.SteamName and j:SteamName() or ""
            if steam ~= "" and steam ~= j:Nick() then metier = metier .. " · " .. steam end
            local argent = j.getDarkRPVar and tonumber(j:getDarkRPVar("money"))
            local stats = "PV " .. j:Health() .. " · Arm. " .. j:Armor() .. " · "
                .. (argent and H.Argent(argent) or "? €") .. " · K/M " .. j:Frags() .. "/" .. j:Deaths()
            b.stats = H.Couper(stats, P.RepereInfo, limite)
            largeur = max(largeur, H.Largeur(b.stats, P.RepereInfo))
            hauteur = hauteur + L.RepereInfo + S(1)
        end
        b.metier = H.Couper(metier, P.RepereInfo, limite)
        largeur = max(largeur, H.Largeur(b.metier, P.RepereInfo))
        hauteur = hauteur + L.RepereInfo + S(1)
    end
    b.w, b.h = largeur + S(12), hauteur + S(6)
    return b
end

-- Le compteur occupe une marge réservée à droite, sans décaler le nom.
local function placerRepere(b, e, places, sw, reserve)
    local marge = S(3)
    b.x = math.Clamp(floor(e.x - b.w/2), marge, sw - b.w - reserve - marge)
    b.y = max(marge, floor(e.y - b.h - S(4)))
    for _, autre in ipairs(places) do
        if b.x < autre.x + autre.w + reserve + marge and autre.x < b.x + b.w + reserve + marge
            and b.y < autre.y + autre.h + marge and autre.y < b.y + b.h + marge then
            return autre
        end
    end
end

local function dessinerRepere(b)
    local x, y = b.x + S(6), b.y + S(3)
    local plus = b.plus > 0 and ("+" .. b.plus) or nil
    local extra = plus and (H.Largeur(plus, P.RepereInfo) + S(6)) or 0
    H.Boite(b.x, b.y, b.w + extra, b.h, S(5), fondNom, b.stats and 218 or 180)
    H.Texte(b.nom, b.police, x, y, C.Texte)
    local ty = y + (b.titreH - L.RepereInfo)/2
    H.Texte(b.distance, P.RepereInfo, b.x + b.w - S(6), ty, secondaire, 225, 2)
    if plus then H.Texte(plus, P.RepereInfo, b.x + b.w, ty, C.Armure) end
    y = y + b.titreH + S(1)
    if b.metier then H.Texte(b.metier, P.RepereInfo, x, y, secondaire) end
    if b.stats then H.Texte(b.stats, P.RepereInfo, x, y + L.RepereInfo + S(1), C.Texte) end
end

local function infosJoueurs(service, vise)
    local p = moi()
    local yeux = p:EyePos()
    local dmax = (service and cfg.Service.InfosDistance or 600) ^ 2
    local actuels, visibles = RealTime() < expiration, {}
    local sw, sh = ScrW(), ScrH()
    local decalage = Vector(0, 0, 9)
    -- Même filtre que le F6, y compris pour les repères reçus hors visibilité réseau.
    for _, j in ipairs(LPMod.Panneau.JoueursVisibles()) do
        if j ~= p then
            local dormant = j:IsDormant()
            local pos = dormant and service and actuels and reperes[j:UserID()] or nil
            if not dormant and j:Alive() then pos = j:EyePos() end
            if pos and yeux:DistToSqr(pos) <= dmax then
                local e = (pos + decalage):ToScreen()
                if e.visible and e.x >= 0 and e.x <= sw and e.y > 0 and e.y <= sh
                    and (service or (not j:GetNoDraw() and not util.TraceLine({
                        start = yeux, endpos = pos, filter = {p, j}, mask = MASK_VISIBLE
                    }).Hit)) then
                    e.j, e.distance, e.dormant = j, yeux:Distance(pos), dormant
                    e.vise = vise == j
                    e.proche = service and not dormant and e.distance <= cfg.Service.InfosDetail
                    -- Une petite priorité persistante évite de changer de fiche au moindre mouvement.
                    e.score = e.distance
                    if e.proche then
                        e.score = math.abs(e.x - sw/2) / sw + math.abs(e.y - sh/2) / sh
                            + e.distance / cfg.Service.InfosDetail * 0.2
                    end
                    if j == prioritaire then e.score = e.score * 0.85 end
                    visibles[#visibles+1] = e
                end
            end
        end
    end
    table.sort(visibles, ordreReperes)
    prioritaire = visibles[1] and visibles[1].j
    local places, metiers = {}, 0
    local reserve = H.Largeur("+888", P.RepereInfo) + S(6)
    for i, e in ipairs(visibles) do
        local niveau = 1
        if i == 1 and e.proche then niveau = 3
        elseif service and not e.dormant and e.distance <= cfg.Service.InfosMetier and metiers < 3 then niveau = 2 end
        local b = etiquette(e, service, niveau)
        local conflit = placerRepere(b, e, places, sw, reserve)
        -- Essayer une ligne avant de regrouper les joueurs qui se recouvrent.
        if conflit and niveau == 2 then
            b = etiquette(e, service, 1)
            conflit = placerRepere(b, e, places, sw, reserve)
        end
        if conflit then
            conflit.plus = conflit.plus + 1
        else
            places[#places+1] = b
            if b.metier then metiers = metiers + 1 end
        end
    end
    for _, b in ipairs(places) do dessinerRepere(b) end
end

-- gProtect synchronise déjà le propriétaire. Limiter les recherches de
-- joueur par SteamID quand le propriétaire est absent ou inconnu.
local classesProps = { prop_physics = true, prop_physics_multiplayer = true, prop_static = true,
    prop_physics_override = true, prop_dynamic = true, prop_dynamic_override = true }
local dernierProp, prochaineLecture, nomProp, titreProp
local function infoProp(ent)
    if not IsValid(ent) or not classesProps[ent:GetClass()] then return end
    local maintenant = RealTime()
    if ent ~= dernierProp or maintenant >= prochaineLecture then
        dernierProp, prochaineLecture = ent, maintenant + 0.25
        local proprio = ent.CPPIGetOwner and ent:CPPIGetOwner()
        if not IsValid(proprio) and ent.Getowning_ent then proprio = ent:Getowning_ent() end
        local sid = gProtect and gProtect.GetOwnerString and gProtect.GetOwnerString(ent) or ""
        titreProp = "PROPRIÉTAIRE DU PROP"
        if IsValid(proprio) and proprio:IsPlayer() then
            nomProp = proprio:Nick()
        elseif sid:match("^STEAM_%d:%d:%d+$") then
            titreProp = "PROPRIÉTAIRE DU PROP · HORS LIGNE"
            nomProp = gProtect.CachedPlayers and gProtect.CachedPlayers[sid] or sid
        else
            nomProp = "Propriétaire inconnu"
        end
    end

    local pad = S(14)
    local nom = H.Couper(nomProp, P.RepereNom, S(250))
    local w = max(H.Largeur(titreProp, P.Titre), H.Largeur(nom, P.RepereNom)) + 2 * pad
    local h = S(24) + L.Titre + L.RepereNom
    local x, y = ScrW() - S(28) - w, floor((ScrH() - h) / 2)
    local sousTickets = S(28) + (H.DecalageNotifs and H.DecalageNotifs() or 0)
    if sousTickets + h <= ScrH() - S(76) then
        y = max(y, sousTickets)
    elseif sousTickets > y then
        x = ScrW() - S(428) - w
    end
    H.BoiteBord(x, y, w, h, S(12), C.Fond, C.Bord)
    H.Texte(titreProp, P.Titre, x + pad, y + S(10), C.TexteGris)
    H.Texte(nom, P.RepereNom, x + pad, y + S(14) + L.Titre, C.Texte)
end

hook.Add("HUDPaint", "LPMod.Service", function()
    local p = moi()
    if not IsValid(p) or not LPMod.EstStaff(p) then return end
    compteurs()
    local service = LPMod.EnService(p)
    if not service and expiration > 0 then reperes, expiration = {}, 0 end
    local vise = service and p:GetEyeTrace().Entity
    if LPMod.VoitNoms(p) then infosJoueurs(service, vise) end
    if service then
        etatService()
        infoProp(vise)
    end
end)

---------------------------------------------------------------- menu C
hook.Add("LPHud_MenuC", "LPMod.Service", function(items)
    if not IsValid(moi()) or not LPMod.Peut(moi(), A.service) then return end
    local actions = {}
    table.insert(actions, 1, {
        label = function() return LPMod.EnService(moi()) and "Quitter le service staff" or "Se mettre en service staff" end,
        icone = "admin", fn = function() envoyer(1) end,
        interrupteur = function() return LPMod.EnService(moi()) end,
    })
    if LPMod.EnService(moi()) then
        table.insert(actions, 2, { label = "Noclip", icone = "arrow", fn = function() envoyer(2) end,
            interrupteur = function() return moi():GetMoveType() == MOVETYPE_NOCLIP end })
        table.insert(actions, 3, { label = "Invisibilité", icone = "eye", fn = function() envoyer(3) end,
            interrupteur = function() return moi():GetNW2Bool("LPMod_Cloak", false) end })
        table.insert(actions, 4, { label = "Invincibilité", icone = "armor", fn = function() envoyer(4) end,
            interrupteur = function() return moi():GetNW2Bool("LPMod_God", false) end })
    end
    if not LPMod.EnService(moi()) and LPMod.PeutNomsRP(moi()) then
        table.insert(actions, 2, { label = "Afficher les noms en RP", icone = "eye", fn = function() envoyer(5) end,
            interrupteur = function() return LPMod.VoitNoms(moi()) end })
    end
    if LPMod.Peut(moi(), A.panel) then
        if LPMod.Peut(moi(), A.besoins) then
            actions[#actions + 1] = { label = "Faim et soif à proximité", icone = "health",
                fn = function()
                    if H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end
                    LPMod.Panneau.OuvrirBesoins(moi(), true)
                end }
        end
        if LPMod.Peut(moi(), A.metier) then
            actions[#actions + 1] = { label = "Changer mon métier", icone = "job",
                fn = function()
                    if H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end
                    LPMod.Panneau.Executer(LPMod.ActionsParId.changer_metier, moi())
                end }
        end
        table.insert(actions, LPMod.EnService(moi()) and 5 or 2, { label = "Panneau staff", icone = "admin",
            fn = function() if H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end LPMod.Panneau.Ouvrir() end })
    end
    for _, it in ipairs(actions) do
        it.staff = true
        items[#items + 1] = it
    end
end)

---------------------------------------------------------------- TAB
hook.Add("LPHud_TabOptions", "LPMod.Service", function(cible, opts)
    if not staffLocal() or not IsValid(cible) then return end
    local function ajouter(id, label, icone)
        local def = LPMod.ActionsParId[id]
        if not def or not LPMod.Peut(moi(), def.acces) then return end
        if (id == "goto" or id == "bring" or id == "spectate" or id == "salle") and cible == moi() then return end
        opts[#opts + 1] = { staff = true, label, icone, function()
            if not LPMod.PeutCibler(moi(), cible, def.acces) then H.Notifier("Tu ne peux pas cibler ce joueur.", 1) return end
            LPMod.Panneau.Executer(def, cible)
            if id == "goto" or id == "spectate" or id == "salle" then if H.Tab and H.Tab.Fermer then H.Tab.Fermer() end end
        end }
    end
    ajouter("goto", "Aller vers", "arrow")
    ajouter("bring", "Ramener", "back")
    ajouter("retour", "Retour", "back")
    ajouter("salle", "Salle admin", "admin")        -- 1.11.1 : emmener le joueur en salle admin
    ajouter("changer_metier", "Changer de métier", "job")
    ajouter("spectate", "Observer", "eye")
    ajouter("revive", "Réanimer", "health")
    ajouter("freeze", "Geler", "freeze")
    ajouter("unfreeze", "Dégeler", "freeze")
    opts[#opts + 1] = { staff = true, "Fiche staff", "admin", function()
        if H.Tab and H.Tab.Fermer then H.Tab.Fermer() end
        LPMod.Panneau.OuvrirSur(cible)
    end, true }
end)

hook.Add("HUDPaint", "LPMod.Observation", function()
    local p = moi()
    if not IsValid(p) or not p:GetNW2Bool("LPMod_Observation", false) then return end
    local cible = p:GetObserverTarget()
    local mode = p:GetObserverMode() == OBS_MODE_CHASE and "3e personne" or "1re personne"
    local w, y = math.min(S(410), ScrW() - S(24)), S(24)
    H.BoiteBord((ScrW()-w)/2, y, w, S(62), S(12), C.Fond, C.Bord)
    local nom = IsValid(cible) and cible:IsPlayer() and cible:Nick() or "Observation"
    H.Texte(H.Couper(nom .. " · " .. mode, P.InfoG, w-S(22)), P.InfoG, ScrW()/2, y+S(9), C.Texte, 255, 1)
    H.Texte("Recharger · changer de vue      Saut · quitter", P.Ligne, ScrW()/2, y+S(35), C.TexteGris, 255, 1)
end)

