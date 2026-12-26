-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/sh_voix.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · voix du prêtre (partagé)
    ---------------------------------------------------------------------------
    Répliques enregistrées, livrées dans le pack Workshop Military Stuff 1 :
      sound/lbdh_clerge/voix/<sec|eglise>/<id>.ogg
    L'index (sh_voix_index.lua, généré) donne la durée de chaque réplique et
    ses variantes : 1 = sèche (terrain), 2 = église, 3 = les deux.

    Identifiants :
      sacr/benir_te · sacr/benir_vos · sacr/signe · sacr/onction
      priere/<id>/<fr|la>/<ligne>
      messe/<formulaire>/<étape>
      bible/<livre>/<chapitre>/<verset>
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge

L.VoixIndex = L.VoixIndex or {}

local BITS = { sec = 1, eglise = 2 }

-- Durée (s) de la réplique `id`, nil si elle n'existe pas.
function L.VoixDuree(id)
    local e = id and L.VoixIndex[id]
    return e and e[1] or nil
end

-- Variante jouable pour `id` au lieu voulu (repli sur l'autre variante).
function L.VoixVariante(id, lieu)
    local e = id and L.VoixIndex[id]
    if not e then return nil end
    local voulu = BITS[lieu] or 1
    if bit.band(e[2], voulu) ~= 0 then return lieu end
    return bit.band(e[2], 1) ~= 0 and "sec" or "eglise"
end

function L.VoixBible(livre, chapitre, verset)
    return "bible/" .. livre .. "/" .. chapitre .. "/" .. verset
end

