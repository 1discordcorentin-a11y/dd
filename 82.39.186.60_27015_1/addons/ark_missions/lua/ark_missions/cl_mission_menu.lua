-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/cl_mission_menu.lua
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

if SERVER then return end

ARK_MISSIONS = ARK_MISSIONS or {}
ARK_MISSIONS.Client = ARK_MISSIONS.Client or {}
local MC = ARK_MISSIONS.Client

-- ============================================================================
--  LE TABLEAU DES MISSIONS (refonte du 29/09/2026)
--
--  Chaque mission est un ORDRE DE MISSION : une feuille epinglee au tableau,
--  avec le sceau de cire de son rang (D a S), son client et sa prime. On en
--  choisit une, l'ordre complet s'affiche a droite, on l'accepte : le tampon
--  ACCEPTE s'abat dessus. En bas, la mission en cours, sa progression et le
--  temps qui lui reste. En haut, l'horloge du tableau : une mission par
--  creneau de 20 minutes, abandon compris.
--
--  Les copies d'une meme mission (_2, _3, posees pour remplir l'ancien
--  tableau) ne font qu'UNE feuille : la premiere qui n'est pas en delai.
--  Les missions d'un grade superieur restent affichees, grisees : elles
--  donnent un but.
--
--  Recette « UI poussee » (UI_AVANCEE.md, ark_qte) : horloge locale (le coup
--  de tampon fige le temps 75 ms), sons, entrees decalees, zero allocation
--  dans les Paint (couleurs tirees d'un anneau de brouillons, textes prepares
--  a la construction), panneau temporaire : aucun hook permanent hormis la
--  reconstruction des polices.
--
--  ARK_UI est nil quand ce fichier est lu (ark_ui se charge apres) : il est
--  pris a l'ouverture.
-- ============================================================================

local RNDX = include("rndx.lua")

local IsValid, RealTime, FrameTime, LocalPlayer = IsValid, RealTime, FrameTime, LocalPlayer
local floor, ceil, min, max, clamp = math.floor, math.ceil, math.min, math.max, math.Clamp
local sin, cos, pi = math.sin, math.cos, math.pi
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local TA_T, TA_B = TEXT_ALIGN_TOP, TEXT_ALIGN_BOTTOM

local UI                -- ARK_UI, pris a l'ouverture
local K = ScrH() / 1080
local function S(v) return max(1, floor(v * K)) end

-- Polices de la charte, citees par leur nom (ARK_UI les cree et les remet a
-- l'echelle). La geometrie d'ici suit la meme echelle : ScrH() / 1080.
local F_DISP, F_H1, F_H2 = "ArkUI_Display", "ArkUI_H1", "ArkUI_H2"
local F_BODY, F_BODYB, F_SMALL, F_TINY = "ArkUI_Body", "ArkUI_BodyB", "ArkUI_Small", "ArkUI_Tiny"
local F_NUM = "ArkUI_Num"
-- Les seules polices propres au tableau : lettres de sceau, tampon, filigrane.
local F_SCEAU, F_SCEAU_G = "ArkMissionTableau_Sceau", "ArkMissionTableau_SceauG"
local F_TAMPON, F_FILIGRANE = "ArkMissionTableau_Tampon", "ArkMissionTableau_Filigrane"

local function Polices()
    K = ScrH() / 1080
    local function P(nom, taille)
        surface.CreateFont(nom, { font = "Chinese Rocks Rg", size = S(taille), weight = 500,
            antialias = true, extended = true })
    end
    P(F_SCEAU, 30)
    P(F_SCEAU_G, 50)
    P(F_TAMPON, 58)
    P(F_FILIGRANE, 220)
end
Polices()

-- L'ordre de mission est une FEUILLE : identite assumee, comme le parchemin de
-- l'HDV (CLAUDE.md §26, « ce qu'on ne convertit pas »). Tout ce qui n'est pas
-- du papier (fenetre, boutons, bandeau, horloge) reste ARK_UI.
local PAPIER       = Color(236, 227, 204)
local PAPIER_VIEUX = Color(206, 190, 157)
local PAPIER_GRIS  = Color(186, 182, 172)
local ENCRE        = Color(44, 36, 28)
local ENCRE_2      = Color(108, 92, 74)
local ENCRE_ROUGE  = Color(176, 40, 34)
local ENCRE_VERTE  = Color(38, 120, 68)
local ENCRE_GRISE  = Color(98, 94, 88)
local EPINGLE      = Color(192, 58, 50)
local NOIR, BLANC  = Color(0, 0, 0), Color(255, 255, 255)

-- Couleurs de brouillon : un anneau de 24, chaque appel prend la suivante.
-- Une couleur n'est lue que par l'appel de dessin qui la recoit : 24 d'avance
-- suffisent largement, et rien n'est alloue pendant le dessin.
local ANNEAU, ia = {}, 0
for i = 1, 24 do ANNEAU[i] = Color(0, 0, 0, 255) end
local function CA(col, a)
    ia = ia % 24 + 1
    local c = ANNEAU[ia]
    c.r, c.g, c.b, c.a = col.r, col.g, col.b, a or col.a or 255
    return c
end
local function CM(a, b, t, alpha)
    ia = ia % 24 + 1
    local c = ANNEAU[ia]
    t = clamp(t, 0, 1)
    c.r = a.r + (b.r - a.r) * t
    c.g = a.g + (b.g - a.g) * t
    c.b = a.b + (b.b - a.b) * t
    c.a = alpha or 255
    return c
end

local function OutCubic(t) t = clamp(t, 0, 1) local u = 1 - t return 1 - u * u * u end
local function OutBack(t)
    t = clamp(t, 0, 1)
    local u = t - 1
    return 1 + 2.70158 * u * u * u + 1.70158 * u * u
end
local function Approche(cur, cible, dt, vitesse)
    return cur + (cible - cur) * clamp(dt * (vitesse or 12), 0, 1)
end

-- ── Sons (stock GMod / HL2 : presents chez tout le monde) ────────────────────
local SONS = {
    survol  = { "garrysmod/ui_hover.wav", 100, 0.22 },
    choix   = { "garrysmod/ui_click.wav", 100, 0.40 },
    papier  = { "physics/cardboard/cardboard_box_impact_soft2.wav", 130, 0.30 },
    tampon  = { "physics/cardboard/cardboard_box_impact_hard2.wav", 82, 0.90 },
    tampon2 = { "buttons/button17.wav", 90, 0.40 },
    refus   = { "common/wpn_denyselect.wav", 100, 0.60 },
    abandon = { "buttons/button10.wav", 80, 0.45 },
}
local function Son(nom)
    local s, lp = SONS[nom], LocalPlayer()
    if s and IsValid(lp) then lp:EmitSound(s[1], 60, s[2], s[3], CHAN_STATIC) end
end

-- ── Primitives ───────────────────────────────────────────────────────────────
local MAT_BAS = Material("gui/gradient_up")          -- opaque en bas
local TEX_BAS = MAT_BAS and not MAT_BAS:IsError() and MAT_BAS:GetTexture("$basetexture") or nil

--- Une feuille : ombre, papier, bas jauni, liseré, lumiere sur le bord haut.
local function Papier(x, y, w, h, teinte, a, ombre)
    local r = S(5)
    RNDX.DrawShadows(r, x, y + S(3), w, h, CA(NOIR, 150 * a * (ombre or 1)), S(14), S(18))
    RNDX.Draw(r, x, y, w, h, CA(teinte, 255 * a))
    if TEX_BAS then
        RNDX.DrawTexture(r, x, y + h * 0.45, w, h * 0.55, CA(PAPIER_VIEUX, 130 * a), TEX_BAS,
            RNDX.NO_TL + RNDX.NO_TR)
    end
    RNDX.DrawOutlined(r, x, y, w, h, CA(PAPIER_VIEUX, 210 * a), 1)
    surface.SetDrawColor(255, 255, 255, 70 * a)
    surface.DrawRect(x + S(6), y + 1, w - S(12), 1)
end

--- L'epingle qui tient la feuille au tableau.
local function Epingle(cx, cy, col, a)
    RNDX.DrawCircle(cx + S(2), cy + S(3), S(15), CA(NOIR, 90 * a))
    RNDX.DrawCircle(cx, cy, S(15), CA(col, 255 * a))
    RNDX.DrawCircle(cx - S(2), cy - S(2), S(5), CA(BLANC, 150 * a))
end

-- Bords irreguliers d'un sceau de cire : neuf bosses fixes autour du disque.
local BOSSES = {}
for i = 1, 9 do
    local ang = (i / 9) * pi * 2 + 0.35
    BOSSES[i] = { cos(ang), sin(ang), 0.40 + 0.10 * (((i * 37) % 5) / 4) }
end

