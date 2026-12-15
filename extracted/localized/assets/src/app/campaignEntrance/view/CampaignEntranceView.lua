local CampaignEntranceView = class("CampaignEntranceView")

function CampaignEntranceView:ctor( )
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/campaign_entrance.layout",true)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_campaign_entrance")
	-- local box = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_box/box_campaign")
	-- box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
 --        self:ShowCampaignItem(event)
 --    end) 

    local page = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_page/page_campaign")
    page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active,function ( evt )
        self:Avtivety(evt)
    end)
    page:AddEventLua(Evt.Evt_Core_UI_Box_Page_UnActive,function ( evt )
        self:UnAvtivety(evt)
    end)

    page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show,function ( evt )
        self:ShowPage(evt)
    end)
    page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Hide,function ( evt )
        self:HidePage(evt)
    end)
    local panel_left_btn = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_left_btn")
    local left = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_left_btn/btn")
    local img_red = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_left_btn/img_red")
    img_red:Hide()
    local panel_right_btn = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_right_btn")
    local right = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_right_btn/btn")
    img_red = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_right_btn/img_red")
    img_red:Hide()
    left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        page:SetCurScroll(page:GetCurScroll()-295, false)
    end)
    right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        page:SetCurScroll(page:GetCurScroll()+295, false)
    end)

    self.times = {}


    local function BoxChangeScroll(event)
        local isTail = page:IsOnTail()
        local isHead = page:IsOnHead()
        if isTail and isHead then
            panel_right_btn:Hide()
            panel_left_btn:Hide()
        elseif isHead and not isTail then
            panel_right_btn:Show()
            panel_left_btn:Hide()
        elseif isTail and not isHead then
            panel_right_btn:Hide()
            panel_left_btn:Show()
        elseif not isTail and not isHead then
            panel_right_btn:Show()
            panel_left_btn:Show()
        end
    end
    page:GetScroll():SendEvtWhenChange()
    page:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
    BoxChangeScroll()

    self.show_pages = {}
end

function CampaignEntranceView:Destory( )
    for k,v in pairs(self.times) do
        local timer = v.timer
        if timer then
            timer:TimerOver()
        end
    end
    self.times = {}
	wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function CampaignEntranceView:RefreshView( itemCount )
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_campaign_entrance")
    local page = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_page/page_campaign")
	page:ClearPage()
    self.keys = {[12] = RedPointType.ZhuXianFuBen,[13] = RedPointType.HuangCheng,[25] = "zuduifuben",
                 [8] = RedPointType.BingQiZhong,[23] = RedPointType.JingYingFuBen,[24] = RedPointType.SanGuoZhengBa,
                 [58] = RedPointType.LuanShiYingJie,[69] = RedPointType.GuoGuanZhanJiang
             }
    for i=1,itemCount do
        local ui = wolf.UnitUIMgr:CreateUITemplate("panel_campaign_entrance_item")
        local evt = {idx = i - 1, ui = ui}
        local data = CampaignEntranceMgr.GetDataByIdx(i)
        local key = self.keys[data.funcId]
        if tonumber(data.countDownTime) > 0 then
            local time = self.times[data.funcId] or {}
            time.num = tonumber(data.countDownTime)
            self.times[data.funcId] = time
        end

        self:ShowCampaignItem(evt)
        page:AddPage(ui)
        if key then
            RedPointMgr.AddRdEvent(PageMgr.GetCurPageName(),key,{},ui)
        end
    end
end

