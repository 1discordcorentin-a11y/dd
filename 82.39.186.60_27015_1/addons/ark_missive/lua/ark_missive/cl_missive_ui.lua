-- oink.industries
-- lua source: addons/ark_missive/lua/ark_missive/cl_missive_ui.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LES MISSIVES, SUR PAPIER (refonte du 04/11/2026, Slayn : « trop panel UI, petit, je
-- veux juste ecrire ma missive et l'envoyer avec Entree, plus rapide, plus immersif »).
--
--  · Une lettre, pas un formulaire : la feuille de l'Academie (ARK_ACADEMY.Papier), la
--    signature a la main, le cachet de cire sur les missives non lues.
--  · Ecrire va vite : on ouvre (J) sur la page d'ecriture, on tape le nom (Entree prend le
--    premier correspondant), on ecrit, Entree scelle et envoie. Maj + Entree va a la ligne.
--    L'objet est facultatif : vide, il est tire des premiers mots.
--  · Repondre en un clic depuis une missive lue ; les correspondants recents sont proposes
--    meme hors ligne (la missive les attendra).
--  · Le brouillon survit a la fermeture de la fenetre.
--
-- Le protocole reseau ne change pas (Ark_MissiveSend / Delete / MarkRead / RequestInbox).
--
-- 05/11/2026 (Slayn) : l'heure etait fausse d'une heure (chaine MySQL en UTC, affichee
-- telle quelle) ; la date s'affiche a cote ; « Tout lire » et un filtre « Non lues ».

