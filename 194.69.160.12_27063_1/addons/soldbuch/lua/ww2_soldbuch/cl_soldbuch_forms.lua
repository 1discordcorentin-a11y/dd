-- oink.industries
-- lua source: addons/soldbuch/lua/ww2_soldbuch/cl_soldbuch_forms.lua
--[[ ============================================================================
    WW2 SOLDBUCH — cl_soldbuch_forms.lua        [C53 · 2026-08-07]
    BROUILLONS DE FORMULAIRE — ne plus perdre une saisie par mégarde

    Un clic droit ferme le livret et ses fenêtres (c'est voulu : c'est ainsi qu'on range
    ses papiers). Fait par inadvertance au milieu d'un rapport, tout était perdu.

    Ici : chaque champ surveillé recopie sa valeur dans un brouillon à la frappe, et la
    retrouve à la réouverture. Le brouillon n'est effacé qu'à l'ENVOI du formulaire —
    fermer une fenêtre ne détruit plus rien.

    ⚠️ MÉMOIRE SEULE (décision utilisateur, 2026-08-07). Rien n'est écrit sur le disque :
    un brouillon contient du texte RP concernant un AUTRE joueur (avertissement, PV,
    condamnation) et n'a rien à faire dans un fichier qui survivrait à la partie. Il vit
    tant que le jeu tourne, et disparaît à la déconnexion — ce qui couvre exactement le
    cas visé, le clic droit malheureux.

    Fichier SÉPARÉ : `cl_soldbuch.lua` occupe 88 % des 64 Ko compressés que GMod accepte
    d'envoyer à un client. Au-delà, le fichier n'arrive plus chez personne, sans erreur
    visible en développement.
============================================================================ ]]

WW2_SB = WW2_SB or {}

-- Table des brouillons : { [clé] = { [champ] = texte } }. Volontairement non persistée.
WW2_SB._drafts = WW2_SB._drafts or {}

-- Clé stable pour un formulaire visant un joueur. On prend le SteamID et non l'EntIndex :
-- l'index change si la cible se reconnecte, le brouillon serait alors orphelin.
function WW2_SB.DraftKey(kind, target)
    local sid = (IsValid(target) and target.SteamID64) and target:SteamID64() or nil
    return tostring(kind) .. ":" .. tostring(sid or "0")
end

function WW2_SB.DraftHas(key)
    local d = WW2_SB._drafts[key]
    if not istable(d) then return false end
    for _, v in pairs(d) do
        if isstring(v) and WW2_SB.Trim(v) ~= "" then return true end
    end
    return false
end

-- Efface un brouillon. À appeler à l'ENVOI du formulaire — surtout pas à la fermeture,
-- sinon on reproduit exactement le problème qu'on corrige.
function WW2_SB.DraftClear(key)
    WW2_SB._drafts[key] = nil
end

-- Branche un champ de saisie sur le brouillon `key`, sous le nom `field`.
-- Restaure la valeur mémorisée si le champ est vide, puis suit la frappe.
function WW2_SB.DraftField(key, field, entry)
    if not (key and field and IsValid(entry)) then return entry end
    local d = WW2_SB._drafts[key]
    if istable(d) and isstring(d[field]) and d[field] ~= "" then
        local cur = entry:GetValue() or ""
        if cur == "" then entry:SetText(d[field]) end
    end
    local base = entry.OnChange
    entry.OnChange = function(self)
        if base then base(self) end
        WW2_SB._drafts[key] = WW2_SB._drafts[key] or {}
        WW2_SB._drafts[key][field] = self:GetValue() or ""
    end
    return entry
end

----------------------------------------------------------------------
-- [C54] REPRISE D'ÉVALUATION — récupérer la dernière fiche au lieu de tout resaisir
-- Le client ne connaît pas les formations d'autrui : il les DEMANDE au serveur, qui ne
-- répond qu'à quelqu'un habilité à former cette spécialité. La réponse arrive après
-- la construction de la grille, d'où le passage par un callback.
----------------------------------------------------------------------
WW2_SB._prefillCB = WW2_SB._prefillCB or {}

-- La clé inclut la CIBLE : la fenêtre d'évaluation est multi-onglets (un par soldat). Sans elle,
-- ouvrir la même spécialité sur deux joueurs coup sur coup écrasait le premier callback, et la
-- réponse du joueur A remplissait la grille du joueur B — notes, nom RP et SteamID compris.
local function PrefillKey(target, wire, isGrade)
    return tostring(wire) .. ":" .. tostring(isGrade and 1 or 0)
        .. ":" .. tostring(IsValid(target) and target:EntIndex() or 0)
end

