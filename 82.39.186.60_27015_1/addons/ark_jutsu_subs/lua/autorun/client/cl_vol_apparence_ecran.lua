-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_vol_apparence_ecran.lua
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

-- VOL D'APPARENCE, le choix du visage (refonte du 10/12/2026) : les bustes des personnes volees, poses sur une bande de
-- verre fume. Un clic sur un visage = la transformation. Stock plein : le visage qu'on vient de prendre a gauche, un
-- clic sur celui qu'on laisse. Croix, Echap, clic droit ou clic dans le vide : ferme. Le clavier reste au jeu.
if not CLIENT then return end

ARK_VOLAPP = ARK_VOLAPP or {}
local V = ARK_VOLAPP

-- ── Le buste : la vraie personne, avec sa tenue, sa tete, son masque, son chapeau et ses accessoires ────────────────
-- Corps a 0,85 : c'est la taille a laquelle les placements d'accessoires sont regles (cl_accessories.lua).
local ECH = 0.85
local OS_TETE = "ValveBiped.Bip01_Head1"
local CAM_POS, CAM_ANG, CAM_FOV = Vector(62, 0, 57.6), Angle(1.5, 180, 0), 20.5
local aCorps, VU = Angle(), Vector(1, 1, 1)

local function Piece(b, modele, skin, placer)
    if not isstring(modele) or modele == "" then return end
    local e = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return end
    e:SetNoDraw(true)
    e:SetLOD(0)
    e:SetSkin(tonumber(skin) or 0)
    b.pieces[#b.pieces + 1] = { ent = e, placer = placer, modele = modele }
end

-- Accessoire ou chapeau accroche a un os. `defaut` = { pos, ang, echelle, os } ; les reglages du jeu passent avant.
local function Accroche(defaut)
    local cache = {}
    return function(corps, e, modele)
        local pos, ang, ech, os = defaut.pos, defaut.ang, defaut.ech, defaut.os
        if ArkAccessoryOffsets and ArkAccessoryOffsets.GetEffective then
            local p, a, s, o = ArkAccessoryOffsets:GetEffective(LocalPlayer(), modele, cache)
            if p and a then pos, ang, ech, os = p, a, s or ech, o or os end
        end
        local i = corps:LookupBone(os or OS_TETE)
        local m = i and corps:GetBoneMatrix(i)
        if not m then return false end
        local wp, wa = LocalToWorld(pos or vector_origin, ang or angle_zero, m:GetTranslation(), m:GetAngles())
        e:SetPos(wp)
        e:SetAngles(wa)
        if ArkAccessories and ArkAccessories.ApplyRenderScale then ArkAccessories.ApplyRenderScale(e, ech or VU) end
        return true
    end
end

local function Masque(corps, e, modele)
    if not ARK_MaskBaseTransform then return false end
    local pos, ang = ARK_MaskBaseTransform(corps, modele)
    if not pos then return false end
    local d = ArkAccessoryOffsets and ArkAccessoryOffsets.GetMaskDefault and ArkAccessoryOffsets:GetMaskDefault(modele, corps)
    if d then
        if d.pos then
            pos = pos + ang:Forward() * (d.pos.x or 0) + ang:Right() * (d.pos.y or 0) + ang:Up() * (d.pos.z or 0)
        end
        if d.ang then
            ang:RotateAroundAxis(ang:Up(), d.ang.y or 0)
            ang:RotateAroundAxis(ang:Right(), d.ang.p or 0)
            ang:RotateAroundAxis(ang:Forward(), d.ang.r or 0)
        end
        if d.scale and ArkAccessories and ArkAccessories.ApplyRenderScale then
            ArkAccessories.ApplyRenderScale(e, Vector(d.scale.x or 1, d.scale.y or 1, d.scale.z or 1))
        end
    end
    e:SetPos(pos)
    e:SetAngles(ang)
    return true
end

local function CreerBuste(v)
    if not istable(v) or not isstring(v.corps) then return nil end
    local corps = ClientsideModel(v.corps, RENDERGROUP_OPAQUE)
    if not IsValid(corps) then return nil end
    local b = { corps = corps, pieces = {} }
    corps:SetNoDraw(true)
    corps:SetLOD(0)
    corps:SetModelScale(ECH, 0)
    corps:SetSkin(tonumber(v.skin) or 0)
    for _, g in ipairs(istable(v.bg) and v.bg or {}) do corps:SetBodygroup(tonumber(g[1]) or 0, tonumber(g[2]) or 0) end
    corps:ResetSequence(math.max(0, corps:LookupSequence("idle_all_01") or 0))

    if isstring(v.tete) and v.tete ~= "" then
        local tete = ClientsideModel(v.tete, RENDERGROUP_OPAQUE)
        if IsValid(tete) then tete:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        if IsValid(tete) then
            tete:SetNoDraw(true)
            tete:SetLOD(0)
            tete:SetParent(corps)
            tete:AddEffects(EF_BONEMERGE)
            b.tete = tete
            local p = istable(v.peau) and v.peau or {}
            if ARK_HabillerTete then
                ARK_HabillerTete(tete, corps, {
                    subMats = v.sm, flexes = v.flex, hairBG = v.coiffe, bodySkin = tonumber(v.skin) or 0, sexe = v.sexe,
                    skin = Vector(tonumber(p[1]) or 1, tonumber(p[2]) or 1, tonumber(p[3]) or 1),
                })
            end
        end
    end
    if ARK_ApplySilhouette then ARK_ApplySilhouette(corps, v.silhouette or "") end

    Piece(b, v.masque, 0, Masque)
    local cfg = ArkItemConfig and ArkItemConfig[v.chapeau or ""]
    local chapeau = (isstring(v.chapeauModele) and v.chapeauModele ~= "" and v.chapeauModele) or (cfg and cfg.model)
    if (v.chapeau or "") ~= "" then
        local s = cfg and cfg.scale or 1
        Piece(b, chapeau, 0, Accroche({ pos = cfg and cfg.hatPos, ang = cfg and cfg.hatAng, ech = Vector(s, s, s) }))
    end
    local places = ArkAccessories and ArkAccessories.Config and ArkAccessories.Config["tMaskOffsets"] or {}
    for _, a in ipairs(istable(v.acc) and v.acc or {}) do
        local o = places[a[1]] or {}
        Piece(b, a[1], a[2], Accroche({ pos = o.vecPos, ang = o.angAngle, ech = o.vecMatrix, os = o.sBoneId }))
    end
    return b
end

local function RetirerBuste(b)
    if not b then return end
    for _, p in ipairs(b.pieces) do if IsValid(p.ent) then p.ent:Remove() end end
    if IsValid(b.tete) then b.tete:Remove() end
    if IsValid(b.corps) then b.corps:Remove() end
end

-- Une vraie lampe, en haut a gauche de la camera : les visages sont dessines au trait, une lumiere egale les rend gris.
local LAMPE = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = Vector(-0.50, 0.66, -0.56) } }
local SANS_LAMPE = {}

