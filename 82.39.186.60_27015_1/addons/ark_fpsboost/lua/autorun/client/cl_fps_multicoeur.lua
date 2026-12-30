-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_fps_multicoeur.lua
-- Multicoeur : pose UNE fois, au chargement de ce fichier, avant la premiere image du monde.
--
-- Slayn (16/12/2026) : « quand on l'active et qu'on passe en ultra, le jeu crash […] prévenir les gens qu'ils
-- doivent juste faire un petit retry ». Donc plus aucune bascule en pleine partie, dans aucun mode : un choix
-- fait en jeu est enregistre, et vaut a la connexion suivante (bouton « Rejoindre maintenant »).
--
-- Mesure du 16/12/2026, vraie map, 1 joueur, PC de Slayn, mode normal, essais alternes : 28,5 -> 15,9 ms par
-- image a Konoha, 29,8 -> 14,8 ms a Kiri, aucun reglage d'image change. Seul gmod_mcore_test 1 compte ; a 0
-- (valeur d'origine du moteur, non archivee), les autres ne rendent rien.
--
-- Qui l'a : PERFORMANCE et ULTRA ; en QUALITE ou sans choix, les joueurs tires par ark_multicoeur_normal (0 a 100 %),
-- et ceux qui l'ont allume eux-memes (autoexec), a qui on ne touche pas.
-- Qui le perd, jusqu'a un nouveau choix dans /fps : /fpsreset, ou un PC qu'il ralentit.
-- Deux parties de suite coupees net (jeu tue, plantage, PC eteint) pendant le chargement ou les 5 premieres minutes :
-- coupe pour un jour. 17/12 : c'etait pour toujours, alors qu'un jeu ferme de force pendant un long chargement compte comme
-- un plantage, et le joueur y perdait ~15 ms par image. Remis ensuite a l'essai : une seule rechute le recoupe, 7 puis 30 jours.
-- 16/12 au soir : un jeu fige apres 25 ou 35 minutes ne comptait jamais, le temoin etait efface a 5 minutes. Il reste
-- desormais jusqu'a la fin de la partie. Ces chutes-la ne coupent rien toutes seules (beaucoup viennent d'autre chose, et
-- le multicoeur double presque les FPS) : a la deuxieme en 12 heures, on PROPOSE au joueur de l'eteindre, une fois.
-- La question ne sort que si le serveur l'allume (ark_multicoeur_question, 0 par defaut). F.Chutes() donne le compte.

if SERVER then return end

ARK_FPS = ARK_FPS or {}
local F = {}
ARK_FPS.Fils = F

local FICHIER = "ark_fps_fils.json"
-- r_threaded_particles et cl_threaded_bone_setup n'ont rien a faire ici : ils font planter le jeu (cl_fps_fils_surs.lua)
local FILS = {
    { "gmod_mcore_test",                "1"  },
    { "mat_queue_mode",                 "-1" },
    { "studio_queue_mode",              "1"  },
    { "cl_threaded_client_leaf_system", "1"  },
    { "r_threaded_client_shadow_manager","1" },
    { "r_threaded_renderables",         "1"  },
    { "r_queued_ropes",                 "1"  },
}

-- sort = tire par le serveur ; coupe = raison d'une coupure ; pose = allume par nous ; temoin = partie en cours
-- avec le multicoeur, efface quand on quitte normalement (vrai = les 5 premieres minutes, "jeu" = ensuite) ;
-- debut = heure de cette partie ; plantages = parties de suite finies dans leurs 5 premieres minutes ; chutes = debuts
-- des parties mal finies, 12 h au plus ; demande = heure de la derniere proposition d'eteindre ; releve = ms ;
-- choix = reglage fait par le joueur dans /fps (vrai / faux), qui passe avant son mode et le tirage ;
-- fin = fin d'une coupure « plantage » ; coupures = combien de suite ;
-- arret = coupe chez tous par le serveur (ark_multicoeur_ok 0), passe avant tout le reste
local s = file.Read(FICHIER, "DATA")
local E = s and util.JSONToTable(s)
if not istable(E) then E = {} end
-- Fichier abime ou modifie a la main : un champ du mauvais type est oublie, sinon une erreur ici couperait tout le mode FPS.
for k, v in pairs({ plantages = "number", coupures = "number", debut = "number", fin = "number", demande = "number",
    chutes = "table", releve = "table" }) do
    if type(E[k]) ~= v then E[k] = nil end
