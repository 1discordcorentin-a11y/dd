-- oink.industries
-- lua source: addons/ark_escouade/lua/ark_escouade/cl_escouade_voice_volume.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- VOLUME DE VOIX PAR COEQUIPIER (escouade).
--
-- Chacun regle, pour lui seul, le volume de chaque membre de son escouade.
-- 100% l'unite du reglage : c'est un confort d'ecoute LOCAL, jamais une
-- information partagee — personne ne sait qu'on l'a baisse, et rien ne transite
-- par le reseau.
--
-- POURQUOI CA NE TOUCHE QUE L'ESCOUADE.
-- Le systeme de voix (ark_voice, ComputeHear) donne la PRIORITE au canal
-- d'escouade : deux joueurs de la meme escouade s'entendent toujours par ce
-- canal, quelle que soit la distance, et jamais en spatialise. Un coequipier
-- n'est donc jamais entendu "en proximite". Baisser son volume ne peut par
-- construction affecter que la voix d'escouade — un joueur hors escouade, lui,
-- n'est jamais concerne par ces reglages.
--
-- Le reglage est indexe par SteamID64 : il survit aux reconnexions, aux
-- changements de personnage et aux recompositions d'escouade. Un joueur qu'on a
-- baisse le reste s'il revient dans l'escouade plus tard.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_SQUAD_VOICE = ARK_SQUAD_VOICE or {}

local FILE = "ark_squad_voice_volume.json"

-- [steamid64] = facteur 0..1. Une entree absente vaut 1 (volume plein) : on ne
-- stocke que ce qui s'ecarte du defaut, le fichier reste minuscule.
ARK_SQUAD_VOICE.Levels = ARK_SQUAD_VOICE.Levels or {}

local dirty = false

local function Load()
    ARK_SQUAD_VOICE.Levels = {}
    if not file.Exists(FILE, "DATA") then return end

    local raw = file.Read(FILE, "DATA")
    local tbl = raw and util.JSONToTable(raw) or nil
    if not istable(tbl) then return end

    for sid, v in pairs(tbl) do
        local n = tonumber(v)
        -- Cle en STRING : un SteamID64 passe en cle de table serialisee revient
        -- en nombre et perd de la precision (17 chiffres). On force le texte.
        if n then ARK_SQUAD_VOICE.Levels[tostring(sid)] = math.Clamp(n, 0, 1) end
    end
end

-- Ecriture differee : deplacer un curseur declenche des dizaines de callbacks,
-- on ne veut pas un file.Write par pixel.
local function Save()
    dirty = true
    timer.Create("ARK_SquadVoice_Save", 1, 1, function()
        if not dirty then return end
        dirty = false
        file.Write(FILE, util.TableToJSON(ARK_SQUAD_VOICE.Levels))
    end)
end

Load()

function ARK_SQUAD_VOICE.Get(ply)
    if not IsValid(ply) then return 1 end
    local sid = ply:SteamID64()
    if not sid then return 1 end
    return ARK_SQUAD_VOICE.Levels[sid] or 1
end

-- Applique le facteur au moteur. SetVoiceVolumeScale est purement client : il
-- ne modifie que CE qu'on entend, jamais ce que le joueur emet.
-- Le Yamanaka qui porte une telepathie ne peut pas etre baisse.
--
-- Le curseur est deja masque dans le menu, mais un reglage POSE AVANT le lien
-- (du temps ou cette personne etait une simple coequipiere) resterait applique
-- et le rendrait inaudible en silence. On force donc son volume a plein tant
-- que le lien tient, sans effacer le reglage : il reprendra effet apres.
local function IsTelepathyCaster(ply)
    local st = _G.ARK_TELEPATHIE_STATE
    return st and st.active and IsValid(st.caster) and st.caster == ply or false
end

