-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_voix.lua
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

if SERVER then return end

-- ============================================================================
--  ARK_MEDICAL — LE MICRO PENDANT LES SOINS
--
--  Les ecrans de l'hopital (gestes, radiographie, operation, dossier, bureau,
--  ordonnances, facture, reve du patient endormi) et les QTE prennent la
--  souris, et les QTE prennent aussi le clavier. Un soignant dont le micro est
--  sur un bouton de souris, ou qui joue un QTE, ne pouvait plus parler a ses
--  collegues : sa touche n'arrivait plus au jeu.
--
--  On lit ici la touche de SON micro (son propre bind « +voicerecord ») et,
--  tant qu'un de ces ecrans est ouvert, c'est nous qui ouvrons et fermons sa
--  voix (permissions.EnableVoiceChat : GMod demande au joueur, une fois,
--  d'autoriser le serveur a activer son micro). Une touche de clavier laissee
--  au jeu marche deja toute seule : on n'y touche pas. Dans un champ de texte,
--  la lettre du micro est une lettre : on ne parle pas en ecrivant.
-- ============================================================================

local IsValid = IsValid

local function Ouvert(t, k) return t ~= nil and IsValid(t[k]) end

--- Un ecran de soin est-il ouvert ?
local function EcranDeSoin()
    return Ouvert(ARK_MED_MG, "Panel")
        or Ouvert(ARK_MEDICAL_UI, "Panel") or Ouvert(ARK_MEDICAL_UI, "InvEditor")
        or Ouvert(ARK_MEDICAL_OP, "Panel")
        or Ouvert(ARK_MEDICAL_OFFICE, "Panel")
        or Ouvert(ARK_MEDICAL_INVOICE, "Panel")
        or Ouvert(ARK_MEDICAL_RX, "Pad") or Ouvert(ARK_MEDICAL_RX, "View") or Ouvert(ARK_MEDICAL_RX, "List")
        or Ouvert(ARK_QTE, "Panel")
        or IsValid(ARK_MED_REVE)
end

-- la touche du micro, relue de temps en temps (le joueur peut la changer)
local touche, relue = nil, -1

local function ToucheDuMicro()
    local now = RealTime()
    if now - relue > 2 then
        relue = now
        local nom = input.LookupBinding("+voicerecord", true)
        touche = nom and input.GetKeyCode(nom) or nil
        if touche == -1 or touche == 0 then touche = nil end
    end
    return touche
end

local function EstSouris(code) return code >= MOUSE_FIRST and code <= MOUSE_LAST end

--- L'ecran a-t-il pris le clavier (et n'est-on pas en train d'ecrire) ?
local function ClavierPris()
    local f = vgui.GetKeyboardFocus()
    if IsValid(f) then return f:GetClassName() ~= "TextEntry" end
    return Ouvert(ARK_QTE, "Panel") and ARK_QTE.Panel:IsKeyboardInputEnabled()
end

local actif = false

local function Micro(on)
    if actif == on then return end
    actif = on
    if permissions and permissions.EnableVoiceChat then permissions.EnableVoiceChat(on) end
end

hook.Add("Think", "ARK_MED_MicroPendantLesSoins", function()
    if not EcranDeSoin() then
        if actif then Micro(false) end
        return
    end
    local code = ToucheDuMicro()
    if not code or code == MOUSE_WHEEL_UP or code == MOUSE_WHEEL_DOWN then
        if actif then Micro(false) end
        return
    end
    local veut = false
    if EstSouris(code) then
        veut = input.IsMouseDown(code)
    else
        -- au clavier : seulement si l'ecran a pris le clavier (sinon le bind
        -- marche tout seul), et jamais pendant qu'on ecrit
        if ClavierPris() then veut = input.IsKeyDown(code) end
    end
    Micro(veut)
end)

