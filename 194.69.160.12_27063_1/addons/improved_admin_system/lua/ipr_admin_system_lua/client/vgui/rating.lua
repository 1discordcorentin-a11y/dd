-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/rating.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

if not Improved_Admin_System.Rating then 
    return 
end

local ipr_Rating = false

local function ipr_RatingFunc()
     if IsValid(ipr_Rating) then 
        return 
     end

     ipr_Rating = vgui.Create("DFrame")
     local ipr_DText = vgui.Create("DTextEntry", ipr_Rating)
     local ipr_Close = vgui.Create("DImageButton", ipr_Rating)
     local ipr_SendRating = vgui.Create("DButton", ipr_Rating) 
     
     ipr_Rating:SetTitle("")
     ipr_Rating:ShowCloseButton(false)
     ipr_Rating:SetSize(250, 180)
     ipr_Rating:AlphaTo(5, 0, 0)
     ipr_Rating:AlphaTo(255, 2, 0)
     ipr_Rating:Center()
     ipr_Rating:MakePopup()

     local ipr_CacheButton = {}
     ipr_CacheButton["Rating"] = "-"
     
     ipr_Rating.Paint = function(self, w, h)
         Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 150), 8)        
         draw.RoundedBox(6, 0, 0, w, 26, Color(52, 73, 94))

         draw.DrawText(Improved_Admin_System:ReturnLang("rating_supportft") ,"Admin_Sys_Font_T1",w / 2, 5, color_white, TEXT_ALIGN_CENTER)
         draw.DrawText(Improved_Admin_System:ReturnLang("rating_supportrate") ,"Admin_Sys_Font_T1",w / 2, 30, color_white, TEXT_ALIGN_CENTER)
         draw.DrawText(Improved_Admin_System:ReturnLang("rating_supportchx") ..ipr_CacheButton["Rating"].. "/5", "Admin_Sys_Font_T1", w / 2, 117, color_white, TEXT_ALIGN_CENTER)
     end
 
     ipr_DText:SetPos(15, 83)
     ipr_DText:SetSize(225, 27)

     local ipr_TextRating = Improved_Admin_System:ReturnLang("rating_supportcom")
     ipr_DText:SetFont("Admin_Sys_Font_T1")
     ipr_DText:SetText(ipr_TextRating)
     ipr_DText:SetTextColor(Color(95, 95, 95))
     ipr_DText:SetDrawLanguageID(false)
 
     ipr_DText.Paint = function(self, w, h)
         draw.RoundedBox(3, 0, 0, w, h, Color(255, 255, 255, 100))
         draw.RoundedBox(2, 1, 1, w - 2, h - 2, Color(52, 73, 94))
 
         self:DrawTextEntryText(color_white, Color(255, 255, 0, 77), color_white)
     end
     ipr_DText.OnMousePressed = function(self, key)
         return (key == MOUSE_RIGHT)
     end
     ipr_DText.OnGetFocus = function(self)
         local ipr_Text = self:GetText()
         if (ipr_Text ~= ipr_TextRating) then
             return
         end
 
         self:SetTextColor(Color(5, 5, 5))
         self:SetText("")
     end
     
     local ipr_MaxChar = Improved_Admin_System.RatingMaxChar
     ipr_DText.OnTextChanged = function(self)
         local ipr_Text = self:GetText()
         local ipr_Len = string.len(ipr_Text)
 
         if (ipr_Len < ipr_MaxChar) then
             self.StartText = ipr_Text
             return
         end
         self:SetText(self.StartText)
         self:SetValue(self.StartText)
     end
 
     ipr_Close:SetPos(230, 5)
     ipr_Close:SetSize(17, 17)
     ipr_Close:SetImage("icon16/cross.png")
     ipr_Close.Paint = nil
     
     ipr_Close.DoClick = function()
        if not IsValid(ipr_Rating) then
            return
        end
        
        ipr_Rating:Remove()
     end

     local ipr_DefaultStars = 3
     ipr_CacheButton["Stars"] = {}

     for i = 1, 5 do
         local ipr_Stars = vgui.Create("DImageButton", ipr_Rating)
         
         ipr_Stars:SetSize(17, 17)
         ipr_Stars:SetPos(35 * (i - 1) + 45, 55)
         ipr_Stars:SetImage("icon16/star.png")
         ipr_Stars:SetTooltip(i.. "/5")
         
         function ipr_Stars:Paint(w, h) 
            if not self:IsHovered() then 
                return 
            end

            local ipr_Count = #ipr_CacheButton["Stars"]
            for c = 1, ipr_Count do
                local ipr_Stars = ipr_CacheButton["Stars"][c]
                if not IsValid(ipr_Stars) then
                    continue 
                end

                ipr_Stars:SetAlpha((c <= i) and 255 or 35)
            end
         end
         ipr_Stars.DoClick = function()
             ipr_CacheButton["Rating"] = i
         end
         if (i > ipr_DefaultStars) then
            ipr_Stars:SetAlpha(35)
         end

         ipr_CacheButton["Stars"][i] = ipr_Stars
     end

     ipr_SendRating:SetPos(75, 145)
     ipr_SendRating:SetSize(105, 22)
     ipr_SendRating:SetText("")
     ipr_SendRating:SetIcon("icon16/tick.png")

     function ipr_SendRating:Paint(w, h)
        draw.RoundedBox(3, 0, 0, w, h, Color(52, 73, 94))

        local ipr_Hovered = self:IsHovered()
        if (ipr_Hovered) then
            draw.RoundedBox(6, 2, 0, w, 1, Color(41, 185, 60))
        end

        draw.DrawText(Improved_Admin_System:ReturnLang("validate"), "Admin_Sys_Font_T1", w / 2 + 5, 2, color_white, TEXT_ALIGN_CENTER)
     end
     ipr_SendRating.DoClick = function()
        if not IsValid(ipr_Rating) then
            return
        end
        local ipr_Text = ipr_DText:GetText()
        if (ipr_Text == ipr_TextRating) or (#ipr_Text <= 1) then
            LocalPlayer():ChatPrint("Veuillez ajouter un commentaire pour valider votre avis support !")
            return
        end
        if not ipr_CacheButton["Rating"] or (ipr_CacheButton["Rating"] == "-") then
            LocalPlayer():ChatPrint("Veuillez indiquer une note pour valider votre avis support !")
            return
        end
         
        net.Start("admin_sys:vguimanage")
        net.WriteFloat(ipr_CacheButton["Rating"])
        net.WriteString(ipr_Text)
        net.SendToServer()

        LocalPlayer():ChatPrint("Merci pour votre avis support !")
        ipr_Rating:Remove()
     end
end

Improved_Admin_System:AddVGui(4, ipr_RatingFunc)
