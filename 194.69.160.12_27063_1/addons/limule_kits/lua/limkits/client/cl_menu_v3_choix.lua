-- oink.industries
-- lua source: addons/limule_kits/lua/limkits/client/cl_menu_v3_choix.lua
--[[ limule_kits : armurerie, choix d'une arme pour un emplacement.
     Fenêtre de LimuleLib v3 (Limule.UI.OpenDialog : voile, liste qui défile, croix, « Terminé » ; Échap, un clic sur
     le voile ou un choix la ferment). Rangées, dans l'ordre :
       1. « Laisser vide », si l'emplacement est rempli ;
       2. les armes disponibles (niveau requis, puis nom) ;
       3. les armes verrouillées par le niveau (grisées, cadenas, « Niveau N ») ;
     une arme déjà mise dans un autre emplacement est grisée (« Déjà en équipement A ») et refusée.
     Chaque rangée montre l'image de l'arme sur un plateau, sinon son modèle 3D (V.DrawArme3D), sa silhouette ou une
     icône. Liste vide : on dit pourquoi (config pas reçue, poste sans arme).
     Refait le 10/11 : rangées et message dessinés par UI.RoundRect, UI.DrawIcon, UI.Text et UI.TextMid, polices aux
     tailles sûres (13, 14), icônes en 16 ou 18, couleurs lues dans UI.Colors au dessin. ]]

LimKits = LimKits or {}
LimKits.V3 = LimKits.V3 or {}
local V = LimKits.V3

local function S(v) return Limule.UI.S(v) end

-- Message centré, sur plusieurs lignes (UI.Empty de la lib ne replie pas le texte). alerte : en rouge.
local function note(body, text, icon, alerte)
    local UI = Limule.UI
    local p = vgui.Create("Panel", body)
    p:Dock(TOP)
    p:SetTall(S(120))
    function p:PerformLayout(w)
        local font = UI.Font(13, 500)
        self.lines = UI.Wrap(V.Tr(text), font, math.max(S(100), w - S(80)))
        local h = S(70) + #self.lines * UI.LineH(font) + S(18)
        if self:GetTall() ~= h then self:SetTall(h) end
    end
    function p:Paint(w)
        local C = UI.Colors
        local font = UI.Font(13, 500)
        local col = alerte and C.Bad or C.Text3
        V.Pastille(w / 2, S(36), icon, UI.Mix(C.Surface1, col, 0.16), col)
        local y = S(70)
        for _, l in ipairs(self.lines or {}) do
            UI.Text(l, font, math.Round(w / 2), y, C.Text2, TEXT_ALIGN_CENTER)
            y = y + UI.LineH(font)
        end
    end
    return p
end

