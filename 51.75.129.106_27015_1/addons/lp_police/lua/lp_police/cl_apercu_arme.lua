-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_apercu_arme.lua
--[[-------------------------------------------------------------------------
    lp_police : aperçu 3D d'une arme (client) — v1.14.2
    LPPolice.ApercuArme(parent, classe, options) → panneau qui affiche le modèle « monde » de l'arme de profil,
    canon vers la droite, centré et entier quelle que soit la taille du panneau.
      options.balance = true : léger balancement (grand aperçu) ; sinon arme immobile (vignettes).
      options.fond = false   : pas de fond dessiné (le parent dessine le sien).
      options.tourner = true : l'arme se tourne en la faisant glisser à la souris (revient de profil au relâcher).
    Cadrage : boîte englobante exacte de l'arme telle qu'elle est dessinée (sommets de util.GetModelMeshes replacés
    par les os du modèle, une fois par modèle, mise en cache),
    axe le plus long horizontal, axe le plus fin vers la caméra. Repli sur GetRenderBounds si le maillage est illisible.
    Modèle absent (pack non téléchargé) : « Aperçu indisponible », aucune erreur.
---------------------------------------------------------------------------]]
local H = LPHud

local FOV = 24
local cacheBoite = {}     -- [modèle] = { mn, mx }

