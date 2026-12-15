local FeatsReward = class("FeatsReward", require("src.app.common.view.UIDialogNew"))

function FeatsReward:ctor()
    self.super.ctor(self, DialogType.tishi, true)

    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/feats_reward.layout", true)
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_reward/Panel")

    self.drag_bg = wolf.UnitUIMgr:GetUINode(self.root, "Panel_drag/image_per")
    self.drag = wolf.UnitUIMgr:GetUINode(self.root, "Panel_drag/ScrollImage")
    self.drag:AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, function(event) self:SetScrollOffsetByDrag(event) end)
    self.drag:AddEventLua(Evt.Evt_Core_UI_Scroll_Change, function(event) self:SetScrollByDrag(event) end)

    self.drag_label = wolf.UnitUIMgr:GetUINode(self.root, "Panel_drag/label")
    self.drag_label:SetTextStr("feat_lottery_notes")

    self.box = wolf.UnitUIMgr:GetUINode(self.root, "panel_box/Box_reward")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:UpdateRewardsItem(event) end)

    self._hasStarted = false
    self._waitGot = 0

    self._offset = 0.0
    self._offsetTotal = 0.0
    self._time = 0.0
    self._timer = 0
    self._timePer = 1.0
    self._timeOffset = {}
    self._timeTotal = 100

    self._itemsCount = 6
    self._itemsWidth = 192

    self._type = 0
    self.data_others = {}
    self.data_items = {}
    self.result = 1
end