if CLIENT then

    -- ── Le corbeau ──────────────────────────────────────────────────────────────

    local Ark_CrowAnimations = {}
    hook.Add("Think", "Ark_CrowAnimThink", function()
        local ct = CurTime()

        for id, data in pairs(Ark_CrowAnimations) do
            local crow = data.crow
            local ply = data.target

            if not IsValid(crow) or not IsValid(ply) then
                if IsValid(crow) then crow:Remove() end
                Ark_CrowAnimations[id] = nil
                continue
            end

            if data.phase == 1 then
                local t = math.min((ct - data.start) / data.time, 1)
                local pos = LerpVector(t, data.startPos, data.arrivePos)
                crow:SetPos(pos)
                crow:SetAngles((data.arrivePos - pos):Angle())

                if t >= 1 then
                    data.phase = 2
                    data.start = ct
                end

            elseif data.phase == 2 then
                local t = ct - data.start
                if t <= data.circleTime then
                    local ang = t * 180
                    local pos = ply:GetPos()
                               + Vector(math.cos(math.rad(ang)) * data.radius,
                                        math.sin(math.rad(ang)) * data.radius,
                                        80)

                    crow:SetPos(pos)
                    crow:SetAngles((ply:GetPos() - pos):Angle())

                else
                    data.phase = 3
                    data.start = ct
                    data.phase3Start = crow:GetPos()
                    data.phase3End   = crow:GetPos() + Vector(0, 0, 600)
                end

            elseif data.phase == 3 then
                local t = math.min((ct - data.start) / data.leaveTime, 1)
                local pos = LerpVector(t, data.phase3Start, data.phase3End)
                crow:SetPos(pos)
                crow:SetAngles((data.phase3End - pos):Angle())

                if t >= 1 then
                    crow:Remove()
                    Ark_CrowAnimations[id] = nil
                end
            end
        end
    end)

    local function Ark_SpawnMissiveCrow(targetPly)
        local ply = targetPly
        if not IsValid(ply) then return end

        local crow = ClientsideModel("models/crow.mdl")
        if not IsValid(crow) then return end

        crow:SetNoDraw(false)
        crow:SetModelScale(1, 0)

        -- Le repli cherchait DEUX FOIS le meme nom, et le "or 0" ne pouvait
        -- pas s'appliquer : -1 est une valeur vraie en Lua. Il ne rattrapait rien.
        local seq = crow:LookupSequence("Fly01")
        if seq < 0 then seq = 0 end

        crow:ResetSequence(seq)
        crow:SetCycle(0)
        crow:SetPlaybackRate(1.2)

        local startPos = ply:GetPos() + ply:GetForward() * -500 + Vector(0,0,200)
        local arrivePos = ply:GetPos() + Vector(0,0,100)

        local id = "crow_" .. tostring(crow) .. "_" .. SysTime()

        Ark_CrowAnimations[id] = {
            crow = crow,
            target = ply,
            phase = 1,
            start = CurTime(),
            time = 2.0,
            startPos = startPos,
            arrivePos = arrivePos,
            circleTime = 3.0,
            radius = 100,
            leaveTime = 1.5
        }

        if ply == LocalPlayer() then
            surface.PlaySound("npc/crow/die2.wav")
        end
    end

    -- ── La charte ───────────────────────────────────────────────────────────────

    -- ark_missive se charge APRES ark_academy et AVANT ark_ui (ordre alphabetique) : on
    -- ne capture le papier et ARK_UI qu'au premier usage.
    local PAP, UI, S
    local function Charte()
        PAP = ARK_ACADEMY and ARK_ACADEMY.Papier
        UI  = ARK_UI
        S   = UI and UI.S
        return PAP and PAP.Charte and PAP.Charte() and S and true or false
    end

    local MAX_OBJET, MAX_TEXTE = 100, 2000   -- bornes du serveur (sv_missive_net.lua)

    local MissiveFrame
    local Donnees   = { recues = {}, envoyees = {} }
    -- Le brouillon vit HORS de la fenetre : fermer (J, Echap) ne perd rien de ce qu'on ecrivait.
    local Brouillon = { nom = "", cid = nil, objet = "", texte = "", anonyme = false }
    -- Le filtre survit lui aussi a la fermeture.
    local Filtre    = { nonLues = false }

    local function Notifier(msg, genre)
        if ARK_SendNotification then ARK_SendNotification("Missive", msg, genre or "info", 4) end
    end

    ARK_BIGNET.Receive("Ark_MissiveConnectedPlayers", function(list)
        LocalPlayer().Ark_ConnectedChars = list or {}
    end)

    local function RequestConnectedCharacters()
        net.Start("Ark_MissiveGetConnectedPlayers")
        net.SendToServer()
    end

    -- ── Les dates ───────────────────────────────────────────────────────────────

    -- Le serveur joint `sent_unix` (secondes UTC) : on l'affiche a l'heure du joueur.
    -- `sent_at` seul est une chaine MySQL en UTC ; lue telle quelle, chaque missive
    -- avait une heure de retard. Repli : la chaine, recalee de l'ecart local / UTC.
    local JOURS = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }
    local MOIS  = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août",
                    "septembre", "octobre", "novembre", "décembre" }

    local function Instant(m)
        local u = tonumber(m.sent_unix)
        if u and u > 0 then return u end
        if type(m.sent_at) ~= "string" then return nil end
        local y, mo, d, h, mi, s = m.sent_at:match("(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
        if not y then return nil end
        local ecart = os.time() - os.time(os.date("!*t"))
        return os.time({ year = tonumber(y), month = tonumber(mo), day = tonumber(d),
                         hour = tonumber(h), min = tonumber(mi), sec = tonumber(s) }) + ecart
    end

    --- Dans la liste : « 05/11 · 22h23 » (l'annee seulement si ce n'est pas la notre).
    local function DateCourte(m)
        local e = Instant(m)
        if not e then return "" end
        local jour = (os.date("%Y", e) == os.date("%Y")) and os.date("%d/%m", e) or os.date("%d/%m/%y", e)
        return jour .. " · " .. os.date("%Hh%M", e)
    end

    --- Sur la lettre : « Mercredi 5 novembre 2026, 22h23 ».
    local function DateLongue(m)
        local e = Instant(m)
        if not e then return "" end
        local t = os.date("*t", e)
        local jour = JOURS[t.wday] or ""
        jour = string.upper(string.sub(jour, 1, 1)) .. string.sub(jour, 2)
        return string.format("%s %d %s %d, %s", jour, t.day, MOIS[t.month] or "", t.year, os.date("%Hh%M", e))
    end

    -- ── Les correspondants ──────────────────────────────────────────────────────

    local function MonId()
        local d = LocalPlayer().Ark_CharacterData
        return d and tonumber(d.ark_char_id)
    end

    local function MonPrenomReel()
        local d = LocalPlayer().Ark_CharacterData
        local n = d and d.ark_firstname
        if not n or n == "" then n = LocalPlayer():GetNWString("CharacterName", LocalPlayer():Nick()) end
        return n
    end

    --- Le nom qui signe ce qu'on ecrit : celui qu'on porte sous un vol d'apparence
    --- (le serveur le joint aux vues), sinon le sien.
    local function MonPrenom()
        return Donnees.signature or MonPrenomReel()
    end

    --- Qui peut recevoir : les personnages connectes (ce serveur et les autres), puis ceux
    --- avec qui on a deja echange — hors ligne compris, la missive les attendra.
    local function Correspondants()
        local out, vus, moi = {}, {}, MonId()
        local function Ajouter(nom, cid)
            cid = tonumber(cid)
            nom = string.Trim(tostring(nom or ""))
            if not cid or cid <= 0 or cid == moi or vus[cid] or nom == "" then return end
            vus[cid] = true
            out[#out + 1] = { nom = nom, cid = cid }
        end
        for _, d in ipairs(LocalPlayer().Ark_ConnectedChars or {}) do Ajouter(d.name, d.charId) end
        for _, m in ipairs(Donnees.recues) do
            if tonumber(m.is_anon) ~= 1 then Ajouter(m.sender_firstname, m.ark_sender_id) end
        end
        for _, m in ipairs(Donnees.envoyees) do Ajouter(m.sender_firstname, m.ark_char_id) end
        return out
    end

    --- Le nom tape devient un personnage : choisi dans la liste, nom exact, ou un SEUL
    --- correspondant qui commence ainsi. Rien de devine au-dela.
    local function Resoudre(nom, cid)
        if cid then return cid end
        nom = string.lower(string.Trim(nom or ""))
        if nom == "" then return nil end
        local prefixe, n = nil, 0
        for _, c in ipairs(Correspondants()) do
            local l = string.lower(c.nom)
            if l == nom then return c.cid end
            if string.find(l, nom, 1, true) == 1 then prefixe, n = c.cid, n + 1 end
        end
        return n == 1 and prefixe or nil
    end

    --- Objet vide : les premiers mots de la lettre.
    local function ObjetAuto(texte)
        local mots = {}
        for mot in string.gmatch(texte, "%S+") do
            mots[#mots + 1] = mot
            if #mots >= 7 then break end
        end
        local o = table.concat(mots, " ")
        if utf8.len(o) and utf8.len(o) > 60 then
            o = string.sub(o, 1, utf8.offset(o, 58) - 1) .. "..."
        end
        return o
    end

    local function Envoyer()
        local texte = string.Trim(Brouillon.texte or "")
        if texte == "" then Notifier("La missive est vide.", "error") return false end
        local cid = Resoudre(Brouillon.nom, Brouillon.cid)
        if not cid then Notifier("Destinataire introuvable.", "error") return false end
        local objet = string.Trim(Brouillon.objet or "")
        if objet == "" then objet = ObjetAuto(texte) end

        net.Start("Ark_MissiveSend")
            net.WriteUInt(cid, 32)
            net.WriteString(string.sub(objet, 1, MAX_OBJET))
            net.WriteString(string.sub(texte, 1, MAX_TEXTE))
            net.WriteBool(Brouillon.anonyme == true)
        net.SendToServer()

        PAP.Son("cachet")
        -- l'anonymat retombe aussi : c'est un choix pose a chaque lettre
        Brouillon = { nom = "", cid = nil, objet = "", texte = "", anonyme = false }
        return true
    end

    --- Le pli du HUD suit les missives connues.
    local function MajHUD()
        if not ArkHUD then return end
        ArkHUD.HasMissive = false
        for _, m in ipairs(Donnees.recues) do
            if tonumber(m.is_read) == 0 then ArkHUD.HasMissive = true return end
        end
    end

    --- Tout ce qui attend, lu d'un coup : chez nous tout de suite, au serveur en une requete.
    local function ToutLire()
        local n = 0
        for _, m in ipairs(Donnees.recues) do
            if tonumber(m.is_read) == 0 then m.is_read = 1 n = n + 1 end
        end
        if n == 0 then return end
        net.Start("Ark_MissiveMarkAllRead")
        net.SendToServer()
        MajHUD()
    end

    -- ── La fenetre ──────────────────────────────────────────────────────────────

    local Ouvrir   -- declaree plus bas, appelee par les receveurs

    local function Construire()
        if not Charte() then return end
        if ARK_MENU and ARK_MENU:IsAnyOpen() and ARK_MENU.Current ~= MissiveFrame then return end
        if IsValid(MissiveFrame) then MissiveFrame:Remove() end

        RequestConnectedCharacters()

        local f = PAP.Fenetre({
            title  = "Missives",
            sub    = "Correspondance de " .. MonPrenomReel(),
            w      = 1240, h = 790,
            accent = PAP.ROUGE,
            dim    = 140,
        })
        if not IsValid(f) then return end
        MissiveFrame = f

        local quitter = f.OnRemove
        f.OnRemove = function(s)
            if quitter then quitter(s) end
            if MissiveFrame == s then MissiveFrame = nil end
        end

        if ARK_MENU and not ARK_MENU:Set(f) then
            f:Remove()
            return
        end

        local ongletActif = 1        -- 1 = recues, 2 = envoyees
        local selection              -- la missive ouverte a droite
        local Lister, PageLecture, PageEcriture

        -- ── Colonne de gauche : la correspondance ───────────────────────────────
        local gauche = vgui.Create("EditablePanel", f.Body)
        gauche:Dock(LEFT)
        gauche:SetWide(S(410))
        gauche:DockMargin(0, 0, S(UI.SP.lg), 0)

        local ecrire = PAP.Bouton(gauche, "ÉCRIRE UNE MISSIVE", {
            style = "primary", h = 54, color = PAP.ROUGE,
            onClick = function() selection = nil PageEcriture() Lister() end,
        })
        ecrire:Dock(TOP)
        ecrire:DockMargin(0, 0, 0, S(UI.SP.md))

        local onglets = PAP.Onglets(gauche, { "Reçues", "Envoyées" }, function(i)
            ongletActif = i
            PAP.Son("page")
            Lister()
        end)
        onglets:Dock(TOP)

        local recherche = PAP.Champ(gauche, "Chercher un nom, un mot...", {
            host = f, h = 42, onChange = function() Lister() end,
        })
        recherche:Dock(TOP)
        recherche:DockMargin(0, S(UI.SP.md), 0, S(UI.SP.sm))

        local compte = vgui.Create("DPanel", gauche)
        compte:Dock(TOP)
        compte:SetTall(S(32))
        compte.Texte = ""
        compte.Paint = function(s, w, h)
            PAP.Texte(s.Texte, PAP.F("Label"), S(4), h * 0.5, PAP.ENCRE_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        --- Une mention a la plume, cliquable, soulignee au survol. `Case` ~= nil : une case
        --- a cocher la precede.
        local function Mention(texte, infobulle, clic, case)
            local b = vgui.Create("DButton", compte)
            b:Dock(RIGHT)
            b:DockMargin(S(UI.SP.md), 0, S(4), 0)
            b:SetText("")
            b:SetTooltip(infobulle)
            b.Case = case
            surface.SetFont(PAP.F("Label"))
            b.TexteW = surface.GetTextSize(texte)
            b.Decal = (case ~= nil) and S(20) or 0
            b:SetWide(b.Decal + b.TexteW + S(2))
            b.Paint = function(s, w, h)
                local col = s:IsHovered() and PAP.ROUGE or PAP.ENCRE
                if s.Case ~= nil then
                    local c = S(14)
                    local y = math.floor((h - c) * 0.5)
                    surface.SetDrawColor(col)
                    surface.DrawOutlinedRect(0, y, c, c, math.max(1, S(2)))
                    if s.Case then surface.DrawRect(S(4), y + S(4), c - S(8), c - S(8)) end
                end
                PAP.Texte(texte, PAP.F("Label"), s.Decal, h * 0.5, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if s:IsHovered() then
                    surface.SetDrawColor(col)
                    surface.DrawRect(s.Decal, math.floor(h * 0.5) + S(9), s.TexteW, 1)
                end
            end
            b.DoClick = function(s) PAP.Son("page") clic(s) end
            return b
        end

        -- le premier docke a droite est le plus a droite
        local toutLire = Mention("Tout lire", "Marquer toutes les missives reçues comme lues.", function()
            ToutLire()
            Lister()
        end)
        local filtre = Mention("Non lues", "N'afficher que les missives pas encore lues.", function(s)
            Filtre.nonLues = not Filtre.nonLues
            s.Case = Filtre.nonLues
            Lister()
        end, Filtre.nonLues)

        local liste = PAP.Defilement(gauche)
        liste:Dock(FILL)

        -- ── Colonne de droite : la lettre ───────────────────────────────────────
        local droite = vgui.Create("EditablePanel", f.Body)
        droite:Dock(FILL)

        local function Feuille()
            droite:Clear()
            local fiche = PAP.Fiche(droite, {})
            fiche:Dock(FILL)
            fiche:DockPadding(S(38), S(28), S(38), S(24))
            return fiche
        end

        local function Barre(parent)
            local b = vgui.Create("EditablePanel", parent)
            b:Dock(BOTTOM)
            b:SetTall(S(52))
            b:DockMargin(0, S(UI.SP.md), 0, 0)
            return b
        end

        --- Une missive ouverte : qui, quand, l'objet, la lettre, la signature.
        PageLecture = function(m)
            local fiche = Feuille()
            local envoyee = (ongletActif == 2)
            local anonyme = tonumber(m.is_anon) == 1
            local autre = (anonyme and not envoyee) and "Anonyme"
                or (m.sender_firstname or ("#" .. tostring(envoyee and m.ark_char_id or m.ark_sender_id)))
            local quand = DateLongue(m)
            local objet = (m.subject and m.subject ~= "") and m.subject or "Sans objet"

            local tete = vgui.Create("DPanel", fiche)
            tete:Dock(TOP)
            tete:SetTall(S(84))
            tete.Paint = function(_, w, h)
                PAP.Texte(envoyee and "À" or "DE", PAP.F("Label"), 0, S(8), PAP.ENCRE_PALE)
                PAP.Texte(autre, PAP.F("Titre"), 0, S(20), PAP.ENCRE_FORT)
                PAP.Texte(quand, PAP.F("Petit"), w, S(10), PAP.ENCRE_PALE, TEXT_ALIGN_RIGHT)
                if anonyme and envoyee then
                    PAP.Texte("envoyée sans signature", PAP.F("Petit"), w, S(40), PAP.ROUGE, TEXT_ALIGN_RIGHT)
                end
            end

            local ligneObjet = vgui.Create("DPanel", fiche)
            ligneObjet:Dock(TOP)
            ligneObjet:SetTall(S(46))
            ligneObjet.Paint = function(_, w, h)
                PAP.Texte(objet, PAP.F("MainB"), 0, h * 0.5, PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                surface.SetDrawColor(PAP.C(PAP.ENCRE, 60))
                surface.DrawRect(0, h - 1, w, 1)
            end

            local barre = Barre(fiche)

            local suppr = PAP.Bouton(barre, "JETER AU FEU", { style = "danger", h = 52,
                onClick = function()
                    net.Start("Ark_MissiveDelete")
                        net.WriteUInt(m.msg_id, 32)
                    net.SendToServer()
                    selection = nil
                    PageEcriture()
                end })
            suppr:Dock(LEFT)
            suppr:SetWide(S(200))

            -- Repondre : au signataire d'une missive recue, ou au meme destinataire.
            local cible, nomCible
            if envoyee then cible, nomCible = tonumber(m.ark_char_id), m.sender_firstname
            elseif not anonyme then cible, nomCible = tonumber(m.ark_sender_id), m.sender_firstname end
            if cible and cible > 0 and nomCible then
                local rep = PAP.Bouton(barre, envoyee and "ÉCRIRE ENCORE" or "RÉPONDRE", {
                    style = "primary", h = 52, color = PAP.ROUGE,
                    onClick = function()
                        Brouillon.nom, Brouillon.cid = nomCible, cible
                        if Brouillon.objet == "" and not envoyee and m.subject and m.subject ~= "" then
                            local o = m.subject
                            if not string.find(o, "^Re ?:") then o = "Re : " .. o end
                            Brouillon.objet = string.sub(o, 1, MAX_OBJET)
                        end
                        selection = nil
                        PageEcriture(true)
                        Lister()
                    end })
                rep:Dock(RIGHT)
                rep:SetWide(S(240))
            end

            local defil = PAP.Defilement(fiche)
            defil:Dock(FILL)
            defil:DockMargin(0, S(UI.SP.md), 0, 0)

            local corps = vgui.Create("DLabel", defil)
            corps:Dock(TOP)
            corps:DockMargin(0, 0, S(14), 0)
            corps:SetWrap(true)
            corps:SetAutoStretchVertical(true)
            corps:SetFont(PAP.F("Main"))
            corps:SetTextColor(PAP.ENCRE)
            corps:SetText(tostring(m.message or ""))

            local signe = vgui.Create("DPanel", defil)
            signe:Dock(TOP)
            signe:SetTall(S(64))
            signe:DockMargin(0, S(UI.SP.md), S(14), 0)
            signe.Paint = function(_, w, h)
                local nom = envoyee and (anonyme and "" or (m.signe_nom or MonPrenomReel())) or (anonyme and "" or autre)
                if nom == "" then return end
                PAP.Texte("— " .. nom, PAP.F("Signature"), w, h * 0.5, PAP.ENCRE_FORT,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            -- recue et pas encore lue : on la marque, chez nous et au serveur
            if not envoyee and tonumber(m.is_read) == 0 then
                m.is_read = 1
                net.Start("Ark_MissiveMarkRead")
                    net.WriteUInt(m.msg_id, 32)
                net.SendToServer()
                MajHUD()
            end
        end

        --- La page d'ecriture. `versCorps` : le destinataire est connu, la plume va droit
        --- a la lettre.
        PageEcriture = function(versCorps)
            local fiche = Feuille()

            local tete = vgui.Create("DPanel", fiche)
            tete:Dock(TOP)
            tete:SetTall(S(70))
            tete.Paint = function(_, w, h)
                PAP.Texte("Nouvelle missive", PAP.F("Titre"), 0, 0, PAP.ENCRE_FORT)
                PAP.Texte("Entrée : sceller et envoyer   ·   Maj + Entrée : à la ligne",
                    PAP.F("Petit"), w, S(22), PAP.ENCRE_PALE, TEXT_ALIGN_RIGHT)
            end

            local corps   -- la lettre, creee plus bas ; le nom et l'objet y renvoient

            local function Ligne(libelle)
                local l = vgui.Create("EditablePanel", fiche)
                l:Dock(TOP)
                l:SetTall(S(46))
                l:DockMargin(0, 0, 0, S(UI.SP.sm))
                local etiq = vgui.Create("DPanel", l)
                etiq:Dock(LEFT)
                etiq:SetWide(S(96))
                etiq.Paint = function(_, w, h)
                    PAP.Texte(libelle, PAP.F("MainB"), 0, h * 0.5, PAP.ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                return l
            end

            -- À : le destinataire
            local ligneA = Ligne("À")
            local choix = PAP.Choisir(ligneA, Correspondants(), {
                host = f, h = 46, placeholder = "Nom du destinataire",
                onSelect = function(nom, cid)
                    Brouillon.nom, Brouillon.cid = nom, cid
                    if IsValid(corps) then corps:RequestFocus() end
                end,
            })
            choix:Dock(FILL)
            if Brouillon.nom ~= "" then
                choix.Champ:SetValue(Brouillon.nom)
                choix.Nom, choix.Cid = Brouillon.nom, Brouillon.cid
            end
            local surFrappe = choix.Champ.OnTextChanged
            choix.Champ.OnTextChanged = function(self)
                if surFrappe then surFrappe(self) end
                Brouillon.nom, Brouillon.cid = self:GetValue() or "", choix.Cid
            end
            -- Entree : le premier correspondant qui commence ainsi, puis la lettre
            choix.Champ.OnEnter = function(self)
                if not choix.Cid then
                    local tape = string.lower(string.Trim(self:GetValue() or ""))
                    for _, c in ipairs(Correspondants()) do
                        if tape ~= "" and string.find(string.lower(c.nom), tape, 1, true) then
                            choix.Nom, choix.Cid = c.nom, c.cid
                            -- SetValue ne fait rien sur un champ qui a le focus
                            PAP.EcrireChamp(self, c.nom)
                            Brouillon.nom, Brouillon.cid = c.nom, c.cid
                            break
                        end
                    end
                end
                if IsValid(corps) then corps:RequestFocus() end
            end

            -- Objet : facultatif
            local ligneObjet = Ligne("Objet")
            local objet = PAP.Champ(ligneObjet, "Facultatif : sinon, les premiers mots", { host = f, h = 46 })
            objet:Dock(FILL)
            objet:SetValue(Brouillon.objet or "")
            objet.OnTextChanged = function(self)
                local v = self:GetValue() or ""
                if #v > MAX_OBJET then v = string.sub(v, 1, MAX_OBJET) PAP.EcrireChamp(self, v) end
                Brouillon.objet = v
            end
            objet.OnEnter = function() if IsValid(corps) then corps:RequestFocus() end end

            -- La barre du bas : la signature, l'envoi
            local barre = Barre(fiche)

            local signer
            signer = PAP.Bouton(barre, "", { style = "ghost", h = 52,
                onClick = function()
                    Brouillon.anonyme = not Brouillon.anonyme
                end })
            signer:Dock(LEFT)
            signer:SetWide(S(300))
            signer:SetTooltip("Sans signature, la missive arrive anonyme. Le staff sait toujours qui l'a envoyée.")
            signer.Think = function(self)
                self.Label = Brouillon.anonyme and "SANS SIGNATURE" or "SIGNÉE DE MON NOM"
            end

            local sceller = PAP.Bouton(barre, "SCELLER ET ENVOYER", { style = "primary", h = 52, color = PAP.ROUGE,
                onClick = function()
                    if Envoyer() then PageEcriture() end
                end })
            sceller:Dock(RIGHT)
            sceller:SetWide(S(300))

            -- La signature, au bas de la lettre
            local signe = vgui.Create("DPanel", fiche)
            signe:Dock(BOTTOM)
            signe:SetTall(S(50))
            signe.Paint = function(_, w, h)
                if Brouillon.anonyme then
                    PAP.Texte("(sans signature)", PAP.F("Petit"), w, h * 0.5, PAP.ENCRE_MORTE,
                        TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                else
                    PAP.Texte("— " .. MonPrenom(), PAP.F("Signature"), w, h * 0.5, PAP.ENCRE_FORT,
                        TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end

            -- La lettre
            corps = vgui.Create("DTextEntry", fiche)
            corps:Dock(FILL)
            corps:DockMargin(0, S(UI.SP.md), 0, 0)
            corps:SetMultiline(true)
            corps:SetFont(PAP.F("Manuscrit"))
            corps:SetTextColor(PAP.ENCRE)
            corps:SetCursorColor(PAP.ENCRE_FORT)
            corps:SetHighlightColor(PAP.C(PAP.BLEU, 90))
            corps:SetDrawBackground(false)
            corps:SetValue(Brouillon.texte or "")
            corps:SetVerticalScrollbarEnabled(true)
            corps.Paint = function(self, w, h)
                -- la marge rouge du papier, et un voile d'encre a peine visible
                surface.SetDrawColor(PAP.C(PAP.OMBRE, self:HasFocus() and 14 or 8))
                surface.DrawRect(0, 0, w, h)
                surface.SetDrawColor(PAP.MARGE)
                surface.DrawRect(S(2), 0, S(2), h)
                if (self:GetValue() or "") == "" and not self:HasFocus() then
                    PAP.Texte("Écrivez votre missive ici...", PAP.F("Manuscrit"), S(14), S(6), PAP.ENCRE_MORTE)
                end
                self:DrawTextEntryText(PAP.ENCRE, PAP.C(PAP.BLEU, 90), PAP.ENCRE_FORT)
                local n = utf8.len(self:GetValue() or "") or 0
                if n > MAX_TEXTE * 0.8 then
                    PAP.Texte(n .. " / " .. MAX_TEXTE, PAP.F("Label"), w - S(8), h - S(6),
                        n >= MAX_TEXTE and PAP.ROUGE or PAP.ENCRE_PALE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                end
            end
            corps:SetTextInset(S(14), S(6))
            corps.OnChange = function(self)
                local v = self:GetValue() or ""
                if #v > MAX_TEXTE then v = string.sub(v, 1, MAX_TEXTE) PAP.EcrireChamp(self, v) end
                Brouillon.texte = v
            end
            -- Le clavier ne revient a la lettre que pendant qu'on ecrit (charte ARK_UI) :
            -- hors du champ, le joueur garde son jeu, sa voix et ses touches.
            corps.OnGetFocus = function() if IsValid(f) then f:SetKeyboardInputEnabled(true) end end
            corps.OnLoseFocus = function() if IsValid(f) then f:SetKeyboardInputEnabled(false) end end
            -- ENTREE SCELLE ET ENVOIE. Maj + Entree garde le retour a la ligne.
            corps.OnKeyCodeTyped = function(self, code)
                if code == KEY_ENTER or code == KEY_PAD_ENTER then
                    if input.IsShiftDown() then return end
                    Brouillon.texte = self:GetValue() or ""
                    if Envoyer() then PageEcriture() end
                    return true
                end
            end

            -- La plume va la ou il reste a ecrire.
            timer.Simple(0, function()
                if not IsValid(corps) then return end
                if versCorps or Brouillon.cid or Brouillon.nom ~= "" then
                    corps:RequestFocus()
                    corps:SetCaretPos(#(corps:GetValue() or ""))
                elseif IsValid(choix) and IsValid(choix.Champ) then
                    choix.Champ:RequestFocus()
                end
            end)
        end

        -- ── La liste ────────────────────────────────────────────────────────────
        local function Ligne(m, envoyee)
            local anonyme = tonumber(m.is_anon) == 1
            local nom = (anonyme and not envoyee) and "Anonyme"
                or (m.sender_firstname or ("#" .. tostring(envoyee and m.ark_char_id or m.ark_sender_id)))
            if envoyee then nom = "À " .. nom end
            local objet = (m.subject and m.subject ~= "") and m.subject or "Sans objet"
            local quand = DateCourte(m)

            local r = vgui.Create("DButton", liste)
            r:Dock(TOP)
            r:SetTall(S(80))
            r:DockMargin(0, 0, S(10), S(4))
            r:SetText("")
            r.PerformLayout = function(s, w)
                surface.SetFont(PAP.F("Label"))
                local qw = surface.GetTextSize(quand)
                s.NomC   = PAP.Clip(nom, PAP.F("MainB"), w - S(42) - qw)
                s.ObjetC = PAP.Clip(objet, PAP.F("Petit"), w - S(64))
            end
            r.Paint = function(s, w, h)
                local nonLue = not envoyee and tonumber(m.is_read) == 0
                local choisie = (selection == m)
                if choisie or s:IsHovered() then
                    surface.SetDrawColor(PAP.C(PAP.OMBRE, choisie and 34 or 16))
                    surface.DrawRect(0, 0, w, h)
                end
                if choisie then
                    surface.SetDrawColor(PAP.ROUGE)
                    surface.DrawRect(0, 0, S(3), h)
                end
                PAP.Texte(s.NomC or nom, PAP.F("MainB"), S(16), S(10), nonLue and PAP.ROUGE or PAP.ENCRE_FORT)
                PAP.Texte(quand, PAP.F("Label"), w - S(14), S(16), PAP.ENCRE_PALE, TEXT_ALIGN_RIGHT)
                PAP.Texte(s.ObjetC or objet, PAP.F("Petit"), S(16), S(46), PAP.ENCRE_PALE)
                -- une missive pas encore ouverte porte toujours son cachet
                if nonLue then PAP.Cachet(w - S(26), h - S(24), S(13), PAP.ROUGE, 12) end
                surface.SetDrawColor(PAP.LIGNE)
                surface.DrawRect(S(8), h - 1, w - S(16), 1)
            end
            r.DoClick = function()
                selection = m
                PAP.Son("page")
                PageLecture(m)
            end
            return r
        end

        Lister = function()
            if not IsValid(liste) then return end
            liste:Clear()

            local envoyee = (ongletActif == 2)
            local source = envoyee and Donnees.envoyees or Donnees.recues
            local q = string.lower(string.Trim(IsValid(recherche) and recherche:GetValue() or ""))

            local nonLues = 0
            for _, m in ipairs(Donnees.recues) do
                if tonumber(m.is_read) == 0 then nonLues = nonLues + 1 end
            end

            -- « Non lues » : la missive qu'on vient d'ouvrir reste affichee jusqu'au prochain tri
            local seulNonLues = Filtre.nonLues and not envoyee
            local n = 0
            for _, m in ipairs(source) do
                local garde = q == "" or string.find(string.lower(table.concat({
                    tostring(m.sender_firstname or ""), tostring(m.subject or ""), tostring(m.message or "") }, " ")),
                    q, 1, true) ~= nil
                if garde and seulNonLues and tonumber(m.is_read) ~= 0 and m ~= selection then garde = false end
                if garde then
                    Ligne(m, envoyee)
                    n = n + 1
                end
            end

            if envoyee then
                compte.Texte = n .. " missive" .. (n > 1 and "s" or "") .. " envoyée" .. (n > 1 and "s" or "")
            else
                compte.Texte = (nonLues > 0) and (nonLues .. " non lue" .. (nonLues > 1 and "s" or "")) or "Tout est lu"
            end

            if IsValid(toutLire) then toutLire:SetVisible(not envoyee and nonLues > 0) end
            if IsValid(filtre) then filtre:SetVisible(not envoyee) end
            compte:InvalidateLayout()

            if n == 0 then
                if q == "" and seulNonLues then
                    PAP.Vide(liste, "Tout est lu", "Aucune missive n'attend.")
                else
                    PAP.Vide(liste, q ~= "" and "Rien trouvé" or "Aucune missive",
                        q ~= "" and "Essayez un autre mot." or (envoyee and "Vos lettres apparaîtront ici." or "Le corbeau n'est pas encore passé."))
                end
            end
        end

        -- Donnees neuves (envoi, suppression, corbeau) sans refaire la fenetre : la page
        -- ouverte et la saisie restent sous les doigts.
        function f:MajDonnees()
            if selection then
                local liste2 = (ongletActif == 2) and Donnees.envoyees or Donnees.recues
                local encore = false
                for _, m in ipairs(liste2) do
                    if m.msg_id == selection.msg_id then selection = m encore = true break end
                end
                if not encore then selection = nil end
            end
            Lister()
        end

        -- A l'ouverture : la premiere missive non lue, sinon la page d'ecriture.
        Lister()
        local premiere
        for _, m in ipairs(Donnees.recues) do
            if tonumber(m.is_read) == 0 then premiere = m break end
        end
        if premiere then
            selection = premiere
            PageLecture(premiere)
            Lister()
        else
            PageEcriture()
        end
    end

    Ouvrir = function(payload)
        -- Le serveur envoie { inbox = ..., sent = ... } ; une simple liste reste acceptee.
        payload = payload or {}
        Donnees.signature = payload.signature
        if payload.inbox or payload.sent then
            Donnees.recues, Donnees.envoyees = payload.inbox or {}, payload.sent or {}
        else
            Donnees.recues, Donnees.envoyees = payload, {}
        end

        if IsValid(MissiveFrame) and MissiveFrame.MajDonnees then
            MissiveFrame:MajDonnees()
            return
        end
        Construire()
    end

    -- ── Reseau ──────────────────────────────────────────────────────────────────

    ARK_BIGNET.Receive("Ark_MissiveInbox", function(msgs)
        local recues = (msgs and (msgs.inbox or (not msgs.sent and msgs))) or {}
        if ArkHUD then
            ArkHUD.HasMissive = false
            for _, m in ipairs(recues) do
                if tonumber(m.is_read) == 0 then ArkHUD.HasMissive = true break end
            end
        end
        Ouvrir(msgs or {})
    end)

    net.Receive("Ark_MissiveNew", function()
        local msgId         = net.ReadUInt(32)
        local senderCharId  = net.ReadUInt(32)
        local subject       = net.ReadString()
        local targetPly     = net.ReadEntity()

        if ArkHUD and targetPly == LocalPlayer() then ArkHUD.HasMissive = true end
        if IsValid(targetPly) then
            Ark_SpawnMissiveCrow(targetPly)
        elseif IsValid(LocalPlayer()) then
            Ark_SpawnMissiveCrow(LocalPlayer())
        end

        if targetPly == LocalPlayer() and IsValid(MissiveFrame) then
            net.Start("Ark_MissiveRequestInbox")
            net.SendToServer()
        end
    end)

    concommand.Add("ark_open_missive", function()
        if IsValid(MissiveFrame) then
            if ARK_MENU then ARK_MENU:Close() else MissiveFrame:Close() end
        else
            net.Start("Ark_MissiveRequestInbox")
            net.SendToServer()
        end
    end)
end

