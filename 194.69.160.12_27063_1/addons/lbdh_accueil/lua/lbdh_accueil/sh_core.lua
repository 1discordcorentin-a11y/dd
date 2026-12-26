-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/sh_core.lua
--[[ LBDH Accueil — constantes et outils communs. PARTAGÉ.

     Protocole réseau (tout passe par ces messages) :
       client → serveur  LBDH_Accueil_Pret    (rien)            client prêt, envoie-moi mon état
       serveur → client  LBDH_Accueil_Etat    voir A.LireEtat / A.EcrireEtat
       client → serveur  LBDH_Accueil_Action  UInt(4) action + UInt(8) argument
       serveur → client  LBDH_Accueil_Ouvrir  UInt(4) page du guide (A.PAGES), envoyé par !guide / !aide

     Étapes et conseils = bits d'un masque (A.ETAPES[i].bit, A.CONSEILS[i].bit),
     enregistrés côté serveur (table SQLite lbdh_accueil). ]]

local A = LBDH_Accueil

A.NET = {
    PRET = "LBDH_Accueil_Pret",
    ETAT = "LBDH_Accueil_Etat",
    ACTION = "LBDH_Accueil_Action",
    OUVRIR = "LBDH_Accueil_Ouvrir",
}

-- Actions envoyées par le client (argument entre parenthèses)
A.ACTION = {
    ACCUEIL_VU = 1,    -- fenêtre d'arrivée fermée (0 = Commencer, 1 = L'essentiel du règlement, 2 = Passer)
    REGLES_LUES = 2,   -- « J'AI LU L'ESSENTIEL » dans le guide
    CONSEIL_VU = 3,    -- (index dans A.CONSEILS) conseil affiché
    LISTE = 4,         -- (0 = afficher, 1 = masquer) la liste à l'écran
    F4_OUVERT = 5,     -- 1re ouverture du F4 de la session (mesure seulement)
    LANGUE = 6,        -- (0 = français, 1 = anglais) langue choisie (lbdh_langue) : coche l'étape
}

-- Pages du guide (!guide)
A.PAGES = { PREMIERS_PAS = 1, REGLEMENT = 2, FRONT = 3, TOUCHES = 4, AIDE = 5 }
-- Titres des onglets, en casse normale depuis le 10/11 (guide refait avec LimuleLib v3 : plus de capitales).
A.PAGES_ORDRE = {
    { id = 1, titre = "Premiers pas" },
    { id = 2, titre = "Règlement" },
    { id = 3, titre = "Le front" },
    { id = 4, titre = "Touches" },
    { id = 5, titre = "Aide" },
}

-- Étapes de la liste « Premiers pas ». {F4} / {E} = touche du joueur, remplacée au dessin.
-- 30/10 : l'étape « Prends tes armes » (bit 8) est retirée — une recrue n'a pas
-- d'arme à prendre, le casier ne lui donne rien et l'étape ne se cochait jamais.
-- Le bit 8 reste RÉSERVÉ : d'anciens joueurs l'ont dans leur masque en base, le
-- réutiliser pour une étape neuve la leur donnerait déjà faite.
A.ETAPES = {
    { id = "langue",    bit = 64, titre = "Choisis ta langue",            detail = "Français ou English · !francais / !english" },
    { id = "arrive",    bit = 1,  titre = "Arrivé en Normandie" },
    { id = "camp",      bit = 2,  titre = "Rejoins un camp",               detail = "Appuie sur {F4} · Alliés ou Axe · poste Recrue" },
    { id = "nom",       bit = 4,  titre = "Choisis ton nom",               detail = "Prénom et nom de ton camp (allemand ou américain) · /name" },
    { id = "regles",    bit = 16, titre = "Lis l'essentiel du règlement",  detail = "!guide · 2 minutes" },
    { id = "formation", bit = 32, titre = "Fais-toi former",               detail = "Reste à la base : un gradé est prévenu et vient te chercher" },
}
A.ETAPE = {}
for i, e in ipairs(A.ETAPES) do e.index = i A.ETAPE[e.id] = e end
A.MASQUE_TOUT = 0
for _, e in ipairs(A.ETAPES) do A.MASQUE_TOUT = A.MASQUE_TOUT + e.bit end

