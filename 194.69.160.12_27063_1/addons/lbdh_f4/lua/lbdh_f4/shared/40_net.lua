-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/shared/40_net.lua
--[[ Messages réseau, typés : la lib vérifie le sens, la cadence et la taille AVANT de lire, et met dehors un client
     qui insiste. Plus aucune table lue telle quelle depuis un client (l'ancien menu lisait deux net.ReadTable).

       lbdh_f4.join         client → serveur  numéro du poste (16 bits) ; 2 par seconde au plus, 8 octets
       lbdh_f4.catalog_ask  client → serveur  rien ; le serveur répond au plus une fois toutes les 15 s
       lbdh_f4.catalog      serveur → client  catalogue des jobs, JSON compressé, 60 Ko au plus ]]--

local A = Limule.GetAddon("lbdh_f4")

A.Net.Message("join", { dir = "toServer", rate = 2, maxBytes = 8, public = true, schema = { team = "u16" } })
A.Net.Message("catalog_ask", { dir = "toServer", rate = 2, maxBytes = 4, public = true })
A.Net.Message("catalog", { dir = "toClient" })

