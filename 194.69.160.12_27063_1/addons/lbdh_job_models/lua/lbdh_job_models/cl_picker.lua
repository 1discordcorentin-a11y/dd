-- oink.industries
-- lua source: addons/lbdh_job_models/lua/lbdh_job_models/cl_picker.lua
--[[---------------------------------------------------------------------------
    LBDH — Playermodels des jobs · sélecteur visuel. CLIENT.
    ---------------------------------------------------------------------------
    Ouverture : lbdh_jobmodels (console) ou !pmjobs (chat). Superadmin.

    Refait le 10/11 avec les composants de LimuleLib v3 seulement (sa demande :
    « il faut les refaire avec la lib v3, pas simplement les convertir ») :
      - les deux recherches sont des champs de la lib (LimuleUIEntry), les deux
        listes des LimuleUIScroll, la grille des tenues un LimuleUIGrid ;
      - « Sélectionnées seulement » est un LimuleUIToggle, les boutons des
        LimuleUIButton, la croix un LimuleUIIconButton ;
      - le cadre, les cartes et les textes sont dessinés par UI.RoundRect,
        UI.DrawIcon, UI.TextMid et UI.TextMidFit, couleurs lues dans UI.Colors au
        dessin, tailles en UI.S, polices en UI.Font aux tailles sûres (13, 14, 20) ;
      - les retours passent par Limule.Notify.Show (ici) et Limule.Notify (serveur).
    Avant : fenêtre, boutons, champs, étiquettes et polices de LimuleLib v2.
    Sans la lib v3, la commande répond dans le chat.

    Même disposition qu'avant. Jobs à gauche (recherche, catégories, nombre de
    tenues de chaque job), catalogue de tenues à droite avec un aperçu 3D par
    tenue : on clique une carte pour l'ajouter ou la retirer du job sélectionné.
    En bas, « Tenues d'origine » rend au job sélectionné les tenues de jobs.lua et
    « Enregistrer » envoie le tout. Rien n'est envoyé avant « Enregistrer ».

    Écrit dans la même config que l'éditeur générique, par messages net directs
    (sv_open.lua) : l'ouverture redemande l'état au serveur, « Enregistrer » reçoit
    en retour l'état enregistré et un message vert, ou rouge avec la cause.

    Les DModelPanel sont créés à la demande, seulement quand la carte entre dans
    la zone visible, et masqués quand elle en sort : sans ça, ouvrir un job avec
    200 tenues précacherait 200 modèles d'un coup et ferait décrocher le client.
    (L'aperçu 3D reste un DModelPanel : la lib n'a pas de composant pour ça.)
-----------------------------------------------------------------------------]]

local JM = LBDH.JobModels

local COL_TAG = Color(210, 160, 50)

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUIToggle", "LimuleUIGrid" }
local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.Font and UI.DrawIcon and UI.S
        and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Mix and UI.Alpha and UI.Anim and UI.Sound) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

--- Retour d'action : notification de LimuleLib v3 si elle tourne, sinon le chat.
--- `genre` : "INFO", "SUCCESS", "WARN" ou "ERROR" (clés de Limule.NOTIFY).
local function Notifier(texte, genre, duree)
    local L = Limule
    if L and L.Booted and not L.BootError and L.Notify and L.Notify.Show and L.NOTIFY then
        L.Notify.Show(texte, L.NOTIFY[genre] or L.NOTIFY.INFO, duree)
    else
        chat.AddText(COL_TAG, "[Tenues] ", color_white, texte)
    end
end
JM.Notifier = Notifier

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Le texte d'attente d'un
     champ lui échappe (le moteur le dessine lui-même) : on le traduit ici. ]]
local function Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

