-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_permis.lua
--[[-------------------------------------------------------------------------
    lp_police : affichage du permis de conduire (client)
    Mise en page inspirée du permis de conduire français (format carte bancaire,
    fond rose, champs numérotés 1 à 9). Document de jeu, données fictives.
    Ajout propre au serveur : bandeau « solde de points », lu EN DIRECT sur le
    propriétaire tant que la carte est affichée (NW2 LPPol_Points).
---------------------------------------------------------------------------]]
local function Police(nom, police, taille, graisse, italique)
    surface.CreateFont(nom, { font = police, size = taille, weight = graisse or 500, italic = italique, extended = true })
end
Police("LPPol_PC_Titre", "Roboto", 25, 800)
Police("LPPol_PC_Pays", "Roboto", 13, 600)
Police("LPPol_PC_Num", "Roboto", 13, 700)
Police("LPPol_PC_Valeur", "Roboto", 21, 700)
Police("LPPol_PC_Petit", "Roboto", 15, 600)
Police("LPPol_PC_Doc", "Roboto Mono", 21, 700)
Police("LPPol_PC_Signature", "Segoe Script", 24, 400)
Police("LPPol_PC_F", "Roboto", 26, 900)
Police("LPPol_PC_Label", "Roboto", 11, 800)
Police("LPPol_PC_Points", "Roboto", 26, 900)
Police("LPPol_PC_Tampon", "Roboto", 19, 900)
Police("LPPol_PC_Pied", "Roboto", 11, 500)

local C = {
    fond      = Color(246, 228, 234),
    lilas     = Color(222, 214, 238, 170),
    vague     = Color(200, 120, 160, 30),
    rosace    = Color(214, 92, 150, 26),
    bleu      = Color(0, 51, 153),
    bleuTitre = Color(32, 54, 128),
    jaune     = Color(255, 204, 0),
    blanc     = Color(255, 255, 255),
    texte     = Color(20, 22, 30),
    num       = Color(70, 60, 90),
    photoFond = Color(226, 222, 232),
    photoVoile = Color(246, 228, 234, 60),
    encre     = Color(25, 30, 60),
    bandeau   = Color(255, 255, 255, 150),
    pipVide   = Color(150, 130, 150, 70),
    vert      = Color(38, 150, 82),
    ambre     = Color(214, 140, 30),
    rouge     = Color(205, 30, 45),
}

local DEGRADE = Material("vgui/gradient-r")
local DEGRADE_G = Material("vgui/gradient-l")
local DUREE_ENTREE, DUREE_SORTIE, DECALAGE = 0.45, 0.3, 70
local L, H = 600, 380
local carte

