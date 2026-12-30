-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_docs.lua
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
--  ARK_MEDICAL — le papier, côté client
--
--  Les feuilles (ordonnances, factures) n'existent pas dans le catalogue
--  d'objets livré avec l'addon : elles naissent en jeu. Le client réclame donc
--  la fiche de celles qu'il croise — dans son sac, dans un coffre, au sol — et
--  l'inscrit au catalogue, exactement comme le serveur.
--
--  Sans cette fiche, la case afficherait un objet inconnu et le tas au sol
--  n'aurait aucun modèle à dessiner.
-- ============================================================================

if not CLIENT then return end

ARK_MED_DOCS = ARK_MED_DOCS or {}
ARK_MED_DOCS.Defs = ARK_MED_DOCS.Defs or {}

local MODELE = "models/props_c17/paper01.mdl"
local demande = {}   -- itemID -> heure de la derniere demande

--- Même inscription que côté serveur : un seul endroit décide de quoi a l'air
--- une feuille.
-- Meme table que le serveur, a l'identique : deux listes qui divergent, c'est
-- une feuille qui change de nom en passant le reseau.
ARK_MED_DOCS.Sortes = {
    rx  = { titre = "Ordonnance",          quoi = "Prescription",
            modele = MODELE, icone = "slayn/arkaia/arkaia_pharmacie/arkaia_med_39" },
    fac = { titre = "Facture",             quoi = "Note de l'hopital",
            modele = MODELE, icone = "slayn/arkaia/arkaia_pharmacie/arkaia_med_43" },
    ech = { titre = "Echantillon de sang", quoi = "Prelevement",
            modele = "models/props_lab/jar01a.mdl",
            icone = "slayn/arkaia/arkaia_pharmacie/arkaia_med_21" },
    ana = { titre = "Analyse sanguine",    quoi = "Resultat d'analyse",
            modele = MODELE, icone = "slayn/arkaia/arkaia_pharmacie/arkaia_med_30" },
    san = { titre = "Sang",                quoi = "Poche analysee",
            modele = "models/props_lab/jar01a.mdl",
            icone = "slayn/arkaia/arkaia_pharmacie/arkaia_med_29" },
    -- Le bocal d'oeil. MEME entree que le serveur, au caractere pres.
    oeil = { titre = "Oeil",               quoi = "Prelevement oculaire",
             modele = "models/props_lab/jar01a.mdl",
             icone = "slayn/arkaia/arkaia_pharmacie/arkaia_med_21" },
}

--- Ce que porte l'oeil d'un bocal, en clair : « Sharingan (niv. 3) », « oeil
--- ordinaire ». Un bocal d'avant ne portait qu'une cle nue, qui se relit
--- telle quelle ; un contenu illisible le dit au lieu de mentir.
function ARK_MED_DOCS.Contenu(def)
    if not ARK_PUPILLES or not ARK_PUPILLES.Lire then return "?" end
    local t = ARK_PUPILLES.Lire(def.pu or "")
    return t and ARK_PUPILLES.NomContenu(t) or "contenu illisible"
end

--- MEME formule que le serveur (sv_medical_docs.ARK_MED_DOCS.Nom) : deux
--- libelles differents, et le meme objet changerait de nom en traversant le
--- reseau.
function ARK_MED_DOCS.Nom(def)
    local sorte = ARK_MED_DOCS.Sortes[def.k] or ARK_MED_DOCS.Sortes.rx
    if def.k == "san" and def.gr and def.gr ~= "" then
        -- la banque du sang signe « don anonyme » quand le staff ne nomme personne
        return def.gr .. " · Sang" .. (def.pat == "don anonyme" and ", don anonyme"
            or (" de " .. (def.pat or "?")))
    end
    if def.k == "ech" or def.k == "san" then
        return "Sang de " .. (def.pat or "?") .. (def.k == "san" and " — propre" or " — sale")
    end
    if def.k == "oeil" then
        return "Oeil de " .. (def.pat or "?") .. " — " .. ARK_MED_DOCS.Contenu(def)
    end
    return sorte.titre .. " n" .. (def.no or "?")
