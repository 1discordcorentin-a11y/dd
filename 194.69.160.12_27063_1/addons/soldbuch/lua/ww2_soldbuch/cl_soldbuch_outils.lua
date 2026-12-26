-- oink.industries
-- lua source: addons/soldbuch/lua/ww2_soldbuch/cl_soldbuch_outils.lua
--[[ WW2 SOLDBUCH — cl_soldbuch_outils.lua (CLIENT) : formations (évaluations, fiches de grade), signatures et tampons,
     décorations (gestion staff, attribution), feuilles d'action (note, avertissement, ordre, condamnation,
     rétrogradation, dossier médical, tampon), panneau staff, personnages admin et tableau de bord administrateur.
     Sorti de cl_soldbuch.lua le 08/11 : GMod refuse d'envoyer un fichier Lua client de plus de 64 Ko compressés
     (« Refusing to send autorefreshed Lua file … its too large »). Les aides locales de cl_soldbuch.lua arrivent par
     WW2_SB._Partage. Chargé APRÈS cl_soldbuch.lua (loader).

     Refait le 10/11 avec LimuleLib v3 (outils communs : cl_soldbuch_ui.lua, table K) :
       - les FEUILLES (rapports, notes, ordres, évaluations, dossier médical…) restent du papier écrit à l'encre,
         dans un cadre de la lib ; leurs champs sont des LimuleUIEntry, leurs boutons des LimuleUIButton, leurs
         cases à cocher des LimuleUIToggle, leurs listes des LimuleUIScroll ;
       - les OUTILS de gestion (tableau de bord, panneau staff, personnages, délégations, registre, choix d'un
         tampon, tracé de la signature) sont des fenêtres de la lib, sans papier : cartes du thème, UI.Font, UI.Colors ;
       - Derma_StringRequest -> UI.Prompt, DermaMenu -> fenêtre de choix, chat.AddText -> Limule.Notify.
     Code mort retiré : WW2_SB.OpenFitnessDialog (jamais appelée, remplacée par le dossier médical), la case
     « formation de grade » du tableau de bord (DashGrade, absente de la liste des cases) et sa fenêtre
     WW2_SB.OpenGradeFormateurAssign. ]]

WW2_SB = WW2_SB or {}
local H = WW2_SB._Partage
local R, U, F, PAPER_ACCENT, ADMIN_ACCENT, PaperPopup, PaperEntry, PaperButton, PaperLabel, DocHeading, DocText = H.R, H.U, H.F, H.PAPER_ACCENT, H.ADMIN_ACCENT, H.PaperPopup, H.PaperEntry, H.PaperButton, H.PaperLabel, H.DocHeading, H.DocText
local K = WW2_SB.K
local ENCRES = K.P   -- encres fixes du papier (les mêmes objets à chaque dessin)

local EvalShowTab, EvalRebuildBar, EvalCloseTab, EvalBuildTabContent, EvalBuildGradeTab, EvalGetFrame, EvalAddTab

EvalShowTab = function(frame, tab)
    if not IsValid(frame) then return end
    for _, t in ipairs(frame.sbTabs) do if IsValid(t.pane) then t.pane:SetVisible(t == tab) end end
    frame.sbActive = tab
end

-- Onglets de la fenêtre d'évaluation : un LimuleUIButton par soldat, à l'encre sur le papier (l'onglet ouvert est
-- plein, les autres discrets), suivi d'un bouton icône qui ferme l'onglet. Une fiche de grade porte une icône.
EvalRebuildBar = function(frame)
    local bar = frame.sbTabBar; if not IsValid(bar) then return end
    bar:Clear()
    local UI = K.UIv3(); if not UI then return end
    for _, tab in ipairs(frame.sbTabs) do
        local b = K.BoutonPapier(UI, bar, tab.name)
        if tab.kind == "grade" then b:SetIcon("graduation-cap") end
        b.pale = (frame.sbActive ~= tab)
        b:Dock(LEFT); b:DockMargin(0, 0, 0, 0)
        b.DoClick = function() EvalShowTab(frame, tab); EvalRebuildBar(frame) end
        local x = K.Croix(UI, bar, "x", "Fermer cet onglet", ENCRES.encrePale, ENCRES.rouge)
        x:Dock(LEFT); x:DockMargin(0, 2, 8, 2); x:SetWide(22)
        x.DoClick = function() EvalCloseTab(frame, tab) end
    end
end

