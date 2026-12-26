-- oink.industries
-- lua source: addons/lbdh_activite/lua/lbdh_activite/cl_aerien.lua
--[[ LBDH Activité du front — combats aériens, pour le staff en service. CLIENT.

     Demande du 17/11 : le staff en service doit savoir, sans compter, si les
     combats aériens peuvent commencer. Règle : serveur en actif (hostilité ou
     attaque de base) ET au moins `AerienMin` soldats dans CHAQUE camp, comptés
     comme pour l'actif (recrues, civils et staff exclus). 12 par défaut, réglable
     dans Réglages LBDH > Activité du front.

     Seuls les staffs (sans animateurs) en mode admin (!admin, ou cape de SAM)
     voient :
       - un témoin permanent à droite, juste au-dessus de l'encart « EN VOCAL » :
         vert « AUTORISÉS » ou rouge « INTERDITS », avec la phase et les effectifs ;
       - une pop-up en haut de l'écran quand ça s'ouvre, et une plus courte quand
         ça se referme.

     Tout est tiré de l'état que le serveur envoie déjà à chaque client
     (LBDH_Activite_Etat, renvoyé dès que les effectifs bougent) : aucun message
     réseau en plus. La règle n'empêche aucun décollage : c'est au staff de juger. ]]

local A = LBDH_Activite

local MARGE_DROITE, LARG = 24, 340
local HAUT, HAUTEUR = 404, 58        -- à 1080 de haut, finit 8 px au-dessus de l'encart vocal (470)
local POP_Y, POP_L, POP_H = 150, 600, 92
local POP_DUREE_OUVERT, POP_DUREE_FERME = 8, 6
local CONFIRMER_FERMETURE = 30       -- s : une baisse d'effectif doit tenir ce temps avant la pop-up « suspendus »
local SON_OUVERT = "buttons/blip1.wav"
local SON_FERME  = "buttons/button10.wav"

surface.CreateFont("LBDH_Aerien_Titre", { font = "Rajdhani Bold",   size = 20, weight = 700, antialias = true, extended = true })
surface.CreateFont("LBDH_Aerien_Info",  { font = "Rajdhani Medium", size = 19, weight = 500, antialias = true, extended = true })
surface.CreateFont("LBDH_Aerien_PopT",  { font = "Rajdhani Bold",   size = 32, weight = 700, antialias = true, extended = true })
surface.CreateFont("LBDH_Aerien_PopI",  { font = "Rajdhani Medium", size = 21, weight = 500, antialias = true, extended = true })

-- Mêmes teintes que le témoin vocal (ww2_voice_staff).
local C = {
    fond   = Color(14, 17, 15, 240),
    trait  = Color(255, 255, 255, 18),
    texte  = Color(236, 240, 236),
    doux   = Color(150, 160, 152),
    vert   = Color(88, 200, 120),
    rouge  = Color(222, 70, 60),
}
local tmp1, tmp2, tmp3 = Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)
local function Alpha(dst, src, a)
    dst.r, dst.g, dst.b, dst.a = src.r, src.g, src.b, math.Round(src.a * a)
    return dst
end

--[[---------------------------------------------------------------------------
    La règle
-----------------------------------------------------------------------------]]

local function EnService(ply)
    if not A.EstStaff(ply) then return false end
    if ply.AdminStatus and ply:AdminStatus() then return true end              -- !admin (Improved Admin System)
    if ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked") then return true end -- admin de SAM
    return false
end

-- Hostilité (attaque de base lancée par le cycle comprise) ou statut « attaque de base » du staff.
local function PhaseActive(Cl)
    return Cl.phase == "hostilite" or (Cl.phase == "manuel" and Cl.libelle == A.StatutsManuels.base)
end

-- Statuts posés par le staff (libellés du serveur en capitales) → casse normale.
local NOMS_MANUELS = {
    [A.StatutsManuels.ceremonie] = "Cérémonie",
    [A.StatutsManuels.formation] = "Formation",
    [A.StatutsManuels.prepa]     = "Phase de préparation",
    [A.StatutsManuels.base]      = "Attaque de base",
}

local function NomPhase(Cl)
    if A.Vote and A.Vote.ouvert then return "Vote d'actif" end
    if Cl.phase == "hostilite" then return Cl.libelle ~= "" and "Attaque de base" or "Hostilité" end
    if Cl.phase == "prepa" then return "Préparation" end
    if Cl.phase == "manuel" then return NOMS_MANUELS[Cl.libelle] or "Statut du staff" end
    return "Trêve"
end

-- { ok, actif, min, us, all, phase }
function A.EtatAerien()
    local Cl = A.Client
    local min = A.Cfg().AerienMin or 12
    local e = { min = min, us = Cl.n.US or 0, all = Cl.n.ALL or 0, actif = PhaseActive(Cl), phase = NomPhase(Cl) }
    e.ok = e.actif and e.us >= min and e.all >= min
    return e
end

--[[---------------------------------------------------------------------------
    Pop-ups : à l'ouverture tout de suite ; à la fermeture, tout de suite si
    l'actif s'arrête, après 30 s si c'est un camp qui passe sous le seuil (un
    joueur qui change de poste ne fait pas clignoter l'écran du staff).
-----------------------------------------------------------------------------]]

local suivi = { connu = nil, sousDepuis = nil }
local pop = nil   -- { ouvert, debut, duree, titre, texte }

local function Pop(ouvert, texte, debut)
    pop = {
        ouvert = ouvert, debut = debut or CurTime(), duree = ouvert and POP_DUREE_OUVERT or POP_DUREE_FERME,
        titre = ouvert and "COMBATS AÉRIENS AUTORISÉS" or "COMBATS AÉRIENS SUSPENDUS",
        texte = texte,
    }
    surface.PlaySound(ouvert and SON_OUVERT or SON_FERME)
