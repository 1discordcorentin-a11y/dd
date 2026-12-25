-- oink.industries
-- lua source: PHX Tubes Plastic
return (function(m)
    local g = m:gsub("models/hunter/",""):gsub("/","_")
    local r = g:match(".-_"):sub(1, -2); return r end)
