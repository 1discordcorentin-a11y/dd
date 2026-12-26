-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/sh_proprietes.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · menu contextuel (touche C, clic droit sur un objet)
    ---------------------------------------------------------------------------
    Réservé aux admins. Partagé : le client décide d'afficher l'entrée, le
    serveur revérifie tout avant d'agir (properties.CanBeTargeted + Filter).
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge

local CLASSES = {
    ent_lbdh_chaire   = true,
    ent_lbdh_cierge   = true,
    ent_lbdh_cloche   = true,
    ent_lbdh_registre = true,
    ent_lbdh_tombe    = true,
}

local function cible(ent, ply)
    return IsValid(ent) and CLASSES[ent:GetClass()] and L.EstAdmin(ply)
end

properties.Add("lbdh_clerge_fixer", {
    MenuLabel = "Paroisse : fixer ici (revient au redémarrage)",
    Order = 1650,
    MenuIcon = "icon16/lock.png",

    Filter = function(self, ent, ply)
        return cible(ent, ply) and not ent:GetNW2Bool("lbdh_fixe", false)
    end,

    Action = function(self, ent)
        self:MsgStart()
            net.WriteEntity(ent)
        self:MsgEnd()
    end,

    Receive = function(self, len, ply)
        local ent = net.ReadEntity()
        if not properties.CanBeTargeted(ent, ply) then return end
        if not self:Filter(ent, ply) then return end

        L.Persist.Fixer(ent, true)
        L.Notifier(ply, "Objet fixé : il reviendra à chaque démarrage de la carte.")
    end,
})

properties.Add("lbdh_clerge_liberer", {
    MenuLabel = "Paroisse : ne plus sauvegarder",
    Order = 1651,
    MenuIcon = "icon16/lock_open.png",

    Filter = function(self, ent, ply)
        return cible(ent, ply) and ent:GetNW2Bool("lbdh_fixe", false)
    end,

    Action = function(self, ent)
        self:MsgStart()
            net.WriteEntity(ent)
        self:MsgEnd()
    end,

    Receive = function(self, len, ply)
        local ent = net.ReadEntity()
        if not properties.CanBeTargeted(ent, ply) then return end
        if not self:Filter(ent, ply) then return end

        L.Persist.Fixer(ent, false)
        L.Notifier(ply, "Objet libéré : il disparaîtra au prochain redémarrage.")
    end,
})

