local ChopActView = class("ChopActView")
function ChopActView:ctor( owner )
	self.owner = owner
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/chop_activity.layout")
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_chop")
	self.box = wolf.UnitUIMgr:GetUINode(self.ui, "panel_box/box")
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowItem(event,nil)
    end)

    self.tab_idx = -1
    self.tab = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_tab/Tab")
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt) self:SwitchTab(evt) end)
    self.tab:InitTab(0)

	local btn_buy = wolf.UnitUIMgr:GetUINode(self.ui, "panel_top_chop_1/btn_buy")
    UIbtn.MakeBtn(btn_buy, "san_slg_common_buy", function ( ... )
        self.owner:TryToBuyService()
    end)

	self.label_tip = wolf.UnitUIMgr:GetUINode(self.ui, "label_tip")
end

function ChopActView:Over( )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function ChopActView:SwitchTab( evt )
    local index = evt:GetData_int()

    self.tab_idx = index
    local tabItem = nil
    for i=0,1 do
        tabItem = self.tab:GetTabControl(i)
        local label = wolf.UnitUIMgr:GetUINode(tabItem, "label")
        
        if i == self.tab_index then
            label:SetTextTemplate("new_yeqian2")
        else
            label:SetTextTemplate("new_yeqian1")
        end
    end

    if self.panel_top_chop then
        self.panel_top_chop:Hide()
    end

    self.panel_top_chop = wolf.UnitUIMgr:GetUINode(self.ui, "panel_top_chop_"..(index + 1))
    -- print("ChopActView:SwitchTab")
    -- print("panel_top_chop_"..(index + 1))
    -- print(tostring(self.panel_top_chop))
    self.owner:LoadViewDatasByIdx(self.tab_idx + 1)
end

function ChopActView:Refresh( datas )
	local time = datas.leftTime
	local list = datas.list
    self:UpdateTopPanel(datas)
	self.box:SetItemNum(#list)
    self:SetRedImg()
    self.ui:Show()
	ActivityMgr.SetTime(-1)
end

function ChopActView:UpdateTopPanel( data )
    self.needVipLv = 0
    self.buy_num = 0
    self.isPurchased = true
    local label_tip1 = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "label_tip1")
    if label_tip1 then
        local count_num = data.mulriple or 10
        label_tip1:SetTextStr(tostring(data.cost)..wolf.TranslateMgr:GetInstance():GetText("san_slg_common_diamond"))
        local label_tip3 = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "label_tip3")
        label_tip3:SetTextStr(tostring(data.cost * count_num)..wolf.TranslateMgr:GetInstance():GetText("san_slg_common_diamond"))
        local label_buy_tip = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "label_buy_tip")
        label_buy_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("activity_chop_buy_tip"),data.hasPurchasedNum))--
        local label_vip = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "label_vip")
        label_vip:SetTextStr(tostring(data.currVipLv))
        local label_need_vip = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "label_need_vip")
        label_need_vip:SetTextStr(tostring(data.needVipLv))
        local label_img_tip = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "label_img_tip")
        label_img_tip:SetTextStr("chariot_cast_vip")
        self.needVipLv = data.needVipLv
        self.isPurchased = data.isPurchased
        local btn_buy = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "btn_buy")
        local img_buy = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "img_buy")
        local img_title = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "img_title")
        img_title:SetTextStr(string.format(Utils.GetString("activity_chop_reward_tip"),Utils.GetNumTexts(count_num)))
        if not self.isPurchased then
            local func = nil
            local func_str = nil

            if data.needVipLv > data.currVipLv then
                func = function ( ... )
                    PageMgr.OpenMgr("ChargeMgr")
                end
                func_str = "san_slg_common_to_charge"
            else
                func = function ( ... )
                    self.owner:TryToBuyService()
                end
                func_str = "san_slg_common_buy"
            end
            UIbtn.MakeBtn(btn_buy, func_str,func)
            btn_buy:Show()
            img_buy:Hide()
        else
            btn_buy:Hide()
            label_buy_tip:Hide()
            img_buy:Show()
        end 
    else
        local panel_tip = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "panel_tip")
        local rich    = wolf.UnitUIMgr:GetUINode(panel_tip, "rich")
        local rich_str = Utils.GenerateHtmlStr(
                {"activity_chop_buy_tip2","new_special_hd_tongyong",30},
                {"activity_chop_buy_tip3","new_special_hd2",25},
                {"activity_chop_buy_tip4","new_special_hd_tongyong",30}
            )
        rich:SetTextStr(rich_str)

    end

    local img = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "img_1")

    if img then
        local num = math.min(data.hasPurchasedNum,999)
        self.buy_num = num
        local ceil_num = 10

        for i=1,3 do 
            local _num = math.floor((num % ceil_num) / (ceil_num / 10) )

            img = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "img_"..i)
            local label = wolf.UnitUIMgr:GetUINode(img, "label")
            label:SetTextStr(tostring(_num))
            ceil_num = ceil_num * 10

        end
        local img_buy_bg = wolf.UnitUIMgr:GetUINode(self.panel_top_chop, "img_buy_bg")
        img_buy_bg:SetLocalScale(cc.p(0.75,1))
        self.isPurchased = true
    end
    self.panel_top_chop:Show()
