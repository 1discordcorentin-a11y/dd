-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/mines/30_outils.lua
-- client/mines/30_outils.lua : outils du champ de mines côté client : son du détecteur (intensité envoyée par le
-- serveur, jamais de position), canne et bobine dessinées avec des modèles existants (HL2 signpole001 + plaque
-- ronde hunter circle2x2, teintées), jalons plantés par l'élève (repères à lui seul), petits cadrans des armes.
-- Le client n'a aucune autorité : tout ce qu'il dessine vient de l'état réseau ou du regard du joueur.
local E = LBDH_ENTR
local K = E.UI
local M = E.Mines
local UI = Limule.UI
local A = E.A
local S = UI.S

local DETECTEUR = "weapon_lbdh_detecteur"
local SON_DETECTEUR = "ambient/machines/transformer_loop.wav"   -- ronflement grave (HL2), la hauteur monte au signal

M.signalCible = M.signalCible or 0
M.signalLisse = M.signalLisse or 0
M.signalT = M.signalT or 0
M.Jalons = M.Jalons or {}

local function enExercice()
    return K.Etat and K.Etat.session and K.Etat.jeu == "mines"
end
M.EnExercice = enExercice

-- 255 = bobine hors de la parcelle (le cadran l'écrit) ; sinon intensité 0..100.
A.Net.Receive("mines.signal", function(d)
    M.horsParcelle = d.i == 255
    M.signalCible = M.horsParcelle and 0 or math.min(d.i, 100) / 100
    M.signalT = CurTime()
end)

-- Hors parcelle tant que le serveur le redit (il renvoie l'état toutes les secondes) ; oublié au-delà de 1,5 s.
local function horsParcelle()
    return M.horsParcelle == true and CurTime() - (M.signalT or 0) < 1.5
end

-- Polices des étiquettes 3D2D (panneau, mines) : taille FIXE en unités du monde, sans UI.S, sinon le texte
-- déborde de sa boîte hors 1080p. Une police par (px, graisse), créée une fois.
M._polices3D = M._polices3D or {}
function M.Police3D(px, poids)
    local nom = "LBDH_ENTR.3d." .. poids .. "@" .. px
    if not M._polices3D[nom] then
        surface.CreateFont(nom, {
            font = (UI.Families and UI.Families.text and UI.Families.text[poids]) or "Manrope",
            size = px, weight = poids, extended = true, antialias = true,
        })
        M._polices3D[nom] = true
    end
    return nom
end

-- === Son ===========================================================================

local function arreterSon()
    if M._son then M._son:Stop() M._son = nil end
    timer.Remove("lbdh_entr_mines_son")
end
M.ArreterSon = arreterSon

-- Appelé par le SWEP (Think client) tant qu'il est en main.
function M.SonDetecteur(wep)
    local lp = LocalPlayer()
    if not IsValid(lp) or wep:GetOwner() ~= lp then return end
    if not M._son then
        M._son = CreateSound(lp, SON_DETECTEUR)
        if not M._son then return end
        M._son:PlayEx(0, 60)
        -- filet : arme rangée, jetée ou joueur mort -> silence (un seul petit timer, tant que le son existe)
        timer.Create("lbdh_entr_mines_son", 0.5, 0, function()
            local p = LocalPlayer()
            local w = IsValid(p) and p:GetActiveWeapon()
            if not IsValid(p) or not p:Alive() or not IsValid(w) or w:GetClass() ~= DETECTEUR then arreterSon() end
        end)
    end
    if CurTime() - M.signalT > 1.5 then M.signalCible = 0 end
    M.signalLisse = Lerp(math.min(FrameTime() * 10, 1), M.signalLisse, M.signalCible)
    local i = M.signalLisse
    local vol = enExercice() and (0.16 + 0.6 * i) or 0.08
    M._son:ChangeVolume(vol, 0.1)
    M._son:ChangePitch(math.Clamp(58 + 150 * i, 50, 230), 0.1)
end

-- === Canne et bobine ===============================================================

local ROD, COIL = "models/props_c17/signpole001.mdl", "models/hunter/tubes/circle2x2.mdl"
local DIAMETRE_BOBINE = 0.40 * M.U
local EPAISSEUR_CANNE = 1.1

local function cs(modele)
    local e = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    local mins, maxs = e:GetModelBounds()
    e.lbdh = { mins = mins, maxs = maxs }
    return e
end

local function modeles()
    if not IsValid(M._csCanne) then M._csCanne = cs(ROD) end
    if not IsValid(M._csBobine) then M._csBobine = cs(COIL) end
    return M._csCanne, M._csBobine
end

local mat = Matrix()
local function segment(e, a, b, epaisseur)
    local d = b - a
    local len = d:Length()
    if len < 1 then return end
    local ang = d:Angle()
    ang = Angle(ang.p + 90, ang.y, 0)   -- l'axe Z du modèle suit le segment
    local bb = e.lbdh
    local h = math.max(bb.maxs.z - bb.mins.z, 1)
    local sx = epaisseur / math.max(bb.maxs.x - bb.mins.x, 0.5)
    local sy = epaisseur / math.max(bb.maxs.y - bb.mins.y, 0.5)
    local sz = len / h
    mat:Identity()
    mat:Scale(Vector(sx, sy, sz))
    e:EnableMatrix("RenderMultiply", mat)
    e:SetRenderOrigin(a - ang:Up() * (bb.mins.z * sz))
    e:SetRenderAngles(ang)
    e:SetupBones()
    e:DrawModel()
end

local function disque(e, centre, yaw)
    local bb = e.lbdh
    local s = DIAMETRE_BOBINE / math.max(bb.maxs.x - bb.mins.x, 1)
    mat:Identity()
    mat:Scale(Vector(s, s * 0.8, 1))
    e:EnableMatrix("RenderMultiply", mat)
    e:SetRenderOrigin(centre)
    e:SetRenderAngles(Angle(0, yaw, 0))
    e:SetupBones()
    e:DrawModel()
end

-- Même règle que le serveur (M.Bobine) : la bobine s'éloigne quand on regarde loin, se lève quand on regarde
-- au-dessus de l'horizon.
local function bobine(ply)
    local D = M.Detecteur
    local ea = ply:EyeAngles()
    local p = math.NormalizeAngle(ea.p)
    local t = math.Clamp((p - D.Bobine.loinP) / (D.Bobine.procheP - D.Bobine.loinP), 0, 1)
    local d = D.Bobine.loin + (D.Bobine.proche - D.Bobine.loin) * t
    local f = Angle(0, ea.y, 0):Forward()
    local pos = ply:GetPos() + f * d
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, 60), mask = MASK_SOLID_BRUSHONLY })
    local sol = tr.Hit and tr.HitPos or pos
    local air = p < D.PitchAir
    return sol + Vector(0, 0, air and 34 or 2.5), ea.y, sol
