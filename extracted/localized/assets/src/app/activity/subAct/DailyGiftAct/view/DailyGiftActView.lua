local DailyGiftActView = class("DailyGiftActView")

function DailyGiftActView:ctor( owner )
	self.owner = owner
	self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/daily_gift_activity.layout")
    self.root   = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_daily")
    self.box = wolf.UnitUIMgr:GetUINode(self.root, "box_gift")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowItem(event,nil)
    end)
end

function DailyGiftActView:Over(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end
--[[
    data+giftList+1+amount [0.99]
              | +rewardList+1+num [70]
              | |            +tag [0]
              | |            +type [1]
              | |            +name [Gold]
              | |            +itemId [0]
              | +state [0]
              | +currency [USD]
              | +pid [10]
              +2+amount [1.99]
              | +rewardList+1+num [140]
              | |            +tag [0]
              | |            +type [1]
              | |            +name [Gold]
              | |            +itemId [0]
              | +state [0]
              | +currency [USD]
              | +pid [11]
              +3+amount [2.99]
                +rewardList+1+num [210]
                |            +tag [0]
                |            +type [1]
                |            +name [Gold]
                |            +itemId [0]
                +state [0]
                +currency [USD]
                +pid [12]  
]]
function DailyGiftActView:Refresh( datas )
	local time = datas.leftTime
	local gifts = datas.giftList
	self.box:SetItemNum(#gifts)
	ActivityMgr.SetTime(-1)
  self.root:Show()
end

function DailyGiftActView:ShowItem( evt )
	local item = evt:GetData_object()
    local idx = item:GetIndex()
    local data = self.owner:GetDataByIdx(idx + 1)
    local name = data.name or " "
    local equalDiamond = data.equalDiamond
    local rewardList = data.rewardList
    local currency = data.currency
    local price = data.amount
    local pid = data.pid
    local enable = data.state ~= 2

    local ui = item:GetUIControl()
    local xuMap = { [10] = 20, [11] = 50, [12] = 100 }
    local xuVal = xuMap[tonumber(pid)] or (idx == 0 and 20 or (idx == 1 and 50 or 100))
    data._xuPrice = xuVal

    local name_bg = wolf.UnitUIMgr:GetUINode(ui, "name_bg")
    local label_name = wolf.UnitUIMgr:GetUINode(ui, "name_bg/label_name")
    name = "Lễ Bao Loại " .. tostring(idx + 1)
    if label_name then
        label_name:SetTextStr(name)
        label_name:SetLocalScale(0.92)
    end

    local label_price = wolf.UnitUIMgr:GetUINode(ui, "label_price")
    label_price:SetTextStr(string.format(Utils.GetString("activity_daily_gift_price"), tostring(xuVal) .. " Xu"))

    local function Buy( )
        self.owner:TryToBuyGift(data)
    end

    local btn_buy = wolf.UnitUIMgr:GetUINode(ui, "btn_buy")
    UIbtn.MakeBtn(btn_buy, "san_slg_common_buy",Buy)
    
    if enable then
      btn_buy:SetUIState(true)
      wolf.UnitUIMgr:GetUINode(btn_buy, "btn"):SetUIState(true)
    else
      btn_buy:SetUIState(false)
      wolf.UnitUIMgr:GetUINode(btn_buy, "btn"):SetUIState(false)
    end

    local function ShowRwdItem( evt )
        local item = evt:GetData_object()
        local idx = item:GetIndex()
        local rwd_info = rewardList[idx + 1]
        local data = UIicon.BagItemData(rwd_info)
        data.tip = true
        data.btn = false
        local ui = item:GetUIControl()
        UIicon.SetItem(ui,data)
    end
    local box = wolf.UnitUIMgr:GetUINode(ui, "box_item")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        ShowRwdItem(event)
    end)
    box:SetItemNum(#rewardList)

    -- Keep layout's original card positions; center 2x2 grid slightly inside each column
    if not ui._qktqFixedPos then
        ui._qktqFixedPos = true
        if box then
            local p = box:GetLocalPos()
            box:SetLocalPos(cc.p(p.x + 32, p.y))
        end
        if btn_buy then btn_buy:Show() end
    end
end

return DailyGiftActView