function CampaignEntranceView:ShowCampaignItem( evt )
	local idx = evt.idx
	local ui = evt.ui
	-- if evt then
 --        local item = evt:GetData_object()
 --        idx = item:GetIndex()
 --        ui = item:GetUIControl()
 --    end
    
    local data = CampaignEntranceMgr.GetDataByIdx(idx + 1)
    local key = tostring(data.funcId)

    -- local img_name = wolf.UnitUIMgr:GetUINode(ui, "img_name")
    local label_name = wolf.UnitUIMgr:GetUINode(ui, "label_name")
    label_name:SetTextStr(data.name)
    local template = "new_ts1"
    local img_tip = wolf.UnitUIMgr:GetUINode(ui, "img_red_tip")

    if data.open and data.times > 0 then
    	img_tip:Hide()
    elseif data.open and not data.times then
        label_tip:SetTextTemplate("new_ts2")
    else
        if not data.open then
            template = "new_ts3"
        end
    	img_tip:Hide()
    end 
    local container_bg = wolf.UnitUIMgr:GetUINode(ui, "container_bg")
    local img_idx = (idx + 1) % 4 + 1
    img_idx = math.max(2,img_idx)
    if idx > -1 then
        container_bg:SetIndex(1)
        local img = container_bg:GetCurControl()
        local img_name = CampaignEntranceMgr.constant.GetImageByFucId(data.funcId)
        img:SetImageInfo(img_name)
        if data.funcId == CampaignEntranceMgr.fucIds.BoundlessDungeon then
            img:SetLocalPos(cc.p(img:GetLocalPos().x,3))
        end
    else
        container_bg:SetIndex(0)
    end


    local label_tip = wolf.UnitUIMgr:GetUINode(ui, "label_tip")
    local button = wolf.UnitUIMgr:GetUINode(ui, "btn_img")--btn_enter
    local func = function ( ... )
        MessageInfo.ShowMsgError("campaign_times_tip_3")
    end
    local tip = nil
    if data.open then
    	-- button:Show()
        tip = "campaign_enter_tip"

        if data.funcId == CampaignEntranceMgr.fucIds.EliteReplicId or data.funcId == CampaignEntranceMgr.fucIds.BoundlessDungeon or data.funcId == CampaignEntranceMgr.fucIds.SuitsChapter then
            label_tip:SetTextTemplate("new_ts2")
        elseif data.funcId == CampaignEntranceMgr.fucIds.PVP  and data.times > 0 then
            tip = "campaign_times_tip_6"
            template = "new_ts4"
        elseif data.funcId == CampaignEntranceMgr.fucIds.ThreeKindomBattleId  and data.times < 1 then
            tip = string.format(wolf.TranslateMgr:GetInstance():GetText("campaign_times_tip_2"),data.times)
            template = "new_ts2"
        elseif data.funcId ~= CampaignEntranceMgr.fucIds.MainReplicId and data.funcId ~= CampaignEntranceMgr.fucIds.PVP then
            tip = string.format(wolf.TranslateMgr:GetInstance():GetText("campaign_times_tip_2"),data.times)
        elseif data.funcId == CampaignEntranceMgr.fucIds.MainReplicId then
            template = "new_ts2"
        end
        func = function (  )
            CampaignEntranceMgr.EnterCampaignByFucId(data.funcId)
        end
    else
        -- tip = tostring(data.lv)..wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_limit_tip")
        tip = string.format(Utils.GetString("hero_avatar_lv"), data.lv)
    end
    label_tip:SetTextStr(tip)
    label_tip:SetTextTemplate(template)
    if (data.funcId == CampaignEntranceMgr.fucIds.ThreeKindomBattleId or data.funcId == CampaignEntranceMgr.fucIds.PVP)and data.open and tonumber(data.countDownTime) > 0 then
        local time = self.times[data.funcId]

        if time.timer then
            time.timer:TimerOver()
            time.timer = nil
        end

        time.label_tip = label_tip
        time.timer = Utils.SetTextTimerUI(time.label_tip,time.num,nil,{hours = true},"campaign_times_tip_4",true)
        time.label_tip:SetTextTemplate("new_ts4")
    end
    self:UpdateUISizeAndPos(ui,idx)
    button:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,func)
end

function CampaignEntranceView:UpdateUISizeAndPos( ui )
    local container_bg = wolf.UnitUIMgr:GetUINode(ui, "container_bg")
    local img = container_bg:GetCurControl()
    local idx = container_bg:GetIndex()
    local size = img:GetSize()

    UIHelper.SetUISize(ui,size.x,size.y)
    local btn_img = wolf.UnitUIMgr:GetUINode(ui, "btn_img")
    UIHelper.SetUISize(btn_img,size.x,size.y)
    local disY = 0
    local disX = 0
    if idx == 0 then
        disY = 100
        disX = 30
    end
    local img_red_tip = wolf.UnitUIMgr:GetUINode(ui, "img_red_tip")
    img_red_tip:SetLocalPos(cc.p(size.x - img_red_tip:GetSize().x ,size.y - img_red_tip:GetSize().y - disY))
    local label_name = wolf.UnitUIMgr:GetUINode(ui, "label_name")
    label_name:SetLocalPos(cc.p(size.x / 2 - label_name:GetSize().x / 2 + disX,label_name:GetLocalPos().y))

    local label_tip = wolf.UnitUIMgr:GetUINode(ui, "label_tip")
    label_tip:SetLocalPos(cc.p(size.x / 2 - label_tip:GetSize().x / 2 + disX,label_tip:GetLocalPos().y))
    
end

function CampaignEntranceView:Avtivety( evt )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_campaign_entrance")
    local page = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_page/page_campaign")
    local idx = evt:GetData_int()
    local ui = page:GetPageControl(idx)
    evt = {idx = idx,ui = ui}
    self:ShowCampaignItem(evt)
