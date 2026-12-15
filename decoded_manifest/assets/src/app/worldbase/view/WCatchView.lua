--悬赏令
WCatchView = class("WCatchView")

WCatchView.TP = {}
WCatchView.TP.UNDO  = 0 --功勋未解锁  
WCatchView.TP.DOLT  = 1 --需要完成上一步  
WCatchView.TP.DOING = 2 --抓捕中  
WCatchView.TP.DONE  = 3 --抓获

function WCatchView:ctor() 
    self.btnlist = {}
    self.rtview = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_catch_token.layout", true)
    self.rtview:Hide()

    -- 1.left
    self.plleft   = wolf.UnitUIMgr:GetUINode(self.rtview, "rootview/plleft")
    for i=1,5 do
        self.btnlist[i] = wolf.UnitUIMgr:GetUINode(self.plleft, "panel_bg/btntask"..i)
        wolf.UnitUIMgr:GetUINode(self.btnlist[i], "undo"):Hide()
        wolf.UnitUIMgr:GetUINode(self.btnlist[i], "doing"):Hide()
        wolf.UnitUIMgr:GetUINode(self.btnlist[i], "done"):Hide()
    end

    -- 2.right
    self.plhv   = wolf.UnitUIMgr:GetUINode(self.rtview, "rootview/plright/plhv")
    self.plno   = wolf.UnitUIMgr:GetUINode(self.rtview, "rootview/plright/plno")
    self.pldone = wolf.UnitUIMgr:GetUINode(self.rtview, "rootview/plright/pldone")

    self.lbpg   = wolf.UnitUIMgr:GetUINode(self.plhv,   "lbpg")
    self.ivpg   = wolf.UnitUIMgr:GetUINode(self.plhv,   "ivpg")
    self.lbpg:Hide()
    self.ivpg:Hide()

    self.lbtask = wolf.UnitUIMgr:GetUINode(self.plhv, "lbtitle2")
    self.lbtime = wolf.UnitUIMgr:GetUINode(self.plhv, "lbbackkey")

    self.ivfm1  = wolf.UnitUIMgr:GetUINode(self.plhv, "ivframe1")
    self.ivfm2  = wolf.UnitUIMgr:GetUINode(self.plhv, "ivframe2")
    self.dlbtn1 = wolf.UnitUIMgr:GetUINode(self.ivfm1, "btn")
    self.dlbtn2 = wolf.UnitUIMgr:GetUINode(self.ivfm2, "btn")

    --3返回
    wolf.UnitUIMgr:GetUINode(self.rtview, "ltbtn/close"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,PageMgr.Back)
end

function WCatchView:Free() 
    if self.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
    end
    if self.rtview then
        self.rtview:Hide()
        wolf.UnitUIMgr:GetInstance():RemoveUI(self.rtview)
        self.rtview = nil
    end
end

