-- oink.industries
-- lua source: lua/entities/scp_2521_note/shared.lua
-- Note (feuille de papier) : entité sur laquelle n'importe quel joueur peut écrire.
-- Le contenu ne peut qu'être complété, jamais effacé. La logique est dans SCP_2521.Notes (sv_notes.lua).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "#scp_2521.entity.scp_2521_note.name"
ENT.Author = "SCP-2521"
ENT.Category = "SCP"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.NoteKind = "note" -- clé dans SCP_2521.Config.Notes.Kinds