--- Sceau de cire : `d` est son diametre.
local function Sceau(cx, cy, d, col, lettre, police, a)
    local r = d * 0.5
    RNDX.DrawCircle(cx + S(2), cy + S(3), d * 1.1, CA(NOIR, 100 * a))
    for i = 1, #BOSSES do
        local b = BOSSES[i]
        RNDX.DrawCircle(cx + b[1] * r * 0.8, cy + b[2] * r * 0.8, d * b[3], CA(col, 255 * a))
    end
    RNDX.DrawCircle(cx, cy, d, CA(col, 255 * a))
    RNDX.DrawCircleOutlined(cx, cy, d * 0.74, CM(col, NOIR, 0.38, 235 * a), max(1, floor(d / 26)))
    RNDX.DrawCircle(cx - r * 0.34, cy - r * 0.38, d * 0.26, CA(BLANC, 45 * a))
    SimpleText(lettre, police, cx + 1, cy + S(2), CA(NOIR, 110 * a), TA_C, TA_C)
    SimpleText(lettre, police, cx, cy + 1, CM(col, BLANC, 0.8, 255 * a), TA_C, TA_C)
end

local function Tirets(x, y, w, col)
    surface.SetDrawColor(col)
    local pas, trait = S(9), S(5)
    for i = 0, floor(w / pas) - 1 do surface.DrawRect(x + i * pas, y, trait, 1) end
end

-- Arc d'anneau par quadrilateres (pas de stencil). Sens horaire a l'ecran :
-- surface.DrawPoly ecarte les polygones dans l'autre sens.
local QUAD = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Arc(cx, cy, r, ep, a0, a1, col)
    if a1 <= a0 then return end
    local n = max(2, ceil((a1 - a0) / (pi * 2) * 56))
    local ri = r - ep
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 0, n - 1 do
        local t0 = a0 + (a1 - a0) * (i / n)
        local t1 = a0 + (a1 - a0) * ((i + 1) / n)
        local c0, s0, c1, s1 = cos(t0), sin(t0), cos(t1), sin(t1)
        QUAD[1].x, QUAD[1].y = cx + c0 * r, cy + s0 * r
        QUAD[2].x, QUAD[2].y = cx + c1 * r, cy + s1 * r
        QUAD[3].x, QUAD[3].y = cx + c1 * ri, cy + s1 * ri
        QUAD[4].x, QUAD[4].y = cx + c0 * ri, cy + s0 * ri
        surface.DrawPoly(QUAD)
    end
end

-- Matrice de dessin : incliner, grossir ou deplacer tout un bloc, texte
-- compris. Le pivot se donne en coordonnees du panneau ; la matrice travaille
-- en coordonnees d'ecran.
local MTX_CARTE, MTX_TAMPON = Matrix(), Matrix()
local VA, VB, VE, AR = Vector(), Vector(), Vector(1, 1, 1), Angle()
local function Pousser(mtx, pnl, cx, cy, deg, ech, dx, dy)
    local sx, sy = pnl:LocalToScreen(cx, cy)
    mtx:Identity()
    VA:SetUnpacked(sx + dx, sy + dy, 0)
    mtx:Translate(VA)
    if deg ~= 0 then AR:SetUnpacked(0, deg, 0) mtx:Rotate(AR) end
    if ech ~= 1 then VE:SetUnpacked(ech, ech, 1) mtx:Scale(VE) end
    VB:SetUnpacked(-sx, -sy, 0)
    mtx:Translate(VB)
    render.PushFilterMag(TEXFILTER.ANISOTROPIC)
    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
    cam.PushModelMatrix(mtx, true)
end
local function Relacher()
    cam.PopModelMatrix()
    render.PopFilterMin()
    render.PopFilterMag()
end

-- ── Textes (prepares hors du dessin) ─────────────────────────────────────────
local function Largeur(texte, police)
    surface.SetFont(police)
    return (surface.GetTextSize(texte))
end

--- Coupe en lignes de `maxW` pixels ; au plus `maxL` lignes, la derniere
--- terminee par « … » si le texte deborde.
local function Lignes(texte, police, maxW, maxL)
    local out = UI.Wrap(texte or "", police, maxW)
    if maxL and #out > maxL then
        local reste = {}
        for i = maxL, #out do reste[#reste + 1] = out[i] end
        for i = #out, maxL, -1 do out[i] = nil end
        out[maxL] = UI.Clip(table.concat(reste, " "), police, maxW)
        if out[maxL] == table.concat(reste, " ") then out[maxL] = out[maxL] .. "…" end
    end
    return out
end