local function pickRow(body, dlg, st, slot, class)
    local UI = Limule.UI
    local def = V.SLOTS[slot]
    local sansImage = def.cat == "equipment" -- équipements : pas d'image, texte seul
    local b = vgui.Create("DButton", body)
    b:SetText("")
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, S(6))
    b:SetTall(S(72))

    local function etat()
        if not class then return false end
        local locked, req = V.Locked(st, class)
        local dup = V.DupSlot(st, slot, class)
        return locked, req, dup
    end

    function b:Think()
        local locked, _, dup = etat()
        local cur = (locked or dup) and "no" or "hand"
        if self.curs ~= cur then self.curs = cur self:SetCursor(cur) end
    end

    function b:DoClick()
        local locked, _, dup = etat()
        if locked then UI.Sound("refused") return end
        if dup then
            V.Dire("Cet équipement est déjà sélectionné.", true)
            return
        end
        V.SetSlot(st, slot, class)
        UI.Sound("click")
        dlg:Close()
    end

    function b:Paint(w, h)
        local C = UI.Colors
        local locked, req, dup = etat()
        local off = locked or dup
        local cur = class ~= nil and st.sel[slot] == class
        local hov = UI.Anim(self, "h", (self:IsHovered() and not off) and 1 or 0, 18)
        local base = cur and C.Surface3 or C.Surface2
        V.Carte(0, 0, w, h, UI.R(), UI.LerpColor(UI.PC(self, "bg"), hov, base, C.Surface3),
            UI.LerpColor(UI.PC(self, "bd"), math.max(hov, cur and 1 or 0), C.Line, cur and C.Accent or C.Line2))

        -- À gauche, l'arme de profil sur un plateau.
        local tx, ty = S(8), S(8)
        local zw, zh = S(124), h - S(16)
        if sansImage then zw = 0 end
        local x = tx + zw + S(14)
        local fName, fDesc = UI.Font(14, 700), UI.Font(13, 500)
        local cy = math.Round(h / 2)

        if not class then
            -- « Laisser vide »
            if not sansImage then
                UI.RoundRect(tx, ty, zw, zh, S(5), UI.LerpColor(UI.PC(self, "tile"), hov, C.Surface1, C.Surface2))
            end
            UI.DrawIcon("prohibit", math.Round(sansImage and (w - S(16) - S(9)) or (tx + zw / 2)), cy, 18, C.Text2)
            local lh = UI.LineH(fName)
            local y = math.Round((h - lh - S(2) - UI.LineH(fDesc)) / 2)
            UI.Text("Laisser vide", fName, x, y, C.Text)
            UI.DrawFit(self, V.Tr("Retire l'arme de cet emplacement."), fDesc, x, y + lh + S(2),
                w - x - S(16) - (sansImage and S(30) or 0), C.Text2)
            return true
        end

        local info = V.Info(class)
        if not sansImage then
            UI.RoundRect(tx, ty, zw, zh, S(5), C.Surface1)
            if not V.DrawImageCouleur(tx, ty, zw, zh, class)
                and not V.DrawArme3D(self, tx + S(4), ty + S(2), zw - S(8), zh - S(4), class, 180 + hov * 14) then
                local mat = V.Image(class)
                if mat then
                    local tint = cur and C.Accent or (off and C.Text3 or UI.LerpColor(UI.PC(self, "img"), hov, C.Text, C.Accent))
                    V.DrawImage(mat, tx, ty, zw, zh, tint, off and 110 or 240)
                else
                    UI.DrawIcon(V.IconOf(class, def.cat), math.Round(tx + zw / 2), cy, 18, off and C.Text3 or C.Text2)
                end
            end
            -- Refusée : l'image passe sous un voile de la couleur du plateau.
            if off then UI.RoundRect(tx, ty, zw, zh, S(5), UI.Alpha(C.Surface1, 150)) end
        end

        -- À droite : état, puis le poids.
        local right = w - S(16)
        local fSide = UI.Font(13, 600)
        if cur then
            UI.DrawIcon("check-circle", right - S(9), cy, 18, C.Accent, "fill")
            right = right - S(18) - S(12)
        end
        if locked then
            local t = "Niveau " .. req
            UI.TextMid(t, fSide, right, cy, C.Text3, TEXT_ALIGN_RIGHT)
            right = right - UI.TextW(t, fSide) - S(6)
            UI.DrawIcon("lock-simple", right - S(8), cy, 16, C.Text3)
            right = right - S(16) - S(16)
        elseif dup then
            local t = "Déjà en " .. V.SLOTS[dup].dans
            UI.TextMid(t, fSide, right, cy, C.Text3, TEXT_ALIGN_RIGHT)
            right = right - UI.TextW(t, fSide) - S(16)
        else
            local fW = UI.Font(13, 400, { mono = true })
            local t = info.weight .. " kg"
            UI.TextMid(t, fW, right, cy, C.Text2, TEXT_ALIGN_RIGHT)
            right = right - UI.TextW(t, fW) - S(16)
        end

        local maxW = math.max(S(40), right - x)
        local lh = UI.LineH(fName)
        local desc = V.Tr(info.desc)
        local hasDesc = desc ~= ""
        local y = math.Round((h - lh - (hasDesc and (S(2) + UI.LineH(fDesc)) or 0)) / 2)
        UI.DrawFit(self, V.Tr(info.name), fName, x, y, maxW, off and C.Text3 or C.Text)
        if hasDesc then UI.DrawFit(self, desc, fDesc, x, y + lh + S(2), maxW, off and C.Text3 or C.Text2) end
        return true
    end

    return b
end

function V.OpenPicker(st, slot)
    local UI = Limule.UI
    local def = V.SLOTS[slot]
    if not def then return end
    if IsValid(V.Dlg) then V.Dlg:Remove() end
    V.Dlg = UI.OpenDialog({
        title = def.label,
        desc = V.Tr("Le poids compte pour ta vitesse."),
        width = 720,
        build = function(body, dlg)
            local list = st.lists[def.cat] or {}
            if st.sel[slot] then pickRow(body, dlg, st, slot, nil) end
            if #list == 0 then
                if not st.synced then
                    note(body, "Les kits ne sont pas arrivés. Referme et rouvre l'armurerie ; si ça continue, "
                        .. "reconnecte-toi et préviens un admin.", "warning", true)
                elseif not st.any then
                    note(body, "Aucune arme n'est prévue pour « " .. V.JobLabel(st.job) .. " ». "
                        .. "Préviens un admin si c'est une erreur.", "warning", true)
                else
                    note(body, "Ton poste n'a pas d'arme de ce type. Regarde les autres emplacements.", "package")
                end
                return
            end
            for _, class in ipairs(list) do pickRow(body, dlg, st, slot, class) end
        end,
    })
end

