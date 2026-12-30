-- oink.industries
-- lua source: addons/ark_maladie/lua/entities/ent_ark_bonbonne_gaz/cl_init.lua
include("shared.lua")

-- Le registre du gaz suit la vie de l'entite : aucun hook global n'attend une
-- bonbonne tant qu'il n'y en a pas.
function ENT:Initialize()
    ARK_MALADIE.GazAjouter(self)
end

function ENT:OnRemove(miseAJourComplete)
    -- Une mise a jour complete ne detruit pas l'entite, et elle ne repassera pas
    -- par Initialize : l'oublier ici la ferait disparaitre du registre.
    if miseAJourComplete then return end
    ARK_MALADIE.GazRetirer(self)
end

function ENT:Draw()
    self:DrawModel()
end

