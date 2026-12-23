-- oink.industries
-- lua source: lua/scp_2521/notes/sh_notes.lua
-- Notes : définitions partagées (messages réseau, clés d'erreur, accès à la configuration d'une note).
SCP_2521 = SCP_2521 or {}
SCP_2521.Notes = SCP_2521.Notes or {}

SCP_2521.Notes.NET_OPEN = "scp_2521_notes_open"     -- serveur → client : contenu d'une note à afficher
SCP_2521.Notes.NET_APPEND = "scp_2521_notes_append" -- client → serveur : texte à ajouter à une note
SCP_2521.Notes.NET_ERROR = "scp_2521_notes_error"   -- serveur → client : clé de traduction d'un refus

SCP_2521.Notes.ERROR_EMPTY = "scp_2521.notes.error.empty"
SCP_2521.Notes.ERROR_TOO_LONG = "scp_2521.notes.error.too_long"
SCP_2521.Notes.ERROR_TOO_MANY_LINES = "scp_2521.notes.error.too_many_lines"
SCP_2521.Notes.ERROR_INVALID = "scp_2521.notes.error.invalid"
SCP_2521.Notes.ERROR_FULL = "scp_2521.notes.error.full"
SCP_2521.Notes.ERROR_TOO_FAR = "scp_2521.notes.error.too_far"
SCP_2521.Notes.ERROR_TOO_FAST = "scp_2521.notes.error.too_fast"
SCP_2521.Notes.ERROR_UNAVAILABLE = "scp_2521.notes.error.unavailable"

--- Retourne la configuration du type d'une note (feuille ou livre).
-- @param ent Entity : entité à tester
-- @return table|nil : configuration du type (SCP_2521.Config.Notes.Kinds), ou nil si ce n'est pas une note valide
function SCP_2521.Notes.GetKindConfig(ent)
    if not IsValid(ent) or not isstring(ent.NoteKind) then return nil end

    return SCP_2521.Config.Notes.Kinds[ent.NoteKind]
end

--- Indique si une entité est une note de l'addon (feuille ou livre).
-- @param ent Entity : entité à tester
-- @return boolean : true si c'est une note valide
function SCP_2521.Notes.IsNote(ent)
    return SCP_2521.Notes.GetKindConfig(ent) ~= nil
end