end
M.BobineClient = bobine

function M.DessinerDetecteur(ply, premiere)
    if not IsValid(ply) then return end
    local canne, plaque = modeles()
    if not canne or not plaque then return end
    local centre, yaw = bobine(ply)
    local main
    if premiere then
        local ea = EyeAngles()
        main = EyePos() + ea:Forward() * 16 + ea:Right() * 8 - ea:Up() * 14
    else
        local os = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        main = os and ply:GetBonePosition(os) or (ply:GetPos() + Vector(0, 0, 40))
    end
    render.SetColorModulation(0.33, 0.35, 0.26)   -- vert olive
    segment(canne, main, centre + Vector(0, 0, 1.5), EPAISSEUR_CANNE)
    disque(plaque, centre, yaw)
    render.SetColorModulation(1, 1, 1)
end

-- Première personne : le viewmodel est caché, la canne part du bas de l'écran vers la bobine posée au sol.
hook.Add("PostDrawOpaqueRenderables", "lbdh_entr_mines_detecteur", function(_, skybox)
    if skybox then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or lp:ShouldDrawLocalPlayer() then return end
    local w = lp:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= DETECTEUR then return end
    M.DessinerDetecteur(lp, true)
end)

-- === Jalons ========================================================================
-- Repères de l'élève, chez lui seul : ils ne disent rien au serveur et ne trichent sur rien.

