-- oink.industries
-- lua source: addons/lp_mesure/lua/lp_mesure/sh_profil.lua
--[[-------------------------------------------------------------------------
    lp_mesure : chronométrage (serveur et joueurs).
    M.Demarrer() enveloppe hooks, fonctions du mode de jeu, messages réseau reçus, entités et armes en Lua ;
    M.Arreter() remet tout d'origine et rend les statistiques. Par défaut AUCUNE fonction du jeu n'est remplacée
    (hook.Add, net.*, file.*…) : seules les fonctions des addons sont enveloppées, là où elles sont rangées.
    Le code protégé ou chargé sans fichier (anti-triche, addons chiffrés) n'est pas touché : il est seulement listé.

    Temps « propre » : quand une fonction chronométrée en appelle une autre (un hook qui dessine une entité), le temps
    de la seconde est retiré de la première. La somme des temps propres est donc le temps Lua réellement mesuré.

    Chaque statistique : { appels, propre (s), total (s), max (s), source, libellé, appels lents }.

    1.1.0 (veille longue durée) : en plus, pour chaque tick, le temps Lua propre cumulé, le nombre d'appels, et les
    appels « lents » (au-dessus d'un seuil, 16 au plus : les plus longs) ; M.FinPas() les rend et repart de zéro.
    Hors veille le seuil est infini : rien n'est retenu.

    1.2.0 (serveur) : toutes les fonctions du mode de jeu sont chronométrées (plus seulement celles appelées à chaque
    tick), ainsi que les commandes de console, enveloppées dans la table où le jeu les range. Chaque fonction porte la
    fiche de son événement : M.FinPas() rend aussi les événements vus pendant le tick. Le balayage périodique se
    chronomètre lui-même (M.BalayageMax).
---------------------------------------------------------------------------]]
local M = LPMesure
local SysTime = SysTime
local rawget, rawset = rawget, rawset

M.Actif = false
M.Stats = {}

local prof, enfants = 0, {}
local generation = 0                      -- une par M.Demarrer : les minuteurs enveloppés survivent à la mesure
local seuilLent = math.huge
local luaPas, appelsPas = 0, 0
local luaTotal = 0                        -- temps Lua propre cumulé depuis M.Demarrer (jamais remis à zéro en route)
local MAX_LENTS = 16
local lentS, lentDt, nLents = {}, {}, 0
-- 1.2.0 : événements vus pendant le tick (un hook, une fonction du mode de jeu, un message réseau, une commande).
-- Chaque événement a une fiche { dernier tick où il a été vu, nombre de ticks où il a été vu, nom }. La veille s'en
-- sert pour dire, à côté d'un à-coup qu'aucune fonction n'explique, ce qui se passait de RARE à ce moment-là.
local MAX_EV = 64
local evenements, evPas, nEv, numPas = {}, {}, 0, 0

-- à appeler au début de chaque image (joueur) ou de chaque tick (serveur) : une erreur dans une fonction
-- chronométrée laisse la pile décalée, on la remet à zéro ici
function M.DebutPas() prof = 0 end

-- seuil (en secondes) au-dessus duquel un appel est retenu comme « lent » ; nil = ne rien retenir
function M.SeuilLent(secondes) seuilLent = tonumber(secondes) or math.huge end

-- fin d'un tick : temps Lua propre cumulé (s), nombre d'appels, nombre d'appels lents et leurs deux listes
-- (statistique, durée propre en s), puis (1.2.0) le nombre d'événements vus pendant ce tick et leurs fiches.
-- Les listes sont réutilisées : à lire tout de suite.
function M.FinPas()
    local l, a, n, ne = luaPas, appelsPas, nLents, nEv
    luaPas, appelsPas, nLents, prof, nEv = 0, 0, 0, 0, 0
    numPas = numPas + 1
    return l, a, n, lentS, lentDt, ne, evPas
end

-- temps Lua propre cumulé (s) : deux lectures encadrent un événement et disent ce qui y a été chronométré
function M.LuaTotal() return luaTotal end

local function retenirLent(s, d)
    s[7] = (s[7] or 0) + 1
    if nLents < MAX_LENTS then
        nLents = nLents + 1
        lentS[nLents], lentDt[nLents] = s, d
        return
    end
    local im, m = 1, lentDt[1]
    for i = 2, MAX_LENTS do if lentDt[i] < m then im, m = i, lentDt[i] end end
    if d > m then lentS[im], lentDt[im] = s, d end
end

-- fichier et ligne d'une fonction (chemin complet, jamais tronqué)
local function sourceDe(fn)
    local ok, i = pcall(debug.getinfo, fn, "S")
    if not ok or not i then return "?" end
    if i.what == "C" then return "(moteur)" end
    local src = tostring(i.source or "")
    if string.sub(src, 1, 1) ~= "@" then return "(code sans fichier)" end
    return string.sub(src, 2) .. ":" .. tostring(i.linedefined or 0)
end
M.SourceDe = sourceDe

-- On ne chronomètre que le code venu d'un fichier .lua ordinaire (addons/, gamemodes/, lua/). Tout le reste est laissé
-- intact et seulement compté : code protégé ou chargé sans fichier (anti-triche LSAC, addons sous licence chiffrée),
-- qui peut vérifier que ses propres fonctions n'ont pas été remplacées.
-- 1.0.1 (29/12) : « chronon » ajouté (anti-triche ChrononLabs : ses hooks « ChrononLabsAudit:… » viennent de fichiers
-- .lua ordinaires, donc la 1.0.0 les chronométrait ; il s'en apercevait et les remettait en place).
local PROTEGES = { "lsac", "leys", "anticheat", "anti_cheat", "anti-cheat", "chronon" }
local function ordinaire(fn, nom)
    local src = sourceDe(fn)
    local bas = string.lower(src .. " " .. tostring(nom or ""))
    for _, mot in ipairs(PROTEGES) do
        if string.find(bas, mot, 1, true) then return false, src end
    end
    if src == "(moteur)" then return true, src end
    local chemin = string.lower(string.match(src, "^(.*):%d+$") or src)
    if string.sub(chemin, -4) ~= ".lua" then return false, src end
    if string.sub(chemin, 1, 7) ~= "addons/" and string.sub(chemin, 1, 10) ~= "gamemodes/" and string.sub(chemin, 1, 4) ~= "lua/" then return false, src end
    return true, src
end
M.Ordinaire = ordinaire

local function stat(cle, fn)
    local s = M.Stats[cle]
    if not s then
        s = { 0, 0, 0, 0, fn and sourceDe(fn) or "", cle, 0, false }
        M.Stats[cle] = s
    end
    return s
end
M.Stat = stat

-- la même, avec la fiche de l'événement auquel la fonction répond (rangée en s[8])
local function statEv(cle, fn, nomEv)
    local s = stat(cle, fn)
    if not s[8] then
        local e = evenements[nomEv]
        if not e then e = { -1, 0, nomEv } evenements[nomEv] = e end
        s[8] = e
    end
    return s
end

-- fin d'un appel chronométré : TOUTES les valeurs rendues par la fonction repartent telles quelles, en même nombre
local function clore(s, p, t, ...)
    local dt = SysTime() - t
    prof = p - 1
    if p > 1 then enfants[p - 1] = (enfants[p - 1] or 0) + dt end
    local propre = dt - (enfants[p] or 0)
    s[1] = s[1] + 1
    s[2] = s[2] + propre
    s[3] = s[3] + dt
    if dt > s[4] then s[4] = dt end
    luaPas = luaPas + propre
    luaTotal = luaTotal + propre
    appelsPas = appelsPas + 1
    if propre >= seuilLent then retenirLent(s, propre) end
    local e = s[8]
    if e and e[1] ~= numPas then                 -- première fois que cet événement est vu pendant ce tick
        e[1] = numPas
        e[2] = e[2] + 1
        if nEv < MAX_EV then nEv = nEv + 1 evPas[nEv] = e end
    end
    return ...
end

local function envelopper(s, fn)
    return function(...)
        if not M.Actif then return fn(...) end
        local p = prof + 1
        prof = p
        enfants[p] = 0
        local t = SysTime()
        return clore(s, p, t, fn(...))
    end
end
M.Envelopper = envelopper

-- Minuteur (option « complet » de la veille) : l'enveloppe reste dans le minuteur après la mesure, puisqu'on ne peut
-- pas l'en retirer. Elle laisse alors passer les appels sans rien mesurer ; à la mesure suivante elle se range
-- d'elle-même dans les nouvelles statistiques.
local function envelopperMinuteur(cle, fn)
    local s, g = statEv(cle, fn, cle), generation
    return function(...)
        if not M.Actif then return fn(...) end
        if g ~= generation then s, g = statEv(cle, fn, cle), generation end
        local p = prof + 1
        prof = p
        enfants[p] = 0
        local t = SysTime()
        return clore(s, p, t, fn(...))
    end
end

local function estNotre(id) return isstring(id) and string.sub(id, 1, 9) == "LPMesure." end
local function estNotreCommande(nom) return string.sub(nom, 1, 9) == "lp_mesure" or string.sub(nom, 1, 9) == "lp_veille" end

-- libellé d'un hook : les identifiants qui sont des objets (entité, panneau) sont regroupés par fichier
local function cleHook(evenement, id, fn)
    if isstring(id) then return "hook · " .. tostring(evenement) .. " / " .. id end
    return "hook · " .. tostring(evenement) .. " / (objet) " .. sourceDe(fn)
end

-- fonctions du mode de jeu appelées très souvent (une liste : on ne touche pas aux autres fonctions du mode de jeu)
M.EVENEMENTS = {
    "Think", "Tick", "PlayerTick", "SetupMove", "Move", "FinishMove", "StartCommand", "CreateMove", "PlayerPostThink",
    "SetupPlayerVisibility", "ShouldCollide", "EntityTakeDamage", "PlayerCanHearPlayersVoice", "EntityEmitSound",
    "PlayerFootstep", "UpdateAnimation", "CalcMainActivity", "TranslateActivity", "DoAnimationEvent", "OnEntityCreated",
    "EntityRemoved", "PlayerUse", "FindUseEntity", "KeyPress", "KeyRelease", "PlayerButtonDown", "PlayerButtonUp",
    "PlayerSwitchWeapon", "PlayerCanPickupWeapon", "PhysgunPickup", "EntityNetworkedVarChanged",
    "HUDPaint", "HUDPaintBackground", "HUDDrawTargetID", "HUDShouldDraw", "PreDrawHUD", "PostDrawHUD", "DrawOverlay",
    "PreRender", "PostRender", "RenderScene", "CalcView", "CalcViewModelView", "CalcVehicleView", "ShouldDrawLocalPlayer",
    "PreDrawOpaqueRenderables", "PostDrawOpaqueRenderables", "PreDrawTranslucentRenderables",
    "PostDrawTranslucentRenderables", "PreDrawEffects", "PostDrawEffects", "RenderScreenspaceEffects", "PreDrawHalos",
    "PrePlayerDraw", "PostPlayerDraw", "PreDrawViewModel", "PostDrawViewModel", "PreDrawPlayerHands",
    "PostDrawPlayerHands", "PreDrawSkyBox", "PostDrawSkyBox", "PostDraw2DSkyBox", "SetupWorldFog", "SetupSkyboxFog",
    "NeedsDepthPass", "NotifyShouldTransmit", "InputMouseApply", "AdjustMouseSensitivity", "PlayerBindPress",
    "PlayerStartVoice", "PlayerEndVoice", "GetMotionBlurValues", "DrawPhysgunBeam", "PostDrawPlayerHands",
}

-- fonctions des entités et des armes écrites en Lua que le moteur appelle
M.METHODES = {
    "Think", "Draw", "DrawTranslucent", "RenderOverride", "DrawWorldModel", "DrawWorldModelTranslucent",
    "ViewModelDrawn", "PreDrawViewModel", "PostDrawViewModel", "DrawHUD", "DrawHUDBackground", "CalcView",
    "CalcViewModelView", "GetViewModelPosition", "PhysicsSimulate", "PhysicsUpdate", "PhysicsCollide",
    "UpdateTransmitState", "TestCollision", "Touch", "OnTakeDamage", "CalcAbsolutePosition",
}

-- Option « complet » seulement : fonctions du jeu remplacées le temps de la mesure pour compter leurs appels
-- (lectures et écritures bloquantes ; chez le joueur : matériaux, polices et modèles créés en boucle).
local BLOQUANTES_SV = { { "sql", "Query" }, { "file", "Write" }, { "file", "Append" }, { "file", "Read" }, { "file", "Find" },
    { "util", "TableToJSON" }, { "util", "JSONToTable" }, { "util", "Compress" }, { "util", "Decompress" } }
local BLOQUANTES_CL = { { "file", "Write" }, { "file", "Read" }, { "file", "Find" }, { "util", "TableToJSON" }, { "util", "JSONToTable" },
    { "surface", "CreateFont" }, { "_G", "Material" }, { "_G", "CreateMaterial" }, { "_G", "ClientsideModel" } }

-- enveloppe d'une fonction bloquante : rangée par endroit du code qui l'appelle. Son temps reste compté dans la
-- fonction qui l'appelle : ces lignes « appel · » sont une information en plus, jamais additionnées au reste.
local function envelopperBloquante(nom, fn)
    local parSource = {}
    local function noter(t, ...)
        local dt = SysTime() - t
        local i = debug.getinfo(3, "Sl")
        local src, ligne = i and i.source or "?", i and i.currentline or 0
        local parLigne = parSource[src]
        if not parLigne then parLigne = {} parSource[src] = parLigne end
        local s = parLigne[ligne]
        if not s then
            s = stat("appel · " .. nom .. " <- " .. (string.sub(src, 1, 1) == "@" and string.sub(src, 2) or "(code sans fichier)") .. ":" .. tostring(ligne))
            parLigne[ligne] = s
        end
        s[1] = s[1] + 1
        s[2] = s[2] + dt
        s[3] = s[3] + dt
        if dt > s[4] then s[4] = dt end
        if dt >= seuilLent then retenirLent(s, dt) end
        return ...
    end
    return function(...)
        if not M.Actif then return fn(...) end
        local t = SysTime()
        -- (pas d'appel terminal : l'appelant doit rester visible pour retrouver son fichier et sa ligne)
        local a, b, c, d = noter(t, fn(...))
        return a, b, c, d
    end
end

local S = { hooks = {}, gm = {}, recepteurs = {}, enveloppes = {}, fonctions = {}, entites = {}, nbEntites = 0, cmds = {}, cmdPosees = {} }
local function faible() return setmetatable({}, { __mode = "k" }) end
S.vus = faible()
-- 1.1.0 : S.entites est rangée par table d'entité, en clés faibles. Avant, une liste retenait la table de chaque
-- entité Lua créée pendant la mesure, même supprimée : sans effet sur 5 minutes, une fuite sur plusieurs heures.
S.entites = faible()
S.posees = {}              -- [« événement/identifiant »] = fonction d'origine que NOUS avons enveloppée pendant cette mesure
M.Ecartes = {}
-- 1.0.1 : hooks que leur addon surveille et remet en place quand on les enveloppe (« événement/identifiant »).
-- Dès qu'on s'en aperçoit, on n'y touche plus, ni pendant cette mesure ni pendant les suivantes (jusqu'au redémarrage).
-- 1.0.2 : la 1.0.1 reconnaissait ces hooks à leur FONCTION. Or beaucoup d'addons posent la même fonction sur plusieurs
-- hooks (un « bloquer » commun à PhysgunPickup, CanTool, CanPlayerSuicide…) : dès le deuxième, le hook passait à tort
-- pour « surveillé » et n'était plus chronométré (130 hooks sur le serveur principal, rapport du 29/12 20:17).
-- On compare maintenant hook par hook : même événement, même identifiant, et la fonction d'origine revenue à la place
-- de notre enveloppe. Nouveau nom de table, pour oublier les faux positifs gardés en mémoire par la 1.0.1.
M.HooksSurveilles = M.HooksSurveilles or {}
M.Surveilles = nil
M.CommandesSurveillees = M.CommandesSurveillees or {}      -- 1.2.0 : la même chose pour les commandes de console

local function ecarter(cle, src)
    local e = M.Ecartes
    if e[cle] == nil then
        e[cle] = src
        M.NbEcartes = (M.NbEcartes or 0) + 1
    end
end

local function envelopperHook(evenement, id, fn, priorite)
    local env = envelopper(statEv(cleHook(evenement, id, fn), fn, tostring(evenement)), fn)
    S.hooks[env] = { evenement = evenement, id = id, fn = fn, priorite = priorite }
    if isstring(id) then S.posees[tostring(evenement) .. "/" .. id] = fn end
    return env
end

-- 1.2.0 : commande de console. Pour les commandes « à tiroirs » (ulx <commande>, darkrp <commande>), une statistique
-- par sous-commande : « commande · ulx » seul ne dirait pas laquelle a coûté. Le premier argument vient du joueur :
-- il est nettoyé, limité en longueur et en nombre (150 par commande ; au-delà, tout va dans la statistique commune).
local TIROIRS = { ulx = true, darkrp = true, rp = true }
local function envelopperCommande(nom, fn)
    local commune = envelopper(statEv("commande · " .. nom, fn, "commande " .. nom), fn)
    if not TIROIRS[nom] then return commune end
    local parSous, n = {}, 0
    return function(ply, cmd, args, ...)
        if not M.Actif then return fn(ply, cmd, args, ...) end
        local sous = istable(args) and args[1]
        if not isstring(sous) or sous == "" or #sous > 40 then return commune(ply, cmd, args, ...) end
        sous = string.gsub(string.lower(sous), "[^%w_%-%.]", "?")
        local env = parSous[sous]
        if not env then
            if n >= 150 then return commune(ply, cmd, args, ...) end
            n = n + 1
            env = envelopper(statEv("commande · " .. nom .. " " .. sous, fn, "commande " .. nom .. " " .. sous), fn)
            parSous[sous] = env
        end
        return env(ply, cmd, args, ...)
    end
end

-- entité ou arme écrite en Lua : ses fonctions sont enveloppées dans SA table (remises à la fin)
function M.EnvelopperEntite(e)
    if not M.Actif or not IsValid(e) or not e.IsScripted or not e:IsScripted() then return false end
    local tab = e:GetTable()
    if not istable(tab) or S.vus[tab] then return false end
    S.vus[tab] = true
    local classe = e:GetClass()
    for _, nom in ipairs(M.METHODES) do
        local fn = tab[nom]
        if isfunction(fn) then
            local bon, src = ordinaire(fn, classe)
            if bon then
                local env = envelopper(stat("entité · " .. classe .. " : " .. nom, fn), fn)
                local liste = S.entites[tab]
                if not liste then liste = {} S.entites[tab] = liste end
                liste[#liste + 1] = { nom, env, rawget(tab, nom) }
                rawset(tab, nom, env)
            else
                ecarter("entité · " .. classe .. " : " .. nom, src)
            end
        end
    end
    S.nbEntites = S.nbEntites + 1
    return true
end

-- hooks et messages réseau : tout ce qui n'est pas encore enveloppé l'est (au lancement, puis toutes les 5 s pour
-- ce qui a été ajouté entre-temps). Aucune fonction du jeu (hook.Add, net.Receive…) n'est remplacée pour cela.
function M.Balayer()
    if not M.Actif then return 0 end
    local debutBalayage = SysTime()
    local hookAdd = hook.Add
    local n = 0
    local function traiter(evenement, id, fn, priorite)
        if estNotre(id) or not isfunction(fn) or S.hooks[fn] then return end
        local bon, src = ordinaire(fn, isstring(id) and id or nil)
        if not bon then ecarter(cleHook(evenement, id, fn), src) return end
        if isstring(id) then
            -- 1.0.1 : la fonction d'origine est revenue à la place de notre enveloppe → son addon surveille ce hook
            -- (anti-triche, licence). On le laisse tranquille au lieu de le ré-envelopper toutes les 5 s.
            local cle = tostring(evenement) .. "/" .. id
            if S.posees[cle] == fn then M.HooksSurveilles[cle] = true end
            if M.HooksSurveilles[cle] then
                ecarter(cleHook(evenement, id, fn), src .. "  (hook surveillé par son addon : laissé en place)")
                return
            end
        end
        hookAdd(evenement, id, envelopperHook(evenement, id, fn, priorite), priorite)
        n = n + 1
    end
    local aFaire = {}
    if hook.GetULibTable then
        for evenement, parPriorite in pairs(hook.GetULibTable()) do
            for priorite, liste in pairs(parPriorite) do
                for id, h in pairs(liste) do
                    local fn = istable(h) and h.fn or h
                    if isfunction(fn) and not S.hooks[fn] then aFaire[#aFaire + 1] = { evenement, id, fn, priorite } end
                end
            end
        end
    else
        for evenement, liste in pairs(hook.GetTable()) do
            for id, fn in pairs(liste) do
                if isfunction(fn) and not S.hooks[fn] then aFaire[#aFaire + 1] = { evenement, id, fn } end
            end
        end
    end
    for _, x in ipairs(aFaire) do traiter(x[1], x[2], x[3], x[4]) end
    if istable(net.Receivers) then
        local aFaire = {}
        for nom, fn in pairs(net.Receivers) do
            if isfunction(fn) and not S.enveloppes[fn] and string.sub(tostring(nom), 1, 9) ~= "lpmesure." then aFaire[#aFaire + 1] = { nom, fn } end
        end
        for _, x in ipairs(aFaire) do
            local nom, fn = x[1], x[2]
            local bon, src = ordinaire(fn, nom)
            if bon then
                local s = statEv("net · " .. tostring(nom), fn, "net " .. tostring(nom))
                local r = M.Recus[tostring(nom)]
                if not r then r = { 0, 0 } M.Recus[tostring(nom)] = r end
                local interne = envelopper(s, fn)
                local env = function(longueur, ply, ...)
                    if M.Actif then
                        r[1] = r[1] + 1
                        r[2] = r[2] + (tonumber(longueur) or 0)
                        if M.RecuDe and ply ~= nil then M.RecuDe(ply) end
                    end
                    return interne(longueur, ply, ...)
                end
                S.recepteurs[nom] = { fn = fn, env = env }
                S.enveloppes[env] = true
                net.Receivers[nom] = env
                n = n + 1
            else
                ecarter("net · " .. tostring(nom), src)
            end
        end
    end
    -- 1.2.0 (serveur) : commandes de console, enveloppées dans la table où le jeu les range (concommand.GetTable).
    -- Avant de continuer, on vérifie sur la première que cette table est bien celle que le jeu lit et non une copie :
    -- sinon on la remet, on ne touche à aucune commande et le rapport le dit. Une commande que son addon remet en
    -- place (anti-triche) est laissée tranquille, comme un hook surveillé.
    if SERVER and S.cmdsPossibles ~= false and istable(concommand) and isfunction(concommand.GetTable) then
        local ok, err = pcall(function()
            local liste = concommand.GetTable()
            if not istable(liste) then S.cmdsPossibles = false return end
            local aFaire = {}
            for nom, fn in pairs(liste) do
                if isstring(nom) and isfunction(fn) and not S.enveloppes[fn] and not estNotreCommande(nom) then aFaire[#aFaire + 1] = { nom, fn } end
            end
            for _, x in ipairs(aFaire) do
                local nom, fn = x[1], x[2]
                local bon, src = ordinaire(fn, nom)
                if not bon then
                    ecarter("commande · " .. nom, src)
                else
                    if S.cmdPosees[nom] == fn and not M.CommandesSurveillees[nom] then
                        M.CommandesSurveillees[nom] = true
                        S.cmds[nom] = nil
                        M.NbCommandes = math.max(0, (M.NbCommandes or 0) - 1)
                    end
                    if M.CommandesSurveillees[nom] then
                        ecarter("commande · " .. nom, src .. "  (commande surveillée par son addon : laissée en place)")
                    else
                        local env = envelopperCommande(nom, fn)
                        liste[nom] = env
                        if S.cmdsPossibles == nil then
                            local relue = concommand.GetTable()
                            if not istable(relue) or relue[nom] ~= env then
                                liste[nom] = fn
                                S.cmdsPossibles = false
                                return
                            end
                            S.cmdsPossibles, S.cmdTable = true, liste
                        end
                        S.cmds[nom] = { fn = fn, env = env }
                        S.cmdPosees[nom] = fn
                        S.enveloppes[env] = true
                        M.NbCommandes = (M.NbCommandes or 0) + 1
                    end
                end
            end
        end)
        if not ok then S.cmdsPossibles = false M.ErreurCommandes = tostring(err) end
        if S.cmdsPossibles == false then M.CommandesNon = true end
    end
    M.NbHooks = (M.NbHooks or 0) + n
    -- ce que ce balayage a coûté (hors du tout premier, fait au lancement) : la veille le compte comme son propre travail
    local duree = SysTime() - debutBalayage
    M.BalayageDernier = (M.BalayageDernier or 0) + duree
    if duree > (M.BalayageMax or 0) then M.BalayageMax = duree end
    return n
end

-- complet = true : en plus, quelques fonctions du jeu sont remplacées le temps de la mesure (voir BLOQUANTES_*)
-- minuteurs = true (serveur, veille « complet ») : timer.Create et timer.Simple sont remplacées le temps de la mesure,
-- pour chronométrer les minuteurs créés À PARTIR de ce moment (ceux qui existent déjà ne peuvent pas être atteints).
-- Rangés par fichier et ligne de leur fonction, pas par nom : les noms sont souvent uniques par joueur ou par entité.
function M.Demarrer(complet, minuteurs)
    if M.Actif then return false end
    M.Stats, M.Recus, M.Ecartes, M.NbEcartes, M.NbHooks = {}, {}, {}, 0, 0
    prof = 0
    M.Actif = true
    S.hooks, S.gm, S.recepteurs, S.enveloppes, S.fonctions, S.entites, S.nbEntites = {}, {}, {}, {}, {}, faible(), 0
    S.vus = faible()
    S.posees = {}
    S.cmds, S.cmdPosees, S.cmdsPossibles, S.cmdTable = {}, {}, nil, nil
    M.NbCommandes, M.CommandesNon, M.ErreurCommandes = 0, nil, nil
    generation = generation + 1
    luaPas, appelsPas, nLents, luaTotal = 0, 0, 0, 0
    evenements, nEv, numPas = {}, 0, 0

    -- 1. hooks, messages réseau reçus et commandes de console (avec ULib : chaque hook est remis à SA priorité)
    M.Balayer()
    M.BalayageDernier, M.BalayageMax = nil, 0

    -- 2. fonctions du mode de jeu
    -- 1.2.0 : sur le serveur, TOUTES les fonctions du mode de jeu (DarkRP répond dans les siennes aux apparitions, aux
    -- morts, aux départs, aux changements de métier : sans cela leur temps passait pour « hors de ce que l'outil
    -- mesure »). Chez le joueur, toujours la liste des fonctions appelées à chaque image.
    local gm = GAMEMODE or GM
    if istable(gm) then
        local noms = M.EVENEMENTS
        if SERVER then
            -- les fonctions rangées dans la table du mode de jeu (l'héritage du jeu les y recopie), plus la liste
            -- habituelle, lue à travers l'héritage quel qu'il soit
            local vus = {}
            noms = {}
            for k, v in pairs(gm) do if isstring(k) and isfunction(v) then vus[k] = true noms[#noms + 1] = k end end
            for _, k in ipairs(M.EVENEMENTS) do if not vus[k] then vus[k] = true noms[#noms + 1] = k end end
        end
        for _, evenement in ipairs(noms) do
            local fn = gm[evenement]
            if isfunction(fn) and not S.gm[evenement] then
                local bon, src = ordinaire(fn)
                if bon then
                    local env = envelopper(statEv("mode de jeu · " .. evenement, fn, evenement), fn)
                    S.gm[evenement] = { env = env, brut = rawget(gm, evenement) }
                    rawset(gm, evenement, env)
                else
                    ecarter("mode de jeu · " .. evenement, src)
                end
            end
        end
    end
    S.gmTable = gm

    -- 3. option « complet » : fonctions bloquantes
    if complet then
        for _, f in ipairs(SERVER and BLOQUANTES_SV or BLOQUANTES_CL) do
            local t = f[1] == "_G" and _G or _G[f[1]]
            if istable(t) and isfunction(t[f[2]]) then
                local origine = t[f[2]]
                local env = envelopperBloquante((f[1] == "_G" and "" or (f[1] .. ".")) .. f[2], origine)
                S.fonctions[#S.fonctions + 1] = { t, f[2], origine, env }
                t[f[2]] = env
            end
        end
    end

    if minuteurs and SERVER then
        local creer, simple = timer.Create, timer.Simple
        local function env(fn, nom)
            if not M.Actif or not isfunction(fn) then return fn end
            local bon, src = ordinaire(fn, nom)
            if not bon or string.find(src, "/lp_mesure/", 1, true) then return fn end
            return envelopperMinuteur("minuteur · " .. src, fn)
        end
        local nCreer = function(nom, delai, repetitions, fn, ...) return creer(nom, delai, repetitions, env(fn, tostring(nom)), ...) end
        local nSimple = function(delai, fn, ...) return simple(delai, env(fn), ...) end
        timer.Create, timer.Simple = nCreer, nSimple
        S.minuteurs = { creer, simple, nCreer, nSimple }
    end

    -- 4. entités et armes en Lua déjà présentes ; les nouvelles au fil de la mesure
    for _, e in ipairs(ents.GetAll()) do M.EnvelopperEntite(e) end
    hook.Add("OnEntityCreated", "LPMesure.Entites", function(e)
        timer.Simple(0, function() if M.Actif then M.EnvelopperEntite(e) end end)
    end)
    timer.Create("LPMesure.Balayage", 5, 0, function() if M.Actif then M.Balayer() end end)
    return M.NbHooks
end

-- Dès que M.Actif est faux, toutes les enveloppes laissent passer les appels sans rien mesurer : même si une étape de
-- la remise en place échouait, le jeu continuerait de tourner normalement. Chaque étape est donc tentée à part.
function M.Arreter()
    if not M.Actif then return M.Stats end
    M.Actif = false
    M.ErreurArret = nil
    local function etape(f)
        local ok, err = pcall(f)
        if not ok then M.ErreurArret = tostring(err) end
    end
    etape(function() timer.Remove("LPMesure.Balayage") end)
    etape(function() hook.Remove("OnEntityCreated", "LPMesure.Entites") end)

    -- hooks : l'original n'est remis que si notre enveloppe est encore en place (le hook a pu être retiré ou remplacé)
    etape(function()
        local actuels = hook.GetTable()
        for env, h in pairs(S.hooks) do
            local liste = actuels[h.evenement]
            if liste and liste[h.id] == env then hook.Add(h.evenement, h.id, h.fn, h.priorite) end
        end
    end)
    S.hooks = {}
    etape(function()
        local gm = S.gmTable
        if istable(gm) then
            for evenement, g in pairs(S.gm) do
                if rawget(gm, evenement) == g.env then rawset(gm, evenement, g.brut) end
            end
        end
    end)
    S.gm = {}
    etape(function()
        if istable(net.Receivers) then
            for nom, r in pairs(S.recepteurs) do
                if net.Receivers[nom] == r.env then net.Receivers[nom] = r.fn end
            end
        end
    end)
    -- commandes de console : l'original n'est remis que si notre enveloppe est encore en place
    etape(function()
        local liste = S.cmdTable
        if istable(liste) then
            for nom, c in pairs(S.cmds) do
                if liste[nom] == c.env then liste[nom] = c.fn end
            end
        end
    end)
    S.cmds, S.cmdTable = {}, nil
    S.recepteurs, S.enveloppes = {}, {}
    etape(function()
        for _, f in ipairs(S.fonctions) do
            if f[1][f[2]] == f[4] then f[1][f[2]] = f[3] end
        end
    end)
    S.fonctions = {}
    etape(function()
        for tab, liste in pairs(S.entites) do
            for _, x in ipairs(liste) do
                if rawget(tab, x[1]) == x[2] then rawset(tab, x[1], x[3]) end
            end
        end
    end)
    S.vus = faible()
    M.NbEntitesLua = S.nbEntites
    S.entites = faible()
    etape(function()
        local m = S.minuteurs
        if m then
            if timer.Create == m[3] then timer.Create = m[1] end
            if timer.Simple == m[4] then timer.Simple = m[2] end
        end
    end)
    S.minuteurs = nil
    seuilLent = math.huge
    return M.Stats
end

-- classement : les n statistiques les plus coûteuses (temps propre), sous forme de lignes simples
function M.Classement(n, filtre)
    local t = {}
    for cle, s in pairs(M.Stats) do
        if s[1] > 0 and (not filtre or filtre(cle)) then t[#t + 1] = { cle, s[1], s[2] * 1000, s[3] * 1000, s[4] * 1000, s[5] } end
    end
    table.sort(t, function(a, b) return a[3] > b[3] end)
    local total = 0
    for _, x in ipairs(t) do total = total + x[3] end
    for i = #t, (n or 40) + 1, -1 do t[i] = nil end
    return t, total
end

-- ce qui n'a pas été chronométré (code protégé ou sans fichier) : lignes « libellé — source »
function M.ListeEcartes(max)
    local t = {}
    for cle, src in pairs(M.Ecartes or {}) do t[#t + 1] = cle .. "  —  " .. tostring(src) end
    table.sort(t)
    for i = #t, (max or 40) + 1, -1 do t[i] = nil end
    return t, M.NbEcartes or 0
end

