-- oink.industries
-- lua source: addons/ark_particules/lua/autorun/!!!!_sh_ark_precache_differe.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- Tous droits réservés.
-- ───────────────────────────────────────────────────────────────
--
-- PRECACHE DIFFERE DES PARTICULES, cote client (08/12, allegement du chargement).
--
-- Au chargement du Lua, le client lancait ~1 600 PrecacheParticleSystem (dont 899 dans particles_init.lua) : chacun
-- lit les matieres et textures de son systeme, en plein chargement, ce qui fige les PC lents en fin de chargement.
-- Ceux des fichiers lus AVANT que leur PCF soit charge echouaient meme (« Attemped to precache unknown particle
-- system »), sans rien precacher.
--
-- Ce fichier, lu en tout premier (nom en « !!!! »), met chaque PrecacheParticleSystem du client en file. La file se
-- vide apres l'arrivee en jeu, 4 ms par image au plus. Tout effet cree par le Lua du client avant la fin de la file
-- (CreateParticleSystem, ParticleEffect, ParticleEffectAttach, Entity:CreateParticleEffect, util.ParticleTracer)
-- precache d'abord son systeme, comme avant. Rien ne change cote serveur, ni pour game.AddParticles.
--   · ark_precache_differe 0 (serveur, replique) : a l'arrivee en jeu, tout est precache d'un coup, puis plus de file.
--   · ark_precache_differe_perso 0 (client, archive) : idem pour soi.
--
-- LECTURE DES PCF APRES LA RELECTURE DES MATIERES (16/12, duree du chargement). game.AddParticles ne lit pas que le PCF :
-- il prend une reference sur la matiere de CHAQUE systeme du fichier. Or, juste apres notre Lua (entre Initialize et
-- InitPostEntity), le moteur relit toute matiere referencee, textures comprises : les 590 appels du client (31 309
-- systemes, dont 6 358 servent) y faisaient charger 3 363 matieres et 2,26 Go de textures a chaque joueur.
-- ark_pcf_apres (serveur, replique, lu par le client a chaque connexion ; revient a 0 a chaque demarrage du serveur) :
--   · 0 : les PCF sont lus avant la relecture, comme toujours ;
--   · 1 : ils sont lus a l'arrivee (InitPostEntity, encore sous l'ecran de chargement), puis les matieres des systemes
--         utilises (ark_particules/cl_matieres_effets.lua, genere) sont chargees une a une, surtout pendant le menu du
--         personnage ;
--   · 2 : essai seulement (serveur ferme) : aucun PCF lu, pour mesurer ce qu'ils coutent.
-- Un PCF demande plusieurs fois n'est lu qu'une fois, a la place de sa DERNIERE demande : pour un systeme defini dans
-- plusieurs fichiers, le dernier lu gagne, donc le gagnant est le meme.

local CV = CreateConVar("ark_precache_differe", "1", FCVAR_REPLICATED,
    "Particules : precache du client etale apres l'arrivee en jeu (0 = tout d'un coup a l'arrivee).", 0, 1)

local CV_PCF = CreateConVar("ark_pcf_apres", "0", FCVAR_REPLICATED,
    "Particules : 1 = PCF lus par le client apres la relecture des matieres ; 0 = avant ; 2 = jamais (mesure).", 0, 2)

if SERVER then AddCSLuaFile("ark_particules/cl_matieres_effets.lua") end
if SERVER then return end

local CV_PERSO = CreateClientConVar("ark_precache_differe_perso", "1", true, false,
    "Particules : 0 = precacher toutes les particules d'un coup a l'arrivee en jeu.", 0, 1)

-- Etat global : un rechargement a chaud du fichier garde les fonctions d'origine et la file.
local P = ARK_PRECACHE_PARTICULES
if not P then
    P = {
        orig = PrecacheParticleSystem,   -- la vraie fonction du moteur
        crea = {},                       -- fonctions de creation d'origine, par nom
        fait = {},                       -- [nom] = true : precache par ce fichier
        attente = {},                    -- [nom] = true : en file
        file = {}, n = 0, tete = 1,
        pret = false,                    -- arrivee en jeu passee : la file peut se vider
        direct = false,                  -- interrupteur coupe : plus de file
        enCours = false,
        stats = { enfile = 0, faits = 0, aLaDemande = 0, debut = nil, fin = nil },
    }
    ARK_PRECACHE_PARTICULES = P
end
if type(P.orig) ~= "function" then return end

