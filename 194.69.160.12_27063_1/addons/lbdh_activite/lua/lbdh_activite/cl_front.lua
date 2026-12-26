-- oink.industries
-- lua source: addons/lbdh_activite/lua/lbdh_activite/cl_front.lua
--[[ LBDH Activité du front — cadre de la phase en cours (coin haut-droit). CLIENT.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement : textes en UI.TextMid avec UI.Font aux tailles
     sûres (24, 20, 14), filet en UI.RoundRect, couleurs lues dans UI.Colors au dessin, tailles en UI.S.
     Avant : polices et couleurs de l'ancienne lib (v2), mots en capitales calés à la main sur leur hauteur.

     Le style validé ne change pas (ébauche C du 28/09, retenue le 30/09 : le style étiquette, sur fond plein,
     gâchait l'immersion) : pas de fond, le mot de la phase dans sa couleur et le chrono en blanc, ombre portée,
     filet fin du temps restant dessous. En trêve et pendant les statuts du staff, le tout est atténué.
     Même colonne que le cadre NLR et le panneau de vote : calé sur leur bord droit.

     Les mots sont écrits en casse normale (« Trêve », « Hostilité ») : plus de capitales. Les statuts posés par
     le staff arrivent du serveur en capitales (ils servent aussi au chat et au journal) : AFFICHES donne leur
     écriture à l'écran.
     Sans la lib v3 : une ligne de texte du jeu, pour que la phase reste lisible. ]]

local A = LBDH_Activite

-- Ton de la phase -> couleur du thème.
local TONS = { danger = "Bad", succes = "Ok", accent = "Accent" }

local AFFICHES = {
    ["CÉRÉMONIE"]            = "Cérémonie",
    ["FORMATION"]            = "Formation",
    ["PHASE DE PRÉPARATION"] = "Phase de préparation",
    ["ATTAQUE DE BASE"]      = "Attaque de base",
    ["HOSTILITÉ"]            = "Hostilité",
    ["PRÉPARATION"]          = "Préparation",
    ["TRÊVE"]                = "Trêve",
}
local function Afficher(libelle) return AFFICHES[libelle] or libelle end

-- Ton d'un statut manuel (libellés reçus en capitales : string.lower ne baisse pas « É »).
local function TonManuel(libelle)
    if string.find(libelle, "ATTAQUE", 1, true) then return "danger" end
    if string.find(libelle, "FORMATION", 1, true) or string.find(libelle, "MONIE", 1, true) then return "succes" end
    return "accent"
end

--[[---------------------------------------------------------------------------
    Ce que le cadre affiche, tiré de l'état reçu du serveur
      etat  : mot principal       ton   : "danger" / "succes" / "accent"
      fin   : heure de fin (chrono + jauge), debut : début de la phase
      note  : petit texte dessous quand il n'y a pas de chrono
-----------------------------------------------------------------------------]]

function A.InfosFront()
    local C, V, now = A.Client, A.Vote, CurTime()
    local i = {}

    if V and V.ouvert then
        i.etat, i.ton, i.fin = "Vote", "accent", V.fin
        i.debut = V.fin - ((A.Cfg().DureeVote) or 60)
    elseif C.phase == "treve" then
        i.etat, i.ton = "Trêve", "succes"
        local cible = math.max(C.fin, C.prochainVote)
        if C.auto and C.fin > 0 and cible > now then
            i.fin, i.debut = cible, C.debut
        elseif C.auto and math.min(C.n.US, C.n.ALL) < C.min then
            i.note = "Vote à " .. C.min .. " contre " .. C.min
        elseif C.auto and (A.Cfg().EcartVote or 0) > 0 and math.abs(C.n.US - C.n.ALL) >= A.Cfg().EcartVote then
            i.note = "Camps déséquilibrés"
        end
    elseif C.phase == "prepa" then
        i.etat, i.ton, i.fin, i.debut = "Préparation", "accent", C.fin, C.debut
    elseif C.phase == "hostilite" then
        i.etat, i.ton, i.fin, i.debut = C.libelle ~= "" and Afficher(C.libelle) or "Hostilité", "danger", C.fin, C.debut
    else
        i.etat = C.libelle ~= "" and Afficher(C.libelle) or "Trêve"
        i.ton = TonManuel(C.libelle)
    end

    return i
end

--[[---------------------------------------------------------------------------
    Dessin
-----------------------------------------------------------------------------]]

--[[ Position en fractions d'écran (repère 2560x1440), comme le cadre NLR et le panneau de vote de la colonne :
     le cadre reste calé sur leur bord droit quelle que soit l'échelle de la lib. Les tailles, elles, sont en
     UI.S. Le cadre Escouade (ww2_squads, refait le 09/11) commence plus bas, à S(150) : contrôlé dans l'aperçu
     aux échelles 0,75 et 1,5 et en 1280x720, le mot, le filet et la note restent au-dessus de lui. ]]
local function BordDroit() return ScrW() - math.Round(ScrW() * 25 / 2560) end
local function Ligne() return math.Round(ScrH() * 70 / 1440) end

-- Texte calé à droite sur x, centré à l'œil sur cy, avec son ombre portée (le texte est posé sur le jeu, sans fond).
local function Texte(UI, txt, police, x, cy, col)
    local d = math.max(1, UI.S(1))
    UI.TextMid(txt, police, x + d, cy + d, UI.Alpha(color_black, 190 * (col.a or 255) / 255), TEXT_ALIGN_RIGHT)
    UI.TextMid(txt, police, x, cy, col, TEXT_ALIGN_RIGHT)
end

-- Plus grande police (24 puis 20) où `txt` tient dans `largeur` ; renvoie la police et la largeur du texte.
local TAILLES = { 24, 20 }
local function Ajuster(UI, txt, largeur)
    local police, l
    for _, taille in ipairs(TAILLES) do
        police = UI.Font(taille, 700)
        l = UI.TextW(txt, police)
        if l <= largeur then break end
    end
    return police, l
end

function A.DessinerFront(i, UI)
    local S, C, now = UI.S, UI.Colors, CurTime()
    local dx = BordDroit()
    local w = S(222)                    -- largeur de la colonne
    local cy = Ligne()

    -- plus discret quand il ne se passe rien (trêve, statut du staff)
    local alpha = i.ton == "succes" and 200 or 255
    local cEtat = UI.Alpha(C[TONS[i.ton] or "Accent"] or C.Accent, alpha)
    -- blanc et non C.Text : le texte est sur le jeu, pas sur une surface du thème
    local cBlanc = UI.Alpha(color_white, alpha)

    if i.fin and i.fin > now then
        local chrono = A.Chrono(i.fin - now)
        local pc = UI.Font(24, 600)
        -- largeur prise sur des « 0 » : le mot de la phase ne bouge pas d'un pixel à chaque seconde
        local lt = UI.TextW((string.gsub(chrono, "%d", "0")), pc)
        Texte(UI, chrono, pc, dx, cy, cBlanc)
        local pe, le = Ajuster(UI, i.etat, w - lt - S(10))
        Texte(UI, i.etat, pe, dx - lt - S(10), cy, cEtat)

        -- filet du temps restant : il se vide vers la droite, comme la jauge du NLR
        if i.debut and i.fin > i.debut then
            local ratio = math.Clamp((i.fin - now) / (i.fin - i.debut), 0, 1)
            local fw = math.max(w, le + S(10) + lt)
            local fy, fh = cy + S(16), math.max(2, S(2))
            UI.RoundRect(dx - fw, fy, fw, fh, fh, UI.Alpha(color_black, 110))
            UI.RoundRect(dx - fw * ratio, fy, fw * ratio, fh, fh, cEtat)
        end
    else
        Texte(UI, i.etat, (Ajuster(UI, i.etat, w)), dx, cy, cEtat)
        if i.note then
            Texte(UI, i.note, UI.Font(14, 600), dx, cy + S(21), UI.Alpha(color_white, alpha * 0.8))
        end
    end
end

-- Sans LimuleLib v3 : la phase et son chrono sur une ligne, police du jeu.
local function DessinerSansLib(i)
    local texte = i.etat
    if i.fin and i.fin > CurTime() then
        texte = texte .. "  " .. A.Chrono(i.fin - CurTime())
    elseif i.note then
        texte = texte .. " · " .. i.note
    end
    draw.SimpleTextOutlined(texte, "Trebuchet24", BordDroit(), Ligne(), color_white,
        TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
end

hook.Add("HUDPaint", "LBDH_Activite_Front", function()
    if not (A.Client and A.Client.recu) then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    -- crochet commun aux affichages du coin de l'écran : un addon (lbdh_reanimation) peut le libérer.
    -- C'est un nom de crochet, pas un appel à l'ancienne lib.
    if hook.Run("LimuleLib.HUD.Masquer", ply) == true then return end

    local i = A.InfosFront()
    local UI = A.UIv3()
    if UI then A.DessinerFront(i, UI) else DessinerSansLib(i) end
end)

--[[---------------------------------------------------------------------------
    Drapeaux figés : la barre du point dit pourquoi
-----------------------------------------------------------------------------]]

hook.Add("LBDH_Capture_TexteDesactive", "LBDH_Activite_Drapeaux", function()
    local C = A.Client
    if not (C and C.recu) or not A.Cfg().FigerDrapeaux then return end
    if C.phase == "hostilite" or (C.phase == "manuel" and C.libelle == A.StatutsManuels.base) then return end
    if C.phase == "prepa" then return "Préparation : drapeau figé" end
    if C.phase == "manuel" then return "Drapeau figé" end
    return "Trêve : drapeau figé"
end)

