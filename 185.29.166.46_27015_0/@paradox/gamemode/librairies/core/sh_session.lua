-- oink.industries
-- lua source: @paradox/gamemode/librairies/core/sh_session.lua





Paradox.Session = {}
Paradox._internalState.Session = Paradox._internalState.Session or {}




function Paradox.Session.Get(name)
return Paradox._internalState.Session[name]
end





function Paradox.Session.Set(name, value)
Paradox._internalState.Session[name] = value
end