EvalCloseTab = function(frame, tab)
    if not IsValid(frame) then return end
    for i = #frame.sbTabs, 1, -1 do if frame.sbTabs[i] == tab then table.remove(frame.sbTabs, i) end end
    if IsValid(tab.pane) then tab.pane:Remove() end
    if #frame.sbTabs == 0 then frame.Fermer(); return end
    if frame.sbActive == tab then EvalShowTab(frame, frame.sbTabs[#frame.sbTabs]) end
    EvalRebuildBar(frame)
end

EvalBuildTabContent = function(frame, tab)
    if tab.kind == "grade" then return EvalBuildGradeTab(frame, tab) end
    local pane, spec, target, wire = tab.pane, tab.spec, tab.target, tab.wire
    local hdr = vgui.Create("Panel", pane); hdr:Dock(TOP); hdr:SetTall(32); hdr:DockMargin(0, 0, 0, 4)
    hdr.Paint = function(self, w, h)
        draw.SimpleText(target:Nick() .. "  —  " .. spec.name, F.Body, 2, 1, U.Ink())
        draw.SimpleText(spec.sub or "", F.Tiny, 2, 18, U.InkSoft())
    end
    local submit = PaperButton(pane, "Enregistrer l'évaluation", "send"); submit:Dock(BOTTOM); submit:DockMargin(0, 4, 0, 0); submit:SetTall(38)
    local res = vgui.Create("Panel", pane); res:Dock(BOTTOM); res:SetTall(38); res:DockMargin(0, 4, 0, 0)
    local scroll = K.Defile(pane); scroll:Dock(FILL)
    local grid = {}
    for i, c in ipairs(spec.criteria) do
        local isScore = (c.kind == "score")
        local row = vgui.Create("Panel", scroll); row:Dock(TOP); row:DockMargin(0, 0, 4, 8); row:SetTall(58)
        row.Paint = function(self, w, h)
            surface.SetDrawColor(0, 0, 0, 10); surface.DrawRect(0, 0, w, h)
            surface.SetDrawColor(PAPER_ACCENT.r, PAPER_ACCENT.g, PAPER_ACCENT.b, 120); surface.DrawRect(0, 0, 3, h)
            local wl = R.Wrap(c.label, F.Small, w - 124)
            draw.SimpleText((wl[1] or c.label) .. ((#wl > 1) and "…" or ""), F.Small, 10, 8, U.Ink(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(isScore and "/5" or "règle", F.Tiny, w - 66, 10, U.InkFaint(), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
        local slot = {}
        if isScore then
            local e = PaperEntry(row); e:SetSize(50, 24); e:SetNumeric(true); e:SetText("0"); slot.score = e
        else
            -- 10/11 : interrupteur de la lib (avant : une case dessinée à la main)
            local cb = vgui.Create("LimuleUIToggle", row)
            slot.checkBtn = cb; slot.checkFn = function() return cb:GetValue() end
            slot.setCheck = function(v) cb:SetValue(v == true, true) end   -- [C54] pour la reprise d'évaluation
        end
        local com = PaperEntry(row); com:SetPlaceholderText("Commentaire (facultatif)"); slot.comment = com
        row.PerformLayout = function(self, w, h)
            if slot.score then slot.score:SetPos(w - 58, 6) end
            if slot.checkBtn then slot.checkBtn:SetPos(w - slot.checkBtn:GetWide() - 8, 6) end
            com:SetPos(10, 32); com:SetSize(w - 20, 22)
        end
        grid[i] = slot
    end
    local apl = vgui.Create("Panel", scroll); apl:Dock(TOP); apl:SetTall(20); apl:DockMargin(0, 4, 0, 2)
    apl.Paint = function(self, w, h)
        draw.SimpleText("APPRÉCIATION GÉNÉRALE", F.Label, 2, 2, U.InkSoft())
        surface.SetDrawColor(PAPER_ACCENT.r, PAPER_ACCENT.g, PAPER_ACCENT.b, 170); surface.DrawRect(0, 16, 16, 1)
    end
    local ap = PaperEntry(scroll, true); ap:Dock(TOP); ap:SetTall(80); ap:DockMargin(0, 0, 4, 4)
    ap:SetPlaceholderText("Appréciation générale du formateur…")

    -- [C54] Reprise : on récupère la dernière fiche portée au livret pour cette spécialité, au lieu
    -- de tout resaisir. Elle n'écrase rien — la validation ajoutera un nouvel acte à la suite.
    -- [C55] Bouton de rapport Discord, rempli par le jeu (identité RP, grade, unité, résultat).
    local ident = {}
    local copyB = PaperButton(scroll, "Copier le rapport pour Discord", "admin")
    copyB:Dock(TOP); copyB:SetTall(28); copyB:DockMargin(0, 4, 4, 4)
    copyB.DoClick = function()
        local sc, ck = {}, {}
        for i, slot in pairs(grid) do
            if slot.score then sc[i] = tonumber(slot.score:GetValue()) or 0 elseif slot.checkFn then ck[i] = slot.checkFn() end
        end
        local avg, _, ok = WW2_SB.FormationResult(spec, sc, ck)
        WW2_SB.CopyDiscordReport(WW2_SB.BuildDiscordReport("Formation de spécialité", spec.name, ident, {},
            { moyenne = avg, statut = ok and "VALIDÉE" or "REFUSÉE", appreciation = ap:GetValue() }))
    end

    if WW2_SB.RequestPrefill then
        WW2_SB.RequestPrefill(target, wire, false, function(id, prev)
            if not IsValid(scroll) then return end
            ident = id or {}
            if not prev then return end   -- première formation : identité seule, rien à pré-remplir
            WW2_SB.ApplyPrefill(prev, grid, ap)
            WW2_SB.PrefillBanner(scroll, prev, function()
                for _, slot in pairs(grid) do
                    if slot.score and IsValid(slot.score) then slot.score:SetText("0") end
                    if slot.setCheck then slot.setCheck(false) end
                    if slot.comment and IsValid(slot.comment) then slot.comment:SetText("") end
                end
                if IsValid(ap) then ap:SetText("") end
            end)
        end)
    end

    res.Paint = function(self, w, h)
        local scores, checks = {}, {}
        for i, slot in pairs(grid) do
            if slot.score then scores[i] = tonumber(slot.score:GetValue()) or 0 elseif slot.checkFn then checks[i] = slot.checkFn() end
        end
        -- [C51] On NOMME les règles manquantes. « règles incomplètes » n'apprenait rien au formateur :
        -- il voyait 4/5 et un refus, et concluait à un bug de calcul.
        local avg, allChecked, validated, missing = WW2_SB.FormationResult(spec, scores, checks)
        local col = validated and U.Success() or U.Danger()
        surface.SetDrawColor(0, 0, 0, 16); surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(col.r, col.g, col.b, 170); surface.DrawRect(0, 0, 4, h)
        draw.SimpleText(("Moyenne %.1f / 5  ·  seuil %.1f"):format(avg, WW2_SB.FORMATION_PASS), F.Body, 12, 6, U.Ink())
        -- [C65] Seule la moyenne décide désormais. Une règle non cochée ne refuse plus : elle
        -- s'affiche en RAPPEL, y compris sur une évaluation validée — le formateur voit ce qu'il a
        -- oublié sans être bloqué.
        local why = ""
        if not validated then
            why = (" · moyenne sous le seuil de %.1f"):format(WW2_SB.FORMATION_PASS)
        elseif not allChecked then
            why = " · rappel, règle non cochée : " .. table.concat(missing, ", ")
            if #why > 78 then
                -- Recule jusqu'à une frontière de caractère : `string.sub` compte en OCTETS et les
                -- libellés sont accentués — couper au milieu d'un « é » afficherait un carré vide.
                local n = 75
                while n > 1 and bit.band(string.byte(why, n + 1) or 0, 0xC0) == 0x80 do n = n - 1 end
                why = string.sub(why, 1, n) .. "…"
            end
        end
        draw.SimpleText((validated and "→ VALIDÉE" or "→ NON VALIDÉE") .. why, F.Small, 12, 24, col)
    end
    submit.DoClick = function()
        net.Start("WW2_Formation_Validate"); net.WriteEntity(target); net.WriteUInt(wire, 6)
        for i, c in ipairs(spec.criteria) do
            if c.kind == "score" then net.WriteUInt(math.Clamp(tonumber(grid[i].score:GetValue()) or 0, 0, 5), 3)
            else net.WriteBool(grid[i].checkFn()) end
            net.WriteString(grid[i].comment:GetValue() or "")
        end
        net.WriteString(ap:GetValue() or "")
        net.SendToServer()
        EvalCloseTab(frame, tab)
    end
end

EvalGetFrame = function(target)
    local frame = WW2_SB._evalFrame
    if not (IsValid(frame) and not frame.ferme) then
        local fen = PaperPopup(620, 720, "Évaluations de formation", "Un onglet par soldat · clic droit = fermer la fenêtre", nil, "clipboard-text")
        if not fen then return nil end   -- sans LimuleLib v3 : rien ne s'ouvre
        frame = fen
        WW2_SB.MakeActionForm(fen, target)
        frame.sbTabs = {}
        -- [C60] 520x648 -> 620x720 : la grille (criteres + commentaires + appreciation + bandeau de
        -- reprise + bouton Discord) etait a l etroit, au point que le bouton « grille vierge »
        -- sortait du cadre.
        frame.sbTabBar = vgui.Create("Panel", fen.contenu); frame.sbTabBar:SetPos(16, 76); frame.sbTabBar:SetSize(588, 30)
        frame.sbBody = vgui.Create("Panel", fen.contenu); frame.sbBody:SetPos(16, 112); frame.sbBody:SetSize(588, 592)
        WW2_SB._evalFrame = frame
        local baseRem = frame.OnRemove
        frame.OnRemove = function(self) if baseRem then baseRem(self) end; if WW2_SB._evalFrame == self then WW2_SB._evalFrame = nil end end
    end
    -- [revue] cadre d'éval = SINGLETON à onglets (un onglet par effectif), commun au radial ET au soldbuch.
    -- On le remonte au premier plan à chaque appel pour qu'il ne reste pas caché derrière le livret ouvert.
    if IsValid(frame) then frame:MoveToFront(); frame:MakePopup() end
    return frame
end
EvalAddTab = function(frame, tab)
    tab.pane = vgui.Create("Panel", frame.sbBody); tab.pane:Dock(FILL); tab.pane.Paint = function() end; tab.pane:SetVisible(false)
    frame.sbTabs[#frame.sbTabs + 1] = tab
    EvalBuildTabContent(frame, tab)
    EvalShowTab(frame, tab)
    EvalRebuildBar(frame)
end

function WW2_SB.OpenFormationGrid(target, spec, wire)   -- onglet SPÉCIALITÉ (grille)
    if not (IsValid(target) and spec) then return end
    local frame = EvalGetFrame(target)
    if not frame then return end
    for _, t in ipairs(frame.sbTabs) do
        if t.kind == "spec" and t.target == target and t.spec == spec then EvalShowTab(frame, t); EvalRebuildBar(frame); return end
    end
    EvalAddTab(frame, { kind = "spec", target = target, spec = spec, wire = wire, name = string.sub(target:Nick(), 1, 14) })
end

function WW2_SB.OpenGradeFiche(target, spec, wire)   -- onglet GRADE (fiche étapes + notation globale)
    if not (IsValid(target) and spec) then return end
    local frame = EvalGetFrame(target)
    if not frame then return end
    for _, t in ipairs(frame.sbTabs) do
        if t.kind == "grade" and t.target == target and t.spec == spec then EvalShowTab(frame, t); EvalRebuildBar(frame); return end
    end
    EvalAddTab(frame, { kind = "grade", target = target, spec = spec, wire = wire, name = string.sub(target:Nick(), 1, 12) })
end

-- Fiche de GRADE : par étape une coche (+ note /5 si `scored`) + un commentaire ; puis notation globale /5 ; appréciation.
EvalBuildGradeTab = function(frame, tab)
    local pane, spec, target, wire = tab.pane, tab.spec, tab.target, tab.wire
    local W, H = 488, 520   -- le pane remplit le sbBody (taille fixe)
    local subs, cur, show = {}, 1, nil   -- sous-pages (guide + fiche), forward-decl de show
    -- en-tête + bouton de saut guide<->fiche
    local hdr = vgui.Create("Panel", pane); hdr:SetPos(0, 0); hdr:SetSize(W, 26)
    hdr.Paint = function(self, w, h)
        draw.SimpleText(target:Nick() .. "  —  " .. spec.grade, F.Body, 2, 1, U.Ink())
        draw.SimpleText((spec.sub or "") .. (spec.auto and "  ·  auto-promotion" or ""), F.Tiny, 2, 18, U.InkSoft())
    end
    -- bouton de saut guide <-> fiche (son libellé suit la page affichée, voir show)
    local jump = PaperButton(pane, "Aller à la fiche", "admin", "caret-right", true); jump:SetPos(W - 180, 0); jump:SetSize(180, 26)
    jump.DoClick = function() show((subs[cur] and subs[cur].kind == "fiche") and 1 or #subs) end
    -- corps paginé + navigation bas
    local body = vgui.Create("Panel", pane); body:SetPos(0, 30); body:SetSize(W, H - 30 - 30); body.Paint = function() end
    local function newSub()
        local p = vgui.Create("Panel", body); p:Dock(FILL); p.Paint = function() end; p:SetVisible(false)
        return p
    end
    local prev  = PaperButton(pane, "Précédent", nil, "caret-left"); prev:SetPos(0, H - 26); prev:SetSize(130, 26)
    local nextb = PaperButton(pane, "Suivant", nil, "caret-right", true); nextb:SetPos(W - 130, H - 26); nextb:SetSize(130, 26)
    local ind = vgui.Create("Panel", pane); ind:SetPos(W/2 - 110, H - 26); ind:SetSize(220, 26)
    -- pages GUIDE (une par section du manuel de formation)
    for _, m in ipairs(spec.manual or {}) do
        local p = newSub()
        local sc = K.Defile(p); sc:Dock(FILL)
        DocHeading(sc, m.title)
        DocText(sc, m.body)
        subs[#subs + 1] = { panel = p, kind = "guide" }
    end
    -- page FICHE d'évaluation
    local fiche = newSub()
    local submit = PaperButton(fiche, "Enregistrer la formation", "send"); submit:Dock(BOTTOM); submit:DockMargin(0, 4, 0, 0); submit:SetTall(34)
    local res = vgui.Create("Panel", fiche); res:Dock(BOTTOM); res:SetTall(34); res:DockMargin(0, 4, 0, 0)
    local scroll = K.Defile(fiche); scroll:Dock(FILL)
    local function Heading(txt)
        local p = vgui.Create("Panel", scroll); p:Dock(TOP); p:SetTall(20); p:DockMargin(0, 2, 0, 4)
        p.Paint = function(self, w, h)
            draw.SimpleText(txt, F.Label, 2, 2, U.InkSoft())
            surface.SetDrawColor(PAPER_ACCENT.r, PAPER_ACCENT.g, PAPER_ACCENT.b, 170); surface.DrawRect(0, 16, 22, 1)
        end
    end
    Heading("ÉVALUATION — ÉTAPES")
    -- [C55] Déclaré ICI, avant la closure du prefill qui l'alimente ET avant le bouton qui le lit :
    -- une `local` posée après la closure aurait fait capturer une GLOBALE implicite à celle-ci,
    -- et les deux n'auraient jamais parlé de la même variable.
    local gIdent = {}   -- identité RP de la cible (nom au livret, grade, unité, SteamID)
    -- [Discord] Déclarés ICI pour la MÊME raison que gIdent : la closure de prefill les renseigne,
    -- et une `local` posée plus bas lui aurait fait capturer des globales homonymes (nil). Pas de
    -- crash — `IsValid(nil)` est faux — mais l'auto-remplissage prénom/nom/peloton/vœu n'aurait
    -- jamais fonctionné, en silence.
    local rPrenom, rNom, rPeloton, rVoeu
    local stepSlots = {}
    for i, s in ipairs(spec.steps) do
        local isScore = (s.kind == "score")
        local row = vgui.Create("Panel", scroll); row:Dock(TOP); row:DockMargin(0, 0, 4, 6); row:SetTall(58)
        row.Paint = function(self, w, h)
            surface.SetDrawColor(0, 0, 0, 10); surface.DrawRect(0, 0, w, h)
            surface.SetDrawColor(PAPER_ACCENT.r, PAPER_ACCENT.g, PAPER_ACCENT.b, 120); surface.DrawRect(0, 0, 3, h)
            local wl = R.Wrap(s.label, F.Small, w - 118)
            draw.SimpleText(wl[1] or s.label, F.Small, 10, 5, U.Ink(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            if wl[2] then draw.SimpleText(wl[2] .. ((#wl > 2) and "…" or ""), F.Small, 10, 17, U.Ink(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
            if isScore then draw.SimpleText("note /5", F.Tiny, w - 52, 8, U.InkFaint(), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP) end
        end
        local slot = {}
        if isScore then
            local e = PaperEntry(row); e:SetSize(38, 22); e:SetNumeric(true); e:SetText("0"); slot.score = e
        else
            -- 10/11 : interrupteur de la lib (avant : une case dessinée à la main)
            local cb = vgui.Create("LimuleUIToggle", row)
            slot.checkBtn = cb; slot.checkFn = function() return cb:GetValue() end
            slot.setCheck = function(v) cb:SetValue(v == true, true) end   -- [C54] pour la reprise d'évaluation
        end
        local com = PaperEntry(row); com:SetPlaceholderText("Commentaire (facultatif)"); slot.comment = com
        row.PerformLayout = function(self, w, h)
            if slot.score then slot.score:SetPos(w - 46, 5) end
            if slot.checkBtn then slot.checkBtn:SetPos(w - slot.checkBtn:GetWide() - 8, 5) end
            com:SetPos(10, 32); com:SetSize(w - 20, 22)
        end
        stepSlots[i] = slot
    end
    Heading("NOTATION GLOBALE  (/5)")
    local globalSlots = {}
    for i, g in ipairs(spec.globals) do
        local row = vgui.Create("Panel", scroll); row:Dock(TOP); row:DockMargin(0, 0, 4, 4); row:SetTall(26)
        row.Paint = function(self, w, h)
            surface.SetDrawColor(0, 0, 0, 8); surface.DrawRect(0, 0, w, h)
            draw.SimpleText(g, F.Small, 10, h/2, U.Ink(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local e = PaperEntry(row); e:SetSize(38, 22); e:SetNumeric(true); e:SetText("0")
        row.PerformLayout = function(self, w, h) e:SetPos(w - 46, 2) end
        globalSlots[i] = e
    end
    Heading("APPRÉCIATION GÉNÉRALE")
    local ap = PaperEntry(scroll, true); ap:Dock(TOP); ap:SetTall(70); ap:DockMargin(0, 0, 4, 4)
    ap:SetPlaceholderText("Appréciation générale du formateur…")

    -- [C54] Reprise de la dernière fiche de grade (cf. spécialités). Les notes globales sont
    -- indexées à part (`globalScores`) : on les remet une par une.
    if WW2_SB.RequestPrefill then
        WW2_SB.RequestPrefill(target, wire, true, function(id, rec)
            if not IsValid(scroll) then return end
            gIdent = id or {}
            -- [C55] prénom / nom depuis le nom porté au LIVRET, et non plus devinés en coupant
            -- le pseudo Steam au premier espace.
            local pn, nn = WW2_SB.SplitName(id and id.rpName)
            if IsValid(rPrenom) and rPrenom:GetValue() == "" and pn ~= "" then rPrenom:SetText(pn) end
            if IsValid(rNom)    and rNom:GetValue()    == "" and nn ~= "" then rNom:SetText(nn)    end
            if istable(rec) and istable(rec.report) then   -- peloton / vœu déjà consignés : on les reprend
                if IsValid(rPeloton) and rPeloton:GetValue() == "" then rPeloton:SetText(rec.report.peloton or "") end
                if IsValid(rVoeu)    and rVoeu:GetValue()    == "" then rVoeu:SetText(rec.report.voeu or "") end
            end
            if not rec then return end
            WW2_SB.ApplyPrefill(rec, stepSlots, ap, "stepScores", "stepChecks", "stepComments")
            if istable(rec.globalScores) then
                for i, e in pairs(globalSlots) do
                    -- clés string possibles après rechargement du fichier (cf. ApplyPrefill)
                    local v = rec.globalScores[i]
                    if v == nil then v = rec.globalScores[tostring(i)] end
                    if IsValid(e) and v ~= nil then e:SetText(tostring(v)) end
                end
            end
            WW2_SB.PrefillBanner(scroll, rec, function()
                for _, slot in pairs(stepSlots) do
                    if slot.score and IsValid(slot.score) then slot.score:SetText("0") end
                    if slot.setCheck then slot.setCheck(false) end
                    if slot.comment and IsValid(slot.comment) then slot.comment:SetText("") end
                end
                for _, e in pairs(globalSlots) do if IsValid(e) then e:SetText("0") end end
                if IsValid(ap) then ap:SetText("") end
            end)
        end)
    end
    -- [Discord] champs hoistés plus haut (avec gIdent) : la closure de prefill les renseigne aussi.
    if spec.report then
        Heading("RAPPORT DISCORD")
        local nm = target:Nick() or ""
        local sp = string.find(nm, " ")
        local function repRow(lbl, val)
            local lp = vgui.Create("Panel", scroll); lp:Dock(TOP); lp:SetTall(15); lp:DockMargin(0, 2, 0, 0)
            lp.Paint = function(self, w, h) draw.SimpleText(lbl, F.Tiny, 2, 2, U.InkSoft()) end
            local e = PaperEntry(scroll); e:Dock(TOP); e:SetTall(24); e:DockMargin(0, 0, 4, 2)
            if val and val ~= "" then e:SetText(val) end
            return e
        end
        -- [C55-fix] On ne SÈME PLUS depuis le pseudo Steam. Ces champs étaient remplis
        -- synchroniquement avec `target:Nick()` découpé au premier espace, et le pré-remplissage
        -- par le nom porté au LIVRET — qui arrive après l'aller-retour réseau — ne s'appliquait
        -- « que si le champ est vide ». Il ne l'était jamais : C55 n'a donc jamais rien corrigé.
        -- On laisse vide, le nom RP les remplit ; le placeholder rappelle le pseudo comme repère.
        rPrenom  = repRow("Prénom", "")
        rNom     = repRow("Nom", "")
        if IsValid(rPrenom) then rPrenom:SetPlaceholderText(sp and string.sub(nm, 1, sp-1) or "") end
        if IsValid(rNom)    then rNom:SetPlaceholderText(sp and string.sub(nm, sp+1) or nm) end
        rPeloton = repRow("Affectation de peloton", "")
        rVoeu    = repRow("Vœu d'évolution dans l'armée", "")
        local copyBtn = PaperButton(scroll, "Copier le rapport pour Discord", "admin"); copyBtn:Dock(TOP); copyBtn:SetTall(30); copyBtn:DockMargin(0, 4, 4, 6)
        copyBtn.DoClick = function()
            -- [C55] Le rapport est composé par le jeu : identité RP, grade, unité et RÉSULTAT
            -- (moyenne + statut) s'ajoutent à ce que le formateur a saisi. Rubrique vide = « Néant ».
            local ss, sc, gs = {}, {}, {}
            for i, slot in pairs(stepSlots) do
                if slot.score then ss[i] = tonumber(slot.score:GetValue()) or 0 elseif slot.checkFn then sc[i] = slot.checkFn() end
            end
            for i, e in pairs(globalSlots) do gs[i] = tonumber(e:GetValue()) or 0 end
            local avg, _, ok = WW2_SB.GradeResult(spec, ss, sc, gs)
            WW2_SB.CopyDiscordReport(WW2_SB.BuildDiscordReport("Formation de grade", spec.grade or spec.name,
                gIdent, {
                    prenom  = rPrenom:GetValue(),  nom  = rNom:GetValue(),
                    peloton = rPeloton:GetValue(), voeu = rVoeu:GetValue(),
                },
                { moyenne = avg, statut = ok and "VALIDÉE" or "REFUSÉE", appreciation = ap:GetValue() }))
        end
    end
    res.Paint = function(self, w, h)
        local ss, sc, gs = {}, {}, {}
        for i, slot in pairs(stepSlots) do
            if slot.score then ss[i] = tonumber(slot.score:GetValue()) or 0 elseif slot.checkFn then sc[i] = slot.checkFn() end
        end
        for i, e in pairs(globalSlots) do gs[i] = tonumber(e:GetValue()) or 0 end
        local avg, allChecked, validated, missing = WW2_SB.GradeResult(spec, ss, sc, gs)   -- [C51] cf. spécialités
        local col = validated and U.Success() or U.Danger()
        surface.SetDrawColor(0, 0, 0, 16); surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(col.r, col.g, col.b, 170); surface.DrawRect(0, 0, 4, h)
        draw.SimpleText(("Moyenne %.1f / 5  ·  seuil %.1f"):format(avg, WW2_SB.FORMATION_PASS), F.Body, 12, 5, U.Ink())
        local why = ""   -- [C65] cf. spécialités : la moyenne seule décide, l'étape manquante est un rappel
        if not validated then
            why = (" · moyenne sous le seuil de %.1f"):format(WW2_SB.FORMATION_PASS)
        elseif not allChecked then
            why = " · rappel, étape non cochée : " .. table.concat(missing, ", ")
            if #why > 74 then
                local n = 71
                while n > 1 and bit.band(string.byte(why, n + 1) or 0, 0xC0) == 0x80 do n = n - 1 end
                why = string.sub(why, 1, n) .. "…"
            end
        end
        draw.SimpleText((validated and "→ FORMATION VALIDÉE" or "→ NON VALIDÉE") .. why, F.Small, 12, 22, col)
    end
    submit.DoClick = function()
        net.Start("WW2_GradeFormation_Validate"); net.WriteEntity(target); net.WriteUInt(wire, 6)
        for i, s in ipairs(spec.steps) do
            if s.kind == "score" then net.WriteUInt(math.Clamp(tonumber(stepSlots[i].score:GetValue()) or 0, 0, 5), 3)
            else net.WriteBool(stepSlots[i].checkFn()) end
            net.WriteString(stepSlots[i].comment:GetValue() or "")
        end
        for i = 1, #spec.globals do net.WriteUInt(math.Clamp(tonumber(globalSlots[i]:GetValue()) or 0, 0, 5), 3) end
        net.WriteString(ap:GetValue() or "")
        -- [Discord] rapport persisté à la validation (peloton/vœu/nom/prénom) — plus perdu à EvalCloseTab.
        local hasRep = spec.report and true or false
        net.WriteBool(hasRep)
        if hasRep then
            net.WriteString(rPeloton and rPeloton:GetValue() or "")
            net.WriteString(rVoeu    and rVoeu:GetValue()    or "")
            net.WriteString(rPrenom  and rPrenom:GetValue()  or "")
            net.WriteString(rNom     and rNom:GetValue()     or "")
        end
        net.SendToServer()
        EvalCloseTab(frame, tab)
    end
    subs[#subs + 1] = { panel = fiche, kind = "fiche" }
    -- navigation
    local nGuide = #(spec.manual or {})
    show = function(i)
        cur = math.Clamp(i, 1, #subs)
        for k, s in ipairs(subs) do if IsValid(s.panel) then s.panel:SetVisible(k == cur) end end
        prev:SetVisible(cur > 1); nextb:SetVisible(cur < #subs)
        local surFiche = subs[cur] and subs[cur].kind == "fiche"
        jump:SetIcon(surFiche and "caret-left" or "caret-right", not surFiche)
        jump:SetLabel(surFiche and "Revenir au guide" or "Aller à la fiche")
        jump:SetSize(180, 26)
    end
    ind.Paint = function(self, w, h)
        local txt = (subs[cur] and subs[cur].kind == "fiche") and "FICHE D'ÉVALUATION" or ("Guide de formation  " .. cur .. " / " .. nGuide)
        draw.SimpleText(txt, F.Label, w/2, h/2, U.InkSoft(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    prev.DoClick  = function() show(cur - 1) end
    nextb.DoClick = function() show(cur + 1) end
    show(1)
end

----------------------------------------------------------------------
-- OUTILS DE GESTION (staff) : fenêtres de LimuleLib v3, sans papier. Cartes du thème (K.Carte), textes en
-- UI.Font, couleurs de UI.Colors lues au dessin, boutons, champs et interrupteurs de la lib.
----------------------------------------------------------------------

-- Cadre d'un outil (mesures pensées pour 1920x1080, mises à l'échelle par UI.S). Rend (fen, deja, UI) ; fen vaut
-- nil sans la lib. `modal` : au centre avec un voile ; sinon en bas à droite, fermé aussi par le clic droit.
local function Outil(w, h, titre, aide, cle, icone, modal)
    local UI = K.UIv3()
    if not UI then K.SansLib() return nil, true end
    local fen, deja = K.Fenetre(UI, { cle = cle, W = UI.S(w), H = UI.S(h), icone = icone, titre = titre, aide = aide, modal = modal })
    return fen, deja, UI
end

-- Zone qui défile sous l'en-tête d'un outil (y0 : son début dans la boîte, défaut : sous l'en-tête).
local function ZoneListe(fen, y0)
    local scroll = K.Defile(fen.boite)
    scroll:SetPos(fen.pad, y0 or fen.tete)
    scroll:SetSize(fen.W - 2 * fen.pad, fen.H - (y0 or fen.tete) - fen.pad)
    return scroll
end

--[[ Carte d'une liste d'outil : nom, précision dessous (texte ou fonction ; une ligne, coupée par la lib, le texte
     entier en info-bulle), barre du camp à gauche. card.droite : largeur gardée pour ce qui est posé à droite
     (ADroite la règle) ; card.droiteHaut : la même pour la première ligne seulement ; sousCol(Co) : couleur de
     la précision. ]]
local function CarteOutil(UI, parent, nom, sous, side, sousCol)
    local S = UI.S
    local card = vgui.Create("Panel", parent)
    card:Dock(TOP); card:DockMargin(0, 0, S(6), S(6)); card:SetTall(S(54))
    card.nom, card.sous = nom, sous
    card.Paint = function(s, w, h)
        local Co = UI.Colors
        K.Carte(UI, w, h)
        local x = S(14)
        if side then
            UI.RoundRect(S(7), S(10), S(4), h - S(20), S(2), UI.Mix(K.Accent(side), Co.Text, 0.35))
            x = S(22)
        end
        local fin = w - (s.droite or 0) - S(14)
        local texte = isfunction(s.sous) and s.sous() or s.sous
        if texte and texte ~= "" then
            UI.TextMidFit(s, s.nom, UI.Font(14, 600), x, h / 2 - S(10), fin - (s.droiteHaut or 0) - x, Co.Text)
            UI.TextMidFit(s, texte, UI.Font(13, 500), x, h / 2 + S(10), fin - x, sousCol and sousCol(Co) or Co.Text2)
        else
            UI.TextMidFit(s, s.nom, UI.Font(14, 600), x, h / 2, fin - x, Co.Text)
        end
    end
    return card
end

-- Pose un bouton ou un interrupteur à droite d'une carte, centré en hauteur.
local function ADroite(UI, card, pnl)
    card.droite = pnl:GetWide() + UI.S(20)
    card.PerformLayout = function(s, w, h)
        s.droite = pnl:GetWide() + UI.S(20)
        pnl:SetPos(w - pnl:GetWide() - UI.S(12), math.floor((h - pnl:GetTall()) / 2))
    end
end

-- Texte d'un outil (intitulé d'une rubrique, liste vide), coupé à la largeur. `pale` : texte discret.
local function TexteOutil(UI, parent, texte, pale, haut, bas)
    local police = UI.Font(13, 500)
    local p = K.Texte(UI, parent, texte, police, nil, haut, bas)
    p.Paint = function(s)
        local Co = UI.Colors
        local pas = UI.LineH(police) + 2
        for i, ligne in ipairs(s.lignes or {}) do
            UI.Text(ligne, police, 2, 2 + (i - 1) * pas, pale and Co.Text3 or Co.Text2)
        end
    end
    return p
end

-- Champ de recherche : LimuleUIEntry de la lib. surChange(texte en minuscules, sans espaces autour).
-- Clic droit dans le champ : pas de menu de texte du jeu (il ferme la fenêtre, comme dans K.Champ).
local function Recherche(UI, parent, attente, surChange)
    local e = vgui.Create("LimuleUIEntry", parent)
    e:SetPlaceholder(K.Tr(attente))
    e.entry.LBDH_LangueBrut = true   -- texte du joueur : jamais traduit
    e.OnChange = function(_, v) surChange(string.lower(string.Trim(v or ""))) end
    local base = e.entry.OnMousePressed
    e.entry.OnMousePressed = function(s, code)
        if code == MOUSE_RIGHT then return end
        if base then base(s, code) end
    end
    return e
end

-- Liste d'interrupteurs dans une fenêtre au centre (remplace un menu déroulant à cocher).
-- lignes = { { nom, sous, actif, surChange = function(v) } }
local function FenetreBascules(titre, aide, icone, lignes)
    local fen, _, UI = Outil(440, math.min(100 + #lignes * 60, 640), titre, aide, nil, icone, true)
    if not fen then return end
    local scroll = ZoneListe(fen)
    for _, l in ipairs(lignes) do
        local card = CarteOutil(UI, scroll, l.nom, l.sous)
        local tg = vgui.Create("LimuleUIToggle", card)
        tg:SetValue(l.actif == true, true)
        tg.OnChange = function(_, v) l.surChange(v) end
        ADroite(UI, card, tg)
    end
    return fen
end

-- [Admin] Le staff assigne à un PERSONNAGE (SteamID + matricule) les spécialités qu'il pourra FORMER (délégation).
-- Un interrupteur par spécialité : envoie WW2_Formateur_Set (persisté serveur).
function WW2_SB.OpenFormateurAssign(sid, serial, name, currentSet)
    serial = tostring(serial or "")
    local set = {}
    for id in pairs(istable(currentSet) and currentSet or {}) do set[id] = true end
    local fen, deja, UI = Outil(460, 580, "Formateur — " .. tostring(name or ""),
        "Spécialités qu'il pourra former (perso nº" .. serial .. ")", "formateur:" .. tostring(sid or ""), "chalkboard-teacher")
    if deja then return fen end   -- [C53] deja ouverte : on la ramene devant, on ne reconstruit pas
    local scroll = ZoneListe(fen)
    for wire, id in ipairs(WW2_SB.FORMATION_WIRE) do
        local def = WW2_SB.FORMATION_BYID[id]
        local card = CarteOutil(UI, scroll, def.name, def.sub or "")
        local tg = vgui.Create("LimuleUIToggle", card)
        tg:SetValue(set[id] == true, true)
        tg.OnChange = function(_, v)
            set[id] = v or nil
            net.Start("WW2_Formateur_Set"); net.WriteString(sid); net.WriteString(serial); net.WriteUInt(wire, 6)
            net.WriteBool(v and true or false); net.SendToServer()
        end
        ADroite(UI, card, tg)
    end
end

----------------------------------------------------------------------
-- Rapport medecin / feldgendarme
----------------------------------------------------------------------
local function OpenReportDialog(target, kind)
    local isMed  = (kind == "medical")
    local schema = WW2_SB.REPORT_FIELDS[kind] or {}
    local totalH = 82
    for _, f in ipairs(schema) do totalH = totalH + (f.short and 52 or 194) end
    totalH = totalH + 68   -- bouton + marge bas -> hauteur qui s'adapte au nombre de champs
    local fen, reused = PaperPopup(440, totalH,
        isMed and "Rapport médical" or "PV d'incident",
        "Rédacteur : " .. LocalPlayer():Nick() .. "  ·  Cible : " .. (IsValid(target) and target:Nick() or "—"), "report:" .. tostring(kind) .. ":" .. (IsValid(target) and target:EntIndex() or 0))
    if reused then return fen end   -- [C53] deja ouverte : on la ramene devant, on ne reconstruit pas
    local frame = fen.contenu
    WW2_SB.MakeActionForm(fen, target)   -- [B4] non-bloquant + F3 + dégaine papier+stylo

    -- [C53-3] C'est LE formulaire le plus long du livret : le perdre par un clic droit coûte
    -- le plus cher. Chaque champ du schéma est suivi, sous son propre `id`.
    local dk = WW2_SB.DraftKey("report:" .. tostring(kind), target)

    -- PV structuré : un champ par entrée du schéma (objet, date, lieu/blessure, bloc).
    local entries, y = {}, 82
    for _, f in ipairs(schema) do
        PaperLabel(frame, f.label, 20, y)
        local e = PaperEntry(frame, not f.short); e:SetPos(20, y + 18); e:SetPlaceholderText(f.ph)
        if f.now then   -- date auto = date SERVEUR (fuseau serveur) : "JJ-MM-1944 - AAAA" ; reste éditable
            local now = GetGlobalString("sb_now", os.date("%d/%m/%Y %H:%M"))
            e:SetText(WW2_SB.RPFormat(string.match(now, "^%d%d/%d%d/%d%d%d%d") or now))
        end
        if f.short then e:SetSize(400, 26); y = y + 52
        else e:SetSize(400, 168); y = y + 194 end
        entries[f.id] = e
        WW2_SB.DraftField(dk, f.id, e)   -- après SetText : le brouillon prime sur la date auto s'il existe
    end

    local send = PaperButton(frame, "Inscrire au livret", "send")
    send:SetPos(20, y + 4); send:SetSize(400, 44)
    send.DoClick = function()
        if WW2_SB.Trim((entries.title and entries.title:GetValue()) or "") == ""
           and WW2_SB.Trim((entries.body and entries.body:GetValue()) or "") == "" then return end
        net.Start(isMed and "WW2_Report_Medical" or "WW2_Report_Incident")
        net.WriteEntity(target)
        for _, f in ipairs(schema) do net.WriteString(entries[f.id]:GetValue() or "") end
        net.SendToServer()
        WW2_SB.DraftClear(dk)
        fen.Fermer()
    end
    WW2_SB.DraftBanner(frame, dk, 20, y - 20, 400, entries)   -- dans la marge, au-dessus du bouton
end

----------------------------------------------------------------------
-- Médailles : image RÉELLE depuis materials/ww2_soldbuch/medals/<side>/<img>.png (cache), fallback ruban.
----------------------------------------------------------------------
WW2_SB._medalMat = WW2_SB._medalMat or {}
function WW2_SB.MedalMat(side, def)
    if not (istable(def) and def.img) then return nil end
    local key = side .. "/" .. def.img
    local m = WW2_SB._medalMat[key]
    if m == nil then
        local mat = Material("ww2_soldbuch/medals/" .. key .. ".png", "smooth mips noclamp")
        m = (mat and not mat:IsError()) and mat or false
        WW2_SB._medalMat[key] = m
    end
    return m or nil
end
-- [SIG] Rendu d'une signature manuscrite (traits = suites d'entiers 0..1000) dans la boîte (x,y,w,h).
function WW2_SB.DrawSignature(strokes, x, y, w, h, col)
    if not istable(strokes) or #strokes == 0 then return false end
    col = col or Color(28, 32, 68)
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    for _, st in ipairs(strokes) do
        for i = 1, #st - 3, 2 do
            local x1, y1 = x + (st[i]   / 1000) * w, y + (st[i+1] / 1000) * h
            local x2, y2 = x + (st[i+2] / 1000) * w, y + (st[i+3] / 1000) * h
            surface.DrawLine(x1, y1, x2, y2)
            surface.DrawLine(x1, y1 + 1, x2, y2 + 1)   -- léger épaississement (aspect encre)
        end
    end
    return true
end

-- [SIG] Fenêtre de TRACÉ de la signature (titulaire, une seule fois). Envoie les traits au serveur.
-- 10/11 : fenêtre de la lib au centre, avec son voile ; la feuille où l'on trace garde son papier et son encre.
-- Elle est plus grande qu'avant (même proportion : les traits sont notés en millièmes de la feuille).
function WW2_SB.OpenSignatureDialog()
    local UI = K.UIv3()
    if not UI then return K.SansLib() end
    local S = UI.S
    if IsValid(WW2_SB._sigDlg) then WW2_SB._sigDlg.Fermer(true) end
    local pad, tete, bh = S(16), S(68), S(38)
    local W = S(720)
    local cw = W - 2 * pad
    local ch = math.floor(cw * 208 / 444)
    local fen = K.Fenetre(UI, { W = W, H = tete + ch + S(12) + bh + pad, modal = true, sansClicDroit = true, icone = "signature",
        titre = "Votre signature",
        aide = "Tracez votre signature (clic gauche maintenu). Une seule fois — un Feld devra la valider." })
    WW2_SB._sigDlg = fen
    local boite = fen.boite

    local strokes = {}
    local canvas = vgui.Create("Panel", boite); canvas:SetPos(pad, tete); canvas:SetSize(cw, ch)
    canvas.drawing = false
    local function addPt()
        local st = strokes[#strokes]; if not st then return end
        local mx, my = canvas:LocalCursorPos()
        local nx = math.Clamp(mx / cw, 0, 1) * 1000
        local ny = math.Clamp(my / ch, 0, 1) * 1000
        local n = #st
        if n >= 2 and (math.abs(nx - st[n-1]) + math.abs(ny - st[n]) < 6) then return end   -- échantillonnage
        local total = 0; for _, s in ipairs(strokes) do total = total + #s end
        if total >= 3000 then return end   -- plafond global (sécurité réseau) — ~1500 points
        st[n+1] = nx; st[n+2] = ny
    end
    canvas.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        self.drawing = true; strokes[#strokes + 1] = {}; addPt()
    end
    canvas.OnMouseReleased = function(self, mc) if mc == MOUSE_LEFT then self.drawing = false end end
    canvas.Think = function(self)
        if self.drawing then
            if not input.IsMouseDown(MOUSE_LEFT) then self.drawing = false return end
            addPt()
        end
    end
    canvas.Paint = function(self, w, h)
        UI.RoundRect(0, 0, w, h, S(6), ENCRES.papier)
        surface.SetDrawColor(UI.Alpha(ENCRES.trait, 70)); surface.DrawRect(S(24), h - S(44), w - S(48), 1)   -- ligne de signature
        WW2_SB.DrawSignature(strokes, 0, 0, w, h, ENCRES.encreBleue)
    end

    local clr = vgui.Create("LimuleUIButton", boite)
    clr:SetIcon("eraser"); clr:SetLabel("Effacer"); clr:SetTall(bh)
    clr:SetPos(pad, tete + ch + S(12))
    clr.DoClick = function() table.Empty(strokes) end

    local save = vgui.Create("LimuleUIButton", boite)
    save:SetVariant("primary"); save:SetIcon("check"); save:SetLabel("Enregistrer la signature"); save:SetTall(bh)
    save:SetPos(W - pad - save:GetWide(), tete + ch + S(12))
    save.noClickSound = true
    save.DoClick = function()
        local out = {}
        for _, st in ipairs(strokes) do if #st >= 4 then out[#out + 1] = st end end
        if #out == 0 then UI.Sound("error") return end
        UI.Sound("success")
        net.Start("WW2_Sig_Set"); net.WriteString(WW2_SB.EncodeSig(out)); net.SendToServer()
        fen.Fermer(true)
    end
end

-- [SIG étape 2] Couche de DÉPÔT réutilisable (couverture, pages, popups). Rend les tampons du contexte
-- `ctx`, gère le PLACEMENT quand on « porte » une signature (WW2_SB._carry = {sig=traits}) — clic gauche
-- pose, clic droit annule — et une croix ✕ de retrait par tampon (staff OU auteur). host = panneau cible.
-- `alias` (facultatif) = { [ctx]=true } : marques posées sur d'anciennes pages du livret, montrées ici aussi
-- (refonte 30/11 : 14 pages ramenées à 3 doubles pages).
function WW2_SB.MakeSigDropLayer(host, ctx, data, P, target, alias)
    local function ici(c) return c == ctx or (alias ~= nil and alias[c] == true) end
    data = data or {}; P = P or {}
    data.sigStamps = data.sigStamps or {}
    local libCache = {}
    local function strokesFor(sid)
        if libCache[sid] == nil then libCache[sid] = WW2_SB.DecodeSig((data.sigLib or {})[sid] or "") end
        return libCache[sid]
    end
    local layer = vgui.Create("Panel", host)
    layer:SetMouseInputEnabled(false); layer.mouseOn = false
    layer:SetPos(0, 0); layer:SetSize(host:GetWide(), host:GetTall())
    -- ✕ de retrait (staff OU auteur), reconstructibles (MAJ optimiste sans rebuild du livret).
    local xs = {}
    local function clearXs() for _, e in ipairs(xs) do if IsValid(e.b) then e.b:Remove() end end xs = {} end
    local function buildXs()
        clearXs()
        for i, st in ipairs(data.sigStamps) do
            if ici(st.ctx) and P.canEditAll then   -- [C29] placement définitif : seul le staff (canEditAll) retire, plus l'auteur
                local idx = i
                -- 10/11 : bouton icône de la lib, à l'encre rouge (avant : un carré rouge dessiné à la main)
                local UIx = K.UIv3()
                if not UIx then break end
                local b = K.Croix(UIx, host, "x", "Retirer cette marque", UIx.Alpha(ENCRES.rouge, 205), ENCRES.rouge)
                b:SetSize(18, 18); b.st = st
                b.DoClick = function()
                    net.Start("WW2_Sig_Unstamp"); net.WriteEntity(target); net.WriteUInt(idx, 8); net.SendToServer()
                    table.remove(data.sigStamps, idx)   -- optimiste (serveur resync au prochain open)
                    buildXs()
                end
                xs[#xs + 1] = { b = b, st = st }
            end
        end
        if IsValid(layer) then layer:InvalidateLayout() end
    end
    layer.Paint = function(self, w, h)
        -- [C53-2] Un placeur par frame : les légendes qui se recouvriraient descendent d'elles-mêmes.
        -- Avant, nom et date étaient deux lignes fixes à 10 px d'écart sous un tampon de 92 px —
        -- deux marques voisines et plus rien n'était lisible (cas des laissez-passer / accès refusés).
        local place = R.LabelStacker()
        for _, st in ipairs(data.sigStamps) do
            if ici(st.ctx) then
                local cx, cy = st.x/1000*w, st.y/1000*h
                if st.kind == "stamp" then
                    WW2_SB.DrawTampon(st.stampId, cx, cy, 92)
                    -- [C60] Retour à DEUX lignes — nom puis date — mais espacées de 11 px au lieu de 10
                    -- et placées par le stacker, qui décale si ça se recouvre. La fusion sur une ligne
                    -- unique tronquait le nom ET faisait disparaître l'heure : sur un laissez-passer,
                    -- ce sont précisément les deux informations qu'on vient lire.
                    place(cx, cy + 44, WW2_SB.Clean(st.name, ""), Color(95, 95, 95, 235), w - 12)
                    place(cx, cy + 55, R.MarkLabel(nil, st.date), Color(120, 120, 120, 215), w - 12)
                else
                    WW2_SB.DrawSignature(strokesFor(st.by), cx - 55, cy - 16, 110, 32, Color(20, 26, 70))
                    -- [revue] sous une signature : la date seule (le tracé porte déjà l'identité)
                    place(cx, cy + 20, R.MarkLabel(nil, st.date), Color(120, 120, 120, 205), w - 12)
                end
            end
        end
        local car = WW2_SB._carry
        if car then
            local mx, my = self:LocalCursorPos()
            if mx >= 0 and my >= 0 and mx <= w and my <= h then
                surface.SetDrawColor(0, 70, 150, 16); surface.DrawRect(0, 0, w, h)
                if car.kind == "stamp" then WW2_SB.DrawTampon(car.stampId, mx, my, 92)
                else WW2_SB.DrawSignature(car.sig or {}, mx - 55, my - 16, 110, 32, Color(10, 40, 120, 205)) end
                draw.SimpleText("clic = poser · clic droit = annuler", WW2_SB.F.Tiny, mx, my + 52, Color(255,255,255,235), TEXT_ALIGN_CENTER)
            end
        end
    end
    layer.Think = function(self)
        local pw, ph = host:GetWide(), host:GetTall()   -- reste calé sur le parent (pas de Dock -> pas de conflit)
        if self:GetWide() ~= pw or self:GetTall() ~= ph then self:SetPos(0, 0); self:SetSize(pw, ph) end
        local carrying = WW2_SB._carry ~= nil
        if carrying ~= self.mouseOn then
            self.mouseOn = carrying; self:SetMouseInputEnabled(carrying)
            if carrying then self:MoveToFront() end
        end
    end
    layer.OnMousePressed = function(self, mc)
        local car = WW2_SB._carry
        if not car then return end
        if mc == MOUSE_LEFT then
            local mx, my = self:LocalCursorPos(); local w, h = self:GetSize()
            local nx = math.Clamp(math.Round(mx / w * 1000), 0, 1000)
            local ny = math.Clamp(math.Round(my / h * 1000), 0, 1000)
            local kind = car.kind or "sig"
            net.Start("WW2_Sig_Stamp"); net.WriteEntity(target); net.WriteString(ctx)
            net.WriteUInt(nx, 10); net.WriteUInt(ny, 10); net.WriteString(kind)
            net.WriteString(kind == "stamp" and (car.stampId or "") or ""); net.SendToServer()
            -- optimiste : affiche immédiatement (serveur sauve + resync au prochain open).
            local st = { ctx = ctx, x = nx, y = ny, by = P.myStampSid, name = car.name or "", kind = kind }
            if kind == "stamp" then st.stampId = car.stampId; st.name = P.myName or ""; st.date = os.date("%d/%m/%Y %H:%M")
            else st.date = os.date("%d/%m/%Y %H:%M"); if P.myStampSid and P.mySig then data.sigLib = data.sigLib or {}; data.sigLib[P.myStampSid] = P.mySig; libCache[P.myStampSid] = nil end end
            data.sigStamps[#data.sigStamps + 1] = st
            buildXs()
        end
        WW2_SB._carry = nil
    end
    layer.PerformLayout = function(self, w, h)
        for _, e in ipairs(xs) do
            if IsValid(e.b) then e.b:SetPos(math.Clamp(e.st.x/1000*w + 46, 0, w-15), math.Clamp(e.st.y/1000*h - 18, 0, h-15)) end
        end
    end
    buildXs()
    return layer
end

-- [SIG étape 2] Attache la couche de signature à N'IMPORTE QUELLE popup du carnet, via le CONTEXTE du livret
-- ouvert (WW2_SB._openCtx = {data, P, target}). `ctx` identifie le document signé (ex "order:3", "incident:2").
-- La couche rend toujours les tampons existants ; la pose n'est active que si on « porte » une signature
-- (palette d'en-tête, gated par la même perm canStampSig que les inputs).
function WW2_SB.AttachSign(frame, ctx)
    local c = WW2_SB._openCtx
    if IsValid(frame) and ctx and istable(c) and istable(c.data) and istable(c.P) and IsValid(c.target) then
        WW2_SB.MakeSigDropLayer(frame, ctx, c.data, c.P, c.target)
    end
end

-- [SIG étape 3] Matériau d'un tampon du catalogue (materials/ww2_soldbuch/stamps/<img>.png), caché.
local TAMPON_MATS = {}
function WW2_SB.TamponMat(id)
    local def = WW2_SB.STAMPS and WW2_SB.STAMPS[id]
    local img = def and def.img
    if not img then return nil end
    if TAMPON_MATS[img] == nil then
        local m = Material("ww2_soldbuch/stamps/" .. img .. ".png", "smooth mips noclamp")
        TAMPON_MATS[img] = (m and not m:IsError()) and m or false
    end
    return TAMPON_MATS[img] or nil
end
-- Dessine le tampon centré en (cx,cy), côté `sz`. Fallback R.Stamp (cercle + label) si pas d'image.
function WW2_SB.DrawTampon(id, cx, cy, sz)
    local def = WW2_SB.STAMPS and WW2_SB.STAMPS[id]
    sz = sz * ((def and def.scale) or 1)   -- agrandissement par tampon (ex. bannières larges comme le 8fj)
    local mat = WW2_SB.TamponMat(id)
    if mat then
        surface.SetMaterial(mat); surface.SetDrawColor(255, 255, 255, 240)
        surface.DrawTexturedRect(cx - sz/2, cy - sz/2, sz, sz)
    else
        local def = WW2_SB.STAMPS and WW2_SB.STAMPS[id]
        if def then R.Stamp(cx, cy, def.label, "", def.side or "axis") end
    end
end

-- [SIG étape 3] Choix d'un tampon (quand le joueur en a plusieurs autorisés) : aperçu + nom ; clic = prendre.
-- 10/11 : fenêtre de la lib au centre ; chaque tampon est une carte du thème, son encre posée sur un carré de papier.
function WW2_SB.OpenTamponPicker(tampons)
    if IsValid(WW2_SB._tamponPicker) then WW2_SB._tamponPicker.Fermer(true) end
    local fen, _, UI = Outil(380, math.min(84 + #tampons * 70, 560), "Choisir un tampon", nil, nil, "stamp", true)
    if not fen then return end
    WW2_SB._tamponPicker = fen
    local S = UI.S
    local scroll = ZoneListe(fen)
    for _, t in ipairs(tampons) do
        local card = vgui.Create("DButton", scroll); card:SetText("")
        card:Dock(TOP); card:DockMargin(0, 0, S(6), S(6)); card:SetTall(S(64))
        card.Paint = function(self, w, h)
            local Co = UI.Colors
            K.Carte(UI, w, h, self:IsHovered())
            UI.RoundRect(S(8), S(6), S(52), h - S(12), S(6), ENCRES.papier)
            WW2_SB.DrawTampon(t.id, S(34), h / 2, S(46))
            UI.TextMidFit(self, t.label, UI.Font(14, 600), S(72), h / 2 - S(10), w - S(84), Co.Text)
            UI.TextMid(t.side == "us" and "US" or "Axe", UI.Font(13, 500), S(72), h / 2 + S(10), Co.Text3)
            return true
        end
        card.DoClick = function()
            UI.Sound("pick")
            WW2_SB._carry = { kind = "stamp", stampId = t.id, label = t.label, side = t.side }
            fen.Fermer(true)
        end
    end
end

-- [SIG étape 4] REGISTRE des signatures validées (police militaire) : nom + tracé + validateur + date.
-- 10/11 : fenêtre de la lib au centre ; chaque signature reste à l'encre sur un carré de papier.
function WW2_SB.OpenSigRegistry(list)
    list = istable(list) and list or {}
    if IsValid(WW2_SB._sigRegistry) then WW2_SB._sigRegistry.Fermer(true) end
    local fen, _, UI = Outil(600, 640, "Registre des signatures validées",
        (WW2_SB.Side(LocalPlayer()) == "us" and "Military Police" or "Feldgendarmerie") .. " · " .. K.Tr(#list .. " signature(s) · joueurs en ligne"),
        nil, "signature", true)
    if not fen then return end
    WW2_SB._sigRegistry = fen
    local S = UI.S
    local scroll = ZoneListe(fen)
    if #list == 0 then
        TexteOutil(UI, scroll, "Aucune signature validée parmi les joueurs en ligne.", true)
    end
    for _, e in ipairs(list) do
        local strokes = WW2_SB.DecodeSig(e.data)
        local card = CarteOutil(UI, scroll, e.name .. "  (" .. (e.side == "us" and "US" or "Axe") .. ")",
            "Validée par " .. (e.valBy ~= "" and e.valBy or "?") .. (e.valDate ~= "" and (" · " .. e.valDate) or ""), e.side)
        card:SetTall(S(74))
        card.droite = S(222)
        local base = card.Paint
        card.Paint = function(s, w, h)
            base(s, w, h)
            UI.RoundRect(w - S(216), S(8), S(204), h - S(16), S(6), ENCRES.papier)
            WW2_SB.DrawSignature(strokes, w - S(208), S(14), S(188), h - S(28), ENCRES.encreBleue)
        end
    end
end
net.Receive("WW2_Sig_Registry", function() WW2_SB.OpenSigRegistry(net.ReadTable()) end)
concommand.Add("ww2_sb_registre", function() net.Start("WW2_Sig_Registry_Req"); net.SendToServer() end)

-- Dessine la médaille dans une case carrée `box` (image centrée, ratio préservé), fallback ruban/cartouche.
function WW2_SB.DrawMedal(x, y, box, side, def)
    local mat = WW2_SB.MedalMat(side, def)
    if mat then
        local iw, ih = mat:Width(), mat:Height()
        if iw > 0 and ih > 0 then
            local sc = math.min(box / iw, box / ih)
            local w, h = iw * sc, ih * sc
            surface.SetMaterial(mat); surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(x + (box - w) / 2, y + (box - h) / 2, w, h)
            return
        end
    end
    if istable(def) and def.ribbon then R.Ribbon(x, y + box/2 - 9, math.min(box, 72), 18, def.ribbon)
    else surface.SetDrawColor(120,100,70,50); surface.DrawRect(x, y + box/2 - 10, math.min(box,72), 20) end
end

----------------------------------------------------------------------
-- HUD staff medailles (attribution/retrait)
----------------------------------------------------------------------
local WW2_MEDAL_STAFF
local function OpenStaffMedalHUD(target, side, owned)
    if IsValid(WW2_MEDAL_STAFF) then WW2_MEDAL_STAFF.Fermer(true) end
    local list = WW2_SB.MEDALS[side] or {}
    owned = istable(owned) and owned or {}
    local fen, reused = PaperPopup(470, 560, "Gestion des médailles",
        IsValid(target) and ("Cible : "..target:Nick().."  —  "..(side=="us" and "US" or "Axe")) or "", "staffmedal:" .. (IsValid(target) and target:EntIndex() or 0))
    if reused then return fen end   -- [C53] deja ouverte : on la ramene devant, on ne reconstruit pas
    local frame = fen.contenu
    WW2_MEDAL_STAFF = fen

    PaperLabel(frame, "Motif / citation", 20, 78)
    local reason = PaperEntry(frame)
    reason:SetPos(20, 98); reason:SetSize(430, 28)
    reason:SetPlaceholderText("Motif / citation (optionnel)")

    PaperLabel(frame, "Médailles", 20, 134)
    local search = PaperEntry(frame)
    search:SetPos(20, 152); search:SetSize(430, 26)
    search:SetPlaceholderText("Rechercher une médaille…")
    local scroll = K.Defile(frame)
    scroll:SetPos(20, 186); scroll:SetSize(430, 354)

    local function addCard(medal)
        local card = vgui.Create("Panel", scroll)
        card:Dock(TOP); card:DockMargin(0,0,4,8); card:SetTall(58)
        local mid = medal.id
        card.Paint = function(self, w, h)
            if owned[mid] then
                surface.SetDrawColor(40, 80, 45, 45); surface.DrawRect(0,0,w,h)
                local g = U.Success(); surface.SetDrawColor(g.r, g.g, g.b, 150)
            else
                surface.SetDrawColor(0,0,0,14); surface.DrawRect(0,0,w,h)
                surface.SetDrawColor(70,60,45,70)
            end
            surface.DrawOutlinedRect(0,0,w,h,1)
            WW2_SB.DrawMedal(10, h/2-24, 48, side, medal)
            local nm = R.Wrap(medal.name, F.Body, w - 210)   -- laisse la place au bouton (droite)
            draw.SimpleText(nm[1] or medal.name, F.Body, 66, nm[2] and 9 or 21, U.Ink())
            if nm[2] then draw.SimpleText(nm[2] .. (nm[3] and " …" or ""), F.Body, 66, 31, U.Ink()) end
        end
        -- 10/11 : LimuleUIButton de la lib à l'encre ; « Attribuer » en vert, « Retirer » en rouge
        local give = PaperButton(card, owned[mid] and "Retirer" or "Attribuer", owned[mid] and "danger" or "send"); give:SetSize(120, 34)
        card.PerformLayout = function(self, w, h) give:SetPos(w-132, 12) end
        give.DoClick = function()
            if owned[mid] then
                net.Start("WW2_Medal_Remove"); net.WriteEntity(target); net.WriteString(mid); net.SendToServer()
                owned[mid] = nil
            else
                net.Start("WW2_Medal_Award"); net.WriteEntity(target); net.WriteString(mid)
                net.WriteString(reason:GetValue() or ""); net.SendToServer()
                owned[mid] = true
            end
            give.genre = owned[mid] and "danger" or "send"
            give:SetLabel(owned[mid] and "Retirer" or "Attribuer"); give:SetSize(120, 34)
        end
    end
    local function rebuild(q)
        scroll:Clear()
        q = string.lower(WW2_SB.Trim(q or ""))
        for _, medal in ipairs(list) do
            if q == "" or string.find(string.lower(medal.name), q, 1, true) then addCard(medal) end
        end
    end
    search.OnChange = function() rebuild(search:GetValue()) end
    rebuild("")
end
net.Receive("WW2_Medal_OpenStaff", function()
    local target = net.ReadEntity()
    local side   = net.ReadString()
    local owned  = net.ReadTable()
    OpenStaffMedalHUD(target, side, owned)
end)

----------------------------------------------------------------------
-- Note / avertissement (SO+) — saisie du motif, inscrit dans la liste signee (page 11)
----------------------------------------------------------------------
-- CARNET DE NOTE (tout le monde) — informel. isNote = true.
function WW2_SB.OpenNoteDialog(target)
    local fen, reused = PaperPopup(430, 440, "Carnet de note",
        IsValid(target) and ("Livret : "..target:Nick()) or "", "note:" .. (IsValid(target) and target:EntIndex() or 0))
    if reused then return fen end   -- [C53] deja ouverte : on la ramene devant, on ne reconstruit pas
    local frame = fen.contenu
    WW2_SB.MakeActionForm(fen, target)   -- [B4]
    local dk = WW2_SB.DraftKey("note", target)   -- [C53-3] brouillon : un clic droit ne perd plus la saisie
    PaperLabel(frame, "Votre note", 20, 78)
    local box = PaperEntry(frame, true)
    box:SetPos(20, 98); box:SetSize(390, 268)
    box:SetPlaceholderText("Note, remarque, observation…")
    WW2_SB.DraftField(dk, "body", box)
    WW2_SB.DraftBanner(frame, dk, 250, 74, 160, { body = box })   -- en haut à droite, sur la ligne du libellé
    local send = PaperButton(frame, "Inscrire au carnet", "send")
    send:SetPos(20, 376); send:SetSize(390, 44)
    send.DoClick = function()
        local txt = box:GetValue() or ""
        if WW2_SB.Trim(txt) == "" then return end
        net.Start("WW2_Remark_Add"); net.WriteEntity(target); net.WriteBool(true); net.WriteString(txt); net.SendToServer()
        WW2_SB.DraftClear(dk)   -- effacé à l'ENVOI seulement, jamais à la fermeture
        fen.Fermer()
    end
end

-- AVERTISSEMENT officiel (SO+ même camp) — disciplinaire, distinct du carnet, notifie la cible. isNote = false.
function WW2_SB.OpenWarnDialog(target)
    local fen, reused = PaperPopup(430, 440, "Avertissement officiel",
        IsValid(target) and ("Cible : "..target:Nick()) or "", "warn:" .. (IsValid(target) and target:EntIndex() or 0))
    if reused then return fen end   -- [C53] deja ouverte : on la ramene devant, on ne reconstruit pas
    local frame = fen.contenu
    WW2_SB.MakeActionForm(fen, target)   -- [B4]
    local dk = WW2_SB.DraftKey("warn", target)   -- [C53-3]
    PaperLabel(frame, "Motif de l'avertissement", 20, 78)
    local box = PaperEntry(frame, true)
    box:SetPos(20, 98); box:SetSize(390, 268)
    box:SetPlaceholderText("Motif de l'avertissement, remarque disciplinaire…")
    WW2_SB.DraftField(dk, "body", box)
    WW2_SB.DraftBanner(frame, dk, 250, 74, 160, { body = box })   -- en haut à droite, sur la ligne du libellé
    local send = PaperButton(frame, "Inscrire au livret", "send")
    send:SetPos(20, 376); send:SetSize(390, 44)
    send.DoClick = function()
        local txt = box:GetValue() or ""
        if WW2_SB.Trim(txt) == "" then return end
        net.Start("WW2_Remark_Add"); net.WriteEntity(target); net.WriteBool(false); net.WriteString(txt); net.SendToServer()
        WW2_SB.DraftClear(dk)
        fen.Fermer()
    end
    WW2_SB.AttachSign(frame, "warn")   -- signable comme les autres documents
end

-- [Discord] Reconstruit le rapport de formation de grade depuis les données PERSISTÉES (peloton/vœu/
-- nom/prénom/SteamID recrue) et le copie au presse-papiers. Appelé depuis la carte du grade validé.
function WW2_SB.CopyGradeDiscordReport(meta)
    local r = (istable(meta) and istable(meta.report)) and meta.report or {}
    local txt = ("Nom : %s\nPrénom : %s\nAffectation de peloton : %s\nVœu d'évolution dans l'armée : %s\nDate de la formation : %s\nSteam : %s"):format(
        WW2_SB.Clean(r.nom, ""), WW2_SB.Clean(r.prenom, ""), WW2_SB.Clean(r.peloton, ""),
        WW2_SB.Clean(r.voeu, ""), WW2_SB.Clean(meta and meta.date, ""), WW2_SB.Clean(r.steam, ""))
    SetClipboardText(txt)
    -- 10/11 : notification de LimuleLib v3 (elle joue son son), sinon une ligne dans le chat
    K.Dire("Rapport copié : colle-le dans Discord (Ctrl+V).", "SUCCESS", 5)
end

----------------------------------------------------------------------
-- [B3] DOSSIER MÉDICAL unifié : le médecin note chaque critère /20, la moyenne (live) donne
-- apte (≥10) / inapte (<10). Regroupe examen + carnet de vaccination + motif. `pre` = pré-remplissage
-- optionnel { scores = {...}, vaccins = "..." } quand ouvert depuis la page Santé.
----------------------------------------------------------------------
function WW2_SB.OpenMedicalForm(target, pre)
    if not IsValid(target) then return end
    pre = istable(pre) and pre or {}
    local fen, reused = PaperPopup(470, 600, "Dossier médical", "Cible : " .. target:Nick(), "medform:" .. (IsValid(target) and target:EntIndex() or 0))
    if reused then return fen end   -- [C53] deja ouverte : on la ramene devant, on ne reconstruit pas
    local frame = fen.contenu
    WW2_SB.MakeActionForm(fen, target)

    PaperLabel(frame, "Examen — noter chaque critère sur 20", 20, 78)
    local scoreEntries = {}
    for i, c in ipairs(WW2_SB.MEDICAL_CRITERIA) do
        local y = 100 + (i-1) * 30
        local row = vgui.Create("Panel", frame); row:SetPos(20, y); row:SetSize(360, 26)
        row.Paint = function(self, w, h)
            draw.SimpleText(c.label, F.Body, 2, h/2, U.Ink(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local e = PaperEntry(frame); e:SetPos(388, y); e:SetSize(56, 26); e:SetNumeric(true)
        e:SetText(tostring(math.Clamp(tonumber(pre.scores and pre.scores[c.id]) or 0, 0, 20)))
        scoreEntries[c.id] = e
    end

    PaperLabel(frame, "Carnet de vaccination", 20, 258)
    local vaccins = PaperEntry(frame); vaccins:SetPos(20, 278); vaccins:SetSize(430, 28)
    vaccins:SetPlaceholderText("Typhus, variole, tétanos…")
    if pre.vaccins and pre.vaccins ~= "" then vaccins:SetText(pre.vaccins) end

    PaperLabel(frame, "Observations / motif", 20, 316)
    local motif = PaperEntry(frame, true); motif:SetPos(20, 336); motif:SetSize(430, 92)
    motif:SetPlaceholderText("Diagnostic, restrictions, justification de l'aptitude…")

    -- moyenne LIVE + aptitude dérivée
    local moy = vgui.Create("Panel", frame); moy:SetPos(20, 442); moy:SetSize(430, 50)
    moy.Paint = function(self, w, h)
        local scores = {}
        for id, e in pairs(scoreEntries) do scores[id] = tonumber(e:GetValue()) or 0 end
        local avg = WW2_SB.MedicalAverage(scores)
        local fit = WW2_SB.MedicalFitness(avg)
        local col = (fit == "apte") and U.Success() or U.Danger()
        surface.SetDrawColor(0,0,0,16); surface.DrawRect(0,0,w,h)
        surface.SetDrawColor(col.r,col.g,col.b,180); surface.DrawRect(0,0,4,h)
        draw.SimpleText(("MOYENNE : %.1f / 20"):format(avg), F.SubHead, 14, 8, U.Ink())
        draw.SimpleText(fit == "apte" and "→ APTE AU SERVICE" or "→ INAPTE AU SERVICE", F.Body, 14, 29, col)
    end

    local send = PaperButton(frame, "Valider le dossier médical", "send")
    send:SetPos(20, 536); send:SetSize(430, 44)
    send.DoClick = function()
        net.Start("WW2_Medical_Exam"); net.WriteEntity(target)
        for _, c in ipairs(WW2_SB.MEDICAL_CRITERIA) do
            net.WriteUInt(math.Clamp(tonumber(scoreEntries[c.id]:GetValue()) or 0, 0, 20), 5)
        end
        net.WriteString(vaccins:GetValue() or "")
        net.WriteString(motif:GetValue() or "")
        net.SendToServer()
        fen.Fermer()
    end
end

----------------------------------------------------------------------
-- ROUTEUR -> UI : le serveur (menu radial) demande d'ouvrir la bonne fenetre de saisie
-- pour la cible. Le net final est re-valide serveur (aucune confiance ici).
----------------------------------------------------------------------
-- [Chantier 2] Sélecteur de tampon : liste les tampons AUTORISÉS (envoyés par le serveur),
-- aperçu PNG, clic -> net WW2_Stamp_Apply(index). Le serveur re-valide (rôle/régiment + proximité).
function WW2_SB.OpenStampSelector(target, wireIds)
    if not IsValid(target) then return end
    local fen, reused = PaperPopup(400, 310, "Apposer un tampon", "Cible : " .. target:Nick(), "stamp:" .. (IsValid(target) and target:EntIndex() or 0))
    if reused then return fen end   -- [C53] deja ouverte : on la ramene devant, on ne reconstruit pas
    local frame = fen.contenu
    WW2_SB.MakeActionForm(fen, target)
    PaperLabel(frame, "Tampons disponibles", 20, 76)
    local scroll = K.Defile(frame)
    scroll:SetPos(20, 96); scroll:SetSize(360, 194)
    for _, wire in ipairs(wireIds) do
        local sid = WW2_SB.STAMP_WIRE[wire]
        local def = sid and WW2_SB.STAMPS[sid]
        if def then
            local card = vgui.Create("DButton", scroll)
            card:Dock(TOP); card:DockMargin(0, 0, 6, 8); card:SetTall(84); card:SetText("")
            card.Paint = function(self, w, h)
                surface.SetDrawColor(0, 0, 0, self:IsHovered() and 28 or 12); surface.DrawRect(0, 0, w, h)
                surface.SetDrawColor(PAPER_ACCENT.r, PAPER_ACCENT.g, PAPER_ACCENT.b, self:IsHovered() and 200 or 90)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
                -- [C40] PNG du tampon via materials/ (Workshop), comme partout ailleurs. Avant, ça passait
                -- par WW2_SB.Stamps.Get (base64 embarqué) : ce fichier dépassait la limite des 64 KB de
                -- GMod et n'arrivait jamais au client -> case toujours vide. Voir autorun/sb_stamps_data.lua.
                local mat = WW2_SB.TamponMat and WW2_SB.TamponMat(sid)
                if mat and not mat:IsError() then
                    surface.SetMaterial(mat); surface.SetDrawColor(255, 255, 255, 255)
                    surface.DrawTexturedRect(8, 6, 72, 72)
                end
                draw.SimpleText(def.label, F.Body, 92, 22, U.Ink())
                local sub = (def.kind == "control" and (def.result == "accept" and "Contrôle — laissez-passer" or "Contrôle — accès refusé"))
                    or (def.kind == "regiment" and "Tampon de régiment") or (def.kind == "medic" and "Service de santé") or "Tampon officiel"
                draw.SimpleText(sub, F.Small, 92, 46, U.InkSoft())
            end
            card.DoClick = function()
                local L = K.UIv3()
                if L then L.Sound("click") end
                local function apply(motif)
                    net.Start("WW2_Stamp_Apply"); net.WriteEntity(target)
                    net.WriteUInt(wire, 5); net.WriteString(motif or ""); net.SendToServer()
                    fen.Fermer()
                end
                if def.result == "refuse" then
                    -- 10/11 : question posée par la lib (UI.Prompt), par-dessus la feuille. Le motif reste
                    -- facultatif, comme avant (allowEmpty) : le serveur accepte un tampon de refus sans motif.
                    if not L then return end
                    L.Prompt({ title = K.Tr("Motif du refus"), text = K.Tr("Raison de l'accès refusé, inscrite sous le tampon."),
                        placeholder = K.Tr("Ex. papiers incomplets"), max = 120, confirm = K.Tr("Apposer"), allowEmpty = true,
                        onSubmit = function(txt) apply(txt) end })
                else
                    apply()
                end
            end
        end
    end
end

----------------------------------------------------------------------
-- Panneau staff (joueurs en ligne + rôles)
----------------------------------------------------------------------
local WW2_STAFF_PANEL
net.Receive("WW2_StaffPanel_Open", function()
    local online = net.ReadTable()
    net.ReadTable()   -- liste des personnages et délégations : lues pour vider le message, plus affichées ici
    net.ReadTable()
    if IsValid(WW2_STAFF_PANEL) then WW2_STAFF_PANEL.Fermer(true) end
    local fen, deja, UI = Outil(680, 600, "Panneau staff", "Médailles & permissions", "staffpanel", "users")
    if deja then return end
    WW2_STAFF_PANEL = fen
    local S = UI.S
    local scroll = ZoneListe(fen)

    for _, pl in ipairs(online) do
        local fcount = table.Count(istable(pl.formateurSpecs) and pl.formateurSpecs or {})
        local card = CarteOutil(UI, scroll, pl.name,
            (pl.side=="us" and "US" or "Axe")..
            (pl.isOfficer and "  ·  Officier" or "")..
            (pl.canDecorate and "  ·  Décorateur" or "")..
            (fcount > 0 and ("  ·  Formateur ("..fcount..")") or ""), pl.side)
        -- [audit #5] Panneau staff LEGACY (remplacé par le dashboard ww2_sb_dashboard, qui gère PAR PERSONNAGE).
        -- La décoration comme les spécialités se délèguent au perso précis → on renvoie vers le dashboard au lieu
        -- d'envoyer l'ancien message « Perms_Grant/Revoke » (qui écrivait une perm globale fantôme, sans effet).
        local perm = vgui.Create("LimuleUIButton", card); perm:SetLabel("Décorer…")
        local form = vgui.Create("LimuleUIButton", card); form:SetLabel("Formateur…")
        card.droite = perm:GetWide() + form:GetWide() + S(34)
        card.PerformLayout = function(s, w, h)
            local y = math.floor((h - perm:GetTall()) / 2)
            form:SetPos(w - form:GetWide() - S(12), y)
            perm:SetPos(w - form:GetWide() - perm:GetWide() - S(20), y)
        end
        perm.DoClick = function()
            K.Dire("Délégation « décorer » : utilise le dashboard (ww2_sb_dashboard) → Médaille (par personnage & régiment).", "INFO", 8)
        end
        form.DoClick = function()
            K.Dire("Gestion des spécialités : utilise le dashboard (ww2_sb_dashboard) → Formation (par personnage).", "INFO", 8)
        end
    end
end)

----------------------------------------------------------------------
-- Personnages — staff (liste globale : rechercher, supprimer)
----------------------------------------------------------------------
local WW2_PERSOS_ADMIN
local function OpenAdminPersos(entries)
    entries = istable(entries) and entries or {}
    if IsValid(WW2_PERSOS_ADMIN) then WW2_PERSOS_ADMIN.Fermer(true) end
    local fen, deja, UI = Outil(900, 620, "Personnages — staff", "Rechercher et supprimer", "adminpersos", "address-book")
    if deja then return end
    WW2_PERSOS_ADMIN = fen
    local S = UI.S

    local refresh = vgui.Create("LimuleUIButton", fen.boite)
    refresh:SetIcon("arrows-clockwise"); refresh:SetLabel("Rafraîchir")
    refresh:SetPos(fen.W - fen.pad - refresh:GetWide(), fen.tete)
    refresh.DoClick = function() net.Start("WW2_Persos_AdminRequest"); net.SendToServer() end

    local scroll = ZoneListe(fen, fen.tete + refresh:GetTall() + S(10))

    local function Populate(filter)
        scroll:Clear()
        for _, e in ipairs(entries) do
            -- [fix] le serveur (BuildAdminList) envoie le SteamID64 dans le champ `owner` (jamais `steamid`/`playerName`).
            local hay = string.lower((e.name or "").." "..(e.owner or ""))
            if filter == "" or string.find(hay, filter, 1, true) then
                local card = CarteOutil(UI, scroll, WW2_SB.Clean(e.name,"(sans nom)"),
                    (e.owner or "?").."  —  "..(e.side=="us" and "US" or "Axe"), e.side)
                local del = K.BoutonRouge(UI, vgui.Create("LimuleUIButton", card))
                del:SetIcon("trash"); del:SetLabel("Supprimer")
                ADroite(UI, card, del)
                del.DoClick = function()
                    net.Start("WW2_Persos_AdminDelete"); net.WriteString(e.owner or "")
                    net.WriteUInt(e.slot or 0, 4); net.SendToServer(); card:Remove()
                end
            end
        end
    end

    local search = Recherche(UI, fen.boite, "Chercher un personnage ou joueur…", Populate)
    search:SetPos(fen.pad, fen.tete)
    search:SetSize(fen.W - 2 * fen.pad - refresh:GetWide() - S(8), refresh:GetTall())
    Populate("")
end
net.Receive("WW2_Persos_AdminOpen", function() OpenAdminPersos(net.ReadTable()) end)

----------------------------------------------------------------------
-- [Dashboard admin] Coquille organisée par FONCTION (cases à gauche) : formation, permission médaille,
-- permission tampon, voir un Soldbuch, logs (data/ww2_soldbuch/_audit.ndjson).
----------------------------------------------------------------------
local function DashComingSoon(UI, host, label)
    local p = vgui.Create("Panel", host); p:Dock(FILL)
    p.Paint = function(self, w, h)
        local Co = UI.Colors
        UI.TextMid((label or "Fonction") .. " — bientôt disponible", UI.Font(14, 600), w/2, h/2 - UI.S(12), Co.Text2, TEXT_ALIGN_CENTER)
        UI.TextMid("Cette case sera ajoutée au dashboard.", UI.Font(13, 500), w/2, h/2 + UI.S(12), Co.Text3, TEXT_ALIGN_CENTER)
    end
end

-- [revue] Barre de RECHERCHE + liste filtrée par nom. `render(scroll, pl)` crée la carte d'un joueur.
-- ⚠️ DOIT être défini AVANT toutes les sections Dash* qui l'appellent (local Lua invisible en amont).
local function DashPlayerList(UI, host, players, render)
    local scroll
    local function rebuild(q)
        scroll:Clear()
        for _, pl in ipairs(players or {}) do
            if q == "" or string.find(string.lower(pl.name or ""), q, 1, true) then render(scroll, pl) end
        end
    end
    local search = Recherche(UI, host, "Rechercher un joueur…", function(q) rebuild(q) end)
    search:Dock(TOP); search:DockMargin(0, 0, 0, UI.S(8))
    scroll = K.Defile(host); scroll:Dock(FILL)
    rebuild("")
end

-- Joueur sans personnage : une carte basse, sans bouton.
local function SansPerso(UI, scroll, pl)
    local card = CarteOutil(UI, scroll, pl.name .. " — aucun personnage enregistré")
    card:SetTall(UI.S(38))
end

local function NomPerso(pl, per)
    local pname = (isstring(per.name) and per.name ~= "") and per.name or pl.name
    return pl.name .. " » " .. pname
end

local function Reussi(Co) return Co.Ok end

local function DashFormation(UI, host, players)
    TexteOutil(UI, host, "Formation — délégation de formateur par spécialité", false, 0, UI.S(6))
    DashPlayerList(UI, host, players, function(scroll, pl)
        local sid = pl.sid
        local personas = istable(pl.personas) and pl.personas or {}
        if #personas == 0 then SansPerso(UI, scroll, pl) return end
        -- [spé par perso] Une carte PAR PERSONNAGE : les spécialités sont déléguées au perso exact.
        for _, per in ipairs(personas) do
            local serial = per.serial
            local fspecs = istable(per.formateurSpecs) and per.formateurSpecs or {}
            local names = {}
            for id in pairs(fspecs) do local d = WW2_SB.FORMATION_BYID[id]; names[#names + 1] = d and d.name or id end
            local card = CarteOutil(UI, scroll, NomPerso(pl, per) .. "  (nº" .. tostring(serial) .. ")",
                (#names > 0) and ("Formateur : " .. table.concat(names, ", ")) or "Aucune spécialité déléguée",
                per.side, #names > 0 and Reussi or nil)
            local mng = vgui.Create("LimuleUIButton", card); mng:SetLabel("Gérer les spécialités")
            ADroite(UI, card, mng)
            mng.DoClick = function() WW2_SB.OpenFormateurAssign(sid, serial, per.name or pl.name, fspecs) end
        end
    end)
end

-- [Dashboard/LOGS] Libellés lisibles des actions auditées (fallback = code brut).
local DASH_ACTION_LABELS = {
    order_add="Ordre ajouté", order_erase="Ordre retiré", order_report="Compte-rendu d'ordre",
    remark_add="Avertissement", remark_erase="Avertissement retiré",
    stamp_apply="Tampon apposé", medal_award="Décoration", medal_remove="Décoration retirée",
    report_medical="Rapport médical", report_incident="Rapport d'incident", report_erase="Rapport retiré",
    medical_exam="Examen médical", medical_fitness="Aptitude médicale", medical_vacc="Vaccination",
    formation_validate="Formation spécialité", grade_validate="Formation de grade", grade_autopromote="Promotion auto",
    formateur_grant="Délégation formateur +", formateur_revoke="Délégation formateur −",
    gradeformateur_grant="Délégation grade +", gradeformateur_revoke="Délégation grade −",
    perm_grant="Permission décorer +", perm_revoke="Permission décorer −",
}
-- État partagé (lazy-load) : les logs sont demandés au serveur au 1er affichage de la case.
WW2_SB._dashLogs    = WW2_SB._dashLogs or nil       -- table (chargée) ou nil (pas encore)
WW2_SB._dashLogsReq = false                          -- requête en vol
WW2_SB._dashRefresh = nil                            -- callback render() du dashboard ouvert

local function DashLogs(UI, host)
    local S = UI.S
    TexteOutil(UI, host, "Journal d'audit — 100 dernières actions (plus récent en tête)", false, 0, S(6))
    local logs = WW2_SB._dashLogs
    if logs == nil then
        if not WW2_SB._dashLogsReq then
            WW2_SB._dashLogsReq = true
            net.Start("WW2_Dashboard_Logs_Req"); net.SendToServer()
        end
        TexteOutil(UI, host, "Chargement du journal…", true)
        return
    end
    if #logs == 0 then
        TexteOutil(UI, host, "Aucune entrée dans le journal d'audit.", true)
        return
    end
    -- [revue] barre de recherche : filtre par action / acteur / cible / détail.
    local scroll
    local function rebuild(q)
        scroll:Clear()
        for _, rec in ipairs(logs) do
            local act    = DASH_ACTION_LABELS[rec.action] or (rec.action or "?")
            local actor  = tostring(rec.actor_name or "?")
            local tsid   = tostring(rec.target_sid or "")
            local tp     = (tsid ~= "" and player.GetBySteamID64) and player.GetBySteamID64(tsid) or nil
            local tgt    = (IsValid(tp) and tp:Nick()) or (tsid ~= "" and tsid) or "—"
            local when   = os.date("%d/%m %H:%M:%S", tonumber(rec.t) or 0)
            local detail = tostring(rec.detail or "")
            if q == "" or string.find(string.lower(act .. " " .. actor .. " " .. tgt .. " " .. detail), q, 1, true) then
                local card = CarteOutil(UI, scroll, act, actor .. "  →  " .. tgt .. (detail ~= "" and ("     " .. detail) or ""))
                card.droiteHaut = UI.TextW(when, UI.Font(13, 500)) + S(12)
                local base = card.Paint
                card.Paint = function(s, w, h)
                    base(s, w, h)
                    UI.TextMid(when, UI.Font(13, 500), w - S(14), h / 2 - S(10), UI.Colors.Text3, TEXT_ALIGN_RIGHT)
                end
            end
        end
    end
    local search = Recherche(UI, host, "Rechercher (action, joueur, détail…)", function(q) rebuild(q) end)
    search:Dock(TOP); search:DockMargin(0, 0, 0, S(8))
    scroll = K.Defile(host); scroll:Dock(FILL)
    rebuild("")
end

-- Réception des logs (lazy-load) : met en cache + rafraîchit le dashboard s'il est ouvert.
net.Receive("WW2_Dashboard_Logs", function()
    WW2_SB._dashLogs    = util.JSONToTable(net.ReadString()) or {}
    WW2_SB._dashLogsReq = false
    if isfunction(WW2_SB._dashRefresh) then WW2_SB._dashRefresh() end
end)

-- [médaille v2] Permission de décorer : par PERSONNAGE + choix du/des RÉGIMENT(S) décorable(s) (comme le tampon).
local function DashMedals(UI, host, players, canAllRegs)
    TexteOutil(UI, host, "Permission de décorer — à un personnage, pour un ou plusieurs régiments précis (comme le tampon)", false, 0, UI.S(6))
    -- régiments proposables : staff/SA = tous ; chef = son régiment seulement.
    local function regChoices()
        local out = {}
        if canAllRegs then
            for _, id in ipairs(WW2_SB.STAMP_WIRE) do local d = WW2_SB.STAMPS[id]; if d and d.kind == "regiment" then out[#out+1] = id end end
        else
            local rid = WW2_SB.RegimentStampOf(LocalPlayer()); if rid then out[#out+1] = rid end
        end
        return out
    end
    DashPlayerList(UI, host, players, function(scroll, pl)
        local sid = pl.sid
        local personas = istable(pl.personas) and pl.personas or {}
        if #personas == 0 then SansPerso(UI, scroll, pl) return end
        for _, per in ipairs(personas) do
            local serial = per.serial
            local regs   = istable(per.decorator) and table.Copy(per.decorator) or {}   -- { reg_*=true } — MAJ optimiste
            local card = CarteOutil(UI, scroll, NomPerso(pl, per) .. "  (nº" .. tostring(serial) .. ")", function()
                local names = {}
                for id in pairs(regs) do local d = WW2_SB.STAMPS[id]; names[#names+1] = d and d.label or id end
                return (#names > 0) and ("Décore : " .. table.concat(names, ", ")) or "Ne peut pas décorer"
            end, per.side, function(Co) return next(regs) and Co.Ok or Co.Text3 end)
            local btn = vgui.Create("LimuleUIButton", card); btn:SetLabel("Gérer les régiments")
            ADroite(UI, card, btn)
            btn.DoClick = function()
                local choices = regChoices()
                if #choices == 0 then K.Dire("Aucun régiment délégable depuis ton job.", "WARN") return end
                -- un interrupteur par régiment (avant : un menu déroulant à cocher)
                local lignes = {}
                for _, id in ipairs(choices) do
                    local d = WW2_SB.STAMPS[id]
                    lignes[#lignes + 1] = { nom = (d and d.label) or id, actif = regs[id] and true or false, surChange = function(v)
                        regs[id] = v or nil
                        net.Start("WW2_Dashboard_SetDecorator"); net.WriteString(sid); net.WriteString(serial); net.WriteString(id); net.WriteBool(v and true or false); net.SendToServer()
                    end }
                end
                FenetreBascules("Régiments à décorer", NomPerso(pl, per), "medal-military", lignes)
            end
        end
    end)
end

-- [Dashboard] Permission de TAMPON : liste des joueurs + attribution avec SÉLECTION du tampon ([C9]).
-- Le chef de régiment (non-staff) ne peut proposer QUE le tampon de SON régiment ([C8]) ; staff = tous.
local function DashTampon(UI, host, players, isStaff)
    local S = UI.S
    TexteOutil(UI, host, "Permission de tampon", false, 0, 0)
    TexteOutil(UI, host, "Attribue à un PERSONNAGE précis un tampon de régiment — posable uniquement dans son régiment.", true, 0, 0)
    TexteOutil(UI, host, "(Chef de régiment : uniquement le tampon de SON régiment / staff : tous.)", true, 0, S(6))
    -- [C38] Choix du tampon (staff = tous les tampons régiment ; chef = celui de SON régiment) : une fenêtre au
    -- centre, un bouton par tampon (avant : un menu déroulant).
    local function chooseStamp(qui, onPick)
        local choices = {}
        if isStaff then
            for _, id in ipairs(WW2_SB.STAMP_WIRE) do
                local d = WW2_SB.STAMPS[id]
                if d and d.kind == "regiment" then choices[#choices + 1] = { id = id, label = d.label } end
            end
        else
            local rid = WW2_SB.RegimentStampOf(LocalPlayer())   -- [C8] le tampon de SON régiment, un seul
            if rid then choices[#choices + 1] = { id = rid, label = (WW2_SB.STAMPS[rid] and WW2_SB.STAMPS[rid].label) or rid } end
        end
        if #choices == 0 then K.Dire("Aucun tampon de régiment attribuable depuis ton job.", "WARN") return end
        local fen = Outil(440, math.min(100 + #choices * 44, 640), "Attribuer un tampon", qui, nil, "stamp", true)
        if not fen then return end
        local scroll = ZoneListe(fen)
        for _, c in ipairs(choices) do
            local b = vgui.Create("LimuleUIButton", scroll)
            b:SetLabel(c.label); b:Dock(TOP); b:DockMargin(0, 0, S(6), S(6)); b:SetTall(S(38))
            b.DoClick = function() fen.Fermer(true); onPick(c.id) end
        end
    end
    DashPlayerList(UI, host, players, function(scroll, pl)
        local sid = pl.sid
        local personas = istable(pl.personas) and pl.personas or {}
        if #personas == 0 then SansPerso(UI, scroll, pl) return end
        -- [C38] Une carte PAR PERSONNAGE : le tampon est attribué au perso EXACT (matricule), pas au joueur.
        for _, per in ipairs(personas) do
            local serial     = per.serial
            local grantedVal = isstring(per.tampon) and per.tampon or false   -- "reg_xx" | false — MAJ optimiste
            local card = CarteOutil(UI, scroll, NomPerso(pl, per) .. "  (nº" .. tostring(serial) .. (per.active and " · actif" or "") .. ")", function()
                if grantedVal then local d = WW2_SB.STAMPS[grantedVal]; return "Peut apposer : " .. ((d and d.label) or grantedVal) end
                return "Aucun tampon"
            end, per.side, function(Co) return grantedVal and Co.Ok or Co.Text3 end)
            local btn = vgui.Create("LimuleUIButton", card)
            local function Marquer()   -- « Retirer » en rouge quand un tampon est attribué, sinon « Attribuer… »
                btn:SetLabel(grantedVal and "Retirer" or "Attribuer…")
                if grantedVal then
                    K.BoutonRouge(UI, btn)
                else
                    btn.Paint, btn.colors = vgui.GetControlTable("LimuleUIButton").Paint, nil   -- le bouton de la lib, tel quel
                end
                card:InvalidateLayout()
            end
            Marquer()
            ADroite(UI, card, btn)
            btn.DoClick = function()
                if grantedVal then   -- retrait sur CE perso
                    grantedVal = false
                    net.Start("WW2_Dashboard_SetTampon"); net.WriteString(sid); net.WriteString(serial); net.WriteBool(false); net.WriteString(""); net.SendToServer()
                    Marquer()
                    return
                end
                chooseStamp(NomPerso(pl, per), function(id)   -- attribution sur CE perso
                    grantedVal = id
                    net.Start("WW2_Dashboard_SetTampon"); net.WriteString(sid); net.WriteString(serial); net.WriteBool(true); net.WriteString(id); net.SendToServer()
                    if IsValid(btn) then Marquer() end
                end)
            end
        end
    end)
end

-- [Dashboard] Voir un Soldbuch : ouvrir le livret d'un joueur en ligne (vue staff complète).
local function DashViewSB(UI, host, players)
    TexteOutil(UI, host, "Voir un Soldbuch — ouvrir le livret d'un joueur (vue staff, fiche médicale incluse)", false, 0, UI.S(6))
    DashPlayerList(UI, host, players, function(scroll, pl)
        local sid = pl.sid
        local card = CarteOutil(UI, scroll, pl.name .. "  (" .. (pl.side == "us" and "US" or "Axe") .. ")", nil, pl.side)
        local btn = vgui.Create("LimuleUIButton", card); btn:SetIcon("book-open-text"); btn:SetLabel("Ouvrir le livret")
        ADroite(UI, card, btn)
        btn.DoClick = function() net.Start("WW2_Dashboard_ViewSB"); net.WriteString(sid); net.SendToServer() end
    end)
end

net.Receive("WW2_Dashboard_Open", function() WW2_SB.OpenAdminDashboard(net.ReadTable(), net.ReadTable()) end)

function WW2_SB.OpenAdminDashboard(players, perms)
    perms = istable(perms) and perms or {}
    local fen, deja, UI = Outil(940, 640, "Dashboard administrateur", "Fonctions d'administration du Soldbuch", "admindash", "shield-check")
    if deja then return fen end   -- [C53] deja ouverte : on la ramene devant, on ne reconstruit pas
    local S = UI.S
    WW2_SB._dashLogs = nil; WW2_SB._dashLogsReq = false   -- [LOGS] rechargés à chaque ouverture (données fraîches)
    local SIDEBAR_W = S(220)
    local content = vgui.Create("Panel", fen.boite)
    content:SetPos(fen.pad + SIDEBAR_W + S(14), fen.tete)
    content:SetSize(fen.W - 2 * fen.pad - SIDEBAR_W - S(14), fen.H - fen.tete - fen.pad)
    -- [C17] Cases construites depuis les PERMISSIONS envoyées par le serveur. Staff = spécialités (+ voir
    -- Soldbuch / logs) ; superadmin + chef de régiment = permission médaille & tampon (plus dans le staff simple).
    local tamponAll = perms.tamponAll and true or false   -- staff/SA : tous les tampons ; chef : le sien seulement
    local cases = {}
    if perms.formation then cases[#cases+1] = { id = "formation", label = "Formation (spécialités)", icone = "graduation-cap", ready = true } end
    if perms.medaille  then cases[#cases+1] = { id = "medals",    label = "Permission médaille",     icone = "medal-military", ready = true } end
    if perms.tampon    then cases[#cases+1] = { id = "tampon",    label = "Permission tampon",       icone = "stamp", ready = true } end
    if perms.soldbuch  then cases[#cases+1] = { id = "soldbuch",  label = "Voir un Soldbuch",        icone = "book-open-text", ready = true } end
    if perms.logs      then cases[#cases+1] = { id = "logs",      label = "Logs",                    icone = "list-magnifying-glass", ready = true } end
    if #cases == 0 then cases[1] = { id = "none", label = "Aucune fonction disponible", ready = false } end
    local cur = cases[1].id
    local boutons = {}
    local function render()
        if not IsValid(content) then return end
        content:Clear()
        -- la case ouverte est le bouton plein, les autres sont discrets
        for id, b in pairs(boutons) do
            if IsValid(b) then b:SetVariant(id == cur and "secondary" or "ghost") end
        end
        if cur == "formation" then DashFormation(UI, content, players)
        elseif cur == "medals" then DashMedals(UI, content, players, tamponAll)
        elseif cur == "tampon" then DashTampon(UI, content, players, tamponAll)
        elseif cur == "soldbuch" then DashViewSB(UI, content, players)
        elseif cur == "logs" then DashLogs(UI, content)
        else DashComingSoon(UI, content, "Cette fonction") end
    end
    WW2_SB._dashRefresh = render                          -- [LOGS] permet au net de re-render à l'arrivée des logs
    local baseRemove = fen.OnRemove
    fen.OnRemove = function(self)
        if WW2_SB._dashRefresh == render then WW2_SB._dashRefresh = nil end
        if baseRemove then baseRemove(self) end
    end
    local sy = fen.tete
    for _, c in ipairs(cases) do
        local b = vgui.Create("LimuleUIButton", fen.boite)
        if c.icone then b:SetIcon(c.icone) end
        b:SetLabel(c.label)
        b:SetPos(fen.pad, sy); b:SetSize(SIDEBAR_W, S(38))
        b:SetEnabled(c.ready)
        b.DoClick = function() if c.ready then cur = c.id; render() end end
        boutons[c.id] = b
        sy = sy + S(44)
    end
    render()
end

-- Ouvrir le dashboard SANS commande : entrée dans le menu Outils (Q -> onglet Options/Utilities) + concommand.
concommand.Add("ww2_sb_dashboard", function() net.Start("WW2_Dashboard_Request"); net.SendToServer() end)

hook.Add("PopulateToolMenu", "WW2_SB_DashboardTool", function()
    spawnmenu.AddToolMenuOption("Utilities", "Soldbuch 7AC", "ww2_sb_dashboard_opt", "Dashboard admin", "", "", function(panel)
        if not IsValid(panel) then return end
        panel:ClearControls()
        panel:Help("Ouvre le dashboard d'administration du Soldbuch (staff).")
        local b = panel:Button("Ouvrir le dashboard admin")
        b.DoClick = function() net.Start("WW2_Dashboard_Request"); net.SendToServer() end
    end)
end)

--======================================================================
-- LIVRET PRINCIPAL
--======================================================================

-- appelé par les pages du livret (cl_soldbuch.lua)
WW2_SB.OpenReportDialog = OpenReportDialog

