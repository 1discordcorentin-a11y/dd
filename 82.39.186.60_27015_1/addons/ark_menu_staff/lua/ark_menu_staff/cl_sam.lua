-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/cl_sam.lua
-- ============================================================================
--  MENU STAFF ARKAIA — les commandes SAM, en français (client)
--
--  Le menu SAM reste là, complet. Celui-ci en reprend tout l'utile, rangé par
--  thème, une ligne en français avec une icône par commande.
--
--  UNE LIGNE = UNE COMMANDE SAM, lancée comme le fait le menu SAM lui-même :
--  RunConsoleCommand("sam", cmd, args…). SAM refait tout côté serveur
--  (permission, immunité, limite de ban, bornes des valeurs, journaux, surveillance
--  du staff) : ce fichier n'ouvre aucune porte que la console n'ouvrait pas.
--
--    MS.SAM.Ligne(def, cible)  →  ligne prête pour un écran (ou nil si la commande
--                                  n'existe pas sur ce serveur)
--    def = { cmd = "kick", t = "Expulser", ic = "door_out", desc = "…",
--            danger, confirmer, args = { … } }
--
--  Arguments, DANS L'ORDRE de la commande SAM :
--    "cible" joueur visé (#index) · "soi" soi-même (^) · "sid64" SteamID64 du visé
--    "sid" SteamID du visé · "charid" ID du personnage chargé du visé
--    { t = "Motif", texte = true, oblig = true }     texte tapé
--    { t = "Montant", nombre = true }                 nombre tapé
--    { t = "Durée", choix = LISTE }                   ← → parmi { {t=, v=} }
--    { t = "Couleur", auto = true }                   ← → parmi les options SAM de l'argument
--    { t = "Clan", liste = function() … end }         ← → liste calculée
--    { valeur = "x" }                                  valeur fixe, invisible
--  Une ligne porte au plus un choix et un texte ; au-delà, elle ouvre un petit
--  formulaire (un argument par ligne, puis « Lancer »).
-- ============================================================================

ARK_MS = ARK_MS or {}
local MS = ARK_MS
MS.SAM = MS.SAM or {}
local SC = MS.SAM

local function I(n) return "icon16/" .. n .. ".png" end
local function Moi() return LocalPlayer() end

-- ----------------------------------------------------------------------------
-- Listes de valeurs
-- ----------------------------------------------------------------------------
local function L(...)
    local t = {}
    for _, p in ipairs({ ... }) do t[#t + 1] = { t = p[1], v = p[2] } end
    return t
end

SC.DUREES = L({ "10 minutes", 10 }, { "30 minutes", 30 }, { "1 heure", 60 }, { "6 heures", 360 }, { "1 jour", 1440 },
    { "3 jours", 4320 }, { "1 semaine", 10080 }, { "Définitif", 0 })
SC.DUREES_COURTES = L({ "5 minutes", 5 }, { "10 minutes", 10 }, { "30 minutes", 30 }, { "1 heure", 60 },
    { "Jusqu'à la levée", 0 })
SC.SECONDES = L({ "10 s", 10 }, { "30 s", 30 }, { "1 min", 60 }, { "2 min", 120 }, { "5 min", 300 })
SC.SECONDES_LONGUES = L({ "30 s", 30 }, { "1 min", 60 }, { "5 min", 300 }, { "10 min", 600 }, { "15 min", 900 },
    { "30 min", 1800 }, { "1 h", 3600 })
SC.RAYONS = L({ "5 m (petit)", 100 }, { "10 m", 200 }, { "15 m", 300 }, { "25 m", 500 }, { "50 m", 1000 })
SC.OUI_NON = L({ "Oui", 1 }, { "Non", 0 })
SC.OUVRIR_FERMER = L({ "Ouvrir", 1 }, { "Fermer", 0 })
SC.PLUS_MOINS_SP = L({ "+1", 1 }, { "+2", 2 }, { "+5", 5 }, { "+10", 10 }, { "-1", -1 }, { "-5", -5 })
SC.PLUS_MOINS_NIV = L({ "+1", 1 }, { "+5", 5 }, { "+10", 10 }, { "-1", -1 }, { "-5", -5 })
SC.TAILLES = L({ "0,8", 0.8 }, { "0,9", 0.9 }, { "1,05", 1.05 }, { "1,1", 1.1 }, { "1,15", 1.15 }, { "1,2", 1.2 }, { "1,3", 1.3 })
SC.QUANTITES = L({ "1", 1 }, { "2", 2 }, { "5", 5 }, { "10", 10 }, { "25", 25 }, { "50", 50 })

-- listes calculées (mêmes tables que les arguments SAM d'Arkaia : ark_core/lua/sam/command/arguments)
local function Cles(t, aucun)
    local l = {}
    if aucun then l[#l + 1] = { t = aucun, v = "" } end
    for k in SortedPairs(t or {}) do l[#l + 1] = { t = tostring(k), v = tostring(k) } end
    return l
end
function SC.Clans() return Cles(ARK_CLANS, "Aucun clan") end
function SC.Classes() return Cles(CLASS_SKILL_TREES) end
function SC.Villages()
    local l = {}
    for fac, ok in SortedPairs(ARK_CHAR_WHITELIST and ARK_CHAR_WHITELIST.FACTIONS or {}) do
        if ok then l[#l + 1] = { t = fac, v = fac } end
    end
    return l
end
function SC.Metiers()
    local l = { { t = "Aucun métier", v = "" } }
    for cle, p in SortedPairs(ARK_CRAFT and ARK_CRAFT.POSTES or {}) do
        l[#l + 1] = { t = (istable(p) and p.nom) or cle, v = cle }
    end
    return l
end
function SC.Mangekyou()
    local l = { { t = "Aucun", v = "" } }
    for _, m in ipairs(ARK_MS_TYPES or {}) do l[#l + 1] = { t = string.upper(string.sub(m, 1, 1)) .. string.sub(m, 2), v = m } end
    return l
end
function SC.Rangs()
    local l = {}
    local rangs = sam and sam.ranks and sam.ranks.get_ranks and sam.ranks.get_ranks() or {}
    local tri = {}
    for nom, r in pairs(rangs) do tri[#tri + 1] = { nom = nom, imm = istable(r) and r.immunity or 0 } end
    table.sort(tri, function(a, b) return a.imm < b.imm end)
    for _, r in ipairs(tri) do
        if Moi().CanTargetRank == nil or Moi():CanTargetRank(r.nom) then l[#l + 1] = { t = r.nom, v = r.nom } end
    end
    return l
end

-- ----------------------------------------------------------------------------
-- La commande SAM et ses options
-- ----------------------------------------------------------------------------
function SC.Commande(nom)
    if not (sam and sam.command and sam.command.get_command) then return nil end
    return sam.command.get_command(nom) or nil
end

-- options d'un argument « dropdown » de SAM (même liste que son menu)
local function OptionsSAM(cmd, i, noms)
    local a = cmd and cmd.args and cmd.args[i]
    local o = a and a.options
    if isfunction(o) then o = o() end
    local l = {}
    for _, v in ipairs(istable(o) and o or {}) do
        l[#l + 1] = { t = (noms and noms[v]) or tostring(v), v = v }
    end
    return l
end

local NOMS_RANGS = { user = "joueur", support = "Support", animateur = "Animateur", moderateur = "Modérateur",
    admin = "Administrateur", gerant_serveur = "Gérant", superadmin = "Direction" }
local function Verrou(cmd)
    if not cmd.permission then
        if Moi():IsSuperAdmin() then return nil end
        return "Réservé à la Direction (commande SAM sans permission)."
    end
    if Moi().HasPermission and Moi():HasPermission(cmd.permission) then return nil end
    local r = cmd.default_rank and (NOMS_RANGS[cmd.default_rank] or cmd.default_rank)
    return "Ton rang n'a pas la permission SAM « " .. cmd.permission .. " »" .. (r and (" (par défaut : " .. r .. ")") or "") .. "."
end

local function EstSaisie(a) return istable(a) and (a.texte or a.nombre) end
local function EstChoix(a) return istable(a) and (a.choix or a.auto or a.liste) end

local function Valeurs(def, cmd, i)
    local a = def.args[i]
    if a.choix then return isfunction(a.choix) and a.choix() or a.choix end
    if a.liste then return a.liste() end
    if a.auto then return OptionsSAM(cmd, i, a.noms) end
    return {}
end

-- ----------------------------------------------------------------------------
-- Lancer
-- ----------------------------------------------------------------------------
local function Erreur(txt)
    notification.AddLegacy(txt, NOTIFY_ERROR, 4)
    surface.PlaySound("buttons/button10.wav")
end

--- `vals[i]` = valeur choisie ou tapée pour l'argument i. Rend vrai si la commande est partie.
function SC.Lancer(def, cible, vals)
    local cmd = SC.Commande(def.cmd)
    if not cmd then Erreur("Commande « " .. def.cmd .. " » absente de ce serveur.") return false end
    local out = {}
    for i, a in ipairs(def.args or {}) do
        local v
        if a == "cible" or a == "sid64" or a == "sid" or a == "charid" then
            if not IsValid(cible) then Erreur("Ce joueur n'est plus connecté.") return false end
        end
        if a == "cible" then v = "#" .. cible:EntIndex()
        elseif a == "soi" then v = "^"
        elseif a == "sid64" then v = cible:SteamID64() or ""
            if v == "" then Erreur("Pas de SteamID64 (bot ?).") return false end
        elseif a == "sid" then v = cible:SteamID()
        elseif a == "charid" then
            local c = cible:GetNWInt("CharacterId", 0)
            if c <= 0 then Erreur(MS.NomRP(cible) .. " n'a pas de personnage chargé.") return false end
            v = tostring(c)
        elseif istable(a) then
            if a.valeur ~= nil then v = a.valeur else v = vals and vals[i] end
            if v == nil or v == "" then
                if a.oblig then Erreur("Il manque : " .. (a.t or "une valeur") .. ".") return false end
                v = a.defaut or ""
            end
            if a.nombre and v ~= "" and not tonumber(v) then Erreur((a.t or "La valeur") .. " doit être un nombre.") return false end
        end
        out[i] = tostring(v or "")
    end
    -- les vides en fin de liste ne partent pas : SAM prend alors la valeur par défaut
    while #out > 0 and out[#out] == "" do out[#out] = nil end
    RunConsoleCommand("sam", def.cmd, unpack(out))
    surface.PlaySound("ui/buttonclickrelease.wav")
    -- état du staff + données de l'écran ouvert, comme après une action du menu
    timer.Simple(0.5, function()
        if MS.Demander then MS.Demander("etat") end
        local e = MS.Haut and MS.Haut()
        if e and e.recharger then e.recharger() end
        if MS.M and MS.M.ouvert then MS.Rafraichir(true) end
    end)
    return true
end

-- ----------------------------------------------------------------------------
-- Construire la ligne
-- ----------------------------------------------------------------------------
--- Ligne d'écran pour une commande SAM ; nil si la commande n'existe pas ici.
function SC.Ligne(def, cible)
    local cmd = SC.Commande(def.cmd)
    if not cmd then return nil end
    local l = { t = def.t, ic = I(def.ic or "application_xp_terminal"), type = "action", desc = def.desc, danger = def.danger,
                confirmer = def.confirmer, confirmeTexte = def.confirmeTexte, samcmd = def.cmd, droite = def.droite }
    if def.confirmer and not def.confirmeTexte then
        l.confirmeTexte = "Appuie encore sur Entrée : " .. string.lower(def.t) .. (IsValid(cible) and (" (" .. MS.NomRP(cible) .. ")") or "") .. "."
    end
    l.verrou = Verrou(cmd)

    local iChoix, iSaisie, nChoix, nSaisie = nil, nil, 0, 0
    for i, a in ipairs(def.args or {}) do
        if EstChoix(a) then nChoix = nChoix + 1 iChoix = iChoix or i end
        if EstSaisie(a) then nSaisie = nSaisie + 1 iSaisie = iSaisie or i end
    end

    if nChoix > 1 or nSaisie > 1 then
        -- plusieurs réglages : formulaire
        l.type = "sous"
        l.ouvrir = function() MS.Ouvrir("sam_form", { def = def, cible = cible }) end
        l.desc = l.desc or "Entrée : tu règles chaque valeur, puis « Lancer »."
        return l
    end
    -- une aide sous chaque ligne, même sans texte écrit à la main
    if not l.desc then
        local a = iSaisie and def.args[iSaisie]
        if iChoix and a then l.desc = "← → pour choisir, puis Entrée et écris : " .. string.lower(a.t or "le texte") .. "."
        elseif iChoix then l.desc = "← → pour choisir, puis Entrée."
        elseif a then l.desc = "Entrée puis écris : " .. string.lower(a.t or "le texte") .. "."
        else l.desc = "Entrée pour lancer." end
        if def.confirmer then l.desc = l.desc .. " Confirmation demandée." end
    end

    if iChoix then
        l.type = "choix"
        l.valeurs = Valeurs(def, cmd, iChoix)
        l.idx = def.idx or 1
        if #l.valeurs == 0 then l.verrou = l.verrou or "Aucune valeur disponible sur ce serveur." end
    end
    l.onEntree = function(ligne)
        local vals = {}
        if iChoix then
            local v = ligne.valeurs and ligne.valeurs[ligne.idx or 1]
            if not v then return end
            vals[iChoix] = v.v
        end
        if iSaisie then
            local a = def.args[iSaisie]
            MS.Saisir(a.t or "Texte", a.depart or "", function(t)
                vals[iSaisie] = string.Trim(t or "")
                SC.Lancer(def, cible, vals)
            end, { aide = a.aide or "Entrée pour lancer, Échap pour annuler.", max = a.max or 200 })
            return
        end
        SC.Lancer(def, cible, vals)
    end
    return l
end

--- Plusieurs commandes d'un coup (les absentes du serveur sont sautées)
function SC.Lignes(defs, cible, dans)
    dans = dans or {}
    for _, d in ipairs(defs) do
        if d.sep then
            dans[#dans + 1] = { type = "sep", t = MS.Maj(d.sep), tVu = MS.Maj(d.sep) }
        else
            local l = SC.Ligne(d, cible)
            if l then dans[#dans + 1] = l end
        end
    end
    -- pas de séparateur orphelin en fin de liste
    while #dans > 0 and dans[#dans].type == "sep" do dans[#dans] = nil end
    return dans
end

-- ----------------------------------------------------------------------------
-- Formulaire : un argument par ligne, puis « Lancer »
-- ----------------------------------------------------------------------------
MS.Ecrans = MS.Ecrans or {}
MS.Ecrans.sam_form = function(arg, e)
    local def, cible = arg.def, arg.cible
    local cmd = SC.Commande(def.cmd)
    if not cmd then return { titre = def.t, lignes = {}, vide = "Commande absente de ce serveur." } end
    e.vals = e.vals or {}
    e.idx = e.idx or {}
    local l = {}
    for i, a in ipairs(def.args or {}) do
        if EstChoix(a) then
            local valeurs = Valeurs(def, cmd, i)
            e.idx[i] = e.idx[i] or a.idx or 1
            local li = { t = a.t or ("Réglage " .. i), ic = I(a.ic or "cog"), type = "choix", valeurs = valeurs, idx = e.idx[i],
                         desc = a.desc or "← → pour choisir." }
            li.onChange = function(ligne, v) e.idx[i] = ligne.idx e.vals[i] = v and v.v end
            local v = valeurs[e.idx[i]]
            e.vals[i] = v and v.v
            l[#l + 1] = li
        elseif EstSaisie(a) then
            local v = e.vals[i]
            l[#l + 1] = { t = a.t or ("Texte " .. i), ic = I(a.ic or "textfield_rename"), type = "action",
                droite = (v and v ~= "") and (utf8.len(v) and utf8.len(v) > 18 and (string.sub(v, 1, utf8.offset(v, 18) - 1) .. "…") or v)
                    or (a.oblig and "à remplir" or "facultatif"),
                desc = a.aide or (a.nombre and "Entrée pour taper un nombre." or "Entrée pour écrire."),
                onEntree = function()
                    MS.Saisir(a.t or "Texte", e.vals[i] or "", function(t)
                        e.vals[i] = string.Trim(t or "")
                        MS.Rafraichir(true)
                    end, { aide = "Entrée pour valider, Échap pour annuler.", max = a.max or 200 })
                end }
        end
    end
    l[#l + 1] = { type = "sep", t = "", tVu = "" }
    local go = { t = "Lancer : " .. def.t, ic = I(def.danger and "error" or "accept"), type = "action", danger = def.danger,
                 confirmer = def.confirmer or def.danger, desc = def.desc, verrou = Verrou(cmd),
                 onEntree = function() if SC.Lancer(def, cible, e.vals) and def.retour ~= false then MS.Retour() end end }
    go.confirmeTexte = "Appuie encore sur Entrée : " .. string.lower(def.t) .. (IsValid(cible) and (" (" .. MS.NomRP(cible) .. ")") or "") .. "."
    l[#l + 1] = go
    local titre = IsValid(cible) and (def.t .. " · " .. MS.NomRP(cible)) or def.t
    return { titre = titre, lignes = l }
end

-- ============================================================================
--  LE CATALOGUE
-- ============================================================================
local C = {}
SC.Catalogue = C

-- ---------------------------------------------------------------- sur un joueur
C.sanctions = {
    { cmd = "mute", t = "Rendre muet (chat)", ic = "comment_delete", danger = true,
      args = { "cible", { t = "Durée", choix = SC.DUREES_COURTES, ic = "time" }, { t = "Motif", texte = true, oblig = true } },
      desc = "Il ne peut plus écrire dans le chat. ← → pour la durée, puis le motif." },
    { cmd = "unmute", t = "Lui rendre le chat", ic = "comment", args = { "cible" }, desc = "Lève le mute du chat." },
    { cmd = "gag", t = "Couper son micro", ic = "sound_mute", danger = true,
      args = { "cible", { t = "Durée", choix = SC.DUREES_COURTES, ic = "time" }, { t = "Motif", texte = true, oblig = true } },
      desc = "Il ne peut plus parler en vocal. ← → pour la durée, puis le motif." },
    { cmd = "ungag", t = "Lui rendre le micro", ic = "sound", args = { "cible" }, desc = "Lève le gag vocal." },
    { cmd = "jail", t = "Mettre en cellule", ic = "lock", danger = true,
      args = { "cible", { t = "Durée", choix = SC.DUREES_COURTES, ic = "time" }, { t = "Motif", texte = true, oblig = true } },
      desc = "L'enferme sur place dans une cage SAM. ← → pour la durée, puis le motif." },
    { cmd = "unjail", t = "Le sortir de cellule", ic = "lock_open", args = { "cible" }, desc = "Ouvre la cage SAM." },
    { cmd = "strip", t = "Lui retirer ses armes", ic = "cut", args = { "cible" }, confirmer = true,
      desc = "Retire les armes qu'il a en main (elles reviennent au respawn)." },
    { cmd = "slay", t = "Le tuer", ic = "bomb", args = { "cible" }, danger = true, confirmer = true,
      desc = "Mort immédiate (règles de mort du serveur). À réserver aux vrais cas." },
    { cmd = "setrank", t = "Changer son rang staff", ic = "shield", args = { "cible", { t = "Rang", liste = SC.Rangs, ic = "shield" } },
      confirmer = true, desc = "← → pour le rang SAM, Entrée deux fois. Seuls les rangs sous le tien sont proposés." },
}

C.perso = {
    { sep = "Consulter" },
    { cmd = "voirinv", t = "Voir son inventaire", ic = "basket", args = { "sid64", "charid" },
      desc = "Ouvre son inventaire en lecture (personnage chargé)." },
    { cmd = "apercuperso", t = "Aperçu 3D de son personnage", ic = "user_suit", args = { "sid64", "charid" },
      desc = "Le personnage en 3D, avec sa tenue." },
    { cmd = "remboursement", t = "Rembourser sa dernière mort", ic = "arrow_rotate_anticlockwise", args = { "cible" },
      desc = "Ouvre le menu de remboursement de sa dernière mort en combat." },
    { sep = "Ressources" },
    { cmd = "addryos", t = "Ryos", ic = "money", args = { "sid64", "charid", { t = "Montant", choix = L({ "+100", 100 }, { "+500", 500 },
      { "+1 000", 1000 }, { "+5 000", 5000 }, { "+10 000", 10000 }, { "-100", -100 }, { "-1 000", -1000 }) } },
      confirmer = true, desc = "← → pour le montant (négatif = retrait), Entrée deux fois. Plafonds du serveur appliqués." },
    { cmd = "addsp", t = "Points de compétence", ic = "star", args = { "sid64", "charid", { t = "Points", choix = SC.PLUS_MOINS_SP } },
      confirmer = true, desc = "← → pour le nombre (négatif = retrait), Entrée deux fois." },
    { cmd = "addlevel", t = "Niveaux", ic = "chart_bar", args = { "cible", { t = "Niveaux", choix = SC.PLUS_MOINS_NIV } },
      confirmer = true, desc = "← → pour le nombre (négatif = retrait), Entrée deux fois." },
    { cmd = "giveitem", t = "Donner un objet", ic = "package", args = { "sid64", "charid",
      { t = "Objet (identifiant)", texte = true, oblig = true, aide = "L'identifiant de l'objet (ex. kunai). Entrée pour valider." },
      { t = "Quantité", choix = SC.QUANTITES, ic = "box" }, { t = "Motif", texte = true, defaut = "Menu staff" } },
      desc = "Fermé sauf Direction / perso d'animation ; jamais un article de la boutique." },
    { sep = "Identité" },
    { cmd = "rename", t = "Changer son prénom RP", ic = "textfield_rename", args = { "sid64", "charid", { t = "Nouveau prénom", texte = true, oblig = true } },
      desc = "Entrée puis tape le nouveau prénom." },
    { cmd = "setsex", t = "Sexe", ic = "user_female", args = { "sid64", "charid", { t = "Sexe", auto = true } }, confirmer = true },
    { cmd = "setpeau", t = "Couleur de peau", ic = "color_swatch", args = { "sid64", "charid", { t = "Peau", auto = true } }, confirmer = true },
    { cmd = "setsize", t = "Taille permanente", ic = "arrow_out", args = { "sid64", "charid", { t = "Taille", choix = SC.TAILLES } }, confirmer = true },
    { cmd = "resetsize", t = "Taille normale", ic = "arrow_in", args = { "sid64", "charid" }, confirmer = true },
    { sep = "Parcours" },
    { cmd = "setvillage", t = "Village", ic = "house", args = { "sid64", "charid", { t = "Village", liste = SC.Villages } }, confirmer = true },
    { cmd = "setclan", t = "Clan", ic = "group", args = { "sid64", "charid", { t = "Clan", liste = SC.Clans } }, confirmer = true },
    { cmd = "setclasse", t = "Classe", ic = "vcard", args = { "sid64", "charid", { t = "Classe", liste = SC.Classes } }, confirmer = true },
    { cmd = "resetclasse", t = "Réinitialiser sa classe", ic = "vcard_delete", args = { "sid64", "charid" }, danger = true, confirmer = true },
    { cmd = "resetnature", t = "Réinitialiser ses natures", ic = "weather_lightning", args = { "sid64", "charid" }, danger = true, confirmer = true },
    { cmd = "setmetier", t = "Métier d'artisanat", ic = "wrench", args = { "sid64", "charid", { t = "Métier", liste = SC.Metiers } }, confirmer = true },
    { cmd = "setms", t = "Mangekyou Sharingan", ic = "eye", args = { "sid64", "charid", { t = "Mangekyou", liste = SC.Mangekyou } }, confirmer = true },
    { cmd = "taiexpert", t = "Voie de l'expert (taijutsu)", ic = "medal_gold_1", args = { "sid64", "charid", { t = "Voie", choix = SC.OUVRIR_FERMER } }, confirmer = true },
    { cmd = "kenexpert", t = "Voie de l'expert (kenjutsu)", ic = "medal_gold_2", args = { "sid64", "charid", { t = "Voie", choix = SC.OUVRIR_FERMER } }, confirmer = true },
    { sep = "Lourd" },
    { cmd = "resetall", t = "Réinitialiser tous ses jutsu", ic = "arrow_refresh", args = { "sid64", "charid" }, danger = true, confirmer = true,
      desc = "Tous les arbres (hors sub-jutsu) remis à zéro, points rendus." },
    { cmd = "wipeinv", t = "Vider son inventaire", ic = "bin", args = { "sid64", "charid", { t = "Motif", texte = true, oblig = true } },
      danger = true, confirmer = true },
    { cmd = "rpk", t = "Mort RP du personnage", ic = "cross", args = { "sid64", "charid", { t = "Motif (10 caractères mini)", texte = true, oblig = true } },
      danger = true, confirmer = true, desc = "Le personnage est mort pour de bon (RPK)." },
    { cmd = "revive", t = "Ressusciter le personnage", ic = "heart_add", args = { "sid64", "charid", { t = "Motif", texte = true, oblig = true } },
      confirmer = true, desc = "Annule une mort RP." },
}

C.sante = {
    { cmd = "unstuck", t = "Le débloquer", ic = "arrow_out", args = { "cible" },
      desc = "Retire étourdissement, gel et contrôles qui le bloquent." },
    { cmd = "respawn", t = "Le faire réapparaître", ic = "arrow_refresh", args = { "cible" }, confirmer = true,
      desc = "Respawn au point d'apparition." },
    { cmd = "medheal", t = "Rétablissement médical complet", ic = "heart", args = { "sid64", "charid" }, confirmer = true,
      desc = "Blessures, séquelles, sang : tout est remis à neuf." },
    { cmd = "medvolemie", t = "Lui rendre tout son sang", ic = "drink", args = { "sid64", "charid" } },
    { cmd = "medconvalescence", t = "Lever sa convalescence", ic = "time_delete", args = { "sid64", "charid" } },
    { cmd = "maladie_soigner", t = "Guérir sa maladie", ic = "pill", args = { "cible" } },
    { cmd = "buddha", t = "Bouddha (ne peut pas mourir)", ic = "shield_add", args = { "cible" } },
    { cmd = "unbuddha", t = "Retirer le bouddha", ic = "shield_delete", args = { "cible" } },
    { cmd = "maladie_contaminer", t = "Le contaminer (maladie)", ic = "bug", danger = true,
      args = { "cible", { t = "Variante", choix = L({ "Chakra", "chakra" }, { "Respiratoire", "respiratoire" }, { "Sensorielle", "sensorielle" }) },
               { t = "Stade", choix = L({ "1", 1 }, { "2", 2 }, { "3", 3 }) } } },
}

C.roles = {
    { cmd = "setpersoanim", t = "Passer son perso en perso d'animation", ic = "user_suit", args = { "sid64", "charid" }, confirmer = true },
    { cmd = "unsetpersoanim", t = "Retirer le statut perso d'animation", ic = "user", args = { "sid64", "charid" }, confirmer = true },
    { cmd = "setanimator", t = "Animateur", ic = "controller", args = { "sid64", { t = "Animateur", auto = true, noms = { ["1"] = "Oui", ["0"] = "Non" } } }, confirmer = true },
    { cmd = "setgerantanim", t = "Gérant animateur", ic = "controller_add", args = { "sid64", { t = "Gérant animateur", auto = true, noms = { ["1"] = "Oui", ["0"] = "Non" } } }, confirmer = true },
    { cmd = "setstreamer", t = "Statut streamer", ic = "television", args = { "cible", { t = "Niveau", auto = true } }, confirmer = true },
    { sep = "Postes" },
    { cmd = "medchef", t = "Nommer chef de l'hôpital", ic = "heart_add", args = { "cible" }, confirmer = true },
    { cmd = "medchef_remove", t = "Révoquer le chef de l'hôpital", ic = "heart_delete", args = { "cible" }, confirmer = true },
    { cmd = "acaprof", t = "Nommer professeur de l'académie", ic = "book_add", args = { "sid64", "charid" }, confirmer = true },
    { cmd = "acadirecteur", t = "Nommer directeur de l'académie", ic = "book_key", args = { "sid64", "charid" }, confirmer = true },
    { cmd = "acarenvoi", t = "Retirer du personnel de l'académie", ic = "book_delete", args = { "sid64", "charid" }, confirmer = true },
    { sep = "Chakra particulier" },
    { cmd = "jinchuriki", t = "Statut jinchûriki", ic = "fire", args = { "cible", { t = "Jinchûriki", choix = SC.OUI_NON } }, confirmer = true },
    { cmd = "jugo_chakra", t = "Chakra Jûgo", ic = "lightning", args = { "cible", { t = "Chakra Jûgo", choix = SC.OUI_NON } }, confirmer = true },
    { cmd = "hoshi_white", t = "Peau blanche Hoshigaki", ic = "water", args = { "cible", { t = "Peau blanche", choix = SC.OUI_NON } }, confirmer = true },
    { sep = "Kekkei Genkai" },
    { cmd = "transferkg", t = "Gestionnaire de ses Kekkei Genkai", ic = "ruby", args = { "sid64" },
      desc = "Réassigner ses Kekkei Genkai entre ses personnages." },
    { cmd = "resetcdkg", t = "Remettre à zéro son délai de transfert", ic = "clock_red", args = { "sid64" }, confirmer = true },
}

C.anim_joueur = {
    { cmd = "blackscreen", t = "Écran noir avec un texte", ic = "monitor", args = { "cible", { t = "Durée", choix = SC.SECONDES, ic = "time" },
      { t = "Texte", texte = true, oblig = true } }, desc = "Son écran devient noir avec ton texte au centre." },
    { cmd = "clearblackscreen", t = "Retirer l'écran noir", ic = "monitor_delete", args = { "cible" } },
    { cmd = "hidehead", t = "Cacher / montrer sa tête", ic = "user_gray", args = { "cible", { t = "Tête", auto = true } } },
    { cmd = "rangercosmetiques", t = "Ranger ses cosmétiques", ic = "box", args = { "cible", { t = "Quoi", auto = true } }, confirmer = true },
    { cmd = "unequip_equipment", t = "Ranger son équipement dans son sac", ic = "basket_put", args = { "cible" }, confirmer = true },
    { cmd = "resetkeybinds", t = "Réinitialiser ses touches", ic = "keyboard_delete", args = { "cible" }, confirmer = true },
    { cmd = "exit", t = "Le sortir de son véhicule", ic = "car", args = { "cible" } },
}

-- ---------------------------------------------------------------- sur soi
C.soi = {
    { cmd = "unstuck", t = "Me débloquer", ic = "arrow_out", args = { "soi" }, desc = "Retire étourdissement, gel et contrôles sur toi." },
    { cmd = "respawn", t = "Réapparaître", ic = "arrow_refresh", args = { "soi" }, confirmer = true },
    { cmd = "buddha", t = "Bouddha (je ne peux pas mourir)", ic = "shield_add", args = { "soi" } },
    { cmd = "unbuddha", t = "Retirer mon bouddha", ic = "shield_delete", args = { "soi" } },
    { cmd = "tpcoords", t = "Aller à des coordonnées", ic = "map_go", args = { { t = "X", nombre = true, oblig = true },
      { t = "Y", nombre = true, oblig = true }, { t = "Z", nombre = true, oblig = true } } },
}

-- ---------------------------------------------------------------- annonces et événements
C.annonces = {
    { cmd = "annonce", t = "Annonce à tout le serveur", ic = "transmit", args = { { t = "Couleur", auto = true, ic = "color_wheel" },
      { t = "Durée", choix = L({ "10 s", 10 }, { "20 s", 20 }, { "30 s", 30 }, { "1 min", 60 }, { "2 min", 120 }), ic = "time" },
      { t = "Message", texte = true, oblig = true } }, confirmer = true },
    { cmd = "clearannonce", t = "Effacer l'annonce", ic = "transmit_delete", args = {} },
    { cmd = "annoncestaff", t = "Message au staff seulement", ic = "comments", args = { { t = "Couleur", auto = true, ic = "color_wheel" },
      { t = "Durée", choix = L({ "10 s", 10 }, { "20 s", 20 }, { "30 s", 30 }, { "1 min", 60 }), ic = "time" },
      { t = "Message", texte = true, oblig = true } } },
    { cmd = "clearannoncestaff", t = "Effacer le message staff", ic = "comments_delete", args = {} },
    { sep = "Événement" },
    { cmd = "countdown", t = "Compte à rebours pour tous", ic = "hourglass", args = { { t = "Durée", choix = SC.SECONDES_LONGUES, ic = "time" },
      { t = "Libellé", texte = true, oblig = true } } },
    { cmd = "clearcountdown", t = "Arrêter le compte à rebours", ic = "hourglass_delete", args = {} },
    { cmd = "blackscreenrange", t = "Écran noir autour de moi", ic = "monitor", args = { { t = "Rayon", choix = SC.RAYONS, ic = "zoom" },
      { t = "Durée", choix = SC.SECONDES, ic = "time" }, { t = "Texte", texte = true, oblig = true } } },
    { cmd = "setmodelradius", t = "Changer le modèle des joueurs autour", ic = "group_edit", args = { { t = "Modèle (.mdl)", texte = true, oblig = true },
      { t = "Rayon", choix = SC.RAYONS, ic = "zoom" } }, danger = true },
    { cmd = "chathrp", t = "Ouvrir / fermer le chat HRP", ic = "comment", args = {}, confirmer = true,
      desc = "Le chat HRP (//) des joueurs, jusqu'au prochain redémarrage." },
    { sep = "Ambiance" },
    { cmd = "meteo", t = "Lancer une météo", ic = "weather_snow", args = { { t = "Temps", auto = true, ic = "weather_clouds",
      noms = { neige_legere = "Neige légère", neige = "Neige", tempete_neige = "Tempête de neige", pluie_legere = "Pluie légère",
               pluie_forte = "Pluie forte", pluie_diluvienne = "Pluie diluvienne", brouillard = "Brouillard épais" } } },
      desc = "← → pour choisir, puis Entrée. Toute la map, pour tout le monde, jusqu'au prochain redémarrage (le serveur redémarre sous la neige)." },
    { cmd = "meteo_stop", t = "Arrêter la météo", ic = "weather_sun", args = {}, confirmer = true,
      desc = "Jusqu'au prochain redémarrage : le serveur redémarre sous la neige (ark_meteo_defaut)." },
    { cmd = "neige_nettoyer", t = "Retirer les bonshommes de neige", ic = "bin", args = {}, confirmer = true,
      desc = "Tous, sur toute la map, et les boules en main. Un seul : accroupi + E maintenu dessus." },
    { cmd = "neige_jeux", t = "Permettre / couper les jeux de neige", ic = "weather_snow", args = { { t = "État", auto = true,
      noms = { ["1"] = "Permis", ["0"] = "Coupés (et tout retirer)" } } } },
    { cmd = "jour_nuit_passer_jour", t = "Faire lever le jour", ic = "weather_sun", args = {},
      desc = "Le cycle reprend au début du jour (1 h de jour, puis 30 min de nuit)." },
    { cmd = "jour_nuit_passer_nuit", t = "Faire tomber la nuit", ic = "lightbulb_off", args = {},
      desc = "Le cycle reprend au début de la nuit (30 min), puis le jour revient." },
    { cmd = "jour_nuit_jour", t = "Bloquer le jour", ic = "lightbulb", args = {}, confirmer = true },
    { cmd = "jour_nuit_nuit", t = "Bloquer la nuit", ic = "lightbulb_off", args = {}, confirmer = true },
    { cmd = "jour_nuit_auto", t = "Cycle jour / nuit automatique", ic = "time", args = {},
      desc = "1 h de jour, 30 min de nuit, en boucle (débloque le jour ou la nuit)." },
}

-- ---------------------------------------------------------------- monde du jeu
C.terrains = {
    { cmd = "training_open_all", t = "Ouvrir tous les terrains", ic = "flag_green", args = {}, confirmer = true },
    { cmd = "training_close_all", t = "Fermer tous les terrains", ic = "flag_red", args = {}, confirmer = true },
}

C.drapeaux = {
    { cmd = "flag_gel", t = "Figer / rouvrir les captures", ic = "flag_blue", args = { { t = "Captures", auto = true,
      noms = { figer = "Figer", rouvrir = "Rouvrir" } } }, confirmer = true, desc = "Tard le soir, quand un village n'a plus de défenseurs." },
    { cmd = "flag_statut", t = "Drapeaux possédés (console)", ic = "flag_yellow", args = {} },
    { cmd = "flag_operations", t = "Opérations en cours (console)", ic = "flag_orange", args = {} },
    { sep = "Direction" },
    { cmd = "flag_capturer", t = "Capturer un drapeau pour un village", ic = "flag_purple", args = { { t = "Drapeau", auto = true, ic = "flag_blue" },
      { t = "Village", auto = true, ic = "house" } }, danger = true },
    { cmd = "flag_reset", t = "Remettre un drapeau neutre", ic = "flag_red", args = { { t = "Drapeau", auto = true } }, danger = true, confirmer = true },
    { cmd = "flag_generer", t = "Générer maintenant (coffre du village)", ic = "coins_add", args = { { t = "Drapeau", auto = true } }, confirmer = true },
    { cmd = "flag_operation_annuler", t = "Annuler une opération", ic = "cancel", args = { { t = "Drapeau", auto = true } }, confirmer = true },
    { cmd = "flag_operation_delai", t = "Lever le délai entre deux tentatives", ic = "clock_delete", args = { { t = "Drapeau", auto = true } }, confirmer = true },
}

C.convoi = {
    { cmd = "convoi_statut", t = "Où en est le convoi (console)", ic = "lorry", args = {} },
    { cmd = "convoi_lancer", t = "Lancer le convoi officiel", ic = "lorry_go", args = {}, danger = true, confirmer = true,
      desc = "Part tout de suite (le départ automatique reste mardi, jeudi, samedi 21 h 30)." },
    { cmd = "convoi_arreter", t = "Arrêter le convoi", ic = "lorry_delete", args = { { t = "Fin", auto = true,
      noms = { terminer = "Terminer (récompenses)", annuler = "Annuler (rien)" } } }, danger = true, confirmer = true },
}

C.barrieres = {
    { cmd = "barriere_statut", t = "État des barrières (console)", ic = "shield", args = {} },
    { cmd = "barriere", t = "Armer / désarmer une barrière", ic = "shield_go", args = { { t = "Village", auto = true, ic = "house" },
      { t = "État", auto = true, ic = "lock" } }, danger = true },
}

C.maladie = {
    { cmd = "maladie_etat", t = "État de l'épidémie (console)", ic = "chart_bar", args = {} },
    { cmd = "maladie_donner_bonbonne", t = "Me donner une bonbonne de gaz", ic = "bug_add", args = { "soi",
      { t = "Variante", choix = L({ "Au hasard", "" }, { "Chakra", "chakra" }, { "Respiratoire", "respiratoire" }, { "Sensorielle", "sensorielle" }) } } },
    { cmd = "maladie_stopper_gaz", t = "Retirer la bonbonne la plus proche", ic = "bug_delete", args = {} },
    { cmd = "maladie_stopper_gaz", t = "Retirer toutes les bonbonnes", ic = "bug_delete", args = { { valeur = "tout" } }, confirmer = true },
    { cmd = "maladie_reset", t = "Guérir tout le monde et couper le gaz", ic = "pill", args = {}, danger = true, confirmer = true },
}

C.coffres = {
    { cmd = "coffresbilan", t = "Bilan des coffres (console)", ic = "chart_pie", args = {} },
    { cmd = "coffres", t = "Liste des coffres (console)", ic = "application_view_list", args = {} },
    { cmd = "coffrebanque", t = "Faire du coffre visé une banque", ic = "money", args = { { t = "Nom affiché", texte = true, defaut = "Banque" } }, confirmer = true },
}

-- ---------------------------------------------------------------- bannissements et hors ligne
C.horsligne = {
    { cmd = "banid", t = "Bannir un SteamID", ic = "delete", danger = true, args = { { t = "SteamID (STEAM_0:…)", texte = true, oblig = true },
      { t = "Durée", choix = SC.DUREES, ic = "time" }, { t = "Motif", texte = true, oblig = true } } },
    { cmd = "unban", t = "Débannir un SteamID", ic = "accept", args = { { t = "SteamID (STEAM_0:…)", texte = true, oblig = true } }, confirmer = true },
    { sep = "Chercher" },
    { cmd = "infoid", t = "Fiche d'un joueur absent (console)", ic = "vcard", args = { { t = "SteamID, SteamID64 ou pseudo", texte = true, oblig = true } },
      desc = "Toutes ses informations dans ta console, même s'il n'est pas connecté." },
    { cmd = "infobycharid", t = "Fiche par ID de personnage (console)", ic = "user", args = { { t = "ID du personnage", nombre = true, oblig = true } } },
    { cmd = "warn", t = "Panneau des avertissements", ic = "error", args = {} },
}

-- ---------------------------------------------------------------- serveur
C.serveur = {
    { cmd = "cleardecals", t = "Nettoyer les impacts et le sang", ic = "paintcan", args = {} },
    { cmd = "stopsound", t = "Couper tous les sons", ic = "sound_mute", args = {}, confirmer = true },
    { cmd = "freezeprops", t = "Figer tous les props", ic = "brick", args = {}, confirmer = true },
    { sep = "Règles du serveur" },
    { cmd = "antinlr", t = "Anti-NLR (bulle grise à la mort)", ic = "status_busy", args = { { t = "Anti-NLR", auto = true,
      noms = { on = "Activé", off = "Coupé" } } }, confirmer = true },
    { cmd = "keepequip", t = "Garder l'équipement à la mort", ic = "basket", args = { { t = "Protection", auto = true,
      noms = { activer = "Activée", desactiver = "Coupée" } } }, confirmer = true },
    { cmd = "lock_equip", t = "Verrou d'équipement (retour au sac)", ic = "lock", args = { { t = "Verrou", choix = L({ "Activé", 1 }, { "Coupé", 0 }) } }, confirmer = true },
    { cmd = "setfactionstatus", t = "Villages ouverts à la création", ic = "house_go", args = { { t = "Village", auto = true, ic = "house" },
      { t = "État", auto = true, ic = "lock" } }, danger = true },
}