--- Paragraphes (separes par une ligne vide) coupes en lignes ; `false` marque
--- l'espace entre deux paragraphes.
local function Paragraphes(texte, police, maxW)
    local out = {}
    for para in string.gmatch((texte or "") .. "\n\n", "(.-)\n\n") do
        para = string.gsub(para, "\n", " ")
        para = string.Trim(para)
        if para ~= "" then
            if #out > 0 then out[#out + 1] = false end
            for _, l in ipairs(UI.Wrap(para, police, maxW)) do out[#out + 1] = l end
        end
    end
    return out
end

local function Milliers(n)
    local s = tostring(floor(tonumber(n) or 0))
    s = string.reverse(s)
    s = string.gsub(s, "(%d%d%d)", "%1 ")
    return string.Trim(string.reverse(s))
end

local function MinSec(sec)
    sec = max(0, floor(sec))
    return string.format("%d:%02d", floor(sec / 60), sec % 60)
end

-- ── Les feuilles du tableau ──────────────────────────────────────────────────
local ORDRE_RANG = { D = 1, C = 2, B = 3, A = 4, S = 5 }
local ORDRE_ETAT = { en_cours = 1, libre = 2, creneau = 3, occupe = 3, faite = 4, grade = 5 }

-- Etiquette de genre et teinte d'encre. Les missions compteur se distinguent
-- par leur cle de panel.
local GENRES = {
    terrain            = { "SUR LE TERRAIN", Color(34, 108, 118) },
    recuperation_forge = { "RÉCOLTE",        Color(58, 118, 50) },
    pvp_faction_elite  = { "PVP",            Color(170, 44, 38) },
    capture_territoire = { "TERRITOIRE",     Color(52, 78, 140) },
    forge_craft        = { "FORGE",          Color(146, 86, 30) },
    jutsu_train        = { "ENTRAÎNEMENT",   Color(96, 70, 150) },
    warrior_dmg        = { "COMBAT",         Color(170, 44, 38) },
}
local GENRE_DEFAUT = { "MISSION", Color(108, 92, 74) }

-- Qui passe la commande, quand la config ne le dit pas.
local CLIENTS = {
    recuperation_forge = "L'intendance du village",
    pvp_faction_elite  = "Le bureau du Kage",
    capture_territoire = "Le commandement du village",
    forge_craft        = "La forge du village",
    jutsu_train        = "L'académie ninja",
    warrior_dmg        = "Le dojo du village",
}

local function RangInfo(cfg)
    local r = ARK_MISSIONS.RangDe and ARK_MISSIONS.RangDe(cfg) or "C"
    local def = ARK_MISSIONS.RANGS and ARK_MISSIONS.RANGS[r]
    return r, (def and def.couleur) or Color(86, 152, 230)
end

--- La liste des feuilles, une par mission distincte, avec l'etat de chacune et
--- tous leurs textes. Appelee a l'ouverture et a chaque liste recue, jamais
--- pendant le dessin.
local function Construire()
    local actif = MC.ActiveMission
    local creneau = MC.FormatBoardGate and MC.FormatBoardGate()
    local parCle, liste = {}, {}

    for id, cfg in pairs(ARK_MISSIONS.GetAllMissions()) do
        -- les missions reservees a d'AUTRES grades (allowed_grades) n'ont rien
        -- a faire sur ce tableau ; celles d'un grade superieur, si
        if istable(cfg) and cfg.name and not (cfg.allowed_grades and not MC.IsMissionVisibleForMe(cfg)) then
            local cle = tostring(cfg.mission_kind) .. "|" .. cfg.name
            local g = parCle[cle]
            if not g then
                g = { cle = cle, ids = {} }
                parCle[cle] = g
                liste[#liste + 1] = g
            end
            g.ids[#g.ids + 1] = id
        end
    end

    for _, g in ipairs(liste) do
        table.sort(g.ids)
        local choisi, toutesFaites
        for _, id in ipairs(g.ids) do
            if id == actif then choisi = id break end
        end
        if not choisi then
            for _, id in ipairs(g.ids) do
                if not MC.IsMissionOnCooldown(id) then choisi = id break end
            end
        end
        if not choisi then
            -- toutes en delai : celle qui revient la premiere
            toutesFaites = true
            local mieux
            for _, id in ipairs(g.ids) do
                local r = MC.GetCooldownRemaining(id)
                if not mieux or r < mieux then mieux, choisi = r, id end
            end
            g.revient = os.date("%H:%M", os.time() + (mieux or 0))
        end

        local cfg = ARK_MISSIONS.GetMissionConfig(choisi)
        g.id, g.cfg = choisi, cfg
        g.rang, g.rangCol = RangInfo(cfg)
        local bk = cfg.balance_key or cfg.mission_kind
        local genre = GENRES[bk] or GENRES[cfg.mission_kind] or GENRE_DEFAUT
        g.genre, g.genreCol = genre[1], genre[2]
        g.nom = cfg.name
        g.client = cfg.client or CLIENTS[bk] or CLIENTS[cfg.mission_kind] or "Le bureau des missions"
        local pr = choisi == actif and MC.ActiveProgress
        if istable(pr) and istable(pr.recit) and isstring(pr.recit.client) then g.client = pr.recit.client end
        local rw = cfg.rewards or {}
        g.argent, g.xpVal = tonumber(rw.money) or 0, tonumber(rw.xp) or 0
        g.prime = Milliers(g.argent) .. " Ryō"
        g.xp = Milliers(g.xpVal) .. " XP"
        g.primeW = Largeur(g.prime, F_BODYB)
        g.duree = cfg.time_est or "—"
        g.rangTxt = "RANG " .. g.rang
        g.gradeTxt = MC.FormatGradeRequirementLabel and MC.FormatGradeRequirementLabel(cfg) or "Tous grades"
        local lim = ARK_MISSIONS.GetMissionTimeLimitSec and ARK_MISSIONS.GetMissionTimeLimitSec(choisi)
        g.limiteTxt = lim and ("LIMITE " .. floor(lim / 60) .. " MIN") or nil

        if choisi == actif then
            g.etat = "en_cours"
        elseif not MC.IsMissionVisibleForMe(cfg) then
            g.etat = "grade"
        elseif toutesFaites then
            g.etat = "faite"
        elseif actif then
            g.etat = "occupe"
        elseif creneau then
            g.etat = "creneau"
        else
            g.etat = "libre"
        end

        local e = g.etat
        g.papier = (e == "faite" or e == "grade") and PAPIER_GRIS or PAPIER
        if e == "en_cours" then
            g.bande, g.bandeCol, g.bandeTxt = "EN COURS", UI.GOLD, ENCRE
        elseif e == "grade" then
            g.bande, g.bandeCol, g.bandeTxt = "RÉSERVÉ · " .. string.upper(g.gradeTxt), ENCRE_ROUGE, PAPIER
        elseif e == "faite" then
            g.bande, g.bandeCol, g.bandeTxt = "DÉJÀ FAITE · REVIENT À " .. g.revient, ENCRE_GRISE, PAPIER
        elseif e == "occupe" then
            g.bande, g.bandeCol, g.bandeTxt = "APRÈS VOTRE MISSION EN COURS", ENCRE_2, PAPIER
        elseif e == "creneau" then
            g.bande, g.bandeCol, g.bandeTxt = "PROCHAINE MISSION À " .. creneau, UI.WARN, ENCRE
        else
            g.bande, g.bandeCol, g.bandeTxt = g.genre, g.genreCol, g.genreCol
        end
        g.creneau = creneau
    end

    table.sort(liste, function(a, b)
        local ea, eb = ORDRE_ETAT[a.etat] or 9, ORDRE_ETAT[b.etat] or 9
        if ea ~= eb then return ea < eb end
        local ra, rb = ORDRE_RANG[a.rang] or 9, ORDRE_RANG[b.rang] or 9
        if ra ~= rb then return ra < rb end
        return a.nom < b.nom
    end)
    return liste
end

--- Ce qui change avec l'heure seule (creneau libere, delai fini) : relu une
--- fois par seconde, la liste est reconstruite quand il bouge.
local function Signature()
    local n = 0
    for id in pairs(MC.Cooldowns or {}) do
        if id ~= "__board_global__" and MC.IsMissionOnCooldown(id) then n = n + 1 end
    end
    return tostring(MC.FormatBoardGate and MC.FormatBoardGate()) .. "|" .. n .. "|" .. tostring(MC.ActiveMission)
end

--- Objectifs d'une mission : etapes de terrain ou objectifs classiques, avec
--- leur avancement si c'est la mission en cours.
local function Objectifs(g, actif)
    local cfg = g.cfg
    local progres = actif and (MC.ActiveProgress or {}) or nil
    local liste = cfg.objectives
    if not liste and cfg.getFactionObjectives then
        local lp = LocalPlayer()
        local faction = (IsValid(lp) and lp.Ark_CharacterData and lp.Ark_CharacterData.ark_faction) or "Konoha"
        liste = cfg.getFactionObjectives(faction)
    end
    local out = {}
    for i, obj in ipairs(liste or {}) do
        local frac, fait = 0, false
        if progres and ARK_MISSIONS.HUDObjectiveProgress then
            frac, fait = ARK_MISSIONS.HUDObjectiveProgress(obj, progres)
        end
        local compte
        if progres and obj.required and obj.required > 1 then
            compte = floor(frac * obj.required + 0.5) .. " / " .. obj.required
        end
        out[i] = { texte = obj.description or "Objectif", frac = frac or 0, fait = fait == true, compte = compte }
    end
    -- l'etape en cours : la premiere qui n'est pas faite
    if progres then
        for _, o in ipairs(out) do
            if not o.fait then o.courant = true break end
        end
    end
    return out
end

-- ── Dessin d'une feuille du tableau ──────────────────────────────────────────
local function PeindreCarte(self, w, h)
    local f, g = self.F, self.G
    if not IsValid(f) or not g then return end
    local dt = f.Dt or FrameTime()
    local k = OutCubic((f.Clock - self.Ne) / 0.38)
    if k <= 0 then return end

    local survole = self:IsHovered()
    if survole and not self.EtaitSurvolee then f:SonSurvol() end
    self.EtaitSurvolee = survole
    self.Survol = Approche(self.Survol, survole and 1 or 0, dt, 14)
    self.Choisie = Approche(self.Choisie, f.Choix == g and 1 or 0, dt, 12)
    local sv, ch = self.Survol, self.Choisie
    local terne = (g.etat == "grade" or g.etat == "faite") and 0.68 or 1
    local a = k * (terne + (1 - terne) * sv * 0.6)

    local m = S(10)
    local px, py, pw, ph = m, m, w - m * 2, h - m * 2

    -- textes coupes a la largeur de la carte (une fois par largeur)
    if self.LargeurFaite ~= pw then
        self.LargeurFaite = pw
        self.LignesNom = Lignes(g.nom, F_H1, pw - S(96), 2)
        self.Client = UI.Clip(g.client, F_SMALL, pw - S(32))
        self.Bande = UI.Clip(g.bande, F_TINY, pw - S(20))
    end

    local soulever = max(sv, ch * 0.6)
    Pousser(MTX_CARTE, self, w * 0.5, h * 0.5, self.Inclinaison * (1 - max(sv, ch)),
        0.94 + 0.06 * k, 0, (1 - k) * S(26) - S(5) * soulever)

    if ch > 0.01 then
        RNDX.DrawShadows(S(7), px, py, pw, ph, CA(UI.GOLD, 150 * ch * k), S(16), S(22))
    end
    Papier(px, py, pw, ph, g.papier, a, 1 + soulever * 0.7)
    if ch > 0.01 then
        RNDX.DrawOutlined(S(7), px - S(2), py - S(2), pw + S(4), ph + S(4), CA(UI.GOLD, 235 * ch * k), S(2))
    end
    Epingle(px + pw * 0.5, py + S(9), ch > 0.5 and UI.GOLD or EPINGLE, a)
    Sceau(px + pw - S(42), py + S(46), S(54), g.rangCol, g.rang, F_SCEAU, a)

    SimpleText("ORDRE DE MISSION", F_TINY, px + S(16), py + S(22), CA(ENCRE_2, 230 * a), TA_L, TA_T)
    local y = py + S(40)
    local noms = self.LignesNom
    for i = 1, #noms do
        SimpleText(noms[i], F_H1, px + S(16), y, CA(ENCRE, 255 * a), TA_L, TA_T)
        y = y + S(29)
    end
    SimpleText(self.Client, F_SMALL, px + S(16), y + S(3), CA(ENCRE_2, 255 * a), TA_L, TA_T)

    local bh = S(30)
    local by = py + ph - bh
    local ry = by - S(36)
    Tirets(px + S(14), ry - S(6), pw - S(28), CA(ENCRE_2, 110 * a))
    SimpleText(g.prime, F_BODYB, px + S(16), ry + S(2), CA(ENCRE, 255 * a), TA_L, TA_T)
    SimpleText(g.xp, F_SMALL, px + S(28) + g.primeW, ry + S(6), CA(ENCRE_2, 255 * a), TA_L, TA_T)
    SimpleText(g.duree, F_SMALL, px + pw - S(16), ry + S(6), CA(ENCRE_2, 255 * a), TA_R, TA_T)

    -- bande du bas : le genre de la mission, ou ce qui empeche de la prendre
    local libre = g.etat == "libre"
    local pulse = g.etat == "en_cours" and (0.82 + 0.18 * sin(f.Clock * 4)) or 1
    RNDX.Draw(S(5), px, by, pw, bh, CA(g.bandeCol, (libre and 38 or 215) * a * pulse), RNDX.NO_TL + RNDX.NO_TR)
    SimpleText(self.Bande, F_TINY, px + pw * 0.5, by + bh * 0.5, CA(g.bandeTxt, 255 * a), TA_C, TA_C)

    Relacher()
end

-- ── Dessin de l'ordre complet (colonne de droite) ────────────────────────────
local function PeindreFeuille(self, w, h)
    local f = self.F
    local D = IsValid(f) and f.D
    if not D or not D.g then return end
    local g = D.g
    local k = OutCubic((f.Clock - D.ne) / 0.32)
    local a = k
    local oy = (1 - k) * S(12)

    SimpleText(D.entete, F_TINY, 0, oy, CA(ENCRE_2, 230 * a), TA_L, TA_T)
    Sceau(w - S(50), oy + S(52), S(90), g.rangCol, g.rang, F_SCEAU_G, a)

    local y = oy + S(22)
    for i = 1, #D.nom do
        SimpleText(D.nom[i], F_DISP, 0, y, CA(ENCRE, 255 * a), TA_L, TA_T)
        y = y + S(44)
    end
    SimpleText(D.client, F_BODY, 0, y + S(2), CA(ENCRE_2, 255 * a), TA_L, TA_T)

    for _, p in ipairs(D.pilules) do
        RNDX.DrawOutlined(S(5), p.x, oy + p.y, p.w, S(26), CA(p.col, 200 * a), 1)
        SimpleText(p.txt, F_TINY, p.x + p.w * 0.5, oy + p.y + S(13), CA(p.col, 255 * a), TA_C, TA_C)
    end

    Tirets(0, oy + D.yTirets, w, CA(ENCRE_2, 110 * a))

    SimpleText("INSTRUCTIONS", F_TINY, 0, oy + D.yInstr, CA(ENCRE_2, 230 * a), TA_L, TA_T)
    local ly = oy + D.yInstr + S(24)
    for _, l in ipairs(D.desc) do
        if l then
            SimpleText(l, F_BODY, 0, ly, CA(ENCRE, 240 * a), TA_L, TA_T)
            ly = ly + S(26)
        else
            ly = ly + S(10)
        end
    end

    SimpleText("OBJECTIFS", F_TINY, 0, oy + D.yObj, CA(ENCRE_2, 230 * a), TA_L, TA_T)
    for _, o in ipairs(D.objectifs) do
        local oy2 = oy + o.y
        local c = o.fait and ENCRE_VERTE or (o.courant and UI.GOLD or ENCRE_2)
        RNDX.DrawOutlined(S(3), 0, oy2 + S(3), S(18), S(18), CA(c, 230 * a), S(2))
        if o.fait then
            RNDX.Draw(S(2), S(4), oy2 + S(7), S(10), S(10), CA(ENCRE_VERTE, 255 * a))
        elseif o.courant then
            RNDX.Draw(S(2), S(5), oy2 + S(8), S(8), S(8), CA(UI.GOLD, (180 + 75 * sin(f.Clock * 5)) * a))
        end
        for j, l in ipairs(o.lignes) do
            SimpleText(l, F_BODY, S(30), oy2 + (j - 1) * S(25), CA(o.fait and ENCRE_2 or ENCRE, 245 * a), TA_L, TA_T)
        end
        if o.compte then
            SimpleText(o.compte, F_SMALL, w, oy2 + S(2), CA(ENCRE_2, 255 * a), TA_R, TA_T)
        end
    end

    -- la prime, qui defile jusqu'a sa valeur
    SimpleText("PRIME", F_TINY, 0, oy + D.yPrime, CA(ENCRE_2, 230 * a), TA_L, TA_T)
    local kp = OutCubic((f.Clock - D.ne - 0.12) / 0.7)
    local argent, xp = floor(g.argent * kp + 0.5), floor(g.xpVal * kp + 0.5)
    if argent ~= D.argentAff then D.argentAff, D.argentTxt = argent, Milliers(argent) end
    if xp ~= D.xpAff then D.xpAff, D.xpTxt = xp, Milliers(xp) end
    local py = oy + D.yPrime + S(24)
    RNDX.DrawCircle(S(12), py + S(19), S(22), CA(UI.GOLD, 255 * a))
    RNDX.DrawCircleOutlined(S(12), py + S(19), S(14), CA(ENCRE_2, 150 * a), 1)
    SimpleText(D.argentTxt, F_NUM, S(30), py, CA(ENCRE, 255 * a), TA_L, TA_T)
    local ax = S(30) + D.largeurArgent + S(8)
    SimpleText("Ryō", F_BODYB, ax, py + S(8), CA(ENCRE_2, 255 * a), TA_L, TA_T)
    local xx = ax + S(64)
    RNDX.Draw(S(3), xx, py + S(10), S(18), S(18), CA(UI.VIOLET, 255 * a))
    SimpleText(D.xpTxt, F_NUM, xx + S(28), py, CA(ENCRE, 255 * a), TA_L, TA_T)
    SimpleText("XP", F_BODYB, xx + S(28) + D.largeurXp + S(8), py + S(8), CA(ENCRE_2, 255 * a), TA_L, TA_T)
end

-- ── Le tampon (au-dessus de l'ordre) ─────────────────────────────────────────
local DESCENTE = 0.22

local function PeindreTampon(f, pnl, w, h)
    local T = f.Tampon
    if T and T.cle ~= (f.Choix and f.Choix.cle) then T = nil end
    if T then
        local e = f.Clock - T.t
        if not T.impact and e >= DESCENTE then
            T.impact = true
            f:Impact(T, w * 0.5, h * 0.36)
        end
        local ech = 2.6 - 1.6 * OutBack(e / DESCENTE)
        local a = clamp(e / 0.07, 0, 1)
        local cx, cy = w * 0.5, h * 0.36
        local tw, th = T.w, S(96)
        Pousser(MTX_TAMPON, pnl, cx, cy, -13, ech, 0, 0)
        RNDX.DrawOutlined(S(12), cx - tw * 0.5, cy - th * 0.5, tw, th, CA(T.encre, 225 * a), S(5))
        RNDX.DrawOutlined(S(8), cx - tw * 0.5 + S(9), cy - th * 0.5 + S(9), tw - S(18), th - S(18),
            CA(T.encre, 190 * a), S(2))
        SimpleText(T.texte, F_TAMPON, cx, cy - S(4), CA(T.encre, 232 * a), TA_C, TA_C)
        SimpleText(T.sous, F_TINY, cx, cy + th * 0.5 - S(24), CA(T.encre, 210 * a), TA_C, TA_C)
        Relacher()
    end

    -- gouttes d'encre et pieces : un reservoir fixe, reactive a l'impact
    local dt = f.Dt or FrameTime()
    for _, p in ipairs(f.Gouttes) do
        if p.vie > 0 then
            p.vie = p.vie - dt
            p.vx, p.vy = p.vx * (1 - dt * 3.2), p.vy * (1 - dt * 3.2) + p.gravite * dt
            p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
            local ka = clamp(p.vie / p.duree, 0, 1)
            RNDX.DrawCircle(p.x, p.y, p.d, CA(p.col, 230 * ka))
        end
    end
end

-- ── Le bandeau de la mission en cours ────────────────────────────────────────
local function PeindreBandeau(self, w, h)
    local f = self.F
    if not IsValid(f) then return end
    local dt = f.Dt or FrameTime()
    local k = OutCubic((f.Clock - 0.25) / 0.4)
    if k <= 0 then return end
    local B = f.Bd
    self.Survol = Approche(self.Survol or 0, (self:IsHovered() and B.actif) and 1 or 0, dt, 12)

    RNDX.DrawShadows(S(14), 0, 0, w, h, CA(NOIR, 170 * k), S(18), S(22))
    RNDX.Draw(S(14), 0, 0, w, h, CM(UI.SURFACE_2, UI.SURFACE_3, self.Survol, 255 * k))
    RNDX.DrawOutlined(S(14), 0, 0, w, h, CA(UI.BORDER, 255 * k), 1)
    RNDX.Draw(S(3), S(14), S(18), S(3), h - S(36), CA(B.actif and UI.GOLD or UI.DIM, 255 * k))

    if not B.actif then
        SimpleText("AUCUNE MISSION EN COURS", F_H2, S(32), h * 0.5 - S(12), CA(UI.MUTED, 255 * k), TA_L, TA_C)
        SimpleText(B.regle, F_SMALL, S(32), h * 0.5 + S(14), CA(UI.DIM, 255 * k), TA_L, TA_C)
    else
        Sceau(S(62), h * 0.5, S(52), B.rangCol, B.rang, F_SCEAU, k)
        SimpleText("MISSION EN COURS", F_TINY, S(100), S(16), CA(UI.GOLD, 255 * k), TA_L, TA_T)
        SimpleText(B.nom, F_H2, S(100), S(34), CA(UI.TEXT, 255 * k), TA_L, TA_T)
        if self.LargeurFaite ~= w then
            self.LargeurFaite = w
            self.Etape = UI.Clip(B.etape, F_SMALL, w * 0.40 - S(110))
        end
        SimpleText(self.Etape, F_SMALL, S(100), h - S(16), CA(UI.MUTED, 255 * k), TA_L, TA_B)

        -- progression : barre qui se remplit, reflet qui passe
        local bx, bw2 = floor(w * 0.42), floor(w * 0.34)
        local byy, bhh = floor(h * 0.5 + S(4)), S(10)
        self.Rempli = Approche(self.Rempli or 0, B.frac, dt, 5)
        local col = B.validable and UI.SUCCESS or UI.GOLD
        SimpleText(B.avance, F_SMALL, bx, byy - S(8), CA(UI.MUTED, 255 * k), TA_L, TA_B)
        if B.validable then
            local pu = 0.65 + 0.35 * sin(f.Clock * 5)
            SimpleText("PRÊTE À VALIDER", F_TINY, bx + bw2, byy - S(8), CA(UI.SUCCESS, 255 * k * pu), TA_R, TA_B)
        end
        RNDX.Draw(S(5), bx, byy, bw2, bhh, CA(UI.INPUT, 255 * k))
        local fw = floor(bw2 * self.Rempli)
        if fw > 1 then
            RNDX.Draw(S(5), bx, byy, fw, bhh, CA(col, 255 * k))
            local sx, sy = self:LocalToScreen(bx, byy)
            render.SetScissorRect(sx, sy, sx + fw, sy + bhh, true)
            local ref = bx + ((f.Clock * 0.55) % 1.6 - 0.3) * fw
            RNDX.Draw(S(5), ref, byy, S(46), bhh, CA(BLANC, 55 * k))
            render.SetScissorRect(0, 0, 0, 0, false)
        end

        -- le temps qui reste
        if B.fin then
            local reste = B.fin - RealTime()
            local s = max(0, floor(reste))
            if s ~= B.resteAff then B.resteAff, B.resteTxt = s, MinSec(s) end
            local cc = (s < 120 and UI.DANGER) or (s < 300 and UI.WARN) or UI.TEXT
            SimpleText(B.resteTxt, F_NUM, w - S(28), h * 0.5 - S(6), CA(cc, 255 * k), TA_R, TA_C)
            SimpleText("RESTANTES", F_TINY, w - S(28), h * 0.5 + S(20), CA(UI.DIM, 255 * k), TA_R, TA_C)
        end
    end

    -- la prime qui vient de tomber
    local R = f.Recompense
    if R then
        local e = f.Clock - R.t
        if e > 6 then
            f.Recompense = nil
        else
            local kr = OutBack(e / 0.35) * clamp((6 - e) / 0.5, 0, 1)
            local rw, rh = R.w, h - S(20)
            local rx = w - rw - S(10) + (1 - kr) * S(60)
            RNDX.Draw(S(10), rx, S(10), rw, rh, CA(UI.SUCCESS, 235 * clamp(kr, 0, 1)))
            SimpleText("MISSION ACCOMPLIE", F_TINY, rx + rw * 0.5, S(10) + rh * 0.3, CA(BLANC, 255 * clamp(kr, 0, 1)), TA_C, TA_C)
            SimpleText(R.texte, F_H2, rx + rw * 0.5, S(10) + rh * 0.66, CA(BLANC, 255 * clamp(kr, 0, 1)), TA_C, TA_C)
        end
    end
end

-- ── L'horloge du tableau (entete) ────────────────────────────────────────────
local function PeindreHorloge(self, w, h)
    local f = self.F
    if not IsValid(f) then return end
    local k = OutCubic((f.Clock - 0.1) / 0.4)
    if k <= 0 then return end
    local H = f.Hl
    local cx, cy, r = w - S(26), h * 0.5, S(23)
    Arc(cx, cy, r, S(4), 0, pi * 2, CA(UI.BORDER, 255 * k))
    local interv = ARK_MISSIONS.BOARD_RESET_INTERVAL or 1200
    local frac = clamp((H.fin - RealTime()) / interv, 0, 1)
    Arc(cx, cy, r, S(4), -pi * 0.5, -pi * 0.5 + pi * 2 * frac, CA(UI.GOLD, 255 * k))
    local s = max(0, floor(H.fin - RealTime()))
    if s ~= H.resteAff then H.resteAff, H.resteTxt = s, MinSec(s) end
    local xd = cx - r - S(14)
    SimpleText(H.resteTxt, F_H2, xd, cy - S(10), CA(UI.TEXT, 255 * k), TA_R, TA_C)
    SimpleText("NOUVEAUX ORDRES DANS", F_TINY, xd - H.largeurTemps - S(8), cy - S(9), CA(UI.DIM, 255 * k), TA_R, TA_C)
    SimpleText(H.etat, F_TINY, xd, cy + S(13), CA(H.etatCol, 255 * k), TA_R, TA_C)
end

-- Grains de poussiere dans la lumiere du tableau (fond vivant, alpha faible).
local GRAINS = {}
for i = 1, 22 do
    GRAINS[i] = { x = math.Rand(0, 1), o = math.Rand(0, 1), v = math.Rand(0.018, 0.05),
        fx = math.Rand(0.3, 0.9), d = math.random(3, 6), a = math.random(14, 34) }
end

-- ============================================================================
--  LA FENETRE
-- ============================================================================
local function Ouvrir()
    UI = ARK_UI
    -- ark_ui est charge bien avant qu'un joueur n'ouvre le tableau
    if not UI or not UI.Frame then return end
    -- jamais par-dessus un ecran verrouille (creation de personnage)
    if ARK_MENU and ARK_MENU.Locked and IsValid(ARK_MENU.Current) then return end

    K = ScrH() / 1080
    local lp = LocalPlayer()
    local village = IsValid(lp) and lp:GetNWString("CharacterFaction", "") or ""
    local largeurRef = min(1500, floor((ScrW() - 40) / K))

    local f = UI.Frame{
        title = "TABLEAU DES MISSIONS",
        sub = village ~= "" and ("Bureau des missions · " .. village) or "Bureau des missions",
        -- 920 : trois rangees de feuilles tiennent sans defiler en 1080p
        w = largeurRef, h = 920, accent = UI.GOLD,
    }
    MC.Menu = f
    f.Clock, f.Dt = 0, 0
    f.VersionDetail = 0
    f.BaseX, f.BaseY = f:GetPos()
    f.Gouttes = {}
    for i = 1, 26 do f.Gouttes[i] = { vie = 0, duree = 1, x = 0, y = 0, vx = 0, vy = 0, d = 4, gravite = 0, col = ENCRE } end
    f.Bd = { actif = false, regle = "Une mission par créneau de 20 minutes, abandon compris." }
    f.Hl = { fin = RealTime(), resteTxt = "0:00", etat = "", etatCol = UI.DIM, largeurTemps = Largeur("00:00", F_H2) }

    f.OnRemove = function(self)
        if MC.Menu == self then MC.Menu = nil end
    end

    -- Un grand ecran comme les autres : l'inventaire, l'escouade ou la roue
    -- d'emotes ne s'ouvrent pas par-dessus (ARK_MENU:IsAnyOpen), et ECHAP le
    -- ferme. Son animation d'ouverture est la sienne, pas le fondu d'ARK_MENU.
    if ARK_MENU and ARK_MENU.Set then
        f.NoOpenFade = true
        if not ARK_MENU:Set(f) then
            f:Remove()
            return
        end
    end

    local thinkUI = f.Think
    function f:Think()
        if thinkUI then thinkUI(self) end
        if not IsValid(self) then return end
        local now = RealTime()
        local dt = min(FrameTime(), 0.1) * (now < (self.GelJusqua or 0) and 0.06 or 1)
        self.Dt = dt
        self.Clock = self.Clock + dt

        local sec = self.Secousse
        if sec then
            local e = self.Clock - sec.t
            if e >= 0.32 then
                self.Secousse = nil
                self:SetPos(self.BaseX, self.BaseY)
            else
                local amp = sec.f * (1 - e / 0.32)
                self:SetPos(self.BaseX + sin(e * 95) * amp, self.BaseY + cos(e * 71) * amp * 0.6)
            end
        end

        -- le bouton refuse tremble
        local br = self.Tremble
        if br and IsValid(self.BtnMain) and self.BtnMainX then
            local e = self.Clock - br
            if e >= 0.36 then
                self.Tremble = nil
                self.BtnMain:SetPos(self.BtnMainX, self.BtnMain.y0 or 0)
            else
                self.BtnMain:SetPos(self.BtnMainX + sin(e * 70) * S(7) * (1 - e / 0.36), self.BtnMain.y0 or 0)
            end
        end

        if self.FermerA and self.Clock >= self.FermerA then
            self.FermerA = nil
            self:Close()
            return
        end
        if self.Attente and now - self.Attente.t > 6 then
            self.Attente = nil
            self:MajActions()
        end
        if now >= (self.ProchainTic or 0) then
            self.ProchainTic = now + 1
            self:Tic()
        end
    end

    -- ── mise en page ────────────────────────────────────────────────────────
    local body = f.Body
    local bw = body:GetWide()
    body.Paint = function(_, w, h)
        local t = f.Clock
        for i = 1, #GRAINS do
            local gr = GRAINS[i]
            local y = h + S(20) - ((t * gr.v + gr.o) % 1) * (h + S(40))
            local x = gr.x * w + sin(t * gr.fx + gr.o * 6) * S(18)
            RNDX.DrawCircle(x, y, S(gr.d), CA(UI.GOLD, gr.a * (0.55 + 0.45 * sin(t * 1.3 + i))))
        end
    end

    local bandeau = vgui.Create("DButton", body)
    bandeau:SetText("")
    bandeau:Dock(BOTTOM)
    bandeau:SetTall(S(92))
    bandeau:DockMargin(0, S(14), 0, 0)
    bandeau.F = f
    bandeau.Paint = PeindreBandeau
    bandeau.DoClick = function()
        local g = f:GroupeActif()
        if g then f:Choisir(g, true) end
    end
    f.Bandeau = bandeau

    local detail = vgui.Create("EditablePanel", body)
    detail:Dock(RIGHT)
    detail:SetWide(floor(bw * 0.38))
    detail:DockMargin(S(18), 0, 0, 0)
    detail.Paint = function(_, w, h)
        local k = OutCubic((f.Clock - 0.05) / 0.4)
        local g = f.Choix
        Papier(S(4), S(4), w - S(8), h - S(8), g and g.papier or PAPIER, k, 1.4)
        Epingle(w * 0.5, S(15), EPINGLE, k)
        if g then
            SimpleText(g.rang, F_FILIGRANE, w - S(34), h - S(118), CA(g.rangCol, 18 * k), TA_R, TA_B)
        end
    end
    detail.PaintOver = function(pnl, w, h) PeindreTampon(f, pnl, w, h) end
    f.Detail = detail

    -- boutons de l'ordre, sous le texte
    local actions = vgui.Create("EditablePanel", detail)
    actions:Dock(BOTTOM)
    actions:SetTall(S(120))
    actions:DockMargin(S(26), 0, S(26), S(24))
    actions.Paint = function(self, w)
        Tirets(0, S(2), w, CA(ENCRE_2, 90))
        -- lignes coupees quand le texte ou la largeur change (la colonne n'a
        -- pas encore sa largeur quand la fenetre se construit)
        local e = f.Erreur
        if e then
            local age = f.Clock - e.t
            if age > 7 then
                f.Erreur = nil
            else
                if e.largeur ~= w then e.largeur, e.lignes = w, Lignes(e.texte, F_SMALL, w, 3) end
                local ka = clamp(age / 0.15, 0, 1) * clamp((7 - age) / 0.4, 0, 1)
                for i, l in ipairs(e.lignes) do
                    SimpleText(l, F_SMALL, 0, S(12) + (i - 1) * S(19), CA(ENCRE_ROUGE, 255 * ka), TA_L, TA_T)
                end
                return
            end
        end
        if self.RaisonFaite ~= f.RaisonTxt or self.LargeurFaite ~= w then
            self.RaisonFaite, self.LargeurFaite = f.RaisonTxt, w
            self.Lignes = f.RaisonTxt and Lignes(f.RaisonTxt, F_SMALL, w, 2) or {}
        end
        for i, l in ipairs(self.Lignes) do
            SimpleText(l, F_SMALL, 0, S(12) + (i - 1) * S(19), CA(ENCRE_2, 255), TA_L, TA_T)
        end
    end

    f.BtnMain = UI.Button(actions, "", { style = "primary", h = 50, color = UI.GOLD,
        onClick = function() f:ActionPrincipale() end })
    f.BtnSecond = UI.Button(actions, "ABANDONNER", { style = "ghost", h = 50, color = UI.DANGER,
        onClick = function() f:DemanderAbandon() end })
    function actions:PerformLayout(w, h)
        local bh = S(50)
        local y = h - bh
        f.BtnMain.y0 = y
        if f.BtnSecond:IsVisible() then
            local sw = S(170)
            f.BtnSecond:SetPos(0, y)
            f.BtnSecond:SetSize(sw, bh)
            f.BtnMainX = sw + S(12)
            f.BtnMain:SetPos(f.BtnMainX, y)
            f.BtnMain:SetSize(w - sw - S(12), bh)
        else
            f.BtnMainX = 0
            f.BtnMain:SetPos(0, y)
            f.BtnMain:SetSize(w, bh)
        end
    end
    f.Actions = actions

    -- le texte de l'ordre, qui defile s'il est long
    local defil = UI.Scroll(detail)
    defil:Dock(FILL)
    defil:DockMargin(S(28), S(34), S(18), S(8))
    local feuille = vgui.Create("EditablePanel")
    defil:AddItem(feuille)
    feuille:Dock(TOP)
    feuille.F = f
    feuille.Paint = PeindreFeuille
    function feuille:PerformLayout(w)
        if w > 10 and (self.LargeurFaite ~= w or self.VersionFaite ~= f.VersionDetail) then
            self.LargeurFaite, self.VersionFaite = w, f.VersionDetail
            local hauteur = f:PreparerDetail(w)
            if self:GetTall() ~= hauteur then self:SetTall(hauteur) end
        end
    end
    f.Feuille, f.Defil = feuille, defil

    -- les feuilles epinglees
    local grille = UI.Scroll(body)
    grille:Dock(FILL)
    local plan = vgui.Create("EditablePanel")
    grille:AddItem(plan)
    plan:Dock(TOP)
    plan.Cartes = {}
    function plan:PerformLayout(w)
        local ecart, ch = S(14), S(222)
        local cols = max(1, floor((w + ecart) / (S(262) + ecart)))
        local cw = floor((w - ecart * (cols - 1)) / cols)
        for i, c in ipairs(self.Cartes) do
            local col, rang = (i - 1) % cols, floor((i - 1) / cols)
            c:SetPos(col * (cw + ecart), rang * (ch + ecart))
            c:SetSize(cw, ch)
        end
        local th = max(S(240), ceil(#self.Cartes / cols) * (ch + ecart) - ecart)
        if self:GetTall() ~= th then self:SetTall(th) end
    end
    -- jamais une zone vide sans explication
    plan.Paint = function(self, w, h)
        if #self.Cartes > 0 then return end
        SimpleText("Aucun ordre de mission", F_H1, w * 0.5, h * 0.5 - S(12), UI.DIM, TA_C, TA_C)
        SimpleText("Revenez au prochain créneau.", F_SMALL, w * 0.5, h * 0.5 + S(18), CA(UI.DIM, 180), TA_C, TA_C)
    end
    f.Plan = plan

    -- l'horloge du tableau, dans l'entete
    local horloge = vgui.Create("EditablePanel", f)
    horloge:SetSize(S(420), S(56))
    horloge:SetPos(f:GetWide() - S(34) - S(14) - S(22) - S(420), S(16))
    horloge:SetMouseInputEnabled(false)
    horloge.F = f
    horloge.Paint = PeindreHorloge

    -- ── comportement ────────────────────────────────────────────────────────
    function f:SonSurvol()
        local now = RealTime()
        if now - (self.DernierSurvol or 0) < 0.06 then return end
        self.DernierSurvol = now
        Son("survol")
    end

    function f:GroupeDe(id)
        for _, g in ipairs(self.Groupes or {}) do
            for _, i in ipairs(g.ids) do
                if i == id then return g end
            end
        end
    end

    function f:GroupeActif()
        return MC.ActiveMission and self:GroupeDe(MC.ActiveMission) or nil
    end

    function f:ChoixParDefaut()
        local gs = self.Groupes or {}
        local actif = self:GroupeActif()
        if actif then return actif end
        for _, g in ipairs(gs) do
            if g.etat == "libre" then return g end
        end
        return gs[1]
    end

    function f:Choisir(g, parClic)
        if not g then return end
        if self.Choix == g and parClic then return end
        self.Choix = g
        self.Erreur = nil
        self.VersionDetail = self.VersionDetail + 1
        self.Feuille:InvalidateLayout()
        if IsValid(self.Defil) then self.Defil:GetVBar():SetScroll(0) end
        self:MajActions()
        if parClic then
            Son("choix")
            Son("papier")
        end
    end

    --- Textes de l'ordre choisi, coupes a la largeur de la colonne.
    function f:PreparerDetail(w)
        local g = self.Choix
        if not g then self.D = nil return S(40) end
        local ancien = self.D
        local D = { g = g }
        D.ne = (ancien and ancien.cle == g.cle) and ancien.ne or self.Clock
        D.cle = g.cle
        D.argentAff, D.xpAff = -1, -1
        D.entete = "ORDRE DE MISSION · " .. g.rangTxt
        D.nom = Lignes(g.nom, F_DISP, w - S(116), 3)
        D.client = UI.Clip(g.client, F_BODY, w - S(116))

        local y = S(22) + #D.nom * S(44) + S(34)
        y = max(y, S(112))
        D.pilules = {}
        local x = 0
        local function Pil(txt, col)
            if not txt then return end
            local pw = Largeur(txt, F_TINY) + S(20)
            if x > 0 and x + pw > w then x, y = 0, y + S(34) end
            D.pilules[#D.pilules + 1] = { txt = txt, col = col, x = x, y = y, w = pw }
            x = x + pw + S(8)
        end
        Pil(g.genre, g.genreCol)
        Pil("DURÉE " .. string.upper(g.duree), ENCRE_2)
        Pil(g.limiteTxt, ENCRE_2)
        Pil(string.upper(g.gradeTxt), g.etat == "grade" and ENCRE_ROUGE or ENCRE_2)
        y = y + S(26) + S(18)
        D.yTirets = y
        y = y + S(16)
        D.yInstr = y
        -- la mission en cours a peut-etre tire son recit (le chat, son maitre…) :
        -- il passe avant les instructions
        local desc = g.cfg.description or "Aucune instruction."
        local pr = g.etat == "en_cours" and MC.ActiveProgress
        if istable(pr) and istable(pr.recit) and isstring(pr.recit.intro) then desc = pr.recit.intro .. "\n\n" .. desc end
        D.desc = Paragraphes(desc, F_BODY, w - S(4))
        y = y + S(24)
        for _, l in ipairs(D.desc) do y = y + (l and S(26) or S(10)) end
        y = y + S(18)
        D.yObj = y
        y = y + S(26)
        D.objectifs = Objectifs(g, g.etat == "en_cours")
        for _, o in ipairs(D.objectifs) do
            local lw = w - S(30) - (o.compte and S(70) or 0)
            o.lignes = Lignes(o.texte, F_BODY, lw, 3)
            o.y = y
            y = y + #o.lignes * S(25) + S(10)
        end
        y = y + S(12)
        D.yPrime = y
        D.largeurArgent = Largeur(Milliers(g.argent), F_NUM)
        D.largeurXp = Largeur(Milliers(g.xpVal), F_NUM)
        D.argentTxt, D.xpTxt = "0", "0"
        y = y + S(24) + S(48)
        self.D = D
        return y
    end

    --- Boutons et phrase d'explication de l'ordre choisi.
    function f:MajActions()
        local g = self.Choix
        local bm, bs = self.BtnMain, self.BtnSecond
        local raison
        local secondVisible = false
        bm.Style, bm.AccentCol, bm.Enabled = "primary", UI.GOLD, false
        if not g then
            bm.Label = "CHOISISSEZ UN ORDRE"
        elseif self.Attente then
            bm.Label = "ENVOI…"
        elseif g.etat == "libre" then
            bm.Label, bm.Enabled = "ACCEPTER L'ORDRE", true
            raison = "Temps estimé : " .. g.duree .. ". Une fois acceptée, la mission occupe votre créneau de 20 minutes."
        elseif g.etat == "en_cours" then
            local cfg = g.cfg
            local validable = MC.CanShowBoardValidateButton
                and MC.CanShowBoardValidateButton(g.id, cfg, MC.ActiveProgress or {})
            secondVisible = true
            if validable then
                bm.Label, bm.Style, bm.AccentCol, bm.Enabled = "VALIDER AU TABLEAU", "success", UI.SUCCESS, true
                raison = "Objectifs remplis : la prime vous attend."
            else
                bm.Label = "MISSION EN COURS"
                local cour
                for _, o in ipairs(Objectifs(g, true)) do
                    if not o.fait then cour = o break end
                end
                raison = cour and ("En cours : " .. cour.texte) or "Mission en cours."
            end
        elseif g.etat == "creneau" then
            bm.Label = "PROCHAINE MISSION À " .. (g.creneau or "?")
            raison = "Une seule mission par créneau de 20 minutes, abandon compris."
        elseif g.etat == "occupe" then
            bm.Label = "UNE MISSION EST DÉJÀ EN COURS"
            raison = "Terminez ou abandonnez votre mission avant d'en prendre une autre."
        elseif g.etat == "faite" then
            bm.Label = "REVIENT À " .. (g.revient or "?")
            raison = "Vous avez déjà rempli cet ordre ; il revient au tableau à " .. (g.revient or "?") .. "."
        elseif g.etat == "grade" then
            bm.Label = "GRADE INSUFFISANT"
            local req = g.cfg.grade_req
            local nom = req and ((ARK_GetGradeLabel and ARK_GetGradeLabel(req)) or req)
            raison = nom and ("Ordre réservé aux ninjas de grade " .. nom .. " et au-delà.")
                or "Ordre réservé à un autre grade."
        end
        if bs:IsVisible() ~= secondVisible then
            bs:SetVisible(secondVisible)
            self.Actions:InvalidateLayout()
        end
        self.RaisonTxt = raison
    end

    function f:ActionPrincipale()
        local g = self.Choix
        if not g or self.Attente then return end
        if g.etat == "libre" then
            self.Attente = { id = g.id, quoi = "prise", t = RealTime() }
            MC.RequestStartMission(g.id)
        elseif g.etat == "en_cours" then
            self.Attente = { id = g.id, quoi = "validation", t = RealTime() }
            MC.RequestCompleteMission()
        end
        self:MajActions()
    end

    function f:DemanderAbandon()
        local g = self.Choix
        if not g or g.etat ~= "en_cours" then return end
        -- Le verrou est celui du creneau ou la mission a ete PRISE : prise dans
        -- un creneau deja passe, elle n'empeche plus rien apres l'abandon.
        local texte = "Votre progression sera perdue."
        local prochain = MC.FormatBoardGate and MC.FormatBoardGate()
        if prochain then
            texte = "Votre progression sera perdue, et le tableau ne vous proposera pas d'autre mission avant " .. prochain .. "."
        end
        UI.Confirm{
            title = "Abandonner la mission ?",
            text = texte,
            cancel = "GARDER LA MISSION",
            confirm = "ABANDONNER",
            danger = true,
            onConfirm = function()
                -- ECHAP ferme le tableau (ecran ARK_MENU) sans toucher au
                -- dialogue : sa reponse doit valoir, fenetre ouverte ou non
                MC.RequestAbandonMission()
                if IsValid(f) then
                    f.Attente = { id = g.id, quoi = "abandon", t = RealTime() }
                    f:MajActions()
                end
            end,
        }
    end

    --- Le coup de tampon. `fort` : l'impact secoue la fenetre.
    function f:Tamponner(g, texte, encre, sous, fort)
        if not g then return end
        self.Tampon = { cle = g.cle, texte = texte, encre = encre, sous = sous, t = self.Clock,
            fort = fort, w = Largeur(texte, F_TAMPON) + S(70) }
    end

    function f:Impact(T, cx, cy)
        self.GelJusqua = RealTime() + 0.075
        self.Secousse = { t = self.Clock, f = S(T.fort and 8 or 3) }
        Son("tampon")
        Son("tampon2")
        local n = 0
        for _, p in ipairs(self.Gouttes) do
            if n >= 16 then break end
            if p.vie <= 0 then
                n = n + 1
                local ang = math.Rand(0, pi * 2)
                local v = math.Rand(140, 360) * K
                p.x = cx + cos(ang) * T.w * 0.42
                p.y = cy + sin(ang) * S(40)
                p.vx, p.vy = cos(ang) * v, sin(ang) * v
                p.duree = math.Rand(0.35, 0.7)
                p.vie = p.duree
                p.d = S(math.random(3, 7))
                p.gravite = 0
                p.col = T.encre
            end
        end
    end

    --- Pieces d'or qui jaillissent de la prime (mission validee).
    function f:Pieces()
        local D = self.D
        if not D or not IsValid(self.Detail) then return end
        local cx = S(28) + S(60)
        local cy = self.Detail:GetTall() * 0.55
        local n = 0
        for _, p in ipairs(self.Gouttes) do
            if n >= 14 then break end
            if p.vie <= 0 then
                n = n + 1
                local ang = -pi * 0.5 + math.Rand(-0.9, 0.9)
                local v = math.Rand(260, 520) * K
                p.x, p.y = cx + math.Rand(-S(30), S(30)), cy
                p.vx, p.vy = cos(ang) * v, sin(ang) * v
                p.duree = math.Rand(0.7, 1.1)
                p.vie = p.duree
                p.d = S(math.random(8, 12))
                p.gravite = 900 * K
                p.col = UI.GOLD
            end
        end
    end

    function f:Erreur2(texte)
        self.Erreur = { t = self.Clock, texte = texte }
        self.Tremble = self.Clock
        Son("refus")
    end

    --- Le bandeau et l'horloge relisent ce qui les concerne (liste, progression, seconde).
    function f:MajBandeau()
        local B = self.Bd
        local g = self:GroupeActif()
        B.actif = g ~= nil
        B.validable = false
        -- cliquable seulement s'il mene a une mission
        self.Bandeau:SetCursor(B.actif and "hand" or "arrow")
        if g then
            B.nom, B.rang, B.rangCol = g.nom, g.rang, g.rangCol
            local objs = Objectifs(g, true)
            local faits, cour = 0, nil
            for _, o in ipairs(objs) do
                if o.fait then faits = faits + 1 elseif not cour then cour = o end
            end
            local total = max(1, #objs)
            if #objs == 1 and objs[1].compte then
                B.frac = objs[1].frac
                B.avance = objs[1].compte
            else
                B.frac = faits / total
                B.avance = "Étape " .. min(total, faits + 1) .. " / " .. total
            end
            B.validable = MC.CanShowBoardValidateButton
                and MC.CanShowBoardValidateButton(g.id, g.cfg, MC.ActiveProgress or {}) or false
            if B.validable then B.frac, B.avance = 1, "Objectifs remplis" end
            B.etape = cour and cour.texte or (B.validable and "Revenez valider au tableau." or "")
            B.fin = MC.ActiveFinA
            self.Bandeau.LargeurFaite = nil
        end
    end

    function f:MajHorloge()
        local H = self.Hl
        local reste = ARK_MISSIONS.GetSecondsUntilBoardRefresh and ARK_MISSIONS.GetSecondsUntilBoardRefresh() or 0
        H.fin = RealTime() + reste
        local creneau = MC.FormatBoardGate and MC.FormatBoardGate()
        if MC.ActiveMission then
            H.etat, H.etatCol = "MISSION EN COURS", UI.GOLD
        elseif creneau then
            H.etat, H.etatCol = "CRÉNEAU UTILISÉ · PROCHAINE MISSION À " .. creneau, UI.WARN
        else
            H.etat, H.etatCol = "CRÉNEAU LIBRE · UNE MISSION À PRENDRE", UI.SUCCESS
        end
    end

    --- Relit la liste (liste recue, heure qui tourne) sans rien fermer : la
    --- feuille choisie, les animations et le tampon restent.
    function f:Rafraichir()
        local cle = self.Choix and self.Choix.cle
        local groupes = Construire()
        self.Groupes = groupes
        local cartes = self.Plan.Cartes
        local memes = #cartes == #groupes
        if memes then
            for i, g in ipairs(groupes) do
                if cartes[i].G.cle ~= g.cle then memes = false break end
            end
        end
        if memes then
            for i, g in ipairs(groupes) do
                cartes[i].G = g
                cartes[i].LargeurFaite = nil
            end
        else
            for _, c in ipairs(cartes) do c:Remove() end
            self.Plan.Cartes = {}
            for i, g in ipairs(groupes) do self.Plan.Cartes[i] = self:NouvelleCarte(g, i, self.Ouvert) end
            self.Plan:InvalidateLayout()
        end
        local choix
        for _, g in ipairs(groupes) do
            if g.cle == cle then choix = g break end
        end
        self.Choix = choix or self:ChoixParDefaut()
        self.VersionDetail = self.VersionDetail + 1
        self.Feuille:InvalidateLayout()
        self:MajActions()
        self:MajBandeau()
        self:MajHorloge()
        self.Sig = Signature()
    end

    function f:MajProgression()
        self.VersionDetail = self.VersionDetail + 1
        self.Feuille:InvalidateLayout()
        self:MajActions()
        self:MajBandeau()
    end

    function f:Tic()
        local sig = Signature()
        if sig ~= self.Sig then
            self:Rafraichir()
        else
            self:MajHorloge()
        end
    end

    function f:NouvelleCarte(g, i, sansEntree)
        local c = vgui.Create("DButton", self.Plan)
        c:SetText("")
        c.F, c.G = self, g
        c.Survol, c.Choisie = 0, 0
        c.Ne = sansEntree and -10 or (self.Clock + 0.12 + (i - 1) * 0.065)
        -- inclinaison fixe par place : de -1,35 a +1,35 degre, droite au survol
        c.Inclinaison = (((i * 53) % 7) - 3) * 0.45
        c.Paint = PeindreCarte
        c.DoClick = function(pnl) f:Choisir(pnl.G, true) end
        return c
    end

    f:Rafraichir()
    f.Ouvert = true
    -- des delais a jour (le serveur ignore les demandes a moins de 2 s)
    MC.RequestMissionList()
    return f
end

function MC.OpenMissionMenu()
    local f = MC.Menu
    if IsValid(f) and f.Rafraichir then
        f:Rafraichir()
        f:MoveToFront()
        return
    end
    Ouvrir()
end

-- ── Reponses du serveur (branchees dans cl_mission_net.lua) ──────────────────
function MC.OnMissionStarted(id)
    local f = MC.Menu
    if not IsValid(f) or not (f.Attente and f.Attente.quoi == "prise" and f.Attente.id == id) then return end
    f.Attente = nil
    local g = f:GroupeDe(id)
    if g and f.Choix ~= g then f:Choisir(g, false) end
    f:Tamponner(g, "ACCEPTÉ", ENCRE_ROUGE, "BUREAU DES MISSIONS", true)
    f:MajActions()
    -- le temps de voir le tampon, puis on part en mission
    f.FermerA = f.Clock + 1.7
end

function MC.OnMissionCompleted(id, rewards)
    local f = MC.Menu
    if not IsValid(f) then return end
    local attendu = f.Attente and f.Attente.quoi == "validation"
    f.Attente = nil
    local g = f:GroupeDe(id)
    if g and f.Choix ~= g then f:Choisir(g, false) end
    if attendu then
        f:Tamponner(g, "ACCOMPLIE", ENCRE_VERTE, "MISSION VALIDÉE", true)
        f:Pieces()
    end
    rewards = istable(rewards) and rewards or {}
    local texte = "+" .. Milliers(rewards.money) .. " Ryō   +" .. Milliers(rewards.xp) .. " XP"
    f.Recompense = { t = f.Clock, texte = texte, w = max(Largeur(texte, F_H2), Largeur("MISSION ACCOMPLIE", F_TINY)) + S(44) }
    f:MajActions()
end

function MC.OnMissionAbandoned()
    local f = MC.Menu
    if not IsValid(f) then return end
    local attendu = f.Attente and f.Attente.quoi == "abandon"
    local g = attendu and f:GroupeDe(f.Attente.id) or nil
    f.Attente = nil
    if g then
        f:Tamponner(g, "ABANDONNÉE", ENCRE_GRISE, "ORDRE RENDU AU TABLEAU", false)
        Son("abandon")
    end
    f:MajActions()
end

--- Refus du serveur : dit a l'ecran, a la place du chat, si le tableau est
--- ouvert. Renvoie true quand le message a ete affiche.
function MC.OnMissionError(message)
    local f = MC.Menu
    if not IsValid(f) then return false end
    f.Attente = nil
    f:Erreur2(tostring(message or "Action refusée."))
    f:MajActions()
    return true
end

hook.Remove("OnScreenSizeChanged", "ArkMissionMenu_Scale")
hook.Add("OnScreenSizeChanged", "ArkMissionTableau_Polices", function()
    Polices()
    local f = MC.Menu
    if IsValid(f) then
        f:Remove()
        Ouvrir()
    end
end)

hook.Add("GUIMousePressed", "ARK_MISSIONS_OpenMenuTrigger", function(mc)
    if mc ~= MOUSE_LEFT then return end

    local ply = LocalPlayer()
    local trace = ply:GetEyeTrace()

    if IsValid(trace.Entity) and (trace.Entity:GetClass() == "ark_mission_board" or trace.Entity:GetModel() == "models/slayn/arkaia/arkaia_kiri_billboard01/arkaia_kiri_billboard01.mdl") then
        if trace.Fraction * 16384 <= 150 then
            MC.OpenMissionMenu()
        end
    end
end)

print("[ARK MISSIONS] Tableau des missions chargé")