function FeatsReward:Start(recv_data, type)
    self.super.Start(self, self.root, "check_chest_title", false, true, false)

    self._itemsCount = #recv_data.data.others + 1
    self._type = type

    local array = {}
    for idx = 1, self._itemsCount do
        array[idx] = idx
    end
    for idx = 1, self._itemsCount do
        local rand_idx = math.random(1, #array)
        local index = array[rand_idx]
        table.remove(array, rand_idx)

        if index == 1 then
            self.result = idx
            self.data_others[idx] = recv_data.data.rewardList[1]
        else
            self.data_others[idx] = recv_data.data.others[index - 1]
        end
    end

    -- 初始化item
    for idx = 1, self._itemsCount do
        self.data_items[idx] = self:CreateRewardsItem(idx)
        self.data_items[idx + self._itemsCount] = self:CreateRewardsItem(idx)
    end

    self.box:SetItemNum(500)
    -- 转化格式
    local rewards = recv_data.data.rewardList[1]
    recv_data.data.rewardList = {{rewards}}
    FeatMgr.dataMgr:SetChestRewardDatas(recv_data.data)
    --
    AppUser.AddUpdate("FeatsReward", function(_delta) self:Update(_delta) end)
end

function FeatsReward:Over()
    AppUser.RemoveUpdate("FeatsReward")

    self.super.Over(self)

    for idx = 1, self._itemsCount do
        self.data_items[idx]:LeaveParent()
        self.data_items[idx]:UnActive()
        self.data_items[idx + self._itemsCount]:LeaveParent()
        self.data_items[idx + self._itemsCount]:UnActive()
    end

    self.data_others = nil
end

function FeatsReward.OverUI()
    AppUser.RemoveUpdate("FeatsReward")
end

function FeatsReward:OnHideOver()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/feats_reward.layout")
end

function FeatsReward:Update(_delta)
    if self._hasStarted == true then
        self:SetScrollOffsetByTimer(_delta)
    end
end

function FeatsReward:SetScrollOffsetByTimer(_delta)
    if self._time < self._timeTotal then
        self._time = self._time + _delta * 60
        local timer = math.floor(self._time)
        if timer > self._timeTotal then
            timer = self._timeTotal
        elseif timer < 1 then
            timer = 1
        end

        if self._timer < timer then
            local offset = self._offset
            for idx = (self._timer + 1) , timer do
                offset = offset + self._timePer * self._timeOffset[idx]
            end
            self:SetScrollOffset(offset)
            self._timer = timer
        end
    else
        if self._waitGot  == 0 then
            AudioMgr.PlaySound(AudioMgr.UISound.Feats_Lottery_high)
        end
        self._waitGot = self._waitGot + 1
        if self._waitGot == 30 then
            self._hasStarted = false
            PageMgr.CloseView()
            FeatMgr.ShowRandomChest()
        end
    end
end

function FeatsReward:SetScrollOffsetByDrag(event)
    if self._hasStarted == false then
        local offset = event:GetData_float() * 100
        if offset < 1 then offset = 1 end
        offset = math.floor(math.log(offset) * 100)
        self:SetScrollOffset(offset)

        UIHelper.SetUISize(self.drag_bg, 384.0 * event:GetData_float(), 26.0)
    end
end

function FeatsReward:SetScrollByDrag(event)
    if self._hasStarted == true then return end

    -- 开始转动
    wolf.UnitUIMgr:GetUINode(self.root, "Panel_drag"):Hide()

    self._hasStarted = true
    self._offset = self.box:GetCurScroll()

    -- 计算最终显示位置在Item的偏移
    local random_per = math.random(0, 99)
    if random_per < 35 then
        --左半
        random_per = math.random(5, 30)
    elseif random_per < 65 then
        --中间
        random_per = math.random(31, 151)
    else
        --右半
        random_per = math.random(152, 177)
    end
    print("+++++++++++++++++++++++++random_per=>" .. random_per)

    -- 计算转动位移
    local offset = event:GetData_float() * 100
    offset = math.floor(2 + offset/15)
    local length = self._itemsCount * self._itemsWidth
    local offset_scorll = offset * length
    random_per = random_per + (self.result - 1) * self._itemsWidth + (length - 594) --指针偏移
    offset_scorll = (length * math.floor(self._offset / length) + length ) + offset_scorll + random_per
    self._offsetTotal = offset_scorll

    -- 设定转动时间
    self._timeTotal = 400
    local time_mid = 300
    local offset_per = 0.0
    local offset_total = 0.0
    -- 第一段
    for idx = 301, 599 do
        offset_per = math.floor(math.exp(-0.01 * (1.0 / time_mid) * math.pow(idx - time_mid, 2)) * 1000)
        self._timeOffset[idx - 300] = offset_per

        offset_total = offset_total + offset_per
    end

    -- 第二段
    local _min_ = 0.2 * offset_total / offset_scorll
    local _per_ = (offset_per - _min_) / 121
    for idx = (self._timeTotal - 100), self._timeTotal do
        offset_per = offset_per - _per_
        self._timeOffset[idx] = offset_per

        offset_total = offset_total + offset_per
    end

    self._timePer = (offset_scorll - self._offset) / offset_total
end

function FeatsReward:SetScrollOffset(offset)
    self.box:SetCurScroll(offset, false)

    self._offset = offset
end

function FeatsReward:UpdateRewardsItem(event)
    local item = event:GetData_object()
    local idx = item:GetIndex()
    idx = idx % (self._itemsCount * 2) + 1

    self.data_items[idx]:LeaveParent()
    item:GetUIControl():ClearChild()
    item:GetUIControl():AddChild(self.data_items[idx])

    AudioMgr.PlaySound(AudioMgr.UISound.Feats_Lottery_normal)
end

function FeatsReward:CreateRewardsItem(index)
    local panel_item = wolf.UnitUIMgr:CreateUITemplate("feats_reward_item")
    panel_item:NotReleaseByParent()

    local item_info = self.data_others[index]
    if item_info.quality == nil then
        item_info.quality = UIicon.GetQuality(item_info.type)
    end
    if item_info.tag == nil or item_info.tag == 0 then
        item_info.tag = 1
    end

    local ui = wolf.UnitUIMgr:GetUINode(panel_item, "img_icon_bg")

    -- 道具
    local item = wolf.UnitUIMgr:GetUINode(ui, "item")
    UIicon.SetItem(item, UIicon.FeatLotteryDatas(item_info))
    
    -- 显示稀有度
    local image_sp = wolf.UnitUIMgr:GetUINode(ui, "image_sp")
    if     item_info.tag == 2 then
        image_sp:Show()
        local label = wolf.UnitUIMgr:GetUINode(image_sp, "panel_sp/label_sp")
        label:SetTextStr("feat_lottery_4")
        image_sp:SetImageInfo("tongyong_choujiang_jiaobiao1")
    elseif item_info.tag == 3 then
        image_sp:Show()
        local label = wolf.UnitUIMgr:GetUINode(image_sp, "panel_sp/label_sp")
        label:SetTextStr("feat_lottery_5")
        image_sp:SetImageInfo("tongyong_choujiang_jiaobiao2")
    else
        image_sp:Hide()
    end

    -- 显示品质
    local image_line = wolf.UnitUIMgr:GetUINode(ui, "img_icon_line")
    image_line:SetImageInfo("common_buzhen_xian" .. tostring(item_info.tag + 2))
    local image_bg = wolf.UnitUIMgr:GetUINode(ui, "img_icon_box_bg")
    image_bg:SetImageInfo("tongyong_choujiang_" .. Utils.GetQuality(item_info.tag + 2))
    local label = wolf.UnitUIMgr:GetUINode(ui, "label_name")
    label:SetTextTemplate("new_" .. Utils.GetQuality(item_info.tag + 2))
    label:SetTextStr(item_info.name)

    return panel_item
end

return FeatsReward
