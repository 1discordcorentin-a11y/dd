-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_carte_staff.lua
--[[---------------------------------------------------------------------------
    Carte M : les staffs en mode admin voient les joueurs des DEUX camps
    (côté client ; le serveur, sv_carte_staff.lua, envoie les positions).

    Mêmes points que ceux de mon camp (rond sombre, disque clair du camp) :
    couleur des Alliés, de l'Axe, gris pour les sans-camp. Le nom du joueur
    s'affiche au survol. Hors mode admin, rien ne change : la carte ne montre
    que mon camp.

    Le même fichier sert aux deux cartes : celle de la prod (textes de cl_hud,
    C.UI) et celle refaite sur LimuleLib v3 (Limule.UI, C.Texte). Accroche :
    LBDH_Carte_PeindreVue(v, w, h), lancée par cl_carte.lua après ses joueurs.
-----------------------------------------------------------------------------]]

local C = LBDH_Capture
local Carte = C and C.Carte
if not Carte or not C.AA then return end

local AA = C.AA

local function LibV3()
    local U = Limule and Limule.UI
    if U and U.S and U.Font and C.Texte then return U end
end

local function S(x)
    local U = LibV3()
    if U then return U.S(x) end
    if C.UI and C.UI.S then return C.UI.S(x) end
    return x * ScrH() / 1080
end

local function Nom(txt, x, y, col)
    local U = LibV3()
    if U then
        C.Texte(U, txt, U.Font(13, 600), x, y, col, TEXT_ALIGN_CENTER, nil, true)
    elseif C.UI and C.UI.Texte and C.HUDFont then
        C.UI.Texte(txt, C.HUDFont("CarteLegende"), x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleTextOutlined(txt, "DermaDefault", x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    end
end

-- Même liste que le serveur (sv_carte_staff.lua) ; ici, seulement pour savoir
-- quand demander. Le serveur refait la vérification.
local GROUPES = {
    ["helpeur"]        = true,
    ["moderateur"]     = true,
    ["administrateur"] = true,
    ["super_admin"]    = true,
    ["admin"]          = true,
    ["superadmin"]     = true,
    ["developpeur"]    = true,
}

local function EnModeAdmin(ply)
    local g = string.lower(ply:GetUserGroup() or "")
    if string.find(g, "anim", 1, true) or not GROUPES[g] then return false end
    if ply.AdminStatus and ply:AdminStatus() then return true end
    if ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked") then return true end
    return false
end

local recus, instant = {}, -100

net.Receive("lbdh_capture_carte_staff", function()
    local t = {}
    for i = 1, net.ReadUInt(8) do
        t[i] = {
            idx = net.ReadUInt(8),
            x   = net.ReadInt(16),
            y   = net.ReadInt(16),
            f   = C.FactionCode(net.ReadUInt(2)),
            nom = net.ReadString(),
        }
    end
    recus, instant = t, CurTime()
end)

-- Vrai tant que des positions fraîches arrivent : cl_carte.lua coupe alors ses
-- propres points de mon camp, pour ne pas les dessiner deux fois.
function Carte.ToutVoir()
    local me = LocalPlayer()
    return IsValid(me) and CurTime() - instant < 1.5 and EnModeAdmin(me)
end

-- Demande renouvelée chaque 0,5 s tant que la carte est ouverte.
local demande = false
timer.Create("lbdh_capture_carte_staff", 0.5, 0, function()
    local me = LocalPlayer()
    local veut = IsValid(me) and IsValid(Carte.pnl) and EnModeAdmin(me)
    if veut or demande then
        net.Start("lbdh_capture_carte_staff")
        net.WriteBool(veut)
        net.SendToServer()
    end
    demande = veut
    if not veut then recus = {} end
end)

hook.Add("LBDH_Carte_PeindreVue", "lbdh_capture_carte_staff", function(v)
    if not Carte.ToutVoir() then return end
    local me = LocalPlayer()
    local mx, my = v:CursorPos()
    local rSurvol = S(9) * S(9)
    local survol, dMin

    local points = {}
    for _, e in ipairs(recus) do
        local p = Entity(e.idx)
        if p ~= me then
            local x, y = e.x, e.y
            -- Joueur connu du client : sa position en direct, plus fluide.
            if IsValid(p) and p:IsPlayer() and not p:IsDormant() then
                local pos = p:GetPos()
                x, y = pos.x, pos.y
            end
            local sx, sy = v:Ecran(x, y)
            points[#points + 1] = { sx, sy, C.CouleurFaction(e.f, true) }
            local d = (sx - mx) ^ 2 + (sy - my) ^ 2
            if d < rSurvol and (not dMin or d < dMin) then survol, dMin = { sx, sy, e }, d end
        end
    end

    AA.Lot(function()
        for _, pt in ipairs(points) do
            AA.Disque(pt[1], pt[2], S(4.5), color_black, 200)
            AA.Disque(pt[1], pt[2], S(3), pt[3], 255)
        end
    end)

    if survol then
        local e = survol[3]
        local nom = e.nom .. (e.f and ("  ·  " .. C.LabelFaction(e.f)) or "")
        Nom(nom, math.Round(survol[1]), math.Round(survol[2] - S(16)), C.CouleurFaction(e.f, true))
    end
end)