-- Conseils au bon moment (une fois chacun). Textes : voir cl_conseils.lua.
A.CONSEILS = {
    { id = "mort",       bit = 1 },
    { id = "terre",      bit = 2 },
    { id = "vote",       bit = 4 },
    { id = "hostilite",  bit = 8 },
    { id = "treve_zone", bit = 16 },
}
A.CONSEIL = {}
for i, c in ipairs(A.CONSEILS) do c.index = i A.CONSEIL[c.id] = c end

-- Le bit est-il posé dans le masque ? (étape faite, conseil déjà vu)
function A.Fait(masque, bit)
    return bit ~= nil and masque ~= nil and math.floor(masque / bit) % 2 == 1
end

function A.Ajouter(masque, bit)
    if A.Fait(masque, bit) then return masque end
    return (masque or 0) + bit
end

--[[---------------------------------------------------------------------------
    État transmis au client (un seul format, lu et écrit ici)
-----------------------------------------------------------------------------]]

-- e = { nouveau, vu, fini, masquee, etapes, conseils }
function A.EcrireEtat(e)
    net.WriteBool(e.nouveau == true)
    net.WriteBool(e.vu == true)
    net.WriteBool(e.fini == true)
    net.WriteBool(e.masquee == true)
    net.WriteUInt(e.etapes or 0, 8)
    net.WriteUInt(e.conseils or 0, 8)
end

function A.LireEtat()
    return {
        nouveau = net.ReadBool(),
        vu = net.ReadBool(),
        fini = net.ReadBool(),
        masquee = net.ReadBool(),
        etapes = net.ReadUInt(8),
        conseils = net.ReadUInt(8),
    }
end

--[[---------------------------------------------------------------------------
    Postes et camps
-----------------------------------------------------------------------------]]

local function Contient(liste, valeur)
    if not istable(liste) or valeur == nil then return false end
    for _, v in ipairs(liste) do
        if v == valeur then return true end
    end
    return false
end

function A.Job(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    return RPExtraTeams and RPExtraTeams[ply:Team()] or nil
end

function A.JobDeTeam(team)
    return RPExtraTeams and RPExtraTeams[team] or nil
end

-- Camp d'un joueur : « US », « ALL » ou nil (spawn, civil, clergé, staff…).
-- Même règle que lbdh_activite (champ `side` du métier).
function A.CampDeJob(job)
    local side = job and job.side
    if side == "US" or side == "ALL" then return side end
    return nil
end

function A.Camp(ply)
    return A.CampDeJob(A.Job(ply))
end

function A.EstJobRecrue(job)
    return job ~= nil and Contient(A.Cfg().PostesRecrue, job.command)
end

function A.EstRecrue(ply)
    return A.EstJobRecrue(A.Job(ply))
end

function A.EstJobFormateur(job)
    return job ~= nil and Contient(A.Cfg().PostesFormateur, job.command)
end

-- Gradé qui peut former : sous-officier, officier ou formateur.
function A.EstJobGrade(job)
    if not job then return false end
    if job.rankTier == "nco" or job.rankTier == "officer" then return true end
    return A.EstJobFormateur(job)
end

function A.EstStaffEnService(ply)
    local job = A.Job(ply)
    return job ~= nil and job.isStaff == true
end

-- Poste de recrue d'un camp (premier trouvé dans RPExtraTeams).
function A.JobRecrueDuCamp(side)
    if not RPExtraTeams then return nil end
    for _, job in pairs(RPExtraTeams) do
        if job.side == side and A.EstJobRecrue(job) then return job end
    end
    return nil
end

--[[---------------------------------------------------------------------------
    Textes
-----------------------------------------------------------------------------]]

A.NOM_CAMP = { US = "Alliés", ALL = "Axe" }
A.PEUPLE_CAMP = { US = "Américains", ALL = "Allemands" }

-- « 3:05 »
function A.Chrono(sec)
    sec = math.max(0, math.ceil(sec or 0))
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

