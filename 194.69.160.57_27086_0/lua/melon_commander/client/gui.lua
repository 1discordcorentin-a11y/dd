-- oink.industries
-- lua source: lua/melon_commander/client/gui.lua
MelonCommander.GUI = {
  Identifiers = {
    GameplayPanel = MelonCommander.Utility.String.Decorate("gameplay_panel"),
    MatchSetupPanel = MelonCommander.Utility.String.Decorate("match_setup_panel"),
    ChangePreferencesPanel = MelonCommander.Utility.String.Decorate("change_preferences_panel")
  }
}

function MelonCommander.PopupFrame(frame)
  frame:Center()
  frame:SetVisible(true)
  frame:SetDraggable(true)
  frame:ShowCloseButton(false)
  frame:MakePopup()
end
