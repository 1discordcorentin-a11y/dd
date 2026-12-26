-- oink.industries
-- lua source: addons/limule_mechanic_system/lua/mechanic_system/client/cl_hud.lua
-- LBDH : HUD de la clé du mécanicien (LimuleLib v3), appelé par SWEP:DrawHUD.
-- Pendant une réparation : carte en bas au centre (titre, genre de la cible, barre ; barre figée et grisée pendant
-- le mini-jeu) et rappel « Clic gauche · Arrêter ». Sinon, en visant une cible à portée : touches « réparer » et
-- « diagnostiquer ». L'état vient des NetworkVars de l'arme, posées par le serveur.
-- LBDH : en pause, gris (Text3 / Text2) au lieu de Warn, qui se confondait avec l'or LBDH (210,160,50 / 230,180,80).
-- Cible intacte : « Intact » à la place de « Réparer » ; roue intacte d'un véhicule abîmé : « Vise la caisse ».
local M = LimuleMechanic
local UI = Limule.UI
local S = UI.S

local function fracArme(wep)
    if wep:GetMecaPause() then return wep:GetMecaFait() end
    local d = wep:GetMecaDuree()
    if d <= 0 then return 0 end
    return math.Clamp((CurTime() - wep:GetMecaDebut()) / d, 0, 1)
end

-- Une ligne d'aide « [touche] action » centrée sur cx. Un élément sans touche = simple état, en Text2.
local function aide(items, cx, cy)
    local K, C = M.K(), UI.Colors
    local font = K.Font(19, 600)
    local gap, sep = S(8), S(22)
    local total = 0
    for i, it in ipairs(items) do
        local tw = it.touche and (UI.TextW(it.touche, K.Font(15, 700)) + S(14) + gap) or 0
        it._w = tw + UI.TextW(it.action, font)
        total = total + it._w + (i > 1 and sep or 0)
    end
    local padX, h = S(14), S(40)
    K.Cadre(cx - total / 2 - padX, cy - h / 2, total + padX * 2, h, S(10), UI.Alpha(C.Bg, 225), C.Line)
    local x = cx - total / 2
    for i, it in ipairs(items) do
        if i > 1 then x = x + sep end
        if it.touche then
            local tw = M.Touche(it.touche, x, cy, 15)
            UI.TextMid(it.action, font, x + tw + gap, cy, C.Text)
        else
            UI.TextMid(it.action, font, x, cy, C.Text2)
        end
        x = x + it._w
    end
end

local GENRE_NOM = { "lbdh_mecano.genre.vehicule", "lbdh_mecano.genre.roue", "lbdh_mecano.genre.char", "lbdh_mecano.genre.lvs" }

function M.DessinerHUD(wep)
    if not IsValid(wep) or not wep.GetMecaActif then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    local K, C = M.K(), UI.Colors
    local sw, sh = ScrW(), ScrH()

    if wep:GetMecaActif() then
        local pause = wep:GetMecaPause()
        local w, h = S(420), S(76)
        local x, y = math.Round((sw - w) / 2), math.Round(sh * 0.78)
        K.Cadre(x, y, w, h, S(10), UI.Alpha(C.Bg, 235), C.Line)
        local ic = S(44)
        UI.RoundRect(x + S(16), y + (h - ic) / 2, ic, ic, S(10), pause and C.Surface2 or UI.Mix(C.Surface2, C.Accent, 0.16))
        UI.DrawIcon(pause and "gauge" or "wrench", x + S(16) + ic / 2, y + h / 2, 22, pause and C.Text2 or C.Accent, "bold")
        local tx = x + S(16) + ic + S(14)
        local tw = x + w - S(18) - tx
        K.TexteMid(M.T(pause and "lbdh_mecano.hud.pause" or "lbdh_mecano.hud.cours"), 19, 700, tx, y + S(26), C.Text)
        K.TexteMid(M.T(GENRE_NOM[wep:GetMecaGenre()] or GENRE_NOM[1]), 15, 500, x + w - S(18), y + S(26), C.Text3, TEXT_ALIGN_RIGHT)
        K.Barre(tx, y + h - S(24), tw, S(8), fracArme(wep), pause and C.Text3 or C.Accent)
        if not pause then
            aide({ { touche = M.NomTouche("+attack", "lbdh_mecano.hud.clic_g"), action = M.T("lbdh_mecano.hud.arreter") } },
                sw / 2, y + h + S(30))
        end
        return
    end

    -- Aide en visant une cible à portée de clé (rien depuis un siège : le serveur refuse).
    if lp:InVehicle() then return end
    local tr = lp:GetEyeTrace()
    if not IsValid(tr.Entity) then return end
    local portee = M.Cfg("Distance")
    if tr.HitPos:DistToSqr(lp:EyePos()) > portee * portee then return end
    local cible, genre = M.Resoudre(tr.Entity)
    if not cible then return end
    local diag = { touche = M.NomTouche("+attack2", "lbdh_mecano.hud.clic_d"), action = M.T("lbdh_mecano.hud.diagnostiquer") }
    if M.ABesoin(cible, genre) then
        aide({
            { touche = M.NomTouche("+attack", "lbdh_mecano.hud.clic_g"),
              action = M.T("lbdh_mecano.hud.reparer", { cible = M.T(M.GENRE_LE[genre] or M.GENRE_LE.vehicule) }) },
            diag,
        }, sw / 2, sh * 0.78 + S(38))
        return
    end
    -- Intact : pas de « Réparer » trompeur. Roue intacte d'un véhicule abîmé : dire où viser. (Côté client, char et
    -- véhicule se jugent pareil : PV en NWFloat et feu en NWBool.)
    local etat = "lbdh_mecano.hud.intact"
    if genre == "roue" then
        local base = cible.GetBaseEnt and cible:GetBaseEnt()
        if IsValid(base) and base.IsSimfphyscar and M.ABesoin(base, "vehicule") then etat = "lbdh_mecano.hud.viser_caisse" end
    end
    aide({ { action = M.T(etat) }, diag }, sw / 2, sh * 0.78 + S(38))
end