end

function ARK_MED_DOCS.Inscrire(itemID, def)
    if not itemID or not def then return end

    local sorte = ARK_MED_DOCS.Sortes[def.k] or ARK_MED_DOCS.Sortes.rx
    local iconePupille = def.k == "oeil" and ARK_PUPILLES
        and ARK_PUPILLES.Icone(def.pu)

    ArkItemConfig = ArkItemConfig or {}
    ArkItemConfig[itemID] = {
        name        = ARK_MED_DOCS.Nom(def),
        description = sorte.quoi .. " — " .. (def.pat or "?")
            .. ", par " .. (def.med or "?") .. "."
            .. (def.gr and ("  Groupe sanguin : " .. def.gr .. ".") or "")
            .. ((def.k == "oeil") and ("  Contenu : " .. ARK_MED_DOCS.Contenu(def) .. ".") or ""),
        weight      = 0.05,
        rarity      = "commun",
        stackable   = false,
        consommable = false,
        -- Sans modele, le rendu au sol utilise aussi l'illustration du bocal.
        model       = not iconePupille and sorte.modele or nil,
        icon        = iconePupille or sorte.icone,
        document    = def.k or "rx",
        no_hdv      = true,
    }
    ARK_MED_DOCS.Defs[itemID] = def
end

--- Est-ce une feuille médicale ? Le nom porte l'information : c'est ce qui lui
--- permet de traverser les coffres sans rien perdre.
function ARK_MED_DOCS.EstDoc(itemID)
    if not isstring(itemID) then return false end
    local sorte = string.match(itemID, "^ark_med_(%a+)_%d+$")
    return sorte ~= nil and ARK_MED_DOCS.Sortes[sorte] ~= nil
end

--- Réclame la fiche d'une feuille inconnue. Appelé au dessin : on ne demande
--- qu'une fois toutes les deux secondes par objet, sinon une case visible en
--- permanence enverrait une requête par image.
---
--- Les demandes partent GROUPEES, en un seul message. Une par objet ne
--- marchait pas : le serveur n'accepte qu'un message toutes les 0,2 s et par
--- joueur, et jetait les suivants sans rien dire. Un sac contenant trois
--- ordonnances n'en affichait donc qu'une, les deux autres restant muettes
--- cinq secondes durant.
local enAttente, envoiPrevu, dernierEnvoi = {}, false, -1

