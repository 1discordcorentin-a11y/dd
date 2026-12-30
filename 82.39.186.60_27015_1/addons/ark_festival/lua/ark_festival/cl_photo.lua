-- oink.industries
-- lua source: addons/ark_festival/lua/ark_festival/cl_photo.lua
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


-- Le studio photo chez le joueur : la vue passe dans l'appareil, le panneau se tient sur le côté,
-- puis compte à rebours, flash, et le tirage encadré quelques secondes.
--
-- Le fond lui-même est une entité (ark_festival_fond) : il n'est dessiné que s'il est à l'écran.

if not CLIENT then return end

local F = ARK_FESTIVAL
local A = F.ACT
local S, COL = F.S, F.COL
local RANG = F.RANG.photo

local TIRAGE = 5                     -- s : même durée que le serveur
local NOM = "ARK_Fest_Photo"

F.LireStand.photo = function(st)
    st.appareil, st.marques = net.ReadVector(), {}
    for i = 1, net.ReadUInt(4) do st.marques[i] = net.ReadVector() end
end

F.Invites.photo = function(st, lp)
    local pos = lp:GetPos()
    if pos:DistToSqr(st.appareil) > 700 * 700 then return end
    for _, m in ipairs(st.marques) do
        local dx, dy = pos.x - m.x, pos.y - m.y
        if dx * dx + dy * dy < 58 * 58 and math.abs(pos.z - m.z) < 50 then
            if not st.ouvert and not F.Gere(st.rang) then return nil, "Studio fermé" end
            return "Poser", st.nom
        end
    end
    if F.Vise(lp, st.appareil, 100) then return "Cadrer", st.nom end
end

-- ── Le fond tendu derrière les poses ────────────────────────────────────────

local Mats = {}
local function Fond(i)
    local f = F.FONDS[i]
    if not f then return nil end
    if Mats[i] == nil then
        local m = Material(f.mat)
        Mats[i] = m and not m:IsError() and m or false
    end
    return Mats[i] or nil
end

local uni = nil
local JOUR = 225                     -- une toile dans la lumière du soir, pas un écran allumé