-- boîte englobante de l'arme TELLE QU'ELLE EST DESSINÉE. Les sommets de util.GetModelMeshes sont « bruts »
-- (avant les os) : chacun est replacé par ses os (matrice de l'os × matrice inverse de pose de liaison),
-- sinon l'arme est vue par le bout du canon (constaté en 1.14.1). Repli : GetRenderBounds.
local function boite(modele, ent)
    local b = cacheBoite[modele]
    if b then return b end
    local mn, mx
    local ok = pcall(function()
        local maillages, poses = util.GetModelMeshes(modele, 0, 0)
        if not istable(maillages) or not istable(poses) then return end
        ent:SetupBones()
        local os = {}                                  -- [os] = matrice os × pose inverse (ou false)
        local function matriceOs(id)
            if os[id] == nil then
                local bm, bp = ent:GetBoneMatrix(id), poses[id]
                os[id] = (bm and bp and bp.matrix) and (bm * bp.matrix) or false
            end
            return os[id]
        end
        for _, m in ipairs(maillages) do
            for _, v in ipairs(m.verticies or m.triangles or {}) do
                local p = v.pos
                if p and istable(v.weights) and #v.weights > 0 then
                    local q, total = Vector(0, 0, 0), 0
                    for _, w in ipairs(v.weights) do
                        local mo = matriceOs(w.bone)
                        if mo then q = q + (mo * p) * w.weight total = total + w.weight end
                    end
                    if total > 0 then
                        q = q / total
                        if not mn then mn, mx = Vector(q), Vector(q)
                        else
                            mn.x, mn.y, mn.z = math.min(mn.x, q.x), math.min(mn.y, q.y), math.min(mn.z, q.z)
                            mx.x, mx.y, mx.z = math.max(mx.x, q.x), math.max(mx.y, q.y), math.max(mx.z, q.z)
                        end
                    end
                end
            end
        end
    end)
    if not ok or not mn or (mx - mn):Length() < 1 then mn, mx = ent:GetRenderBounds() end
    b = { mn, mx }
    cacheBoite[modele] = b
    return b
end

-- matrice : axe long → +Y monde (droite de l'écran vue depuis +X), axe moyen → +Z, axe fin → vers la caméra
local function cadrage(modele, ent)
    local b = boite(modele, ent)
    local mn, mx = b[1], b[2]
    local taille = mx - mn
    local axes = { { 1, taille.x }, { 2, taille.y }, { 3, taille.z } }
    table.sort(axes, function(a, c) return a[2] > c[2] end)
    local long, moyen, fin = axes[1][1], axes[2][1], axes[3][1]
    local monde = {}
    monde[long] = Vector(0, 1, 0)
    monde[moyen] = Vector(0, 0, 1)
    monde[fin] = Vector(1, 0, 0)
    if monde[1]:Cross(monde[2]):Dot(monde[3]) < 0 then monde[fin] = Vector(-1, 0, 0) end
    local m = Matrix()
    m:SetForward(monde[1])
    m:SetRight(-monde[2])
    m:SetUp(monde[3])
    return { base = m, centre = (mn + mx) * 0.5, L = math.max(axes[1][2], 1), M = math.max(axes[2][2], 1), T = axes[3][2] }
end

-- distance pour que l'arme tienne entière dans un panneau w × h (hypothèse prudente sur le champ de vision)
local function distance(c, w, h)
    local t = math.tan(math.rad(FOV / 2))
    local aspect = math.max(w / math.max(h, 1), 0.5)
    local tH = t * math.min(1, aspect * 0.75)       -- demi-largeur visible à distance 1
    local tV = t / math.max(aspect, 4 / 3)          -- demi-hauteur visible à distance 1
    return math.max(c.L * 0.5 * 1.12 / tH, c.M * 0.5 * 1.25 / tV) + c.T * 0.5
end

function LPPolice.ApercuArme(parent, classe, opts)
    opts = opts or {}
    local t = weapons.Get(classe or "")
    local modele = t and (t.WorldModel or t.WM) or ""
    local existe = modele ~= "" and file.Exists(modele, "GAME")

    local fond = vgui.Create("DPanel", parent)
    fond.alpha = 255
    fond:SetMouseInputEnabled(opts.tourner == true)
    fond.Paint = function(self, w, h)
        if opts.fond == false then
            if not existe then H.Texte("Aperçu indisponible", LPPolice.UI.P.Label, w / 2, h / 2 - 6, { 155, 164, 185 }, self.alpha, TEXT_ALIGN_CENTER) end
            return
        end
        local a = self.alpha
        H.Boite(0, 0, w, h, math.min(h * 0.12, 14), { 11, 20, 40 }, a)
        -- sol discret : une ombre allongée sous l'arme
        H.Boite(w * 0.18, h * 0.80, w * 0.64, math.max(2, h * 0.035), h * 0.02, { 6, 8, 14 }, a * 0.8)
        if not existe then
            H.Texte("Aperçu indisponible", LPPolice.UI.P.Label, w / 2, h / 2 - 6, { 155, 164, 185 }, a, TEXT_ALIGN_CENTER)
        elseif opts.tourner then
            H.Texte("Glisse pour tourner", LPPolice.UI.P.Label, w - 12, h - 22, { 155, 164, 185 }, a * 0.8, TEXT_ALIGN_RIGHT)
        end
    end
    if not existe then return fond end

    local mdl = vgui.Create("DModelPanel", fond)
    mdl:Dock(FILL)
    mdl:SetMouseInputEnabled(opts.tourner == true)
    mdl:SetModel(modele)
    mdl:SetFOV(FOV)
    -- éclairage de studio : les armes sont sombres (métal noir), il faut beaucoup de lumière
    mdl:SetAmbientLight(Color(150, 154, 165))
    mdl:SetDirectionalLight(BOX_TOP, Color(255, 255, 255))
    mdl:SetDirectionalLight(BOX_FRONT, Color(255, 255, 255))     -- côté caméra
    mdl:SetDirectionalLight(BOX_LEFT, Color(150, 165, 200))
    mdl:SetDirectionalLight(BOX_RIGHT, Color(150, 165, 200))
    mdl:SetDirectionalLight(BOX_BOTTOM, Color(70, 75, 90))
    local ent = mdl:GetEntity()
    if not IsValid(ent) then return fond end
    local c = cadrage(modele, ent)
    mdl:SetLookAt(Vector(0, 0, 0))
    local depart = RealTime() + math.Rand(0, 6)
    -- glisser à la souris pour tourner l'arme (grand aperçu) ; relâcher : elle revient doucement de profil
    local lacet, tangage, tire = 0, 0, nil
    if opts.tourner then
        mdl:SetCursor("sizeall")
        mdl.OnMousePressed = function(self, code)
            if code == MOUSE_LEFT then tire = { gui.MouseX(), gui.MouseY(), lacet, tangage } self:MouseCapture(true) end
        end
        mdl.OnMouseReleased = function(self) tire = nil self:MouseCapture(false) end
    end
    mdl.LayoutEntity = function(self, e)
        if tire and input.IsMouseDown(MOUSE_LEFT) then
            lacet = tire[3] + (gui.MouseX() - tire[1]) * 0.6
            tangage = math.Clamp(tire[4] + (gui.MouseY() - tire[2]) * 0.4, -60, 60)
        else
            tire = nil
            lacet, tangage = Lerp(FrameTime() * 2.5, lacet, 0), Lerp(FrameTime() * 2.5, tangage, 0)
        end
        local m = Matrix()
        local bl, bt = 0, 0
        if opts.balance and math.abs(lacet) < 2 then
            local tt = RealTime() - depart
            bt, bl = math.sin(tt * 0.5) * 2, math.sin(tt * 0.8) * 9
        end
        m:Rotate(Angle(tangage + bt, lacet + bl, 0))
        m = m * c.base
        local ang = m:GetAngles()
        e:SetAngles(ang)
        local centre = Vector(c.centre)
        centre:Rotate(ang)
        e:SetPos(-centre)
    end
    local paint = mdl.Paint
    mdl.Paint = function(self, w, h)
        if self.lw ~= w or self.lh ~= h then           -- recadrage si le panneau change de taille
            self.lw, self.lh = w, h
            self:SetCamPos(Vector(distance(c, w, h), 0, 0))
        end
        self:SetAlpha(fond.alpha)
        paint(self, w, h)
    end
    return fond
end

-- essai : « lp_police_apercu <classe> » dans la console (client) ouvre l'aperçu d'une arme en grand
concommand.Add("lp_police_apercu", function(_, _, args)
    local c = args[1] or ""
    if not weapons.Get(c) then print("[lp_police] Arme inconnue : " .. c) return end
    local U, S = LPPolice.UI, LPPolice.UI.S
    local voile, f = U.Ouvrir(S(720), S(420), {})
    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(20), U.C.Fond, U.C.Bord)
        H.Texte(c, U.P.Gras, S(20), S(16), U.C.Texte)
    end
    local ap = LPPolice.ApercuArme(f, c, { balance = true, tourner = true })
    ap:SetPos(S(20), S(48))
    ap:SetSize(f:GetWide() - S(40), f:GetTall() - S(68))
end)

