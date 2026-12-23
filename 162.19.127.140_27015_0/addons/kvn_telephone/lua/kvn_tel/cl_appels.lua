-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/cl_appels.lua










local T = KvnTel
local OP = T.OP or {}
local E = T.Etat or {}

local function envoyer(op, tbl) if T.Envoyer and op then T.Envoyer(op, tbl or {}) end end


E.silence = cookie.GetNumber("kvn_tel_silence", 0) == 1



local A = T.ActionsClient or {}
T.ActionsClient = A

A.appel_lancer = function(d)

    local a = d.a
    if type(a) ~= "string" and type(a) ~= "number" then return end
    envoyer(OP.APPEL_LANCER, { a = string.sub(tostring(a), 1, 20) })
end
A.appel_repondre = function(d) envoyer(OP.APPEL_REPONDRE, { accepte = d.accepte == true }) end
A.appel_raccrocher = function() envoyer(OP.APPEL_RACCROCHER) end
A.appel_journal = function() envoyer(OP.APPEL_JOURNAL) end
A.appel_silence = function(d)
    E.silence = d.actif == true
    cookie.Set("kvn_tel_silence", E.silence and 1 or 0)
end


local function recevoir(op, f) if op then T.Recevoir[op] = f end end


recevoir(OP.APPEL, function(t)
    local vivant = t.etat == "sonne" or t.etat == "cours"
    local nouveau = vivant and t.id ~= nil and t.id ~= E.appelId
    E.appelId = vivant and t.id or nil
    if T.VersPageSeul then T.VersPageSeul("appel", t) end

    if nouveau and t.etat == "sonne" and t.sens == "entrant" and not (E.leve and (E.t or 0) >= 1) and T.Bandeau then
        T.Bandeau("telephone", tostring(t.nom or "Appel"), "Appel entrant. Lève ton téléphone pour répondre.")
    end
end)

recevoir(OP.APPELS, function(t)
    if T.VersPageSeul then T.VersPageSeul("appels", t) end
end)


hook.Add("KvnTel_PagePrete", "KvnTel_Appels", function()
    if T.VersPage then T.VersPage("appel_silence", E.silence == true) end
    envoyer(OP.APPEL_JOURNAL)
end)