--- Dessine le haut `k` (0 à 1) du fond `i`, déroulé du haut vers le bas.
function F.DessinerFond(ent, i, l, h, k, devant)
    if k <= 0 then return end
    local m = Fond(i)
    local ang = ent:GetAngles()
    local o = ent:GetPos() + ang:Forward() * devant
    local d, u = ang:Right() * (l / 2), vector_up
    local haut, bas = h, h * (1 - k)
    local c = JOUR
    if not m then                                      -- contenu absent chez lui : une toile unie
        uni = uni or CreateMaterial("ark_fest_toile", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$vertexcolor"] = 1 })
        m, c = uni, 34
    end
    render.SetMaterial(m)
    mesh.Begin(MATERIAL_QUADS, 1)
        -- vu de face, Right() de l'entité part vers la gauche du spectateur
        mesh.Position(o + d + u * haut) mesh.TexCoord(0, 0, 0) mesh.Color(c, c, c, 255) mesh.AdvanceVertex()
        mesh.Position(o - d + u * haut) mesh.TexCoord(0, 1, 0) mesh.Color(c, c, c, 255) mesh.AdvanceVertex()
        mesh.Position(o - d + u * bas)  mesh.TexCoord(0, 1, k) mesh.Color(c, c, c, 255) mesh.AdvanceVertex()
        mesh.Position(o + d + u * bas)  mesh.TexCoord(0, 0, k) mesh.Color(c, c, c, 255) mesh.AdvanceVertex()
    mesh.End()
end

-- ── La vue dans l'appareil ──────────────────────────────────────────────────

local But = { pos = Vector(), yaw = 0, fov = 60 }       -- le cadre demandé par le serveur
local Vue = { pos = Vector(), ang = Angle(), fov = 60 } -- celui qu'on montre, qui le rejoint en douceur
local dedans, drapeau = false, false

local function Plan()
    local k = math.Clamp(FrameTime() * 5, 0, 1)
    Vue.pos = LerpVector(k, Vue.pos, But.pos)
    Vue.ang.y = But.yaw
    Vue.fov = Lerp(k, Vue.fov, But.fov)
    return Vue.pos, Vue.ang, Vue.fov
end

local function EntrerVue()
    if dedans then return end
    dedans = true
    Vue.pos, Vue.ang, Vue.fov = Vector(But.pos), Angle(0, But.yaw, 0), But.fov
    if not _G.ARK_CINEMA_ACTIVE then _G.ARK_CINEMA_ACTIVE, drapeau = true, true end
    if ARK_CINE and ARK_CINE.Play then
        ARK_CINE.Play({ duration = 3600, blendIn = 0.7, blendOut = 0.1, libre = true, shot = Plan })
    end
end

local function QuitterVue()
    if not dedans then return end
    dedans = false
    if drapeau then _G.ARK_CINEMA_ACTIVE, drapeau = false, false end
    if ARK_CINE and ARK_CINE.Play then
        ARK_CINE.Play({ duration = 0.7, blendIn = 0, blendOut = 0.7, libre = true, shot = Plan })
    end
end

-- ── Le panneau ──────────────────────────────────────────────────────────────

local panneau = nil
local pose = 0

local function FermerPanneau(dire)
    if IsValid(panneau) then panneau:Remove() end
    panneau = nil
    if dire then F.Agir(A.POSE, RANG, function() net.WriteUInt(0, 2) net.WriteUInt(0, 5) end) end
end

local function FondActuel()
    for _, e in ipairs(ents.FindByClass("ark_festival_fond")) do return e:GetFond() end
    return 1
end

--- Une vignette de fond : la vue elle-même, son nom dessous.
local function Vignette(parent, x, y, w, h, i)
    local UI = ARK_UI
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetPos(x, y)
    b:SetSize(w, h)
    b.Hover = 0
    b.Paint = function(self, bw, bh)
        self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
        local actif = parent.fond == i
        local m = Fond(i)
        local ih = bh - S(24)
        if m then
            surface.SetMaterial(m)
            local g = 190 + 65 * math.max(self.Hover, actif and 1 or 0)
            surface.SetDrawColor(g, g, g, 255)
            surface.DrawTexturedRect(S(3), S(3), bw - S(6), ih - S(3))
        end
        UI.Out(S(8), 0, 0, bw, bh, actif and UI.C(COL.OR, 230) or UI.C(COL.GLACE, 30 + 60 * self.Hover), actif and 2 or 1)
        F.Texte(F.FONDS[i].nom, actif and "ARK_Fest_PetitB" or "ARK_Fest_Petit", bw / 2, bh - S(13), COL.TEXTE,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function()
        if parent.fond == i then return end
        parent.fond = i
        surface.PlaySound("ui/buttonclickrelease.wav")
        F.Agir(A.POSE, RANG, function() net.WriteUInt(2, 2) net.WriteUInt(i, 5) end)
    end
    return b
end

local function OuvrirPanneau(marque)
    local UI = ARK_UI
    if not UI then return end
    FermerPanneau()
    F.FermerFenetre()
    local f = vgui.Create("DPanel")
    panneau = f
    f:SetSize(ScrW(), ScrH())
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f.Born, f.fond = SysTime(), FondActuel()
    local avecPoses = marque > 0
    local w, m, g = S(316), S(22), S(8)
    local rangs = math.ceil(#F.POSES / 2)
    local vw = math.floor((w - m * 2 - g) / 2)
    local vh = math.floor(vw * 9 / 16) + S(24)
    local lignes = math.ceil(#F.FONDS / 2)
    local h = S(92) + S(22) + lignes * (vh + g) + (avecPoses and (S(26) + rangs * S(40)) or 0) + S(16) + S(46) + S(20)
    local x, y = ScrW() - w - S(24), math.floor((ScrH() - h) / 2)
    f.px, f.py, f.W, f.H = x, y, w, h
    local yFond = S(92)
    local yPose = yFond + S(22) + lignes * (vh + g) + S(6)
    f.Paint = function(self)
        local k = UI.EaseOut(math.Clamp((SysTime() - self.Born) / 0.25, 0, 1))
        F.Verre(x, y, w, h, k)
        F.Texte("STUDIO PHOTO", "ARK_Fest_Sur", x + m, y + S(20), COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255 * k)
        F.Texte(avecPoses and "Ta photo" or "Ton cadrage", "ARK_Fest_Titre", x + m, y + S(37), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255 * k)
        F.Texte("FOND", "ARK_Fest_Sur", x + m, y + yFond, COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255 * k)
        if avecPoses then F.Texte("POSE", "ARK_Fest_Sur", x + m, y + yPose, COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255 * k) end
    end
    f.Fermer = function() FermerPanneau(true) QuitterVue() end
    f.Think = function(self)
        -- un autre joueur a pu changer le fond : la vignette choisie suit
        if (self.relu or 0) < SysTime() then self.relu = SysTime() + 0.5 self.fond = FondActuel() end
    end
    UI.PrendreEchap(f, f.Fermer)
    for i = 1, #F.FONDS do
        local c, l = (i - 1) % 2, math.floor((i - 1) / 2)
        Vignette(f, x + m + c * (vw + g), y + yFond + S(22) + l * (vh + g), vw, vh, i)
    end
    if avecPoses then
        for i, p in ipairs(F.POSES) do
            local c, l = (i - 1) % 2, math.floor((i - 1) / 2)
            local b = F.Bouton(f, x + m + c * (vw + g), y + yPose + S(24) + l * S(40), vw, S(33), p[1], "verre", function()
                pose = i
                F.Agir(A.POSE, RANG, function() net.WriteUInt(1, 2) net.WriteUInt(i, 5) end)
            end)
            b.PaintOver = function(_, bw, bh) if pose == i then UI.Out(S(9), 0, 0, bw, bh, UI.C(COL.OR, 230), 2) end end
        end
    end
    F.Bouton(f, x + m, y + h - S(66), w - m * 2, S(46), "PRENDRE LA PHOTO", "or", function() F.Agir(A.PRENDRE, RANG) end)
    F.Bouton(f, x + w - m - S(80), y + S(22), S(80), S(30), "FERMER", "verre", f.Fermer)
end

-- ── Compte à rebours, flash, tirage ─────────────────────────────────────────

local P = nil                        -- { t (heure du flash), prise, chiffre, panneau (à rouvrir), seul }
local tirage, matTirage

local DATE = nil
local MOIS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }
local PAPIER, ENCRE = Color(246, 241, 230), Color(46, 42, 38)

--- L'image du moment, gardée telle quelle : le tirage ne bouge plus, même si le jeu continue.
local function Saisir()
    if not tirage then
        tirage = GetRenderTarget("ark_fest_tirage_" .. ScrW() .. "x" .. ScrH(), ScrW(), ScrH())
        matTirage = CreateMaterial("ark_fest_tirage_" .. ScrW(), "UnlitGeneric", { ["$ignorez"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 0 })
        matTirage:SetTexture("$basetexture", tirage)
    end
    render.CopyRenderTargetToTexture(tirage)
end

local function FinPhoto()
    hook.Remove("HUDPaintBackground", NOM)
    local rouvrir = P and P.panneau
    P = nil
    if rouvrir and IsValid(panneau) then panneau:SetVisible(true) panneau.Born = SysTime() else QuitterVue() end
end

local function PeindrePhoto()
    local p = P
    if not p then hook.Remove("HUDPaintBackground", NOM) return end
    local t = CurTime() - p.t
    local w, h = ScrW(), ScrH()
    if t < 0 then                                      -- 3, 2, 1
        local n = math.ceil(-t)
        if n ~= p.chiffre then
            p.chiffre, p.vu = n, SysTime()
            surface.PlaySound("buttons/lightswitch2.wav")
        end
        local k = math.Clamp((SysTime() - p.vu) / 0.25, 0, 1)
        F.Voile(w / 2, h * 0.09, S(320), S(220), 150)
        F.Texte(tostring(n), "ARK_Fest_Geant", w / 2, h * 0.09 - S(14) * (1 - k), COL.BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 255 * k)
        return
    end
    if not p.prise then
        p.prise = SysTime()
        Saisir()
    end
    if t > TIRAGE then FinPhoto() return end
    -- le tirage se pose sur la scène assombrie
    local k = ARK_UI.EaseOut(math.Clamp((t - 0.12) / 0.5, 0, 1))
    local fin = math.Clamp((TIRAGE - t) / 0.35, 0, 1)
    surface.SetDrawColor(6, 9, 14, 205 * k * fin)
    surface.DrawRect(0, 0, w, h)
    -- la prise est recadrée en 16:9, quelle que soit la forme de l'écran
    local ph = h * 0.76
    local pw = math.min(ph * 16 / 9, w * 0.9)
    ph = pw * 9 / 16
    local e = 1.06 - 0.06 * k
    pw, ph = pw * e, ph * e
    local b, bas = S(20), S(66)
    local x, y = (w - pw) / 2, (h - ph - bas + b) / 2
    local a = 255 * fin
    surface.SetDrawColor(PAPIER.r, PAPIER.g, PAPIER.b, a)
    surface.DrawRect(x - b, y - b, pw + b * 2, ph + b + bas)
    local du, dv = math.min(1, (h * 16 / 9) / w), math.min(1, (w * 9 / 16) / h)
    surface.SetMaterial(matTirage)
    surface.SetDrawColor(255, 255, 255, a)
    surface.DrawTexturedRectUV(x, y, pw, ph, 0.5 - du / 2, 0.5 - dv / 2, 0.5 + du / 2, 0.5 + dv / 2)
    ENCRE.a = a
    DATE = DATE or (tonumber(os.date("%d")) .. " " .. MOIS[tonumber(os.date("%m"))])
    draw.SimpleText("Festival d'hiver de l'Oasis", "ARK_Fest_Titre", x, y + ph + bas / 2, ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(DATE, "ARK_Fest_Corps", x + pw, y + ph + bas / 2, ENCRE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    -- l'éclair, par-dessus tout
    local eclair = 1 - math.Clamp(t / 0.55, 0, 1)
    if eclair > 0 then
        surface.SetDrawColor(255, 255, 255, 255 * eclair * eclair)
        surface.DrawRect(0, 0, w, h)
    end
end

hook.Add("OnScreenSizeChanged", NOM, function() tirage = nil end)

-- ── Ce que dit le serveur ───────────────────────────────────────────────────

local function ToutFermer()
    FermerPanneau()
    if P then P = nil hook.Remove("HUDPaintBackground", NOM) end
    QuitterVue()
    pose = 0
end

net.Receive(F.NET.PHOTO, function()
    local kind = net.ReadUInt(2)
    if kind == 0 then ToutFermer() return end
    But.pos, But.yaw, But.fov = net.ReadVector(), net.ReadFloat(), net.ReadFloat()
    local t = net.ReadDouble()
    if kind == 1 then
        local marque = net.ReadUInt(4)
        pose = net.ReadUInt(5)
        EntrerVue()
        OuvrirPanneau(marque)
    elseif kind == 3 then
        P = { t = t, panneau = IsValid(panneau) }
        if IsValid(panneau) then panneau:SetVisible(false) end
        EntrerVue()
        hook.Add("HUDPaintBackground", NOM, PeindrePhoto)
    end
end)

hook.Add("ARK_Fest_Eteint", NOM, ToutFermer)

