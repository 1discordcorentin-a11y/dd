-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_b28d9a385400.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_slogs/lua/","slogs/cl_texte.lua",[=[
--[[
    Sunset Logs - outils du panel (client) : couleurs, polices, unités, texte enrichi

    Pour le panneau Lua (clients 32 bits : ils plantent à l'ouverture d'un Chromium).
    Polices et tailles du kit SunsetUI quand il est là (même rendu que les autres menus Sunset),
    sinon des polices de secours.
]]

SLogs = SLogs or {}
local S = SLogs
S.UI = S.UI or {}
local U = S.UI

-- --------------------------------------------------------------------------
-- Couleurs (palette des menus Sunset)
-- --------------------------------------------------------------------------
U.C = {
    Fond0 = Color(10, 13, 28), Fond1 = Color(15, 19, 38), Fond2 = Color(21, 26, 51),
    Haut = Color(20, 26, 54), Bas = Color(14, 16, 36), Cote = Color(11, 13, 30),
    Carte = Color(24, 27, 50), Carte2 = Color(33, 36, 57), Ligne = Color(26, 29, 51), Survol = Color(34, 37, 58),
    Trait = Color(35, 38, 59), Trait2 = Color(54, 57, 76),
    Txt = Color(238, 240, 255), Txt2 = Color(214, 218, 240), Gris = Color(154, 160, 195), Gris2 = Color(110, 116, 148),
    Acc1 = Color(255, 177, 85), Acc2 = Color(255, 122, 72), Acc3 = Color(255, 77, 109),
    Vert = Color(46, 230, 168), Rouge = Color(255, 93, 108), Or = Color(255, 194, 75), Bleu = Color(110, 170, 255),
    Noir = Color(0, 0, 0), Blanc = Color(255, 255, 255),
}
local C = U.C

function U.A(c, a) return Color(c.r, c.g, c.b, a) end

-- --------------------------------------------------------------------------
-- Unités et polices
-- --------------------------------------------------------------------------
function U.R(n)
    local SUI = SunsetUI
    if SUI and SUI.R then return SUI.R(n) end
    return math.Round(n * math.min(ScrH() / 52, ScrW() / 82))
end

local tPolices = {}
function U.F(sPoids, fRem)
    local SUI = SunsetUI
    if SUI and SUI.Font and Sunset and Sunset.CreateFont then return SUI.Font(sPoids, fRem) end
    local px = math.max(10, U.R(fRem))
    local k = sPoids .. px
    if not tPolices[k] then
        surface.CreateFont("SLogs_" .. k, {
            font = "Montserrat", extended = true, size = px,
            weight = (sPoids == "Bold" and 700) or (sPoids == "SemiBold" and 600) or 500,
        })
        tPolices[k] = true
    end
    return "SLogs_" .. k
end
hook.Add("OnScreenSizeChanged", "SLogs.Polices", function() tPolices = {} end)

function U.Texte(s, f, x, y, c, ax, ay)
    return draw.SimpleText(s, f, x, y, c, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

function U.Taille(s, f)
    surface.SetFont(f)
    return surface.GetTextSize(s)
end

local tCoupe = {}
function U.Coupe(s, f, iMax)
    local k = f .. "\0" .. iMax .. "\0" .. s
    local r = tCoupe[k]
    if r then return r end
    surface.SetFont(f)
    if surface.GetTextSize(s) <= iMax then r = s
    else
        local n = #s
        while n > 0 do
            n = n - 1
            while n > 0 and bit.band(string.byte(s, n + 1) or 0, 0xC0) == 0x80 do n = n - 1 end
            if surface.GetTextSize(string.sub(s, 1, n) .. "…") <= iMax then break end
        end
        r = string.sub(s, 1, n) .. "…"
    end
    if table.Count(tCoupe) > 2000 then tCoupe = {} end
    tCoupe[k] = r
    return r
end

function U.Boite(r, x, y, w, h, c) draw.RoundedBox(r, x, y, w, h, c) end
function U.Cadre(r, x, y, w, h, cFond, cTrait)
    draw.RoundedBox(r, x, y, w, h, cTrait)
    draw.RoundedBox(math.max(r - 1, 0), x + 1, y + 1, w - 2, h - 2, cFond)
end

-- Fond de fenêtre : celui des menus Sunset (dégradé + liseré) si le kit est chargé
function U.Fenetre(r, x, y, w, h)
    local SUI = SunsetUI
    if SUI and SUI.DrawWindow then SUI.DrawWindow(r, x, y, w, h) return end
    draw.RoundedBox(r, x, y, w, h, C.Trait2)
    draw.RoundedBox(r, x + 1, y + 1, w - 2, h - 2, C.Bas)
end

-- Bandeau d'accent orange -> rose
local mGradR = Material("vgui/gradient-r")
function U.Accent(x, y, w, h)
    surface.SetDrawColor(C.Acc1)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradR)
    surface.SetDrawColor(C.Acc3)
    surface.DrawTexturedRect(x, y, w, h)
end

function U.Rond(cx, cy, r, c)
    draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, c)
end

-- --------------------------------------------------------------------------
-- Temps
-- --------------------------------------------------------------------------
-- SUNSET PERF 22/12/2026 : appele pour chaque ligne visible a chaque image. Aujourd'hui / hier
-- sont relus une fois par seconde, la date et l'heure d'un log sont gardees.
local iSec, sJour, sHier = -1, "", ""
local tHeures, nHeures = {}, 0
function U.Heure(t)
    local iNow = os.time()
    if iNow ~= iSec then
        iSec, sJour, sHier = iNow, os.date("%Y%m%d", iNow), os.date("%Y%m%d", iNow - 86400)
    end
    local h = tHeures[t]
    if not h then
        if nHeures >= 2000 then tHeures, nHeures = {}, 0 end
        h = { os.date("%Y%m%d", t), os.date("%H:%M:%S", t), os.date("%d/%m ", t) }
        tHeures[t], nHeures = h, nHeures + 1
    end
    if h[1] == sJour then return h[2] end
    if h[1] == sHier then return "hier " .. h[2] end
    return h[3] .. h[2]
end

function U.Il(t)
    local n = math.max(0, os.time() - t)
    if n < 60 then return "à l'instant" end
    if n < 3600 then return "il y a " .. math.floor(n / 60) .. " min" end
    return "il y a " .. math.floor(n / 3600) .. " h " .. string.format("%02d", math.floor(n % 3600 / 60))
end

