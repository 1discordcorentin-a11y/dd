-- oink.industries
-- lua source: G Scale Track Pack
return (function(m)
      local g = m:gsub("models/gscale/","")
      local r = g:match(".-/"):sub(1, -2)
      if    (r == "j") then r = "j switcher"
      elseif(r == "s") then r = "s switcher"
      elseif(r == "c0512") then r = "curve 512"
      elseif(r == "ibeam") then r = "iron beam"
      elseif(r == "ramp313") then r = "ramp 313" end; return r; end)
