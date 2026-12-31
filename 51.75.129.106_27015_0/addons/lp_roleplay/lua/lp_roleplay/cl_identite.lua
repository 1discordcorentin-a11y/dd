-- oink.industries
-- lua source: addons/lp_roleplay/lua/lp_roleplay/cl_identite.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : affichage de la carte d'identité (CLIENT)
    Mise en page reprenant celle de la carte nationale d'identité française
    (modèle 2021, format carte bancaire). Document de jeu, données fictives.
---------------------------------------------------------------------------]]
local function Police(nom, police, taille, graisse, italique)
    surface.CreateFont(nom, { font = police, size = taille, weight = graisse or 500, italic = italique, extended = true })
end
Police("LPRP_CNI_Titre", "Roboto", 27, 800)
Police("LPRP_CNI_SousTitre", "Roboto", 14, 500)
Police("LPRP_CNI_Libelle", "Roboto", 10, 600)
Police("LPRP_CNI_LibelleEn", "Roboto", 10, 400, true)
Police("LPRP_CNI_Valeur", "Roboto", 22, 700)
Police("LPRP_CNI_Doc", "Roboto Mono", 23, 700)
Police("LPRP_CNI_Signature", "Segoe Script", 26, 400)
Police("LPRP_CNI_FR", "Roboto", 15, 800)
Police("LPRP_CNI_Filigrane", "Roboto", 150, 900)
Police("LPRP_CNI_Pied", "Roboto", 11, 500)

local C = {
    fond      = Color(226, 236, 246),
    fondRose  = Color(244, 226, 236, 150),
    vague     = Color(120, 150, 195, 34),
    filigrane = Color(120, 150, 195, 22),
    bleu      = Color(0, 35, 149),
    bleuTitre = Color(28, 53, 136),
    rouge     = Color(225, 0, 15),
    blanc     = Color(255, 255, 255),
    jaune     = Color(255, 204, 0),
    texte     = Color(18, 20, 28),
    libelle   = Color(40, 46, 66),
    photoFond = Color(214, 222, 232),
    photoVoile = Color(226, 236, 246, 70),
    encre     = Color(25, 30, 60),
}

local DEGRADE = Material("vgui/gradient-r")
local DEGRADE_G = Material("vgui/gradient-l")
local DUREE_ENTREE, DUREE_SORTIE, DECALAGE = 0.45, 0.3, 70

