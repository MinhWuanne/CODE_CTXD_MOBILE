local WJjbhView = class("WJjbhView")
local path = "Data/Art/Layout/world_season.layout"

local piclist = {
    [1] = "zhuangyuan",
    [2] = "shiji",
    [3] = "yinzhai",
    [4] = "gongdian",
}


function WJjbhView:Over()
    self:_FreeNode()
end

function WJjbhView:Start()
    self.ischeck = WJjbhMgr.IsShow() == false
    self.ltcheck = self.ischeck
    self.cursor  = WJjbhMgr.GetSeason()

    self.mylyt  = wolf.UnitUIMgr:GetInstance():GetUI(path)
    self.uiview = wolf.UnitUIMgr:GetUINode(self.mylyt, "rootview") 
    self.rtview = wolf.UnitUIMgr:GetUINode(self.mylyt, "rootview/root") 
    self.bkbtn  = wolf.UnitUIMgr:GetUINode(self.mylyt, "screen/clickbtn")

    self.tgbtn  = wolf.UnitUIMgr:GetUINode(self.rtview, "togbtn")
    self.clbtn  = wolf.UnitUIMgr:GetUINode(self.rtview, "closebtn")

    self.lfbtn  = wolf.UnitUIMgr:GetUINode(self.rtview, "ltpnl/lfbtn")
    self.rtbtn  = wolf.UnitUIMgr:GetUINode(self.rtview, "rtpnl/rtbtn")

    self.lbmsg1 = wolf.UnitUIMgr:GetUINode(self.rtview, "ivmsgbg/lbmsg1")
    self.lbmsg2 = wolf.UnitUIMgr:GetUINode(self.rtview, "ivmsgbg/lbmsg2")
    self.lbmsg3 = wolf.UnitUIMgr:GetUINode(self.rtview, "title")

    self.ivpic  = wolf.UnitUIMgr:GetUINode(self.rtview, "clip/ivpic")


    local function RefreshUI()
        print('self.cursor..'..self.cursor)
        if self.cursor < 1 then
            self.cursor = 4
        end

        if self.cursor > 4 then
            self.cursor = 1
        end

        self.lfbtn:SetVisible(self.cursor ~= 1)
        self.rtbtn:SetVisible(self.cursor ~= 4)

        self.ivpic:SetImageInfo(piclist[self.cursor])

        local msg = Utils.GetString("world_season_"..self.cursor)
        self.lbmsg3:SetTextStr(msg)
        self.lbmsg1:SetTextStr(string.format(Utils.GetString("world_season_rule_0"),msg))
        self.lbmsg2:SetTextStr("world_season_rule_"..self.cursor)
    end
    
    self.lfbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.cursor = self.cursor - 1
        RefreshUI()
    end)

    self.rtbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self.cursor = self.cursor + 1
        RefreshUI()
    end)

    self.clbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:SendCheck(PageMgr.CloseView)
    end)

    self.bkbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:SendCheck(PageMgr.CloseView)
    end)

    self.tgbtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function() 
        self.ischeck = false
    end)

    self.tgbtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function() 
        self.ischeck = true
    end)

    self.tgbtn:SetStatus(self.ischeck == true and 1 or 0)
    self.uiview:Show()

    RefreshUI()
end

function WJjbhView:_FreeNode()
    if self.mylyt ~= nil then
        self.cursor  = 1
        self.ischeck = false
        self.ltcheck = false
        wolf.UnitUIMgr:GetInstance():RemoveUI(self.mylyt)
        self.mylyt = nil
    end
end

function WJjbhView:SendCheck(callback)
    self.uiview:Hide()
    if self.ltcheck ~= self.ischeck then
        Network.Send_A("season@clickPic",{hasClicked = self.ischeck}, function (eventData)
            WJjbhMgr.SetShow(self.ischeck == false)
            if callback then callback() end
        end)
    else
        if callback then callback() end
    end
end

return WJjbhView



