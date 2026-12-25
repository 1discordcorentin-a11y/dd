-- oink.industries
-- lua source: Portal 2 Walkway UG
return (function(m)
    local g = m:gsub("models/props_underground/", "") return g:match("%w+") end)
