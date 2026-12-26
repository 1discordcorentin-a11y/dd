-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/panels/closet_ui/cl_btn_panel.lua
local PANEL = {}

-- Setup default properties of this panel
function PANEL:Init()
    self:DockMargin(0, LDT_Closetter.GetHeight(5), 0, LDT_Closetter.GetHeight(25))
    self:Dock(TOP)

	self:SetSpaceX( LDT_Closetter.GetWidth(5) )
	self:SetSpaceY( LDT_Closetter.GetHeight(5) )
end

-- LBDH : estActuel(k) (facultatif) dit si la case k est le choix porté en ce moment.
function PANEL:SetData(data, callback, verificationTable, estActuel)
    self.data = data
    self.callback = callback
    self.verificationTable = verificationTable
    self.estActuel = estActuel
    self:DrawBtns()
end

function PANEL:DrawBtns()
    self.btns = {}
    local parentWidth = LDT_Closetter.GetWidth(400)
    
    for k, v in pairs(self.data) do
        if self.verificationTable then
            if not LDT_Closetter.TableHasValue( self.verificationTable, k) then continue end
        end

        self.btns[k] = self:Add("DButton")
        self.btns[k]:SetSize(((parentWidth-LDT_Closetter.GetWidth(30))/4), LDT_Closetter.GetHeight(28))
        self.btns[k]:SetText("")
        self.btns[k].hovered = false
        self.btns[k].Paint = function(me, w, h)
            -- LBDH : case sombre ; dorée pour le choix porté, plus claire au survol
            local actuel = self.estActuel and self.estActuel(k)
            local color = LDT_Closetter.Config.Grey
            if actuel then
                color = me.hovered and LDT_Closetter.Config.BlueSecond or LDT_Closetter.Config.Blue
            elseif me.hovered then
                color = LDT_Closetter.Config.GreyHover
            end
            draw.RoundedBox(4, 0, 0, w, h, color)
            draw.SimpleText(k, actuel and "WorkSans30-Bold" or "WorkSans26", w * 0.5, h * 0.5, actuel and LDT_Closetter.Config.TexteSurAccent or LDT_Closetter.Config.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        self.btns[k].OnCursorEntered = function(me)
            me.hovered = true
        end
        self.btns[k].OnCursorExited = function(me)
            me.hovered = false
        end
        self.btns[k].DoClick = function()
            self.callback(k)
        end
    end
end

-- Change the defualt paint.
function PANEL:Paint(w, h)
end

vgui.Register("LDT_Closetter_Btn_Panel", PANEL, "DIconLayout")