local function DessinerBuste(b, x, y, w, h, lacet, jour, alpha)
    if not IsValid(b.corps) then return end
    aCorps.y = lacet
    cam.Start3D(CAM_POS, CAM_ANG, CAM_FOV, x, y, w, h, 4, 400)
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(jour * 0.40, jour * 0.40, jour * 0.42)
        LAMPE[1].color:SetUnpacked(jour * 1.80, jour * 1.73, jour * 1.60)
        render.SetLocalModelLights(LAMPE)
        render.SetBlend(alpha)
        b.corps:SetPos(vector_origin)
        b.corps:SetAngles(aCorps)
        b.corps:FrameAdvance()
        b.corps:SetupBones()
        b.corps:DrawModel()
        if IsValid(b.tete) then
            b.tete:SetupBones()
            b.tete:DrawModel()
            if ARK_DessinerCheveux then ARK_DessinerCheveux(b.tete) end
        end
        for i = 1, #b.pieces do
            local p = b.pieces[i]
            if IsValid(p.ent) and p.placer(b.corps, p.ent, p.modele) then
                p.ent:SetupBones()
                p.ent:DrawModel()
            end
        end
        render.SetBlend(1)
        render.SetLocalModelLights(SANS_LAMPE)
        render.SuppressEngineLighting(false)
    cam.End3D()
