-- oink.industries
-- lua source: addons/lp_tenues/lua/lp_tenues/cl_editeur.lua
--[[-------------------------------------------------------------------------
    lp_tenues : éditeur de tenue réutilisable (client)
    Utilisé par la fenêtre en jeu (cl_tenues.lua) et par la création de
    personnage (lp_personnages). Le style est fourni par l'appelant.

    local ed = LPTenues.Editeur(parent, {
        entite = function() return ent end,   -- entité à habiller (aperçu)
        skin = 0, groupes = { [id] = valeur }, -- valeurs de départ
        S = fonction d'échelle,
        style = { police, policePetite, texte, texteDim, carte, carteSurvol, accent, accentTexte },
        surChange = function(skin, groupes) end,
    })
    ed:Reconstruire()        -- après un changement de modèle (remet tout à 0)
    ed:Valeurs()             -- → skin, groupes
---------------------------------------------------------------------------]]
local function col(c, a)
    if not c then return Color(255, 255, 255, a or 255) end
    return Color(c.r or c[1] or 255, c.g or c[2] or 255, c.b or c[3] or 255, a or c.a or c[4] or 255)
end

function LPTenues.Editeur(parent, opts)
    local S = opts.S or function(v) return v end
    local st = opts.style or {}
    local scroll = vgui.Create("DScrollPanel", parent)
    local vbar = scroll:GetVBar()
    vbar:SetWide(S(6))
    vbar:SetHideButtons(true)
    vbar.Paint = function() end
    vbar.btnGrip.Paint = function(_, w, h) draw.RoundedBox(w / 2, 0, 0, w, h, col(st.texteDim, 60)) end

    local etat = { skin = opts.skin or 0, groupes = table.Copy(opts.groupes or {}) }

    local function appliquer()
        local ent = opts.entite and opts.entite()
        if IsValid(ent) then LPTenues.PoserGroupes(ent, etat.skin, etat.groupes) end   -- 1.6.0 : bodygroups ou modèle composé
        if opts.surChange then opts.surChange(etat.skin, etat.groupes) end
    end

    -- 1.6.1 : un nom trop long pour tenir entre les deux flèches est coupé avec « … » (il débordait sur la flèche)
    local coupes = {}
    local function tenir(texte, police, largeur)
        local cle = police .. "|" .. largeur .. "|" .. texte
        if coupes[cle] then return coupes[cle] end
        surface.SetFont(police)
        local r = texte
        if surface.GetTextSize(r) > largeur then
            local n = utf8.len(texte) or #texte
            while n > 1 do
                n = n - 1
                r = utf8.sub(texte, 1, n) .. "…"
                if surface.GetTextSize(r) <= largeur then break end
            end
        end
        coupes[cle] = r
        return r
    end

    -- choisir (facultatif) : clic sur la valeur → liste de tous les choix (1.6.0, pour les longues listes)
    local function ligne(libelle, valeurTexte, avancer, choisir)
        local r = vgui.Create("DPanel", scroll)
        r:Dock(TOP)
        r:DockMargin(0, 0, S(8), S(6))
        r:SetTall(S(46))
        r.Paint = function(self, w, h)
            draw.RoundedBox(S(10), 0, 0, w, h, self:IsHovered() and col(st.carteSurvol or st.carte) or col(st.carte))
            draw.SimpleText(libelle, st.police, S(16), h / 2, col(st.texte), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local police = st.policePetite or st.police
            draw.SimpleText(tenir(valeurTexte(), police, S(176)), police, w - S(16) - S(30) - S(94), h / 2, col(st.texteDim), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        for i, sens in ipairs({ -1, 1 }) do
            local b = vgui.Create("DButton", r)
            b:SetText("")
            b:SetSize(S(30), S(30))
            b.Paint = function(self, w, h)
                draw.RoundedBox(h / 2, 0, 0, w, h, self:IsHovered() and col(st.accent) or col(st.texte, 18))
                draw.SimpleText(sens < 0 and "‹" or "›", st.police, w / 2, h / 2 - 1, self:IsHovered() and col(st.accentTexte or st.texte) or col(st.texte), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function() surface.PlaySound("garrysmod/ui_hover.wav") avancer(sens) appliquer() end
            r["fleche" .. i] = b
        end
        if choisir then
            local z = vgui.Create("DButton", r)
            z:SetText("")
            z:SetTooltip("Voir tous les choix")
            z.Paint = function(self, w, h)
                if self:IsHovered() then draw.RoundedBox(h / 2, 0, 0, w, h, col(st.texte, 14)) end
            end
            z.DoClick = function() surface.PlaySound("garrysmod/ui_hover.wav") choisir() end
            r.zone = z
        end
        r.PerformLayout = function(self, w, h)
            -- 1.6.1 : 188 de large pour le nom au lieu de 110
            self.fleche1:SetPos(w - S(16) - S(30) - S(218), (h - S(30)) / 2)
            self.fleche2:SetPos(w - S(16) - S(30), (h - S(30)) / 2)
            if self.zone then self.zone:SetPos(w - S(16) - S(30) - S(184), (h - S(30)) / 2) self.zone:SetSize(S(180), S(30)) end
        end
        return r
    end

    -- 1.6.0 : liste complète des choix d'un groupe (rangés par famille quand l'adaptateur en donne, sinon par
    -- tranches de 20 au-delà de 24 choix)
    local function menuChoix(g)
        local m = DermaMenu()
        local sous = {}
        for v = 0, g.num - 1 do
            if not (g.saute and g.saute[v]) then
                local parent, fam = m, g.familles and g.familles[v]
                if fam then
                    sous[fam] = sous[fam] or m:AddSubMenu(fam)
                    parent = sous[fam]
                elseif not g.familles and g.num > 24 then
                    local k = math.floor(v / 20)
                    sous[k] = sous[k] or m:AddSubMenu((k * 20 + 1) .. " à " .. math.min(g.num, (k + 1) * 20))
                    parent = sous[k]
                end
                local o = parent:AddOption(g.court and g.court[v] or g.options[v] or ("Variante " .. (v + 1)), function()
                    etat.groupes[g.id] = v
                    appliquer()
                end)
                if (etat.groupes[g.id] or 0) == v then o:SetChecked(true) end
            end
        end
        m:Open()
    end

    function scroll:Reconstruire(garder)
        self:Clear()
        if not garder then etat.skin, etat.groupes = 0, {} end
        local ent = opts.entite and opts.entite()
        if not IsValid(ent) then return end
        local nbSkins = LPTenues.NombreSkins(ent)
        local groupes = LPTenues.Groupes(ent)
        if nbSkins > 1 then
            ligne(LPTenues.Config.LibelleSkin or "Variante", function() return (etat.skin + 1) .. " / " .. nbSkins end, function(sens)
                etat.skin = (etat.skin + sens) % nbSkins
            end)
        end
        for _, g in ipairs(groupes) do
            ligne(g.libelle, function() return g.options[etat.groupes[g.id] or 0] or "?" end, function(sens)
                local v = etat.groupes[g.id] or 0
                for _ = 1, g.num do                       -- 1.6.0 : passe les choix retirés par l'adaptateur
                    v = (v + sens) % g.num
                    if not (g.saute and g.saute[v]) then break end
                end
                etat.groupes[g.id] = v
            end, g.num > 4 and function() menuChoix(g) end or nil)
        end
        -- 1.6.0 : mot de l'adaptateur (ce qui se règle tout seul sur ce modèle)
        local note = groupes.note
        if note then
            local v = vgui.Create("DPanel", self)
            v:Dock(TOP) v:DockMargin(0, 0, S(8), S(6)) v:SetTall(S(30))
            v.Paint = function(_, w, h)
                draw.SimpleText(note, st.policePetite or st.police, S(16), h / 2, col(st.texteDim), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        if nbSkins <= 1 and #groupes == 0 then
            local v = vgui.Create("DPanel", self)
            v:Dock(TOP) v:SetTall(S(60))
            v.Paint = function(_, w, h)
                draw.SimpleText("Ce modèle n'a pas d'élément de tenue à changer.", st.policePetite or st.police, w / 2, h / 2, col(st.texteDim), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        appliquer()
    end

    function scroll:Valeurs() return etat.skin, etat.groupes end
    function scroll:Definir(skin, groupes) etat.skin, etat.groupes = skin or 0, table.Copy(groupes or {}) self:Reconstruire(true) end

    scroll:Reconstruire(true)
    return scroll
end