end

function ChopActView:ShowItem( evt,idx )
    local ui = nil
    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    else
        ui = self.box:GetItemControl(idx)
    end
	
    local data = self.owner:GetDataByIdx(idx + 1)
    local id = data.welfareId or data.fundId
    local lv = ValueModify.GetValue(ValueModify.type.player_lv)
    local vip_lv = ValueModify.GetValue(ValueModify.type.player_vip)
    local need_lv = data.receivePlayerLv or 1
    local peoples = data.needBuyNum or 0
    local opened = data.opened
    local isReceived = data.isReceived
    local rewards = data.rewardNum or data.rewards
    local can_receive = true

    if not self.isPurchased or self.needVipLv > vip_lv or need_lv > lv or self.buy_num < peoples then
        can_receive = false
    end

    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    UIbtn.MakeBtn(btn, "san_slg_ui_btn_lingqu", function ( ... )
        if self.tab_idx == 0 then
            self.owner:TryToGetServiceRewards(idx + 1)
        else
            self.owner:TryToGetAllPlayerWelfareRewards(idx + 1)
        end

    end)
    btn:Show()

    local img_recv = wolf.UnitUIMgr:GetUINode(ui, "img_recv")
    if isReceived then
        btn:Hide()
        img_recv:Show()
    elseif can_receive then
        btn = wolf.UnitUIMgr:GetUINode(btn, "btn")
        btn:SetUIState(true)
        img_recv:Hide()
    else
        btn = wolf.UnitUIMgr:GetUINode(btn, "btn")
        btn:SetUIState(false)
        img_recv:Hide()
    end

    local item_info = rewards
    local item = wolf.UnitUIMgr:GetUINode(ui, "common_item_90")
    UIicon.SetItem(item,UIicon.RwdData3ItemData(item_info))

    local label_title = wolf.UnitUIMgr:GetUINode(ui, "label_title")
    label_title:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("activity_chop_title"),rewards.num))

    local des = nil
    if peoples > 0 then
        des = Utils.CombinationRichText("activity_chop_welfare_des",{temp = "new_common2",size = 20},
                Utils.CombinationRichText(peoples,{temp = "new_ts1",size = 20})
                )
    else
        local level_str = string.format(wolf.TranslateMgr:GetInstance():GetText("activity_chop_service_value_des"),need_lv)
        des = Utils.CombinationRichText("activity_chop_service_des",{temp = "new_common2",size = 20},
                Utils.CombinationRichText(level_str,{temp = "new_ts1",size = 20})
                )
    end
    local rich_des = wolf.UnitUIMgr:GetUINode(ui, "rich_des")
    rich_des:SetTextStr(des)

    if isReceived then
      btn:Hide()
    end
end

function ChopActView:SetRedImg( )
    local reds = self.owner:GetRedDatas()
    for i=0,1 do
        local tabItem = self.tab:GetTabControl(i)
        local img_red = wolf.UnitUIMgr:GetUINode(tabItem, "img_red")
        
        if reds[i + 1] then
            img_red:Show()
        else
            img_red:Hide()
        end
    end
end

return ChopActView