-- --------------------------------------------------------------------------
-- Texte enrichi (format décrit dans sv_base.lua)
--   segment = { type, texte, sid, metier }  type : 0 normal, 1 joueur, 4 en avant, 5 argent, 6 rouge
-- --------------------------------------------------------------------------
local tSegCache, nSegCache = {}, 0
function S.Segments(s)
    local r = tSegCache[s]
    if r then return r end
    r = {}
    local i, n = 1, #s
    while i <= n do
        local a = string.find(s, "[\1\4\5\6]", i)
        if not a then r[#r + 1] = { 0, string.sub(s, i) } break end
        if a > i then r[#r + 1] = { 0, string.sub(s, i, a - 1) } end
        local c = string.byte(s, a)
        local b = string.find(s, "\3", a + 1, true)
        if not b then r[#r + 1] = { 0, string.sub(s, a + 1) } break end
        local sIn = string.sub(s, a + 1, b - 1)
        if c == 1 then
            local sid, sReste = string.match(sIn, "^(%d*)\2(.*)$")
            local sNom, sJob = sReste or sIn, nil
            local p = sReste and string.find(sReste, "\2", 1, true)
            if p then sNom, sJob = string.sub(sReste, 1, p - 1), string.sub(sReste, p + 1) end
            r[#r + 1] = { 1, sNom, sid ~= "" and sid or nil, (sJob and sJob ~= "") and sJob or nil }
        else
            r[#r + 1] = { c, sIn }
        end
        i = b + 1
    end
    nSegCache = nSegCache + 1
    if nSegCache > 3000 then tSegCache, nSegCache = {}, 0 end
    tSegCache[s] = r
    return r
end

-- Texte brut (copie, recherche)
function S.Brut(s)
    local t = {}
    for _, g in ipairs(S.Segments(s)) do
        if g[1] == 1 then
            t[#t + 1] = g[2] .. (g[4] and (" (" .. g[4] .. ")") or "") .. (g[3] and (" [" .. g[3] .. "]") or "")
        else
            t[#t + 1] = g[2]
        end
    end
    return table.concat(t)
end

local tStyle = {
    [0] = { "Medium", "Txt2" }, [1] = { "Bold", "Txt" }, [4] = { "SemiBold", "Acc1" },
    [5] = { "Bold", "Vert" }, [6] = { "SemiBold", "Rouge" },
}

--[[
    Mise en page d'un texte enrichi sur une largeur donnée (mots coupés aux espaces).
    Renvoie { h = hauteur, l = { {x, y, texte, police, couleur, sid}, ... } }, mis en cache.
]]
local tMiseCache, nMiseCache = {}, 0
function U.MiseEnPage(s, iLarg, fRem, iMaxLignes)
    fRem = fRem or 0.72
    local k = s .. "\0" .. iLarg .. "\0" .. fRem .. "\0" .. (iMaxLignes or 0)
    local r = tMiseCache[k]
    if r then return r end
    local fLigne = U.R(fRem * 1.45)
    local tOut = {}
    local x, y, nLignes = 0, 0, 1
    local bCoupe = false
    local function Placer(sMot, sPolice, cCoul, sid, bJob)
        if bCoupe then return end
        surface.SetFont(sPolice)
        local w = surface.GetTextSize(sMot)
        if x + w > iLarg and x > 0 then
            if iMaxLignes and nLignes >= iMaxLignes then
                bCoupe = true
                tOut[#tOut + 1] = { x, y, "…", sPolice, C.Gris }
                return
            end
            x, y, nLignes = 0, y + fLigne, nLignes + 1
            sMot = string.gsub(sMot, "^%s+", "")
            w = surface.GetTextSize(sMot)
        end
        tOut[#tOut + 1] = { x, y, sMot, sPolice, cCoul, sid, w, bJob }
        x = x + w
    end
    for _, g in ipairs(S.Segments(s)) do
        local st = tStyle[g[1]] or tStyle[0]
        local sPolice, cCoul = U.F(st[1], fRem), C[st[2]]
        if g[1] == 1 then
            -- un nom de joueur ne se coupe pas
            Placer(g[2], sPolice, cCoul, g[3] or false)
            if g[4] then Placer(" (" .. g[4] .. ")", U.F("Medium", fRem * 0.92), C.Gris, nil, true) end
        else
            for sMot in string.gmatch(g[2], "%s*[^%s]+%s*") do
                Placer(sMot, sPolice, cCoul)
            end
            if not string.find(g[2], "[^%s]") and g[2] ~= "" then Placer(g[2], sPolice, cCoul) end
        end
    end
    r = { h = y + fLigne, l = tOut, fLigne = fLigne }
    nMiseCache = nMiseCache + 1
    if nMiseCache > 1500 then tMiseCache, nMiseCache = {}, 0 end
    tMiseCache[k] = r
    return r
end

-- Dessine une mise en page ; renvoie le SteamID survolé (ou nil). mx, my = souris dans le panel.
function U.Dessiner(mp, x0, y0, mx, my)
    local sSurvol
    for _, e in ipairs(mp.l) do
        local x, y, s, f, c, sid, w = e[1] + x0, e[2] + y0, e[3], e[4], e[5], e[6], e[7]
        if sid and mx and mx >= x and mx <= x + (w or 0) and my >= y and my <= y + mp.fLigne then
            sSurvol = sid
            surface.SetFont(f)
            surface.SetTextColor(C.Acc1)
            surface.SetTextPos(x, y)
            surface.DrawText(s)
            surface.SetDrawColor(C.Acc1)
            surface.DrawRect(x, y + mp.fLigne - U.R(0.28), w or 0, 1)
        else
            surface.SetFont(f)
            surface.SetTextColor(c)
            surface.SetTextPos(x, y)
            surface.DrawText(s)
        end
    end
    return sSurvol
end

-- --------------------------------------------------------------------------
-- Divers
-- --------------------------------------------------------------------------
function U.Copier(s, sMsg)
    SetClipboardText(s)
    notification.AddLegacy(sMsg or "Copié dans le presse-papiers", NOTIFY_GENERIC, 3)
    surface.PlaySound("buttons/button15.wav")
end

function U.Son(s) surface.PlaySound(s or "ui/buttonclick.wav") end

-- Menu clic droit sur un joueur
--   fnTous   : tous ses logs, toutes catégories (S.Menu.TousLogs)
--   fnFiltrer: ses logs dans les catégories choisies
--   fnAvec   : les logs entre lui et le joueur déjà filtré
function U.MenuJoueur(sid, sNom, fnTous, fnFiltrer, fnAvec)
    local m = DermaMenu()
    if fnTous then m:AddOption("Tous ses logs (toutes catégories)", function() fnTous(sid, sNom) end):SetIcon("icon16/report_magnify.png") end
    if fnFiltrer then m:AddOption("Ses logs dans les catégories choisies", function() fnFiltrer(sid, sNom) end):SetIcon("icon16/magnifier.png") end
    if fnAvec then m:AddOption("Logs entre lui et le joueur filtré", function() fnAvec(sid, sNom) end):SetIcon("icon16/group.png") end
    m:AddSpacer()
    m:AddOption("Copier le SteamID64", function() U.Copier(sid) end):SetIcon("icon16/page_copy.png")
    m:AddOption("Copier le SteamID", function() U.Copier(util.SteamIDFrom64(sid)) end):SetIcon("icon16/page_copy.png")
    if sNom then m:AddOption("Copier le nom", function() U.Copier(sNom) end):SetIcon("icon16/page_copy.png") end
    m:AddOption("Profil Steam", function() gui.OpenURL("https://steamcommunity.com/profiles/" .. sid) end):SetIcon("icon16/world.png")
    m:Open()
end

-- Joueur connecté depuis un SteamID64
function U.JoueurDe(sid)
    for _, p in ipairs(player.GetAll()) do
        if p:SteamID64() == sid then return p end
    end
end
]=])
A("addons/sunseteasy_slogs/lua/","slogs/sh_config.lua",[=[
--[[
    Sunset Logs - configuration (partagée serveur + client, aucun secret ici)
]]

SLogs = SLogs or {}
local S = SLogs

S.Config = {
    -- Durée de vie d'un log en base (secondes). Purge toutes les 5 minutes.
    Retention = 24 * 3600,

    -- Écriture en base : une seule requête groupée toutes les N secondes
    Ecriture = 3,

    -- Combat : fin après N secondes sans dégât entre les joueurs du combat
    -- (30 s : un joueur touché puis achevé 20 s plus tard, c'est le même combat)
    CombatFin = 30,
    -- Durée maximale enregistrée pour un combat (au-delà, il est clos et un nouveau commence)
    CombatMax = 600,
    -- Intervalle entre deux positions enregistrées (secondes)
    Echantillon = 0.25,
    -- Secondes gardées AVANT qu'un joueur entre dans un combat (positions et tirs) : le replay
    -- montre ce qui s'est passé juste avant le premier dégât
    Avant = 10,
    -- Rayon (unités) dans lequel les joueurs proches sont notés comme témoins
    TemoinsRayon = 1500,

    -- Économie : une variation du portefeuille au moins égale à ce montant est notée
    -- (les salaires et petits achats ne sont pas notés ici)
    EconomieSeuil = 50000,

    -- Lignes par page dans les panels
    ParPage = 60,

    -- Rangs SAM qui ont accès aux logs. nil = les rangs staff de SAdmin.Config.AdminRanks.
    Rangs = nil,

    -- Commandes du chat qui ouvrent le panel (en plus de la console : sunset_logs)
    Commandes = { ["!logs"] = true, ["/logs"] = true, ["!log"] = true },

    -- Modules coupés (clé = true) : rien n'est écrit pour eux
    Coupes = {},

    -- Props et toolgun : une ligne par joueur et par rafale, pas une par prop ou par clic.
    -- La rafale se ferme après « pause » secondes sans rien, ou au bout de « max » secondes.
    Rafale = { pause = 15, max = 60 },

    -- Commandes SAM jamais notées (messages privés, chat du staff, menus)
    SAMIgnorees = { menu = true, motd = true, pm = true, asay = true, time = true },
}

--[[
    Modules. Le numéro « id » est écrit en base : ne JAMAIS en changer un, seulement en ajouter.
    L'ordre de la liste est celui de l'affichage.
    Le panel web a la même liste (api/logsjeu.php, LJ_MODULES) : la tenir à jour aussi.
    sa = true : module réservé aux superadmins (en jeu : vérifié par le serveur à chaque envoi ;
    sur le site : réservé aux comptes « admin » du panel).
]]
S.Modules = {
    { id = 1,  cle = "combat",      nom = "Combats",            groupe = "Combat",  couleur = Color(255, 93, 108) },
    { id = 13, cle = "degats",      nom = "Dégâts",             groupe = "Combat",  couleur = Color(255, 150, 110) },
    { id = 2,  cle = "mort",        nom = "Morts",              groupe = "Combat",  couleur = Color(214, 69, 80) },
    { id = 3,  cle = "connexion",   nom = "Connexions",         groupe = "Joueurs", couleur = Color(46, 230, 168) },
    { id = 4,  cle = "deconnexion", nom = "Déconnexions",       groupe = "Joueurs", couleur = Color(255, 160, 90) },
    { id = 5,  cle = "chat",        nom = "Chat",               groupe = "Joueurs", couleur = Color(120, 170, 255) },
    { id = 6,  cle = "metier",      nom = "Métiers",            groupe = "Joueurs", couleur = Color(180, 140, 255) },
    { id = 7,  cle = "nom",         nom = "Noms RP",            groupe = "Joueurs", couleur = Color(255, 210, 120) },
    { id = 19, cle = "perso",       nom = "Personnages",        groupe = "Joueurs", couleur = Color(110, 215, 235) },
    { id = 8,  cle = "economie",    nom = "Économie",           groupe = "Économie", couleur = Color(90, 220, 120) },
    { id = 9,  cle = "menottes",    nom = "Menottes",           groupe = "Police",  couleur = Color(255, 130, 0) },
    { id = 10, cle = "police",      nom = "Menotter / libérer", groupe = "Police",  couleur = Color(80, 140, 255) },
    { id = 11, cle = "taser",       nom = "Taser",              groupe = "Police",  couleur = Color(255, 230, 80) },
    { id = 16, cle = "prison",      nom = "Prison et amendes",  groupe = "Police",  couleur = Color(150, 165, 255) },
    { id = 17, cle = "belier",      nom = "Bélier",             groupe = "Police",  couleur = Color(205, 135, 85) },
    { id = 12, cle = "keypad",      nom = "Crack de keypad",    groupe = "Illégal", couleur = Color(255, 100, 200) },
    { id = 18, cle = "crochetage",  nom = "Crochetage",         groupe = "Illégal", couleur = Color(215, 125, 255) },
    { id = 20, cle = "props",       nom = "Props",              groupe = "Construction", couleur = Color(175, 205, 120) },
    { id = 21, cle = "toolgun",     nom = "Toolgun",            groupe = "Construction", couleur = Color(115, 205, 175) },
    { id = 22, cle = "dupe",        nom = "AdvDupe2",           groupe = "Construction", couleur = Color(95, 175, 235) },
    { id = 14, cle = "staff",       nom = "Actions du staff",   groupe = "Staff",   couleur = Color(255, 85, 85),   sa = true },
    { id = 15, cle = "spawn",       nom = "Armes et spawns",    groupe = "Staff",   couleur = Color(255, 150, 60),  sa = true },
}
S.Groupes = { "Combat", "Joueurs", "Police", "Économie", "Illégal", "Construction", "Staff" }

S.ParCle, S.ParId = {}, {}
S.Reserves = {}  -- ids des modules réservés aux superadmins
for _, m in ipairs(S.Modules) do
    S.ParCle[m.cle] = m
    S.ParId[m.id] = m
    if m.sa then S.Reserves[#S.Reserves + 1] = m.id end
end

-- Superadmin : rang superadmin de SAM ou un rang qui en hérite (IsSuperAdmin suit l'héritage de SAM)
function S.EstSA(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:IsSuperAdmin() and true or false
end

-- Ce joueur peut-il voir ce module ?
function S.Voit(ply, id)
    local m = S.ParId[id]
    if not m then return false end
    if m.sa then return S.EstSA(ply) end
    return true
end

-- Modules et groupes visibles par ce joueur, dans l'ordre d'affichage
function S.ModulesDe(ply)
    local t = {}
    for _, m in ipairs(S.Modules) do
        if S.Voit(ply, m.id) then t[#t + 1] = m end
    end
    return t
end
function S.GroupesDe(ply)
    local tVus, t = {}, {}
    for _, m in ipairs(S.ModulesDe(ply)) do tVus[m.groupe] = true end
    for _, g in ipairs(S.Groupes) do
        if tVus[g] then t[#t + 1] = g end
    end
    return t
end

-- Accès au panel (vérifié côté serveur à chaque demande)
function S.Acces(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:IsSuperAdmin() then return true end
    local tRangs = S.Config.Rangs or (SAdmin and SAdmin.Config and SAdmin.Config.AdminRanks)
    if istable(tRangs) then return tRangs[ply:GetUserGroup()] == true end
    return ply:IsAdmin()
end

-- Zones du corps (LastHitGroup)
S.Zones = {
    [HITGROUP_HEAD or 1] = "tête", [HITGROUP_CHEST or 2] = "torse", [HITGROUP_STOMACH or 3] = "ventre",
    [HITGROUP_LEFTARM or 4] = "bras gauche", [HITGROUP_RIGHTARM or 5] = "bras droit",
    [HITGROUP_LEFTLEG or 6] = "jambe gauche", [HITGROUP_RIGHTLEG or 7] = "jambe droite",
    [HITGROUP_GEAR or 10] = "équipement",
}

-- SteamID (STEAM_0:x:y, 7656..., [U:1:n] ou lien de profil) -> SteamID64 en texte, ou nil.
-- Jamais de calcul sur le nombre : un SteamID64 dépasse la précision des nombres Lua.
function S.VersSID64(s)
    s = string.Trim(tostring(s or ""))
    local p = string.match(s, "steamcommunity%.com/profiles/(%d+)")
    if p then s = p end
    if string.match(s, "^7656119%d%d%d%d%d%d%d%d%d%d$") then return s end
    local x, y = string.match(string.upper(s), "^STEAM_[0-5]:([01]):(%d+)$")
    if x then
        local r = util.SteamIDTo64("STEAM_0:" .. x .. ":" .. y)
        return (r and r ~= "0") and r or nil
    end
    local u = string.match(string.upper(s), "^%[?U:1:(%d+)%]?$")
    if u then
        local n = tonumber(u)
        if not n then return nil end
        local r = util.SteamIDTo64("STEAM_0:" .. (n % 2) .. ":" .. math.floor(n / 2))
        return (r and r ~= "0") and r or nil
    end
    return nil
end

-- Nom lisible d'une arme ou d'une cause (« @chute », « @vehicule »...)
local tNomsHL2 = {
    weapon_crowbar = "Pied-de-biche", weapon_stunstick = "Matraque électrique", weapon_pistol = "Pistolet 9 mm",
    weapon_357 = ".357 Magnum", weapon_smg1 = "SMG", weapon_ar2 = "Fusil à impulsion", weapon_shotgun = "Fusil à pompe",
    weapon_crossbow = "Arbalète", weapon_rpg = "Lance-roquettes", weapon_frag = "Grenade", weapon_physcannon = "Gravity gun",
    weapon_physgun = "Physgun", gmod_tool = "Toolgun", weapon_fists = "Poings", weapon_slam = "S.L.A.M.",
}
local tCauses = {
    ["@chute"] = "chute", ["@monde"] = "le décor", ["@vehicule"] = "véhicule", ["@prop"] = "prop",
    ["@feu"] = "feu", ["@explosion"] = "explosion", ["@noyade"] = "noyade", ["@soi"] = "lui-même", ["@pnj"] = "PNJ",
    ["@ecrase"] = "écrasé",
}
function S.NomArme(sClasse)
    if not sClasse or sClasse == "" then return "?" end
    if tCauses[sClasse] then return tCauses[sClasse] end
    if tNomsHL2[sClasse] then return tNomsHL2[sClasse] end
    local t = weapons.GetStored(sClasse)
    local n = t and t.PrintName
    if isstring(n) and n ~= "" and string.sub(n, 1, 1) ~= "#" then return n end
    return sClasse
end
]=])
A("addons/sunseteasy_svmod/lua/","svmod/cl_main.lua",[=[
-- @class SVMOD
-- @clientside

-- Enables or disables SVMod on the server.
-- @tparam boolean result True to enable, false to disable
function SVMOD:SetAddonState(value)
	if not value then
		value = false
	end

	net.Start("SV_SetAddonState")
	net.WriteBool(value)
	net.SendToServer()
end

hook.Add("InitPostEntity", "SV_GetAddonStateOnInitialSpawn", function()
	SVMOD:Load()
	net.Start("SV_GetAddonState")
	net.SendToServer()
end)

net.Receive("SV_SetAddonState", function()
	local state = net.ReadBool()

	if state == SVMOD.IsEnabled then
		return
	end

	SVMOD.IsEnabled = state

	HTTP({
		url = "https://api.svmod.com/get_version.php",
		method = "GET",
		parameters = {
			server = game.GetIPAddress()
		},
		success = function(code, body)
			if code == 200 then
				SVMOD.FCFG.LastVersion = body
			end
		end
	})

	if SVMOD.IsEnabled then
		SVMOD.CFG.Contributor.EnterpriseID = net.ReadUInt(16) -- max: 65535
		hook.Run("SV_Enabled")
	else
		hook.Run("SV_Disabled")
	end
end)

]=])
A("addons/sunseteasy_svmod/lua/","svmod/commands/cl_commands.lua",[=[
local commands = {
	["!Vcmod"] = true,
	["!vcmod"] = true,
	["/Vcmod"] = true,
	["/vcmod"] = true
}

hook.Add("OnPlayerChat", "SV_OpenMenu", function(ply, text)
	if commands[text] then
		if ply == LocalPlayer() then
			RunConsoleCommand("vcmod")
		end

		return true
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/compatibility/cl_compatibility.lua",[=[
-- (Le stub "vcmod" a été retiré : la commande vcmod ouvre désormais le menu.)]=])
A("addons/sunseteasy_svmod/lua/","svmod/compatibility/permission/sh_cami.lua",[=[
--[[
CAMI - Common Admin Mod Interface.
Copyright 2020 CAMI Contributors

Makes admin mods intercompatible and provides an abstract privilege interface
for third party addons.

Follows the specification on this page:
https://github.com/glua/CAMI/blob/master/README.md

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
]]

-- Version number in YearMonthDay format.
local version = 20201130

if CAMI and CAMI.Version >= version then return end

CAMI = CAMI or {}
CAMI.Version = version



local CAMI_PRIVILEGE = {}

function CAMI_PRIVILEGE:HasAccess(actor, target)
end

local usergroups = CAMI.GetUsergroups and CAMI.GetUsergroups() or {
	user = {
		Name = "user",
		Inherits = "user"
	},
	admin = {
		Name = "admin",
		Inherits = "user"
	},
	superadmin = {
		Name = "superadmin",
		Inherits = "admin"
	}
}

local privileges = CAMI.GetPrivileges and CAMI.GetPrivileges() or {}

function CAMI.RegisterUsergroup(usergroup, source)
	usergroups[usergroup.Name] = usergroup

	hook.Call("CAMI.OnUsergroupRegistered", nil, usergroup, source)
	return usergroup
end

function CAMI.UnregisterUsergroup(usergroupName, source)
	if not usergroups[usergroupName] then return false end

	local usergroup = usergroups[usergroupName]
	usergroups[usergroupName] = nil

	hook.Call("CAMI.OnUsergroupUnregistered", nil, usergroup, source)

	return true
end

function CAMI.GetUsergroups()
	return usergroups
end

function CAMI.GetUsergroup(usergroupName)
	return usergroups[usergroupName]
end

function CAMI.UsergroupInherits(usergroupName, potentialAncestor)
	repeat
		if usergroupName == potentialAncestor then return true end

		usergroupName = usergroups[usergroupName] and
						 usergroups[usergroupName].Inherits or
						 usergroupName
	until not usergroups[usergroupName] or
		  usergroups[usergroupName].Inherits == usergroupName

	-- One can only be sure the usergroup inherits from user if the
	-- usergroup isn't registered.
	return usergroupName == potentialAncestor or potentialAncestor == "user"
end

function CAMI.InheritanceRoot(usergroupName)
	if not usergroups[usergroupName] then return end

	local inherits = usergroups[usergroupName].Inherits
	while inherits ~= usergroups[usergroupName].Inherits do
		usergroupName = usergroups[usergroupName].Inherits
	end

	return usergroupName
end

function CAMI.RegisterPrivilege(privilege)
	privileges[privilege.Name] = privilege

	hook.Call("CAMI.OnPrivilegeRegistered", nil, privilege)

	return privilege
end

function CAMI.UnregisterPrivilege(privilegeName)
	if not privileges[privilegeName] then return false end

	local privilege = privileges[privilegeName]
	privileges[privilegeName] = nil

	hook.Call("CAMI.OnPrivilegeUnregistered", nil, privilege)

	return true
end

function CAMI.GetPrivileges()
	return privileges
end

function CAMI.GetPrivilege(privilegeName)
	return privileges[privilegeName]
end

-- Default access handler
local defaultAccessHandler = {["CAMI.PlayerHasAccess"] =
	function(_, actorPly, privilegeName, callback, targetPly, extraInfoTbl)
		-- The server always has access in the fallback
		if not IsValid(actorPly) then return callback(true, "Fallback.") end

		local priv = privileges[privilegeName]

		local fallback = extraInfoTbl and (
			not extraInfoTbl.Fallback and actorPly:IsAdmin() or
			extraInfoTbl.Fallback == "user" and true or
			extraInfoTbl.Fallback == "admin" and actorPly:IsAdmin() or
			extraInfoTbl.Fallback == "superadmin" and actorPly:IsSuperAdmin())


		if not priv then return callback(fallback, "Fallback.") end

		local hasAccess =
			priv.MinAccess == "user" or
			priv.MinAccess == "admin" and actorPly:IsAdmin() or
			priv.MinAccess == "superadmin" and actorPly:IsSuperAdmin()

		if hasAccess and priv.HasAccess then
			hasAccess = priv:HasAccess(actorPly, targetPly)
		end

		callback(hasAccess, "Fallback.")
	end,
	["CAMI.SteamIDHasAccess"] =
	function(_, _, _, callback)
		callback(false, "No information available.")
	end
}

function CAMI.PlayerHasAccess(actorPly, privilegeName, callback, targetPly,
extraInfoTbl)
	local hasAccess, reason = nil, nil
	local callback_ = callback or function(hA, r) hasAccess, reason = hA, r end

	hook.Call("CAMI.PlayerHasAccess", defaultAccessHandler, actorPly,
		privilegeName, callback_, targetPly, extraInfoTbl)

	if callback ~= nil then return end

	if hasAccess == nil then
		local err = [[The function CAMI.PlayerHasAccess was used to find out
		whether Player %s has privilege "%s", but an admin mod did not give an
		immediate answer!]]
		error(string.format(err,
			actorPly:IsPlayer() and actorPly:Nick() or tostring(actorPly),
			privilegeName))
	end

	return hasAccess, reason
end

function CAMI.GetPlayersWithAccess(privilegeName, callback, targetPly,
extraInfoTbl)
	local allowedPlys = {}
	local allPlys = player.GetAll()
	local countdown = #allPlys

	local function onResult(ply, hasAccess, _)
		countdown = countdown - 1

		if hasAccess then table.insert(allowedPlys, ply) end
		if countdown == 0 then callback(allowedPlys) end
	end

	for _, ply in ipairs(allPlys) do
		CAMI.PlayerHasAccess(ply, privilegeName,
			function(...) onResult(ply, ...) end,
			targetPly, extraInfoTbl)
	end
end

function CAMI.SteamIDHasAccess(actorSteam, privilegeName, callback,
targetSteam, extraInfoTbl)
	hook.Call("CAMI.SteamIDHasAccess", defaultAccessHandler, actorSteam,
		privilegeName, callback, targetSteam, extraInfoTbl)
end

function CAMI.SignalUserGroupChanged(ply, old, new, source)
	hook.Call("CAMI.PlayerUsergroupChanged", nil, ply, old, new, source)
end

function CAMI.SignalSteamIDUserGroupChanged(steamId, old, new, source)
	hook.Call("CAMI.SteamIDUsergroupChanged", nil, steamId, old, new, source)
end
]=])
A("addons/sunseteasy_svmod/lua/","svmod/compatibility/sh_compatiblity.lua",[=[
-- VC_VehCanEnter has compatibility issues that impact seats switch from inside a vehicle.
function SVMOD:Compatiblity_VCMod_Seat_Fix()
	hook.Remove("CanPlayerEnterVehicle", "VC_VehCanEnter")
end

-- Players scrubbing vehicles could get killed without this fix.
hook.Add("EntityTakeDamage", "SV_CollisionFix", function(target, dmg)
	if target:IsPlayer() and dmg:GetAttacker() == game.GetWorld() and dmg:GetDamageType() == 1 then
		dmg:SetDamage(0)
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/compatibility/sh_vcmod.lua",[=[
hook.Add("SV_Enabled", "SV_VCModCompatibility", function()
	if VCMOD then
		return
	end

	function SVMOD.Metatable:VC_fuelGet(percent)
		if percent then
			return self:SV_GetPercentFuel()
		else
			return self:SV_GetFuel()
		end
	end
	function SVMOD.Metatable:VC_GetFuel(percent)
		return self:VC_fuelGet(percent)
	end

	function SVMOD.Metatable:VC_getHealth(percent)
		if CLIENT or percent then
			return self:SV_GetPercentHealth()
		else
			return self:SV_GetHealth()
		end
	end
	function SVMOD.Metatable:VC_GetHealth(percent)
		return self:VC_getHealth(percent)
	end

	function SVMOD.Metatable:VC_getHealthMax()
		return self:SV_GetMaxHealth()
	end
	function SVMOD.Metatable:VC_GetMaxHealth()
		return self:VC_getHealthMax()
	end

	function SVMOD.Metatable:VC_getDamagedParts()
		return {}
	end
	function SVMOD.Metatable:VC_GetDamagedParts()
		return self:VC_getDamagedParts()
	end

	function VC_getSettings()
		SVMOD:PrintConsole(SVMOD.LOG.Error, "VC_getSettings called! This may generate errors because the SVMod cannot return the VCMod configuration file.")
	end
end)
]=])
A("addons/sunseteasy_svmod/lua/","svmod/config/cl_config.lua",[=[
SVMOD.CFG = {}

SVMOD.CFG.Lights = {
	DrawProjectedLights = true,
	DrawShadows = false,
	DisableBlinkersOnTurn = true
}

SVMOD.CFG.Damage = {
	DrawSmoke = true
}

SVMOD.CFG.Sounds = {
	Horn = 0.3,
	Siren = 0.3
}

SVMOD.CFG.Contributor = {
	EnterpriseID = 0,
	IsEnabled = false,
	Key = ""
}]=])
A("addons/sunseteasy_svmod/lua/","svmod/config/sh_config.lua",[=[
SVMOD.FCFG = {}

-- FCFG for File Configuration
-- The configurations in this table are not saved to a file.

SVMOD.FCFG.Version = "1.5.2"
SVMOD.FCFG.FileVersion = "1.5.2"
-- Nom du fichier de config CLIENT uniquement (indépendant de la config serveur).
-- Changé pour repartir sur des raccourcis/défauts propres après la refonte
-- (verrou sur N, suppression du LSHIFT) sans casser les configs existantes.
SVMOD.FCFG.ClientFileVersion = "sunset_1"
SVMOD.FCFG.DataVersion = 2
SVMOD.FCFG.LastVersion = "?" -- Do not change

SVMOD.FCFG.ShortcutTime = 0.3

SVMOD.FCFG.BlacklistedModels = {
	["models/nova/airboat_seat.mdl"] = true,
	["models/nova/chair_office02.mdl"] = true,
	["models/props_phx/carseat2.mdl"] = true,
	["models/props_phx/carseat3.mdl"] = true,
	["models/props_phx/carseat2.mdl"] = true,
	["models/nova/chair_plastic01.mdl"] = true,
	["models/nova/jeep_seat.mdl"] = true,
	["models/nova/chair_wood01.mdl"] = true,
	["models/nova/chair_office01.mdl"] = true,
	["models/vehicles/prisoner_pod_inner.mdl"] = true,
	["models/nova/jalopy_seat.mdl"] = true
}

SVMOD.FCFG.ConflictList = {
	{
		Name = "VCMod Main",
		Variable = "vcmod_main"
	},
	{
		Name = "Novacars",
		Variable = "NOVA_Config"
	}
}

function SVMOD:Load()
	local config
	if SERVER then
		config = file.Read("svmod/server_" .. string.Replace(SVMOD.FCFG.FileVersion, ".", "_") .. ".txt")
	else
		config = file.Read("svmod/client_" .. SVMOD.FCFG.ClientFileVersion .. ".txt")
	end

	if config then
		config = util.JSONToTable(config)

		if config then
			self.CFG = config

			if SERVER then
				self.CFG.Others.HUDColor = Color(self.CFG.Others.HUDColor.r, self.CFG.Others.HUDColor.g, self.CFG.Others.HUDColor.b)
			elseif self.CFG.Shortcuts then
				-- CLIENT : on ne restaure les touches que si la structure des
				-- raccourcis n'a pas changé (sinon décalage). Un nombre différent
				-- = ancienne config -> on garde les touches par défaut.
				if #self.CFG.Shortcuts == #self.Shortcuts then
					for i, s in ipairs(self.CFG.Shortcuts) do
						if self.Shortcuts[i] then
							self.Shortcuts[i].Key = s
						end
					end
				end
			end
		end
	else
		if SERVER then
			if file.Exists("svmod/server_1_5_0.txt", "DATA") then
				self.CFG = util.JSONToTable(file.Read("svmod/server_1_5_0.txt"))
				self.CFG.Seats.AllowWeaponsInVehicle = self.CFG.Others.IsWeaponsEnabled
				self.CFG.Others.IsWeaponsEnabled = nil
				self.CFG.Others.TimeDeploySpikeStrips = 5
				SVMOD:Save()
				SVMOD:PrintConsole(SVMOD.LOG.Info, "Configuration file server-side converted from 1.5.0 to 1.5.2.")
				return
			elseif file.Exists("svmod/server_1_4_0.txt", "DATA") then
				self.CFG = util.JSONToTable(file.Read("svmod/server_1_4_0.txt"))
				self.CFG.Seats.AllowWeaponsInVehicle = false
				self.CFG.Others.IsWeaponsEnabled = nil
				self.CFG.Others.TimeDeploySpikeStrips = 5
				SVMOD:Save()
				SVMOD:PrintConsole(SVMOD.LOG.Info, "Configuration file server-side converted from 1.4 to 1.5.2.")
				return
			elseif file.Exists("svmod/server_1_3_2.txt", "DATA") then
				self.CFG = util.JSONToTable(file.Read("svmod/server_1_3_2.txt"))
				self.CFG.Damage.WheelShotMultiplier = 1
				self.CFG.Damage.WheelCollisionMultiplier = 1
				self.CFG.Damage.TimeBeforeWheelIsPunctured = 60
				self.CFG.Others = {
					IsHUDEnabled = true,
					HUDPositionX = 0.21,
					HUDPositionY = 0.92,
					HUDSize = 90,
					HUDColor = Color(178, 95, 245),
					CustomSuspension = 0,
					IsWeaponsEnabled = false
				}
				self.CFG.Seats.AllowWeaponsInVehicle = false
				self.CFG.Others.TimeDeploySpikeStrips = 5
				SVMOD:Save()
				SVMOD:PrintConsole(SVMOD.LOG.Info, "Configuration file server-side converted from 1.3 to 1.5.2.")
				return
			end
		elseif CLIENT then
			if file.Exists("svmod/client_1_5_0.txt", "DATA") then
				self.CFG = util.JSONToTable(file.Read("svmod/client_1_5_0.txt"))
				SVMOD:Save()
				SVMOD:PrintConsole(SVMOD.LOG.Info, "Configuration file client-side converted from 1.5.0 to 1.5.2.")
				return
			elseif file.Exists("svmod/client_1_4_0.txt", "DATA") then
				self.CFG = util.JSONToTable(file.Read("svmod/client_1_4_0.txt"))
				SVMOD:Save()
				SVMOD:PrintConsole(SVMOD.LOG.Info, "Configuration file client-side converted from 1.4 to 1.5.2.")
				return
			elseif file.Exists("svmod/client_1_3_2.txt", "DATA") then
				self.CFG = util.JSONToTable(file.Read("svmod/client_1_3_2.txt"))
				SVMOD:Save()
				SVMOD:PrintConsole(SVMOD.LOG.Info, "Configuration file client-side converted from 1.3 to 1.5.2.")
				return
			end
		end

		if SERVER then
			hook.Add("PlayerInitialSpawn", "SV_SendWelcomeGUI", function(ply)
				timer.Simple(10, function()
					if game.SinglePlayer() or ply:IsSuperAdmin() then
						hook.Remove("PlayerInitialSpawn", "SV_SendWelcomeGUI")
						net.Start("SV_WelcomeGUI")
						net.Send(ply)
					end
				end)
			end)
		end

		SVMOD:Save()
	end
end

function SVMOD:Save()
	local cfg = table.Copy(self.CFG)

	if SERVER then
		file.Write("svmod/server_" .. string.Replace(SVMOD.FCFG.FileVersion, ".", "_") .. ".txt", util.TableToJSON(cfg))
	else
		-- Save shortcuts
		cfg.Shortcuts = {}
		for i, s in ipairs(self.Shortcuts) do
			cfg.Shortcuts[i] = s.Key
		end

		-- Disable contributor mode
		cfg.Contributor.IsEnabled = false

		-- Do not save enterprise ID client-side
		cfg.Contributor.EnterpriseID = nil

		file.Write("svmod/client_" .. SVMOD.FCFG.ClientFileVersion .. ".txt", util.TableToJSON(cfg))
	end
end
]=])
A("addons/sunseteasy_svmod/lua/","svmod/data/sh_checker.lua",[=[
-- @class SVMOD
-- @shared

-- Checks the data types of the input.
-- @tparam table data Data to check
-- @treturn string result Error if problem found, nil if no problem found
-- @internal
function SVMOD:Data_Check(x)
	if not x then
		return "DATA"
	end
	local function checkLights(x)
		if not istable(x) then
			return ""
		end

		for i, v in ipairs(x) do
			if v.Sprite then
				if v.ActiveTime and not isnumber(v.ActiveTime) then
					return "Sprite[" .. i .. "].ActiveTime"
				elseif v.Color and (not v.Color.r or not v.Color.g or not v.Color.b or not v.Color.a) then
					return "Sprite[" .. i .. "].Color"
				elseif v.Height and not isnumber(v.Width) then
					return "Sprite[" .. i .. "].Height"
				elseif v.HiddenTime and not isnumber(v.HiddenTime) then
					return "Sprite[" .. i .. "].HiddenTime"
				elseif v.Position and not isvector(v.Position) then
					return "Sprite[" .. i .. "].Position"
				elseif v.Width and not isnumber(v.Width) then
					return "Sprite[" .. i .. "].Width"
				end
			elseif v.SpriteLine then
				if v.Color and (not v.Color.r or not v.Color.g or not v.Color.b or not v.Color.a) then
					return "Sprite[" .. i .. "].Color"
				elseif v.Width and not isnumber(v.Width) then
					return "Sprite[" .. i .. "].Height"
				elseif v.Count and not isnumber(v.Count) then
					return "Sprite[" .. i .. "].Count"
				elseif v.Position1 and not isvector(v.Position1) then
					return "Sprite[" .. i .. "].Position1"
				elseif v.Position2 and not isvector(v.Position2) then
					return "Sprite[" .. i .. "].Position2"
				elseif v.Position3 and not isvector(v.Position3) then
					return "Sprite[" .. i .. "].Position3"
				elseif v.Width and not isnumber(v.Width) then
					return "Sprite[" .. i .. "].Width"
				end
			elseif v.ProjectedTexture then
				if v.Angles and not isvector(v.Angles) then
					return "Sprite[" .. i .. "].Angles"
				elseif v.Color and (not v.Color.r or not v.Color.g or not v.Color.b or not v.Color.a) then
					return "Sprite[" .. i .. "].Color"
				elseif v.FOV and not isnumber(v.FOV) then
					return "Sprite[" .. i .. "].FOV"
				elseif v.Position and not isvector(v.Position) then
					return "Sprite[" .. i .. "].Position"
				elseif v.Size and not isnumber(v.Size) then
					return "Sprite[" .. i .. "].Size"
				end
			end
		end

		return nil
	end

	local function checkParts(x)
		if not istable(x) then
			return ""
		end

		for i, v in ipairs(x) do
			if v.Angles and not isangle(v.Angles) then
				return "Sprite[" .. i .. "].Angles"
			elseif v.Health and not isnumber(v.Health) then
				return "Sprite[" .. i .. "].Health"
			elseif v.LastLerp and not isnumber(v.LastLerp) then
				return "Sprite[" .. i .. "].LastLerp"
			elseif v.Position and not isvector(v.Position) then
				return "Sprite[" .. i .. "].Position"
			elseif v.StartLerp and not isnumber(v.StartLerp) then
				return "Sprite[" .. i .. "].StartLerp"
			end
		end

		return nil
	end

	local function checkSeats(x)
		if not istable(x) then
			return false
		end

		for i, v in ipairs(x) do
			if not isangle(v.Angles) then
				return "Sprite[" .. i .. "].Angles"
			elseif not isvector(v.Position) then
				return "Sprite[" .. i .. "].Position"
			end
		end

		return nil
	end

	if not x.Author then
		return "DATA.Author"
	else
		if not isstring(x.Author.Name) then
			return "DATA.Author.Name"
		elseif not isstring(x.Author.SteamID64) then
			return "DATA.Author.SteamID64"
		end
	end

	if not isnumber(x.Timestamp) then
		return "DATA.Timestamp"
	end

	if not x.Back then
		return "DATA.Back"
	else
		local brakeLights = checkLights(x.Back.BrakeLights)
		local reversingLights = checkLights(x.Back.ReversingLights)
		if brakeLights then
			return "DATA.Back.BrakeLights." .. brakeLights
		elseif reversingLights then
			return "DATA.Back.ReversingLights." .. reversingLights
		end
	end

	if not x.Blinkers then
		return "DATA.Blinkers"
	else
		local leftLights = checkLights(x.Blinkers.LeftLights)
		local rightLights = checkLights(x.Blinkers.RightLights)
		if leftLights then
			return "DATA.Blinkers.LeftLights." .. leftLights
		elseif rightLights then
			return "DATA.Blinkers.RightLights." .. rightLights
		end
	end

	if not x.FlashingLights then
		return "DATA.FlashingLights"
	else
		local flashingLights = checkLights(x.FlashingLights)
		if flashingLights then
			return "DATA.FlashingLights." .. flashingLights
		end
	end

	if not x.Fuel then
		return "DATA.Fuel"
	else
		if x.Fuel.Capacity and not isnumber(x.Fuel.Capacity) then
			return "DATA.Fuel.Capacity"
		elseif x.Fuel.Consumption and not isnumber(x.Fuel.Consumption) then
			return "DATA.Fuel.Consumption"
		elseif not istable(x.Fuel.GasTank) then
			return "DATA.Fuel.GasTank"
		end

		for i, v in ipairs(x.Fuel.GasTank) do
			if not istable(v.GasHole) then
				return "DATA.Fuel.GasTank.GasHole"
			elseif v.Position and not isvector(v.GasHole.Position) then
				return "DATA.Fuel.GasTank.GasHole.Position"
			elseif v.Angles and not isangle(v.GasHole.Angles) then
				return "DATA.Fuel.GasTank.GasHole.Angles"
			elseif not istable(v.GasolinePistol) then
				return "DATA.Fuel.GasTank.GasolinePistol"
			elseif v.GasolinePistol.Position and not isvector(v.GasolinePistol.Position) then
				return "DATA.Fuel.GasTank.GasolinePistol.Position"
			elseif v.GasolinePistol.Angles and not isangle(v.GasolinePistol.Angles) then
				return "DATA.Fuel.GasTank.GasolinePistol.Angles"
			end
		end
	end

	if not x.Headlights then
		return "DATA.Headlights"
	else
		local headlights = checkLights(x.Headlights)
		if headlights then
			return "DATA.Headlights." .. headlights
		end
	end

	if not x.Parts then
		return "DATA.Parts"
	else
		local parts = checkParts(x.Parts)
		if parts then
			return "DATA.Parts." .. parts
		end
	end

	if not x.Seats then
		return "DATA.Seats"
	else
		local seats = checkSeats(x.Seats)
		if seats then
			return "DATA.Seats." .. seats
		end
	end

	if not x.Sounds then
		return "DATA.Sounds"
	else
		if x.Sounds.Blinkers and not isstring(x.Sounds.Blinkers) then
			return "DATA.Sounds.Blinkers"
		elseif x.Sounds.Horn and not isstring(x.Sounds.Horn) then
			return "DATA.Sounds.Horn"
		elseif x.Sounds.Reversing and not isstring(x.Sounds.Reversing) then
			return "DATA.Sounds.Reversing"
		elseif x.Sounds.Siren and not isstring(x.Sounds.Siren) then
			return "DATA.Sounds.Siren"
		end
	end

	return nil
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/data/sh_data.lua",[=[
-- @class SVMOD
-- @shared

local function getDataPath(model)
	return "svmod/" .. string.Replace(model, "/", "_") .. ".txt"
end

-- Gets the data of a vehicle.
-- @tparam string model Vehicle model
-- @treturn table Data of a vehicle
-- @internal
function SVMOD:GetData(model)
	if self.Data then
		return self.Data[string.lower(model)]
	end
	return nil
end

-- Updates vehicle data. SVMod will contact the web server
-- to get the latest releases.
-- @tparam function callback Function callback
-- @internal
function SVMOD:Data_Update(fun)
	self.Data = {}

	if not file.IsDir("svmod", "DATA") then
		file.CreateDir("svmod")
	end

	local vehicles = {}
	for _, veh in ipairs(SVMOD:GetVehicleList()) do
		local filePath = getDataPath(veh.Model)

		local CRC = ""
		if file.Exists(filePath, "DATA") then
			CRC = util.CRC(file.Read(filePath, "DATA"))
		end
		table.insert(vehicles, {
			model = veh.Model,
			crc = CRC
		})
	end

	HTTP({
		url = "https://api.svmod.com/get_vehicles_new.php",
		method = "POST",
		body = util.TableToJSON({
			version = SVMOD.FCFG.DataVersion,
			enterpriseID = SVMOD.CFG.Contributor.EnterpriseID,
			vehicles = vehicles
		}),
		success = function(code, body)
			if code == 200 then
				local createdCount = 0
				local updatedCount = 0

				local JSON = util.JSONToTable(body)

				for _, veh in pairs(JSON) do
					local filePath = getDataPath(string.lower(veh["model"]))

					if file.Exists(filePath, "DATA") then
						updatedCount = updatedCount + 1
					else
						createdCount = createdCount + 1
					end

					file.Write(filePath, veh["json"])
				end

				SVMOD.VehicleDataUpdateTime = os.time()
				SVMOD:PrintConsole(SVMOD.LOG.Info, "Updater: " .. createdCount .. " added vehicle" .. self:AddPlurial(createdCount) .. ", " .. updatedCount .. " updated vehicle" .. self:AddPlurial(updatedCount) .. ".")
			else
				SVMOD:PrintConsole(SVMOD.LOG.Alert, "Updater: server responding with code " .. code .. ".")
			end

			self:Data_Load(fun)
		end,
		failed = function()
			SVMOD:PrintConsole(SVMOD.LOG.Alert, "Updater: server not responding.")

			self:Data_Load(fun)
		end
	})
end

local function temp_angleToAngles(x)
	for k, v in pairs(x) do
		if istable(v) then
			temp_angleToAngles(v)
		elseif k == "Angle" then
			x["Angles"] = v
			x[k] = nil
		end
	end
end
--
--local function temp_fuelpump(data)
--	if data.Fuel.GasTank.Angles then
--		local pos = data.Fuel.GasTank.Position
--		local ang = data.Fuel.GasTank.Angles
--
--		if data.Fuel.GasolinePistol then
--			data.Fuel.GasTank = {
--				{
--					GasHole = {
--						Position = pos,
--						Angles = ang
--					},
--					GasolinePistol = {
--						Position = data.Fuel.GasolinePistol.Position,
--						Angles = data.Fuel.GasolinePistol.Angles
--					}
--				}
--			}
--		else
--			data.Fuel.GasTank = {
--				{
--					GasHole = {
--						Position = pos,
--						Angles = ang
--					}
--				}
--			}
--		end
--	end
--end

local function temp_partType(data)
	for _, part in ipairs(data.Parts) do
		if not part.Type then
			part.Type = "engine"
		end
	end
end

-- Loads vehicle data.
-- @tparam function callback Function callback
-- @internal
function SVMOD:Data_Load(fun)
	for _, veh in ipairs(SVMOD:GetVehicleList()) do
		local model = string.lower(veh.Model)
		if file.Exists(getDataPath(model), "DATA") then
			local JSON = util.JSONToTable(file.Read(getDataPath(model), "DATA"))

			temp_angleToAngles(JSON)
			--temp_fuelpump(JSON)
			temp_partType(JSON)

			local checkResult = SVMOD:Data_Check(JSON)
			if checkResult == nil then
				self.Data[model] = JSON
			else
				SVMOD:PrintConsole(SVMOD.LOG.Alert, veh.Model .. " cannot be loaded, syntax error on " .. checkResult)
			end
		end
	end

	local importedCount = table.Count(self.Data)
	local incompatibleCount = table.Count(SVMOD:GetVehicleList()) - importedCount

	SVMOD:PrintConsole(SVMOD.LOG.Info, "Loader: " .. importedCount .. " loaded vehicle" .. self:AddPlurial(importedCount) .. ", " .. incompatibleCount .. " incompatible vehicle" .. self:AddPlurial(incompatibleCount) .. ".")

	-- Sunset : demande au serveur les configs qui manquent au joueur (voir la fin du fichier)
	if CLIENT and self.Sync_Demander then
		self:Sync_Demander()
	end

	if fun then
		fun()
	end
end

-- =====================================================================
-- Sunset (10/12/2026) : envoi des configs du serveur aux joueurs.
-- SVMod ne charge que les configs du data/svmod de chaque PC et celles
-- du site api.svmod.com (véhicules envoyés avec l'éditeur en jeu). Une
-- config posée à la main dans le data/svmod du serveur (véhicules de
-- police portés de GTA) n'arrivait donc jamais chez les joueurs : ni
-- gyrophares ni places passager pour eux.
-- Le serveur envoie la liste de ses configs avec leur CRC ; le joueur
-- demande celles qui lui manquent ou qui diffèrent, les écrit dans son
-- data/svmod et les charge tout de suite, sans reconnexion.
-- =====================================================================

local SYNC_MAX_OCTETS = 60000 -- une config compressée par message net
local SYNC_DELAI = 5 -- secondes minimum entre deux demandes d'un joueur

if SERVER then
	util.AddNetworkString("SV_Sunset_SyncListe")
	util.AddNetworkString("SV_Sunset_SyncDemande")
	util.AddNetworkString("SV_Sunset_SyncFichier")

	local cache, cacheDate = {}, -math.huge

	-- Sunset (10/12/2026) : une config posée dans le data/svmod du serveur
	-- après le démarrage (ex. Lamborghini Sterrato, qui n'en avait pas et
	-- était donc invincible) est chargée ici, sans redémarrage. Les voitures
	-- de ce modèle déjà sorties la prennent tout de suite.
	local function chargerNouvellesConfigs()
		if not SVMOD.Data then return end

		for _, v in ipairs(SVMOD:GetVehicleList()) do
			local model = string.lower(v.Model or "")
			if model ~= "" and not SVMOD.Data[model] and file.Exists(getDataPath(model), "DATA") then
				local JSON = util.JSONToTable(file.Read(getDataPath(model), "DATA") or "")
				if JSON then
					temp_angleToAngles(JSON)
					temp_partType(JSON)

					if SVMOD:Data_Check(JSON) == nil then
						SVMOD.Data[model] = JSON
						SVMOD:PrintConsole(SVMOD.LOG.Info, "Nouvelle config chargée : " .. model)

						for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
							if IsValid(veh) and not veh.SV_Data and string.lower(veh:GetModel()) == model then
								SVMOD:LoadVehicle(veh)
							end
						end
					end
				end
			end
		end
	end

	-- Sunset (15/12/2026) : model -> { crc, data } déjà compressé (data = false : trop gros pour un
	-- message). Recompresser les 72 configs à chaque arrivée d'un joueur bloquait le serveur ~34 ms ;
	-- une config n'est plus compressée que si son contenu a changé.
	local compresse = {}

	-- model -> { crc, data compressée }, relu au plus une fois par minute
	local function configsServeur()
		if SysTime() - cacheDate < 60 then
			return cache
		end

		chargerNouvellesConfigs()

		cache = {}
		for model, _ in pairs(SVMOD.Data or {}) do
			local contenu = file.Read(getDataPath(model), "DATA")
			if contenu then
				local crc = util.CRC(contenu)
				local c = compresse[model]
				if not c or c.crc ~= crc then
					local data = util.Compress(contenu)
					c = { crc = crc, data = data and #data <= SYNC_MAX_OCTETS and data or false }
					compresse[model] = c
				end
				if c.data then
					cache[model] = c
				end
			end
		end
		cacheDate = SysTime()

		return cache
	end

	local function tropTot(ply, cle)
		local maintenant = SysTime()
		if ply[cle] and maintenant - ply[cle] < SYNC_DELAI then
			return true
		end
		ply[cle] = maintenant
		return false
	end

	net.Receive("SV_Sunset_SyncListe", function(_, ply)
		if tropTot(ply, "SV_SunsetSyncListe") then return end

		local configs = configsServeur()

		net.Start("SV_Sunset_SyncListe")
		net.WriteUInt(table.Count(configs), 16)
		for model, c in pairs(configs) do
			net.WriteString(model)
			net.WriteString(c.crc)
		end
		net.Send(ply)
	end)

	net.Receive("SV_Sunset_SyncDemande", function(_, ply)
		if tropTot(ply, "SV_SunsetSyncDemande") then return end

		local configs = configsServeur()
		local n = math.min(net.ReadUInt(16), 1000)

		local envoi, vu = 0, {}
		for _ = 1, n do
			local model = net.ReadString()
			local c = configs[model]
			if c and not vu[model] then -- SUNSET 22/12/2026 : chaque config une seule fois par demande
				vu[model] = true
				envoi = envoi + 1
				-- un fichier toutes les 0,05 s pour ne pas saturer le joueur
				timer.Simple(envoi * 0.05, function()
					if not IsValid(ply) then return end

					net.Start("SV_Sunset_SyncFichier")
					net.WriteString(model)
					net.WriteUInt(#c.data, 16)
					net.WriteData(c.data, #c.data)
					net.Send(ply)
				end)
			end
		end
	end)
else -- CLIENT
	function SVMOD:Sync_Demander()
		net.Start("SV_Sunset_SyncListe")
		net.SendToServer()
	end

	net.Receive("SV_Sunset_SyncListe", function()
		local manquants = {}

		for _ = 1, net.ReadUInt(16) do
			local model = net.ReadString()
			local crc = net.ReadString()

			local chemin = getDataPath(model)
			local crcLocal = ""
			if file.Exists(chemin, "DATA") then
				crcLocal = util.CRC(file.Read(chemin, "DATA") or "")
			end

			if crcLocal ~= crc then
				table.insert(manquants, model)
			end
		end

		if #manquants == 0 then return end

		net.Start("SV_Sunset_SyncDemande")
		net.WriteUInt(#manquants, 16)
		for _, model in ipairs(manquants) do
			net.WriteString(model)
		end
		net.SendToServer()
	end)

	net.Receive("SV_Sunset_SyncFichier", function()
		local model = string.lower(net.ReadString())
		local taille = net.ReadUInt(16)
		local contenu = util.Decompress(net.ReadData(taille))

		if not contenu or not SVMOD.Data then return end

		local JSON = util.JSONToTable(contenu)
		if not JSON then return end

		temp_angleToAngles(JSON)
		temp_partType(JSON)

		if SVMOD:Data_Check(JSON) ~= nil then
			SVMOD:PrintConsole(SVMOD.LOG.Alert, model .. " reçu du serveur mais invalide.")
			return
		end

		if not file.IsDir("svmod", "DATA") then
			file.CreateDir("svmod")
		end
		file.Write(getDataPath(model), contenu)

		SVMOD.Data[model] = JSON

		-- Les véhicules déjà sortis prennent la config tout de suite
		for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
			if IsValid(veh) and not veh.SV_Data and string.lower(veh:GetModel()) == model then
				SVMOD:LoadVehicle(veh)
			end
		end
	end)

	-- Lors d'un refresh Lua, les joueurs déjà connectés se synchronisent
	-- (délai au hasard pour ne pas tous demander en même temps)
	if SVMOD.Data then
		timer.Simple(math.Rand(2, 20), function()
			if SVMOD.Data then
				SVMOD:Sync_Demander()
			end
		end)
	end
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/fuel/cl_fuel.lua",[=[
-- @class SV_Vehicle
-- @clientside

net.Receive("SV_SetFuel", function()
	local Vehicle = net.ReadEntity()

	if SVMOD:IsVehicle(Vehicle) then
		Vehicle.SV_Fuel = net.ReadFloat()
	end
end)

net.Receive("SV_SetMaxFuel", function()
	local Vehicle = net.ReadEntity()

	if SVMOD:IsVehicle(Vehicle) then
		Vehicle.SV_MaxFuel = net.ReadFloat()
	end
end)

net.Receive("SV_GetFuel", function()
	local Vehicle = net.ReadEntity()

	if SVMOD:IsVehicle(Vehicle) then
		Vehicle.SV_Fuel = net.ReadFloat()
		Vehicle.SV_MaxFuel = net.ReadFloat()
	end
end)

-- Displays the interface to view a vehicle's fuel level.
function SVMOD.Metatable:SV_ShowFillingHUD()
	local lastLerp, startLerp
	-- SUNSET PERF 22/12/2026 : nom garde (voiture supprimee : EntIndex change et le hook restait branche)
	local nom = "SV_FillingHUD_" .. self:EntIndex()

	hook.Add("PostDrawTranslucentRenderables", nom, function(bDepth, bSky)
		if bDepth or bSky then return end
		if not SVMOD:IsVehicle(self) then
			hook.Remove("PostDrawTranslucentRenderables", nom)
			return
		end

		local fuel = self:SV_GetFuel()
		local maxFuel = self:SV_GetMaxFuel()
		local percent = fuel / maxFuel

		if not startLerp or not lastLerp then
			lastLerp = percent
			startLerp = SysTime()
		end

		if SysTime() < startLerp or SysTime() - startLerp > 0.02 then
			startLerp = SysTime()
		end

		lastLerp = Lerp(SysTime() - startLerp, lastLerp, percent)

		local col = Color(255, 255, 0)
		if lastLerp > 0.5 then
			col.r = math.floor(255 - (lastLerp * 200 - 100) * 255 / 100)
		else
			col.g = math.floor((lastLerp * 200) * 255 / 100)
		end

		for _, v in ipairs(self.SV_Data.Fuel.GasTank) do
			local pos = self:LocalToWorld(v.GasHole.Position or Vector(0, 0, 0))
			local ang = SVMOD:RotateAroundAxis(self:GetAngles(), v.GasHole.Angles or Angle(0, 0, 0))

			cam.Start3D2D(pos, ang, 0.05)
				draw.RoundedBox(20, 0, 0, 70, 200, ColorAlpha(col, 100))
				if fuel > 0 then
					draw.RoundedBox(20, 0, 200 - (200 * lastLerp), 70, 200 * lastLerp, col)
				end
				draw.DrawText(math.Round(lastLerp * 100) .. "%", "SVModFont", 35, math.Clamp(200 - 200 * lastLerp, 5, 180), Color(0, 0, 0), TEXT_ALIGN_CENTER)
			cam.End3D2D()
			end
	end)
end

-- Hides the interface to view a vehicle's fuel level.
function SVMOD.Metatable:SV_HideFillingHUD()
	hook.Remove("PostDrawTranslucentRenderables", "SV_FillingHUD_" .. self:EntIndex())
end

net.Receive("SV_StartFilling", function()
	local veh = net.ReadEntity()

	if SVMOD:IsVehicle(veh) then
		-- veh.SV_FillingSound = CreateSound(veh, "svmod/fuel/fill-up.wav")
		-- veh.SV_FillingSound:Play()

		veh:SV_ShowFillingHUD()
	end
end)

net.Receive("SV_StopFilling", function()
	local veh = net.ReadEntity()

	if SVMOD:IsVehicle(veh) then
		-- veh.SV_FillingSound:Stop()

		veh:SV_HideFillingHUD()
	end
end)

net.Receive("SV_Settings_SetPriceFuelPump", function()
	local ent = net.ReadEntity()
	local value = net.ReadUInt(9) -- max: 511

	local frame = vgui.Create("DFrame")
	frame:SetSize(300, 110)
	frame:Center()
	frame:ShowCloseButton(false)
	frame:SetTitle("")
	frame.Paint = function(self, w, h)
		surface.SetDrawColor(18, 25, 31)
		surface.DrawRect(0, 0, w, h)

		surface.SetDrawColor(178, 95, 245)
		surface.DrawRect(0, 0, w, 4)
	end
	frame:MakePopup()

	local slide = SVMOD:CreateNumSlidePanel(frame, language.GetPhrase("svmod.fuel.price"), function(val)
		value = math.Round(val)
	end)
	slide:SetValue(value)
	slide:SetMaxValue(500)
	slide:SetUnit("u")

	local button = SVMOD:CreateButton(frame, language.GetPhrase("svmod.close"), function()
		frame:Close()

		net.Start("SV_Settings_SetPriceFuelPump")
		net.WriteEntity(ent)
		net.WriteUInt(value, 9) -- max: 511
		net.SendToServer()
	end)
	button:Dock(BOTTOM)
	button:SetSize(0, 30)
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/fuel/sh_fuel.lua",[=[
-- @class SV_Vehicle
-- @shared

hook.Add("SV_LoadVehicle", "SV_LoadVehicle_Fuel", function(veh)
	veh.SV_MaxFuel = veh.SV_Data.Fuel.Capacity or 50
	veh.SV_Fuel = veh.SV_MaxFuel
end)

-- Gets the vehicle fuel in liters.
-- @tparam number fuel Fuel in liters
function SVMOD.Metatable:SV_GetFuel()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_Fuel
	end
	return self.SV_Fuel
end

-- Gets the vehicle maximum fuel in liters.
-- @tparam number maxFuel Maximum fuel in liters
function SVMOD.Metatable:SV_GetMaxFuel()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_MaxFuel
	end
	return self.SV_MaxFuel
end

-- Gets the vehicle fuel as a percentage.
-- @tparam number percentFuel Fuel in percentage
function SVMOD.Metatable:SV_GetPercentFuel()
	local MaxFuel = self:SV_GetMaxFuel()
	if MaxFuel == 0 then
		return 0
	end

	return self:SV_GetFuel() / MaxFuel * 100
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/cl_circles.lua",[=[
if SERVER then return false end

local _R = debug.getregistry()
if _R.SVMODCircles then return _R.SVMODCircles end

local CIRCLE = {}
CIRCLE.__index = CIRCLE

CIRCLE_FILLED = 0
CIRCLE_OUTLINED = 1
CIRCLE_BLURRED = 2

local New
do
	local err_number = "bad argument #%i to 'New' (number expected, got %s)"

	function New(t, r, x, y, ...)
		assert(isnumber(t), string.format(err_number, 1, type(t)))
		assert(isnumber(r), string.format(err_number, 2, type(r)))
		assert(isnumber(x), string.format(err_number, 3, type(x)))
		assert(isnumber(y), string.format(err_number, 4, type(y)))

		local circle = setmetatable({}, CIRCLE)

		circle:SetType(t)
		circle:SetRadius(r)
		circle:SetX(x)
		circle:SetY(y)

		circle:SetVertices({ Count = 0 })

		if t == CIRCLE_OUTLINED then
			local outline_width = ...
			assert(outline_width == nil or isnumber(outline_width), string.format(err_number, 5, type(outline_width)))

			circle:SetOutlineWidth(outline_width)
		elseif t == CIRCLE_BLURRED then
			local blur_layers, blur_density = ...
			assert(blur_layers == nil or isnumber(blur_layers), string.format(err_number, 5, type(blur_layers)))
			assert(blur_density == nil or isnumber(blur_density), string.format(err_number, 6, type(blur_density)))

			circle:SetBlurLayers(blur_layers)
			circle:SetBlurDensity(blur_density)
		end

		return circle
	end
end

local RotateVertices
do
	local err_table = "bad argument #1 to 'RotateVertices' (table expected, got %s)"
	local err_number = "bad argument #%i to 'RotateVertices' (number expected, got %s)"

	function RotateVertices(vertices, ox, oy, rotation, rotate_uv)
		assert(istable(vertices), string.format(err_table, type(vertices)))
		assert(isnumber(ox), string.format(err_number, 2, type(ox)))
		assert(isnumber(oy), string.format(err_number, 3, type(oy)))
		assert(isnumber(rotation), string.format(err_number, 4, type(rotation)))

		local rotation = math.rad(rotation)
		local c = math.cos(rotation)
		local s = math.sin(rotation)

		for i = 1, vertices.Count or #vertices do
			local vertex = vertices[i]
			local vx, vy = vertex.x, vertex.y

			vx = vx - ox
			vy = vy - oy

			vertex.x = ox + (vx * c - vy * s)
			vertex.y = oy + (vx * s + vy * c)

			if rotate_uv == false then
				local u, v = vertex.u, vertex.v
				u, v = u - 0.5, v - 0.5

				vertex.u = 0.5 + (u * c - v * s)
				vertex.v = 0.5 + (u * s + v * c)
			end
		end
	end
end

local CalculateVertices
do
	local err_number = "bad argument #%i to 'CalculateVertices' (number expected, got %s)"

	function CalculateVertices(x, y, radius, rotation, start_angle, end_angle, distance, rotate_uv)
		assert(isnumber(x), string.format(err_number, 1, type(x)))
		assert(isnumber(y), string.format(err_number, 2, type(y)))
		assert(isnumber(radius), string.format(err_number, 3, type(radius)))
		assert(isnumber(rotation), string.format(err_number, 4, type(rotation)))
		assert(isnumber(start_angle), string.format(err_number, 5, type(start_angle)))
		assert(isnumber(end_angle), string.format(err_number, 6, type(end_angle)))
		assert(isnumber(distance), string.format(err_number, 7, type(distance)))

		local vertices = { Count = 0 }
		local step = distance / radius

		local count = 0

		local rad_start_angle = math.rad(start_angle)
		local rad_end_angle = math.rad(end_angle)
		local rad_rotation = math.rad(rotation)

		for a = rad_start_angle, rad_end_angle + step, step do
			a = math.min(a, rad_end_angle)

			local c = math.cos(a + rad_rotation)
			local s = math.sin(a + rad_rotation)

			local vertex = {
				x = x + c * radius,
				y = y + s * radius,
			}

			if rotate_uv == false then
				vertex.u = 0.5 + math.cos(a) / 2
				vertex.v = 0.5 + math.sin(a) / 2
			else
				vertex.u = 0.5 + c / 2
				vertex.v = 0.5 + s / 2
			end

			vertices.Count = vertices.Count + 1
			vertices[vertices.Count] = vertex

			count = count + 1
			if count > 250 then
				SVMOD:PrintConsole(SVMOD.LOG.Alert,"svmod warning anti-crash (step = " .. step .. ", iterations= " .. ((rad_end_angle + step - rad_start_angle) / step) .. "), report it to TomLaVachette please!")
				break
			end
		end

		if end_angle - start_angle ~= 360 then
			table.insert(vertices, 1, {
				x = x, y = y,
				u = 0.5, v = 0.5,
			})

			vertices.Count = vertices.Count + 1
		else
			table.remove(vertices)
			vertices.Count = vertices.Count - 1
		end

		return vertices
	end
end

function CIRCLE:__tostring()
	return string.format("Circle: %p", self)
end

function CIRCLE:Copy()
	return table.Copy(self)
end

function CIRCLE:IsValid()
	return (
		not self.m_Dirty and
			self.m_Vertices.Count >= 3 and
			self.m_Radius >= 1 and
			self.m_Distance >= 1
	)
end

function CIRCLE:Calculate()
	local rotate_uv = self.m_RotateMaterial

	local radius = self.m_Radius
	local x, y = self.m_X, self.m_Y

	local rotation = self.m_Rotation
	local start_angle = self.m_StartAngle
	local end_angle = self.m_EndAngle

	local distance = self.m_Distance

	assert(radius >= 1, string.format("circle radius should be >= 1 (%.4f)", radius))
	assert(distance >= 1, string.format("circle distance should be >= 1 (%.4f)", distance))

	self:SetVertices(CalculateVertices(x, y, radius, rotation, start_angle, end_angle, distance, rotate_uv))

	if self.m_Type == CIRCLE_OUTLINED then
		local inner = self.m_ChildCircle or self:Copy()
		local inner_r = radius - self.m_OutlineWidth

		if inner_r >= radius then
			self:SetShouldRender(false)
		else
			if inner_r >= 1 then
				inner:SetType(CIRCLE_FILLED)

				inner:SetRadius(inner_r)
				inner:SetAngles(start_angle, end_angle)

				inner:SetColor(false)
				inner:SetMaterial(false)

				inner:SetShouldRender(true)
			else
				inner:SetShouldRender(false)
			end

			self:SetShouldRender(true)
		end

		self:SetChildCircle(inner)
	elseif self.m_ChildCircle then
		self.m_ChildCircle = nil
	end

	self:SetDirty(false)
end

do
	local blur = Material("pp/blurscreen")

	function CIRCLE:__call()
		if self.m_Dirty then
			self:Calculate()
		end

		if not self.m_ShouldRender or not self:IsValid() then
			return false
		end

		do
			local col, mat = self.m_Color, self.m_Material

			if IsColor(col) then
				if col.a <= 0 then return end
				surface.SetDrawColor(col.r, col.g, col.b, col.a)
			end

			if mat == true then
				draw.NoTexture()
			elseif TypeID(mat) == TYPE_MATERIAL then
				surface.SetMaterial(mat)
			end
		end

		if self.m_Type == CIRCLE_OUTLINED then
			render.ClearStencil()

			render.SetStencilEnable(true)
			render.SetStencilTestMask(0xFF)
			render.SetStencilWriteMask(0xFF)
			render.SetStencilReferenceValue(0x01)

			render.SetStencilCompareFunction(STENCIL_NEVER)
			render.SetStencilFailOperation(STENCIL_REPLACE)
			render.SetStencilZFailOperation(STENCIL_REPLACE)

			self.m_ChildCircle()

			render.SetStencilCompareFunction(STENCIL_GREATER)
			render.SetStencilFailOperation(STENCIL_KEEP)
			render.SetStencilZFailOperation(STENCIL_KEEP)

			surface.DrawPoly(self.m_Vertices)
			render.SetStencilEnable(false)
		elseif self.m_Type == CIRCLE_BLURRED then
			render.ClearStencil()

			render.SetStencilEnable(true)
			render.SetStencilTestMask(0xFF)
			render.SetStencilWriteMask(0xFF)
			render.SetStencilReferenceValue(0x01)

			render.SetStencilCompareFunction(STENCIL_NEVER)
			render.SetStencilFailOperation(STENCIL_REPLACE)
			render.SetStencilZFailOperation(STENCIL_REPLACE)

			surface.DrawPoly(self.m_Vertices)

			render.SetStencilCompareFunction(STENCIL_LESSEQUAL)
			render.SetStencilFailOperation(STENCIL_KEEP)
			render.SetStencilZFailOperation(STENCIL_KEEP)

			surface.SetMaterial(blur)

			local sw, sh = ScrW(), ScrH()

			for i = 1, self.m_BlurLayers do
				blur:SetFloat("$blur", (i / self.m_BlurLayers) * self.m_BlurDensity)
				blur:Recompute()

				render.UpdateScreenEffectTexture()
				surface.DrawTexturedRect(0, 0, sw, sh)
			end
			render.SetStencilEnable(false)
		else
			surface.DrawPoly(self.m_Vertices)
		end

		return true
	end
end

do
	local err_number = "bad argument #%i to 'Translate' (number expected, got %s)"

	function CIRCLE:Translate(x, y)
		assert(isnumber(x), string.format(err_number, 1, type(x)))
		assert(isnumber(y), string.format(err_number, 2, type(y)))
		if x == 0 and y == 0 then return end

		self.m_X = self.m_X + x
		self.m_Y = self.m_Y + y

		if not self:IsValid() then return end

		for i = 1, self.m_Vertices.Count do
			local vertex = self.m_Vertices[i]

			vertex.x = vertex.x + x
			vertex.y = vertex.y + y
		end

		if self.m_Type == CIRCLE_OUTLINED and self.m_ChildCircle then
			self.m_ChildCircle:Translate(x, y)
		end
	end
end

do
	local err_number = "bad argument #1 to 'Scale' (number expected, got %s)"

	function CIRCLE:Scale(scale)
		assert(isnumber(scale), string.format(err_number, type(scale)))
		if scale == 1 then return end

		self.m_Radius = self.m_Radius * scale

		if not self:IsValid() then return end

		local x, y = self.m_X, self.m_Y

		for i = 1, self.m_Vertices.Count do
			local vertex = self.m_Vertices[i]

			vertex.x = x + (vertex.x - x) * scale
			vertex.y = y + (vertex.y - y) * scale
		end

		if self.m_Type == CIRCLE_OUTLINED and self.m_ChildCircle then
			self.m_ChildCircle:Scale(scale)
		end
	end
end

do
	local err_number = "bad argument #1 to 'Rotate' (number expected, got %s)"

	function CIRCLE:Rotate(rotation)
		assert(isnumber(rotation), string.format(err_number, type(rotation)))
		if rotation == 0 then return end

		self.m_Rotation = self.m_Rotation + rotation

		if not self:IsValid() then return end

		local x, y = self.m_X, self.m_Y
		local vertices = self.m_Vertices
		local rotate_uv = self.m_RotateMaterial

		RotateVertices(vertices, x, y, rotation, rotate_uv)

		if self.m_Type == CIRCLE_OUTLINED and self.m_ChildCircle then
			self.m_ChildCircle:Rotate(rotation)
		end
	end
end

do
	local function AccessorFunc(name, default, dirty, callback)
		local varname = "m_" .. name

		CIRCLE["Get" .. name] = function(self)
			return self[varname]
		end

		CIRCLE["Set" .. name] = function(self, value)
			if default ~= nil and value == nil then
				value = default
			end

			if self[varname] ~= value then
				if dirty then
					self[dirty] = true
				end

				if isfunction(callback) then
					local new = callback(self, self[varname], value)
					value = new ~= nil and new or value
				end

				self[varname] = value
			end
		end

		CIRCLE[varname] = default
	end

	local function OffsetVerticesX(circle, old, new)
		if not circle:IsValid() then return end

		circle:Translate(new - old, 0)

		if circle.m_Type == CIRCLE_OUTLINED and circle.m_ChildCircle then
			OffsetVerticesX(circle.m_ChildCircle, old, new)
		end

		return new
	end

	local function OffsetVerticesY(circle, old, new)
		if not circle:IsValid() then return end

		circle:Translate(0, new - old)

		if circle.m_Type == CIRCLE_OUTLINED and circle.m_ChildCircle then
			OffsetVerticesY(circle.m_ChildCircle, old, new)
		end

		return new
	end

	local function UpdateRotation(circle, old, new)
		if not circle:IsValid() then return end

		local vertices = circle.m_Vertices
		local x, y = circle.m_X, circle.m_Y
		local rotation = new - old
		local rotate_uv = circle.m_RotateMaterial

		RotateVertices(vertices, x, y, rotation, rotate_uv)

		if circle.m_Type == CIRCLE_OUTLINED and circle.m_ChildCircle then
			UpdateRotation(circle.m_ChildCircle, old, new)
		end

		return new
	end

	-- These are set internally. Only use them if you know what you're doing.
	AccessorFunc("Dirty", true)
	AccessorFunc("Vertices", false)
	AccessorFunc("ChildCircle", false)
	AccessorFunc("ShouldRender", true)

	AccessorFunc("Color", false)                -- The colour you want the circle to be. If set to false then surface.SetDrawColor's can be used.
	AccessorFunc("Material", false)                -- The material you want the circle to render. If set to false then surface.SetMaterial can be used.
	AccessorFunc("RotateMaterial", true)            -- Sets whether or not the circle's UV points should be rotated with the vertices.

	AccessorFunc("Type", CIRCLE_FILLED, "m_Dirty")        -- The circle's type.
	AccessorFunc("X", 0, false, OffsetVerticesX)        -- The circle's X position relative to the top left of the screen.
	AccessorFunc("Y", 0, false, OffsetVerticesY)        -- The circle's Y position relative to the top left of the screen.
	AccessorFunc("Radius", 8, "m_Dirty")            -- The circle's radius.
	AccessorFunc("Rotation", 0, false, UpdateRotation)    -- The circle's rotation, measured in degrees.
	AccessorFunc("StartAngle", 0, "m_Dirty")        -- The circle's start angle, measured in degrees.
	AccessorFunc("EndAngle", 360, "m_Dirty")        -- The circle's end angle, measured in degrees.
	AccessorFunc("Distance", 10, "m_Dirty")            -- The maximum distance between each of the circle's vertices. Set to false to use segments instead. This should typically be used for large circles in 3D2D.

	AccessorFunc("BlurLayers", 3)                -- The circle's blur layers if Type is set to CIRCLE_BLURRED.
	AccessorFunc("BlurDensity", 2)                -- The circle's blur density if Type is set to CIRCLE_BLURRED.
	AccessorFunc("OutlineWidth", 10, "m_Dirty")        -- The circle's outline width if Type is set to CIRCLE_OUTLINED.

	function CIRCLE:SetPos(x, y)
		x = tonumber(x) or 0
		y = tonumber(y) or 0

		self:Translate(x - self.m_X, y - self.m_Y)
	end

	function CIRCLE:SetAngles(s, e)
		s = tonumber(s) or self.m_StartAngle
		e = tonumber(e) or self.m_EndAngle

		self:SetDirty(self.m_Dirty or s ~= self.m_StartAngle or e ~= self.m_EndAngle)

		self.m_StartAngle = s
		self.m_EndAngle = e
	end

	function CIRCLE:GetPos()
		return self.m_X, self.m_Y
	end

	function CIRCLE:GetAngles()
		return self.m_StartAngle, self.m_EndAngle
	end
end

_R.SVMODCircles = {
	_MT = CIRCLE,

	New = New,
	RotateVertices = RotateVertices,
	CalculateVertices = CalculateVertices,
}

return _R.SVMODCircles]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/cl_hud.lua",[=[
local circles = include("cl_circles.lua")

-- HUD à l'écran désactivé (vitesse + carburant + santé).
-- Tout le code est conservé : repasser ce flag à true pour tout réafficher.
local HUD_ENABLED = false

local fuelStationMaterial = Material("materials/vgui/svmod/fuel_station.png", "noclamp smooth")
local heartMaterial = Material("materials/vgui/svmod/heart.png", "noclamp smooth")

net.Receive("SV_HUDConfiguration", function()
	local isHUDEnabled = net.ReadBool()
	if isHUDEnabled then
		local ratioX = math.Round(net.ReadFloat(), 3)
		local ratioY = math.Round(net.ReadFloat(), 3)
		local radius = net.ReadUInt(9) -- max: 511
		local color = net.ReadColor()

		SVMOD:EnableHUD(ratioX, ratioY, radius, color)
	else
		SVMOD:DisableHUD()
	end
end)

function SVMOD:EnableHUD(ratioX, ratioY, radius, color)
	local function setupHUD()
		local positionX = ScrW() * ratioX
		local positionY = ScrH() * ratioY
		local scale = radius * (ScrW() / 1920)

		surface.CreateFont("SV_HUD40", {
			font = "Tahoma",
			size = scale * 0.7
		})

		surface.CreateFont("SV_HUD20", {
			font = "Tahoma",
			size = (scale * 0.7) / 2
		})
	end
	setupHUD()
	hook.Add("OnScreenSizeChanged", "SV_SetupHUD", setupHUD)

	local function createDrawHook(veh)
		if not HUD_ENABLED then return end

		local maxSpeed = 200
		local positionX = ScrW() * ratioX
		local positionY = ScrH() * ratioY
		local scale = radius * (ScrW() / 1920)

		local big_circle = circles.New(CIRCLE_OUTLINED, scale * 1.1, positionX, positionY, 2 * scale / 100)
		big_circle:SetMaterial(true)
		big_circle:SetColor(Color(59, 66, 74, 175))
		big_circle:SetAngles(140, 350)

		local speed_circle_background = circles.New(CIRCLE_OUTLINED, scale, positionX, positionY, 7 * scale / 100)
		speed_circle_background:SetMaterial(true)
		speed_circle_background:SetColor(Color(62, 61, 69, 175))
		speed_circle_background:SetAngles(135, 360)

		local speed_circle = circles.New(CIRCLE_OUTLINED, scale, positionX, positionY, 7 * scale / 100)
		speed_circle:SetMaterial(true)
		speed_circle:SetColor(color)
		speed_circle:SetAngles(135, 135)

		local fuel_circle_background = circles.New(CIRCLE_OUTLINED, scale / 3, positionX + scale * 0.9, positionY + scale * 0.5, 5 * scale / 100)
		fuel_circle_background:SetMaterial(true)
		fuel_circle_background:SetColor(Color(62, 61, 69, 175))
		fuel_circle_background:SetAngles(90, 360)
		fuel_circle_background:Rotate(45)
		fuel_circle_background:SetDistance(8)

		local fuel_circle = circles.New(CIRCLE_OUTLINED, scale / 3, positionX + scale * 0.9, positionY + scale * 0.5, 5 * scale / 100)
		fuel_circle:SetMaterial(true)
		fuel_circle:SetColor(color)
		fuel_circle:SetAngles(0, 270)
		fuel_circle:Rotate(135)
		fuel_circle:SetDistance(8)

		local health_circle_background = circles.New(CIRCLE_OUTLINED, scale / 3, positionX + scale * 1.7, positionY + scale * 0.5, 5 * scale / 100)
		health_circle_background:SetMaterial(true)
		health_circle_background:SetColor(Color(62, 61, 69, 175))
		health_circle_background:SetAngles(90, 360)
		health_circle_background:Rotate(45)
		health_circle_background:SetDistance(8)

		local health_circle = circles.New(CIRCLE_OUTLINED, scale / 3, positionX + scale * 1.7, positionY + scale * 0.5, 5 * scale / 100)
		health_circle:SetMaterial(true)
		health_circle:SetColor(color)
		health_circle:SetAngles(0, 270)
		health_circle:Rotate(135)
		health_circle:SetDistance(8)

		hook.Add("HUDPaint", "SV_HUDPaint", function()
			if not SVMOD:IsVehicle(veh) then
				return
			end

			local speed = veh:SV_GetSpeed()

			draw.DrawText(speed, "SV_HUD40", positionX, positionY - scale * 0.6, Color(230, 230, 230), TEXT_ALIGN_CENTER)
			draw.DrawText("KM/H", "SV_HUD20", positionX, positionY + scale * 0.1, Color(200, 200, 200), TEXT_ALIGN_CENTER)

			speed_circle_background()
			speed_circle:SetEndAngle(135 + 225 * math.min(speed / maxSpeed, 1))
			speed_circle()
			big_circle()

			fuel_circle_background()
			fuel_circle:SetEndAngle(math.floor(270 * veh:SV_GetPercentFuel() / 100))
			fuel_circle()

			surface.SetDrawColor(230, 230, 230)
			surface.SetMaterial(fuelStationMaterial)
			surface.DrawTexturedRect(positionX + scale * 0.76, positionY + scale * 0.31, 32 * scale / 100, 32 * scale / 100)

			health_circle_background()
			health_circle:SetEndAngle(math.floor(270 * veh:SV_GetPercentHealth() / 100))
			health_circle()

			surface.SetDrawColor(230, 230, 230)
			surface.SetMaterial(heartMaterial)
			surface.DrawTexturedRect(positionX + scale * 1.55, positionY + scale * 0.31, 32 * scale / 100, 32 * scale / 100)
		end)
	end

	hook.Add("SV_PlayerEnteredVehicle", "SV_EnableHUD2", function(_, veh)
		createDrawHook(veh)
	end)

	hook.Add("SV_PlayerLeaveVehicle", "SV_DisableHUD2", function()
		hook.Remove("HUDPaint", "SV_HUDPaint")
	end)

	if LocalPlayer().GetVehicle then
		local veh = LocalPlayer():GetVehicle()
		if IsValid(veh) then
			createDrawHook(veh)
		end
	end
end

function SVMOD:DisableHUD()
	hook.Remove("OnScreenSizeChanged", "SV_SetupHUD")
	hook.Remove("SV_PlayerEnteredVehicle", "SV_EnableHUD2")
	hook.Remove("HUDPaint", "SV_HUDPaint")
end

hook.Add("SV_Disabled", "SV_DisableHUD", function()
	SVMOD:DisableHUD()
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/cl_placingspikestip.lua",[=[
net.Receive("SV_PlacingSpikeStrip", function()
    local delay = net.ReadUInt(5) -- max: 31
    local endtime = CurTime() + delay

    local width, height = 400, 40
    local border = 8
    local x = ScrW() / 2 - width / 2
    local y = ScrH() / 2 - height / 2
    hook.Add("HUDPaint", "SV_PlacingSpikeStrip", function()
		surface.SetDrawColor(18, 25, 31)
        surface.DrawRect(x, y, width, height)

		surface.SetDrawColor(178, 95, 245)
        surface.DrawRect(x + border / 2, y + border / 2, (width - border) * (1 - ((endtime - CurTime()) / delay)), height - border)

        draw.DrawText(tostring(math.floor(endtime - CurTime() + 1)), "SVModFont", x + width / 2, y + 5, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER)
    end)

    timer.Simple(delay, function()
        hook.Remove("HUDPaint", "SV_PlacingSpikeStrip")
    end)
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/cl_utilitaries.lua",[=[
surface.CreateFont("SV_CalibriLight22", {
	font = "Calibri Light",
	size = 22
})

surface.CreateFont("SV_CalibriLight18", {
	font = "Calibri Light",
	size = 18
})

surface.CreateFont("SV_Calibri18", {
	font = "Calibri",
	size = 18
})

local crossMaterial = Material("materials/vgui/svmod/cross.png", "noclamp smooth")

function SVMOD:CreateFrame(name)
	local frame = vgui.Create("DFrame")
	frame:SetSize(900, 650)
	frame:Center()
	frame:ShowCloseButton(false)
	frame:SetTitle("")
	frame.Paint = function(self, w, h)
		surface.SetDrawColor(18, 25, 31)
		surface.DrawRect(0, 0, w, h)

		surface.SetDrawColor(178, 95, 245)
		surface.DrawRect(0, 0, w, 4)
	end

	local closePanel = vgui.Create("DPanel", frame)
	closePanel:SetSize(24, 24)
	closePanel:SetPos(900 - 48, 11)
	closePanel.Paint = function(self, w, h)
		if self.isHovered then
			surface.SetDrawColor(237, 197, 255, 255)
		else
			surface.SetDrawColor(154, 128, 166, 255)
		end
		surface.SetMaterial(crossMaterial)
		surface.DrawTexturedRect(0, 0, w, h)
	end
	closePanel.OnCursorEntered = function(self)
		self.isHovered = true
		self:SetCursor("hand")
	end
	closePanel.OnCursorExited = function(self)
		self.isHovered = false
	end
	closePanel.OnMousePressed = function(_)
		surface.PlaySound("garrysmod/ui_click.wav")
		if frame.CustomClose then
			frame:CustomClose()
		else
			frame:Remove()
		end
	end

	local title = vgui.Create("DLabel", frame)
	title:SetPos(15, 12)
	title:SetFont("SV_CalibriLight22")
	title:SetText(name)
	title:SetColor(Color(178, 95, 245))
	title:SizeToContents()

	local topHorizontalLine = vgui.Create("DPanel", frame)
	topHorizontalLine:Dock(TOP)
	topHorizontalLine:DockMargin(10, 15, 10, 0)
	topHorizontalLine:SetSize(0, 1)
	topHorizontalLine.Paint = function(self, w, h)
		surface.SetDrawColor(39, 52, 58)
		surface.DrawRect(0, 0, w, h)
	end

	local leftPanel = vgui.Create("DPanel", frame)
	leftPanel:Dock(LEFT)
	leftPanel:SetSize(160, 0)
	leftPanel:DockPadding(10, 10, 10, 10)
	leftPanel:SetPaintBackground(false)

	local leftHorizontalLine = vgui.Create("DPanel", frame)
	leftHorizontalLine:Dock(LEFT)
	leftHorizontalLine:DockMargin(0, 10, 0, 10)
	leftHorizontalLine:SetSize(1, 0)
	leftHorizontalLine.Paint = function(self, w, h)
		surface.SetDrawColor(39, 52, 58)
		surface.DrawRect(0, 0, w, h)
	end

	local centerPanel = vgui.Create("DPanel", frame)
	centerPanel:Dock(FILL)
	centerPanel:DockPadding(20, 15, 20, 15)
	centerPanel:SetPaintBackground(false)

	frame.GetCenterPanel = function()
		return centerPanel
	end

	frame.GetLeftPanel = function()
		return leftPanel
	end

	frame.CreateMenuButton = function(self, text, dock, fun)
		local button = vgui.Create("DButton", leftPanel)
		button:Dock(dock)
		button:DockMargin(0, 2, 0, 2)
		button:SetSize(0, 32)
		button:SetText("")
		button.DoClick = function(self)
			surface.PlaySound("garrysmod/ui_click.wav")

			fun()
		end
		button.Paint = function(self, w, h)
			surface.SetDrawColor(12, 22, 24)
			surface.DrawRect(0, 0, w, h)

			local color

			if self:IsHovered() then
				if not self.soundPlayed then
					surface.PlaySound("garrysmod/ui_hover.wav")
					self.soundPlayed = true
				end

				surface.SetDrawColor(237, 197, 255)
				color = Color(237, 197, 255)
			else
				self.soundPlayed = false

				surface.SetDrawColor(154, 128, 166)
				color = Color(154, 128, 166)
			end

			surface.DrawRect(3, 3, 7, 1)
			surface.DrawRect(3, 3, 1, 7)

			surface.DrawRect(w - 3 - 7, 3, 7, 1)
			surface.DrawRect(w - 3, 3, 1, 7)

			surface.DrawRect(3, h - 3, 7, 1)
			surface.DrawRect(3, h - 3 - 7, 1, 7)

			surface.DrawRect(w - 3 - 7, h - 3, 7, 1)
			surface.DrawRect(w - 3, h - 3 - 7, 1, 7)

			draw.SimpleText(text, "SV_CalibriLight18", w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		return button
	end

	return frame
end

function SVMOD:CreateSettingPanel(panel, text, panels)
	local settingPanel = vgui.Create("DPanel", panel)
	settingPanel:Dock(TOP)
	settingPanel:DockMargin(0, 4, 0, 4)
	settingPanel:SetSize(0, 30)
	settingPanel:SetPaintBackground(false)

	local label = vgui.Create("DLabel", settingPanel)
	label:SetPos(2, 4)
	label:SetFont("SV_Calibri18")
	label:SetText(text)
	label:SizeToContents()

	for _, p in ipairs(panels) do
		local button = vgui.Create("DButton", settingPanel)
		button:Dock(RIGHT)
		button:DockMargin(8, 0, 0, 0)
		button:SetSize(100, 0)
		button:SetText("")
		button.DoClick = function(self)
			p.IsSelected = true

			p.DoClick()

			for _, t in ipairs(panels) do
				if t.Name ~= p.Name then
					t.IsSelected = false
				end
			end
		end
		button.Paint = function(self, w, h)
			surface.SetDrawColor(12, 22, 24)
			surface.DrawRect(0, 0, w, h)

			local color

			if self:IsHovered() then
				if not self.soundPlayed then
					surface.PlaySound("garrysmod/ui_hover.wav")
					self.soundPlayed = true
				end

				if p.IsSelected then
					color = p.HoverColor
				else
					color = Color(237, 197, 255)
				end
			else
				self.soundPlayed = false

				if p.IsSelected then
					color = p.Color
				else
					color = Color(154, 128, 166)
				end
			end

			surface.SetDrawColor(color.r, color.g, color.b)

			surface.DrawRect(3, 3, 7, 1)
			surface.DrawRect(3, 3, 1, 7)

			surface.DrawRect(w - 3 - 7, 3, 7, 1)
			surface.DrawRect(w - 3, 3, 1, 7)

			surface.DrawRect(3, h - 3, 7, 1)
			surface.DrawRect(3, h - 3 - 7, 1, 7)

			surface.DrawRect(w - 3 - 7, h - 3, 7, 1)
			surface.DrawRect(w - 3, h - 3 - 7, 1, 7)

			draw.SimpleText(p.Name, "SV_CalibriLight18", w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	return settingPanel
end

function SVMOD:CreateButton(panel, text, fun)
	local button = vgui.Create("DButton", panel)
	button:Dock(LEFT)
	button:SetSize(100, 0)
	button:SetText("")
	button.DoClick = function(self)
		fun(self)
	end

	button.SetText = function(self, val)
		self.Text = val
	end
	button.GetText = function(self)
		return self.Text
	end
	button:SetText(text)

	button.Paint = function(self, w, h)
		surface.SetDrawColor(12, 22, 24)
		surface.DrawRect(0, 0, w, h)

		local color

		if self:IsHovered() then
			if not self.soundPlayed then
				surface.PlaySound("garrysmod/ui_hover.wav")
				self.soundPlayed = true
			end

			color = Color(237, 197, 255)
		else
			self.soundPlayed = false

			color = Color(154, 128, 166)
		end

		surface.SetDrawColor(color.r, color.g, color.b)

		surface.DrawRect(3, 3, 7, 1)
		surface.DrawRect(3, 3, 1, 7)

		surface.DrawRect(w - 3 - 7, 3, 7, 1)
		surface.DrawRect(w - 3, 3, 1, 7)

		surface.DrawRect(3, h - 3, 7, 1)
		surface.DrawRect(3, h - 3 - 7, 1, 7)

		surface.DrawRect(w - 3 - 7, h - 3, 7, 1)
		surface.DrawRect(w - 3, h - 3 - 7, 1, 7)

		draw.SimpleText(button:GetText(), "SV_CalibriLight18", w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	return button
end

function SVMOD:CreateNumSlidePanel(panel, text, fun)
	local numSlidePanel = vgui.Create("DPanel", panel)
	numSlidePanel:Dock(TOP)
	numSlidePanel:DockMargin(0, 4, 0, 4)
	numSlidePanel:SetSize(0, 30)
	numSlidePanel:SetPaintBackground(false)

	local label = vgui.Create("DLabel", numSlidePanel)
	label:SetPos(2, 4)
	label:SetFont("SV_Calibri18")
	label:SetText(text)
	label:SizeToContents()

	local numSlider = vgui.Create("DPanel", numSlidePanel)
	numSlider:Dock(RIGHT)
	numSlider:DockMargin(0, 5, 0, 5)
	numSlider:SetSize(205, 0)
	numSlider.SetValue = function(self, val)
		self.Value = math.Round(val, 1)
	end
	numSlider.GetValue = function(self, val)
		return self.Value or 0
	end
	numSlider.SetMinValue = function(self, val)
		self.MinValue = val
	end
	numSlider.GetMinValue = function(self, val)
		return self.MinValue or 0
	end
	numSlider.SetMaxValue = function(self, val)
		self.MaxValue = val
	end
	numSlider.GetMaxValue = function(self, val)
		return self.MaxValue or 100
	end
	numSlider.SetUnit = function(self, val)
		self.Unit = val
	end
	numSlider.GetUnit = function(self, val)
		return self.Unit or "%"
	end
	numSlider.SetRealTime = function(self, val)
		self.RealTime = val
	end
	numSlider.GetRealTime = function(self, val)
		return self.RealTime or false
	end
	numSlider.SetFunction = function(self, fun)
		self.Function = fun
	end
	numSlider.GetFunction = function(self, val)
		return self.Function or fun
	end

	numSlider.Paint = function(self, w, h)
		surface.SetDrawColor(18, 25, 31)
		surface.DrawRect(0, 0, w, h)

		surface.SetDrawColor(41, 56, 63)
		surface.DrawOutlinedRect(0, 0, w, h)

		surface.SetDrawColor(132, 84, 202)
		surface.DrawRect(1, 1, (w - 2) * (self:GetValue() - self:GetMinValue()) / (self:GetMaxValue() - self:GetMinValue()), h - 2)

		draw.SimpleText(self:GetValue() .. " " .. self:GetUnit(), "SV_Calibri18", w / 2, h / 2, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	numSlider.OnMousePressed = function(self, keyCode)
		local width, _ = self:GetSize()

		if keyCode == MOUSE_LEFT then
			hook.Add("Think", "SV_NumSlider", function()
				if not input.IsMouseDown(MOUSE_LEFT) then
					hook.Remove("Think", "SV_NumSlider")

					self:GetFunction()(self:GetValue())
				else
					local cursorX, _ = self:LocalCursorPos()

					local cursor = math.Clamp(cursorX / width, 0, 1)

					local val = math.Round(cursor * (self:GetMaxValue() - self:GetMinValue()) + self:GetMinValue())

					if numSlider:GetRealTime() and numSlider:GetValue() ~= val then
						numSlider:GetFunction()(val)
					end
					numSlider:SetValue(val)
				end
			end)
		end
	end
	numSlider.OnMouseWheeled = function(self, scrollDelta)
		numSlider:SetValue(numSlider:GetValue() + 0.1 * scrollDelta)
		self:GetFunction()(self:GetValue())
	end

	return numSlider
end

function SVMOD:CreateHorizontalLine(panel, dock)
	if not dock then
		dock = TOP
	end

	local topHorizontalLine = vgui.Create("DPanel", panel)
	topHorizontalLine:Dock(dock)
	topHorizontalLine:DockMargin(0, 10, 0, 10)
	topHorizontalLine:SetSize(0, 1)
	topHorizontalLine.Paint = function(self, w, h)
		surface.SetDrawColor(39, 52, 58)
		surface.DrawRect(0, 0, w, h)
	end
end

function SVMOD:CreateTitle(panel, name)
	local headerPanel = vgui.Create("DPanel", panel)
	headerPanel:Dock(TOP)
	headerPanel:SetSize(0, 20)
	headerPanel:SetPaintBackground(false)

	local titleLabel = vgui.Create("DLabel", headerPanel)
	titleLabel:SetPos(0, 0)
	titleLabel:SetFont("SV_CalibriLight22")
	titleLabel:SetColor(Color(178, 95, 245))
	titleLabel:SetText(name)
	titleLabel:SizeToContents()

	SVMOD:CreateHorizontalLine(panel)

	return headerPanel
end

function SVMOD:CreateListView(panel)
	local listView = vgui.Create("DListView", panel)
	listView:Dock(FILL)
	listView.Paint = function(self, w, h)
		surface.SetDrawColor(12, 22, 24)
		surface.DrawRect(0, 0, w, h)
	end

	local addColumn = listView.AddColumn
	listView.AddColumn = function(...)
		local column = addColumn(...)

		column.Header.Paint = function(self, w, h)
			draw.SimpleText(self:GetText(), "SV_CalibriLight18", w / 2, h / 2, Color(230, 230, 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			return true
		end

		return column
	end

	local addLine = listView.AddLine
	listView.AddLine = function(...)
		local line = addLine(...)

		line:SetTall(40)

		for _, c in ipairs(line.Columns) do
			c:SetFont("SV_Calibri18")
			c:SetColor(Color(160, 160, 160))
		end

		line.GetIndex = function(self)
			return tonumber(string.Split(line:GetColumnText(1), " ")[1])
		end

		return line
	end

	return listView
end

function SVMOD:CreateTextboxPanel(panel, placeholder)
	local textEntry = vgui.Create("DTextEntry", panel)
	textEntry:Dock(RIGHT)
	textEntry:DockMargin(8, 0, 0, 0)
	textEntry:SetSize(300, 0)
	textEntry:SetPlaceholderText(placeholder)
	textEntry.Paint = function(self, w, h)
		surface.SetDrawColor(18, 25, 31)
		surface.DrawRect(0, 0, w, h)

		surface.SetDrawColor(41, 56, 63)
		surface.DrawOutlinedRect(0, 0, w, h)

		draw.SimpleText(self:GetValue(), "SV_Calibri18", 8, h / 2, Color(200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	return textEntry
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/cl_welcome.lua",[=[
net.Receive("SV_WelcomeGUI", function()
	local frame = SVMOD:CreateFrame("WELCOME")
	frame:MakePopup()

	local leftPanel = frame:GetLeftPanel()
	leftPanel:SetSize(250, 0)

	local centerPanel = frame:GetCenterPanel()

	local function createLabel(text)
		local label = vgui.Create("DLabel", centerPanel)
		label:Dock(TOP)
		label:SetFont("SV_Calibri18")
		label:SetText(text)
		label:SetAutoStretchVertical(true)
		label:SetWrap(true)

		return label
	end

	SVMOD:CreateTitle(centerPanel, language.GetPhrase("svmod.welcome.thank_you_title"))

	createLabel(language.GetPhrase("svmod.welcome.thank_you_description"))

	local title = SVMOD:CreateTitle(centerPanel, language.GetPhrase("svmod.welcome.where_start_title"))
	title:DockMargin(0, 30, 0, 0)

	createLabel(language.GetPhrase("svmod.welcome.where_start_description"))

	local title = SVMOD:CreateTitle(centerPanel, language.GetPhrase("svmod.welcome.where_contributors_title"))
	title:DockMargin(0, 30, 0, 0)

	createLabel(language.GetPhrase("svmod.welcome.where_contributors_description"))

	local title = SVMOD:CreateTitle(centerPanel, language.GetPhrase("svmod.welcome.message_title"))
	title:DockMargin(0, 30, 0, 0)

	createLabel(language.GetPhrase("svmod.welcome.message_description"))


	local icon = vgui.Create("DImage", leftPanel)
	icon:SetImage("materials/vgui/svmod/icon.png")
	icon:SetSize(613 / 2.5, 567 / 2.5)
	icon:SetPos(0, 100)

	frame:CreateMenuButton(language.GetPhrase("svmod.close"), BOTTOM, function()
		frame:Remove()
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.welcome.discord"), BOTTOM, function()
		gui.OpenURL("https://discord.svmod.com/")
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.welcome.contributor"), BOTTOM, function()
		gui.OpenURL("https://svmod.com/pricing.php")
	end)
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/editor/cl_editor.lua",[=[
local function openEditor(veh)
	if not veh.SV_Data then
		SVMOD.Data[string.lower(veh:GetModel())] = {
			Author = {},
			Seats = {},
			Parts = {},
			Sounds = {},
			Headlights = {},
			Back = {
				BrakeLights = {},
				ReversingLights = {}
			},
			Blinkers = {
				LeftLights = {},
				RightLights = {}
			},
			FlashingLights = {},
			Fuel = {
				Capacity = 60,
				Consumption = 5,
				GasTank = {},
				GasolinePistol = {}
			}
		}

		veh.SV_IsEditMode = true

		SVMOD:LoadVehicle(veh)
	end

	local function activeTab(name)
		net.Start("SV_Editor_ActiveTab")
		net.WriteEntity(veh)
		net.WriteString(name)
		net.SendToServer()
	end

	local frame = SVMOD:CreateFrame("SVMOD : EDITOR")
	frame:SetSize(900, 930)
	frame:SetPos(10, 10)
	frame:SetAlpha(25)

	frame.EnableFocus = function(self)
		hook.Remove("ScoreboardShow", "SV_Editor_Show")
		hook.Remove("ScoreboardHide", "SV_Editor_Hide")

		self:MakePopup()
	end

	frame.DisableFocus = function(self)
		frame:Remove()
		openEditor(veh)
	end

	frame.ManualClose = function(self)
		self:Remove()

		net.Start("SV_Editor_Close")
		net.WriteEntity(veh)
		net.SendToServer()

		gui.EnableScreenClicker(false)

		hook.Remove("ScoreboardShow", "SV_Editor_Show")
		hook.Remove("ScoreboardHide", "SV_Editor_Hide")
	end

	hook.Add("ScoreboardShow", "SV_Editor_Show", function()
		frame:SetAlpha(255)
		gui.EnableScreenClicker(true)

		return true
	end)

	hook.Add("ScoreboardHide", "SV_Editor_Hide", function()
		frame:SetAlpha(25)
		gui.EnableScreenClicker(false)

		return true
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.home.home"), TOP, function()
		activeTab("None")
		SVMOD:EDITOR_General(frame:GetCenterPanel(), veh)
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.seats.seats"), TOP, function()
		activeTab("None")
		SVMOD:EDITOR_Seats(frame:GetCenterPanel(), veh)
	end)

	for i, light in ipairs(veh.SV_Data.Headlights) do
		if light.Sprite and light.ProjectedTexture then
			table.insert(veh.SV_Data.Headlights, { Sprite = SVMOD:DeepCopy(light.Sprite) })
			veh.SV_Data.Headlights[i].Sprite = nil
		end
	end

	frame:CreateMenuButton(language.GetPhrase("svmod.lights.headlights"), TOP, function()
		activeTab("Headlights")
		SVMOD:EDITOR_Lights(frame:GetCenterPanel(), veh.SV_Data.Headlights, veh)
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.editor.brake"), TOP, function()
		activeTab("Brake")
		SVMOD:EDITOR_Lights(frame:GetCenterPanel(), veh.SV_Data.Back.BrakeLights, veh)
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.editor.reversing"), TOP, function()
		activeTab("Reversing")
		timer.Simple(0.1, function()
			timer.Remove("SV_DetectReversing_" .. veh:EntIndex())
			veh.SV_IsReversing = true
		end)

		SVMOD:EDITOR_Lights(frame:GetCenterPanel(), veh.SV_Data.Back.ReversingLights, veh)
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.editor.left_blinker"), TOP, function()
		activeTab("Left Blinkers")
		SVMOD:EDITOR_Lights(frame:GetCenterPanel(), veh.SV_Data.Blinkers.LeftLights, veh)
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.editor.right_blinker"), TOP, function()
		activeTab("Right Blinkers")
		SVMOD:EDITOR_Lights(frame:GetCenterPanel(), veh.SV_Data.Blinkers.RightLights, veh)
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.els.els"), TOP, function()
		activeTab("Flashing")
		SVMOD:EDITOR_Lights(frame:GetCenterPanel(), veh.SV_Data.FlashingLights, veh, true)
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.editor.parts"), TOP, function()
		activeTab("None")
		SVMOD:EDITOR_Parts(frame:GetCenterPanel(), veh, veh.SV_Data.Parts)
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.fuel.fuel"), TOP, function()
		activeTab("None")
		SVMOD:EDITOR_Fuel(frame:GetCenterPanel(), veh, veh.SV_Data.Fuel)
	end)

	frame:CreateMenuButton(language.GetPhrase("svmod.sounds.sounds"), TOP, function()
		activeTab("None")
		SVMOD:EDITOR_Sounds(frame:GetCenterPanel(), veh.SV_Data.Sounds)
	end)

	frame.CustomClose = function()
		local closeFrame = vgui.Create("DFrame")
		closeFrame:SetSize(300, 110)
		closeFrame:Center()
		closeFrame:ShowCloseButton(false)
		closeFrame:SetTitle("")
		closeFrame.Paint = function(self, w, h)
			surface.SetDrawColor(18, 25, 31)
			surface.DrawRect(0, 0, w, h)

			surface.SetDrawColor(178, 95, 245)
			surface.DrawRect(0, 0, w, 4)
		end
		closeFrame:MakePopup()

		local button = SVMOD:CreateButton(closeFrame, language.GetPhrase("svmod.editor.close_and_lose"), function()
			closeFrame:Close()
			frame:ManualClose()
		end)
		button:Dock(TOP)
		button:SetSize(0, 30)

		local button = SVMOD:CreateButton(closeFrame, language.GetPhrase("svmod.editor.cancel_close"), function()
			closeFrame:Close()
		end)
		button:Dock(TOP)
		button:SetSize(0, 30)
	end

	SVMOD:EDITOR_General(frame:GetCenterPanel(), veh)
end

net.Receive("SV_Editor_Open", function()
	local veh = net.ReadEntity()

	openEditor(veh)
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/editor/cl_fuel.lua",[=[
function SVMOD:EDITOR_Fuel(panel, veh, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.fuel.fuel"))

	local capacityNumSlider = SVMOD:CreateNumSlidePanel(panel, "Capacity", function(val)
		data.Capacity = val
	end)
	capacityNumSlider:SetMaxValue(110)
	capacityNumSlider:SetValue(data.Capacity or 60)
	capacityNumSlider:SetUnit("L")

	local consumptionNumSlider = SVMOD:CreateNumSlidePanel(panel, "Consumption", function(val)
		data.Consumption = val
	end)
	consumptionNumSlider:SetMaxValue(30)
	consumptionNumSlider:SetValue(data.Consumption or 5)
	consumptionNumSlider:SetUnit("L / 100 km")

	SVMOD:CreateHorizontalLine(panel)

	local leftPanel = vgui.Create("DPanel", panel)
	leftPanel:Dock(LEFT)
	leftPanel:DockPadding(0, 0, 10, 0)
	leftPanel:SetSize(100, 0)
	leftPanel:SetPaintBackground(false)

	local listView = SVMOD:CreateListView(leftPanel)
	listView:SetHideHeaders(true)
	listView:Dock(FILL)
	listView:AddColumn("ID")
	listView:SetMultiSelect(false)

	local addFuel

	local addButton = SVMOD:CreateButton(leftPanel, "ADD", function()
		local index = table.insert(data.GasTank, {
			GasHole = {
				Position = Vector(0, 0, 0),
				Angles = Angle(0, 0, 0)
			},
			GasolinePistol = {
				Position = Vector(0, 0, 0),
				Angles = Angle(0, 0, 0)
			}
		})
		addFuel(data.GasTank[index])
	end)
	addButton:SetSize(0, 30)
	addButton:Dock(BOTTOM)

	local centerPanel = vgui.Create("DPanel", panel)
	centerPanel:Dock(FILL)
	centerPanel:SetPaintBackground(false)

	local function createNumSlidePanel(name, defaultValue, minValue, maxValue)
		local numSlider = SVMOD:CreateNumSlidePanel(centerPanel, name, function() end)
		numSlider:SetSize(400, 30)
		numSlider:SetValue(defaultValue)
		numSlider:SetMinValue(minValue)
		numSlider:SetMaxValue(maxValue)
		numSlider:SetUnit(" ")
		numSlider:SetRealTime(true)

		return numSlider
	end

	-- -------------------
	--  FUNCTIONS
	-- -------------------

	addFuel = function(data)
		local max = 0
		for _, line in pairs(listView:GetLines()) do
			local index = line:GetIndex()
			if index > max then
				max = index
			end
		end

		local line = listView:AddLine(max + 1)
		line.Data = data

		return line
	end

	local function removeFuel(lineID, line)
		local index = line:GetIndex()

		table.remove(data.GasTank, index)

		for _, v in pairs(listView:GetLines()) do
			local i = v:GetIndex()
			if i > index then
				v:SetColumnText(1, i - 1)
			end
		end

		listView:RemoveLine(lineID)
	end

	local function upFuel(index)
		local line = listView:GetLine(index)
		lineIndex = line:GetIndex()

		for _, v in pairs(listView:GetLines()) do
			local tempIndex = v:GetIndex()
			if tempIndex == lineIndex - 1 then
				data.GasTank[lineIndex], data.GasTank[tempIndex] = data.GasTank[tempIndex], data.GasTank[lineIndex]
				line.Data, v.Data = v.Data, line.Data
				listView:GetLine(tempIndex):SetColumnText(1, tempIndex)
				listView:GetLine(lineIndex):SetColumnText(1, lineIndex)
				break
			end
		end
	end

	local function downFuel(index)
		local line = listView:GetLine(index)
		lineIndex = line:GetIndex()

		for _, v in pairs(listView:GetLines()) do
			local tempIndex = v:GetIndex()
			if tempIndex == lineIndex + 1 then
				data.GasTank[lineIndex], data.GasTank[tempIndex] = data.GasTank[tempIndex], data.GasTank[lineIndex]
				line.Data, v.Data = v.Data, line.Data
				listView:GetLine(tempIndex):SetColumnText(1, tempIndex)
				listView:GetLine(lineIndex):SetColumnText(1, lineIndex)
				break
			end
		end
	end

	for _, v in ipairs(data.GasTank) do
		addFuel(v)
	end

	listView.OnRowRightClick = function(_, lineID, line)
		local menu = DermaMenu()

		menu:AddOption("Up", function()
			upFuel(lineID)
		end):SetIcon("icon16/arrow_up.png")

		menu:AddOption("Down", function()
			downFuel(lineID)
		end):SetIcon("icon16/arrow_down.png")

		menu:AddOption("Symmetric", function()
			local index = table.insert(data.GasTank, SVMOD:DeepCopy(line.Data))
			local tab = addFuel(data.GasTank[index])
			tab.Data.GasHole.Position.x = -line.Data.GasHole.Position.x
			tab.Data.GasHole.Angles.y = line.Data.GasHole.Angles.y - 180
			if tab.Data.GasHole.Angles.y < -180 then
				tab.Data.GasHole.Angles.y = 180 - (tab.Data.GasHole.Angles.y + 180)
			end
			tab.Data.GasHole.Angles.z = line.Data.GasHole.Angles.z + 90
			if tab.Data.GasHole.Angles.z > 180 then
				tab.Data.GasHole.Angles.z = -180 + (tab.Data.GasHole.Angles.z - 180)
			end

			tab.Data.GasolinePistol.Position.x = -line.Data.GasolinePistol.Position.x
			tab.Data.GasolinePistol.Angles.y = tab.Data.GasolinePistol.Angles.y + 180
			if tab.Data.GasolinePistol.Angles.y > 180 then
				tab.Data.GasolinePistol.Angles.y = -180 + (tab.Data.GasolinePistol.Angles.y - 180)
			end
		end):SetIcon("icon16/arrow_refresh.png")

		menu:AddOption("Delete", function()
			removeFuel(lineID, line)
		end):SetIcon("icon16/cross.png")

		menu:Open()
	end

	listView.OnRowSelected = function(_, _, e)
		centerPanel:Clear()

		local gasolinePistol = ClientsideModel("models/kaesar/kaesar_weapons/w_petrolgun.mdl")

		local title = SVMOD:CreateTitle(centerPanel, "GAS TANK HUD POSITION")
		title:DockMargin(0, 5, 0, 0)
		local button = SVMOD:CreateButton(title, "EyePos", function()
			local trace = LocalPlayer():GetEyeTrace()

			if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
				e.Data.GasHole.Position = trace.Entity:WorldToLocal(trace.HitPos)

				xPositionNumSlider:SetValue(e.Data.GasHole.Position.x)
				yPositionNumSlider:SetValue(e.Data.GasHole.Position.y)
				zPositionNumSlider:SetValue(e.Data.GasHole.Position.z)
			end
		end)
		button:Dock(RIGHT)

		xPositionNumSlider = createNumSlidePanel("X Position", e.Data.GasHole.Position.x, -200, 200)
		xPositionNumSlider:SetFunction(function(val)
			e.Data.GasHole.Position.x = val
		end)

		yPositionNumSlider = createNumSlidePanel("Y Position", e.Data.GasHole.Position.y, -200, 200)
		yPositionNumSlider:SetFunction(function(val)
			e.Data.GasHole.Position.y = val
		end)

		zPositionNumSlider = createNumSlidePanel("Z Position", e.Data.GasHole.Position.z, -200, 200)
		zPositionNumSlider:SetFunction(function(val)
			e.Data.GasHole.Position.z = val
		end)

		local title = SVMOD:CreateTitle(centerPanel, "GAS TANK HUD ANGLE")
		title:DockMargin(0, 30, 0, 0)

		local xAngleNumSlider = createNumSlidePanel("Y Angle", e.Data.GasHole.Angles.x, -180, 180)
		xAngleNumSlider:SetFunction(function(val)
			e.Data.GasHole.Angles.x = val
		end)

		local yAngleNumSlider = createNumSlidePanel("P Angle", e.Data.GasHole.Angles.y, -180, 180)
		yAngleNumSlider:SetFunction(function(val)
			e.Data.GasHole.Angles.y = val
		end)

		local zAngleNumSlider = createNumSlidePanel("R Angle", e.Data.GasHole.Angles.z, -180, 180)
		zAngleNumSlider:SetFunction(function(val)
			e.Data.GasHole.Angles.z = val
		end)

		local xPistolPositionNumSlider, yPistolPositionNumSlider, zPistolPositionNumSlider

		local title = SVMOD:CreateTitle(centerPanel, "GASOLINE PISTOL POSITION")
		title:DockMargin(0, 30, 0, 0)
		local button = SVMOD:CreateButton(title, "EyePos", function()
			local trace = LocalPlayer():GetEyeTrace()

			if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
				e.Data.GasolinePistol.Position = trace.Entity:WorldToLocal(trace.HitPos)

				xPistolPositionNumSlider:SetValue(e.Data.GasolinePistol.Position.x)
				yPistolPositionNumSlider:SetValue(e.Data.GasolinePistol.Position.y)
				zPistolPositionNumSlider:SetValue(e.Data.GasolinePistol.Position.z)

				gasolinePistol:SetPos(veh:LocalToWorld(e.Data.GasolinePistol.Position))
			end
		end)
		button:Dock(RIGHT)

		xPistolPositionNumSlider = createNumSlidePanel("X Position", e.Data.GasolinePistol.Position.x, -200, 200)
		xPistolPositionNumSlider:SetFunction(function(val)
			e.Data.GasolinePistol.Position.x = val
			gasolinePistol:SetPos(veh:LocalToWorld(e.Data.GasolinePistol.Position))
		end)

		yPistolPositionNumSlider = createNumSlidePanel("Y Position", e.Data.GasolinePistol.Position.y, -200, 200)
		yPistolPositionNumSlider:SetFunction(function(val)
			e.Data.GasolinePistol.Position.y = val
			gasolinePistol:SetPos(veh:LocalToWorld(e.Data.GasolinePistol.Position))
		end)

		zPistolPositionNumSlider = createNumSlidePanel("Z Position", e.Data.GasolinePistol.Position.z, -200, 200)
		zPistolPositionNumSlider:SetFunction(function(val)
			e.Data.GasolinePistol.Position.z = val
			gasolinePistol:SetPos(veh:LocalToWorld(e.Data.GasolinePistol.Position))
		end)

		local title = SVMOD:CreateTitle(centerPanel, "GASOLINE PISTOL ANGLE")
		title:DockMargin(0, 30, 0, 0)

		local xAngleNumSlider = createNumSlidePanel("Y Angle", e.Data.GasolinePistol.Angles.x, -180, 180)
		xAngleNumSlider:SetFunction(function(val)
			e.Data.GasolinePistol.Angles.x = val
			gasolinePistol:SetAngles(veh:LocalToWorldAngles(e.Data.GasolinePistol.Angles))
		end)

		local yAngleNumSlider = createNumSlidePanel("P Angle", e.Data.GasolinePistol.Angles.y, -180, 180)
		yAngleNumSlider:SetFunction(function(val)
			e.Data.GasolinePistol.Angles.y = val
			gasolinePistol:SetAngles(veh:LocalToWorldAngles(e.Data.GasolinePistol.Angles))
		end)

		local zAngleNumSlider = createNumSlidePanel("R Angle", e.Data.GasolinePistol.Angles.z, -180, 180)
		zAngleNumSlider:SetFunction(function(val)
			e.Data.GasolinePistol.Angles.z = val
			gasolinePistol:SetAngles(veh:LocalToWorldAngles(e.Data.GasolinePistol.Angles))
		end)

		title.OnRemove = function()
			gasolinePistol:Remove()
		end

		gasolinePistol:SetPos(veh:LocalToWorld(e.Data.GasolinePistol.Position))
		gasolinePistol:SetAngles(veh:LocalToWorldAngles(e.Data.GasolinePistol.Angles))
	end

	veh:SV_ShowFillingHUD()

	centerPanel.OnRemove = function()
		veh:SV_HideFillingHUD()
	end
end]=])

