-- oink.industries
-- lua source: addons/gms_escore2/lua/escore2/core/common/es2_sort_meta.lua
local convert_from_cfg = {
    ["sort_ascending"] = "ascending",
    ["sort_descending"] = "descending"
}

function escore2:SetSortFunc(fn)
    self.sort_fn = fn
    self:SortPanels()
end

function escore2:SortByCol(column_name)
    if not self.sorts[column_name] then
        column_name = "col_nickname"
    end

    if self.sort_column ~= column_name then
        self.sort_column = column_name
        self.sort_order = convert_from_cfg[self.addon:GetVar("default_sort_direction")[1]] or "ascending"
    else
        self.sort_order = (self.sort_order == "ascending") and "descending" or "ascending"
    end

    self:SetSortFunc(self.sorts[self.sort_column])
end

-- SUNSET PERF 22/12/2026 : demandes regroupées, une seule fois à l'image suivante
function escore2:QueueSort()
    if self.sort_queued then return end
    self.sort_queued = true
    timer.Simple(0, function()
        escore2.sort_queued = false
        if escore2:IsValid() then escore2:SortPanels() end
    end)
end

function escore2:QueueUpdate()
    if self.update_queued then return end
    self.update_queued = true
    timer.Simple(0, function()
        escore2.update_queued = false
        if escore2:IsValid() then escore2:Update() end
    end)
end

-- Distance entre la recherche et un pseudo, gardée tant que le texte cherché ne change pas
-- (avant : recalculée 2 fois à chaque comparaison du tri)
local dist_text, dist_cache
function escore2:SearchDistance(nick)
    if dist_text ~= self.search_text then
        dist_text, dist_cache = self.search_text, {}
    end
    local d = dist_cache[nick]
    if not d then
        d = esclib.text.distance(dist_text, nick)
        dist_cache[nick] = d
    end
    return d
end

function escore2:SortPanels()
    local player_base_panel = self.player_base_panel
    if not IsValid(player_base_panel) then return end

    -- SUNSET PERF 22/12/2026 : menu fermé (connexion d'un joueur...) : trié à la prochaine ouverture
    if not IsValid(self.bg) or not self.bg:IsVisible() then
        self.sort_dirty = true
        return
    end
    self.sort_dirty = false

    -- Lignes des joueurs partis (menu fermé, elles ne se retirent pas seules) : le tri échouerait
    local ply_child = player_base_panel.ply_child
    for i = #ply_child, 1, -1 do
        local pnl = ply_child[i]
        if not IsValid(pnl) or not IsValid(pnl:GetPlayer()) then table.remove(ply_child, i) end
    end

    local inverse = (self.sort_order ~= "ascending")
    local succ, err = pcall(function() 
        table.sort(player_base_panel.ply_child, function(a, b)
            a = a:GetPlayer()
            b = b:GetPlayer()
            return self.sort_fn(a, b, inverse)
        end)
    end)
    if err then
        print("[escoreboard2] Warning: sort function was bad. Error: "..(err or ""))
    end
    self:Update()
end

function escore2:InitSorts()
    escore2.sorts = {}

    self.sorts["col_nickname"] = function(ply1, ply2, inverse)
        if escore2.search_text ~= "" then
            --levenshtein distance
            local d1 = escore2:SearchDistance(ply1:Nick())
            local d2 = escore2:SearchDistance(ply2:Nick())
    
            if d1 ~= d2 then
                return d1 > d2
            end
        end

        if inverse then
            return ply1:Nick() > ply2:Nick()
        else
            return ply1:Nick() < ply2:Nick()
        end
    end

    local columns = self:GetAvailableColumns()
    for _, column_name in ipairs(columns) do
        local column = self:GetColumn(column_name)
        if column and isfunction(column.sort_func) then
            self.sorts[column_name] = column.sort_func
        end
    end

    self.default_sort = self.addon:GetVar("default_sort")[1] or "col_nickname"
    self.sort_column = nil
    self.sort_order = convert_from_cfg[self.addon:GetVar("default_sort_direction")[1]] or "ascending"
    self.sort_fn = nil

    self:SortByCol(self.default_sort)
    -- self:SetSortFunc(self.sorts[self.sort_column])

    -- self:SortByCol(self.sort_column)
end

function escore2:GetSortColumn()
    return self.sort_column
end


if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end