function M.PlanterJalon()
    if not enExercice() then return end
    local _, _, sol = bobine(LocalPlayer())
    local j = M.Jalons
    if #j >= 12 then table.remove(j, 1) end
    j[#j + 1] = sol
    K.Son("clic")
end

local blanc = Material("vgui/white")
local corde = Material("cable/rope")
local COL_JALON, COL_FANION = Color(235, 232, 220), Color(240, 240, 235)
hook.Add("PostDrawTranslucentRenderables", "lbdh_entr_mines_jalons", function(_, skybox)
    if skybox then return end
    if #M.Jalons == 0 then return end
    if not enExercice() then M.Jalons = {} return end
    local haut = Vector(0, 0, 16)
    render.SetMaterial(corde)
    for _, p in ipairs(M.Jalons) do render.DrawBeam(p, p + haut, 1.2, 0, 1, COL_JALON) end
    render.SetMaterial(blanc)
    local ea = EyeAngles()
    local n = -ea:Forward()
    for _, p in ipairs(M.Jalons) do
        render.DrawQuadEasy(p + haut + ea:Right() * 2.2 - Vector(0, 0, 1.5), n, 4.4, 3, COL_FANION, 180)
    end
end)

-- === Cadrans (DrawHUD des armes) ====================================================

-- Texte coupé à maxW (sans info-bulle : un HUD n'a pas de panneau).
local function fit(t, font, x, y, maxW, col, ax, ay)
    return draw.SimpleText(UI.Ellipsis(t, font, maxW), font, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

local function carte(w, h)
    local x, y = ScrW() - S(28) - w, ScrH() - S(170) - h
    local C = UI.Colors
    K.Cadre(x, y, w, h, S(10), C.Bg, C.Line)
    return x, y
end

-- Détecteur : SCR-625 = cadran (anneau gradué 0-10) ; Frankfurt 42 = écoute au casque seule, état du zéro.
function M.HUDDetecteur(wep)
    if not IsValid(wep) then return end
    local C = UI.Colors
    local modele = wep:GetModele() == 2 and "german" or "us"
    -- Frankfurt 42 : une ligne de plus pour le geste du zéro (« R maintenu 2 s, bobine en l'air »)
    local w, h = S(360), (modele == "german" and enExercice()) and S(132) or S(118)
    local x, y = carte(w, h)
    local cx, cy, r = x + S(20) + S(34), y + h / 2, S(34)
    if not enExercice() then
        UI.DrawIcon("headphones", cx, cy, 26, C.Text3)
    elseif modele == "us" then
        local i = M.signalLisse
        K.Anneau(cx, cy, r, S(6), i, i > 0.6 and C.Warn or C.Accent)
        K.TexteMid(string.format("%.0f", i * 10), 25, 700, cx, cy - S(4), C.Text, TEXT_ALIGN_CENTER)
        K.TexteMid(Limule.L("lbdh_entr.mines.hud.cadran"), 15, 500, cx, cy + S(19), C.Text3, TEXT_ALIGN_CENTER)
    else
        UI.Dot(cx, cy, r * 2, UI.Mix(C.Surface2, C.Accent, 0.14))
        UI.DrawIcon("headphones", cx, cy, 30, C.Accent, "bold")
    end

    local tx = cx + r + S(18)
    local maxW = x + w - tx - S(14)
    fit(Limule.L("lbdh_entr.mines.outil.detecteur_" .. modele), K.Font(19, 700), tx, y + S(16), maxW, C.Text)
    if not enExercice() then
        K.Paragraphe(Limule.L("lbdh_entr.mines.notif.hors_detecteur"), 15, 500, tx, y + S(44), maxW, C.Text2)
        return
    end
    -- bobine hors de la parcelle : le dire, au lieu d'un silence qu'on prendrait pour « pas de métal »
    if horsParcelle() then
        UI.Dot(tx + S(5), y + S(56), S(8), C.Warn)
        fit(Limule.L("lbdh_entr.mines.hud.hors"), K.Font(15, 600), tx + S(16), y + S(56), maxW - S(16), C.Warn,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    else
        local sens = wep:GetSensible() and Limule.L("lbdh_entr.mines.hud.haute") or Limule.L("lbdh_entr.mines.hud.basse")
        fit(Limule.L("lbdh_entr.mines.hud.sensibilite") .. " : " .. sens, K.Font(15, 500), tx, y + S(46), maxW, C.Text2)
    end
    if modele == "german" then
        local debut = wep:GetZeroDebut()
        if debut > 0 then
            local f = math.Clamp((CurTime() - debut) / M.Detecteur.DureeZero, 0, 1)
            K.Texte(Limule.L("lbdh_entr.mines.hud.reglage"), 15, 600, tx, y + S(70), C.Accent)
            K.Barre(tx, y + S(94), maxW, S(6), f)
        else
            local z = wep:GetZero()
            local cle = z == 1 and "zero_ok" or (z == 2 and "zero_faux" or "zero_non")
            local col = z == 1 and C.Ok or (z == 2 and C.Bad or C.Warn)
            UI.Dot(tx + S(5), y + S(80), S(8), col)
            fit(Limule.L("lbdh_entr.mines.hud.zero") .. " : " .. Limule.L("lbdh_entr.mines.hud." .. cle),
                K.Font(15, 600), tx + S(16), y + S(80), maxW - S(16), C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if z ~= 1 then
                -- le geste, sur sa propre ligne (« R maintenu 2 s, bobine en l'air » : ~205 px pour 224 px)
                fit(Limule.L("lbdh_entr.mines.hud.zero_aide"), K.Font(15, 500), tx + S(16), y + S(94), maxW - S(16), C.Text3)
            end
        end
    else
        K.Texte(Limule.L("lbdh_entr.mines.hud.casque"), 15, 500, tx, y + S(70), C.Text3)
    end
end

-- Sonde : angle du regard, barre verte en biais, rouge à la verticale (règle d'exercice).
function M.HUDSonde()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local C = UI.Colors
    local w, h = S(300), S(96)
    local x, y = carte(w, h)
    local p = math.Clamp(math.NormalizeAngle(lp:EyeAngles().p), -90, 90)
    local lim = M.Sonde.PitchVertical
    local bon = p <= lim
    UI.RoundRect(x + S(16), y + S(16), S(40), S(40), S(10), UI.Mix(C.Surface2, bon and C.Accent or C.Bad, 0.16))
    UI.DrawIcon("ruler", x + S(36), y + S(36), 20, bon and C.Accent or C.Bad, "bold")
    local tx = x + S(70)
    K.Texte(Limule.L("lbdh_entr.mines.outil.sonde") .. " · " .. math.max(0, math.Round(p)) .. "°", 19, 700, tx, y + S(14), C.Text)
    fit(Limule.L("lbdh_entr.mines.hud.sonde"), K.Font(15, 500), tx, y + S(40), x + w - tx - S(14), C.Text2)
    K.Barre(x + S(16), y + h - S(22), w - S(32), S(6), math.max(p, 0) / 90, bon and C.Ok or C.Bad)
    -- repère de la limite
    local lx = x + S(16) + (w - S(32)) * lim / 90
    UI.RoundRect(lx - S(1), y + h - S(26), S(2), S(14), S(1), C.Text3)
end

