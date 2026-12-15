--活动广告的内容
local UIActiveView = class("UIActiveVIew")
local path = "Data/Art/Layout/ui_active.layout"

function UIActiveView:ctor()
end

function UIActiveView:Start(data,closeback)
    self.isover  = false

    self.mylyt  = wolf.UnitUIMgr:GetInstance():GetUI(path)
    self.uiview = wolf.UnitUIMgr:GetUINode(self.mylyt, "rootview") 
    self.rtview = wolf.UnitUIMgr:GetUINode(self.mylyt, "rootview/root") 
    self.ivpic  = wolf.UnitUIMgr:GetUINode(self.rtview, "picpn/ivpic") 
    self.tgbtn  = wolf.UnitUIMgr:GetUINode(self.rtview, "togbtn")
    self.lbload = wolf.UnitUIMgr:GetUINode(self.rtview, "loading")
    self.clbtn  = wolf.UnitUIMgr:GetUINode(self.rtview, "closebtn")
    self.bkbtn  = wolf.UnitUIMgr:GetUINode(self.mylyt, "screen/clickbtn")
    self.lbload:SetTextStr(string.format(Utils.GetString("dialog_loading"),data.idx,data.sum))

    local pic = wolf.Utility:GetUserSaveDirectory() .. "active_pic"..data.vid..".png"
    wolf.Downloader:ThreadReadUrlToFile(data.pic, pic, function() 
        if self.isover == false then
            self.ivpic:SetImage(pic)
        end
    end)

    self.clbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if closeback then 
            self.uiview:Hide()
            closeback() 
        end
    end)

    self.bkbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if closeback then 
            self.uiview:Hide()
            closeback() 
        end
    end)

    self.tgbtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function() 
        UIActiveMgr.SetCheck(false)
    end)

    self.tgbtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function() 
        UIActiveMgr.SetCheck(true)
    end)
    self.tgbtn:SetStatus(UIActiveMgr.GetCheck() == true and 1 or 0)
    self.uiview:Show()
end

function UIActiveView:Over()
    self.isover = true
    wolf.UnitUIMgr:GetInstance():RemoveUI(path)
end

return UIActiveView