end

function CampaignEntranceView:UnAvtivety( evt )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_campaign_entrance")
    local page = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_page/page_campaign")
    local idx = evt:GetData_int()
    local data = CampaignEntranceMgr.GetDataByIdx(idx + 1)
    local ui = page:GetPageControl(idx)

    if data.open then
        local label_tip = wolf.UnitUIMgr:GetUINode(ui, "label_tip")
        label_tip:SetTextTemplate("new_ts2")
        label_tip:SetTextStr("campaign_enter_tip")
    end
end

function CampaignEntranceView:SetBoxState( state )
    local page = wolf.UnitUIMgr:GetUINode(self.ui,"Layout_campaign_entrance/img_bg/panel_page/page_campaign")
    if state then
        page:UnlockScroll()
    else
        page:LockScroll()
    end
end

function CampaignEntranceView:GetPageBtn(id)
    local page = wolf.UnitUIMgr:GetUINode(self.ui,"Layout_campaign_entrance/img_bg/panel_page/page_campaign")
    return wolf.UnitUIMgr:GetUINode(page:GetPageControl(id), "btn_img")
end

function CampaignEntranceView:MoveToPageByfuncid( func_id, cb )
    local page = wolf.UnitUIMgr:GetUINode(self.ui,"Layout_campaign_entrance/img_bg/panel_page/page_campaign")
    local datas = CampaignEntranceMgr.dataMgr:GetListDatas()
    local offset = 0
    local size = 259
    local max_width = size * #datas - 1200
    for i=1,#datas do
        local data = datas[i]
        if func_id == data.funcId and i > 3 then
            offset = (i - 1) * size
            break
        end
    end

    if offset > max_width then
        offset = max_width
    end

    page:SetCurScroll(page:GetCurScroll()+offset, true)
    if cb then cb() end
end

function CampaignEntranceView:ShowPage( evt )
    local idx = evt:GetData_int()
    
    self.show_pages[idx + 1] = true
    self:CheckRed()
end

function CampaignEntranceView:HidePage( evt )
    local idx = evt:GetData_int()
    self.show_pages[idx + 1] = nil
    self:CheckRed()
end

function CampaignEntranceView:CheckRed( )
    local max = -999
    local min = 999
    for idx,v in pairs(self.show_pages) do
        if idx > max then
            max = idx
        end
        if idx < min then
            min = idx
        end
    end

    -- print("CheckRed")
    -- print(max)
    -- print(min)

    if not CampaignEntranceMgr.dataMgr then
        return
    end

    local datas = CampaignEntranceMgr.dataMgr:GetListDatas()

    max = math.min(max - 1,#datas)
    
    -- print(self.show_pages)
    -- print(max)
    -- print(min)

    local funcId = nil
    local red_left , red_right = false ,false
    local reds = {}
    local datas = CampaignEntranceMgr.dataMgr:GetListDatas()
    for i=1,#datas do
        funcId = self.keys[datas[i].funcId]
        -- print(i)
        if i < min and not red_left then
            red_left = RedPointMgr.GetFuncState(funcId)
            -- print("red_left"..tostring(red_left))
            -- print(funcId)
        elseif i > max and not red_right then
            red_right = RedPointMgr.GetFuncState(funcId)
            -- print("red_right"..tostring(red_right))
            -- print(funcId)
        end
        --reds[funcId] = RedPointMgr.GetFuncState(funcId)
    end
    -- print(reds)
    local img_red = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_campaign_entrance/img_bg/panel_left_btn/img_red")

    if red_left then
        img_red:Show()
    else
        img_red:Hide()
    end

    img_red = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_campaign_entrance/img_bg/panel_right_btn/img_red")

    if red_right then
        img_red:Show()
    else
        img_red:Hide()
    end

end

function CampaignEntranceView:Update( _delta )
    for k,v in pairs(self.times) do
        if v.num and v.num > 0 and v.label_tip then
            v.num = v.num - _delta * 1000
            if v.timer then
                v.timer:TimerOver()
                v.timer = nil
            end
            local function calBack(  )
                v.label_tip:SetTextStr("campaign_enter_tip")
                v.label_tip:SetTextTemplate("new_ts2")
                if v.timer then
                    v.timer:TimerOver()
                    v.timer = nil
                end
            end
            v.timer = Utils.SetTextTimerUI(v.label_tip,v.num,calBack,{hours = true},"campaign_times_tip_4",true,nil,true)
        end
    end
end

return CampaignEntranceView