function WW2_SB.RequestPrefill(target, wire, isGrade, cb)
    if not (IsValid(target) and wire and isfunction(cb)) then return end
    local k = PrefillKey(target, wire, isGrade)
    WW2_SB._prefillCB[k] = cb
    -- Si le serveur ne répond pas (droit refusé — cas normal en sandbox nu), on ne garde pas
    -- le callback indéfiniment.
    timer.Simple(8, function() WW2_SB._prefillCB[k] = nil end)
    net.Start("WW2_Formation_Prefill")
        net.WriteEntity(target)
        net.WriteUInt(wire, 6)
        net.WriteBool(isGrade == true)
    net.SendToServer()
end

-- Charge utile : { rpName, rank, unit, steam, serial, prev = <dernière évaluation ou nil> }.
-- Le callback reçoit (identité, évaluation précédente ou nil) — la seconde peut manquer, c'est
-- le cas d'une toute première formation, et l'identité reste utile pour le rapport Discord.
net.Receive("WW2_Formation_Prefill", function()
    local target  = net.ReadEntity()
    local wire    = net.ReadUInt(6)
    local isGrade = net.ReadBool()
    local out     = net.ReadTable()
    local k  = PrefillKey(target, wire, isGrade)
    local cb = WW2_SB._prefillCB[k]
    WW2_SB._prefillCB[k] = nil
    if isfunction(cb) and istable(out) then cb(out, istable(out.prev) and out.prev or nil) end
end)

----------------------------------------------------------------------
-- [C55] RAPPORT DISCORD — rempli par le jeu, pas par le formateur
-- Il existait pour les formations de grade, mais tout était saisi à la main, et le prénom /
-- nom étaient devinés en coupant le PSEUDO STEAM au premier espace. On part maintenant du
-- nom porté au livret, et on joint le résultat que le jeu connaît déjà.
----------------------------------------------------------------------

-- Découpe un nom RP en prénom + nom. « Hanz Muller » -> « Hanz », « Muller ».
function WW2_SB.SplitName(full)
    full = WW2_SB.Trim(tostring(full or ""))
    if full == "" then return "", "" end
    local sp = string.find(full, " ")
    if not sp then return "", full end
    return string.sub(full, 1, sp - 1), WW2_SB.Trim(string.sub(full, sp + 1))
end

