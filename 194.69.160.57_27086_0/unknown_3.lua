-- oink.industries
-- lua source: StevenTechno's Buildings 1.0
return (function(m)
    local r = m:gsub("models/buildingspack/",""):gsub("%W.+$","")
    if  (r:find("emptylots")) then r = "empty_lots"
    elseif(r:find("roadsdw")) then r = r:gsub("roadsdw","double_")
    elseif(r:find("roadsw" )) then r = r:gsub("roadsw" ,"single_") end; return r; end)