end

-- ── L'ecran ──────────────────────────────────────────────────────────────────
local ecran

local function Envoyer(id)
    net.Start("ARK_VolApparence_Choix")
        net.WriteUInt(id, 16)
    net.SendToServer()
end

-- `id` : le visage choisi, 0 = ferme sans choisir, nil = le serveur a deja ferme
local function Fermer(id)
    if not IsValid(ecran) or ecran.sort then return end
    if id then Envoyer(id) end
    ecran.sort = RealTime()
    ecran:SetMouseInputEnabled(false)
end

-- « Prénom » leger, « NOM » gras, sur une ligne ; la taille baisse si c'est long
local function MesurerNom(c, large)
    local prenom, nom = string.match(c.nom, "^(%S+)%s+(.+)$")
    if not nom or c.nom == "Visage masqué" then prenom, nom = "", c.nom end
    nom = prenom ~= "" and string.upper(nom) or nom
    local fp, fn = "ArkUI_Body", "ArkUI_BodyB"
    local function Largeur()
        surface.SetFont(fp)
        local a = prenom ~= "" and surface.GetTextSize(prenom .. " ") or 0
        surface.SetFont(fn)
        return a, a + surface.GetTextSize(nom)
    end
    local a, total = Largeur()
    if total > large then
        fp, fn = "ArkUI_Small", "ArkUI_Small"
        a, total = Largeur()
        if total > large then
            nom = ARK_UI.Clip(nom, fn, math.max(10, large - a))
            a, total = Largeur()
        end
    end
    c.prenom, c.famille, c.fp, c.fn, c.decal, c.total = prenom, nom, fp, fn, a, total
end

