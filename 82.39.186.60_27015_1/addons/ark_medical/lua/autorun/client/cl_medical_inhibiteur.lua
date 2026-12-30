-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_inhibiteur.lua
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

-- ============================================================================
--  L'inhibiteur de chakra, vu de l'interieur (sv_medical_inhibiteur).
--
--  Le serveur envoie des durees restantes ; on les pose sur notre horloge et
--  tout s'eteint de lui-meme a l'echeance — aucun message d'arret a attendre.
--
--  Ce qu'on ressent, tout passe par ARK_FX (un seul rendu pour tous les
--  effets d'ecran du serveur) :
--    la prise     la vue se voile de violet et se brouille (inhibition_prise)
--    le blocage   un monde terne et froid (inhibition), dont la longue descente
--                 fait la dissipation ; un vertige de loin en loin
--    le remede    une bouffee chaude, l'image reprend ses couleurs
-- ============================================================================

if not CLIENT then return end

ARK_MED_INHIB_CL = ARK_MED_INHIB_CL or { fin = 0, dissip = 0 }
local E = ARK_MED_INHIB_CL

local QUOI_PRISE, QUOI_REMEDE = 1, 2
local VERTIGES = "ARK_MED_Inhib_Vertiges"
local prochain = 0

-- Un vertige toutes les 25 a 45 s pendant le blocage. Le minuteur s'arrete
-- seul quand l'effet est passe : c'est sa duree de vie.
local function Surveiller()
    if timer.Exists(VERTIGES) then return end
    timer.Create(VERTIGES, 1, 0, function()
        local now = CurTime()
        if now >= E.dissip then
            timer.Remove(VERTIGES)
            return
        end
        if now < E.fin and now >= prochain then
            prochain = now + math.Rand(25, 45)
            if ARK_FX then ARK_FX.JouerLocal("inhibition_vertige", 0.8) end
        end
    end)
end

net.Receive("ARK_MED_Inhib_Etat", function()
    local resteFin, resteDissip = net.ReadFloat(), net.ReadFloat()
    local quoi = net.ReadUInt(2)
    local now = CurTime()
    E.fin    = resteFin > 0 and now + resteFin or 0
    E.dissip = resteDissip > 0 and now + resteDissip or 0

    if quoi == QUOI_PRISE then
        prochain = now + math.Rand(15, 25)
        Surveiller()
    end

    if not ARK_FX then return end
    if quoi == QUOI_PRISE then
        -- le plateau dure tout le blocage, la descente (30 s) fait la dissipation
        local p = ARK_FX.Presets and ARK_FX.Presets["inhibition"]
        ARK_FX.JouerLocal("inhibition_prise", 1)
        ARK_FX.JouerLocal("inhibition", 0.9, resteFin + (p and p.fadeOut or 30))
    elseif quoi == QUOI_REMEDE then
        ARK_FX.CouperLocal("inhibition", true)
        ARK_FX.CouperLocal("inhibition_vertige", true)
        ARK_FX.JouerLocal("chakra_retour", 1)
    else
        ARK_FX.CouperLocal("inhibition")
        ARK_FX.CouperLocal("inhibition_vertige")
    end
end)

-- Meme refus que le serveur : sans lui, le dash partirait cote client et
-- serait rattrape une fraction de seconde plus tard.
hook.Add("Ark_DeplacementRefuse", "ARK_Med_Inhib_Deplacement", function(ply, quoi)
    if (quoi == "dash" or quoi == "double_saut") and ply == LocalPlayer()
        and E.fin > CurTime() then
        return true
    end
end)

