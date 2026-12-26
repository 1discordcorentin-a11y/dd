-- oink.industries
-- lua source: addons/soldbuch/lua/ww2_soldbuch/cl_soldbuch.lua
--[[ ============================================================================
    PAPIERS MILITAIRES — cl_soldbuch.lua  (CLIENT — aides communes)
    ----------------------------------------------------------------------------
    Photo d'identité (DModelPanel) et feuilles annexes (rapports, formations, détails) partagées avec
    cl_soldbuch_outils.lua (WW2_SB._Partage). Le livret lui-même est dans cl_papiers.lua (refonte du 30/11/2026 :
    3 onglets au lieu de 14 pages ; les pages d'armes, d'équipement et la couverture à l'écran sont retirées).
============================================================================ ]]

WW2_SB = WW2_SB or {}
local R  = WW2_SB.R
local U  = WW2_SB.UI
local F  = WW2_SB.F

----------------------------------------------------------------------
-- PHOTO (DModelPanel) — pose idle correcte (fini le T-pose)
----------------------------------------------------------------------
function WW2_SB.CreatePhoto(parent, model)
    local pnl = vgui.Create("DModelPanel", parent)
    pnl:SetModel(model or "models/player/kleiner.mdl")
    pnl:SetFOV(36)
    pnl:SetAmbientLight(Color(150,150,150))
    pnl:SetDirectionalLight(BOX_FRONT, Color(255,255,255))
    pnl:SetDirectionalLight(BOX_TOP, Color(190,190,190))
    pnl:SetDirectionalLight(BOX_RIGHT, Color(120,120,120))
    pnl:SetDirectionalLight(BOX_LEFT, Color(90,90,90))

    local function FindIdle(e)
        local seq = e:LookupSequence("idle_all_01")
        if seq < 0 then seq = e:LookupSequence("idle_unarmed") end
        if seq < 0 then seq = e:LookupSequence("idle_subtle") end
        if seq < 0 then seq = e:LookupSequence("idle") end
        if seq < 0 then seq = e:SelectWeightedSequence(ACT_IDLE) end
        return seq
    end

    local ent = pnl:GetEntity()
    if IsValid(ent) then
        local s = FindIdle(ent)
        if s and s >= 0 then ent:SetSequence(s) end
    end

    -- Le modele regarde +X (yaw=0). On place la camera DEVANT lui (en +X),
    -- donc on voit la FACE. Un leger 3/4 via un petit yaw.
    function pnl:LayoutEntity(e)
        if not IsValid(e) then return end
        e:SetAngles(Angle(0, 15, 0))   -- presque face, tres leger 3/4
        local s = FindIdle(e)
        if s and s >= 0 then e:SetSequence(s) end
        e:SetCycle(0.05)
        e:SetPlaybackRate(0)
        self:RunAnimation()
    end

    -- Cadrage tete+buste apres chargement des bones.
    timer.Simple(0.1, function()
        if not IsValid(pnl) then return end
        local e = pnl:GetEntity()
        if not IsValid(e) then return end
        e:SetupBones()
        local head = e:LookupBone("ValveBiped.Bip01_Head1")
        local hpos
        if head then hpos = e:GetBonePosition(head) end
        if hpos then
            -- camera DEVANT le visage (le modele regarde +X) : x positif
            pnl:SetCamPos(hpos + Vector(42, -6, 2))
            pnl:SetLookAt(hpos + Vector(0, 0, -4))
        else
            pnl:SetCamPos(Vector(42, -6, 64))
            pnl:SetLookAt(Vector(0, 0, 60))
        end
    end)

    pnl.PaintOver = function(self, w, h)
        surface.SetDrawColor(0,0,0,35); surface.DrawOutlinedRect(0,0,w,h,2)
        surface.SetDrawColor(255,255,255,8)
        for i=1,h,4 do surface.DrawLine(0,i,w,i) end
    end
    return pnl
end

----------------------------------------------------------------------
-- 10/11 : fenêtres refaites avec LimuleLib v3. Le cadre, les boutons, les champs et les listes viennent de la lib
-- (outils communs : cl_soldbuch_ui.lua, table K) ; les pages et les feuilles restent du papier écrit à l'encre.
-- Retirés : l'ancienne fenêtre sombre (HeaderFrame, Btn, StyledEntry), jamais ouverte, les replis Derma
-- (DFrame, Derma_Query, Derma_StringRequest) et tout appel à LimuleLib (v2).
----------------------------------------------------------------------
local K = WW2_SB.K
local ENCRES = K.P             -- encres fixes du papier (les mêmes objets à chaque dessin)
local PAPER_ACCENT = ENCRES.sepia     -- encre rouge-sépia (tampon), neutre entre les camps
local ADMIN_ACCENT = ENCRES.ardoise   -- bleu-ardoise administratif : outils de gestion

--======================================================================
-- FEUILLES ANNEXES (rapports, formations, détails)
--======================================================================

--[[ Feuille de papier dans un cadre de la lib (K.Feuille). `key` = une seule fenêtre par clé : recliquer ramène la
     feuille ouverte devant au lieu d'en empiler une autre, et une saisie en cours n'est jamais détruite.
     Rend (fen, reused) : si reused, l'appelant sort tout de suite (fen vaut nil sans la lib : rien ne s'ouvre).
     Le contenu se pose dans fen.contenu, aux coordonnées de la feuille d'origine. ]]
local function PaperPopup(w, h, title, sub, key, icone)
    local L = K.UIv3()
    if not L then K.SansLib() return nil, true end
    return K.Feuille(L, w, h, title, sub, key, icone)
end

-- Champ « encre sur papier » : LimuleUIEntry de la lib (K.Champ).
local function PaperEntry(parent, multiline)
    return K.Champ(K.UIv3(), parent, multiline)
end

-- Bouton sur le papier : LimuleUIButton teinté à l'encre. kind = "send" (vert), "danger" (rouge), "admin" (ardoise).
local function PaperButton(parent, text, kind, icone, apres)
    local b = K.BoutonPapier(K.UIv3(), parent, text, kind)
    if icone then b:SetIcon(icone, apres) end
    return b
end

-- Libellé de champ imprimé (capitales encre douce + petit tiret accent), façon en-tête de champ des pages.
local function PaperLabel(parent, text, x, y, accent)
    local ac = accent or PAPER_ACCENT
    local l = vgui.Create("Panel", parent); l:SetPos(x, y); l:SetSize(400, 16)
    l.Paint = function(self, w, h)
        draw.SimpleText(WW2_SB.Upper(text), F.Label, 0, 0, U.InkSoft(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(ac.r, ac.g, ac.b, 170); surface.DrawRect(0, 14, 16, 1)
    end
    return l
end

-- [B2] Détail (lecture seule) d'un élément de liste : feuille papier + corps qui défile.
function WW2_SB.DetailPopup(title, sub, body, ctx)
    -- Clé sur le `ctx` (unique par document : "warn:3", "conviction:1"…) et NON sur le titre : celui-ci est le
    -- libellé de la SECTION (« Avertissements », « Condamnation »), identique pour toutes les entrées d'une liste.
    local fen, reused = PaperPopup(460, 470, title or "Détail", sub or "",
        "detail:" .. tostring(ctx or title or ""))
    if reused then return fen end
    local frame = fen.contenu
    WW2_SB.MakeFloating(fen, 2)   -- on lit en marchant ; clic droit = fermer (après le livret)
    local scroll = K.Defile(frame)
    scroll:SetPos(20, 82); scroll:SetSize(422, 368)
    local lines = R.Wrap(WW2_SB.Clean(body, "—"), F.Body, 400)
    local lbl = vgui.Create("Panel", scroll); lbl:Dock(TOP); lbl:SetTall(#lines * 20 + 12)
    lbl.Paint = function(self, w, h)
        for i, ln in ipairs(lines) do draw.SimpleText(ln, F.Body, 4, 4 + (i-1)*20, U.Ink(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
    end
    WW2_SB.AttachSign(frame, ctx)   -- [SIG] couche de signature au-dessus du texte (via le contexte du livret)
    return fen
end

-- [PV] Détail d'un RAPPORT structuré : titre = objet, corps = champs méta (date/lieu/blessure) + bloc.
-- Gère aussi les entrées LEGACY (ancien {text}) via `rep.text`.
function WW2_SB.DetailPopupReport(kind, titleWord, rep, ctx)
    local title = WW2_SB.Clean(rep.title, "")
    local parts = {}
    for _, f in ipairs(WW2_SB.REPORT_FIELDS[kind] or {}) do
        if f.id ~= "title" and f.id ~= "body" then
            local v = WW2_SB.Clean(rep[f.id], "")
            if v ~= "" then parts[#parts + 1] = f.label .. " : " .. v end
        end
    end
    local head = table.concat(parts, "\n")
    local body = WW2_SB.Clean(rep.body or rep.text, "")
    WW2_SB.DetailPopup(title ~= "" and title or (titleWord or "Rapport"),
        (rep.by or "?") .. "  ·  " .. (rep.date or ""),
        (head ~= "" and (head .. "\n\n") or "") .. body, ctx)
end

----------------------------------------------------------------------
-- [Formation Part 1] Feuille PAGINÉE (une page à la fois) + détail de spécialité + validation formateur.
----------------------------------------------------------------------
local function DocHeading(host, text)
    local p = vgui.Create("Panel", host); p:Dock(TOP); p:SetTall(26); p:DockMargin(0, 4, 0, 6)
    p.Paint = function(self, w, h)
        draw.SimpleText(WW2_SB.Upper(text), F.SubHead, 0, 2, U.Ink())
        surface.SetDrawColor(PAPER_ACCENT.r, PAPER_ACCENT.g, PAPER_ACCENT.b, 200); surface.DrawRect(0, h-4, 42, 2)
    end
end
local function DocText(host, text)
    local lines = R.Wrap(WW2_SB.Clean(text, ""), F.Body, 380)
    local p = vgui.Create("Panel", host); p:Dock(TOP); p:SetTall(#lines * 20 + 6); p:DockMargin(0, 0, 0, 6)
    p.Paint = function(self, w, h) for i, ln in ipairs(lines) do draw.SimpleText(ln, F.Body, 2, 2 + (i-1)*20, U.Ink()) end end
end

-- pages = liste de fns render(scroll). Affiche UNE page ; boutons Précédent / Suivant ; indicateur « x / n ».
function WW2_SB.OpenPagedPopup(w, h, title, pages)
    local fen, reused = PaperPopup(w, h, title, "", "paged:" .. tostring(title or ""))
    if reused then return fen end
    local frame = fen.contenu
    WW2_SB.MakeFloating(fen, 2)
    local cur = 1
    local scroll = K.Defile(frame); scroll:SetPos(20, 80); scroll:SetSize(w - 40, h - 80 - 46)
    local prev  = PaperButton(frame, "Précédent", nil, "caret-left"); prev:SetPos(20, h - 40); prev:SetSize(130, 30)
    local nextb = PaperButton(frame, "Suivant", nil, "caret-right", true); nextb:SetPos(w - 150, h - 40); nextb:SetSize(130, 30)
    local ind = vgui.Create("Panel", frame); ind:SetPos(w/2 - 40, h - 40); ind:SetSize(80, 30)
    local function show(i)
        cur = math.Clamp(i, 1, #pages); scroll:Clear(); pages[cur](scroll)
        prev:SetVisible(cur > 1); nextb:SetVisible(cur < #pages)
    end
    ind.Paint = function(self, ww, hh)
        if #pages > 1 then draw.SimpleText(cur .. " / " .. #pages, F.Label, ww/2, hh/2, U.InkSoft(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
    end
    prev.DoClick = function() show(cur - 1) end
    nextb.DoClick = function() show(cur + 1) end
    show(1)
    return fen
end

-- Détail d'une spécialité. `meta` = {by,date,…} si évaluée.
function WW2_SB.OpenFormationDetail(spec, meta)
    if not spec then return end
    -- [revue] formation EFFECTUÉE = on montre JUSTE le résultat + l'évaluation (plus la grille des 8 critères).
    -- Clé = spécialité + auteur/date de l'évaluation : sans le second terme, la fiche du joueur A
    -- restait affichée quand on ouvrait celle du joueur B pour la même spécialité.
    local fen, reused = PaperPopup(460, 380, spec.name, spec.sub or "",
        "formdetail:" .. tostring(spec and spec.id or "") .. ":" ..
        tostring((istable(meta) and (tostring(meta.by or "") .. tostring(meta.date or ""))) or ""))
    if reused then return fen end
    local frame = fen.contenu
    WW2_SB.MakeFloating(fen, 2)
    local host = K.Defile(frame); host:SetPos(20, 76); host:SetSize(420, 286)
    local sv = vgui.Create("Panel", host); sv:Dock(TOP); sv:SetTall(meta and 44 or 24); sv:DockMargin(0, 0, 0, 6)
    sv.Paint = function(self, w, h)
        if meta then
            local ok = (meta.result == "validée"); local col = ok and U.Success() or U.Danger()
            draw.SimpleText((ok and "VALIDÉE" or "REFUSÉE") .. ("  ·  %.1f/5"):format(tonumber(meta.moyenne) or 0), F.SubHead, 2, 2, col)
            draw.SimpleText("Évaluée par " .. WW2_SB.Clean(meta.by, "—") .. "  ·  " .. WW2_SB.Clean(meta.date, "—"), F.Small, 2, 25, U.InkSoft())
        else draw.SimpleText("Formation non acquise", F.Small, 2, 4, U.InkFaint()) end
    end
    DocHeading(host, "Objectif")
    DocText(host, spec.desc)
    if meta and WW2_SB.Clean(meta.appreciation, "") ~= "" then
        DocHeading(host, "Appréciation générale")
        DocText(host, meta.appreciation)
    end
end

-- Ligne « à évaluer » des deux listes ci-dessous : carte papier cliquable. La lib est prise une fois, à la
-- création (la feuille qui porte la carte ne s'ouvre pas sans elle).
local function CarteEvaluer(scroll, nom, sous, clic)
    local L = K.UIv3()
    if not L then return end
    local card = vgui.Create("DButton", scroll); card:Dock(TOP); card:DockMargin(0, 0, 6, 8); card:SetTall(52); card:SetText("")
    card.Paint = function(self, w, h)
        K.Ligne(L, w, h, self:IsHovered(), nil, PAPER_ACCENT)
        draw.SimpleText(nom, F.Body, 12, 8, U.Ink())
        draw.SimpleText(sous, F.Small, 12, 28, U.InkSoft())
        draw.SimpleText("Évaluer", F.Label, w-30, h/2, U.Success(), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        L.DrawIcon("caret-right", w-18, h/2, 14, ENCRES.vert)
        return true
    end
    card.DoClick = function() L.Sound("click"); clic() end
end

-- Le FORMATEUR choisit une spécialité à valider pour la cible (le serveur refuse les doublons) -> ouvre la grille.
function WW2_SB.OpenFormationValidate(target, allowed)
    if not IsValid(target) then return end
    local fen, reused = PaperPopup(440, 520, "Formation — choisir une spécialité", "Cible : " .. target:Nick(), "formvalid:" .. (IsValid(target) and target:EntIndex() or 0))
    if reused then return fen end
    local frame = fen.contenu
    WW2_SB.MakeFloating(fen, 2)
    PaperLabel(frame, "Spécialités que tu peux former", 20, 78)
    local scroll = K.Defile(frame); scroll:SetPos(20, 98); scroll:SetSize(400, 400)
    for wire, id in ipairs(WW2_SB.FORMATION_WIRE) do
      if not allowed or allowed[id] then
        local def = WW2_SB.FORMATION_BYID[id]
        CarteEvaluer(scroll, def.name, def.sub or "", function()
            fen.Fermer(true); WW2_SB.OpenFormationGrid(target, def, wire)
        end)
      end
    end
end

-- Choix du GRADE à former -> ouvre la fiche.
function WW2_SB.OpenGradeValidate(target, allowed)
    if not IsValid(target) then return end
    local fen, reused = PaperPopup(440, 520, "Formation de grade — choisir", "Cible : " .. target:Nick(), "gradevalid:" .. (IsValid(target) and target:EntIndex() or 0))
    if reused then return fen end
    local frame = fen.contenu
    WW2_SB.MakeFloating(fen, 2)
    PaperLabel(frame, "Grades que tu peux former", 20, 78)
    local scroll = K.Defile(frame); scroll:SetPos(20, 98); scroll:SetSize(400, 400)
    for wire, id in ipairs(WW2_SB.GRADE_WIRE) do
      if not allowed or allowed[id] then
        local def = WW2_SB.GRADE_BYID[id]
        CarteEvaluer(scroll, def.grade, (def.sub or "") .. (def.auto and "  ·  auto" or ""), function()
            fen.Fermer(true); WW2_SB.OpenGradeFiche(target, def, wire)
        end)
      end
    end
end

-- Manuel de grade paginé (consultable dans le livret) : objectif, une page par section, + la fiche si validée.
function WW2_SB.OpenGradeManual(spec, meta)
    if not spec then return end
    local pages = {}
    pages[#pages + 1] = function(host)
        local st = vgui.Create("Panel", host); st:Dock(TOP); st:SetTall(20)
        st.Paint = function(self, w, h) draw.SimpleText((spec.sub or "") .. (spec.auto and "  ·  auto-promotion" or ""), F.Small, 2, 2, U.InkSoft()) end
        local sv = vgui.Create("Panel", host); sv:Dock(TOP); sv:SetTall(meta and 22 or 20); sv:DockMargin(0, 0, 0, 6)
        sv.Paint = function(self, w, h)
            if meta then
                local ok = (meta.result == "validée")
                draw.SimpleText((ok and "VALIDÉE" or "REFUSÉE") .. ("  ·  %.1f/5  ·  "):format(tonumber(meta.moyenne) or 0) .. WW2_SB.Clean(meta.by, "—") .. "  ·  " .. WW2_SB.Clean(meta.date, "—"), F.Small, 2, 3, ok and U.Success() or U.Danger())
            else draw.SimpleText("Formation de grade non acquise", F.Small, 2, 3, U.InkFaint()) end
        end
        DocHeading(host, "Objectif")
        DocText(host, spec.desc)
    end
    -- [revue] le GUIDE (spec.manual) ne s'affiche QUE si la formation n'est pas encore acquise (référence pour
    -- préparer). Une fois EFFECTUÉE, on ne montre que le compte-rendu (page 1) + la fiche de validation.
    if not meta then
        for _, m in ipairs(spec.manual or {}) do
            local sec = m
            pages[#pages + 1] = function(host) DocHeading(host, sec.title); DocText(host, sec.body) end
        end
    end
    if meta then
        pages[#pages + 1] = function(host)
            DocHeading(host, "Fiche de validation")
            for i, s in ipairs(spec.steps) do
                local isScore = (s.kind == "score")
                local ck  = meta.stepChecks and meta.stepChecks[i]
                local sco = meta.stepScores and meta.stepScores[i]
                local com = (meta.stepComments and WW2_SB.Clean(meta.stepComments[i], "")) or ""
                local row = vgui.Create("Panel", host); row:Dock(TOP); row:SetTall(18 + (com ~= "" and 16 or 0)); row:DockMargin(0, 0, 0, 3)
                row.Paint = function(self, w, h)
                    local wl = R.Wrap(s.label, F.Tiny, w - 52)
                    draw.SimpleText(wl[1] or s.label, F.Tiny, 2, 1, U.InkSoft())
                    if isScore then
                        draw.SimpleText(tostring(sco or 0) .. "/5", F.Small, w - 2, 0, U.Ink(), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                    else
                        draw.SimpleText(ck and "[X]" or "[ ]", F.Small, w - 2, 0, ck and U.Success() or U.Danger(), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                    end
                    if com ~= "" then draw.SimpleText("« " .. com .. " »", F.Tiny, 12, 15, U.InkSoft()) end
                end
            end
            DocHeading(host, "Notation globale")
            for i, g in ipairs(spec.globals) do
                local sco = meta.globalScores and meta.globalScores[i]
                local row = vgui.Create("Panel", host); row:Dock(TOP); row:SetTall(18)
                row.Paint = function(self, w, h)
                    draw.SimpleText(g, F.Tiny, 2, 2, U.InkSoft())
                    draw.SimpleText(tostring(sco or 0) .. "/5", F.Small, w - 2, 1, U.Ink(), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                end
            end
            if WW2_SB.Clean(meta.appreciation, "") ~= "" then DocHeading(host, "Appréciation"); DocText(host, meta.appreciation) end
        end
    end
    WW2_SB.OpenPagedPopup(470, 486, spec.grade, pages)
end

-- [08/11] Partagé avec cl_soldbuch_outils.lua (formations, décorations, dialogues staff, tableau de bord) : le fichier
-- dépassait la limite d'envoi de GMod (64 Ko compressés, « Refusing to send autorefreshed Lua file »), il est coupé en deux.
WW2_SB._Partage = { R = R, U = U, F = F, PAPER_ACCENT = PAPER_ACCENT, ADMIN_ACCENT = ADMIN_ACCENT, PaperPopup = PaperPopup, PaperEntry = PaperEntry, PaperButton = PaperButton, PaperLabel = PaperLabel, DocHeading = DocHeading, DocText = DocText }