-- LE REGLAGE NE VAUT QUE DANS L'ESCOUADE.
--
-- SetVoiceVolumeScale est le volume MOTEUR du joueur, tous canaux confondus,
-- proximite comprise. Une fois pose, il etait reapplique toutes les 3 secondes
-- a TOUT LE MONDE — y compris a quelqu'un qui n'est plus coequipier depuis
-- longtemps — et il est ecrit sur le disque, donc il survivait aux
-- reconnexions et aux redemarrages.
--
-- Or le curseur qui permettrait de le remonter n'existe que sur la ligne d'un
-- membre de l'escouade EN COURS. Une fois l'escouade defaite, plus aucune
-- interface ne pouvait annuler la sourdine : la personne restait inaudible
-- pour toujours, meme en parlant a un metre. C'est le seul des symptomes
-- rapportes que rejoindre une autre escouade ne reparait pas.
--
-- Le facteur est donc DERIVE de l'appartenance a l'instant present. Le reglage
-- n'est pas efface : il reprend effet si la personne revient dans l'escouade.
local function EstCoequipier(ply)
    local membres = _G.SquadMembers
    if not membres or #membres == 0 then return false end

    local sid = ply:SteamID64()
    if not sid then return false end

    for i = 1, #membres do
        if membres[i].steamid == sid then return true end
    end
    return false
end

function ARK_SQUAD_VOICE.Apply(ply)
    if not IsValid(ply) or not ply.SetVoiceVolumeScale then return end

    if IsTelepathyCaster(ply) then
        ply:SetVoiceVolumeScale(1)
        return
    end

    local v = ARK_SQUAD_VOICE.Get(ply)

    -- Hors escouade, le reglage ne s'applique pas : volume plein. C'est ce qui
    -- rend la sourdine reversible, en trois secondes au plus.
    if v ~= 1 and not EstCoequipier(ply) then v = 1 end

    -- Joueur dans une bulle de dilatation temporelle : sa voix parvient
    -- etouffee. Multiplie ICI, au point de passage, pour que le reappliquage
    -- periodique du volume d'escouade ne leve pas la sourdine en douce.
    if ply:GetNWBool("Ark_TimeDilated", false) then
        v = v * ply:GetNWFloat("Ark_TimeVoice", 0.12)
    end

    ply:SetVoiceVolumeScale(v)
end

function ARK_SQUAD_VOICE.Set(ply, scale)
    if not IsValid(ply) then return end
    local sid = ply:SteamID64()
    if not sid then return end

    scale = math.Clamp(tonumber(scale) or 1, 0, 1)

    -- Retour au defaut : on RETIRE l'entree plutot que d'ecrire 1, pour que le
    -- fichier ne grossisse pas d'un enregistrement par joueur croise.
    if scale >= 0.999 then
        ARK_SQUAD_VOICE.Levels[sid] = nil
    else
        ARK_SQUAD_VOICE.Levels[sid] = scale
    end

    ARK_SQUAD_VOICE.Apply(ply)
    Save()
end

-- Le facteur vit sur l'entite joueur cote client : il est perdu des que celle-ci
-- est recreee (reconnexion du joueur, changement de map, sortie/entree de PVS).
-- On le repose donc periodiquement, a frequence basse — c'est le seul moyen
-- fiable, il n'existe pas de hook "cette entite joueur vient d'etre recreee".
-- Cout : une boucle sur les joueurs toutes les 3 s, uniquement s'il existe au
-- moins un reglage non par defaut.
timer.Create("ARK_SquadVoice_Reapply", 3, 0, function()
    if not next(ARK_SQUAD_VOICE.Levels) then return end
    for _, ply in ipairs(player.GetAll()) do
        ARK_SQUAD_VOICE.Apply(ply)
    end
end)

-- Application immediate quand quelqu'un commence a parler : evite d'entendre le
-- premier mot a plein volume juste apres une reconnexion.
hook.Add("PlayerStartVoice", "ARK_SquadVoice_ApplyOnTalk", function(ply)
    if not next(ARK_SQUAD_VOICE.Levels) then return end
    ARK_SQUAD_VOICE.Apply(ply)
end)