-- Compose le rapport à coller sur Discord. `id` = identité renvoyée par le prefill,
-- `extra` = ce que le formateur a ajouté (peloton, vœu…), `res` = { moyenne, statut, appreciation }.
-- Rubrique vide -> « Néant » : usage administratif du serveur, on ne supprime jamais une ligne.
function WW2_SB.BuildDiscordReport(kind, specName, id, extra, res)
    id, extra, res = istable(id) and id or {}, istable(extra) and extra or {}, istable(res) and res or {}
    local function L(v) local s = WW2_SB.Trim(tostring(v or "")) return s ~= "" and s or "Néant" end
    local prenom, nom = WW2_SB.SplitName(id.rpName)
    if extra.prenom and extra.prenom ~= "" then prenom = extra.prenom end
    if extra.nom    and extra.nom    ~= "" then nom    = extra.nom    end

    local out = {
        "**" .. string.upper(tostring(kind or "FORMATION")) .. " — " .. tostring(specName or "") .. "**",
        "Nom : " .. L(nom),
        "Prénom : " .. L(prenom),
        "Grade : " .. L(id.rank),
        "Unité : " .. L(id.unit),
    }
    if extra.peloton ~= nil then out[#out + 1] = "Affectation de peloton : " .. L(extra.peloton) end
    if extra.voeu    ~= nil then out[#out + 1] = "Vœu d'évolution dans l'armée : " .. L(extra.voeu) end
    out[#out + 1] = "Date de la formation : " .. os.date("%d/%m/%Y")
    if res.moyenne then
        out[#out + 1] = ("Résultat : %s (%.1f/5)"):format(tostring(res.statut or "?"), tonumber(res.moyenne) or 0)
    end
    if res.appreciation and WW2_SB.Trim(res.appreciation) ~= "" then
        out[#out + 1] = "Appréciation : " .. res.appreciation
    end
    out[#out + 1] = "Formateur : " .. L(LocalPlayer():Nick())
    out[#out + 1] = "Steam : " .. L(id.steam)
    return table.concat(out, "\n")
end

-- Copie le rapport et le confirme au formateur.
function WW2_SB.CopyDiscordReport(txt)
    SetClipboardText(txt or "")
    -- 10/11 : notification de LimuleLib v3 (elle joue son son), sinon une ligne dans le chat
    WW2_SB.K.Dire("Rapport copié : colle-le dans Discord (Ctrl+V).", "SUCCESS", 5)
end

----------------------------------------------------------------------
-- [C56] MISE À JOUR EN DIRECT DU LIVRET OUVERT
-- Le serveur ne prévient QUE ceux qui regardent ce livret (registre côté serveur).
-- Ici on met à jour la table affichée, et on ne redessine que si c'est nécessaire :
--   · tampon / verrou / validation  -> les `Paint` lisent `data` à chaque frame : RIEN à refaire
--   · champ texte                   -> on remet à jour le widget s'il est à l'écran
--   · liste (médaille, note, rapport…) -> il faut reconstruire la PAGE courante, pas le livret
-- C'est ce qui évite de « refermer et rouvrir le soldbuch » à chaque acte.
----------------------------------------------------------------------
net.Receive("WW2_SB_Live", function()
    local target  = net.ReadEntity()
    local kind    = net.ReadString()
    local payload = net.ReadTable()

    local v = WW2_SB._view
    if not (istable(v) and IsValid(target) and v.ent == target and istable(v.data)) then return end
    local data = v.data

    if kind == "stamp" then
        data.sigStamps = istable(data.sigStamps) and data.sigStamps or {}
        if istable(payload.st) then data.sigStamps[#data.sigStamps + 1] = payload.st end
        if istable(payload.sigLib) then         -- traits de la signature du poseur
            data.sigLib = istable(data.sigLib) and data.sigLib or {}
            for k, s in pairs(payload.sigLib) do data.sigLib[k] = s end
        end
        -- La couche de dépôt lit `data.sigStamps` dans son Paint : la marque apparaît d'elle-même.

    elseif kind == "field" then
        if istable(payload.fields) then
            for k, val in pairs(payload.fields) do data[k] = val end
            if v.redraw then v.redraw(true) end   -- les champs sont des widgets : il faut les recréer
        end

    elseif kind == "lock" then
        -- `locks` et `official` vivent à la RACINE de la vue (cf. C50) et non dans `perms` :
        -- c'est `data` que lit WW2_SB.FieldFrozen.
        if payload.key then
            data.locks = istable(data.locks) and data.locks or {}
            data.locks[payload.key] = payload.entry   -- nil = déverrouillé
            -- [C62] Le son de verrouillage se joue ICI, à la confirmation, et plus au clic : c'est le
            -- seul endroit qui prouve que le serveur a écrit. Seul l'auteur du clic porte un `_lockPending`
            -- (les autres spectateurs reçoivent le même message sans avoir rien demandé) — le porteur du
            -- livret, lui, est prévenu par le chat.
            local pd = WW2_SB._lockPending
            if istable(pd) and pd.key == payload.key then
                local UI = WW2_SB.K.UIv3()
                if UI then UI.Sound(payload.entry and "toggle_on" or "toggle_off") end
                WW2_SB._lockPending = nil
            end
            if v.redraw then v.redraw(true) end       -- le champ passe de saisissable à grisé
        end

    elseif kind == "official" then
        data.official = payload.official               -- nil = validation levée
        if v.redraw then v.redraw(true) end

    elseif kind == "list" then
        -- Une sous-table entière a changé (médailles, notes, rapports, formations, ordres…).
        if isstring(payload.field) then
            data[payload.field] = payload.value
            if v.redraw then v.redraw(true) end
        end
    end
end)

-- Remplit une grille d'évaluation à partir d'une fiche précédente.
-- `slots` = { [i] = { score=, setCheck=, comment= } } · `ap` = champ d'appréciation générale.
function WW2_SB.ApplyPrefill(rec, slots, ap, scoreKey, checkKey, commentKey)
    if not istable(rec) then return end
    local sc = rec[scoreKey or "scores"]
    local ck = rec[checkKey or "checks"]
    local cm = rec[commentKey or "comments"]
    -- ⚠️ Les grilles mêlent critères notés et critères à cocher : `scores` et `checks` sont donc des
    -- tables numériques À TROUS (ex. scores={1,3,4}, checks={2,5}). Une table non contiguë depuis 1
    -- est sérialisée en OBJET JSON, et relue avec des clés STRING. Indexer en nombre renvoyait alors
    -- nil partout : la grille s'affichait vide et sans coche alors que le bandeau annonçait
    -- « validée (4.2/5) » — et valider en l'état enregistrait un REFUS.
    -- Invisible en session courante (le cache RAM garde les clés numériques) : ça n'apparaissait
    -- qu'après un changelevel ou un redémarrage.
    local function at(t, i)
        if not istable(t) then return nil end
        local v = t[i]
        if v == nil then v = t[tostring(i)] end
        return v
    end
    for i, slot in pairs(slots or {}) do
        local sv, cv, mv = at(sc, i), at(ck, i), at(cm, i)
        if slot.score and sv ~= nil and IsValid(slot.score) then
            slot.score:SetText(tostring(sv))
        end
        if slot.setCheck then slot.setCheck(cv == true) end
        if slot.comment and isstring(mv) and IsValid(slot.comment) then
            slot.comment:SetText(mv)
        end
    end
    if IsValid(ap) and isstring(rec.appreciation) and rec.appreciation ~= "" then
        ap:SetText(rec.appreciation)
    end
end

-- Bandeau « reprise » : rappelle QUI a évalué, QUAND, et avec quel résultat. Sans lui, le
-- formateur croirait que la grille pré-remplie est son propre travail.
function WW2_SB.PrefillBanner(host, rec, onWipe)
    if not (IsValid(host) and istable(rec)) then return end
    local bar = vgui.Create("Panel", host)
    bar:Dock(TOP); bar:SetTall(30); bar:DockMargin(0, 0, 4, 4)
    -- Le layout Derma ordonne les enfants dockés par ZPos : sans ça, le bandeau créé en dernier
    -- (la réponse réseau arrive après la construction) se posait TOUT EN BAS du scroll, sous
    -- l'appréciation, au lieu de coiffer la grille qu'il commente.
    bar:SetZPos(-100)
    local refused = (rec.result ~= "validée")
    bar.Paint = function(self, w, h)
        local col = refused and Color(150, 60, 45) or Color(60, 110, 70)
        surface.SetDrawColor(col.r, col.g, col.b, 24); surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(col.r, col.g, col.b, 170); surface.DrawRect(0, 0, 3, h)
        draw.SimpleText("Reprise de l'évaluation du " .. tostring(rec.date or "?")
            .. " par " .. tostring(rec.by or "?"), WW2_SB.F.Tiny, 10, 5, WW2_SB.UI.Ink(),
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(("%s (%.1f/5) — les notes précédentes sont conservées, celle-ci s'ajoutera.")
            :format(tostring(rec.result or "?"), tonumber(rec.moyenne) or 0),
            WW2_SB.F.Tiny, 10, 17, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    -- 10/11 : LimuleUIButton de la lib, à l'encre sur le papier (K.BoutonPapier)
    local UI = WW2_SB.K.UIv3()
    if not UI then return end
    local wipe = WW2_SB.K.BoutonPapier(UI, bar, "grille vierge")
    wipe:SetTall(22)
    -- Positionné dans Think et non dans PerformLayout : `bar` est docké, sa largeur n'est connue
    -- qu'après le layout du parent. Au premier PerformLayout elle vaut 0, le bouton partait donc
    -- hors du cadre — visible mais jamais cliquable.
    wipe.Think = function(self)
        local x = bar:GetWide() - self:GetWide() - 4
        if x > 0 and self._x ~= x then self._x = x; self:SetPos(x, 4) end
    end
    wipe.noClickSound = true
    wipe.DoClick = function()
        if isfunction(onWipe) then onWipe() end
        if IsValid(bar) then bar:Remove() end
        UI.Sound("discard")
    end
    bar:MoveToFront()
end

-- Bandeau discret « brouillon restauré » + bouton pour repartir d'une feuille blanche.
-- `fields` = { [nom] = panneau } , pour pouvoir les vider d'un coup.
function WW2_SB.DraftBanner(frame, key, x, y, w, fields)
    if not (IsValid(frame) and WW2_SB.DraftHas(key)) then return end

    local bar = vgui.Create("Panel", frame)
    bar:SetPos(x, y); bar:SetSize(w, 20)
    bar.Paint = function(self, ww, hh)
        surface.SetDrawColor(140, 60, 42, 22); surface.DrawRect(0, 0, ww, hh)
        surface.SetDrawColor(140, 60, 42, 90); surface.DrawRect(0, 0, 2, hh)
        draw.SimpleText("Brouillon restauré", WW2_SB.F.Tiny, 8, hh / 2,
            Color(140, 60, 42, 230), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- 10/11 : bouton icône de la lib, à l'encre sur le papier ; son libellé est en info-bulle
    local UI = WW2_SB.K.UIv3()
    if not UI then return end
    local wipe = WW2_SB.K.Croix(UI, bar, "arrow-counter-clockwise", "repartir de zéro",
        WW2_SB.K.P.sepia, WW2_SB.K.P.rouge, 14)
    wipe:SetSize(20, 20)
    wipe:SetPos(w - 21, 0)   -- `bar` a une taille fixe ici
    wipe.noClickSound = true
    wipe.DoClick = function()
        WW2_SB.DraftClear(key)
        if istable(fields) then
            for _, e in pairs(fields) do if IsValid(e) then e:SetText("") end end
        end
        if IsValid(bar) then bar:Remove() end
        UI.Sound("discard")
    end
end

