-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_prelevement.lua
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
--  LA PRISE DE SANG, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Le geste se joue dans cl_medical_prise_de_sang.lua. Ici vivent les chiffres
--  que les deux côtés doivent lire pareil :
--    · les temps imposés du geste (gonflement des veines, séchage, débit des
--      tubes, compression…) : l'écran les fait respecter, le serveur en déduit
--      le temps d'une prise de sang parfaite, sous lequel une réussite n'a pas
--      pu être jouée (sv_medical_minigame, DUREE_MINI) ;
--    · les tubes et leur ORDRE DE PRÉLÈVEMENT, celui d'un vrai laboratoire ;
--    · ce que le serveur dit du patient au moment de piquer (sang perdu,
--      anesthésie) : le geste s'y adapte.
--

ARK_MED_PRELEV = ARK_MED_PRELEV or {}
local P = ARK_MED_PRELEV

P.Tempo = {
    transition    = 0.7,   -- s : bandeau d'un temps, la main attend
    gonflement    = 0.8,   -- s : les veines se remplissent sous le garrot
    tension_min   = 0.50,  -- garrot : la plage juste
    tension_max   = 0.82,
    frottement    = 0.8,   -- s : la compresse imbibee passe sur la zone
    couverture    = 0.88,  -- part de la zone desinfectee
    sechage       = 1.0,   -- s : l'antiseptique seche, on n'y touche plus
    aiguille_vmax = 12,    -- mm/s : l'aiguille n'avance pas plus vite
    stable        = 0.4,   -- s immobile dans la veine
    vol_tube      = 0.35,  -- s : le tube vient au porte-tube
    tube          = 1.0,   -- s par tube, debit plein
    retrait       = 0.4,   -- s : l'aiguille sort sous la compresse
    compression   = 1.5,   -- s de compression a la fin
    garrot_max    = 50,    -- s : au-dela, le sang se concentre sous le garrot
    angle_min     = 10, angle_max = 45,
    angle_bon_min = 15, angle_bon_max = 30,
}

--- Les tubes, dans l'ORDRE DE PRÉLÈVEMENT d'un laboratoire : l'additif d'un
--- tube ne doit pas contaminer le suivant.
P.TUBES = {
    { id = "citrate",  nom = "CITRATE",  role = "coagulation", bouchon = { 120, 182, 236 } },
    { id = "sec",      nom = "SEC",      role = "serum",       bouchon = { 204, 46, 46 } },
    { id = "heparine", nom = "HEPARINE", role = "plasma",      bouchon = { 64, 172, 96 } },
    { id = "edta",     nom = "EDTA",     role = "numeration",  bouchon = { 138, 78, 178 } },
    { id = "fluorure", nom = "FLUORURE", role = "glycemie",    bouchon = { 150, 152, 160 } },
}
P.RANG = {}
for i, t in ipairs(P.TUBES) do P.RANG[t.id] = i end

--- Les tubes d'un geste, nettoyés : identifiants connus, sans doublon, dans
--- l'ordre de prélèvement. Une liste vide ou abîmée donne les deux tubes d'un
--- bilan simple.
function P.TubesValides(liste)
    local vus, out = {}, {}
    if istable(liste) then
        for _, id in ipairs(liste) do
            if isstring(id) and P.RANG[id] and not vus[id] then
                vus[id] = true
                out[#out + 1] = id
            end
        end
    end
    if #out == 0 then out = { "sec", "edta" } end
    table.sort(out, function(a, b) return P.RANG[a] < P.RANG[b] end)
    return out
end

--- Le temps d'une prise de sang parfaite : la somme de ce que le geste impose,
--- sans rien de ce qui depend de l'adresse. Le serveur y applique sa marge.
function P.DureeMini(c)
    local T = P.Tempo
    local n = #P.TubesValides(istable(c) and c.tubes or nil)
    -- quatre temps a l'ecran (le garrot, le reperage et la desinfection en
    -- forment un seul)
    return 4 * T.transition + T.gonflement + T.frottement + T.sechage + T.stable
        + n * (T.vol_tube + T.tube) + T.retrait + T.compression
end

if SERVER then
    --- Ce que le serveur sait du patient au moment de piquer, et les tubes du
    --- bilan (deux a quatre, tires ici pour que le plancher de duree les
    --- connaisse).
    function P.Preparer(mg, patient)
        local ids = {}
        for _, t in ipairs(P.TUBES) do ids[#ids + 1] = t.id end
        local n = math.random(2, 4)
        local pris = {}
        for _ = 1, n do
            local i = math.random(1, #ids)
            pris[#pris + 1] = table.remove(ids, i)
        end
        mg.tubes = P.TubesValides(pris)

        local st = IsValid(patient) and patient.ArkMed
        mg.bl = math.Clamp(math.floor(tonumber(istable(st) and st.bl) or 100), 0, 100)
        mg.dort = IsValid(patient) and patient:GetNWFloat("ArkMed_Sommeil", 0) > CurTime() or false
        return mg
    end
end

