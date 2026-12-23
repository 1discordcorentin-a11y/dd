-- oink.industries
-- lua source: addons/kvn_faussaire/lua/kvn_fx/cl_props.lua





local F = KvnFx
local C = F.Config

local function polices()
    surface.CreateFont("KvnFx.EcranGros", { font = "Kaven Texte Fort", size = 44, weight = 400, antialias = true, extended = true })
    surface.CreateFont("KvnFx.EcranPetit", { font = "Kaven Texte Moyen", size = 28, weight = 400, antialias = true, extended = true })
    surface.CreateFont("KvnFx.Etiquette", { font = "Kaven Texte Fort", size = 40, weight = 400, antialias = true, extended = true })
    surface.CreateFont("KvnFx.EtiquetteSous", { font = "Kaven Texte Moyen", size = 32, weight = 400, antialias = true, extended = true })
end
polices()


F.EcranPresse = F.EcranPresse or { pos = Vector(-8, 14.9, 55.4), ang = Angle(0, 180, 34), echelle = 0.022 }

local AMBRE, LAGON, CORAIL = Color(242, 181, 68), Color(29, 211, 192), Color(240, 106, 90)

function F.DessinerPresse(ent)
    ent:DrawModel()
    local dist = LocalPlayer():GetPos():DistToSqr(ent:GetPos())
    if dist > 350 * 350 then return end
    local e = F.EcranPresse
    local pos = ent:LocalToWorld(e.pos)
    local ang = ent:LocalToWorldAngles(e.ang)
    local papier, film = ent:GetNWInt("Papier", 0), ent:GetNWInt("Film", 0)
    local debut, duree = ent:GetNWFloat("ImpDebut", 0), ent:GetNWFloat("ImpDuree", 0)
    local enCours = duree > 0 and CurTime() < debut + duree
    local w, h = 460, 190
    cam.Start3D2D(pos, ang, e.echelle)
        draw.RoundedBox(18, -w / 2, -h / 2, w, h, Color(10, 13, 15, 245))
        draw.RoundedBox(14, -w / 2 + 8, -h / 2 + 8, w - 16, h - 16, Color(16, 22, 25, 255))
        local x, y = -w / 2 + 28, -h / 2 + 26
        draw.SimpleText("PS-9", "KvnFx.EcranPetit", x, y, Color(140, 150, 156))
        local statut, couleur
        if enCours then
            local k = math.Clamp((CurTime() - debut) / duree, 0, 1)
            local phases = { "IMPRESSION", "PLASTIFICATION", "DÉCOUPE", "MISE SOUS PLI" }
            statut, couleur = phases[math.min(4, math.floor(k * 4) + 1)] .. "  " .. math.floor(k * 100) .. " %", AMBRE
            draw.RoundedBox(4, x, y + 110, w - 56, 8, Color(37, 44, 49))
            draw.RoundedBox(4, x, y + 110, (w - 56) * k, 8, AMBRE)
        elseif papier <= 0 then
            statut, couleur = "PLUS DE PAPIER", CORAIL
        else
            statut, couleur = "PRÊTE", LAGON
        end
        draw.SimpleText(statut, "KvnFx.EcranGros", x, y + 34, couleur)
        if not enCours then
            draw.SimpleText("Papier " .. papier .. "/" .. (C.Presse.papierMax or 10) .. "     Film " .. film .. "/" .. (C.Presse.filmMax or 5),
                "KvnFx.EcranPetit", x, y + 96, Color(170, 180, 186))
        end

        local allume = not enCours or math.floor(CurTime() * 3) % 2 == 0
        draw.RoundedBox(9, w / 2 - 44, y + 2, 18, 18, allume and couleur or Color(40, 46, 50))
    cam.End3D2D()
end

local function etiquette(pos, lignes, alpha)
    local ang = EyeAngles()
    ang:RotateAroundAxis(ang:Up(), -90)
    ang:RotateAroundAxis(ang:Forward(), 90)
    cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.05)
        local w = 0
        for i, l in ipairs(lignes) do
            surface.SetFont(i == 1 and "KvnFx.Etiquette" or "KvnFx.EtiquetteSous")
            w = math.max(w, surface.GetTextSize(l[1]))
        end
        local h = 30 + #lignes * 42
        draw.RoundedBox(20, -w / 2 - 28, -h / 2, w + 56, h, Color(14, 22, 27, 215 * alpha))
        for i, l in ipairs(lignes) do
            draw.SimpleText(l[1], i == 1 and "KvnFx.Etiquette" or "KvnFx.EtiquetteSous", 0, -h / 2 + 15 + (i - 1) * 42 + 20, ColorAlpha(l[2] or color_white, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    cam.End3D2D()
end

local function alphaDistance(ent, max)
    local d = LocalPlayer():GetPos():Distance(ent:GetPos())
    return math.Clamp((max - d) / 60, 0, 1)
end

local function euros(n) return F.Euros and F.Euros(n) or (tostring(n) .. " $") end

function F.DessinerEnveloppe(ent)
    ent:DrawModel()
    local a = alphaDistance(ent, 220)
    if a <= 0 then return end
    local client = ent:GetNWEntity("Client")
    local nom = IsValid(client) and client:Nick() or "?"
    local court = string.match(nom, "^(%S+)") or nom
    local initiale = string.match(nom, "%s(%S)")
    local pour = "Pour " .. court .. (initiale and (" " .. initiale .. ".") or "")
    local lignes = { { pour, Color(244, 247, 243) }, { euros(ent:GetNWInt("Prix", 0)), Color(242, 181, 68) } }
    if client == LocalPlayer() then lignes[#lignes + 1] = { "[E] Payer et prendre", Color(127, 232, 220) } end
    etiquette(ent:GetPos() + Vector(0, 0, 10), lignes, a)
end

function F.DessinerFourniture(ent, titre, sous)
    ent:DrawModel()
    local a = alphaDistance(ent, 160)
    if a <= 0 then return end
    local lignes = { { titre, Color(244, 247, 243) }, { sous, Color(170, 180, 186) } }
    if F.EstFaussaire(LocalPlayer()) then lignes[#lignes + 1] = { "Pose-la contre la presse", Color(127, 232, 220) } end
    etiquette(ent:GetPos() + Vector(0, 0, ent:OBBMaxs().z + 10), lignes, a)
end

