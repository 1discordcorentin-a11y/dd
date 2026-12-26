-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/soins/10_donnees.lua
-- shared/soins/10_donnees.lua : données du poste de secours (port de lbdh_medic_npc/sh_blesses.lua).
-- Un blessé PNJ arrive sur un lit ; le médecin l'examine, trouve ses blessures, le soigne dans le bon ordre, remplit
-- sa fiche et décide de son sort. La simulation tourne sur le serveur (server/soins/) ; le client n'affiche que ce
-- que le médecin a découvert. Les textes sont des CLÉS (00_lang_fr.lua / 01_lang_en.lua) : plus aucune phrase ici.
-- Logique de simulation inchangée (validée le 07/11) ; seules les étiquettes deviennent des clés.
local E = LBDH_ENTR
E.Soins = E.Soins or {}
local B = E.Soins
LBDH_BLESSES = B   -- ancien nom global (scripts d'essai lbdh_tests du 07/11)

local PFX = "lbdh_entr.soins."
function B.Cle(k) return PFX .. k end

B.Config = {
    Actif = true,

    -- 1 seconde réelle = EchelleTemps secondes de l'horloge du blessé.
    EchelleTemps = 10,

    -- Arrivées automatiques : toutes les IntervalleArrivee secondes, chaque lit vide d'un camp où un médecin est en
    -- service reçoit un blessé avec la probabilité ChanceArrivee. Le niveau ne dépasse pas le palier le plus haut des
    -- médecins du camp en service.
    IntervalleArrivee = 300,
    ChanceArrivee = 0.5,

    -- Un blessé que personne ne prend en charge (ou que son médecin a laissé) est emmené au bout de ce délai (s).
    AttenteMax = 600,

    -- Le lit se libère ce nombre de secondes après la fin (évacué ou mort).
    DelaiLiberation = 25,

    -- Demande d'un blessé d'entraînement sur un lit vide ([E]) : délai par médecin entre deux demandes (s).
    CooldownDemande = 60,

    -- Distance max entre le médecin et le lit pour agir (unités).
    Portee = 160,

    -- Médecin loin de son blessé pendant ce temps (s) : l'exercice s'arrête (« parti du poste de secours »), le blessé
    -- reste sur le lit et un autre médecin peut le reprendre.
    AbsenceMax = 90,

    -- Le staff (superadmin) peut soigner et demander des blessés hors job médical, pour tester.
    StaffPeutSoigner = true,

    -- Multiplicateur des récompenses par niveau ; point de caisse à partir du niveau 2 seulement.
    NiveauMult = { 0.5, 1, 1.5 },
    NiveauPoints = 2,
}

-- Récompenses à la signature (valeurs de lbdh_medic_npc/sh_blesses.lua), calculées par la base (Terminer).
E.DeclarerJeu({
    id = "soins",
    nom = PFX .. "nom",
    icone = "first-aid",
    specialites = { "us_medical", "all_medical" },
    dureeMax = 2700,
    recompenses = {
        XPSpecialite = 40,    -- à 100/100 (120 XP de spécialité = 1 h de jeu)
        XPGeneral = 300,      -- à 100/100
        Points = 1,           -- point de caisse si la note atteint SeuilPoints (niveau 2 ou plus)
        SeuilPoints = 80,
        SeuilRecompense = 50, -- rien sous cette note
        ParHeure = 6,         -- blessés récompensés par heure glissante
        PointsParHeure = 3,
    },
})

-- Zones du corps, dans l'ordre réseau (index 1..n). Nom : clé zone.<id> (majuscule) et zonem.<id> (dans une phrase).
B.Zones = {
    { id = "tete" },
    { id = "cou" },
    { id = "thorax_d", thorax = true },
    { id = "thorax_g", thorax = true },
    { id = "abdomen" },
    { id = "bras_d", membre = true },
    { id = "bras_g", membre = true },
    { id = "jambe_d", membre = true, jambe = true },
    { id = "jambe_g", membre = true, jambe = true },
    { id = "dos", dos = true },
    { id = "fesses", dos = true },
}
B.ZoneIndex = {}
for i, z in ipairs(B.Zones) do
    z.index = i
    z.nom = PFX .. "zone." .. z.id
    z.nomMin = PFX .. "zonem." .. z.id
    B.ZoneIndex[z.id] = z
end

-- Types de blessures. vrai = débriefing ; vu = ce que voit le médecin (clés type.<cle>.vrai / .vu).
B.TypesOrdre = { "art", "vein", "eraf", "eclatSup", "eclatProf", "souffle", "fracO", "fracF", "brul2", "brul3", "abdo", "crane", "gelure" }
B.Types = {
    art = { debit = 13, ouverte = true, art = true },
    vein = { debit = 2.6, ouverte = true },
    eraf = { debit = 0.25, ouverte = true, mineur = true },
    eclatSup = { debit = 0.8, ouverte = true, eclat = "sup" },
    eclatProf = { debit = 0.6, ouverte = true, eclat = "prof" },
    souffle = { debit = 1.2, ouverte = true, souffle = true },
    fracO = { debit = 2.2, ouverte = true, fracture = true, fracO = true },
    fracF = { debit = 0, fracture = true },
    brul2 = { debit = 0, brulure = 2 },
    brul3 = { debit = 0, brulure = 3 },
    abdo = { debit = 0.3, ouverte = true, interne = 1.5 },
    crane = { debit = 0.7, ouverte = true, crane = true },
    gelure = { debit = 0, gelure = true },
}
for i, k in ipairs(B.TypesOrdre) do
    local T = B.Types[k]
    T.index, T.cle = i, k
    T.vrai = PFX .. "type." .. k .. ".vrai"
    T.vu = PFX .. "type." .. k .. ".vu"
end

-- Scénarios : niveau 1 brancardier, 2 infirmier, 3 docteur. ctx = clé scen.sN.
B.Scenarios = {
    { niv = 1, bl = { { "eraf", "bras" } }, sang = 98, fiche = true },
    { niv = 1, bl = { { "eclatSup", "bras" }, { "eclatSup", "jambe" } }, sang = 95, fiche = true },
    { niv = 1, bl = { { "fracF", "bras" } }, sang = 100, fiche = true },
    { niv = 2, bl = { { "art", "jambe" } }, sang = 82, fiche = true, morphineAvant = true },
    { niv = 2, bl = { { "souffle", "thorax" } }, sang = 92, fiche = true },
    { niv = 2, bl = { { "brul2", "bras" }, { "brul3", "bras" }, { "brul2", "tete" } }, sang = 100, fiche = true },
    { niv = 2, bl = { { "fracO", "jambe" }, { "eclatSup", "bras" } }, sang = 88, fiche = true },
    { niv = 2, bl = { { "gelure", "jambe" }, { "gelure", "jambe2" } }, sang = 100, fiche = false, froid = true },
    { niv = 3, bl = { { "eraf", "bras" } }, sang = 96, fiche = false, blast = true },
    { niv = 3, bl = { { "abdo", "abdomen" }, { "vein", "bras" } }, sang = 86, fiche = false },
    { niv = 3, bl = { { "crane", "tete" }, { "eclatProf", "dos" } }, sang = 94, fiche = true, morphineAvant = true },
    { niv = 3, bl = { { "art", "jambe" }, { "fracO", "jambe" }, { "eclatProf", "fesses" }, { "souffle", "thorax" } }, sang = 80, fiche = false, froid = true },
}
for i, sc in ipairs(B.Scenarios) do sc.index, sc.ctx = i, PFX .. "scen.s" .. i end

-- Noms propres par camp (non traduits). Les produits, la fiche et les décisions sont des clés camp.<camp>.<cle>.
-- Les clés de camp sont celles de LBDH_MEDIC.FactionDe.
B.Camps = {
    us = {
        grades = { "Pvt.", "Pfc.", "Cpl.", "Sgt.", "S/Sgt.", "2nd Lt." },
        noms = { "Kowalski", "O'Brien", "Miller", "Russo", "Johnson", "Becker", "Dawson", "Hughes", "Novak", "Price" },
        unites = { "Co. B, 1st Bn.", "Co. E, 2nd Bn.", "Co. K, 3rd Bn.", "Btry. A, FA Bn." },
    },
    german = {
        grades = { "Schütze", "Gefreiter", "Obergefreiter", "Unteroffizier", "Feldwebel", "Leutnant" },
        noms = { "Becker", "Hartmann", "Krüger", "Vogel", "Schulz", "Wagner", "Lehmann", "Brandt", "Keller", "Roth" },
        unites = { "3. Kompanie", "7. Kompanie", "Pionier-Zug", "Granatwerfer-Zug" },
    },
}
B.NbDispo = 4
function B.CampDe(faction) return B.Camps[faction] and faction or "us" end
function B.Camp(faction) return B.Camps[B.CampDe(faction)] end
-- Clé d'un texte de camp : produit (morphine, sulfa, sulfaOral, plasma, serum), fiche, dispo1..4, nom.
function B.CampCle(faction, cle) return PFX .. "camp." .. B.CampDe(faction) .. "." .. cle end
function B.DispoCle(faction, i) return B.CampCle(faction, "dispo" .. i) end

B.Positions = { "plat", "jambes", "demi", "pls" }
function B.NomPosition(pos) return PFX .. "position." .. pos end
function B.NomConscience(c) return PFX .. "conscience.c" .. c end
function B.NomNiveau(n) return PFX .. "niveau.n" .. n end

-- Nombre court (0.5 -> « 0,5 » en français, « 0.5 » sinon). B.NombreTX : texte par langue ({ fr, en }) que
-- Limule.Text choisit dans la langue du destinataire (variables du débriefing, traduit au serveur).
function B.Nombre(x, lang)
    local s = string.format("%g", tonumber(x) or 0)
    if string.sub(tostring(lang or ""), 1, 2) == "fr" then s = (string.gsub(s, "%.", ",")) end
    return s
end
function B.NombreTX(x) return { fr = B.Nombre(x, "fr"), en = B.Nombre(x, "en") } end

-- Gestes. cat : zone / exam / soins. campCle : le nom vient du camp (produit). L'ordre fixe l'identifiant réseau.
-- dang : geste risqué (bordure rouge à l'écran, comme avant).
B.Actions = {
    { id = "couper",      cat = "zone",  dur = 3 },
    { id = "examiner",    cat = "zone",  dur = 3 },
    { id = "comprimer",   cat = "zone",  dur = 1 },
    { id = "garrot",      cat = "zone",  dur = 4 },
    { id = "compressif",  cat = "zone",  dur = 5 },
    { id = "sulfa",       cat = "zone",  campCle = "sulfa", dur = 2 },
    { id = "occl3",       cat = "zone",  dur = 5 },
    { id = "occl4",       cat = "zone",  dur = 5 },
    { id = "pince",       cat = "zone",  dur = 6, dang = true },
    { id = "attelle",     cat = "zone",  dur = 8 },
    { id = "pommade",     cat = "zone",  dur = 5 },
    { id = "sec",         cat = "zone",  dur = 4 },
    { id = "frictionner", cat = "zone",  dur = 4, dang = true },

    { id = "pouls",       cat = "exam",  dur = 15, comptage = true },
    { id = "fr",          cat = "exam",  dur = 15, comptage = true },
    { id = "ta",          cat = "exam",  dur = 6 },
    { id = "stetho",      cat = "exam",  dur = 4 },
    { id = "pupilles",    cat = "exam",  dur = 2 },
    { id = "ventre",      cat = "exam",  dur = 3 },
    { id = "peau",        cat = "exam",  dur = 2 },
    { id = "parler",      cat = "exam",  dur = 3 },
    { id = "ficheAvant",  cat = "exam",  dur = 2 },

    { id = "morphine",    cat = "soins", campCle = "morphine", dur = 2, dang = true },
    { id = "serum",       cat = "soins", campCle = "serum", dur = 2 },
    { id = "plasmaPrep",  cat = "soins", campCle = "plasma", prepare = true, dur = 6 },
    { id = "plasma",      cat = "soins", dur = 5 },
    { id = "sulfaOral",   cat = "soins", campCle = "sulfaOral", dur = 2 },
    { id = "boire",       cat = "soins", dur = 2 },
    { id = "couverture",  cat = "soins", dur = 3 },
    { id = "pos_plat",    cat = "soins", dur = 3, pos = "plat" },
    { id = "pos_jambes",  cat = "soins", dur = 3, pos = "jambes" },
    { id = "pos_demi",    cat = "soins", dur = 3, pos = "demi" },
    { id = "pos_pls",     cat = "soins", dur = 4, pos = "pls" },
    { id = "retourner",   cat = "soins", dur = 5 },
}
B.ActionIndex = {}
B.ActionsParCat = { zone = {}, exam = {}, soins = {} }
for i, a in ipairs(B.Actions) do
    a.index = i
    B.ActionIndex[a.id] = a
    local liste = B.ActionsParCat[a.cat]
    liste[#liste + 1] = a
    a.rang = #liste -- bit dans le masque de sa catégorie
end
-- Les masques voyagent en u32 (20_net.lua) mais sont construits par bit.lshift, signé sous LuaJIT : le 32e geste
-- (bit 31) rendrait le masque négatif et le schéma u32 refuserait l'envoi. 31 gestes au plus par catégorie.
for cat, liste in pairs(B.ActionsParCat) do
    if #liste > 31 then error("[lbdh_entr soins] trop de gestes dans la catégorie " .. cat .. " (31 au plus)") end
end
if #B.Zones > 31 then error("[lbdh_entr soins] trop de zones (31 au plus : masque « coupe » en u32)") end

-- Pendant une compression à la main, seuls ces gestes restent possibles.
B.PendantCompression = { comprimer = true, pouls = true, fr = true, parler = true, stetho = true, pupilles = true, peau = true }

-- Nom d'un geste (texte à traduire : clé ou { clé, vars }) selon le camp.
function B.NomAction(a, faction)
    if a.prepare then return { PFX .. "action." .. a.id, { produit = B.CampCle(faction, a.campCle) } } end
    if a.campCle then return B.CampCle(faction, a.campCle) end
    return PFX .. "action." .. a.id
end

-- Heure de jeu (secondes depuis minuit) -> "HH:MM".
function B.HHMM(s)
    s = math.floor((tonumber(s) or 0) / 60)
    return string.format("%02d:%02d", math.floor(s / 60) % 24, s % 60)
end

-- Classe d'entité du lit -> camp.
B.Lits = {
    lbdh_blesse_lit_us  = "us",
    lbdh_blesse_lit_all = "german",
}

-- Job DarkRP d'un joueur (LBDH_MEDIC.JobDe si présent).
local function jobDe(ply)
    if LBDH_MEDIC and LBDH_MEDIC.JobDe then return LBDH_MEDIC.JobDe(ply) end
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    if ply.getJobTable then
        local ok, job = pcall(ply.getJobTable, ply)
        if ok and istable(job) then return job end
    end
    return RPExtraTeams and RPExtraTeams[ply:Team()] or nil
end

-- Palier médical d'un joueur -> niveau max de difficulté (1..3). specialityStage des jobs : Brancardier,
-- Infirmier, Docteur (US et allemands, darkrpmodification).
function B.NiveauMax(ply)
    local job = jobDe(ply)
    local stage = job and string.lower(tostring(job.specialityStage or job.name or "")) or ""
    if string.find(stage, "doct", 1, true) or string.find(stage, "dokt", 1, true) then return 3 end
    if string.find(stage, "infirm", 1, true) or string.find(stage, "pfleg", 1, true) then return 2 end
    if IsValid(ply) and ply:IsSuperAdmin() and B.Config.StaffPeutSoigner then return 3 end
    return 1
end

-- Ce joueur est-il médecin (job médical) ? Repli sur specialityGroup si lbdh_medic_npc manque.
function B.EstMedecin(ply)
    if LBDH_MEDIC and LBDH_MEDIC.EstMedecin then return LBDH_MEDIC.EstMedecin(ply) end
    local job = jobDe(ply)
    return job ~= nil and string.find(string.lower(tostring(job.specialityGroup or "")), "medical", 1, true) ~= nil
end

