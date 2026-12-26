-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_search.lua
--[[ Recherche dans une page (A0 de maquettes/limule_search1.html) : une barre sous le titre, le champ à gauche.
       local bar, field = UI.SearchBar(page, UI.T("search.prefs"))      -- avant UI.PageBody (Dock TOP)
       field.OnChange = function(_, q) UI.FilterSections(sections, q) end
     Ce qui ne correspond pas est masqué (sections vides comprises), la partie trouvée est surlignée.
     Recherche sans tenir compte des majuscules, accents compris (Limule.String.Lower). ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
local Str = Limule.String

-- Texte avec la partie qui correspond à q (en minuscules) sur un fond vert pâle ; draw.SimpleText sinon.
function UI.DrawMatch(text, font, x, y, col, q)
    local a, b = Str.FindPlain(text, q)
    if a then
        local x0 = x + UI.TextW(string.sub(text, 1, a - 1), font)
        local w = UI.TextW(string.sub(text, a, b), font)
        UI.Box(math.Round(x0) - S(1), y, math.Round(w) + S(2), UI.LineH(font), UI.Mix(UI.Colors.Surface1, UI.Colors.Accent, 0.24), nil, S(2))
    end
    draw.SimpleText(text, font, x, y, col)
end

-- Champ de recherche de la lib : loupe à gauche, nombre de résultats à droite (field.count, nil = rien).
function UI.SearchField(parent, placeholder)
    local field = vgui.Create("LimuleUIEntry", parent)
    field:SetPlaceholder(placeholder or UI.T("search.placeholder"))
    field.entry:DockMargin(S(32), 0, S(96), 0)
    field.PaintOver = function(s, w, h)
        UI.DrawIcon("magnifying-glass", S(16), h / 2, 16, UI.Colors.Text3)
        if s.count and s:GetValue() ~= "" then
            local txt = UI.Plural("search.results", s.count)
            draw.SimpleText(txt, UI.Font(12, 600), w - S(12), h / 2, UI.Colors.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    return field
end

-- Barre sous le titre d'une page (même place que dans l'éditeur de config). Renvoie la barre et le champ.
function UI.SearchBar(parent, placeholder)
    local bar = vgui.Create("Panel", parent)
    bar:Dock(TOP)
    -- 34 px de champ, de l'air au-dessus et surtout dessous (le titre de la première section suit).
    bar:SetTall(S(16 + 34 + 24))
    bar:DockPadding(S(32), S(16), S(28), S(24))
    local field = UI.SearchField(bar, placeholder)
    field:Dock(LEFT)
    field:SetWide(S(380))
    return bar, field
end

-- Lignes UI.Row sous un panneau (à toute profondeur), dans l'ordre.
function UI.RowsOf(pnl, out)
    out = out or {}
    for _, k in ipairs(pnl:GetChildren()) do
        if k.limuleRow then out[#out + 1] = k else UI.RowsOf(k, out) end
    end
    return out
end

--[[ Masque les lignes UI.Row qui ne contiennent pas q (titre ou description) et les sections devenues vides.
     sections : liste de panneaux (UI.Section). Renvoie le nombre de lignes visibles. ]]--
function UI.FilterSections(sections, q)
    q = Str.Lower(string.Trim(q or ""))
    local total = 0
    for _, sec in ipairs(sections) do
        local rows = UI.RowsOf(sec)
        local n = 0
        for _, row in ipairs(rows) do
            local show = q == "" or Str.FindPlain((row.title or "") .. "\n" .. (row.desc or ""), q) ~= nil
            row:SetVisible(show)
            row.query = q ~= "" and q or nil
            if show then n = n + 1 end
            row:GetParent():InvalidateLayout()
        end
        if IsValid(sec) then
            sec:SetVisible(q == "" or n > 0)
            sec:InvalidateLayout()
            if IsValid(sec:GetParent()) then sec:GetParent():InvalidateLayout() end
        end
        total = total + n
    end
    return total
end