local function Envoyer()
    -- LE RYTHME DU SERVEUR. Il jette en silence toute demande arrivee moins de
    -- 0,2 s apres la precedente, alors qu'ici la fiche est deja marquee
    -- « demandee » pour deux secondes : une case du sac ou du coffre, qui ne
    -- redemande qu'a son prochain affichage, restait vide. On attend donc son
    -- tour (0,3 s, marge de gigue reseau) ; la liste en attente continue de se
    -- remplir et part d'un bloc.
    local reste = dernierEnvoi + 0.3 - RealTime()
    if reste > 0 then timer.Simple(reste, Envoyer) return end
    envoiPrevu = false
    dernierEnvoi = RealTime()

    local liste = {}
    for id in pairs(enAttente) do liste[#liste + 1] = id end
    enAttente = {}
    if #liste == 0 then return end

    -- Au-dela de ce que le serveur lit, on rend leur droit de parole aux
    -- laisses-pour-compte : ils repartiront au prochain dessin.
    while #liste > 64 do
        demande[liste[#liste]] = nil
        liste[#liste] = nil
    end

    net.Start("ARK_MED_Doc_NeedMany")
    net.WriteUInt(#liste, 8)
    for _, id in ipairs(liste) do net.WriteString(id) end
    net.SendToServer()
end

function ARK_MED_DOCS.Reclamer(itemID)
    if not ARK_MED_DOCS.EstDoc(itemID) then return end
    if ArkItemConfig and ArkItemConfig[itemID] then return end

    local t = demande[itemID]
    if t and t > CurTime() then return end
    demande[itemID] = CurTime() + 2

    enAttente[itemID] = true
    if envoiPrevu then return end
    envoiPrevu = true
    timer.Simple(0, Envoyer)   -- fin de l'image : toutes les cases ont parle
end

--- Un seul redessin pour toutes les fiches qui arrivent ensemble.
---
--- Redessiner a CHAQUE reponse partait en cascade : reconstruire l'inventaire
--- repasse sur toutes les cases, chaque case tenant une feuille encore inconnue
--- en reclame la fiche, et chaque fiche recue reconstruisait tout a nouveau. Un
--- sac contenant cinq papiers se demolissait donc cinq fois de suite — les
--- objets disparaissaient puis revenaient sous les yeux du joueur.
---
--- Les demandes partent toutes dans la meme image, leurs reponses arrivent
--- groupees : une seule reconstruction, un dixieme de seconde plus tard, les
--- couvre toutes.
local redessinPrevu = false

local function RedessinerBientot()
    if redessinPrevu then return end
    redessinPrevu = true

    timer.Simple(0.1, function()
        redessinPrevu = false
        if ArkInventory and ArkInventory.RefreshUI and IsValid(ArkInventory.frame) then
            ArkInventory.RefreshUI()
        end
        -- Le COFFRE aussi. Une feuille rangee dans un coffre attendait sa fiche
        -- sans que rien ne vienne redessiner la case : le coffre de l'hopital
        -- de Konoha annoncait sept objets et n'en montrait aucun. Les deux
        -- fenetres peuvent etre ouvertes en meme temps, on rafraichit celle qui
        -- l'est.
        if ArkChests and ArkChests.RefreshUI and IsValid(ArkChests.Frame) then
            ArkChests.RefreshUI()
        end
    end)
end

--- Fiche d'une feuille que le serveur ne retrouve pas (ligne supprimee, objet
--- d'une ancienne partie). On l'inscrit quand meme : sans elle, la case
--- redemanderait la meme fiche toutes les deux secondes, indefiniment.
local function Perdue(itemID)
    ArkItemConfig = ArkItemConfig or {}
    ArkItemConfig[itemID] = {
        name        = "Feuille illisible",
        description = "L'encre a passe : ce papier ne renvoie plus a rien.",
        weight      = 0.05,
        rarity      = "commun",
        stackable   = false,
        consommable = false,
        model       = MODELE,
        icon        = "slayn/arkaia/arkaia_pharmacie/arkaia_med_39",
        no_hdv      = true,
    }
    ARK_MED_DOCS.Defs[itemID] = { k = "rx", perdue = true }
end

net.Receive("ARK_MED_Doc_Def", function()
    -- LOT : une enveloppe porte toutes les fiches demandees. Une par message
    -- faisait crier ARK_NET_GUARD, qui compte les appels.
    local n = net.ReadUInt(8)
    local recu = false

    for _ = 1, n do
        local itemID = net.ReadString()
        local brut = net.ReadString() or ""
        if itemID ~= "" then
            local def = brut ~= "" and util.JSONToTable(brut) or nil
            if def then
                ARK_MED_DOCS.Inscrire(itemID, def)
            else
                Perdue(itemID)
            end
            recu = true
        end
    end

    -- les cases du sac lisaient un objet inconnu : on les refait dessiner
    if recu then RedessinerBientot() end
end)

--- Ouvre la feuille. Le serveur décide de ce qu'il envoie : l'ordonnance
--- dessinée, ou la copie figée de la note.
function ARK_MED_DOCS.Lire(slotID)
    net.Start("ARK_MED_Doc_Read")
    net.WriteUInt(slotID, 16)
    net.SendToServer()
end

-- ── Le rapport d'analyse ────────────────────────────────────────────────────
--
--  Une feuille de laboratoire : en-tete, groupe sanguin en gros, puis ce que le
--  sang a dit. Rendu sobre — c'est un document, pas un tableau de bord.

net.Receive("ARK_MED_Blood_Report", function()
    local r = util.JSONToTable(net.ReadString() or "")
    if not r then return end

    local UI = ARK_UI
    if not UI then return end

    local f = UI.Frame{
        title = "ANALYSE SANGUINE",
        sub = (r.pat or "?") .. "   ·   " .. (r.dt or ""),
        w = 620, h = 560, accent = UI.CYAN,
    }

    local corps = vgui.Create("EditablePanel", f.Body)
    corps:Dock(FILL)

    corps.Paint = function(_, w, h)
        local y = UI.S(UI.SP.md)

        -- le groupe sanguin, seul, en grand : c'est ce qu'on vient chercher
        UI.Draw(UI.S(UI.R.lg), 0, y, w, UI.S(120), UI.SURFACE_2)
        UI.AccentBar(0, y, UI.S(120), UI.CYAN, UI.R.lg)
        draw.SimpleText("GROUPE SANGUIN", UI.F("Tiny"), UI.S(UI.SP.lg), y + UI.S(UI.SP.md),
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(r.sang or "?", UI.F("NumBig"), UI.S(UI.SP.lg), y + UI.S(46),
            UI.CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText((r.ht or "?") .. " cm   ·   " .. (r.wt or "?") .. " kg",
            UI.F("Small"), w - UI.S(UI.SP.lg), y + UI.S(60),
            UI.MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        y = y + UI.S(120) + UI.S(UI.SP.md)

        local function Ligne(titre, valeur, couleur)
            UI.Draw(UI.S(UI.R.md), 0, y, w, UI.S(62), UI.SURFACE_2)
            draw.SimpleText(titre, UI.F("Tiny"), UI.S(UI.SP.lg), y + UI.S(12),
                UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(valeur, UI.F("Body"), UI.S(UI.SP.lg), y + UI.S(34),
                couleur or UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            y = y + UI.S(62) + UI.S(UI.SP.sm)
        end

        Ligne("ALLERGIES", (r.all and r.all ~= "") and r.all or "Aucune connue",
            (r.all and r.all ~= "") and UI.WARN or UI.SUCCESS)
        Ligne("ANTECEDENTS", (r.chr and r.chr ~= "") and r.chr or "Aucun",
            (r.chr and r.chr ~= "") and UI.WARN or UI.SUCCESS)
        Ligne("TOXINES", r.tox and "PRESENCE DETECTEE — traitement requis" or "Rien a signaler",
            r.tox and UI.DANGER or UI.SUCCESS)
        Ligne("RESEAU DE CHAKRA", r.chk and "Circulation abimee" or "Circulation normale",
            r.chk and UI.WARN or UI.SUCCESS)

        draw.SimpleText("Analyse realisee par " .. (r.med or "?"),
            UI.F("Tiny"), w * 0.5, y + UI.S(10), UI.DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
end)

-- ── L'oculaire : observer une poche analysée ────────────────────────────────
--
--  Le même verre que l'analyse, sans l'épreuve. Le travail est fait : on relit
--  la goutte, on lit le groupe en grand, et on sait à qui elle appartient.
--
--  Rendu identique au minijeu (hématies qui dérivent, plasma, vignette) mais
--  ici tout est NET : plus de mise au point, plus de faute possible.

local OBS = { Cells = {}, Clock = 0 }

local COL_PLASMA_O  = Color(96, 26, 40)
local COL_HEMATIE_O = Color(196, 58, 58)
local COL_ANOM_O    = Color(126, 62, 172)

--- Petit disque à 8 côtés, réutilisé d'une image sur l'autre (aucune table
--- créée dans le chemin de rendu — OPTIMISATION.md §2).
local OSEG = 14
local OUNIT, OPOLY = {}, {}
for i = 1, OSEG do
    local a = (i / OSEG) * math.pi * 2
    OUNIT[i] = { math.cos(a), math.sin(a) }
    OPOLY[i] = { x = 0, y = 0 }
end
local function ODisc(cx, cy, r, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 1, OSEG do
        OPOLY[i].x = cx + OUNIT[i][1] * r
        OPOLY[i].y = cy + OUNIT[i][2] * r
    end
    surface.DrawPoly(OPOLY)
end

net.Receive("ARK_MED_Blood_Watch", function()
    local brut = net.ReadString() or ""
    local groupe = net.ReadString() or "?"
    local donneur = net.ReadString() or "?"
    local r = (brut ~= "" and util.JSONToTable(brut)) or {}

    local UI = ARK_UI
    if not UI then return end

    if IsValid(OBS.Frame) then OBS.Frame:Remove() end

    local f = UI.Frame{
        title = "SANG DE " .. string.upper(donneur),
        sub = "Poche analysee" .. ((r.dt and r.dt ~= "") and ("  ·  " .. r.dt) or ""),
        w = 900, h = 700, accent = UI.CYAN,
    }
    OBS.Frame = f

    -- une population fixe : elle ne change pas d'une ouverture a l'autre
    OBS.Cells = {}
    for i = 1, 30 do
        local a = math.Rand(0, math.pi * 2)
        local rr = math.sqrt(math.Rand(0, 1))
        OBS.Cells[i] = {
            x = math.cos(a) * rr, y = math.sin(a) * rr,
            vx = math.Rand(-0.045, 0.045), vy = math.Rand(-0.045, 0.045),
            r = math.Rand(0.055, 0.085), sp = math.Rand(0, math.pi * 2),
            -- ce que l'analyse a trouve reste VISIBLE dans la goutte
            anom = (r.tox and i <= 3) or (r.chk and i > 3 and i <= 5) or false,
        }
    end
    OBS.Clock = 0
    OBS.Last = RealTime()

    local vue = vgui.Create("EditablePanel", f.Body)
    vue:Dock(FILL)

    vue.Think = function()
        local now = RealTime()
        local dt = math.min(now - OBS.Last, 0.1)
        OBS.Last = now
        OBS.Clock = OBS.Clock + dt

        for i = 1, #OBS.Cells do
            local c = OBS.Cells[i]
            c.x = c.x + c.vx * dt
            c.y = c.y + c.vy * dt
            local d = math.sqrt(c.x * c.x + c.y * c.y)
            local lim = 1 - c.r
            if d > lim and d > 0 then
                local nx, ny = c.x / d, c.y / d
                c.x, c.y = nx * lim, ny * lim
                local dot = c.vx * nx + c.vy * ny
                c.vx, c.vy = c.vx - 2 * dot * nx, c.vy - 2 * dot * ny
            end
        end
    end

    vue.Paint = function(_, w, h)
        local S = UI.S
        local cx, cy = w * 0.34, h * 0.48
        local R = math.min(w * 0.32, h * 0.42)
        local clock = OBS.Clock

        -- l'oculaire
        ODisc(cx, cy, R + S(14), UI.BLACK)
        ODisc(cx, cy, R, COL_PLASMA_O)

        for i = 1, 12 do
            local a = i * 2.399 + clock * 0.05
            local rr = ((i * 37) % 100) / 100
            ODisc(cx + math.cos(a) * rr * R * 0.9, cy + math.sin(a) * rr * R * 0.9,
                S(4), UI.C(COL_HEMATIE_O, 26))
        end

        for i = 1, #OBS.Cells do
            local c = OBS.Cells[i]
            local sx, sy = cx + c.x * R, cy + c.y * R
            local rad = c.r * R * (1 + math.sin(clock * 1.6 + c.sp) * 0.03)
            local base = c.anom and COL_ANOM_O or COL_HEMATIE_O
            ODisc(sx, sy, rad, base)
            ODisc(sx, sy, rad * 0.52, UI.C(COL_PLASMA_O, 150))
        end

        -- ── la fiche, a droite ──────────────────────────────────────────────
        local px = w * 0.68
        draw.SimpleText("GROUPE SANGUIN", UI.F("Tiny"), px, h * 0.20,
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(groupe, UI.F("NumBig"), px, h * 0.20 + S(24),
            UI.CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.SimpleText("DONNEUR", UI.F("Tiny"), px, h * 0.42,
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(donneur, UI.F("Body"), px, h * 0.42 + S(20),
            UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.SimpleText("ALLERGIES", UI.F("Tiny"), px, h * 0.56,
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText((r.all and r.all ~= "") and r.all or "Aucune connue",
            UI.F("Small"), px, h * 0.56 + S(20),
            (r.all and r.all ~= "") and UI.WARN or UI.SUCCESS,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.SimpleText("ETAT DE L'ECHANTILLON", UI.F("Tiny"), px, h * 0.70,
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(r.tox and "TOXINES PRESENTES"
                or (r.chk and "Reseau de chakra abime" or "Sain"),
            UI.F("Small"), px, h * 0.70 + S(20),
            r.tox and UI.DANGER or (r.chk and UI.WARN or UI.SUCCESS),
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.SimpleText("Transfusez depuis le sac, en visant le patient.",
            UI.F("Tiny"), px, h * 0.86, UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end)

-- ── La paillasse : ce qu'on passe sous l'objectif ───────────────────────────
--
--  Deux rayons : les tubes qui attendent leur analyse, et les poches déjà
--  analysées qu'on peut relire. Tout se fait ICI, devant la machine — le sac
--  ne sert qu'à porter.

net.Receive("ARK_MED_Blood_Bench", function()
    local d = util.JSONToTable(net.ReadString() or "") or {}
    local UI = ARK_UI
    if not UI then return end

    if IsValid(ARK_MED_DOCS.Bench) then ARK_MED_DOCS.Bench:Remove() end

    local f = UI.Frame{
        title = "ANALYSEUR SANGUIN",
        sub = "Laboratoire de l'hopital",
        w = 700, h = 600, accent = UI.CYAN,
    }
    ARK_MED_DOCS.Bench = f

    local sc = UI.Scroll(f.Body)
    sc:Dock(FILL)

    local function Titre(txt, col)
        local p = vgui.Create("DPanel", sc)
        p:Dock(TOP)
        p:SetTall(UI.S(30))
        p:DockMargin(0, UI.S(6), 0, UI.S(4))
        p.Paint = function(_, w, h)
            draw.SimpleText(txt, UI.F("Tiny"), 0, h * 0.5, col,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local function Ligne(it, libelle, sous, verbe, style)
        local r = UI.Row(sc, { h = 66, clickable = false })
        r.PaintInner = function(_, w, h)
            draw.SimpleText(libelle, UI.F("Body"), UI.S(UI.SP.lg), h * 0.5 - UI.S(10),
                UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(sous, UI.F("Tiny"), UI.S(UI.SP.lg), h * 0.5 + UI.S(12),
                UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local b = UI.Button(r, verbe, {
            style = style,
            onClick = function()
                f:Remove()
                ARK_MED_DOCS.Lire(it.s)
            end,
        })
        b:Dock(RIGHT)
        b:SetWide(UI.S(140))
        b:DockMargin(0, UI.S(11), UI.S(16), UI.S(11))
    end

    local tubes = d.tubes or {}
    local poches = d.poches or {}

    if #tubes > 0 then
        Titre("PRELEVEMENTS A ANALYSER", UI.GOLD)
        for _, it in ipairs(tubes) do
            Ligne(it, "Sang de " .. (it.n or "?") .. " — sale",
                "Passer au microscope pour en tirer une poche et un rapport",
                "ANALYSER", "primary")
        end
    end

    if #poches > 0 then
        Titre("POCHES ANALYSEES", UI.CYAN)
        for _, it in ipairs(poches) do
            Ligne(it, ARK_MED_DOCS.Nom({ k = "san", pat = it.n, gr = it.g }),
                "Poche analysee, prete a transfuser", "OBSERVER", "ghost")
        end
    end

    if #tubes == 0 and #poches == 0 then
        UI.Empty(f.Body, "PAILLASSE VIDE",
            "Faites une prise de sang, puis revenez avec le tube.")
    end
end)

-- ── La perche : accrocher une poche ─────────────────────────────────────────
--
--  Une jauge de volémie qui se vide, et les poches du sac triées par
--  compatibilité. Ce qui passe est vert et cliquable ; ce qui ne passe pas est
--  barré de rouge, avec le groupe en toutes lettres — on refuse de laisser
--  quelqu'un tuer un patient par inattention sans le lui avoir dit.

net.Receive("ARK_MED_Blood_Poches", function()
    local perche = net.ReadEntity()
    local d = util.JSONToTable(net.ReadString() or "") or {}
    local UI = ARK_UI
    if not UI then return end

    if IsValid(ARK_MED_DOCS.Perche) then ARK_MED_DOCS.Perche:Remove() end

    -- Le patient se relit A CHAQUE IMAGE depuis la perche : le panneau montrait
    -- l'instantane recu a l'ouverture, donc une jauge qui ne bougeait plus
    -- jamais — on croyait le systeme casse alors qu'il tournait derriere.
    local function Patient()
        return IsValid(perche) and perche.Patient and perche:Patient() or nil
    end

    local function Volemie()
        local p = Patient()
        if IsValid(p) then return math.Clamp(p:GetNWInt("ArkMed_Blood", 100), 0, 100) end
        return math.Clamp(tonumber(d.bl) or 100, 0, 100)
    end

    local function Plaies()
        local p = Patient()
        return IsValid(p) and p:GetNWInt("ArkMed_Plaies", 0) or 0
    end

    local f = UI.Frame{
        title = "TRANSFUSION",
        sub = (d.pat or "?") .. "   ·   receveur " .. (d.recu or "?"),
        w = 760, h = 620, accent = (Volemie() < 35) and UI.DANGER or UI.CYAN,
    }
    ARK_MED_DOCS.Perche = f

    -- ── la volémie, en tête ─────────────────────────────────────────────────
    local jauge = UI.Card(f.Body, { h = 146, accent = UI.CYAN })
    jauge:Dock(TOP)
    jauge:DockMargin(0, 0, 0, UI.S(UI.SP.md))
    jauge.PaintInner = function(self2, w, h)
        local bl = Volemie()
        local grave = bl < 35
        self2.Accent = grave and UI.DANGER or UI.CYAN

        draw.SimpleText("VOLEMIE", UI.F("Tiny"), UI.S(UI.SP.lg), UI.S(UI.SP.md),
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local col = (bl < 35 and UI.DANGER) or (bl < 60 and UI.WARN) or UI.SUCCESS
        draw.SimpleText(bl .. " %", UI.F("NumBig"), UI.S(UI.SP.lg), UI.S(36),
            col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- le tube de la jauge
        local bx, by = UI.S(190), h * 0.5 - UI.S(11)
        local bw, bh = w - bx - UI.S(UI.SP.lg), UI.S(22)
        UI.Draw(UI.S(UI.R.pill), bx, by, bw, bh, UI.INPUT)
        if bl > 0 then
            UI.Draw(UI.S(UI.R.pill), bx, by, bw * (bl / 100), bh, col)
        end
        -- les deux seuils qui comptent, marqués sur le tube
        for _, s in ipairs({ 35, 60 }) do
            surface.SetDrawColor(UI.BLACK)
            surface.DrawRect(bx + bw * (s / 100), by, 1, bh)
        end

        -- Sous 15 %, le patient PERD DES PV a chaque battement : ce n'est plus
        -- un avertissement, c'est un compte a rebours.
        draw.SimpleText(
            (bl <= 15 and "IL EN MEURT — TRANSFUSEZ MAINTENANT")
                or (grave and "HEMORRAGIE — TRANSFUSION URGENTE")
                or (bl < 60 and "Le patient faiblit" or "Volemie satisfaisante"),
            UI.F("Small"), UI.S(UI.SP.lg), h - UI.S(30),
            col, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

        -- POURQUOI la jauge bouge, ou ne bouge plus. C'est l'etat REEL du
        -- patient, pas une regle generale : « ca ne descend pas » a une cause,
        -- et elle doit etre lisible ici.
        local n = Plaies()
        local etat
        if n > 0 then
            etat = "Il perd du sang : " .. n .. " plaie(s) ouverte(s). "
                .. "Refermez-les pour arreter l'hemorragie."
        elseif bl < 100 then
            etat = "Aucune plaie ouverte : il ne saigne plus, mais se refait "
                .. "tres lentement. Une poche rend 70 % en une vingtaine de secondes."
        else
            etat = "Aucune plaie ouverte, volemie pleine."
        end
        draw.SimpleText(etat, UI.F("Tiny"), UI.S(UI.SP.lg), h - UI.S(UI.SP.sm),
            n > 0 and UI.WARN or UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end

    local items = d.items or {}
    if #items == 0 then
        -- La jauge reste affichee au-dessus : c'est justement pour la LIRE que
        -- le soignant vient, souvent avant d'aller chercher une poche.
        UI.Empty(f.Body, "AUCUNE POCHE SUR VOUS",
            "Prise de sang sur un donneur, analyse a l'analyseur du laboratoire, "
            .. "puis revenez accrocher la poche ici.")
        return
    end

    local sc = UI.Scroll(f.Body)
    sc:Dock(FILL)

    for _, it in ipairs(items) do
        local ok = it.ok and true or false
        local r = UI.Row(sc, { h = 74, accent = ok and UI.SUCCESS or UI.DANGER })
        r.PaintInner = function(_, w, h)
            draw.SimpleText("Sang de " .. (it.n or "?"), UI.F("Body"),
                UI.S(UI.SP.lg), h * 0.5 - UI.S(11), UI.TEXT,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(ok and "Compatible" or ("INCOMPATIBLE avec " .. (d.recu or "?")),
                UI.F("Tiny"), UI.S(UI.SP.lg), h * 0.5 + UI.S(13),
                ok and UI.SUCCESS or UI.DANGER, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            draw.SimpleText(it.g or "?", UI.F("Num"), w - UI.S(190), h * 0.5,
                ok and UI.SUCCESS or UI.DANGER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        local b = UI.Button(r, ok and "ACCROCHER" or "FORCER", {
            style = ok and "primary" or "danger",
            onClick = function()
                local function Poser()
                    if not IsValid(perche) then return end
                    net.Start("ARK_MED_Blood_Transfuse")
                    net.WriteEntity(perche)
                    net.WriteUInt(it.s, 16)
                    net.SendToServer()
                    f:Remove()
                end

                -- Un groupe incompatible ne part JAMAIS sur un simple clic :
                -- c'est un choc transfusionnel, on le fait dire à haute voix.
                if ok then
                    Poser()
                else
                    UI.Confirm{
                        title = "GROUPE INCOMPATIBLE",
                        text = "Poche " .. (it.g or "?") .. " sur un receveur "
                            .. (d.recu or "?") .. ". Le corps va la rejeter : "
                            .. "hemorragie aggravee et empoisonnement.",
                        confirm = "TRANSFUSER QUAND MEME",
                        danger = true,
                        onConfirm = Poser,
                    }
                end
            end,
        })
        b:Dock(RIGHT)
        b:SetWide(UI.S(150))
        b:DockMargin(0, UI.S(15), UI.S(16), UI.S(15))
    end
end)