end
A.PopAerien = Pop

local function Suivre()
    local me = LocalPlayer()
    if not (IsValid(me) and A.Client and A.Client.recu) or (A.Cfg().AerienMin or 12) <= 0 or not EnService(me) then
        -- hors service : on repartira de l'état du moment, sans pop-up
        suivi.connu, suivi.sousDepuis = nil, nil
        return
    end

    local e, now = A.EtatAerien(), CurTime()
    if suivi.connu == nil then suivi.connu = e.ok return end

    if e.ok then
        suivi.sousDepuis = nil
        if not suivi.connu then
            suivi.connu = true
            Pop(true, ("%d contre %d atteint en %s  ·  Alliés %d  ·  Axe %d"):format(e.min, e.min,
                string.lower(e.phase), e.us, e.all))
        end
    elseif suivi.connu then
        if not e.actif then
            suivi.connu, suivi.sousDepuis = false, nil
            Pop(false, "Fin de l'actif : " .. e.phase)
        else
            suivi.sousDepuis = suivi.sousDepuis or now
            if now - suivi.sousDepuis >= CONFIRMER_FERMETURE then
                suivi.connu, suivi.sousDepuis = false, nil
                local court = e.us < e.min and ("Alliés à %d"):format(e.us) or ("Axe à %d"):format(e.all)
                Pop(false, ("%s depuis 30 s (%d requis)"):format(court, e.min))
            end
        end
    end
end
timer.Create("LBDH_Activite_Aerien", 0.5, 0, function()
    local ok, err = pcall(Suivre)
    if not ok then ErrorNoHalt("[LBDH Activité] combats aériens : " .. tostring(err) .. "\n") end
end)

--[[---------------------------------------------------------------------------
    Dessin
-----------------------------------------------------------------------------]]

-- Morceaux de texte à la suite : { texte, couleur, ... }, aligné à gauche.
local function Suite(x, y, font, ...)
    surface.SetFont(font)
    local args = { ... }
    for i = 1, #args, 2 do
        draw.SimpleText(args[i], font, x, y, args[i + 1], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + surface.GetTextSize(args[i])
    end
end

function A.DessinerTemoinAerien(e)
    local x, y = ScrW() - MARGE_DROITE - LARG, HAUT
    local col = e.ok and C.vert or C.rouge

    draw.RoundedBox(8, x, y, LARG, HAUTEUR, C.fond)
    draw.RoundedBox(2, x + 12, y + 10, 3, HAUTEUR - 20, col)

    -- ligne 1 : titre + badge
    draw.SimpleText("COMBATS AÉRIENS", "LBDH_Aerien_Titre", x + 26, y + 18, C.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local badge = e.ok and "AUTORISÉS" or "INTERDITS"
    surface.SetFont("LBDH_Aerien_Titre")
    local bw = surface.GetTextSize(badge) + 20
    draw.RoundedBox(6, x + LARG - 12 - bw, y + 7, bw, 23, Alpha(tmp1, col, 0.22))
    draw.SimpleText(badge, "LBDH_Aerien_Titre", x + LARG - 12 - bw / 2, y + 18, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- ligne 2 : phase · Alliés n · Axe n (en rouge ce qui manque)
    local cPhase = e.actif and C.doux or C.rouge
    local cUS  = e.us  >= e.min and C.texte or C.rouge
    local cALL = e.all >= e.min and C.texte or C.rouge
    Suite(x + 26, y + 42, "LBDH_Aerien_Info",
        e.phase, cPhase, "   ·   Alliés ", C.doux, tostring(e.us), cUS, "   ·   Axe ", C.doux, tostring(e.all), cALL,
        "   ·   " .. e.min .. " requis", C.doux)
end

function A.DessinerPopAerien(p)
    local t = CurTime() - p.debut
    if t >= p.duree then return false end
    local a = math.min(1, t / 0.25, (p.duree - t) / 0.4)
    local glisse = (1 - math.min(1, t / 0.25)) * 12
    local col = p.ouvert and C.vert or C.rouge

    local x, y = math.Round(ScrW() / 2 - POP_L / 2), math.Round(POP_Y - glisse)
    draw.RoundedBox(10, x, y, POP_L, POP_H, Alpha(tmp1, C.fond, a))
    draw.RoundedBox(3, x + 16, y + 16, 5, POP_H - 32, Alpha(tmp2, col, a))
    draw.SimpleText(p.titre, "LBDH_Aerien_PopT", x + 38, y + 34, Alpha(tmp3, col, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(p.texte, "LBDH_Aerien_PopI", x + 38, y + 64, Alpha(tmp2, C.texte, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- filet du temps restant, en bas de la carte
    local r = 1 - t / p.duree
    surface.SetDrawColor(Alpha(tmp3, C.trait, a))
    surface.DrawRect(x + 16, y + POP_H - 6, POP_L - 32, 2)
    surface.SetDrawColor(Alpha(tmp3, col, a * 0.8))
    surface.DrawRect(x + 16, y + POP_H - 6, math.Round((POP_L - 32) * r), 2)
    return true
end

hook.Add("HUDPaint", "LBDH_Activite_Aerien", function()
    local me = LocalPlayer()
    if not (IsValid(me) and A.Client and A.Client.recu) then return end
    if (A.Cfg().AerienMin or 12) <= 0 or not EnService(me) then pop = nil return end

    A.DessinerTemoinAerien(A.EtatAerien())
    if pop and not A.DessinerPopAerien(pop) then pop = nil end
end)

