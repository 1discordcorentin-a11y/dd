-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_menottes.lua
--[[-------------------------------------------------------------------------
    lp_police : menottes à l'écran (client)
    - bras dans le dos : petit solveur à deux segments (épaule → coude → main)
      exécuté dans le rappel BuildBonePositions de chaque menotté. Les os sont
      placés directement dans le monde, à partir des positions réelles du
      squelette : le résultat ne dépend pas des axes propres à chaque modèle
      (ce qui faisait échouer les angles fixes sur les modèles personnalisés).
    - menottes visibles entre les poignets (un seul modèle client réutilisé)
    - éditeur en jeu (staff) : lp_police_menottes_editeur (aperçu 3D, réglages
      enregistrés par le serveur dans data/lp_police/menottes.json)
---------------------------------------------------------------------------]]
local H = LPHud
local U = LPPolice.UI
local MC = LPPolice.Config.Menottes
local CHEMIN = MC.Modele.Chemin
local OS_D, OS_G = "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Hand"

---------------------------------------------------------------- réglage reçu du serveur
LPPolice.Recu.menottes = function(d)
    local r = LPPolice.ValiderReglageMenottes(d)
    if not r then return end
    LPPolice.ReglageMenottes = r
end

---------------------------------------------------------------- bras dans le dos (solveur)
local OS = {
    RU = "ValveBiped.Bip01_R_UpperArm", RF = "ValveBiped.Bip01_R_Forearm", RH = "ValveBiped.Bip01_R_Hand",
    LU = "ValveBiped.Bip01_L_UpperArm", LF = "ValveBiped.Bip01_L_Forearm", LH = "ValveBiped.Bip01_L_Hand",
    BA = "ValveBiped.Bip01_Pelvis",
}
local VERT = Vector(0, 0, 1)