-- Courbe d'animation : départ rapide, arrivée douce
local function Adoucir(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
local L, H = 600, 380 -- rapport d'une carte ID-1 (85,6 × 54 mm)
local carte

local function Fermer()
    if IsValid(carte) then carte:Remove() end
end

-- Libellé bilingue « NOM / Surname » puis la valeur dessous
local function Champ(fr, en, valeur, x, y, police)
    surface.SetFont("LPRP_CNI_Libelle")
    local lw = surface.GetTextSize(fr .. " / ")
    draw.SimpleText(fr .. " / ", "LPRP_CNI_Libelle", x, y, C.libelle)
    draw.SimpleText(en, "LPRP_CNI_LibelleEn", x + lw, y, C.libelle)
    draw.SimpleText(valeur ~= "" and valeur or "—", police or "LPRP_CNI_Valeur", x, y + 12, C.texte)
end

-- Bloc tricolore (évoque le logo de la République, sans le reproduire)
local function BlocTricolore(x, y, w, h)
    local t = w / 3
    surface.SetDrawColor(C.bleu)  surface.DrawRect(x, y, t, h)
    surface.SetDrawColor(C.blanc) surface.DrawRect(x + t, y, t, h)
    surface.SetDrawColor(C.rouge) surface.DrawRect(x + 2 * t, y, w - 2 * t, h)
end

-- Carré bleu « FR » entouré d'étoiles
local function BlocFR(x, y, w, h)
    draw.RoundedBox(2, x, y, w, h, C.bleu)
    local cx, cy, r = x + w / 2, y + h / 2, h * 0.36
    surface.SetDrawColor(C.jaune)
    for i = 0, 11 do
        local a = math.rad(i * 30)
        surface.DrawRect(cx + math.cos(a) * r - 1.5, cy + math.sin(a) * r - 1.5, 3, 3)
    end
    draw.SimpleText("FR", "LPRP_CNI_FR", cx, cy, C.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Photo : modèle du personnage, caméra face à sa tête et ses épaules
local function CreerPhoto(parent, x, y, w, h, modele, skin, groupes)
    local photo = vgui.Create("DModelPanel", parent)
    photo:SetPos(x, y)
    photo:SetSize(w, h)
    photo:SetModel(util.IsValidModel(modele) and modele or "models/player/kleiner.mdl")
    photo:SetFOV(24)
    photo.LayoutEntity = function() end -- pas de rotation

    local ent = photo:GetEntity()
    if not IsValid(ent) then return photo end
    ent:SetSkin(skin)
    for paire in string.gmatch(groupes, "[^;]+") do
        local id, val = string.match(paire, "(%d+)=(%d+)")
        if id then ent:SetBodygroup(tonumber(id), tonumber(val)) end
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
    local cible = tete - Vector(0, 0, 3) -- un peu plus bas : tête + haut des épaules
    photo:SetLookAt(cible)
    photo:SetCamPos(cible + Vector(52, 0, 0))
    photo:SetAmbientLight(Color(110, 110, 120))
    photo:SetDirectionalLight(BOX_FRONT, Color(255, 255, 255))

    local paintBase = photo.Paint
    photo.Paint = function(self, pw, ph)
        surface.SetDrawColor(C.photoFond)
        surface.DrawRect(0, 0, pw, ph)
        paintBase(self, pw, ph)
        surface.SetDrawColor(C.photoVoile) -- léger voile, comme l'impression sur la carte
        surface.DrawRect(0, 0, pw, ph)
    end
    return photo
end

net.Receive("LP_RP_CarteIdentite", function()
    local d = {}
    d.prenom, d.nom = net.ReadString(), net.ReadString()
    d.sexe, d.naissance, d.lieu = net.ReadString(), net.ReadString(), net.ReadString()
    d.mienne = net.ReadBool()
    local modele, skin, groupes = net.ReadString(), net.ReadUInt(8), net.ReadString()
    d.numero, d.expiration, d.can = net.ReadString(), net.ReadString(), net.ReadString()
    Fermer()

    carte = vgui.Create("DPanel")
    carte:SetSize(L, H)
    carte.x0, carte.y0 = ScrW() / 2 - L / 2, ScrH() - H - 110
    carte:SetPos(carte.x0, carte.y0 + DECALAGE)
    carte:SetAlpha(0)
    carte.debut = RealTime()
    carte.fin = carte.debut + LPRP.DUREE_CARTE
    local nomAff = LPRP.Majuscules(d.nom)
    local signature = d.prenom ~= "" and (d.prenom .. " " .. d.nom) or ""

    carte.Paint = function(self, w, h)
        -- fond bleu pâle, teinte rosée vers la droite
        draw.RoundedBox(18, 0, 0, w, h, C.fond)
        surface.SetDrawColor(C.fondRose)
        surface.SetMaterial(DEGRADE)
        surface.DrawTexturedRect(w * 0.45, 10, w * 0.55 - 10, h - 20)

        -- filigrane « FR » et guillochis
        draw.SimpleText("FR", "LPRP_CNI_Filigrane", w * 0.73, h * 0.62, C.filigrane, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(C.vague)
        for k = 0, 13 do
            local base = 78 + k * 21
            local px, py = 14, base
            for x = 26, w - 14, 12 do
                local yy = base + math.sin(x / 34 + k * 0.7) * 5
                surface.DrawLine(px, py, x, yy)
                px, py = x, yy
            end
        end

        -- en-tête
        BlocTricolore(28, 20, 66, 46)
        draw.SimpleText("RÉPUBLIQUE FRANÇAISE", "LPRP_CNI_Titre", 312, 18, C.bleuTitre, TEXT_ALIGN_CENTER)
        draw.SimpleText("CARTE NATIONALE D'IDENTITÉ / IDENTITY CARD", "LPRP_CNI_SousTitre", 312, 50, C.libelle, TEXT_ALIGN_CENTER)
        BlocFR(508, 20, 66, 46)

        -- champs
        local x1, x2, x3 = 248, 300, 430
        Champ("NOM", "Surname", nomAff, x1, 82)
        Champ("Prénoms", "Given names", d.prenom, x1, 124)
        Champ("SEXE", "Sex", d.sexe, x1, 168)
        Champ("NATIONALITÉ", "Nationality", "FRA", x2, 168)
        Champ("DATE DE NAISS.", "Date of birth", d.naissance, x3, 168)
        Champ("LIEU DE NAISSANCE", "Place of birth", LPRP.Majuscules(d.lieu), x1, 210)
        Champ("N° DU DOCUMENT", "Document No", d.numero, x1, 254, "LPRP_CNI_Doc")
        Champ("DATE D'EXPIR.", "Expiry date", d.expiration, x3, 254)

        -- signature et code CAN
        draw.SimpleText(signature, "LPRP_CNI_Signature", x1 + 4, 304, C.encre)
        draw.SimpleText(d.can, "LPRP_CNI_Doc", x3, 310, C.texte)

        -- pied
        draw.SimpleText(d.mienne and "Ta carte d'identité" or "Carte présentée", "LPRP_CNI_Pied", 28, h - 24, C.libelle)
        draw.SimpleText("Liberty Paris — document fictif", "LPRP_CNI_Pied", w - 28, h - 24, C.libelle, TEXT_ALIGN_RIGHT)
    end
    -- Animation : la carte monte en fondu, un reflet la traverse, puis elle redescend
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
        if IsValid(self.photo) then self.photo:SetAlpha(e * 255) end -- le modèle 3D suit le fondu
    end
    carte.PaintOver = function(self, w, h)
        local p = (RealTime() - self.debut - 0.35) / 0.9 -- reflet entre 0,35 s et 1,25 s
        if p <= 0 or p >= 1 then return end
        local x = -160 + p * (w + 320)
        local a = math.sin(p * math.pi) * 70
        surface.SetDrawColor(255, 255, 255, a)
        surface.SetMaterial(DEGRADE)
        surface.DrawTexturedRect(x - 80, 0, 80, h)
        surface.SetMaterial(DEGRADE_G)
        surface.DrawTexturedRect(x, 0, 80, h)
    end

    carte.photo = CreerPhoto(carte, 28, 80, 200, 262, modele, skin, groupes)
    carte.photo:SetAlpha(0)
end)