function WCatchView:UpdateData(data) 
    

    self.rtview:Show()
    local done = true
    --1.左侧栏
    for i=1,5 do
        local item = data.wants[i]
        if item.state == WCatchView.TP.UNDO then
            wolf.UnitUIMgr:GetUINode(self.btnlist[i], "undo"):Show()
            local msg = string.format(Utils.GetString("world_catch_hint10"), item.honor)
            wolf.UnitUIMgr:GetUINode(self.btnlist[i], "undo/lbcfg"):SetTextStr(msg)
        elseif item.state == WCatchView.TP.DOLT then
            wolf.UnitUIMgr:GetUINode(self.btnlist[i], "undo"):Show()
            wolf.UnitUIMgr:GetUINode(self.btnlist[i], "undo/lbcfg"):SetTextStr(Utils.GetString("world_catch_hint16"))
        elseif item.state == WCatchView.TP.DOING then
            wolf.UnitUIMgr:GetUINode(self.btnlist[i], "doing"):Show()
        elseif item.state == WCatchView.TP.DONE then
            wolf.UnitUIMgr:GetUINode(self.btnlist[i], "done"):Show()
            local ivicon = wolf.UnitUIMgr:GetUINode(self.btnlist[i], "done/ivpic")
            ivicon:SetImageInfo(item.pic)
        end
        self.btnlist[i]:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
            if item.state == WCatchView.TP.UNDO or item.state == WCatchView.TP.DOLT then
                if tonumber(ValueModify.GetValue(ValueModify.type.honor)) < tonumber(item.honor) then
                    MessageInfo.ShowMsgError("world_catch_hint17")
                else
                    MessageInfo.ShowMsgError("world_catch_hint16")
                end
            end
        end)
        if item.state ~= WCatchView.TP.DONE then
            done = false
        end
    end

    self.plno:SetVisible(false)
    self.plhv:SetVisible(false)
    self.pldone:SetVisible(false)

    if data.currentWant then
        self.plhv:SetVisible(true)
    else
        if done then
            self.pldone:SetVisible(true)
            return 
        else
            self.plno:SetVisible(true)
        end
    end

    if data.currentWant then
        self.lbpg:SetTextStr(data.currentWant.wantId.."/5")

        --2.倒计时
        local backtime = data.currentWant.escapeMsCd
        local isback   = backtime and backtime > 0
        self.lbpg:SetVisible(isback)
        self.ivpg:SetVisible(isback)
        if isback then  
            self.timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
                backtime = backtime - 1000
                if backtime > 0 then
                    self.lbtime:SetTextStr(Utils.Time2MS(backtime/1000))
                else
                    wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
                    self.timer = nil
                end
            end, 1, false)
        end

        --3.奖励
        local uirwd1 = wolf.UnitUIMgr:GetUINode(self.plhv, "rwd1/item/common_item")
        local uirwd2 = wolf.UnitUIMgr:GetUINode(self.plhv, "rwd2/item/common_item")

        local dtrwd1 = data.currentWant.rewards[1]
        local dtrwd2 = data.currentWant.rewards[2]
        uirwd1:SetVisible(dtrwd1 ~= nil)
        uirwd2:SetVisible(dtrwd2 ~= nil)

        if dtrwd1 then
            UIicon.SetItem(uirwd1, UIicon.WorldCatchRwd(dtrwd1))
        end
        if dtrwd2 then
            UIicon.SetItem(uirwd2, UIicon.WorldCatchRwd(dtrwd2))
        end

        --4.囚犯
        local function ToWorld(cityid)
            if PageMgr.IsInWorldScene() then
                if PageMgr.GetMgrCell("WCatchMgr") == 2 then
                    WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
                    PageMgr.CloseMgr()
                else
                    PageMgr.BackToMgr("WorldMgr")
                    WViewMgr.MoveTo(WRoadMgr.GetCityPos(cityid))
                end
            else
                WorldMgr.JumpToCity(cityid)
            end
        end

        local item1 = data.currentWant.criminals[1]
        if item1 then
            local itemdata = WCatchMgr.GetWantedCfg(tostring(item1.criminalId))
            local wcity = WCityMgr.GetCityById(item1.areaId)
            local cname = wcity and wcity.data.name or ""
            itemdata.desc = string.format(Utils.GetString(itemdata.intro),cname)

            wolf.UnitUIMgr:GetUINode(self.ivfm1, "btn/heropic"):SetImageInfo(itemdata.pic)
            wolf.UnitUIMgr:GetUINode(self.ivfm1, "heroname"):SetTextStr(itemdata.name)
            wolf.UnitUIMgr:GetUINode(self.ivfm1, "lbdesc"):SetTextStr(itemdata.desc)
            wolf.UnitUIMgr:GetUINode(self.ivfm1, "btnloc"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
                ToWorld(item1.areaId)
            end)
            self.dlbtn1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
               self:ShowDetail(itemdata)
            end)
        end

        local item2 = data.currentWant.criminals[2]
        if item2 then
            local itemdata = WCatchMgr.GetWantedCfg(tostring(item2.criminalId))
            local wcity = WCityMgr.GetCityById(item2.areaId)
            local cname = wcity and wcity.data.name or ""
            itemdata.desc = string.format(Utils.GetString(itemdata.intro),cname)

            wolf.UnitUIMgr:GetUINode(self.ivfm2, "btn/heropic"):SetImageInfo(itemdata.pic)
            wolf.UnitUIMgr:GetUINode(self.ivfm2, "heroname"):SetTextStr(itemdata.name)
            wolf.UnitUIMgr:GetUINode(self.ivfm2, "lbdesc"):SetTextStr(itemdata.desc)
            wolf.UnitUIMgr:GetUINode(self.ivfm2, "btnloc"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
                ToWorld(item2.areaId)
            end)
             self.dlbtn2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
                self:ShowDetail(itemdata)
            end)
        end
    end
end

function WCatchView:ShowDetail(item)
    PageMgr.OpenView("src.app.world.viewbase.WXSLView", Common.Pack(item,WTag.XSL_DO,function()  end))
end