local function Ouvrir(mode, d)
    local UI = ARK_UI
    if not UI then return end
    if IsValid(ecran) then ecran:Remove() end
    local S = UI.S
    local colW, busteH, nomH, marge = S(164), S(184), S(46), S(8)
    local remplacer = mode == V.ECRAN_REMPLACER and istable(d.neuf)
    local ecart = remplacer and S(30) or 0             -- entre le visage neuf et ceux qu'on garde
    local titreH = remplacer and S(30) or 0

    local cartes = {}
    if remplacer then cartes[1] = { nom = d.neuf.nom, vue = d.neuf.vue, neuf = true } end
    for _, c in ipairs(d.liste) do cartes[#cartes + 1] = { id = c.id, nom = c.nom, vue = c.vue } end
    local w = marge * 2 + #cartes * colW + ecart
    local h = marge * 2 + titreH + busteH + nomH

    local f = vgui.Create("EditablePanel")
    ecran = f
    f:SetSize(ScrW(), ScrH())
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f.ne = RealTime()
    UI.PrendreEchap(f, function() Fermer(0) end)
    function f:OnMousePressed() Fermer(0) end
    function f:Part()                                   -- 0 = absent, 1 = la
        if self.sort then return 1 - math.Clamp((RealTime() - self.sort) / 0.14, 0, 1) end
        return UI.EaseOut(math.Clamp((RealTime() - self.ne) / 0.2, 0, 1))
    end
    function f:Paint() end

    local p = vgui.Create("EditablePanel", f)
    local px, py = math.floor((ScrW() - w) / 2), math.floor(ScrH() * 0.57)
    p:SetSize(w, h)
    p:SetPos(px, py)
    p:SetMouseInputEnabled(true)
    function p:OnMousePressed(b) if b == MOUSE_RIGHT then Fermer(0) end end

    function f:Think()
        local a = self:Part()
        if self.sort and a <= 0 then self:Remove() return end
        p:SetAlpha(255 * a)
        p:SetPos(px, py + math.floor((1 - a) * S(12)))
        -- un buste par image : trois personnages entiers d'un coup feraient un a-coup
        for _, c in ipairs(cartes) do
            if c.buste == nil then
                c.buste = CreerBuste(c.vue) or false
                c.ne = RealTime()
                break
            end
        end
    end
    function f:OnRemove()
        for _, c in ipairs(cartes) do RetirerBuste(c.buste or nil) end
        if ecran == self then ecran = nil end
    end

    function p:Paint(pw, ph)
        local r = S(14)
        UI.Blur(0, 0, pw, ph, nil, r, r, r, r)
        UI.Draw(r, 0, 0, pw, ph, UI.C(UI.BG, 196))
        UI.Out(r, 0, 0, pw, ph, UI.C(UI.WHITE, 26), 1)
        if remplacer then
            draw.SimpleText("Nouveau", "ArkUI_Small", marge + colW / 2, marge + titreH / 2, UI.MUTED,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Lequel remplacer ?", "ArkUI_Small", marge + colW + ecart + (#cartes - 1) * colW / 2,
                marge + titreH / 2, UI.MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            surface.SetDrawColor(255, 255, 255, 26)
            surface.DrawRect(marge + colW + math.floor(ecart / 2), marge + S(8), 1, ph - marge * 2 - S(16))
        end
    end

    for i, c in ipairs(cartes) do
        MesurerNom(c, colW - S(16))
        c.survol = 0
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(marge + (i - 1) * colW + ((remplacer and i > 1) and ecart or 0), marge + titreH)
        b:SetSize(colW, busteH + nomH)
        if c.neuf then
            b:SetMouseInputEnabled(false)
        else
            function b:DoClick() Fermer(c.id) end
            function b:DoRightClick() Fermer(0) end
        end
        function b:Paint(bw, bh)
            local dt = RealFrameTime()
            local dessus = c.neuf or self:IsHovered()
            c.survol = UI.Approach(c.survol, dessus and 1 or 0, dt, 10)
            local x, y = self:LocalToScreen(0, 0)
            if c.buste then
                local la = math.Clamp((RealTime() - c.ne) / 0.18, 0, 1) * f:Part()
                -- au repos, de trois quarts dans l'ombre ; survole, il se tourne vers nous dans la lumiere
                DessinerBuste(c.buste, x, y, bw, busteH, -26 + 20 * c.survol, 0.62 + 0.42 * c.survol, la)
            end
            local ny = busteH + nomH / 2 - S(3)
            local nx = math.floor((bw - c.total) / 2)
            local col = UI.Mix(UI.MUTED, UI.TEXT, c.survol)
            if c.prenom ~= "" then draw.SimpleText(c.prenom, c.fp, nx, ny, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            draw.SimpleText(c.famille, c.fn, nx + c.decal, ny, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if not c.neuf and c.survol > 0.01 then
                local lw = math.floor((bw - S(40)) * c.survol)
                surface.SetDrawColor(UI.C(UI.GOLD, 255 * c.survol))
                surface.DrawRect(math.floor((bw - lw) / 2), bh - S(6), lw, S(2))
            end
        end
    end

    local x = vgui.Create("DButton", p)
    x:SetText("")
    x:SetSize(S(26), S(26))
    x:SetPos(w - S(30), S(4))
    function x:DoClick() Fermer(0) end
    function x:Paint(xw, xh)
        local g, c = S(4), UI.C(UI.TEXT, self:IsHovered() and 255 or 110)
        surface.SetDrawColor(c)
        local mx, my = math.floor(xw / 2), math.floor(xh / 2)
        surface.DrawLine(mx - g, my - g, mx + g + 1, my + g + 1)
        surface.DrawLine(mx + g, my - g, mx - g - 1, my + g + 1)
    end
end
V.OuvrirEcran = Ouvrir

net.Receive("ARK_VolApparence_Ecran", function()
    local mode = net.ReadUInt(2)
    if mode == 0 then Fermer() return end
    local n = net.ReadUInt(16)
    local json = util.Decompress(net.ReadData(n) or "", 262144)
    local d = json and util.JSONToTable(json)
    if istable(d) and istable(d.liste) and #d.liste > 0 then Ouvrir(mode, d) end
end)

