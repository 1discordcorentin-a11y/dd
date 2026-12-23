-- oink.industries
-- lua source: addons/kvn_mairie/lua/entities/kvn_mairie_guichet/shared.lua



ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Guichet de la banque"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = true
ENT.Model = KvnMairie and KvnMairie.Modeles and KvnMairie.Modeles.Guichet or "models/breen.mdl"

