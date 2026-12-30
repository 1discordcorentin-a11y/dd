-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_transfusion.lua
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

--
--  LA POSE D'UNE TRANSFUSION, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Le geste se joue dans cl_medical_transfusion.lua : contrôle ultime au lit
--  du patient, préparation de la ligne, pose du cathéter, réglage du débit,
--  surveillance. Ici vivent les chiffres que les deux côtés lisent pareil :
--  les temps imposés (le serveur en déduit le temps d'une pose parfaite, sous
--  lequel une réussite n'a pas pu être jouée), et la lecture des groupes —
--  quels antigènes porte un sang, qui peut recevoir quoi.
--

ARK_MED_TRANSFU = ARK_MED_TRANSFU or {}
local X = ARK_MED_TRANSFU

X.Tempo = {
    transition     = 0.7,   -- s : bandeau d'un temps, la main attend
    melange        = 0.8,   -- s : la spatule melange un puits d'elle-meme
    melange_decal  = 0.15,  -- s : d'un puits au suivant
    chambre_min    = 0.33,  -- chambre compte-gouttes : la plage juste
    chambre_max    = 0.55,
    purge          = 2.2,   -- s : la tubulure se remplit, clamp grand ouvert
    purge_ok       = 0.9,   -- part de la tubulure remplie : on peut refermer
    purge_grace    = 0.6,   -- s : le liquide au bout avant qu'il goutte
    souffle        = 0.4,   -- s : la ligne prete, on la voit avant la suite
    aiguille_vmax  = 12,    -- mm/s
    gaine          = 1.5,   -- mm : la gaine du catheter s'arrete avant la pointe
    catheter_mm    = 25,    -- mm de catheter qui glisse dans la veine
    pose           = 1.5,   -- s : catheter, mandrin, garrot, branchement
    debit_min      = 20,    -- gouttes/min : debit de depart (15 premieres minutes)
    debit_max      = 30,
    debit_tenue    = 1.5,   -- s : le debit tenu dans la plage
    perf_debit_min = 35,    -- pose de perfusion : un litre en huit heures
    perf_debit_max = 50,
    surveillance   = 5,     -- s : les 15 premieres minutes, resserrees
    reaction       = 2,     -- s apres le debut : un rejet se declare
    reaction_delai = 4,     -- s pour arreter avant le choc
    stop           = 0.4,   -- s : le bouton d'arret se tient
}

X.GROUPES = { "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-" }

--- Les antigenes d'un groupe : A, B (systeme ABO) et D (rhesus).
function X.Antigenes(g)
    g = isstring(g) and g or ""
    local abo, rh = string.match(g, "^(%u+)([%+%-])$")
    abo = abo or ""
    return {
        A = abo == "A" or abo == "AB",
        B = abo == "B" or abo == "AB",
        D = rh == "+",
    }
end

--- `recu` peut-il recevoir le sang `donne` ? La table qui fait foi est celle
--- de la fiche patient (sh_medical_file).
function X.Compatible(recu, donne)
    local t = ARK_MEDICAL and ARK_MEDICAL.File and ARK_MEDICAL.File.CanReceiveFrom
    for _, g in ipairs(t and t[recu] or {}) do
        if g == donne then return true end
    end
    return false
end

--- Le temps d'une pose parfaite : la somme de ce que le geste impose, sans
--- rien de ce qui depend de l'adresse. Le serveur y applique sa marge.
function X.DureeMini(mode)
    local T = X.Tempo
    -- la ligne purgee jusqu'a la zone verte, puis son souffle ; la pose du
    -- catheter ; le debit tenu dans la plage
    local commun = T.purge_ok * T.purge + T.souffle + T.pose + T.debit_tenue
    if mode == "perfusion" then
        return 3 * T.transition + commun
    end
    -- le dernier puits melange, puis la surveillance
    return 5 * T.transition + T.melange + 2 * T.melange_decal + commun + T.surveillance
end