-- os descendants d'un os (doigts, os de torsion…), calculés une fois par modèle
local arbres = {}
local function descendants(ent, id)
    local mdl = ent:GetModel() or ""
    arbres[mdl] = arbres[mdl] or {}
    local c = arbres[mdl][id]
    if c then return c end
    c = {}
    for i = 0, ent:GetBoneCount() - 1 do
        local p = ent:GetBoneParent(i)
        while p and p >= 0 do
            if p == id then c[#c + 1] = i break end
            p = ent:GetBoneParent(p)
        end
    end
    arbres[mdl][id] = c
    return c
end

local function position(ent, id)
    local m = ent:GetBoneMatrix(id)
    return m and m:GetTranslation()
end

-- tourne l'os « id » (et tout ce qui en dépend) pour que sa direction « actuelle » devienne « voulue »
local function aligner(ent, id, actuelle, voulue)
    local m = ent:GetBoneMatrix(id)
    if not m or actuelle:LengthSqr() < 0.01 or voulue:LengthSqr() < 0.01 then return end
    local a, b = actuelle:GetNormalized(), voulue:GetNormalized()
    local dot = math.Clamp(a:Dot(b), -1, 1)
    if dot > 0.99995 then return end
    local axe = a:Cross(b)
    if axe:LengthSqr() < 1e-8 then return end
    axe:Normalize()
    local deg = math.deg(math.acos(dot))
    -- sens de rotation vérifié (indépendant des conventions)
    local test = a:Angle()
    test:RotateAroundAxis(axe, deg)
    if test:Forward():Dot(b) < 0.99 then deg = -deg end
    local ang = m:GetAngles()
    ang:RotateAroundAxis(axe, deg)
    local nouveau = Matrix()
    nouveau:Set(m)
    nouveau:SetAngles(ang)
    local delta = nouveau * m:GetInverseTR()
    ent:SetBoneMatrix(id, nouveau)
    for _, i in ipairs(descendants(ent, id)) do
        local mi = ent:GetBoneMatrix(i)
        if mi then ent:SetBoneMatrix(i, delta * mi) end
    end
end

-- place les deux bras derrière le dos selon ik = { hauteur, recul, ecart, coude }
local function brasDansLeDos(ent, ik)
    local id = {}
    for k, nom in pairs(OS) do
        id[k] = ent:LookupBone(nom)
        if not id[k] then return end
    end
    local pRU, pLU, pBA = position(ent, id.RU), position(ent, id.LU), position(ent, id.BA)
    if not pRU or not pLU or not pBA then return end
    local droite = pRU - pLU
    droite.z = 0
    if droite:LengthSqr() < 1 then return end
    droite:Normalize()
    local avant = VERT:Cross(droite)
    for _, cote in ipairs({ { "RU", "RF", "RH", 1 }, { "LU", "LF", "LH", -1 } }) do
        local iU, iF, iH, s = id[cote[1]], id[cote[2]], id[cote[3]], cote[4]
        local S, E0, H0 = position(ent, iU), position(ent, iF), position(ent, iH)
        if not S or not E0 or not H0 then return end
        local L1, L2 = S:Distance(E0), E0:Distance(H0)
        if L1 < 1 or L2 < 1 then return end
        local T = pBA - avant * ik.recul + VERT * ik.hauteur + droite * (s * ik.ecart * 0.5)
        local v = T - S
        local d = v:Length()
        local maxi = (L1 + L2) * 0.97
        if d > maxi then v = v * (maxi / d) d = maxi T = S + v end
        if d < 1 then return end
        local dir = v / d
        local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
        local h = math.sqrt(math.max(0, L1 * L1 - a * a))
        -- coudes vers l'extérieur et un peu en arrière
        local pole = droite * (s * ik.coude) - avant * 0.5 - VERT * 0.2
        pole = pole - dir * pole:Dot(dir)
        if pole:LengthSqr() < 1e-4 then pole = -avant end
        pole:Normalize()
        local E = S + dir * a + pole * h
        aligner(ent, iU, E0 - S, E - S)
        local E1, H1 = position(ent, iF), position(ent, iH)
        if E1 and H1 then aligner(ent, iF, H1 - E1, T - E1) end
    end
end

-- repère du corps (pour orienter les menottes) : droite = épaule gauche → épaule droite
local function repereCorps(ent)
    local iRU, iLU = ent:LookupBone(OS.RU), ent:LookupBone(OS.LU)
    local pRU, pLU = iRU and position(ent, iRU), iLU and position(ent, iLU)
    if not pRU or not pLU then return end
    local droite = pRU - pLU
    droite.z = 0
    if droite:LengthSqr() < 1 then return end
    droite:Normalize()
    return droite, VERT:Cross(droite)
end

---------------------------------------------------------------- dessin des menottes (monde et aperçu)
local modele
local function obtenirModele()
    if IsValid(modele) then return modele end
    if not util.IsValidModel(CHEMIN) then return nil end   -- contenu Workshop absent : rien à dessiner
    modele = ClientsideModel(CHEMIN, RENDERGROUP_OPAQUE)
    if not IsValid(modele) then return nil end
    modele:SetNoDraw(true)
    return modele
end

local function repere(ent, id)
    local m = ent:GetBoneMatrix(id)
    if m then return m:GetTranslation(), m:GetAngles() end
    return ent:GetBonePosition(id)
end

-- repère des poignets (milieu des mains ou une main) + décalage du réglage « r » → pos, ang (ou nil)
-- r = { ancre, pos = { x, y, z }, ang = { p, y, r } }. Servi aussi aux serflex (cl_serflex.lua).
local function reperePoignets(ent, r)
    local idD, idG = ent:LookupBone(OS.RH), ent:LookupBone(OS.LH)
    if not idD or not idG then return end
    local pos, ang
    if r.ancre == 2 or r.ancre == 3 then
        pos, ang = repere(ent, r.ancre == 2 and idD or idG)
        if not pos or not ang then return end
    else
        local pD, pG = position(ent, idD), position(ent, idG)
        local droite = repereCorps(ent)
        if not pD or not pG or not droite then return end
        pos, ang = (pD + pG) * 0.5, droite:Angle()
    end
    pos = pos + ang:Forward() * r.pos[1] + ang:Right() * r.pos[2] + ang:Up() * r.pos[3]
    ang = Angle(ang.p, ang.y, ang.r)
    ang:RotateAroundAxis(ang:Up(), r.ang[2])
    ang:RotateAroundAxis(ang:Right(), r.ang[1])
    ang:RotateAroundAxis(ang:Forward(), r.ang[3])
    return pos, ang
end
LPPolice.ReperePoignets = reperePoignets

-- place et dessine les menottes sur « ent » selon le réglage « r »
local function dessiner(ent, r)
    local idD, idG = ent:LookupBone(OS.RH), ent:LookupBone(OS.LH)
    if not idD or not idG then return end
    local pos, ang
    if r.ancre == 2 or r.ancre == 3 then
        pos, ang = repere(ent, r.ancre == 2 and idD or idG)
        if not pos or not ang then return end
    else
        local pD, pG = position(ent, idD), position(ent, idG)
        local droite = repereCorps(ent)
        if not pD or not pG or not droite then return end
        pos, ang = (pD + pG) * 0.5, droite:Angle()
    end
    local m = obtenirModele()
    if not m then return end
    pos = pos + ang:Forward() * r.pos[1] + ang:Right() * r.pos[2] + ang:Up() * r.pos[3]
    ang = Angle(ang.p, ang.y, ang.r)
    ang:RotateAroundAxis(ang:Up(), r.ang[2])
    ang:RotateAroundAxis(ang:Right(), r.ang[1])
    ang:RotateAroundAxis(ang:Forward(), r.ang[3])
    m:SetModelScale(r.echelle, 0)
    m:SetPos(pos)
    m:SetAngles(ang)
    m:SetupBones()
    m:DrawModel()
end

---------------------------------------------------------------- joueurs menottés
local function doitPoser(ply)
    return ply:Alive() and (ply:GetNW2Bool("LPPol_Menotte", false) or ply:GetNW2Bool("LPPol_TestPose", false))
end

-- rappel posé une fois par joueur (il ne fait rien tant que le joueur n'est pas menotté)
hook.Add("PrePlayerDraw", "LPPolice.MenottesPose", function(ply)
    if ply.LPPolRappelIK or not doitPoser(ply) then return end
    ply.LPPolRappelIK = ply:AddCallback("BuildBonePositions", function(ent)
        if IsValid(ent) and doitPoser(ent) then brasDansLeDos(ent, LPPolice.ReglageMenottes.ik) end
    end)
end)

hook.Add("PostPlayerDraw", "LPPolice.MenottesVisibles", function(ply)
    if not doitPoser(ply) or ply:GetNW2Bool("LP_Serflex", false) then return end   -- serflex : bras dans le dos, pas de menottes
    local d = MC.Modele.Distance or 1500
    if EyePos():DistToSqr(ply:GetPos()) > d * d then return end
    dessiner(ply, LPPolice.ReglageMenottes)
end)

hook.Add("ShutDown", "LPPolice.MenottesVisibles", function() if IsValid(modele) then modele:Remove() end end)

---------------------------------------------------------------- éditeur (staff)

-- curseur : libellé, valeur, piste ; get() / set(v)
local function curseur(parent, libelle, mini, maxi, pas, get, set)
    local S, P, LH, C = U.S, U.P, U.LH, U.C
    local c = vgui.Create("DPanel", parent)
    c:Dock(TOP) c:SetTall(S(40)) c:DockMargin(0, 0, S(8), S(2))
    c:SetCursor("sizewe")
    local function depuisSouris(self)
        local x = self:ScreenToLocal(gui.MouseX(), 0)
        local w = self:GetWide()
        local p = math.Clamp((x - S(4)) / (w - S(8)), 0, 1)
        local v = mini + (maxi - mini) * p
        v = math.Round(v / pas) * pas
        set(v)
    end
    c.OnMousePressed = function(self) self.tire = true self:MouseCapture(true) depuisSouris(self) end
    c.OnMouseReleased = function(self) self.tire = false self:MouseCapture(false) end
    c.Think = function(self) if self.tire then depuisSouris(self) end end
    c.OnMouseWheeled = function(_, d) set(math.Clamp(get() + d * pas, mini, maxi)) end
    c.Paint = function(self, w, h)
        local v = get()
        H.Texte(libelle, P.Petit, S(4), S(2), C.Gris)
        local txt = (pas < 1) and string.format("%.2f", v) or string.format("%d", v)
        H.Texte(txt, P.Gras, w - S(4), S(0), C.Texte, 255, 2)
        local ty = S(26)
        H.Boite(S(4), ty, w - S(8), S(4), S(2), C.Champ)
        local p = (v - mini) / (maxi - mini)
        local zx = S(4) + (w - S(8)) * ((0 - mini) / (maxi - mini))
        if mini < 0 and maxi > 0 then H.Rect(zx, ty - S(2), 1, S(8), C.Doux) end
        H.Rond(S(4) + (w - S(8)) * p, ty + S(2), S(7), self.tire and C.BleuC or C.Bleu)
    end
    return c
end

local function puces(parent, options, get, set, parLigne)
    local S, P, LH, C = U.S, U.P, U.LH, U.C
    local zone = vgui.Create("DPanel", parent)
    local lignes = math.ceil(#options / parLigne)
    zone:Dock(TOP) zone:SetTall(lignes * S(34) + S(4)) zone:DockMargin(0, 0, S(8), S(6))
    zone.Paint = function() end
    zone.PerformLayout = function(self, w)
        local cw = (w - S(6) * (parLigne - 1)) / parLigne
        for i, b in ipairs(self.boutons or {}) do
            local col, lig = (i - 1) % parLigne, math.floor((i - 1) / parLigne)
            b:SetPos(col * (cw + S(6)), lig * S(34))
            b:SetSize(cw, S(30))
        end
    end
    zone.boutons = {}
    for _, o in ipairs(options) do
        local b = vgui.Create("DButton", zone)
        b:SetText("")
        b.v = 0
        b.Paint = function(self, w, h)
            self.v = U.Approche(self.v, get() == o[1] and 1 or (self:IsHovered() and 0.3 or 0), 14)
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.BleuF, self.v))
            H.Texte(o[2], P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, C.Texte, self.v), 255, 1)
        end
        b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") set(o[1]) end
        zone.boutons[#zone.boutons + 1] = b
    end
    return zone
end

local function titre(parent, texte)
    local S = U.S
    local t = vgui.Create("DPanel", parent)
    t:Dock(TOP) t:SetTall(U.LH.Label + S(14)) t:DockMargin(0, S(6), S(8), 0)
    t.Paint = function() H.Texte(texte, U.P.Label, S(4), S(6), U.C.Doux) end
end

function LPPolice.EditeurMenottes()
    local S, P, LH, C = U.S, U.P, U.LH, U.C
    local edit = table.Copy(LPPolice.ReglageMenottes)
    local defaut = LPPolice.ValiderReglageMenottes({})   -- valeurs de la config
    do -- valeurs de la config (sans le réglage serveur)
        local R = MC.Modele
        defaut.ancre, defaut.echelle = R.Ancre or 1, R.Echelle or 1
        defaut.pos, defaut.ang = { R.Pos.x, R.Pos.y, R.Pos.z }, { R.Ang.p, R.Ang.y, R.Ang.r }
        defaut.ik = { hauteur = MC.IK.Hauteur, recul = MC.IK.Recul, ecart = MC.IK.Ecart, coude = MC.IK.Coude }
    end
    local vueYaw, vueZoom = 205, 1

    local voile, f = U.Ouvrir(S(1000), S(660), { modal = true })
    local pad = S(22)
    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(22), C.Fond, C.Bord)
        H.Texte("Réglage des menottes", P.Titre, pad, pad, C.Texte)
        H.Texte("Aperçu sur ton personnage · glisser pour tourner, molette pour zoomer · « Enregistrer » applique à tout le serveur",
            P.Petit, pad, pad + LH.Titre + S(2), C.Gris)
    end

    -- aperçu 3D
    local apercu = vgui.Create("DModelPanel", f)
    apercu:SetPos(pad, S(80))
    apercu:SetSize(S(440), f:GetTall() - S(80) - pad)
    local moi = LocalPlayer()
    apercu:SetModel(moi:GetModel())
    apercu:SetFOV(36)
    local ent = apercu:GetEntity()
    local trouves = 0
    if IsValid(ent) then
        ent:SetSkin(moi:GetSkin() or 0)
        for _, bg in ipairs(moi:GetBodyGroups() or {}) do ent:SetBodygroup(bg.id, moi:GetBodygroup(bg.id)) end
        local seq = ent:LookupSequence("idle_all_01")
        if seq and seq > 0 then ent:ResetSequence(seq) end
        for _, nom in pairs(OS) do if ent:LookupBone(nom) then trouves = trouves + 1 end end
        ent:AddCallback("BuildBonePositions", function(e) if IsValid(e) then brasDansLeDos(e, edit.ik) end end)
    end
    apercu.LayoutEntity = function(self, e)
        e:SetAngles(Angle(0, vueYaw, 0))
        e:FrameAdvance(0)
        local d = 78 * vueZoom
        self:SetCamPos(Vector(d, 0, 46))
        self:SetLookAt(Vector(0, 0, 38))
    end
    apercu.PostDrawModel = function(_, e) dessiner(e, edit) end
    local paintBase = apercu.Paint
    apercu.Paint = function(self, w, h)
        H.Boite(0, 0, w, h, S(16), C.Carte)
        paintBase(self, w, h)
        local info = "Os du squelette trouvés : " .. trouves .. " / 7"
        if not util.IsValidModel(CHEMIN) then info = info .. " · modèle des menottes absent (Workshop 761228248)" end
        H.Texte(info, P.Petit, S(12), h - S(24), (trouves == 7 and util.IsValidModel(CHEMIN)) and C.Doux or C.RougeC)
    end
    apercu.OnMousePressed = function(self) self.tire = gui.MouseX() self:MouseCapture(true) end
    apercu.OnMouseReleased = function(self) self.tire = nil self:MouseCapture(false) end
    apercu.Think = function(self)
        if self.tire then
            local x = gui.MouseX()
            vueYaw = (vueYaw + (x - self.tire) * 0.6) % 360
            self.tire = x
        end
    end
    apercu.OnMouseWheeled = function(_, d) vueZoom = math.Clamp(vueZoom - d * 0.08, 0.5, 1.6) end

    -- réglages
    local droite = U.Defilement(f)
    droite:SetPos(pad + S(440) + S(20), S(80))
    droite:SetSize(f:GetWide() - (pad + S(440) + S(20)) - pad, f:GetTall() - S(80) - pad - S(54))

    titre(droite, "ANCRAGE DES MENOTTES")
    puces(droite, { { 1, "Entre les mains" }, { 2, "Main droite" }, { 3, "Main gauche" } },
        function() return edit.ancre end, function(v) edit.ancre = v end, 3)
    titre(droite, "POSITION")
    for i, n in ipairs({ "Avant / arrière", "Droite / gauche", "Haut / bas" }) do
        curseur(droite, n, -15, 15, 0.1, function() return edit.pos[i] end, function(v) edit.pos[i] = v end)
    end
    titre(droite, "ROTATION")
    for i, n in ipairs({ "Tangage", "Lacet", "Roulis" }) do
        curseur(droite, n, -180, 180, 1, function() return edit.ang[i] end, function(v) edit.ang[i] = v end)
    end
    curseur(droite, "Taille", 0.2, 3, 0.05, function() return edit.echelle end, function(v) edit.echelle = v end)

    titre(droite, "BRAS DANS LE DOS (CALCULÉS SUR LE SQUELETTE)")
    local LIM = LPPolice.LimitesIK
    for _, c in ipairs({ { "hauteur", "Hauteur des mains" }, { "recul", "Mains derrière le dos" },
                         { "ecart", "Écart entre les mains" }, { "coude", "Coudes vers l'extérieur" } }) do
        local k = c[1]
        curseur(droite, c[2], LIM[k][1], LIM[k][2], k == "coude" and 0.05 or 0.5,
            function() return edit.ik[k] end, function(v) edit.ik[k] = v end)
    end

    -- boutons
    local yb = f:GetTall() - pad - S(42)
    local reinit = U.Bouton(f, "Valeurs de départ", "neutre", function() edit = table.Copy(defaut) end)
    reinit:SetPos(pad + S(460), yb) reinit:SetSize(S(170), S(42))
    local annuler = U.Bouton(f, "Fermer", "fantome", function() voile:Fermer() end)
    annuler:SetPos(pad + S(640), yb) annuler:SetSize(S(110), S(42))
    local ok = U.Bouton(f, "Enregistrer pour le serveur", "primaire", function()
        net.Start("LPPolice.ReglageMenottes")
            net.WriteString(util.TableToJSON(edit))
        net.SendToServer()
    end)
    ok:SetPos(f:GetWide() - pad - S(220), yb) ok:SetSize(S(220), S(42))
end

concommand.Add("lp_police_menottes_editeur", function() LPPolice.EditeurMenottes() end)

-- menottes tenues en main (vue 3e personne) : essai local du décalage, à recopier dans sh_config (Menottes.EnMain).
-- Ne change que ton affichage. Exemple : lp_police_menottes_main 3.5 1.5 -1 0 0 90 1
concommand.Add("lp_police_menottes_main", function(_, _, args)
    local r = MC.EnMain
    if #args >= 6 then
        local n = {}
        for i = 1, 7 do n[i] = tonumber(args[i]) end
        if n[1] and n[2] and n[3] and n[4] and n[5] and n[6] then
            r.Pos = Vector(n[1], n[2], n[3])
            r.Ang = Angle(n[4], n[5], n[6])
            r.Echelle = math.Clamp(n[7] or r.Echelle or 1, 0.2, 3)
        end
    end
    print(string.format("EnMain = { Pos = Vector(%g, %g, %g), Ang = Angle(%g, %g, %g), Echelle = %g },",
        r.Pos.x, r.Pos.y, r.Pos.z, r.Ang.p, r.Ang.y, r.Ang.r, r.Echelle or 1))
end)

