-- oink.industries
-- lua source: addons/ark_sam/lua/sam/command/arguments/dropdown.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2028 Arkaïa
-- Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────

if SAM_LOADED then return end

local sam, command = sam, sam.command

command.new_argument("dropdown")
    :OnExecute(function(arg, input, ply, _, result, i)
        -- LA LISTE D'OPTIONS NE SE VIDE PAS ICI.
        -- L'ancien test appelait table.Empty, qui VIDE la table au lieu de la
        -- tester : la liste cote serveur etait effacee au premier usage et la
        -- commande continuait sans argument quand elle n'en avait pas. Une liste
        -- vide reste acceptee : certaines ne sont remplies que cote client (liste
        -- des staff sanctionnes) et chaque commande revalide la valeur recue.
        if not istable(arg.options) then
            ply:sam_send_message("no data", {S = "dropdown", S_2 = input})
            return false
        end

        -- A sa place : un argument optionnel vide avant celui-ci decalait la valeur.
        result[i] = input
    end)
    :Menu(function(set_result, body, buttons, arg)
        local default = arg.hint or "select"

        local cbo = buttons:Add("SAM.ComboBox")
        cbo:SetValue(default)
		cbo:SetTall(25)

        function cbo:OnSelect(_, value)
            set_result(value)
            default = value
        end

        function cbo:DoClick()
            if self:IsMenuOpen() then
                return self:CloseMenu()
            end

            self:Clear()
            self:SetValue(default)

            if not arg.options then
                LocalPlayer():sam_send_message("dropdown has no options data")
                return
            end

            for k, v in pairs(arg.options) do
                self:AddChoice(v)
            end

            self:OpenMenu()
        end

        return cbo
    end)
:End()