end
if E.releve and not (isnumber(E.releve.ms) and isnumber(E.releve.autour)) then E.releve = nil end
for i = #(E.chutes or {}), 1, -1 do if not isnumber(E.chutes[i]) then table.remove(E.chutes, i) end end
local function Ecrire() file.Write(FICHIER, util.TableToJSON(E)) end

local function Boost()
    local c = file.Read("ark_fps_choice.txt", "DATA")
    return c == "boost" or c == "ultra"
end

local function DuMode() return Boost() or E.sort == true end
local function Voulu()
    if E.arret or E.coupe then return false end
    if E.choix ~= nil then return E.choix end
    return DuMode()
end

local MEMOIRE = 12 * 3600
local COUPURES = { 1, 7, 30 }   -- jours : premiere coupure « plantage », deuxieme, suivantes

local essai   -- multicoeur rendu a cette connexion, apres une coupure « plantage » arrivee a sa fin
local function Poser()
    local mc = GetConVar("gmod_mcore_test")
    -- deja a 1 sans que ce soit nous : c'est le joueur (autoexec, options de lancement)
    local perso = mc ~= nil and mc:GetString() == "1" and not E.pose
    -- une partie mal finie est datee de son debut : on ne l'apprend qu'au retour du joueur, parfois le lendemain
    local ici, chutes = os.time(), E.chutes or {}
    if E.temoin then chutes[#chutes + 1] = E.debut or ici end
    for i = #chutes, 1, -1 do if ici - chutes[i] > MEMOIRE then table.remove(chutes, i) end end
    E.chutes = chutes[1] and chutes or nil
    E.plantages = E.temoin == true and (E.plantages or 0) + 1 or nil
    if E.plantages and E.plantages >= 2 then
        E.coupures = math.Clamp(math.floor(E.coupures or 0) + 1, 1, #COUPURES)
        E.coupe, E.plantages, E.dire = "plantage", nil, true
        E.fin = ici + COUPURES[E.coupures] * 86400
    elseif E.coupe == "plantage" and ici >= (E.fin or 0) then
        essai, E.coupe, E.fin, E.plantages = true, nil, nil, 1   -- nouvel essai ; une coupure d'avant le 17/12 n'a pas de fin : essai tout de suite
    end
    local allume = not perso and Voulu()
    E.pose = allume or nil
    E.temoin = allume or nil
    E.debut = allume and ici or nil
    Ecrire()   -- le temoin est sur le disque avant d'allumer
    if not perso or Boost() then
        for _, o in ipairs(FILS) do
            local cv, v = GetConVar(o[1]), (perso or allume) and o[2] or "0"
            if cv and cv:GetString() ~= v then RunConsoleCommand(o[1], v) end
        end
    elseif not file.Exists("ark_fps_fils_rendus.txt", "DATA") then
        -- mat_queue_mode est archive : le 0 pose par une ancienne version annulait le choix du joueur. Rendu une fois.
        file.Write("ark_fps_fils_rendus.txt", "1")
        local cv = GetConVar("mat_queue_mode")
        if cv and cv:GetString() == "0" then RunConsoleCommand("mat_queue_mode", cv:GetDefault()) end
    end
    return perso, perso or allume
end

-- Une seule fois par connexion : un fichier relu en pleine partie ne repose rien.
if ARK_FPS.FilsActifs == nil then
    ARK_FPS.FilsPerso, ARK_FPS.FilsActifs = Poser()
    -- Une lettre lue par le serveur, qui compte les joueurs par cas (sv_fpsboost.lua). Aucun message reseau.
    CreateClientConVar("ark_multicoeur_etat", "", false, true)
    RunConsoleCommand("ark_multicoeur_etat", ARK_FPS.FilsPerso and "a" or E.arret and "s"
        or E.coupe and ({ plantage = "p", lent = "l", reset = "r" })[E.coupe]
        or ARK_FPS.FilsActifs and (essai and "e" or "m") or E.choix == false and "c" or "n")
end

-- ── Pour /fps et l'ecran des reglages ───────────────────────────
function F.Actif() return ARK_FPS.FilsActifs end
function F.Voulu() return ARK_FPS.FilsPerso or Voulu() end
function F.EnAttente() return F.Voulu() ~= ARK_FPS.FilsActifs end
function F.DuMode() return DuMode() end
function F.Choisi() return E.choix end

-- Un clic dans /fps efface une coupure passee ; /fpsreset en pose une.
function F.Rearmer() E.coupe, E.plantages, E.releve, E.chutes, E.fin, E.coupures = nil, nil, nil, nil, nil, nil Ecrire() end
function F.Couper(raison) E.coupe = raison Ecrire() end
function F.Choisir(v) E.choix = v Ecrire() end
function F.Arrete() return E.arret == true end

-- Quitter en plein combat ou menotte serait une fuite.
function F.Refus()
    local lp = LocalPlayer()
    if not IsValid(lp) then return "pas encore en jeu" end
    if lp:GetNWBool("Ark_InCombat", false) then return "pas en combat" end
    if lp:GetNWBool("Ark_KO", false) then return "pas à terre" end
    if lp:GetNWBool("Ark_Cuffed", false) then return "pas menotté" end
    if lp:GetNWBool("Ark_InCustody", false) then return "pas en garde à vue" end
    if lp:GetNWBool("Ark_Carried", false) then return "pas porté" end
end

local function Dire(...) chat.AddText(Color(255, 220, 120), "[Arkaïa FPS] ", color_white, ...) end

function F.Rejoindre()
    local refus = F.Refus()
    if refus then Dire("Impossible de rejoindre maintenant : " .. refus .. ".") return false end
    RunConsoleCommand("retry")
    return true
end

-- Apres un choix fait en jeu, si le multicoeur doit changer. Jamais de reconnexion automatique.
function F.Proposer()
    if not F.EnAttente() then return end
    Derma_Query(
        (F.Voulu() and "Le multicœur s'activera à ta prochaine connexion.\nC'est lui qui donne le plus de FPS."
            or "Le multicœur s'arrêtera à ta prochaine connexion.")
        .. "\n\nTu peux rejoindre le serveur tout de suite, ou continuer à jouer.\nCompte environ 4 minutes pour revenir.",
        "Rejoindre le serveur ?",
        "Rejoindre maintenant", F.Rejoindre,
        "Plus tard", function() end
    )
end

function F.Chutes() return #(E.chutes or {}) end

-- Deux parties mal finies en 12 heures : on propose, le joueur decide. Une fois par soiree, jamais par-dessus un menu.
local function ProposerArret()
    local lp, cv = LocalPlayer(), GetConVar("ark_multicoeur_question")
    if not cv or cv:GetString() ~= "1" then return end
    if not IsValid(lp) or not lp:Alive() or F.Refus() or vgui.CursorVisible() or not system.HasFocus() then return end
    timer.Remove("ARK_FPS_Chutes")
    if not E.chutes or E.coupe then return end
    E.demande = os.time()
    Ecrire()
    Derma_Query("Ton jeu s'est fermé " .. #E.chutes .. " fois tout seul aujourd'hui.\nSur certains PC, le multicœur peut en être la cause."
        .. "\n\nL'éteindre fait perdre beaucoup de FPS. Tu peux le remettre dans /fps.",
        "Éteindre le multicœur ?",
        "L'éteindre", function() F.Choisir(false) F.Proposer() hook.Run("ARK_FPS_Change") end,
        "Le garder", function() end)
end

-- ── Pendant la partie : on observe, on ne bascule rien ──────────
-- Tirage du serveur : le meme joueur garde le meme sort, et monter le pourcentage n'enleve personne.
local function Tire()
    local cv = GetConVar("ark_multicoeur_normal")
    local part = cv and tonumber(cv:GetString()) or 0
    return part > 0 and tonumber(util.CRC(LocalPlayer():SteamID64() or "0")) % 100 < part or nil
end

local function Lieu()
    local z = LocalPlayer():GetPos().z
    return z > 9600 and "konoha" or z < -5100 and z > -11800 and "kiri" or z > -5000 and z < 2730 and "neutre" or nil
end

-- Un PC a peu de coeurs peut y perdre. On compare deux connexions, une sans et une avec : meme zone, meme nombre
-- de joueurs autour (a 5 pres), 3 minutes au premier plan. 25 % plus lent : coupe a la connexion suivante.
local function Relever()
    if ARK_FPS.FilsPerso or Boost() or E.coupe or E.choix ~= nil or E.sort ~= true then return end
    local avec, ref = ARK_FPS.FilsActifs, E.releve
    if not avec and ref or avec and not ref then return end   -- deja releve, ou rien a comparer
    local temps, images, zone, autour, compte = 0, 0, nil, 0, false
    local avant = SysTime()
    timer.Create("ARK_FPS_Releve", 2, 0, function()
        local z, n = Lieu(), 0
        for _, p in ipairs(player.GetAll()) do if not p:IsDormant() then n = n + 1 end end
        if z ~= zone or math.abs(n - autour) > 5 then temps, images, zone, autour = 0, 0, z, n end
        compte = z ~= nil and (not avec or z == ref.zone and math.abs(n - ref.autour) <= 5)
    end)
    local function Fin()
        hook.Remove("PostRender", "ARK_FPS_Releve")
        timer.Remove("ARK_FPS_Releve")
    end
    hook.Add("PostRender", "ARK_FPS_Releve", function()
        local dt = SysTime() - avant
        avant = avant + dt
        if not compte or dt > 0.25 or not system.HasFocus() then return end
        temps, images = temps + dt, images + 1
        if temps < 180 then return end
        Fin()
        if Boost() or E.coupe or E.choix ~= nil then return end
        local ms = temps / images * 1000
        if not avec then
            E.releve = { ms = ms, zone = zone, autour = autour }
        else
            print(string.format("[ARK FPS] multicoeur : %.1f ms par image sans, %.1f avec", ref.ms, ms))
            if ms > ref.ms * 1.25 then
                E.coupe = "lent"
                Dire("Le multicœur ralentit ton PC : il sera coupé à ta prochaine connexion.")
            end
            E.releve = nil
        end
        Ecrire()
    end)
end

local function FinPropre()
    if not E.temoin then return end
    E.temoin, E.plantages, E.coupures = nil, nil, nil
    Ecrire()
end
hook.Add("ShutDown", "ARK_FPS_Multicoeur", FinPropre)
local function DebutPasse()
    if not E.temoin then return end
    E.temoin, E.plantages, E.coupures = "jeu", nil, nil
    Ecrire()
end

hook.Add("InitPostEntity", "ARK_FPS_Multicoeur", function()
    timer.Simple(300, DebutPasse)
    if ARK_FPS.FilsActifs and not ARK_FPS.FilsPerso and F.Chutes() >= 2 and os.time() - (E.demande or 0) > MEMOIRE then
        timer.Create("ARK_FPS_Chutes", 10, 0, ProposerArret)
    end
    timer.Simple(30, function()
        if not E.dire then return end
        E.dire = nil
        Ecrire()
        Dire("Ton jeu s'est mal fermé au démarrage : le multicœur est coupé " .. (E.fin and os.date("jusqu'au %d/%m", E.fin) or "") .. ". Tape /fps pour le remettre tout de suite.")
    end)
    -- une minute : la valeur du serveur n'est pas toujours la des l'arrivee
    timer.Create("ARK_FPS_Tirage", 60, 0, function()
        if not IsValid(LocalPlayer()) then return end
        local sort, ok = Tire(), GetConVar("ark_multicoeur_ok")
        local arret = ok and ok:GetString() == "0" or nil
        if sort == E.sort and arret == E.arret then return end
        local tire = sort and not E.sort
        E.sort, E.arret = sort, arret
        Ecrire()
        if tire and F.EnAttente() and F.Voulu() then
            Dire("Le multicœur s'activera à ta prochaine connexion : plus de FPS, même image. Un souci ensuite ? Tape /fpsreset.")
        end
        hook.Run("ARK_FPS_Change")
    end)
    timer.Simple(120, Relever)
end)