local function Adoucir(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
local function Majuscules(s) return LPRP and LPRP.Majuscules and LPRP.Majuscules(s) or string.upper(s or "") end
local function Fermer() if IsValid(carte) then carte:Remove() end end

-- champ numéroté « 1. VALEUR »
local function Champ(n, valeur, x, y, police)
    draw.SimpleText(n, "LPPol_PC_Num", x, y + 5, C.num)
    draw.SimpleText(valeur ~= "" and valeur or "—", police or "LPPol_PC_Valeur", x + 28, y, C.texte)
end

-- carré bleu « F » entouré d'étoiles (évoque le modèle européen, sans le reproduire)
local function BlocPays(x, y, w, h)
    draw.RoundedBox(3, x, y, w, h, C.bleu)
    local cx, cy, r = x + w / 2, y + h / 2, h * 0.36
    surface.SetDrawColor(C.jaune)
    for i = 0, 11 do
        local a = math.rad(i * 30)
        surface.DrawRect(cx + math.cos(a) * r - 1.5, cy + math.sin(a) * r - 1.5, 3, 3)
    end
    draw.SimpleText("F", "LPPol_PC_F", cx, cy, C.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- photo : modèle du personnage, tête et épaules
local function CreerPhoto(parent, x, y, w, h, modele, skin, grp, tenue)
    local photo = vgui.Create("DModelPanel", parent)
    photo:SetPos(x, y)
    photo:SetSize(w, h)
    photo:SetModel(util.IsValidModel(modele) and modele or "models/player/kleiner.mdl")
    photo:SetFOV(24)
    photo.LayoutEntity = function() end
    local ent = photo:GetEntity()
    if IsValid(ent) then
        ent:SetSkin(skin)
        for paire in string.gmatch(grp, "[^;]+") do
            local id, val = string.match(paire, "(%d+)=(%d+)")
            if id then ent:SetBodygroup(tonumber(id), tonumber(val)) end
        end
        local pn = LPTenues and LPTenues.PN
        if tenue and pn and pn.Concerne(ent) then
            pn.AppliquerApercu(ent, tenue)
            photo.PostDrawModel = function(_, e) LPTenues.DessinerExtras(e) end
        end
        local seq = ent:LookupSequence("idle_all_01")
        if seq and seq > 0 then ent:ResetSequence(seq) end
        ent:SetCycle(0)
        ent:SetupBones()
        local tete = Vector(0, 0, 64)
        local idTete = ent:LookupBone("ValveBiped.Bip01_Head1")
        if idTete then
            local pos = ent:GetBonePosition(idTete)
            if pos and pos ~= ent:GetPos() then tete = pos end
        end
        local cible = tete - Vector(0, 0, 3)
        photo:SetLookAt(cible)
        photo:SetCamPos(cible + Vector(52, 0, 0))
        photo:SetAmbientLight(Color(110, 110, 120))
        photo:SetDirectionalLight(BOX_FRONT, Color(255, 255, 255))
    end
    local base = photo.Paint
    photo.Paint = function(self, pw, ph)
        surface.SetDrawColor(C.photoFond) surface.DrawRect(0, 0, pw, ph)
        base(self, pw, ph)
        surface.SetDrawColor(C.photoVoile) surface.DrawRect(0, 0, pw, ph)
    end
    return photo
end

net.Receive("LPPolice.PermisCarte", function()
    local d = {}
    d.proprio = net.ReadEntity()
    d.mien = net.ReadBool()
    d.prenom, d.nom = net.ReadString(), net.ReadString()
    d.naissance, d.lieu = net.ReadString(), net.ReadString()
    d.delivre, d.expire = net.ReadString(), net.ReadString()
    d.numero, d.autorite = net.ReadString(), net.ReadString()
    d.points = net.ReadUInt(6)
    d.suspendu = net.ReadBool()
    local modele, skin, grp = net.ReadString(), net.ReadUInt(8), net.ReadString()
    local tenue = net.ReadBool() and net.ReadTable() or nil
    Fermer()

    local cfg = LPPolice.Config.Permis
    local max = cfg.Points
    carte = vgui.Create("DPanel")
    carte:SetSize(L, H)
    carte.x0, carte.y0 = ScrW() / 2 - L / 2, ScrH() - H - 110
    carte:SetPos(carte.x0, carte.y0 + DECALAGE)
    carte:SetAlpha(0)
    carte.debut = RealTime()
    carte.fin = carte.debut + (cfg.DureeAffichage or 8)
    carte.pAff = d.points
    carte.flash = 0
    local nomAff = Majuscules(d.nom)
    local naiss = d.naissance ~= "" and (d.naissance .. (d.lieu ~= "" and (" (" .. Majuscules(d.lieu) .. ")") or "")) or ""
    local signature = d.prenom ~= "" and (d.prenom .. " " .. d.nom) or ""

    -- points en direct (le propriétaire est toujours en jeu) ; sinon valeur reçue
    local function points()
        if IsValid(d.proprio) then
            local statut = d.proprio:GetNW2String("LPPol_Permis", "")
            if statut ~= "" then return d.proprio:GetNW2Int("LPPol_Points", d.points), statut == "suspendu" end
        end
        return d.points, d.suspendu
    end

    carte.Paint = function(self, w, h)
        -- fond rose, teinte lilas vers la droite, rosace et guillochis
        draw.RoundedBox(18, 0, 0, w, h, C.fond)
        surface.SetDrawColor(C.lilas)
        surface.SetMaterial(DEGRADE)
        surface.DrawTexturedRect(w * 0.4, 10, w * 0.6 - 10, h - 20)
        surface.SetDrawColor(C.rosace)
        local rx, ry = w * 0.78, h * 0.5
        for k = 1, 9 do
            local r = 22 + k * 11
            local px, py
            for i = 0, 48 do
                local a = i / 48 * math.pi * 2
                local rr = r + math.sin(a * 8 + k) * 4
                local x, y = rx + math.cos(a) * rr, ry + math.sin(a) * rr
                if px then surface.DrawLine(px, py, x, y) end
                px, py = x, y
            end
        end
        surface.SetDrawColor(C.vague)
        for k = 0, 11 do
            local base = 84 + k * 20
            local px, py = 14, base
            for x = 26, w - 14, 12 do
                local yy = base + math.sin(x / 30 + k * 0.9) * 4
                surface.DrawLine(px, py, x, yy)
                px, py = x, yy
            end
        end

        -- en-tête
        BlocPays(26, 20, 62, 46)
        draw.SimpleText("PERMIS DE CONDUIRE", "LPPol_PC_Titre", 104, 22, C.bleuTitre)
        draw.SimpleText("RÉPUBLIQUE FRANÇAISE", "LPPol_PC_Pays", w - 26, 30, C.bleuTitre, TEXT_ALIGN_RIGHT)
        surface.SetDrawColor(C.bleuTitre.r, C.bleuTitre.g, C.bleuTitre.b, 90)
        surface.DrawRect(104, 56, w - 130, 1)

        -- champs numérotés
        local x = 200
        Champ("1.", nomAff, x, 70)
        Champ("2.", d.prenom, x, 100)
        Champ("3.", naiss, x, 130, "LPPol_PC_Petit")
        Champ("4a.", d.delivre, x, 160, "LPPol_PC_Petit")
        draw.SimpleText("4c. " .. d.autorite, "LPPol_PC_Petit", x + 150, 160, C.texte)
        Champ("4b.", d.expire, x, 186, "LPPol_PC_Petit")
        Champ("5.", d.numero, x, 212, "LPPol_PC_Doc")
        draw.SimpleText("7.", "LPPol_PC_Num", x, 249, C.num)
        draw.SimpleText(signature, "LPPol_PC_Signature", x + 28, 240, C.encre)
        draw.SimpleText("9.", "LPPol_PC_Num", 26, 284, C.num)
        draw.SimpleText("B", "LPPol_PC_Valeur", 50, 279, C.texte)

        -- bandeau « solde de points » (en direct)
        local pts, susp = points()
        if pts ~= self.dernier then
            if self.dernier and pts < self.dernier then self.flash = RealTime() end
            self.dernier = pts
        end
        self.pAff = Lerp(math.min(1, FrameTime() * 6), self.pAff, pts)
        local by, bh = h - 70, 44
        draw.RoundedBox(10, 18, by, w - 36, bh, C.bandeau)
        local f = math.max(0, 1 - (RealTime() - self.flash) / 1.2)
        if f > 0 then draw.RoundedBox(10, 18, by, w - 36, bh, Color(C.rouge.r, C.rouge.g, C.rouge.b, 70 * f)) end
        draw.SimpleText("SOLDE DE POINTS", "LPPol_PC_Label", 34, by + 8, C.num)
        draw.SimpleText(susp and "Permis suspendu" or (d.mien and "Ton permis" or "Permis présenté"), "LPPol_PC_Pied", 34, by + 24, C.num)
        local col = (susp or pts <= 2) and C.rouge or (pts <= 6 and C.ambre or C.vert)
        local pipW, pipG = 18, 6
        local px = 170
        for i = 1, max do
            local rempli = math.Clamp(self.pAff - (i - 1), 0, 1)
            draw.RoundedBox(4, px, by + 15, pipW, 14, C.pipVide)
            if rempli > 0 then draw.RoundedBox(4, px, by + 15, math.floor(pipW * rempli + 0.5), 14, col) end
            px = px + pipW + pipG
        end
        draw.SimpleText(pts .. " / " .. max, "LPPol_PC_Points", w - 34, by + bh / 2, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        -- tampon « suspendu »
        if susp then
            local tw, th = 206, 40
            local tx, ty = w - tw - 24, 96
            draw.RoundedBox(8, tx, ty, tw, th, Color(C.rouge.r, C.rouge.g, C.rouge.b, 200))
            draw.RoundedBox(6, tx + 3, ty + 3, tw - 6, th - 6, Color(255, 240, 242, 215))
            draw.SimpleText("PERMIS SUSPENDU", "LPPol_PC_Tampon", tx + tw / 2, ty + th / 2, C.rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        draw.SimpleText("Liberty Paris — document fictif", "LPPol_PC_Pied", w - 26, h - 18, C.num, TEXT_ALIGN_RIGHT)
    end

    carte.Think = function(self)
        local t = RealTime()
        local e
        if t < self.fin then
            e = Adoucir((t - self.debut) / DUREE_ENTREE)
        else
            e = 1 - Adoucir((t - self.fin) / DUREE_SORTIE)
            if e <= 0 then Fermer() return end
        end
        self:SetPos(self.x0, self.y0 + (1 - e) * DECALAGE)
        self:SetAlpha(e * 255)
        if IsValid(self.photo) then self.photo:SetAlpha(e * 255) end
    end
    carte.PaintOver = function(self, w, h)
        local p = (RealTime() - self.debut - 0.35) / 0.9
        if p <= 0 or p >= 1 then return end
        local x = -160 + p * (w + 320)
        surface.SetDrawColor(255, 255, 255, math.sin(p * math.pi) * 70)
        surface.SetMaterial(DEGRADE)
        surface.DrawTexturedRect(x - 80, 0, 80, h)
        surface.SetMaterial(DEGRADE_G)
        surface.DrawTexturedRect(x, 0, 80, h)
    end

    carte.photo = CreerPhoto(carte, 26, 76, 156, 196, modele, skin, grp, tenue)
    carte.photo:SetAlpha(0)
end)

-- menu C « Mon permis de conduire » : le serveur renvoie la carte (ou « pas de permis »)
function LPPolice.VoirMonPermis()
    net.Start("LPPolice.PermisVoir")
    net.SendToServer()
end