local BUDGET = 0.004          -- s par image
local BUDGET_MENU = 0.020     -- s par image tant qu'aucun personnage n'est choisi (rien a jouer)

-- ── Lecture des PCF ───────────────────────────────────────────────
P.pcf = P.pcf or { liste = {}, place = {}, n = 0, demandes = 0, lus = false, ajouter = game.AddParticles }
local PCF = P.pcf

local function LirePCF(moment)
    if PCF.lus then return end
    PCF.lus = true
    local t0, n = SysTime(), 0
    for i = 1, PCF.n do
        local f = PCF.liste[i]
        if f then
            -- Une lecture en erreur ne coute que son fichier : la boucle ne se refait jamais.
            local ok, err = pcall(PCF.ajouter, f)
            if ok then n = n + 1 else ErrorNoHalt("[Ark Particules] PCF non lu : " .. f .. " : " .. tostring(err) .. "\n") end
        end
    end
    PCF.duree, PCF.nombre, PCF.moment = SysTime() - t0, n, moment
    PCF.liste, PCF.place = {}, {}
    print(string.format("[Ark Particules] %d PCF lus en %.1f s (%s, %d demandes)", n, PCF.duree, moment, PCF.demandes))
end

game.AddParticles = function(f, ...)
    if PCF.lus or type(f) ~= "string" then return PCF.ajouter(f, ...) end
    PCF.demandes = PCF.demandes + 1
    local cle = string.lower(f)
    local avant = PCF.place[cle]
    if avant then PCF.liste[avant] = false end
    PCF.n = PCF.n + 1
    PCF.liste[PCF.n], PCF.place[cle] = f, PCF.n
end

-- Initialize passe juste AVANT la relecture des matieres : en mode 0, tout se lit ici.
hook.Add("Initialize", "ArkPcfApres", function()
    PCF.mode = CV_PCF:GetInt()
    if PCF.mode == 0 then LirePCF("avant la relecture") end
end)

-- ── Matieres des systemes utilises ────────────────────────────────
-- IMaterial:Width() charge la matiere et ses textures si elles ne le sont pas. Les plus lourdes d'abord, pendant le
-- menu du personnage ; une fois en jeu, une image sur six, pour ne jamais enchainer les lectures en combat.
local MAT = { tete = 1, liste = {} }
P.mat = MAT

local function EnMenu()
    local moi = LocalPlayer()
    return not IsValid(moi) or moi:GetNWInt("CharacterId", 0) == 0
end

local function PasMatieres()
    local menu = EnMenu()
    if not menu and FrameNumber() % 6 ~= 0 then return end
    local t0 = SysTime()
    local budget = menu and BUDGET_MENU or BUDGET
    while MAT.liste[MAT.tete] do
        local t1 = SysTime()
        local m = Material(MAT.liste[MAT.tete])
        if m and not m:IsError() then m:Width() end
        MAT.tete = MAT.tete + 1
        local t = SysTime()
        if t - t1 > MAT.pire then MAT.pire, MAT.pireNom = t - t1, MAT.liste[MAT.tete - 1] end
        if not menu then
            MAT.enJeu = MAT.enJeu + 1
            if t - t1 > MAT.pireJeu then MAT.pireJeu = t - t1 end
        end
        MAT.travail = MAT.travail + (t - t1)
        if t - t0 > budget then return end
    end
    hook.Remove("Think", "ArkPcfMatieres")
    MAT.fin = SysTime()
    print(string.format("[Ark Particules] %d matieres d'effets chargees en %.0f s (%.1f s de travail, pire %.0f ms : %s ; %d en jeu, pire %.0f ms)",
        MAT.tete - 1, MAT.fin - MAT.debut, MAT.travail, MAT.pire * 1000, tostring(MAT.pireNom), MAT.enJeu, MAT.pireJeu * 1000))
end

local function ChargerMatieres()
    MAT.liste = include("ark_particules/cl_matieres_effets.lua") or {}
    MAT.debut, MAT.travail, MAT.pire = SysTime(), 0, 0
    MAT.enJeu, MAT.pireJeu = 0, 0
    hook.Add("Think", "ArkPcfMatieres", PasMatieres)
end

local function Faire(nom)
    if P.fait[nom] then return end
    if not PCF.lus and PCF.mode ~= 2 then LirePCF("a la demande") end
    P.fait[nom] = true
    P.stats.faits = P.stats.faits + 1
    P.orig(nom)
end

