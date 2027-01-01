-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_chat.lua
--[[-------------------------------------------------------------------------
    LP HUD : salon textuel (remplace le chat par défaut)

    - Fermé : seulement le texte des derniers messages (ombre légère, aucun
      cadre), qui s'efface après Chat.Duree secondes.
    - Ouvert : carte « Discussion » ajustée au contenu (hauteur maximale puis
      molette), onglets Tout / Local / Global / Équipe / MP / Staff, séparateurs fins, barre de saisie
      (pastille Local / Global / Équipe : Tab ou clic ; historique : Haut / Bas ; bouton d'envoi).
    - Reçoit tout : chat.AddText, chat.AddNonParsedText (DarkRP, ULX…) et les
      messages du moteur (ChatText : connexions, serveur…).
    - Compatibilité : StartChat / FinishChat / ChatTextChanged appelés,
      chat.GetChatBoxPos / GetChatBoxSize renvoient la position du salon.
    Noms : vrais noms RP dans le chat (lp_reconnaissance : ChatAnonyme = false).
    2.3.16 (10/12) : suggestions de commandes en tapant « / » ou « ! » (cl_chat_commandes.lua) ; F1 ouvre le chat sur « / ».
    2.3.2 (03/11) : canal Local remis (Local / Global / Équipe, ouverture en Local) ; grades de métier abrégés « Brig-C »,
    « Com-géné »… (Config.Chat.GradesAbreges).
    2.3.1 (03/11) : plus de canal Local : Global (par défaut) et Équipe ; onglets Global (tout) / Équipe.
    2.3.0 (03/11) : trois canaux d'envoi (pastille, Tab pour changer) : Local (autour de toi, /me…), Global (tout le
    serveur, /ooc de DarkRP), Équipe (/g : collègues de la même catégorie, groupchats.lua). Onglet Global ajouté.
    2.2.2 (29/10) : messages des joueurs « Grade | Grade de métier | Nom : texte » en texte simple (sans encadré) :
    grade staff (sinon VIP / VIP+), grade police / pompier, nom coloré par catégorie (Config.Chat). Utilisé aussi par le TAB.
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local C   = cfg.Couleurs
local S   = H.S
local floor, max, min = math.floor, math.max, math.min

H.Chat = H.Chat or {}
local Chat = H.Chat
local O = H.ChatOptions
local CC = cfg.Chat or {}

local P, L = {}, {}
local function polices()
    P.Texte = H.Police("ChatTexte", 600, 14)
    P.Gras  = H.Police("ChatGras", 700, 14)
    P.Titre = H.Police("ChatTitre", 700, 13)
    P.Onglet= H.Police("ChatOnglet", 600, 12)
    P.Mode  = H.Police("ChatMode", 700, 12)
    P.Petit = H.Police("ChatPetit", 600, 12)
    P.Info  = H.Police("ChatInfo", 500, 13)
    P.Action = H.Police("ChatAction", 600, 17)
    surface.SetFont(P.Petit)
    L.Heure = surface.GetTextSize("00:00") + S(12)
    L.Secondes = surface.GetTextSize("00:00:00") + S(12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
    for _, m in ipairs(Chat.messages or {}) do m.cache = nil end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.Chat", polices)

Chat.messages = Chat.messages or {}
local messages = Chat.messages
local BLANC = { 243, 239, 227 }
local GRIS  = { 155, 164, 185 }

---------------------------------------------------------------- géométrie
local function geo()
    local w = S(CC.Largeur or 500)
    local x = S(28)
    local marge = CC.MargeBas or 100
    if cfg.Capsule.Style == "minimap" then
        -- Laisser la place aux barres, à l'identité et au guidage GPS.
        local carte = H.MinimapAffichee() and (cfg.Minimap.Hauteur or 200) or 65
        marge = math.max(marge, (cfg.Minimap.Marge or 40) + carte + 80)
    end
    local bas = ScrH() - S(marge)
    return x, bas, w
end

local function hauteurFixe()
    return S(14) + S(36) + S(10) + S(42) + S(12)
end

local function cadreOuvert()
    local x, bas, w = geo()
    local px, py, largeur, hauteur, fixe = H.Disposition.CadreChat(x, bas, w,
        hauteurFixe() + S(CC.HauteurMax or 300))
    -- Garder les onglets et la saisie accessibles même si le HUD est très réduit.
    largeur = min(ScrW(), max(S(380), largeur))
    local basCadre = py + hauteur
    hauteur = min(ScrH(), max(hauteurFixe() + S(60), hauteur))
    return math.Clamp(px, 0, ScrW()-largeur), math.Clamp(basCadre, hauteur, ScrH()), largeur, hauteur, fixe
end

---------------------------------------------------------------- ajout d'un message
local function nomChat(ply)
    if LPConn and LPConn.Config and LPConn.Config.ChatAnonyme then return H.NomVisible(ply) end
    return ply:Nick()
end

local function enregistrer(runs, genre)
    local message = { runs = runs, t = RealTime(), heure = os.date("%H:%M:%S"), genre = genre }
    table.insert(messages, message)
    while #messages > (CC.Historique or 200) do table.remove(messages, 1) end
    return message
end

-- DarkRP livre le /me sous la forme « Nom RP action », sans identifiant.
-- Privilégier le nom complet si deux noms partagent le même début.
local function auteurAction(texte)
    local auteur, nom
    for _, pl in ipairs(player.GetAll()) do
        local n = pl:Nick()
        if n ~= "" and texte:sub(1, #n + 1) == n .. " " then
            if not nom or #n > #nom then
                auteur, nom = pl, n
            elseif n == nom then
                auteur = nil
            end
        end
    end
    return auteur, nom
end

local actions = {}
local fondAction, lilas = { 12, 17, 33 }, { 224, 211, 250 }
local dureeAction = 4
local function hauteurAction(action)
    return #action.lignes * (L.Action + S(2)) + S(14)
end
function Chat.PlaceAction(pl)
    local action = actions[pl]
    if not action then return 0 end
    local age = RealTime() - action.debut
    local t = math.Clamp(min(age / 0.16, (dureeAction - age) / 0.25), 0, 1)
    return S(36) + max(0, hauteurAction(action) + S(6) - S(36)) * t * (2 - t)
end
local function afficherAction(texte)
    local pl, nom = auteurAction(texte)
    if not pl then return end
    local corps = texte:sub(#nom + 2)
    if LPConn and LPConn.Config.ChatAnonyme then corps = LPConn.Anonymiser(corps) end
    local lignes = H.Lignes(corps, P.Action, S(320), 3)
    if #lignes == 0 then return end
    local largeur = 0
    for _, ligne in ipairs(lignes) do largeur = max(largeur, H.Largeur(ligne, P.Action)) end
    actions[pl] = { debut = RealTime(), lignes = lignes, largeur = largeur + S(28) }
end

local function dessinerAction(pl, action, age, moi, camera)
    if not H.JoueurVisible(pl) or pl:IsDormant() or pl:GetNoDraw() then return end
    if pl == moi and not moi:ShouldDrawLocalPlayer() then return end
    local portee = GAMEMODE.Config.meDistance or 250
    local tete = pl:EyePos()
    local distance = moi:EyePos():DistToSqr(tete)
    if distance >= portee * portee then return end
    local pos = (tete + Vector(0, 0, 12)):ToScreen()
    if not pos.visible then return end
    if util.TraceLine({ start = camera, endpos = tete, filter = { moi, pl }, mask = MASK_VISIBLE }).Hit then return end

    local entree = min(1, age / 0.22)
    local alpha = min(entree, (dureeAction - age) / 0.55, (1 - distance / (portee * portee)) * 4)
    alpha = alpha * alpha * (3 - 2 * alpha)
    local pas = L.Action + S(2)
    local h = hauteurAction(action)
    local x = floor(pos.x)
    local y = floor(pos.y - h + S(6) * (1 - entree)^2)
    H.Boite(x - floor(action.largeur / 2), y, action.largeur, h, S(10), fondAction, 178 * alpha)
    for i, ligne in ipairs(action.lignes) do
        H.Texte(ligne, P.Action, x, y + S(8) + (i - 1) * pas, lilas, 255 * alpha, 1)
    end
end

hook.Add("HUDPaint", "LPHud.ActionsRP", function()
    if not next(actions) then return end
    local maintenant, moi, camera = RealTime(), LocalPlayer(), EyePos()
    for pl, action in pairs(actions) do
        local age = maintenant - action.debut
        if age >= dureeAction or not IsValid(pl) or not pl:Alive() then
            actions[pl] = nil
        elseif IsValid(moi) then
            dessinerAction(pl, action, age, moi, camera)
        end
    end
end)

-- arguments façon chat.AddText : couleurs, textes, joueurs, entités…
local function ajouter(...)
    local args = { ... }
    local runs = {}
    local col = BLANC
    for _, v in ipairs(args) do
        if istable(v) and v.r and v.g and v.b then
            col = { v.r, v.g, v.b }
        elseif isentity(v) and IsValid(v) and v:IsPlayer() then
            local tc = team.GetColor(v:Team()) or Color(255, 255, 255)
            runs[#runs + 1] = { t = nomChat(v), c = { tc.r, tc.g, tc.b }, gras = true }
        elseif v ~= nil then
            local t = tostring(v)
            if t ~= "" then runs[#runs + 1] = { t = t, c = col } end
        end
    end
    if #runs == 0 then return end

    -- message de joueur DarkRP : (couleur, préfixe, couleur, ": texte")
    local genre = "systeme"
    if #args == 4 and isstring(args[2]) and isstring(args[4]) and string.sub(args[4], 1, 2) == ": " then
        genre = "local"
        runs[1].gras = true
        if runs[2] then runs[2].corps = true end
        local pre = string.upper(args[2])
        if string.find(pre, "%(GROUP") or string.find(pre, "%(ÉQUIPE") or string.find(pre, "%(TEAM") then genre = "equipe" end
    end
    -- /me de DarkRP : (couleur, "Nom action") → onglet Local, nom en couleur, action en italique douce
    if #args == 2 and isstring(args[2]) then
        local pl, n = auteurAction(args[2])
        if pl then
            genre = "local"
            runs = { { t = "* ", c = GRIS, gras = true }, { t = n, c = Chat.CouleurNom and Chat.CouleurNom(pl) or BLANC, gras = true },
                     { t = string.sub(args[2], #n + 1), c = { 196, 182, 230 }, corps = true } }
        end
    end
    for _, r in ipairs(runs) do if r.gras then r.police = P.Gras end end

    enregistrer(runs, genre)
end
Chat.Ajouter = ajouter

---------------------------------------------------------------- grades et couleurs (2.2.2) — aussi lus par le TAB
local cacheHex = {}
local function couleurHex(h)
    if not h then return nil end
    local c = cacheHex[h]
    if c == nil then
        local x = tostring(h):gsub("#", "")
        local r, g, b = tonumber(x:sub(1, 2), 16), tonumber(x:sub(3, 4), 16), tonumber(x:sub(5, 6), 16)
        c = (#x == 6 and r and g and b) and { r, g, b } or false
        cacheHex[h] = c
    end
    return c or nil
end
Chat.CouleurHex = couleurHex
local function lisible(c)
    if not CC.NomsLisibles then return c end
    local lum = 0.299 * c[1] + 0.587 * c[2] + 0.114 * c[3]
    if lum >= 165 then return c end
    return H.Melange(c, C.Texte, (165 - lum) / (240 - lum))
end

-- grade du staff, sinon VIP / VIP+ → texte, couleur | nil
function Chat.GradeStaff(ply)
    local g = (CC.GradesStaff or {})[ply:GetUserGroup()]
    if g then return g[1], couleurHex(g[2]) end
    local niv = ply:GetNW2Int("LP_VIP_Niveau", 0)
    if niv == 0 and ply:GetNW2Bool("LP_VIP", false) then niv = 1 end      -- lp_personnages < 5.2.3 : VIP sans niveau
    local v = (CC.GradesVIP or {})[niv]
    if v then return v[1], couleurHex(v[2]) end
end
-- grade de métier (police / RAID, pompiers) → texte, couleur | nil
function Chat.GradeMetier(ply)
    -- 2.3.2 : abréviation maison (Config.Chat.GradesAbreges, par nom complet du grade), sinon nom complet
    local abr = CC.GradeMetierAbrege and CC.GradesAbreges or {}
    if LPPolice and LPPolice.InfoMetier and LPPolice.InfoMetier(ply) then
        local n = ply:GetNW2String("LPPol_Grade", "")
        if n == "" then return nil end
        return abr[n] or n, couleurHex(CC.CouleurGradePolice)
    end
    if LPPompiers and LPPompiers.EstPompier and LPPompiers.EstPompier(ply) then
        local n = ply:GetNW2String("LPPom_Grade", "")
        if n == "" then return nil end
        return abr[n] or n, couleurHex(CC.CouleurGradePompier)
    end
end
-- couleur exacte de la catégorie du métier (nil si la catégorie n'en a pas)
function Chat.CouleurCategorie(ply)
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job and couleurHex((CC.CouleursNoms or {})[job.category]) or nil
end
function Chat.CouleurNom(ply)
    local c = Chat.CouleurCategorie(ply)
    if not c then
        local tc = team.GetColor(ply:Team()) or Color(255, 255, 255)
        c = { tc.r, tc.g, tc.b }
    end
    return lisible(c)
end

-- mentions DarkRP (langue du serveur) → { mention en minuscules, canal, texte affiché }
local canaux
function Chat.Canaux()
    if canaux then return canaux end
    local function ph(k, def) local ok, v = pcall(function() return DarkRP and DarkRP.getPhrase and DarkRP.getPhrase(k) end) return (ok and isstring(v) and v ~= "") and v or def end
    canaux = {
        { string.lower("(" .. ph("ooc", "OOC") .. ")"), "global", "[Global]" },
        { string.lower(ph("group", "(group)")), "equipe", "[Équipe]" },
        { string.lower("(" .. ph("whisper", "whisper") .. ")"), "local", "[Chuchote]" },
        { string.lower("(" .. ph("yell", "yell") .. ")"), "local", "[Crie]" },
    }
    return canaux
end

-- DarkRP : hook.Call("OnPlayerChat", GM, ply, texte, false, mort, prefixe, col1, col2)
hook.Add("OnPlayerChat", "LPHud.ChatGrades", function(ply, texte, _, _, prefixe, col1, col2)
    if not IsValid(ply) or not ply:IsPlayer() or not isstring(prefixe) or prefixe == "" then return end
    if LPConn and LPConn.Config and LPConn.Config.ChatAnonyme and LPConn.Anonymiser then prefixe = LPConn.Anonymiser(prefixe) end
    local sep = CC.Separateur or " | "
    local runs, console = {}, ""
    local gs, cs = Chat.GradeStaff(ply)
    if gs and cs then runs[#runs + 1] = { t = gs .. sep, c = lisible(cs), police = P.Gras } console = console .. gs .. sep end
    local gm, cm = Chat.GradeMetier(ply)
    if gm and cm then runs[#runs + 1] = { t = gm .. sep, c = lisible(cm), police = P.Gras } console = console .. gm .. sep end
    -- préfixe DarkRP : « Nom », « (OOC) Nom »… → canal (onglet) + mention en français, nom en couleur
    local nom = ply:Nick()
    local debut = (nom ~= "" and #prefixe >= #nom and string.sub(prefixe, -#nom) == nom) and string.sub(prefixe, 1, #prefixe - #nom) or nil
    local genre, mention = "local", nil
    if debut and debut ~= "" then
        local d = string.lower(string.Trim(debut))
        for _, c in ipairs(Chat.Canaux()) do
            if d == c[1] then genre, mention = c[2], c[3] break end
        end
        local m = mention or string.Trim(debut)
        if m ~= "" then table.insert(runs, 1, { t = m .. " ", c = (genre == "global" and C.Accent) or (genre == "equipe" and C.Armure) or GRIS, police = P.Gras }) end
    end
    runs[#runs + 1] = { t = (debut and nom or prefixe) .. " : ", c = Chat.CouleurNom(ply), police = P.Gras }
    runs[#runs + 1] = { t = texte, c = col2 and { col2.r, col2.g, col2.b } or BLANC,
        corps = true, teinte = O.Teinte(ply) }
    enregistrer(runs, genre)
    MsgC(color_white, console .. prefixe .. ": " .. texte .. "\n")   -- console (le chat d'origine n'est plus appelé)
    return true
end)

local function brancher()
    if chat.LPHudBranche then return end
    chat.LPHudBranche = true
    -- DarkRP joue lui-même le son après OnPlayerChat, même si le hook renvoie true.
    local son = chat.PlaySound
    chat.PlaySound = function(...)
        if H.ChatOptions.son then return son(...) end
    end
    local origAdd, origNP = chat.AddText, chat.AddNonParsedText
    chat.AddText = function(...) Chat.Ajouter(...) return origAdd(...) end
    if origNP then chat.AddNonParsedText = function(...) Chat.Ajouter(...) return origNP(...) end end
    chat.GetChatBoxPos = function()
        if IsValid(Chat.panneau) then return Chat.panneau:GetPos() end
        local x, bas, _, h = cadreOuvert()
        return x, bas - h
    end
    chat.GetChatBoxSize = function()
        if IsValid(Chat.panneau) then return Chat.panneau:GetSize() end
        local _, _, w, h = cadreOuvert()
        return w, h
    end
end
brancher()

-- Les deux paquets peuvent arriver dans les deux ordres. Seule la ligne
-- de départ du moteur est affichée, avec sa langue et son heure d'origine.
local expulsions = {}
local function associerExpulsion(info)
    local maintenant = RealTime()
    for i = #expulsions, 1, -1 do
        if maintenant - expulsions[i].t > 5 then table.remove(expulsions, i) end
    end
    for i, autre in ipairs(expulsions) do
        local ligne = info.message and info or autre
        local avis = info.complet and info or autre
        if ligne.message and avis.complet and (avis.nom == "" or ligne.debut:find(avis.nom, 1, true)) then
            -- Le dernier caractère UTF-8 peut avoir été coupé par le moteur.
            local extrait = ligne.extrait:gsub("�+$", "")
            if avis.complet:sub(1, #extrait) == extrait then
                ligne.message.runs[1].t = ligne.debut .. avis.complet .. ligne.fin
                ligne.message.cache = nil
                table.remove(expulsions, i)
                return
            end
        end
    end
    info.t = maintenant
    if #expulsions >= 32 then table.remove(expulsions, 1) end
    expulsions[#expulsions + 1] = info
end

net.Receive("LPHud.MotifExpulsion", function()
    if CC.ConnexionsMasquees then return end
    associerExpulsion({ nom = net.ReadString(), complet = net.ReadString() })
end)

-- messages du moteur (connexions, serveur…) ; « darkrp » arrive ensuite par chat.AddNonParsedText
hook.Add("ChatText", "LPHud.Chat", function(_, _, texte, genre)
    if genre == "darkrp" then return afficherAction(texte) end
    if genre == "joinleave" then
        if CC.ConnexionsMasquees then return true end
        local debut, extrait, fin = texte:match("^(.*%()(Kicked by .+)(%)[%s]*)$")
        if debut then
            local message = enregistrer({ { t = texte, c = GRIS } }, "systeme")
            associerExpulsion({ message = message, debut = debut, extrait = extrait, fin = fin })
            return
        end
    end
    ajouter(Color(GRIS[1], GRIS[2], GRIS[3]), texte)
end)

hook.Add("HUDShouldDraw", "LPHud.Chat", function(nom) if nom == "CHudChat" then return false end end)

---------------------------------------------------------------- mise en lignes (retour à la ligne entre segments)
local UTF8 = "[%z\1-\127\194-\244][\128-\191]*"
local function largeur(t, police) surface.SetFont(police) return (surface.GetTextSize(t)) end

local function decouper(m, maxW)
    if m.cache and m.cacheW == maxW then return m.cache end
    local lignes, ligne, x = {}, {}, 0
    local largeurCache = maxW
    -- L'heure occupe une colonne fixe, y compris sur les retours à la ligne.
    if O.heure and m.heure then
        lignes.heure = O.secondes and m.heure or m.heure:sub(1, 5)
        lignes.retrait = O.secondes and L.Secondes or L.Heure
        maxW = max(S(60), maxW - lignes.retrait)
    end
    local function nouvelle() lignes[#lignes + 1] = ligne ligne, x = {}, 0 end
    local function texte(r)
        local pol = r.police or (m.genre == "systeme" and P.Info or P.Texte)
        local t = string.gsub(r.t, "[\r\n\t]", " ")
        if t:match("^%s+$") then
            ligne[#ligne + 1] = { t = t, c = r.c, x = x, p = pol }
            x = x + largeur(t, pol)
            return
        end
        for mot in string.gmatch(t, "%s*%S+%s*") do
            local w = largeur(mot, pol)
            if x > 0 and x + w > maxW then
                nouvelle()
                ligne.espace = mot:match("^%s*")
                mot = string.gsub(mot, "^%s+", "")
                w = largeur(mot, pol)
            end
            if w > maxW then
                local morceau = ""
                for ch in string.gmatch(mot, UTF8) do
                    local essai = morceau .. ch
                    if x + largeur(essai, pol) > maxW and morceau ~= "" then
                        ligne[#ligne + 1] = { t = morceau, c = r.c, x = x, p = pol }
                        nouvelle()
                        morceau = ch
                    else morceau = essai end
                end
                if morceau ~= "" then
                    ligne[#ligne + 1] = { t = morceau, c = r.c, x = x, p = pol }
                    x = x + largeur(morceau, pol)
                end
            else
                ligne[#ligne + 1] = { t = mot, c = r.c, x = x, p = pol }
                x = x + w
            end
        end
    end
    for _, r in ipairs(O.Segments(m)) do
        if r.mat then
            local taille = L.Texte
            if x + taille > maxW then nouvelle() end
            ligne[#ligne + 1] = { mat = r.mat, t = r.t, x = x }
            x = x + taille + S(2)
        else
            texte(r)
        end
    end
    if #ligne > 0 then nouvelle() end
    if lignes.heure and lignes[1] then
        table.insert(lignes[1], 1, { t = lignes.heure, c = GRIS, x = -lignes.retrait, p = P.Petit })
    end
    m.cache, m.cacheW = lignes, largeurCache
    return lignes
end

local function dessinerLignes(lignes, x, y, a, hl, ombre, premiere)
    x = x + (lignes.retrait or 0)
    premiere = premiere or 1
    for i = premiere, #lignes do
        local l = lignes[i]
        local ly = floor(y + (i - premiere) * hl)
        local sel = lignes.selection
        if not ombre and IsValid(sel) then
            local rang = sel.rangs[i]
            local debut, fin = min(sel.a, sel.b), max(sel.a, sel.b)
            local gauche = rang[debut - rang.debut + 1] or rang[1]
            local droite = rang[fin - rang.debut + 1] or rang[#rang]
            if debut < rang.fin and fin > rang.debut and droite > gauche then
                H.Rect(x + gauche, ly, droite - gauche, L.Texte, { 49, 79, 125 })
            end
        end
        for _, p in ipairs(l) do
            if p.mat then
                O.Image(p.mat, floor(x + p.x), ly, L.Texte, a)
            else
                surface.SetFont(p.p)
                local ty = ly + floor((L.Texte - (p.p == P.Petit and L.Petit or p.p == P.Info and L.Info or L.Texte)) / 2)
                if ombre then
                    surface.SetTextColor(0, 0, 0, a * 0.75)
                    surface.SetTextPos(floor(x + p.x) + 1, ty + 1)
                    surface.DrawText(p.t)
                end
                surface.SetTextColor(p.c[1], p.c[2], p.c[3], a)
                surface.SetTextPos(floor(x + p.x), ty)
                surface.DrawText(p.t)
            end
        end
    end
end

local prive, nonLus = {}, 0
local violet = { 196, 167, 255 }
local function staff()
    return LPMod and LPMod.EstStaff and LPMod.EstStaff(LocalPlayer()) or false
end

---------------------------------------------------------------- chat fermé : texte seul
hook.Add("HUDPaint", "LPHud.Chat", function()
    if Chat.panneau and IsValid(Chat.panneau) then return end
    local D = H.Disposition
    if not O.hud and not D.Edition() then return end
    -- Lire les deux historiques du plus récent au plus ancien sans publier le privé.
    local i, j = #messages, (#prive > 0 and staff()) and #prive or 0
    if i == 0 and j == 0 and not D.Edition() then return end
    local x0, bas, w0 = geo()
    local maintenant = RealTime()
    local duree = CC.Duree or 10
    local pad = S(16)
    local hl = L.Texte + S(4)
    local y = bas
    if not D.Edition() and (i == 0 or maintenant - messages[i].t > duree + 1)
        and (j == 0 or maintenant - prive[j].t > duree + 1) then return end
    local ecart = S(6)
    local largeurChat, hauteur, hauteurChoisie = D.DimensionsChat(w0, hauteurFixe() + S(CC.HauteurMax or 300))
    local haut = y - hauteur
    D.Debut("chat", x0, haut, largeurChat, hauteur)
    if not hauteurChoisie and not D.Deplace("chat") then y = y - S(78) end
    if not hauteurChoisie then haut = max(haut, y - (CC.MessagesMax or 7) * (hl + ecart)) end
    local n = 0
    while i > 0 or j > 0 do
        local m
        if j > 0 and (i == 0 or prive[j].t >= messages[i].t) then
            m, j = prive[j].hud, j - 1
        else
            m, i = messages[i], i - 1
        end
        local age = maintenant - m.t
        if age > duree + 1 then break end
        local disponibles = floor((y - haut - ecart) / hl)
        if disponibles < 1 then break end
        n = n + 1
        local lignes = decouper(m, largeurChat - pad * 2)
        local a = 255 * math.Clamp(duree + 1 - age, 0, 1) * math.Clamp(age * 8, 0, 1)
        -- Garder les dernières lignes du message le plus récent s’il dépasse à lui seul.
        if #lignes > disponibles and n > 1 then break end
        local compte = min(#lignes, disponibles)
        y = y - compte * hl - ecart
        dessinerLignes(lignes, x0 + pad, y, a, hl, true, #lignes - compte + 1)
    end
    if n == 0 and D.Edition() then
        H.Texte("Messages du chat", P.Texte, x0 + pad, y - hl, C.Texte)
    end
    D.Fin()
end)

---------------------------------------------------------------- chat ouvert
local envoyes, indexHist = {}, 0
net.Receive("LPHud.ChatStaff", function()
    if not staff() then return end
    local nom, groupe, texte = net.ReadString(), net.ReadString(), net.ReadString()
    local grade = (CC.GradesStaff or {})[groupe]
    local runs = {
        { t = (grade and grade[1] or "Staff") .. "  ·  ", c = violet, police = P.Gras },
        { t = nom .. " : ", c = C.Texte, police = P.Gras },
        { t = texte, c = BLANC, corps = true },
    }
    local t = RealTime()
    local hud = { t = t, genre = "staff", runs = {
        { t = "[Staff]  ", c = violet, police = P.Gras }, runs[1], runs[2], runs[3]
    } }
    prive[#prive + 1] = { runs = runs, genre = "staff", t = t, hud = hud, heure = os.date("%H:%M:%S") }
    if #prive > (CC.Historique or 200) then table.remove(prive, 1) end
    if not IsValid(Chat.panneau) or Chat.mode ~= "staff" or Chat.defil > 0 then
        nonLus = nonLus + 1
    end
    if O.son then chat.PlaySound() end
end)
function Chat.ActualiserStaff()
    for _, m in ipairs(prive) do m.cache, m.hud.cache = nil, nil end
end
hook.Add("LPHud_Echelle", "LPHud.ChatStaff", Chat.ActualiserStaff)
hook.Add("Think", "LPHud.ChatStaff", function()
    if #prive == 0 and Chat.onglet ~= "staff" then return end
    if staff() then return end
    prive, nonLus = {}, 0
    if Chat.onglet == "staff" then
        Chat.onglet = "tout"
        if IsValid(Chat.panneau) then Chat.Fermer() end
    end
end)
-- 2.3.2 : canal Local remis (demande du 03/11) : onglets Tout / Local / Global / Équipe
local ONGLETS = { { "tout", "Tout" }, { "local", "Local" }, { "global", "Global" }, { "equipe", "Équipe" }, { "mp", "MP" }, { "staff", "Staff" } }
-- canaux d'envoi : id, libellé de la pastille, texte d'aide, couleur
local MODES = {
    { "local",  "Local",  "Écrire à proximité…",         function() return C.Actif end },
    { "global", "Global", "Écrire à tout le serveur…",   function() return C.Accent end },
    { "equipe", "Équipe", "Écrire à ton équipe…",        function() return C.Armure end },
}
local modeStaff = { "staff", "Staff", "Message privé au staff…", function() return { 102, 69, 159 } end }
local modeMP = { "mp", "MP", "Message privé…", function() return C.Actif end }
local function modeDef()
    if Chat.mode == "mp" then return modeMP end
    if Chat.mode == "staff" then return modeStaff end
    for _, m in ipairs(MODES) do if m[1] == Chat.mode then return m end end
    return MODES[1]
end
local function choisirCanal(onglet)
    Chat.onglet = onglet
    Chat.mode = onglet == "tout" and "local" or onglet
    Chat.defil = 0
end
local function modeSuivant()
    if Chat.mode == "staff" or Chat.mode == "mp" then return end
    for i, m in ipairs(MODES) do if m[1] == Chat.mode then choisirCanal(MODES[i % #MODES + 1][1]) return end end
    choisirCanal("local")
end
Chat.onglet = Chat.onglet or "tout"

local aideCopie = "Glisser pour sélectionner · Ctrl+C ou clic droit pour copier"

-- Mesurer uniquement le message cliqué, avec les polices et retours du rendu.
local function reperes(lignes)
    local rangs, caracteres = {}, {}
    for i, ligne in ipairs(lignes) do
        if ligne.espace and ligne.espace ~= "" then caracteres[#caracteres + 1] = ligne.espace end
        local rang = { debut = #caracteres, 0 }
        for _, bloc in ipairs(ligne) do
            if bloc.x >= 0 then -- exclure la colonne de l'heure
                rang[#rang] = bloc.x
                if bloc.mat then
                    caracteres[#caracteres + 1] = bloc.t or ""
                    rang[#rang + 1] = bloc.x + L.Texte
                else
                    local prefixe = ""
                    for ch in bloc.t:gmatch(UTF8) do
                        caracteres[#caracteres + 1] = ch
                        prefixe = prefixe .. ch
                        rang[#rang + 1] = bloc.x + largeur(prefixe, bloc.p)
                    end
                end
            end
        end
        rang.fin = #caracteres
        rangs[i] = rang
    end
    return rangs, caracteres
end

local function position(rangs, x, y, hl)
    if y < 0 then return 0 end
    local rang = rangs[floor(y / hl) + 1]
    if not rang then return rangs[#rangs].fin end
    for i = 1, #rang - 1 do
        if x < (rang[i] + rang[i + 1]) / 2 then return rang.debut + i - 1 end
    end
    return rang.fin
end

local function copierMessage(parent, saisie, m, code, source, lignes, x, y, hl)
    if #lignes == 0 or (code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT) then return end
    local ancien = parent.extrait
    if code == MOUSE_RIGHT then
        if IsValid(ancien) and ancien == lignes.selection and ancien.a ~= ancien.b then
            ancien:Copier()
        else
            local morceaux = {}
            for _, r in ipairs(m.runs) do morceaux[#morceaux + 1] = r.t end
            SetClipboardText(table.concat(morceaux))
            H.Notifier("Message copié", 0, 2)
        end
        saisie:RequestFocus()
        return
    end
    if IsValid(ancien) then ancien:Remove() end

    -- Le panneau ne dessine rien et garde le clavier séparé du brouillon.
    local sel = vgui.Create("EditablePanel", source)
    sel:SetSize(1, 1)
    sel:SetMouseInputEnabled(false)
    sel:SetKeyboardInputEnabled(true)
    parent.extrait, lignes.selection = sel, sel
    local rangs, caracteres = reperes(lignes)
    sel.rangs = rangs
    local function curseur()
        local mx, my = source:CursorPos()
        return position(rangs, mx - x - (lignes.retrait or 0), my - y, hl)
    end
    sel.a = curseur()
    sel.b = sel.a
    sel.Think = function(self)
        self.b = curseur()
        if not input.IsMouseDown(MOUSE_LEFT) then self.Think = nil end
    end
    function sel:Copier()
        if self.a == self.b then return end
        SetClipboardText(table.concat(caracteres, "", min(self.a, self.b) + 1, max(self.a, self.b)))
        H.Notifier("Sélection copiée", 0, 2)
    end
    sel.OnKeyCodePressed = function(self, touche)
        if input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL) then
            if touche == KEY_C then self:Copier() end
            if touche == KEY_A then self.a, self.b = 0, #caracteres end
        elseif touche == KEY_ESCAPE or touche == KEY_ENTER or touche == KEY_PAD_ENTER then
            saisie:RequestFocus()
        end
    end
    sel.OnLoseFocus = function(self) self:Remove() end
    sel.OnRemove = function(self)
        if lignes.selection == self then lignes.selection = nil end
        if parent.extrait == self then parent.extrait = nil end
    end
    sel:RequestFocus()
end

local function visible(m)
    if Chat.onglet == "tout" then return true end
    return m.genre == Chat.onglet
end

function Chat.Fermer()
    if IsValid(Chat.panneau) then Chat.panneau:Remove() end
    Chat.panneau = nil
    hook.Run("FinishChat")
end

-- Les MP restent en mémoire côté client, hors du flux public et du rappel des commandes.
local fils, dernierMP = {}, nil
function Chat.ActualiserMP()
    for _, fil in pairs(fils) do
        for _, m in ipairs(fil.messages) do m.cache = nil end
    end
end
hook.Add("LPHud_Echelle", "LPHud.ChatMP", Chat.ActualiserMP)
local function mpNonLus()
    for _, fil in pairs(fils) do if fil.nonLus > 0 then return true end end
    return false
end

local function personnage(ply)
    return LPConn and LPConn.PersoID and LPConn.PersoID(ply) or 0
end

local persoMP
local function verifierPersonnageMP()
    local id = personnage(LocalPlayer())
    if persoMP == id then return end
    if persoMP and Chat.mode == "mp" and IsValid(Chat.panneau) then Chat.Fermer() end
    persoMP, fils, dernierMP = id, {}, nil
end
hook.Add("Think", "LPHud.PersonnageMP", verifierPersonnageMP)

local function contactMP(ply)
    return ply ~= LocalPlayer() and H.JoueurVisible(ply) and not ply:IsBot() and ply:SteamID() ~= "BOT"
        and personnage(ply) > 0
end

local function connuMP(ply)
    return contactMP(ply) and LPConn.Connait and LPConn.Connait(ply)
end

local function filMP(id, perso)
    if not fils[id] or fils[id].perso ~= perso then
        fils[id] = { perso = perso, messages = {}, nonLus = 0, date = 0, brouillon = "" }
    end
    return fils[id]
end

net.Receive("LPHud.MP", function()
    verifierPersonnageMP()
    local auteur, cible = net.ReadUInt(32), net.ReadUInt(32)
    local auteurID, cibleID, texte = net.ReadUInt(32), net.ReadUInt(32), net.ReadString()
    local moi = LocalPlayer():UserID()
    if auteur ~= moi and cible ~= moi then return end
    local sortant = auteur == moi
    local id = sortant and cible or auteur
    if persoMP ~= (sortant and auteurID or cibleID) then return end
    local contact, perso = Player(id), sortant and cibleID or auteurID
    if not contactMP(contact) or personnage(contact) ~= perso then return end
    local p = Chat.panneau
    if fils[id] and fils[id].perso ~= perso and IsValid(p) and Chat.mode == "mp" and p.destinataire == id then
        p:ChoisirMP(nil)
    end
    local fil = filMP(id, perso)
    fil.date = RealTime()
    -- Une présentation est unilatérale. Recevoir un MP ne révèle pas le nom de son auteur.
    fil.nom = connuMP(contact) and nomChat(contact) or "Inconnu"
    local nom = fil.nom
    local liste = fil.messages
    liste[#liste + 1] = {
        heure = os.date("%H:%M:%S"), genre = "mp", sortant = sortant,
        runs = {
            { t = (sortant and "Moi" or nom) .. "  ", c = sortant and C.Or or C.Armure, police = P.Gras },
            { t = texte, c = BLANC, corps = true }
        }
    }
    if #liste > (CC.Historique or 200) then table.remove(liste, 1) end
    local ouvert = IsValid(p) and Chat.mode == "mp"
    if ouvert and p.destinataire == id and Chat.defil == 0 then
        fil.nonLus = 0
    elseif not sortant then
        fil.nonLus = fil.nonLus + 1
        dernierMP = id
        if fil.nonLus == 1 then H.Notifier("Message privé de " .. nom .. " · Chat > MP", 0, 4) end
    end
    if ouvert and not p.destinataire then p:ContactsMP() end
end)

local function enLigne(id)
    if not id then return false end
    local ply = Player(id)
    return fils[id] and connuMP(ply) and ply:UserID() == id and fils[id].perso == personnage(ply)
end

local function statutMP(id)
    if enLigne(id) then return "En ligne  ·  #" .. id end
    if IsValid(Player(id)) then return "Lecture seule" end
    return "Hors ligne"
end

-- Le sélecteur occupe la zone des messages. Le fil réutilise le rendu du chat.
local function attacherMP(p, e, pad, haut, w)
    local liste = vgui.Create("DScrollPanel", p)
    liste:SetPos(pad, haut)
    liste:SetVisible(false)
    if H.StyliserListe then H.StyliserListe(liste) end
    local retour = vgui.Create("DButton", p)
    retour:SetText("")
    retour:SetPos(pad, haut)
    retour:SetSize(w-2*pad, S(32))
    retour:SetVisible(false)
    retour:SetTooltip("Changer de destinataire")
    retour.Paint = function(self, l, h)
        local fil = fils[p.destinataire]
        if not fil then return end
        H.Boite(0, 0, l, h, S(7), self:IsHovered() and C.Survol or C.Champ)
        H.Texte("‹  Joueurs", P.Mode, S(10), (h-L.Mode)/2, C.Or)
        H.Rect(S(83), S(7), 1, h-S(14), C.F4Bord)
        local statut = statutMP(p.destinataire)
        local libre = l-S(120)-largeur(statut, P.Petit)
        H.Texte(H.Couper(fil.nom, P.Gras, libre), P.Gras, S(95), (h-L.Gras)/2, C.Texte)
        H.Texte(statut, P.Petit, l-S(10), (h-L.Petit)/2, GRIS, 255, 2)
    end

    local recherche, resultats = "", {}
    function p:ChoisirMP(id)
        self:FermerOutils()
        if IsValid(self.extrait) then self.extrait:Remove() end
        if self.destinataire and fils[self.destinataire] then fils[self.destinataire].brouillon = e:GetValue() end
        self.destinataire = id
        Chat.defil = 0
        if id then
            dernierMP = id
            recherche = ""
        else
            self:ContactsMP()
            liste:GetVBar():SetScroll(0)
        end
        local v = id and fils[id].brouillon or recherche
        e:SetEnabled(true)
        e:SetText(v)
        e:SetCaretPos(#v)
        e:SetEnabled(not id or enLigne(id))
        if e:IsEnabled() then e:RequestFocus() end
        self:PlacerChat()
    end
    retour.DoClick = function() p:ChoisirMP(nil) end

    function p:ContactsMP(recensement)
        local q = string.lower(string.Trim(recherche))
        local ids = {}
        for _, ply in ipairs(player.GetHumans()) do
            if connuMP(ply) then filMP(ply:UserID(), personnage(ply)).nom = nomChat(ply) end
        end
        for id, fil in pairs(fils) do
            local ply = Player(id)
            if IsValid(ply) and (not contactMP(ply) or personnage(ply) ~= fil.perso) then
                fils[id] = nil
            elseif not enLigne(id) and #fil.messages == 0 and self.destinataire ~= id then
                fils[id] = nil
            elseif string.find(string.lower(fil.nom or ""), q, 1, true) or (enLigne(id) and q == "#"..id) then
                ids[#ids+1] = id
            end
        end
        if recensement then return end
        -- Garder la hauteur stable pendant la frappe, même si le filtre ne renvoie rien.
        if q == "" or not self.hauteurListeMP then
            self.hauteurListeMP = max(2, #ids) * S(41)
        end
        table.sort(ids, function(a,b)
            local u,v = fils[a], fils[b]
            if (u.nonLus > 0) ~= (v.nonLus > 0) then return u.nonLus > 0 end
            if u.date ~= v.date then return u.date > v.date end
            if u.nom == v.nom then return a < b end
            return u.nom < v.nom
        end)
        resultats = ids
        liste:Clear()
        for _, id in ipairs(ids) do
            local fil = fils[id]
            local b = liste:Add("DButton")
            b:SetText("")
            b:SetTall(S(38))
            b:Dock(TOP)
            b:DockMargin(0, 0, 0, S(3))
            b.DoClick = function() if fils[id] then p:ChoisirMP(id) end end
            b.Paint = function(self, l, h)
                local enJeu = enLigne(id)
                H.Boite(0, 0, l, h, S(7), self:IsHovered() and C.Survol or C.Champ)
                H.Rond(S(13), h/2, S(3), enJeu and C.Armure or GRIS)
                local nom = H.Couper(fil.nom, P.Gras, l-S(170))
                H.Texte(nom, P.Gras, S(25), (h-L.Gras)/2, C.Texte)
                local etat = statutMP(id)
                if fil.nonLus > 0 then etat = fil.nonLus .. " non lu" .. (fil.nonLus > 1 and "s" or "")
                elseif fil.brouillon ~= "" then etat = "Brouillon" end
                H.Texte(etat, P.Petit, l-S(12), (h-L.Petit)/2, fil.nonLus > 0 and C.Or or GRIS, 255, 2)
            end
        end
        if self.destinataire and not fils[self.destinataire] then
            self.destinataire = nil
            self:ChoisirMP(nil)
        end
    end

    function p:OuvrirMP(requete)
        recherche = ""
        self.hauteurListeMP = nil
        self:ContactsMP(true)
        local selection = dernierMP
        if requete and requete ~= "" then
            selection = nil
            local q = string.lower(requete)
            for id, fil in pairs(fils) do
                local nom = string.lower(fil.nom)
                if enLigne(id) and (q == nom or q:sub(1, #nom+1) == nom.." " or q == "#"..id) then
                    if selection then selection = nil break end
                    selection = id
                end
            end
            if selection then
                local fil = fils[selection]
                if q ~= "#"..selection and #q > #fil.nom then fil.brouillon = string.Trim(requete:sub(#fil.nom+1)) end
            else
                recherche = requete
            end
        end
        self:ChoisirMP(fils[selection] and selection or nil)
    end

    function p:SaisieMP(v)
        if self.destinataire then
            fils[self.destinataire].brouillon = v
        elseif recherche ~= v then
            recherche = v
            self:ContactsMP()
            liste:GetVBar():SetScroll(0)
        end
    end

    function p:ValiderMP()
        local id = self.destinataire
        if not id then
            if #resultats == 1 then self:ChoisirMP(resultats[1]) end
            return
        end
        local t = O.Normaliser(string.Trim(e:GetValue()))
        if not enLigne(id) or t == "" or #t > (CC.MaxCaracteres or 126) or (Chat.prochainMP or 0) > RealTime() then return end
        Chat.prochainMP = RealTime() + 0.55
        net.Start("LPHud.MP")
        net.WriteUInt(id, 32)
        net.WriteUInt(persoMP, 32)
        net.WriteUInt(fils[id].perso, 32)
        net.WriteString(t)
        net.SendToServer()
        Chat.defil = 0
        fils[id].brouillon = ""
        e:SetText("")
        e:RequestFocus()
    end

    function p:PlacerMP(zone)
        local mp = Chat.mode == "mp"
        local choix = mp and not self.destinataire
        liste:SetVisible(choix)
        retour:SetVisible(mp and not choix)
        if choix then liste:SetSize(w-2*pad, zone) end
        if self.rechercheMP ~= choix then
            self.rechercheMP = choix
            self:AfficherRaccourcis(not choix)
        end
        self.choixUnique = #resultats == 1
        self.listeVide = choix and #resultats == 0
    end

    local prochain = 0
    function p:VerifierMP()
        if Chat.mode ~= "mp" or RealTime() < prochain then return end
        prochain = RealTime()+1
        if self.destinataire then
            local ply = Player(self.destinataire)
            local fil = fils[self.destinataire]
            if IsValid(ply) and (not contactMP(ply) or personnage(ply) ~= fil.perso) then
                self:ChoisirMP(nil)
                return
            end
            if connuMP(ply) then fil.nom = nomChat(ply) end
            e:SetEnabled(enLigne(self.destinataire))
        else
            local changement = false
            for _, ply in ipairs(player.GetHumans()) do
                local fil = fils[ply:UserID()]
                if connuMP(ply) and (not fil or fil.perso ~= personnage(ply) or fil.nom ~= nomChat(ply)) then changement = true break end
            end
            for id, fil in pairs(fils) do
                local ply = Player(id)
                if not enLigne(id) and (#fil.messages == 0 or IsValid(ply) and (not contactMP(ply) or personnage(ply) ~= fil.perso)) then changement = true break end
            end
            if changement then self:ContactsMP() end
        end
    end
end

function Chat.Ouvrir(equipe, texteInitial)
    verifierPersonnageMP()
    if IsValid(Chat.panneau) then return end
    local x, bas, w, hauteur, fixe = cadreOuvert()
    local pad = S(14)
    local enteteH = S(36)
    local saisieH = S(42)
    local maxZone = hauteur - hauteurFixe()
    local hl = L.Texte + S(4)
    -- 2.3.2 : Local à l'ouverture (évite d'écrire au serveur entier par mégarde) ; touche d'équipe → Équipe
    local acces = staff()
    if equipe then
        choisirCanal("equipe")
    elseif Chat.onglet == "staff" and acces and not texteInitial then
        choisirCanal("staff")
    else
        choisirCanal(Chat.onglet == "local" and "local" or "tout")
    end
    indexHist = 0

    local p = vgui.Create("EditablePanel")
    p:MakePopup()
    Chat.panneau = p

    -- hauteur ajustée au contenu (recalculée à chaque image)
    local function contenu()
        local total, items = 0, {}
        local source = Chat.mode == "staff" and prive or messages
        if Chat.mode == "mp" then
            local fil = fils[p.destinataire]
            if not fil then return items, total end
            if Chat.defil == 0 then fil.nonLus = 0 end
            source = fil.messages
        elseif source == prive and Chat.defil == 0 then nonLus = 0 end
        for i = #source, 1, -1 do
            local m = source[i]
            if visible(m) then
                local lignes = decouper(m, w - pad * 2 - S(8))
                local mh = #lignes * hl + S(8)
                items[#items + 1] = { lignes = lignes, h = mh, message = m }
                total = total + mh
            end
        end
        return items, total
    end
    local function placer()
        local items, total = contenu()
        p.items = items
        local outils = p.outilsH or 0
        local disponible = max(S(40), maxZone - outils)
        local suggestions = p.MajCommandes and p:MajCommandes(disponible, pad + enteteH) or 0
        local zone = fixe and disponible or (suggestions > 0 and suggestions or max(S(40), min(total, maxZone) - outils))
        p.decalageMP = 0
        if Chat.mode == "mp" then
            p.decalageMP = p.destinataire and S(36) or 0
            local place = disponible - p.decalageMP
            local souhaite = p.destinataire and max(S(82), total) or p.hauteurListeMP
            zone = max(S(38), fixe and place or min(place, souhaite or place))
        end
        if p.PlacerMP then p:PlacerMP(zone) end
        local h = hauteurFixe() + zone + outils + p.decalageMP
        p:SetSize(w, h)
        p:SetPos(x, max(0, bas - h))
        p.zone = zone
        p.total = total
    end
    placer()
    p.PlacerChat = placer
    p.Think = function(self)
        self:VerifierMP()
        placer()
    end

    local function survole(self, mx, my)
        if self.rechercheMP then return end
        if self.commandes and self.commandes:IsVisible() then return end
        local haut = pad + enteteH + self.decalageMP
        if mx < pad or mx >= w - pad or my < haut or my >= haut + self.zone then return end
        local y = haut + self.zone + Chat.defil
        for _, it in ipairs(self.items) do
            y = y - it.h
            if my >= y then return it, y end
        end
    end

    p.Paint = function(self, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(16), C.F4Fond, C.F4Bord)
        -- en-tête
        local cy = pad + (enteteH - S(10)) / 2
        H.Icone("chat", pad + S(10), cy, S(16), C.Armure)
        if self.titreVisible then
            H.Texte("Discussion", P.Gras, pad + S(26), cy - L.Gras / 2, C.Texte)
        end
        H.Rect(pad, pad + enteteH - S(5), pw - pad * 2, 1, C.F4Bord)
        -- messages, du bas vers le haut, découpés à la zone
        local zy = pad + enteteH + self.decalageMP
        if Chat.mode == "mp" and not self.destinataire then
            if self.listeVide then
                H.Texte("Aucune connaissance trouvée", P.Texte, pw/2, zy+(self.zone-L.Texte)/2, GRIS, 255, 1)
            end
            return
        end
        if self.commandes and self.commandes:IsVisible() then return end
        local zone = self.zone
        local sx, sy = self:LocalToScreen(pad, zy)
        render.SetScissorRect(sx, sy, sx + pw - pad * 2, sy + zone, true)
        local items = self.items
        Chat.defilMax = max(0, (self.total or 0) - zone)
        Chat.defil = math.Clamp(Chat.defil or 0, 0, Chat.defilMax)
        local cible = self:IsHovered() and survole(self, self:CursorPos())
        if self.surMessage ~= (not not cible) then
            self.surMessage = not not cible
            self:SetCursor(cible and "beam" or "arrow")
            self:SetTooltip(cible and aideCopie or nil)
        end
        local yb = zy + zone + Chat.defil
        for k, it in ipairs(items) do
            yb = yb - it.h
            if yb > zy + zone then
                -- sous la zone (défilement)
            elseif yb + it.h < zy then
                break
            else
                if it == cible then H.Boite(pad, yb, pw - pad * 2, it.h, S(6), C.Champ) end
                dessinerLignes(it.lignes, pad + S(4), yb + S(4), 255, hl, false)
            end
        end
        if #items == 0 and Chat.mode == "mp" then
            H.Texte("Aucun message pour le moment.", P.Texte, pad+S(4), zy+(zone-L.Texte)/2, GRIS)
        elseif #items == 0 and Chat.mode == "staff" then
            H.Texte("Salon privé du staff", P.Texte, pad + S(4), zy + (zone - L.Texte) / 2, violet)
        elseif #items == 0 then
            H.Texte(Chat.onglet == "equipe" and "Aucun message d'équipe." or (Chat.onglet == "global" and "Aucun message global." or (Chat.onglet == "local" and "Aucun message autour de toi." or "Aucun message.")), P.Texte, pad + S(4), zy + (zone - L.Texte) / 2, C.TexteDoux)
        end
        render.SetScissorRect(0, 0, 0, 0, false)
        if Chat.defilMax > 0 then
            local curseur = max(S(18), zone * zone / self.total)
            local haut = zy + (zone - curseur) * (1 - Chat.defil / Chat.defilMax)
            H.Boite(pw - pad + S(3), haut, S(3), curseur, S(2), C.ActifBord)
        end
    end
    p.OnMouseWheeled = function(_, d)
        Chat.defil = math.Clamp((Chat.defil or 0) + d * S(40), 0, Chat.defilMax or 0)
        return true
    end

    -- onglets (à droite de l'en-tête)
    local ox = w - pad - S(34)
    local brouillons = { public = "", staff = "" }
    local function changer(onglet, requete)
        if onglet == "staff" and not staff() then return end
        local champ = Chat.saisie
        p:FermerOutils()
        if IsValid(p.extrait) then p.extrait:Remove() end
        if Chat.mode == "mp" then
            p:SaisieMP(champ:GetValue())
            p.destinataire = nil
        else
            brouillons[Chat.mode == "staff" and "staff" or "public"] = champ:GetValue()
        end
        choisirCanal(onglet)
        champ:SetEnabled(true)
        if onglet == "mp" then
            p:OuvrirMP(requete)
            return
        end
        local v = brouillons[onglet == "staff" and "staff" or "public"]
        champ:SetText(v)
        champ:SetCaretPos(#v)
        placer()
        champ:RequestFocus()
    end
    for i = acces and #ONGLETS or #ONGLETS - 1, 1, -1 do
        local o = ONGLETS[i]
        local ow = largeur(o[2], P.Onglet) + S(acces and 16 or 20)
        ox = ox - ow
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(ox, pad)
        b:SetSize(ow, enteteH - S(10))
        b.Paint = function(self, bw, bh)
            local actif = Chat.onglet == o[1]
            if actif then H.Boite(0, 0, bw, bh, S(7), C.Actif)
            elseif self:IsHovered() then H.Boite(0, 0, bw, bh, S(7), C.Survol) end
            H.Texte(o[2], P.Onglet, bw / 2, (bh - L.Onglet) / 2, o[1] == "staff" and violet or (actif and C.Texte or GRIS), 255, 1)
            if (o[1] == "staff" and nonLus > 0) or (o[1] == "mp" and mpNonLus()) then H.Rond(bw - S(4), S(5), S(3), C.Rouge) end
        end
        b.DoClick = function()
            if o[1] == "mp" and Chat.mode == "mp" then p:ChoisirMP(nil) return end
            changer(o[1])
        end
        ox = ox - S(4)
    end

    p.titreVisible = ox >= pad + S(26) + largeur("Discussion", P.Gras)

    -- barre de saisie
    local barre = vgui.Create("DPanel", p)
    barre:SetSize(w - pad * 2, saisieH)
    local maxCar = CC.MaxCaracteres or 126
    local e = vgui.Create("DTextEntry", barre)
    e:SetFont(P.Texte)
    e:SetDrawLanguageID(false)
    e:SetUpdateOnType(true)
    e:SetHistoryEnabled(false)
    local cT, cS = Color(BLANC[1], BLANC[2], BLANC[3]), Color(49, 67, 97)
    O.Attacher(p, e, barre, pad, P, L)
    attacherMP(p, e, pad, pad + enteteH, w)
    placer()
    e.Paint = function(self)
        local col = O.couleurs and O.Teinte(LocalPlayer())
        self:DrawTextEntryText(col and H.Col(col) or cT, cS, cT)
    end
    local dernier, dernierMode, normalise, estCommande
    local function preparer(v)
        if dernier ~= v or dernierMode ~= Chat.mode then
            dernier, dernierMode = v, Chat.mode
            normalise = string.Trim(v)
            estCommande = Chat.mode ~= "staff" and Chat.mode ~= "mp" and normalise:find("^[/!]") ~= nil
            if not estCommande then normalise = O.Normaliser(normalise) end
        end
        local commande = estCommande
        local limite = maxCar - ((not commande and Chat.mode == "global") and 5 or 0)
        return normalise, limite, commande
    end
    local envoi = vgui.Create("DButton", barre)
    envoi:SetText("")
    envoi:SetTooltip("Envoyer (Entrée)")
    local actions, rechercheActive = S(108), false
    local function compteur(n, limite)
        if p.rechercheMP then return end
        if n > limite then return "+" .. (n - limite) .. " o" end
        if n > limite - 26 then return n .. "/" .. limite end
    end
    local function modeLargeur() return largeur(modeDef()[2], P.Mode) + S(24) end
    barre.Think = function(self)
        self:SetPos(pad, p:GetTall() - S(12) - saisieH)
        if rechercheActive ~= p.rechercheMP then
            rechercheActive = p.rechercheMP
            actions = rechercheActive and S(44) or S(108)
            envoi:SetTooltip(rechercheActive and "Ouvrir le résultat unique (Entrée)" or "Envoyer (Entrée)")
        end
        local mw = modeLargeur()
        e:SetPos(S(6) + mw + S(10), S(5))
        local t, limite = preparer(e:GetValue())
        local indication = compteur(#t, limite)
        local reserve = indication and largeur(indication, P.Petit) + S(8) or 0
        e:SetSize(self:GetWide() - (S(6) + mw + S(10)) - actions - reserve, saisieH - S(10))
        envoi:SetSize(S(30), S(30))
        envoi:SetPos(self:GetWide() - S(36), (saisieH - S(30)) / 2)
    end
    barre.Paint = function(_, bw, bh)
        H.BoiteBord(0, 0, bw, bh, S(11), C.Champ, e:HasFocus() and C.Or or C.Bord)
        local md = modeDef()
        local mw = modeLargeur()
        local mh = bh - S(12)
        H.Boite(S(6), S(6), mw, mh, S(7), md[4]())
        H.Texte(md[2], P.Mode, S(6) + mw / 2, (bh - L.Mode) / 2, (md[1] == "global" or md[1] == "equipe") and C.Marine or C.Texte, 255, 1)
        if e:GetValue() == "" then
            local aide = md[3]
            if Chat.mode == "mp" then
                if not p.destinataire then aide = "Rechercher une connaissance ou #ID…"
                elseif not enLigne(p.destinataire) then aide = IsValid(Player(p.destinataire)) and "Tu ne connais pas encore cette personne" or "Joueur hors ligne"
                else aide = "Écrire à " .. fils[p.destinataire].nom .. "…" end
            end
            H.Texte(H.Couper(aide, P.Texte, max(0, e:GetWide()-S(4))), P.Texte, S(6) + mw + S(13), (bh - L.Texte) / 2, GRIS)
        end
        local t, limite = preparer(e:GetValue())
        local n = #t
        local indication = compteur(n, limite)
        if indication then
            H.Texte(indication, P.Petit, bw - actions, (bh - L.Petit) / 2, n > limite and C.Rouge or C.TexteGris, 255, 2)
        end
    end
    envoi.Paint = function(self, bw, bh)
        local t, limite = preparer(e:GetValue())
        local pret = t ~= "" and #t <= limite
        if Chat.mode == "mp" then
            if not p.destinataire then pret = p.choixUnique
            else pret = pret and enLigne(p.destinataire) and (Chat.prochainMP or 0) <= RealTime() end
        end
        H.Boite(0, 0, bw, bh, S(7), pret and (self:IsHovered() and C.Ivoire or C.Accent) or C.Actif)
        H.Icone("arrow", bw / 2, bh / 2, S(16), pret and C.AccentTexte or GRIS)
    end

    e.OnValueChange = function(_, v)
        if Chat.mode == "mp" then p:SaisieMP(v) return end
        if p.MajCommandes then placer() end
        if Chat.mode ~= "staff" and not string.lower(string.Trim(v)):match("^[/!]pm%f[%s%z]") then hook.Run("ChatTextChanged", v) end
    end
    e.OnEnter = function(self)
        if Chat.mode == "mp" then p:ValiderMP() return end
        local brut = string.Trim(self:GetValue())
        if string.lower(brut):match("^[/!]pm%f[%s%z]") then
            self:SetText("")
            changer("mp", string.Trim(brut:sub(4)))
            return
        end
        -- Aucun passage par say, même pour /, ! ou @. Aucun rappel en public.
        if Chat.mode == "staff" then
            if self.envoye or not staff() then return end
            local t = preparer(self:GetValue())
            if t == "" or #t > maxCar then self:RequestFocus() return end
            self.envoye = true
            net.Start("LPHud.ChatStaff")
            net.WriteString(t)
            net.SendToServer()
            Chat.Fermer()
            return
        end
        -- 2.3.16 : Entrée dans la liste des commandes = compléter (pas d'envoi)
        if Chat.Cmd and Chat.Cmd.completeA and RealTime() - Chat.Cmd.completeA < 0.2 then return end
        if Chat.Cmd and Chat.Cmd.Entree and Chat.Cmd.Entree() then return end
        if self.envoye then return end
        local t, limite, commande = preparer(self:GetValue())
        if #t > limite then self:RequestFocus() return end
        self.envoye = true
        if t ~= "" then
            table.insert(envoyes, t)
            while #envoyes > 30 do table.remove(envoyes, 1) end
            -- commande (/me, /y, /w, !…) : envoyée telle quelle ; sinon selon le canal
            if commande and string.lower(string.Trim(t)) == "!warn" and LPMod and LPMod.Casier and LPMod.Casier.OuvrirMien then
                LPMod.Casier.OuvrirMien()
            elseif commande then RunConsoleCommand("say", t)
            elseif Chat.mode == "global" then RunConsoleCommand("say", "/ooc " .. t)
            elseif Chat.mode == "equipe" then RunConsoleCommand("say_team", t)
            else RunConsoleCommand("say", t) end
        end
        Chat.Fermer()
    end
    envoi.DoClick = function() e:OnEnter() end
    e.OnKeyCodeTyped = function(self, code)
        if (Chat.mode == "staff" or Chat.mode == "mp") and (code == KEY_TAB or code == KEY_UP or code == KEY_DOWN) then return true end
        if Chat.Cmd and Chat.Cmd.Touche and Chat.Cmd.Touche(code) then return true end   -- 2.3.16 : liste des commandes
        if code == KEY_ESCAPE then
            if not p:FermerOutils() then Chat.Fermer() end
            timer.Simple(0, function() if gui.IsGameUIVisible() then gui.HideGameUI() end end)
            return true
        elseif code == KEY_TAB then
            modeSuivant()
            timer.Simple(0, function() if IsValid(self) then self:RequestFocus() self:SetCaretPos(#self:GetValue()) end end)
            return true
        elseif code == KEY_UP or code == KEY_DOWN then
            if #envoyes == 0 then return true end
            indexHist = math.Clamp(indexHist + (code == KEY_UP and 1 or -1), 0, #envoyes)
            local v = indexHist == 0 and "" or envoyes[#envoyes - indexHist + 1]
            self:SetText(v)
            self:SetCaretPos(#v)
            return true
        elseif code == KEY_ENTER or code == KEY_PAD_ENTER then
            self:OnEnter()
            return true
        end
    end
    local clicSaisie = e.OnMousePressed
    e.OnMousePressed = function(self, code)
        p:FermerOutils()
        if clicSaisie then return clicSaisie(self, code) end
    end
    p.OnMousePressed = function(self, code)
        local it, y = survole(self, self:CursorPos())
        if it then
            copierMessage(self, e, it.message, code, self, it.lignes, pad + S(4), y + S(4), hl)
            return
        end
        self:FermerOutils()
        e:RequestFocus()
    end
    e:RequestFocus()
    Chat.saisie = e
    -- 2.3.16 : suggestions de commandes au-dessus de la barre
    if Chat.Cmd and Chat.Cmd.Attacher then Chat.Cmd.Attacher(p, e, barre, pad) end
    if isstring(texteInitial) and texteInitial ~= "" then
        e:SetText(texteInitial)
        e:SetCaretPos(#texteInitial)
    end
    -- clic sur la pastille : canal suivant
    barre.OnMousePressed = function(self, code)
        if code == MOUSE_LEFT then
            p:FermerOutils()
            local cx = self:CursorPos()
            if cx <= S(5) + modeLargeur() then
                if Chat.mode == "mp" then p:ChoisirMP(nil) else modeSuivant() end
            end
            e:RequestFocus()
        end
    end
    hook.Run("StartChat", Chat.mode == "equipe")
end

-- la touche de chat ouvre ce salon au lieu du chat par défaut
hook.Add("PlayerBindPress", "LPHud.Chat", function(_, bind, presse)
    if not presse then return end
    if bind == "messagemode" or string.find(bind, "^messagemode%s") then Chat.Ouvrir(false) return true end
    if bind == "messagemode2" or string.find(bind, "^messagemode2") then Chat.Ouvrir(true) return true end
    -- 2.3.16 : F1 (gm_showhelp) ouvre le chat sur « / » au lieu du menu d'aide DarkRP
    if (CC.Commandes or {}).F1 ~= false and (CC.Commandes or {}).Actif ~= false and string.find(string.lower(bind), "gm_showhelp", 1, true) then
        if IsValid(Chat.panneau) then Chat.Fermer() else Chat.Ouvrir(false, "/") end
        return true
    end
end)

hook.Add("ShutDown", "LPHud.Chat", function() if IsValid(Chat.panneau) then Chat.panneau:Remove() end end)