--[[ Nom d'un job sans le symbole de camp en tête (✠, ✪) : Manrope ne les a pas, ils sortent en petit rectangle.
     Même remède que le menu des spawns. Traduit d'abord : la version anglaise connaît le nom entier, symbole compris. ]]
local function NomAffiche(nom)
    local brut = tostring(nom or "")
    local s = Tr(brut)
    for _ = 1, 3 do
        local t = string.gsub(s, "^[\226-\239][\128-\191][\128-\191]%s*", "")
        if t == s then break end
        s = t
    end
    s = string.Trim(s)
    return s ~= "" and s or brut
end

--[[ Dossier d'une tenue coupé par le DÉBUT : la fin du chemin (corps, grade, langue) distingue les tenues, le
     début (« hts/comradebear/… ») est le même pour tout un pack. Retire des dossiers de tête jusqu'à tenir. ]]
local function CouperDebut(UI, texte, police, largeur)
    if UI.TextW(texte, police) <= largeur then return texte end
    local reste = texte
    while true do
        local suite = string.match(reste, "^[^/]*/(.+)$")
        if not suite then break end
        reste = suite
        if UI.TextW("…/" .. reste, police) <= largeur then return "…/" .. reste end
    end
    return (UI.Ellipsis and UI.Ellipsis(reste, police, largeur)) or reste
end

-- Carte d'une tenue à 1080p (la grille élargit un peu les cartes pour remplir la rangée).
local CARTE_W, CARTE_H = 158, 214

-- Budget de création de DModelPanel par frame : au-delà, on attend la suivante.
local BUDGET_PAR_FRAME = 2
local budgetFrame, budgetReste = -1, 0

local function PrendreBudget()
    local f = FrameNumber()
    if f ~= budgetFrame then
        budgetFrame, budgetReste = f, BUDGET_PAR_FRAME
    end
    if budgetReste <= 0 then return false end
    budgetReste = budgetReste - 1
    return true
end

-- Cadre la caméra sur le corps entier plutôt que sur le centre du monde :
-- beaucoup de playermodels ont une origine aux pieds et sortiraient du cadre.
local function CadrerModele(mdl)
    local ent = mdl:GetEntity()
    if not IsValid(ent) then return end

    local seq = ent:LookupSequence("idle_all_01")
    if not seq or seq < 0 then seq = ent:LookupSequence("idle_subtle") end
    if seq and seq >= 0 then ent:ResetSequence(seq) end

    local mn, mx = ent:GetRenderBounds()
    local center = (mn + mx) * 0.5
    local size = math.max(mx:Distance(mn), 16)

    mdl:SetCamPos(center + Vector(size * 0.62, size * 0.30, size * 0.06))
    mdl:SetLookAt(center)
end

--- Carte d'une tenue : aperçu 3D, nom du fichier, dossier, état sélectionné.
--- `zone` est la liste qui défile (sert à savoir si la carte est à l'écran).
local function Carte(UI, parent, zone, path, estChoisie, basculer)
    local S = UI.S
    local carte = vgui.Create("DButton", parent)
    carte:SetText("")
    carte:SetSize(S(CARTE_W), S(CARTE_H))

    local nom = string.StripExtension(string.GetFileFromFilename(path))
    local dossier = string.GetPathFromFilename(string.sub(path, 8)) or ""
    dossier = string.gsub(dossier, "/$", "")

    local bas = S(46) -- bandeau du nom et du dossier, sous l'aperçu
    local dossierCourt, dossierW -- dossier coupé à la largeur de la carte (refait si elle change)

    carte.Paint = function(s, w, h)
        local C = UI.Colors
        local on = estChoisie()
        local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
        local r = S(8)

        if on then
            UI.RoundRect(0, 0, w, h, r, C.Accent)
            UI.RoundRect(S(2), S(2), w - S(4), h - S(4), r - S(2), UI.Mix(C.Surface2, C.Accent, 0.12))
        else
            UI.RoundRect(0, 0, w, h, r, UI.Mix(C.Line, C.Accent, 0.6 * hov))
            UI.RoundRect(1, 1, w - 2, h - 2, r - 1, UI.Mix(C.Surface2, C.Surface3, hov))
        end
        -- fond de l'aperçu 3D
        UI.RoundRect(S(6), S(6), w - S(12), h - S(6) - bas, S(6), C.Surface1)

        UI.TextMidFit(s, nom, UI.Font(13, 600), w / 2, h - S(31), w - S(16), on and C.Accent or C.Text, TEXT_ALIGN_CENTER)
        local f13 = UI.Font(13, 500)
        if dossierW ~= w then
            dossierW, dossierCourt = w, CouperDebut(UI, dossier, f13, w - S(16))
        end
        UI.TextMid(dossierCourt, f13, w / 2, h - S(14), C.Text3, TEXT_ALIGN_CENTER)
        -- dossier coupé : le chemin entier en info-bulle
        if dossierCourt ~= dossier and UI.TipZone then
            UI.TipZone(s, S(8), h - S(24), w - S(16), S(20), dossier)
        end
        return true
    end

    -- la coche passe par-dessus l'aperçu 3D
    carte.PaintOver = function(_, w)
        if not estChoisie() then return end
        local C = UI.Colors
        local r = S(10)
        UI.RoundRect(w - S(10) - r * 2, S(10), r * 2, r * 2, r, C.Accent)
        UI.DrawIcon("check", w - S(10) - r, S(10) + r, 14, C.OnAccent or C.Surface1, "bold")
    end

    carte.DoClick = function()
        basculer()
        UI.Sound(estChoisie() and "add" or "remove")
    end

    -- la grille règle la largeur de la carte : l'aperçu suit
    carte.PerformLayout = function(s, w, h)
        if IsValid(s.Apercu) then
            s.Apercu:SetPos(S(6), S(6))
            s.Apercu:SetSize(w - S(12), h - S(6) - bas)
        end
    end

    -- Création différée de l'aperçu : uniquement quand la carte est à l'écran.
    carte.Think = function(s)
        if not IsValid(zone) then return end

        local _, cy = s:LocalToScreen(0, 0)
        local _, vy = zone:LocalToScreen(0, 0)
        local vh = zone:GetTall()
        local visible = (cy + s:GetTall() > vy - S(120)) and (cy < vy + vh + S(120))

        if visible and not s.Apercu then
            if not PrendreBudget() then return end

            local mdl = vgui.Create("DModelPanel", s)
            mdl:SetPos(S(6), S(6))
            mdl:SetSize(s:GetWide() - S(12), s:GetTall() - S(6) - bas)
            mdl:SetModel(path)
            mdl:SetFOV(26)
            mdl:SetMouseInputEnabled(false)
            mdl.LayoutEntity = function(self, ent)
                if s:IsHovered() then
                    self:RunAnimation()
                    ent:SetAngles(Angle(0, (RealTime() * 45) % 360, 0))
                else
                    ent:SetAngles(Angle(0, 35, 0))
                end
            end
            CadrerModele(mdl)
            s.Apercu = mdl
        elseif s.Apercu and IsValid(s.Apercu) and s.Apercu:IsVisible() ~= visible then
            s.Apercu:SetVisible(visible)
        end
    end

    return carte
end

-- Lit une config compressée envoyée par sv_open.lua. nil si absente ou illisible
-- (un serveur plus ancien envoie un Open vide : on retombe alors sur la synchro).
local function readConfig()
    local size = net.ReadUInt(32)
    if not size or size <= 0 or size > 60000 then return nil end

    local json = util.Decompress(net.ReadData(size) or "")
    local cfg = json and util.JSONToTable(json)
    return istable(cfg) and cfg or nil
end

-- Config « jobmodels » de la page Réglages LBDH (LimuleLib v2, gardée telle quelle le 10/11 : décision globale à
-- venir). nil si elle n'est pas là.
local function ConfigV2()
    return LimuleLib and LimuleLib.ServerConfig or nil
end

-- Adopte l'état du serveur comme config locale : l'éditeur générique, le F4 et
-- le vestiaire suivent, même si la synchro StreamNet n'est jamais arrivée.
local function adoptServerConfig(cfg)
    local SC = ConfigV2()
    local def = SC and SC.GetAll and SC.GetAll()["jobmodels"]
    if not def then return end

    def._values = cfg
    if def.onApply then
        local ok, err = pcall(def.onApply, cfg)
        if not ok then ErrorNoHalt("[LBDH] jobmodels:adopt : " .. tostring(err) .. "\n") end
    end
end

--- Envoie les tenues (et, depuis l'éditeur générique, les dossiers balayés) au
--- serveur. false (et message rouge) si l'envoi est impossible.
function JM.SendSave(models, roots)
    if util.NetworkStringToID("LBDH.JobModels.Save") == 0 then
        Notifier("Le serveur n'a pas chargé l'addon des playermodels. Change de map.", "ERROR", 6)
        return false
    end

    local data = util.Compress(util.TableToJSON({ Models = models or {}, Roots = roots }) or "")
    if not data or #data > 60000 then
        Notifier("Trop de tenues pour un seul envoi : rien n'a été enregistré.", "ERROR", 6)
        return false
    end

    net.Start("LBDH.JobModels.Save")
        net.WriteUInt(#data, 32)
        net.WriteData(data, #data)
    net.SendToServer()
    return true
end

--- Demande l'état au serveur ; il répond par LBDH.JobModels.Open.
function JM.RequestPicker()
    if util.NetworkStringToID("LBDH.JobModels.Request") == 0 then
        Notifier("Le serveur n'a pas chargé l'addon des playermodels. Change de map.", "ERROR", 6)
        return
    end

    net.Start("LBDH.JobModels.Request")
    net.SendToServer()
end

local HOOK_ECHAP = "LBDH.JobModels.Picker"

--- Ouvre le sélecteur sur l'état `serverCfg` (celui que le serveur vient d'envoyer).
--- `etat` : l'état d'une fenêtre déjà ouverte, quand elle se refait à une autre échelle.
function JM.OpenPicker(serverCfg, etat)
    if not LocalPlayer():IsSuperAdmin() then
        Notifier("Réservé aux superadmins.", "ERROR", 4)
        return
    end

    local UI = UIv3()
    if not UI then
        chat.AddText(COL_TAG, "[Tenues] ", color_white, "Le menu demande LimuleLib v3.")
        return
    end

    local E = etat
    if not E then
        local SC = ConfigV2()
        local cfg = serverCfg or (SC and SC.Get and SC.Get("jobmodels"))
        if not cfg then
            Notifier("Config des playermodels pas encore chargée.", "ERROR", 4)
            return
        end
        -- Copie de travail : rien n'est envoyé au serveur avant « Enregistrer ».
        E = { working = table.Copy(cfg.Models or {}), rechercheJob = "", rechercheTenue = "", seulement = false }
    end

    if IsValid(JM.Picker) then JM.Picker:Remove() end

    local jobs = JM.JobList()
    local catalogue = JM.Paths()
    if not E.job then E.job = jobs[1] and jobs[1].name end

    -- Tenues d'origine : l'instantané de jobs.lua pris avant toute application
    -- de la config, pas l'état courant de RPExtraTeams (qui a déjà pu être
    -- écrasé par une édition précédente).
    local origine = JM._Baseline or {}
    local working = E.working
    local listeVide = {}

    -- Lecture seule : appelée depuis les Paint, elle ne doit rien modifier.
    local function modelsOf(nom)
        return working[nom] or origine[nom] or listeVide
    end

    -- Prend possession de la liste d'un job avant de la modifier.
    local function claim(nom)
        if not working[nom] then working[nom] = table.Copy(origine[nom] or {}) end
        return working[nom]
    end

    local function isOn(nom, path)
        return table.HasValue(modelsOf(nom), path)
    end

    local function toggle(nom, path)
        local list = claim(nom)
        for i, p in ipairs(list) do
            if p == path then
                table.remove(list, i)
                return
            end
        end
        list[#list + 1] = path
        table.sort(list)
    end

    ---------------------------------------------------------------------------
    -- Mesures (repère 1920x1080)
    ---------------------------------------------------------------------------

    local S = UI.S
    local Minus = (Limule.String and Limule.String.Lower) or string.lower
    local pad, ecart = S(20), S(12)
    local W = math.min(S(1520), ScrW() - S(40))
    local H = math.min(S(940), ScrH() - S(40))
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    -- trois zones sous l'en-tête : carte des jobs, carte des tenues, barre du bas
    local hautY = by + S(80)
    local basH = S(38)
    local basY = by + H - pad - basH
    local carteH = basY - ecart - hautY
    local gaucheW = math.min(S(360), math.floor((W - 2 * pad - ecart) * 0.36))
    local droiteW = W - 2 * pad - ecart - gaucheW
    local gx = bx + pad
    local dx = gx + gaucheW + ecart

    -- carte des jobs : recherche, liste
    local jlx, jly, jlw = gx + S(12), hautY + S(12) + S(34) + S(8), gaucheW - S(24)
    local jlh = carteH - S(12) - S(34) - S(8) - S(12)

    -- carte des tenues : job et nombre de tenues, outils (filtre, interrupteur), grille
    local titreCY = hautY + S(24)
    local outilsY = hautY + S(44)
    local f13 = UI.Font(13, 500)
    local seulW = UI.TextW("Sélectionnées seulement", f13)
    local seulX = dx + droiteW - S(14) - seulW
    local toggleX = seulX - S(10) - S(40)
    local grx, gry, grw = dx + S(12), outilsY + S(34) + S(10), droiteW - S(24)
    local grh = carteH - (gry - hautY) - S(12)

    local nJobs, nCartes = 0, 0
    local listeJobs, grille, zoneGrille, origineBtn
    local RemplirJobs, RemplirGrille

    ---------------------------------------------------------------------------
    -- Fenêtre : plein écran, le voile couvre le jeu, la boîte est centrée dedans
    ---------------------------------------------------------------------------

    local fr = vgui.Create("EditablePanel")
    JM.Picker = fr
    fr.etat = E
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.16, 0)

    local function Fermer()
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        UI.Sound("close")
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end
    fr.Fermer = Fermer

    local function Cadre(C, x, y, w, h)
        UI.RoundRect(x, y, w, h, S(10), C.Line)
        UI.RoundRect(x + 1, y + 1, w - 2, h - 2, S(10) - 1, C.Surface2)
    end

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        -- voile : la couleur du thème, à l'opacité des autres menus LBDH (celle de la lib est plus dense)
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("coat-hanger", bx + pad + r, by + pad + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Playermodels des jobs", UI.Font(20, 700), tx, by + pad + S(8), C.Text)
        UI.TextMid("Les tenues parmi lesquelles chaque job est habillé", f13, tx, by + pad + S(29), C.Text2)

        -- carte des jobs
        Cadre(C, gx, hautY, gaucheW, carteH)
        if nJobs == 0 then
            UI.TextMid("Aucun job ne correspond.", f13, jlx + jlw / 2, jly + S(28), C.Text3, TEXT_ALIGN_CENTER)
        end

        -- carte des tenues : job sélectionné et nombre de tenues, libellé de l'interrupteur
        Cadre(C, dx, hautY, droiteW, carteH)
        if E.job then
            local n = #modelsOf(E.job)
            local tw = UI.TextMidFit(fr, E.jobAffiche or E.job, UI.Font(14, 700), dx + S(14), titreCY,
                droiteW - S(28) - S(140), C.Text)
            UI.TextMid(string.format("%d tenue(s)", n), f13, dx + S(14) + tw + S(12), titreCY, n > 0 and C.Text3 or C.Warn)
        else
            UI.TextMid("Aucun job sélectionné", UI.Font(14, 700), dx + S(14), titreCY, C.Text3)
        end
        UI.TextMid("Sélectionnées seulement", f13, seulX, outilsY + S(17), E.seulement and C.Text or C.Text2)

        if E.job and nCartes == 0 then
            UI.TextMid(E.seulement and E.rechercheTenue == "" and "Aucune tenue sélectionnée pour ce job."
                or "Aucune tenue ne correspond au filtre.", f13, grx + grw / 2, gry + S(40), C.Text3, TEXT_ALIGN_CENTER)
        end

        -- barre du bas : rappel du geste
        local cy = basY + basH / 2
        UI.DrawIcon("info", bx + pad + S(9), cy, 14, C.Text3)
        UI.TextMid("Clique une tenue pour l'ajouter ou la retirer du job sélectionné.", f13, bx + pad + S(24), cy, C.Text3)
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix ou par Échap

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = Fermer

    -- Champ de recherche de la lib (loupe à gauche) ; simple champ si la lib ne l'a pas.
    local function Recherche(attente, x, y, w, valeur)
        local champ
        if UI.SearchField then
            champ = UI.SearchField(fr, Tr(attente))
            champ.entry:DockMargin(S(32), 0, S(8), 0) -- pas de compteur à droite : toute la largeur au texte
        else
            champ = vgui.Create("LimuleUIEntry", fr)
            champ:SetPlaceholder(Tr(attente))
        end
        champ:SetPos(x, y)
        champ:SetSize(w, S(34))
        champ.noEnterSound = true
        champ.entry.LBDH_LangueBrut = true -- texte tapé (nom de job, morceau de chemin) : jamais traduit
        if valeur ~= "" then champ:SetValue(valeur) end
        return champ
    end

    ---------------------------------------------------------------------------
    -- Carte de gauche : les jobs
    ---------------------------------------------------------------------------

    local rechercheJob = Recherche("Rechercher un job...", gx + S(12), hautY + S(12), gaucheW - S(24), E.rechercheJob)

    listeJobs = vgui.Create("LimuleUIScroll", fr)
    listeJobs:SetPos(jlx, jly)
    listeJobs:SetSize(jlw, jlh)

    local function ChoisirJob(nom)
        E.job = nom
        E.jobAffiche = nom and NomAffiche(nom) or nil
        if IsValid(origineBtn) then origineBtn:SetEnabled(nom ~= nil) end
        RemplirGrille()
    end

    local function Categorie(nom)
        local p = vgui.Create("Panel", listeJobs)
        p:Dock(TOP)
        p:SetTall(S(28))
        p:DockMargin(0, S(6), S(6), 0)
        p.Paint = function(_, _, h)
            -- même retrait que le nom des jobs, dessous
            UI.TextMid(nom, UI.Font(13, 700), S(12), h / 2, UI.Colors.Text3)
        end
    end

    local function LigneJob(nom)
        local affiche = NomAffiche(nom)
        local b = vgui.Create("DButton", listeJobs)
        b:SetText("")
        b:Dock(TOP)
        b:SetTall(S(34))
        b:DockMargin(0, 0, S(6), S(2))
        b.Paint = function(s, w, h)
            local C = UI.Colors
            local actif = E.job == nom
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
            if actif then
                UI.RoundRect(0, 0, w, h, S(6), UI.Mix(C.Surface2, C.Accent, 0.16))
                UI.RoundRect(0, S(8), S(3), h - S(16), S(1), C.Accent)
            elseif hov > 0 then
                UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 255 * hov))
            end
            -- nombre de tenues à droite ; en orange si le job n'en a aucune
            local n = #modelsOf(nom)
            UI.TextMid(tostring(n), f13, w - S(12), h / 2, n > 0 and C.Text3 or C.Warn, TEXT_ALIGN_RIGHT)
            UI.TextMidFit(s, affiche, UI.Font(13, actif and 700 or 500), S(12), h / 2, w - S(12) - S(48),
                actif and C.Text or C.Text2)
            return true
        end
        b.DoClick = function()
            if E.job == nom then return end
            UI.Sound("pick")
            ChoisirJob(nom)
        end
    end

    RemplirJobs = function()
        listeJobs:Clear()
        listeJobs:GetVBar():SetScroll(0)
        nJobs = 0

        local filtre = Minus(string.Trim(E.rechercheJob or ""))
        local derniere
        for _, entry in ipairs(jobs) do
            local foin = Minus(entry.name .. " " .. entry.category)
            if filtre == "" or string.find(foin, filtre, 1, true) then
                if entry.category ~= derniere then
                    derniere = entry.category
                    Categorie(entry.category)
                end
                LigneJob(entry.name)
                nJobs = nJobs + 1
            end
        end
    end
    rechercheJob.OnChange = function(_, v)
        E.rechercheJob = v or ""
        RemplirJobs()
    end

    ---------------------------------------------------------------------------
    -- Carte de droite : les tenues
    ---------------------------------------------------------------------------

    local rechercheTenue = Recherche("Filtrer les tenues (m37, formal, panzer, smock...)",
        dx + S(12), outilsY, toggleX - S(14) - (dx + S(12)), E.rechercheTenue)

    local seul = vgui.Create("LimuleUIToggle", fr)
    seul:SetPos(toggleX, outilsY + S(17) - math.floor(seul:GetTall() / 2))
    seul:SetValue(E.seulement, true)
    seul.OnChange = function(_, v)
        E.seulement = v
        RemplirGrille()
    end

    zoneGrille = vgui.Create("LimuleUIScroll", fr)
    zoneGrille:SetPos(grx, gry)
    zoneGrille:SetSize(grw, grh)

    RemplirGrille = function()
        zoneGrille:Clear()
        zoneGrille:GetVBar():SetScroll(0)
        grille, nCartes = nil, 0
        local job = E.job
        if not job then return end

        local actuelles = modelsOf(job)
        local dedans, montrees = {}, {}

        -- Les tenues du job d'abord : on voit d'un coup d'œil ce qu'il porte.
        for _, path in ipairs(actuelles) do
            dedans[path] = true
            montrees[#montrees + 1] = path
        end
        if not E.seulement then
            for _, path in ipairs(catalogue) do
                if not dedans[path] then montrees[#montrees + 1] = path end
            end
        end

        -- autant de colonnes que la largeur en accepte ; la grille élargit les cartes pour remplir la rangée
        local trou = S(8)
        local utile = grw - S(8) - S(6) -- barre de défilement, puis un peu d'air avant elle
        local colonnes = math.max(1, math.floor((utile + trou) / (S(CARTE_W) + trou)))

        grille = vgui.Create("LimuleUIGrid", zoneGrille)
        grille.gap = trou
        grille:SetColumns(colonnes)
        grille:Dock(TOP)
        grille:DockMargin(0, 0, S(6), 0)

        local filtre = string.lower(string.Trim(E.rechercheTenue or ""))
        for _, path in ipairs(montrees) do
            if filtre == "" or string.find(path, filtre, 1, true) then
                Carte(UI, grille, zoneGrille, path,
                    function() return isOn(job, path) end,
                    function() toggle(job, path) end)
                nCartes = nCartes + 1
            end
        end

        -- Sans ça la grille garde une hauteur nulle et la molette ne défile pas.
        grille:InvalidateLayout(true)
        zoneGrille:InvalidateLayout(true)
    end
    rechercheTenue.OnChange = function(_, v)
        E.rechercheTenue = v or ""
        RemplirGrille()
    end

    ---------------------------------------------------------------------------
    -- Barre du bas
    ---------------------------------------------------------------------------

    local enregW, origW = S(170), S(200)

    local enregistrer = vgui.Create("LimuleUIButton", fr)
    enregistrer:SetVariant("primary")
    enregistrer:SetIcon("check")
    enregistrer:SetLabel("Enregistrer")
    enregistrer:SetPos(bx + W - pad - enregW, basY)
    enregistrer:SetSize(enregW, basH)
    enregistrer.DoClick = function()
        -- Le serveur répond par un message vert (ou rouge, avec la cause) et
        -- renvoie l'état enregistré : c'est lui que montrera la réouverture.
        if JM.SendSave(working) then Fermer() end
    end

    origineBtn = vgui.Create("LimuleUIButton", fr)
    origineBtn:SetVariant("secondary")
    origineBtn:SetIcon("arrow-counter-clockwise")
    origineBtn:SetLabel("Tenues d'origine")
    origineBtn:SetPos(bx + W - pad - enregW - S(10) - origW, basY)
    origineBtn:SetSize(origW, basH)
    origineBtn.LimuleTip = "Rend au job sélectionné les tenues de jobs.lua"
    origineBtn.DoClick = function()
        if not E.job then return end
        working[E.job] = table.Copy(origine[E.job] or {})
        RemplirGrille()
    end

    ---------------------------------------------------------------------------
    -- Échap, fermeture, premier remplissage
    ---------------------------------------------------------------------------

    -- Échap : le menu du jeu ne s'ouvre pas, la fenêtre se ferme (retenu aussi pendant le fondu de fermeture).
    hook.Add("OnPauseMenuShow", HOOK_ECHAP, function()
        if not IsValid(fr) then
            hook.Remove("OnPauseMenuShow", HOOK_ECHAP)
            return
        end
        Fermer()
        return false
    end)

    -- Une fenêtre remplacée est détruite après l'ouverture de la suivante : elle ne touche pas au hook de l'autre.
    fr.OnRemove = function()
        if JM.Picker ~= fr then return end
        JM.Picker = nil
        hook.Remove("OnPauseMenuShow", HOOK_ECHAP)
    end

    -- Pour l'aperçu et le changement d'échelle : refait les deux listes d'après fr.etat.
    fr.Refaire = function()
        RemplirJobs()
        ChoisirJob(E.job)
    end

    fr.Refaire()
    if not etat then UI.Sound("open") end
    return fr
end

concommand.Add("lbdh_jobmodels", function() JM.RequestPicker() end)

net.Receive("LBDH.JobModels.Open", function()
    local cfg = readConfig()
    if cfg then adoptServerConfig(cfg) end
    JM.OpenPicker(cfg)
end)

net.Receive("LBDH.JobModels.Saved", function()
    local cfg = readConfig()
    if cfg then adoptServerConfig(cfg) end
end)

-- L'échelle de l'interface change : la fenêtre se refait à la bonne taille, le travail en cours est gardé.
hook.Add("Limule.UI.ScaleChanged", "LBDH.JobModels.Picker", function()
    if not IsValid(JM.Picker) then return end
    timer.Simple(0, function()
        local fr = JM.Picker
        if IsValid(fr) and fr.etat and not fr.ferme then JM.OpenPicker(nil, fr.etat) end
    end)
end)

-- Un superadmin récupère l'état réel du serveur peu après son arrivée, pour
-- que l'éditeur générique l'affiche même si la synchro StreamNet n'est pas
-- arrivée. Le sélecteur, lui, le redemande à chaque ouverture.
hook.Add("InitPostEntity", "LBDH.JobModels.Pull", function()
    timer.Simple(6, function()
        if not IsValid(LocalPlayer()) or not LocalPlayer():IsSuperAdmin() then return end
        if util.NetworkStringToID("LBDH.JobModels.Pull") == 0 then return end

        net.Start("LBDH.JobModels.Pull")
        net.SendToServer()
    end)
end)