local function Pas()
    local t0 = SysTime()
    while P.tete <= P.n do
        local nom = P.file[P.tete]
        P.tete = P.tete + 1
        if P.attente[nom] then
            P.attente[nom] = nil
            Faire(nom)
            if SysTime() - t0 > BUDGET then return end
        end
    end
    P.file, P.n, P.tete = {}, 0, 1
    P.enCours = false
    P.stats.fin = SysTime()
    hook.Remove("Think", "ArkPrecacheDiffere")
end

local function Demarrer()
    if P.enCours or P.tete > P.n then return end
    P.enCours = true
    P.stats.debut = P.stats.debut or SysTime()
    hook.Add("Think", "ArkPrecacheDiffere", Pas)
end

local function ToutFaire()
    while P.tete <= P.n do
        local nom = P.file[P.tete]
        P.tete = P.tete + 1
        if P.attente[nom] then
            P.attente[nom] = nil
            Faire(nom)
        end
    end
    P.file, P.n, P.tete = {}, 0, 1
    P.enCours = false
    hook.Remove("Think", "ArkPrecacheDiffere")
end

PrecacheParticleSystem = function(nom, ...)
    if type(nom) ~= "string" or nom == "" or P.direct then return P.orig(nom, ...) end
    if P.fait[nom] or P.attente[nom] then return end
    P.attente[nom] = true
    P.n = P.n + 1
    P.file[P.n] = nom
    P.stats.enfile = P.stats.enfile + 1
    if P.pret then Demarrer() end
end

-- Un systeme encore en file est precache juste avant sa premiere creation par le Lua du client.
local function Avant(nom)
    if not PCF.lus and PCF.mode ~= 2 then LirePCF("a la demande") end
    if P.attente[nom] then
        P.attente[nom] = nil
        P.stats.aLaDemande = P.stats.aLaDemande + 1
        Faire(nom)
    end
end

local function Envelopper(tab, cle, id, pos)
    local orig = P.crea[id]
    if not orig then
        orig = rawget(tab, cle)
        if type(orig) ~= "function" then return end
        P.crea[id] = orig
    end
    if pos == 1 then
        tab[cle] = function(a, ...)
            Avant(a)
            return orig(a, ...)
        end
    else
        tab[cle] = function(a, b, ...)
            Avant(b)
            return orig(a, b, ...)
        end
    end
end

Envelopper(_G, "CreateParticleSystem", "CreateParticleSystem", 2)                  -- (ent, nom, ...)
Envelopper(_G, "CreateParticleSystemNoEntity", "CreateParticleSystemNoEntity", 1)  -- (nom, pos, ang)
Envelopper(_G, "ParticleEffect", "ParticleEffect", 1)                              -- (nom, pos, ang, parent)
Envelopper(_G, "ParticleEffectAttach", "ParticleEffectAttach", 1)                  -- (nom, type, ent, attache)
if util then
    Envelopper(util, "ParticleTracer", "util.ParticleTracer", 1)
    Envelopper(util, "ParticleTracerEx", "util.ParticleTracerEx", 1)
end
local ENT = FindMetaTable("Entity")
if ENT then Envelopper(ENT, "CreateParticleEffect", "Entity:CreateParticleEffect", 2) end   -- (self, nom, ...)

local function Arrivee()
    if P.pret then return end
    P.pret = true
    if PCF.mode == 2 and not PCF.lus then
        PCF.lus = true
        print("[Ark Particules] ESSAI : " .. PCF.demandes .. " demandes de PCF ignorees (ark_pcf_apres 2)")
        return
    end
    -- Un effet cree avant l'arrivee a pu faire lire les PCF « a la demande » : les matieres restent a charger.
    if not PCF.lus then LirePCF("apres la relecture") end
    if PCF.mode == 1 then ChargerMatieres() end
    if not CV:GetBool() or not CV_PERSO:GetBool() then
        P.direct = true
        ToutFaire()
        return
    end
    Demarrer()
end

if IsValid(LocalPlayer()) then
    Arrivee()                -- rechargement a chaud, deja en jeu
else
    hook.Add("InitPostEntity", "ArkPrecacheDiffere", Arrivee)
end

-- Bilan en console : ark_precache_differe_etat
concommand.Add("ark_precache_differe_etat", function()
    local s = P.stats
    print(string.format("[Ark Particules] precache differe : %d mis en file, %d precaches, %d a la demande, %d en attente%s",
        s.enfile, s.faits, s.aLaDemande, P.n - P.tete + 1,
        (s.debut and s.fin) and string.format(", file videe en %.1f s", s.fin - s.debut) or ""))
end)

