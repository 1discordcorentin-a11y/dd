-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/example/sh_module.lua
--[[ Manifeste du module "example" — métadonnées uniquement.
     Copie ce dossier pour créer ton propre module. Supprimable en prod. ]]

MODULE.Name = "Module Exemple"
MODULE.Author = "Limule"
MODULE.Version = "1.0.0"
MODULE.Description = "Squelette de module : structure de base à copier."

-- MODULE.Dependencies = { "autre_module" }  -- chargé après ces modules
-- MODULE.Enabled = false                    -- désactive ce module

function MODULE:OnLoaded()
    if LimuleLib.Debug.On("modules") then
        print("[LimuleLib] Module '" .. self.ID .. "' chargé (" .. self.Name .. " v" .. self.Version .. ")")
    end
end

