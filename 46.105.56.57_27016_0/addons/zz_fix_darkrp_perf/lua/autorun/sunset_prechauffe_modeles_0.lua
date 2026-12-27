-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/sunset_prechauffe_modeles.lua
-- =====================================================================
--  Sunset EasyRP — Prechauffe des modeles a l'arrivee
--
--  SUNSET PERF 17/12/2026 : test de Maxime sur le DEV (_outils/mesure_connexion/gels_en_jeu).
--  Premier TP a la mairie : une image de 1 188 ms, puis 151, 195 et 124 ms en marchant. Deuxieme
--  passage au meme endroit : aucun gel. Cause : la PREMIERE fois qu'un modele apparait chez le
--  joueur, GMod attend environ 13 ms, quel que soit le modele (mesure aussi dans un GMod seul sur
--  gm_construct, donc ce n'est ni un addon ni la taille du modele). A la mairie, plus de 70 modeles
--  jamais vus apparaissent dans la meme image.
--  util.PrecacheModel cote joueur ne fait rien (0,0 ms) : il faut vraiment creer un objet.
--
--  Ici : a l'arrivee, le joueur demande au serveur la liste des modeles presents sur la carte
--  (les plus proches du spawn et des arrivees de teleportation d'abord), et en cree un de chaque,
--  invisible, tout de suite efface :
--    - pendant un menu (choix du personnage...) : a chaque image, jusqu'a BUDGET ;
--    - en jeu : un seul toutes les PAUSE secondes, puis PAUSE_LOIN pour les plus eloignes.
--  Les modeles que nos scripts creent chez le joueur (pieces d'echecs...) sont ajoutes ici, et
--  l'image des panneaux de pub est ouverte a la fin, toujours pendant le menu.
--  Attention en mesurant : fenetre derriere, GMod ne dessine pas la scene (sunset_gels_dessin 1).
--  Ces modeles sont deja tous charges par le jeu (le serveur les impose avant l'ouverture de la carte).
--
--  Coupure : sunset_prechauffe 0 (console serveur), effet immediat pour les arrivees suivantes.
--  Fichier NOUVEAU : envoye aux joueurs apres un redemarrage du serveur.
-- =====================================================================

local MESSAGE = "Sunset.Prechauffe"
local MAX = 1200                 -- modeles au plus dans la liste

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(MESSAGE)
    local cvActif = CreateConVar("sunset_prechauffe", "1", FCVAR_ARCHIVE, "1 = prechauffe les modeles de la carte a l'arrivee des joueurs")
    local sListe, nListe, fListe = nil, 0, 0

    -- endroits ou les joueurs arrivent
    local function reperes()
        local t = {}
        for _, z in ipairs(istable(TeleportZones) and TeleportZones or {}) do
            if isvector(z.dest) then t[#t + 1] = z.dest end
            if isvector(z.pos) then t[#t + 1] = z.pos end
        end
        for _, e in ipairs(ents.FindByClass("info_player_start")) do t[#t + 1] = e:GetPos() end
        return t
    end

    -- props et objets d'un joueur : pas dans la liste (sur la prod il y en a des centaines, et ils changent tout le temps)
    local function aUnJoueur(e)
        if not e.CPPIGetOwner then return false end
        local p = e:CPPIGetOwner()
        return isentity(p) and IsValid(p) and p:IsPlayer()
    end

    -- une liste pour tout le monde, refaite au plus une fois toutes les 10 minutes
    local function liste()
        if sListe and CurTime() - fListe < 600 then return sListe end
        local tP, tDist, tNoms = reperes(), {}, {}
        for _, e in ipairs(ents.GetAll()) do
            local m = e:GetModel()
            if m and string.sub(m, -4) == ".mdl" and not aUnJoueur(e) then
                local v, d = e:GetPos(), math.huge
                for i = 1, #tP do d = math.min(d, v:DistToSqr(tP[i])) end
                if not tDist[m] then tNoms[#tNoms + 1] = m end
                if not tDist[m] or d < tDist[m] then tDist[m] = d end
            end
        end
        table.sort(tNoms, function(a, b)
            if tDist[a] == tDist[b] then return a < b end
            return tDist[a] < tDist[b]
        end)
        for i = #tNoms, MAX + 1, -1 do tNoms[i] = nil end
        sListe, nListe, fListe = util.Compress(table.concat(tNoms, "\n")) or "", #tNoms, CurTime()
        return sListe
    end

    net.Receive(MESSAGE, function(_, p)
        if not cvActif:GetBool() or not IsValid(p) then return end
        if CurTime() < (p.fSunsetPrechauffe or 0) then return end
        p.fSunsetPrechauffe = CurTime() + 60
        local s = liste()
        if #s == 0 or #s > 60000 then return end
        net.Start(MESSAGE)
        net.WriteUInt(#s, 16)
        net.WriteData(s, #s)
        net.Send(p)
    end)
    return
end

local BUDGET = 0.012             -- s par image pendant un menu
local PAUSE = 0.2                -- s entre deux modeles en jeu, pour les PROCHES premiers de la liste
local PROCHES = 200
local PAUSE_LOIN = 1             -- s ensuite (loin du spawn et des teleporteurs : rien ne presse)
local DEPART = 2                 -- s apres l'arrivee
local HOOK = "SunsetPrechauffe"

-- modeles crees par nos scripts chez le joueur : le serveur ne les connait pas. Ajoutes juste apres leur voisin.
local tVoisins = {
    ["models/sunseteasy_saisons/grande_roue_base.mdl"] = { "models/sunseteasy_saisons/grande_roue_rotor.mdl", "models/sunseteasy_saisons/grande_roue_nacelle.mdl" },
    ["models/zerochain/props_methlab/zmlab2_dropoff.mdl"] = { "models/zerochain/props_methlab/zmlab2_dropoff_shaft.mdl" },
}

local function completer(tNoms)
    local tVu, t = {}, {}
    local tDecos = SunsetPromo and SunsetPromo.Config and SunsetPromo.Config.Extras   -- decors des armes exposees au spawn
    local function ajouter(m)
        if not isstring(m) or m == "" or tVu[m] then return end
        tVu[m] = true
        t[#t + 1] = m
        for _, x in ipairs(tVoisins[m] or {}) do ajouter(x) end
        if istable(tDecos) and istable(tDecos[m]) then
            for _, x in ipairs(tDecos[m]) do ajouter(x) end
        end
    end
    for i = 1, math.min(#tNoms, PROCHES) do ajouter(tNoms[i]) end
    -- pieces des armes tenues par les autres joueurs (viseurs, lasers, silencieux...) : TFA les cree au premier dessin de
    -- chaque arme (capture joueur du 21/12/2026 : image de 21 a 56 ms par arme). Une cinquantaine de petits modeles, juste
    -- apres ceux du spawn et au meme rythme.
    for _, s in ipairs(weapons.GetList()) do
        for _, k in ipairs({ "WElements", "WorldModelElements" }) do
            for _, el in SortedPairs(istable(s[k]) and s[k] or {}) do
                if istable(el) and el.type == "Model" then ajouter(el.model) end
            end
        end
    end
    ajouter("models/hunter/tubes/tube2x2x1.mdl")   -- bracelets des menottes
    -- SUNSET PERF 22/12/2026 : decorations de la saison creees chez le joueur (cl_deco.lua) : ~15 ms a la premiere de chaque
    local tSaisons = SunsetSaisons and SunsetSaisons.PropVisible and SunsetSaisons.Props
    for sId, p in SortedPairs(istable(tSaisons) and tSaisons or {}) do
        if not p.solide and SunsetSaisons:PropVisible(sId) then ajouter(p.modele) end
    end
    local nPresses = #t
    for i = PROCHES + 1, #tNoms do ajouter(tNoms[i]) end
    -- pieces des echiquiers et damiers de la mairie : creees toutes d'un coup au premier regard (~110 ms)
    for _, c in ipairs({ "ent_chess_board", "ent_draughts_board" }) do
        local s = scripted_ents.GetStored(c)
        local tM = s and s.t and s.t.Models
        for _, m in SortedPairs(istable(tM) and tM or {}) do ajouter(m) end
    end
    return t, nPresses
end

local function chauffer(tNoms, nPresses)
    local i, fProchain, fTemps, nFroids = 0, 0, 0, 0
    local fDebut = SysTime()
    hook.Add("Think", HOOK, function()
        local bMenu = vgui.CursorVisible()
        local t0 = SysTime()
        if gui.IsGameUIVisible() or (not bMenu and t0 < fProchain) then return end
        while true do
            i = i + 1
            local m = tNoms[i]
            if not m then
                hook.Remove("Think", HOOK)
                -- image des panneaux de pub : ouverte au premier panneau vu, elle bloquait 108 ms au TP mairie
                if bMenu and SunsetPub and SunsetPub.DemarrerImages then SunsetPub.DemarrerImages() end
                print(("[Sunset] Prechauffe : %d modeles, dont %d jamais vus, %d ms de travail etales sur %d s"):format(#tNoms, nFroids, fTemps * 1000, SysTime() - fDebut))
                return
            end
            local a = SysTime()
            local e = ClientsideModel(m, RENDERGROUP_OTHER)
            if IsValid(e) then
                e:SetNoDraw(true)
                e:Remove()
            end
            local b = SysTime()
            fTemps = fTemps + b - a
            if b - a > 0.002 then
                nFroids = nFroids + 1
                if not bMenu then fProchain = b + (i <= (nPresses or PROCHES) and PAUSE or PAUSE_LOIN) return end
            end
            if b - t0 > (bMenu and BUDGET or 0.002) then return end   -- les modeles deja vus ne coutent presque rien
        end
    end)
end

net.Receive(MESSAGE, function()
    local n = net.ReadUInt(16)
    local s = util.Decompress(net.ReadData(n) or "")
    if not s or s == "" then return end
    chauffer(completer(string.Explode("\n", s)))
end)

hook.Add("InitPostEntity", HOOK, function()
    timer.Simple(DEPART, function()
        net.Start(MESSAGE)
        net.SendToServer()
    end)
end)

