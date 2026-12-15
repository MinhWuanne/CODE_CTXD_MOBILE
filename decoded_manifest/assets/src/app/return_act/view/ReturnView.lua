local ReturnView = class("ReturnView")
function ReturnView:ctor( )
  local states = {}
  self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/return.layout",true)
  wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
  local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")

  self.root = wolf.UnitUIMgr:GetUINode(layout, "root")

  self.panel_tab_red = wolf.UnitUIMgr:GetUINode(self.root, "panel_tab_red")

  local panel_tab = wolf.UnitUIMgr:GetUINode(self.root, "panel_tab")
  local tab_txt = {"return_battle","return_th", "return_daily", "return_supper", "return_buy", "return_exp"}
  self.tab = UITab.MakeTabVer(panel_tab, 235, 676, tab_txt)
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
            local idx = event:GetData_int()
            self:SwitchView(idx)
    end)
  self.select = nil
  
  self.label_time = wolf.UnitUIMgr:GetUINode(self.root, "label_time")

  self.con_panels = wolf.UnitUIMgr:GetUINode(self.root, "con_panels")
  local box = wolf.UnitUIMgr:GetUINode(self.con_panels, "panel_th/box")
  box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowThBox(...)
    end)

  local box = wolf.UnitUIMgr:GetUINode(self.con_panels, "panel_daily/box")
  box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowDailyBox(...)
    end)

  local box = wolf.UnitUIMgr:GetUINode(self.con_panels, "panel_buy/box")
  box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowBuyBox(...)
    end)

  local box = wolf.UnitUIMgr:GetUINode(self.con_panels, "panel_exp/box")
  box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowExpBox(...)
    end)

  if not ProductLine.UseMainland then
      wolf.UnitUIMgr:GetUINode(self.con_panels, "panel_battle/img_title"):Hide()
  end

  local panel_pro = wolf.UnitUIMgr:GetUINode(self.con_panels, "panel_supper/panel_pro")
  local bg = wolf.UnitUIMgr:GetUINode(panel_pro, "bg")

  for i=1,4 do
    local panel_line = wolf.UnitUIMgr:GetUINode(bg, "panel_line"..i)
    local label      = wolf.UnitUIMgr:GetUINode(panel_line, "label")
    label:SetTextStr(string.format(Utils.GetString("activity_recharge_activity_day"),i))
  end
  local   label      = wolf.UnitUIMgr:GetUINode(bg, "label")
  label:SetTextStr(string.format(Utils.GetString("activity_recharge_activity_day"),5))
end
function ReturnView:Start( )
    self.tab:InitTab(0)
end

function ReturnView:Over()
    self:OnHideOver(self)
end


function ReturnView:OnHideOver( )
  self:ClearTimer()
  wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function ReturnView:SwitchView( idx )
  if self.select == idx then
    return
  end
  ReturnMgr.LoadViewInfo(idx)
end

function ReturnView:UpdateView( datas,idx )
  self.select = idx or self.select
  self.datas = datas
  if self.select == 0 then
    self:ShowBattleView(datas)
  elseif self.select == 1 then
    self:ShowThView(datas)
  elseif self.select == 2 then
    self:ShowDailyView(datas)
  elseif self.select == 3 then
    self:ShowSupperView(datas)
  elseif self.select == 4 then
    self:ShowBuyView(datas)
  elseif self.select == 5 then
    self:ShowExpView(datas)
  end
  self:UpdateTime(datas.endTime)
  self:RefreshTabRed(datas.redPointStr)
end

function ReturnView:UpdateTime( time )
  self:ClearTimer()
  self.timer = Utils.SetTextTimerUI( self.label_time,time,function (  )
    self:ClearTimer()
  end,{day = true},"return_time_format")
end

function ReturnView:ClearTimer(  )
  if self.timer then
    self.timer:TimerOver()
  end
  self.timer = nil
end

function ReturnView:ShowBattleView( datas )
  self.con_panels:SetIndex(0)
  local panel = self.con_panels:GetCurControl()
  
  local rich_tip = wolf.UnitUIMgr:GetUINode(panel, "rich_tip")
  local rich = Utils.CombinationRichText("return_battle_time",{temp = "new_touxiang_caozuo",size = 24},
            Utils.CombinationRichText(os.date(Utils.GetString("return_battle_time_format"),datas.currentTime / 1000),{temp = "new_touxiang_caozuo",size = 24}),
            Utils.CombinationRichText(datas.daysFromCreate,{temp = "new_ts4",size = 24})
            )
  rich_tip:SetTextStr(rich)

  local base_rwd = datas.baseReward
  local ext_rwd = datas.extraReward
  local item_ids = {}
  local total_rwd = {}

  base_rwd.num = 0
  local target_id = nil
  for i=1,#base_rwd do
    local item = base_rwd[i]
    local id = item.type .."_".. item.itemId
    local idx = item_ids[id]
    if idx then
      total_rwd[idx].num = total_rwd[idx].num + item.num
    else
      total_rwd[#total_rwd + 1] = item
      item_ids[id] = #total_rwd
    end
    if #total_rwd == 1 then
        base_rwd.num = base_rwd.num + item.num
        target_id = id
    elseif target_id == id then
        base_rwd.num = base_rwd.num + item.num
    end
  end

  ext_rwd.num = 0
  for i=1,#ext_rwd do
    local item = ext_rwd[i]
    local id = item.type .."_".. item.itemId
    local idx = item_ids[id]
    if idx then
      total_rwd[idx].num = total_rwd[idx].num + item.num
    else
      total_rwd[#total_rwd + 1] = item
      item_ids[id] = #total_rwd
    end
    if target_id == id then
        ext_rwd.num = ext_rwd.num + item.num
    end
  end

  local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward")

  local panel_rule = wolf.UnitUIMgr:GetUINode(panel_reward, "panel_rule")
  local tips = {}
  local raio = datas.dayMultiplication or 0
  tips[1] = Utils.GenerateHtmlStr({Utils.GetString("return_battle_rule1"), "new_ts1", 24})
  tips[2] = Utils.CombinationRichText("return_battle_rule2",{temp = "new_ts1",size = 24},
              Utils.CombinationRichText(base_rwd.num,{temp = "new_ts1",size = 24}),
              Utils.CombinationRichText(Utils.GetString("return_battle_rule_tip") .. "X" .. raio ,{temp = "new_zhanli2",size = 24}),
              Utils.CombinationRichText(total_rwd[1].name,{temp = "new_ts1",size = 24})
            )
  tips[3] = Utils.GenerateHtmlStr({Utils.GetString("return_battle_rule3"), "new_ts1", 24})

  for i=1,3 do
    local tip_label = wolf.UnitUIMgr:GetUINode(panel_rule, "tip"..i)
    tip_label:SetTextStr(tips[i])
  end

  for i=1,3 do
    local item = wolf.UnitUIMgr:GetUINode(panel_reward, "panel_reward/item"..i)
    if i <= #total_rwd then
      local item_data = UIicon.VipItem(total_rwd[i])
      UIicon.SetItem(item, item_data)
      item:Show()
    else
      item:Hide()
    end
  end

  local btn_recv = wolf.UnitUIMgr:GetUINode(panel_reward, "panel_reward/btn_recv")
  UIbtn.MakeBtn(btn_recv, "activity_share_btn_got", function ( ... )
      ReturnMgr.TryToShowBattleRewardView(total_rwd)
  end)
  local img_suc_tip = wolf.UnitUIMgr:GetUINode(panel_reward, "panel_reward/img_suc_tip")
  if not datas.received then
    img_suc_tip:Hide()
    btn_recv:Show()
  else
    img_suc_tip:Show()
    btn_recv:Hide()
  end
  self:UpdateTime(datas.endTime)
end

function ReturnView:ShowSupperView( datas )
  self.con_panels:SetIndex(3)
  local panel = self.con_panels:GetCurControl()
  
  local day = 5

  local rich_tip1 = wolf.UnitUIMgr:GetUINode(panel, "rich_tip1")
  rich_tip1:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("return_supper_tip1"),day))

  local rich_tip2 = wolf.UnitUIMgr:GetUINode(panel, "rich_tip2")
  rich_tip2:SetTextStr(Utils.GenerateHtmlStr(
          {datas.specialIntro, "new_touxiang_caozuo", 24}
      ))
  local currentDay = datas.tasks[1].requestList[1].currVal
  local pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro/bg/pro")
  pro:SetMaxNum(day)
  pro:SetCurNum(currentDay,true)

  local item = wolf.UnitUIMgr:GetUINode(panel, "panel_pro/panel_item/item")
  local item_data = UIicon.VipItem(datas.tasks[1].rewardList[1])
  local func = nil
  if currentDay >= day then
    item_data.tip = false
    func = function ( ... )
      ReturnMgr.TryToShowRewardView ( datas.tasks[1].taskId,self.select,{}, datas.tasks[1].rewardList )
    end
    item_data.btn = true
  end 

  UIicon.SetItem(item, item_data,func)
end

function ReturnView:ShowThView( datas )
  self.con_panels:SetIndex(1)
  local panel = self.con_panels:GetCurControl()
  local box   = wolf.UnitUIMgr:GetUINode(panel, "box")
  box:SetItemNum(#datas.tasks)
end

function ReturnView:ShowThBox( evt, index )
  local idx = nil
  local ui = nil

  local panel = self.con_panels:GetCurControl()
  local box   = wolf.UnitUIMgr:GetUINode(panel, "box")

  if evt then
      local item = evt:GetData_object()
      idx = item:GetIndex()
      ui = item:GetUIControl()
  elseif index then
      idx = index - 1
      local item = box:GetItemControl(idx)
      ui = item
  end

  local data = self.datas.tasks[idx + 1]

  local other_tip = ""
  if data.requestList[1].needVal > 1 then
    other_tip = "("..data.requestList[1].currVal.."/"..data.requestList[1].needVal..")"
  end

  local rich_tip = wolf.UnitUIMgr:GetUINode(ui, "rich_tip")
  rich_tip:SetTextStr(Utils.GenerateHtmlStr(
          {data.requestList[1].requestName..other_tip, "new_common_24", 24}
      ))
  local function ShowItem( event )
    local item = event:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    UIicon.SetItem(ui, UIicon.VipItem(data.rewardList[idx + 1]))
  end

  local box = wolf.UnitUIMgr:GetUINode(ui, "box")
  box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,ShowItem)
  box:SetItemNum(#data.rewardList)

  local func = nil
  local text = nil
  local state = data.state
  local btn_state = true
  local img_suc_tip = wolf.UnitUIMgr:GetUINode(ui,"img_suc_tip")
  img_suc_tip:Hide()
  local img_fail_tip = wolf.UnitUIMgr:GetUINode(ui,"img_fail_tip")
  img_fail_tip:Hide()
  local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
  btn:Show()
  --完成，已领取，未完成，失败
  if state == 2 and data.requestList[1].completed then
    text = "mission_panel_bt_get"
    func = function ( ... )
      if data.rewardNum < 1 then
        ReturnMgr.TryToShowRewardView ( data.taskId,self.select,{}, data.rewardList )
        return
      end
      PageMgr.OpenView("src.app.seven.view.UIDialogSelectRewards", Common.Pack(data.rewardList, data.rewardNum, nil,function ( selects )
        local rewards = {}
        if data.rewardNum > #selects then
          return
        end
        for i=1,#selects do
          local idx = selects[i] + 1
          local reward = data.rewardList[idx]
          rewards[#rewards + 1] = reward
        end
        ReturnMgr.TryToShowRewardView( data.taskId,self.select,selects )
      end))
    end
  elseif state == 3 then
    btn:Hide()
    img_suc_tip:Show()
  elseif state == 4 or not data.access or string.len(data.access) < 1 then 
    btn:Hide()
    img_fail_tip:Show()
  end
  UIbtn.MakeBtn(btn, text, func)
  wolf.UnitUIMgr:GetUINode(btn,"btn"):SetUIState(btn_state)
end

function ReturnView:ShowDailyView( datas )
  self.con_panels:SetIndex(2)
  local panel = self.con_panels:GetCurControl()
  local box   = wolf.UnitUIMgr:GetUINode(panel, "box")
  box:SetItemNum(#datas.tasks)
end

function ReturnView:ShowDailyBox( evt, index )
  local idx = nil
  local ui = nil

  local panel = self.con_panels:GetCurControl()
  local box   = wolf.UnitUIMgr:GetUINode(panel, "box")

  if evt then
      local item = evt:GetData_object()
      idx = item:GetIndex()
      ui = item:GetUIControl()
  elseif index then
      idx = index - 1
      local item = box:GetItemControl(idx)
      ui = item
  end

  local data = self.datas.tasks[idx + 1]

  local other_tip = ""
  if data.requestList[1].needVal > 1 then
    other_tip = "("..data.requestList[1].currVal.."/"..data.requestList[1].needVal..")"
  end

  local rich_tip = wolf.UnitUIMgr:GetUINode(ui, "rich_tip")
  rich_tip:SetTextStr(Utils.GenerateHtmlStr(
          {data.requestList[1].requestName..other_tip, "new_common_24", 24}
      ))
  local function ShowItem( event )
    local item = event:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    UIicon.SetItem(ui, UIicon.VipItem(data.rewardList[idx + 1]))
  end

  local box = wolf.UnitUIMgr:GetUINode(ui, "box")
  box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,ShowItem)
  box:SetItemNum(#data.rewardList)

  local func = nil
  local text = nil
  local state = data.state
  local btn_state = true
  local img_suc_tip = wolf.UnitUIMgr:GetUINode(ui,"img_suc_tip")
  img_suc_tip:Hide()
  local img_fail_tip = wolf.UnitUIMgr:GetUINode(ui,"img_fail_tip")
  img_fail_tip:Hide()
  local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
  btn:Show()
  --完成，已领取，未完成，失败
  if state == 2 and data.requestList[1].completed then
    text = "mission_panel_bt_get"
    func = function ( ... )
      if data.rewardNum < 1 then
        ReturnMgr.TryToShowRewardView ( data.taskId,self.select,{}, data.rewardList )
        return
      end
      PageMgr.OpenView("src.app.seven.view.UIDialogSelectRewards", Common.Pack(data.rewardList, data.rewardNum, nil,function ( selects )
        local rewards = {}
        if data.rewardNum > #selects then
          return
        end
        for i=1,#selects do
          local idx = selects[i] + 1
          local reward = data.rewardList[idx]
          rewards[#rewards + 1] = reward
        end
        ReturnMgr.TryToShowRewardView( data.taskId,self.select,selects )
      end))
    end
  elseif state == 3 then
    btn:Hide()
    img_suc_tip:Show()
  elseif state == 4 or not data.access or string.len(data.access) < 1 then 
    btn:Hide()
    img_fail_tip:Show()
  end
  UIbtn.MakeBtn(btn, text, func)
  wolf.UnitUIMgr:GetUINode(btn,"btn"):SetUIState(btn_state)
end

function ReturnView:ShowExpView( datas )
  self.con_panels:SetIndex(5)
  local panel = self.con_panels:GetCurControl()

  local label_exp = wolf.UnitUIMgr:GetUINode(panel, "label_exp")
  label_exp:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("return_exp_tip"),datas.totalExp))

  local rich_level = wolf.UnitUIMgr:GetUINode(panel, "rich_level")
  rich_level:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("return_exp_level"),PlayerData.player_lv))

  local rich_level_tip = wolf.UnitUIMgr:GetUINode(panel, "rich_level_tip")
  rich_level_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("return_exp_level_tip"),datas.canUpLv))

  local panel_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro")
  local label_exp = wolf.UnitUIMgr:GetUINode(panel_pro, "label_exp")
  label_exp:SetTextStr(PlayerData.player_exp.."/"..PlayerData.next_Lv_exp)

  local pro       = wolf.UnitUIMgr:GetUINode(panel_pro, "pro")
  pro:SetMaxNum(PlayerData.next_Lv_exp)
  pro:SetCurNum(PlayerData.player_exp , true)

  local box   = wolf.UnitUIMgr:GetUINode(panel, "box")
  box:SetItemNum(#datas.tasks)
end

function ReturnView:ShowExpBox( evt, index )
  local idx = nil
  local ui = nil

  local panel = self.con_panels:GetCurControl()
  local box   = wolf.UnitUIMgr:GetUINode(panel, "box")

  if evt then
      local item = evt:GetData_object()
      idx = item:GetIndex()
      ui = item:GetUIControl()
  elseif index then
      idx = index - 1
      local item = box:GetItemControl(idx)
      ui = item
  end

  local data = self.datas.tasks[idx + 1]

  local other_tip = ""
  if data.requestList[1].needVal > 1 then
    other_tip = "("..data.requestList[1].currVal.."/"..data.requestList[1].needVal..")"
  end

  local rich_tip = wolf.UnitUIMgr:GetUINode(ui, "rich_tip")
  rich_tip:SetTextStr(Utils.GenerateHtmlStr(
          {data.requestList[1].requestName..other_tip, "new_common_24", 24}
      ))
  local function ShowItem( event )
    local item = event:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    UIicon.SetItem(ui, UIicon.VipItem(data.rewardList[idx + 1]))
  end

  local box = wolf.UnitUIMgr:GetUINode(ui, "box")
  box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,ShowItem)
  box:SetItemNum(#data.rewardList)

  local func = nil
  local text = nil
  local state = data.state
  local btn_state = true
  local img_suc_tip = wolf.UnitUIMgr:GetUINode(ui,"img_suc_tip")
  img_suc_tip:Hide()
  local img_fail_tip = wolf.UnitUIMgr:GetUINode(ui,"img_fail_tip")
  img_fail_tip:Hide()
  local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
  btn:Show()
  --完成，已领取，未完成，失败
  if state == 2 and data.requestList[1].completed then
    text = "mission_panel_bt_get"
    func = function ( ... )
      if data.rewardNum < 1 then
        ReturnMgr.TryToShowRewardView ( data.taskId,self.select,{}, data.rewardList )
        return
      end
      PageMgr.OpenView("src.app.seven.view.UIDialogSelectRewards", Common.Pack(data.rewardList, data.rewardNum, nil,function ( selects )
        local rewards = {}
        if data.rewardNum > #selects then
          return
        end
        for i=1,#selects do
          local idx = selects[i] + 1
          local reward = data.rewardList[idx]
          rewards[#rewards + 1] = reward
        end
        ReturnMgr.TryToShowRewardView( data.taskId,self.select,selects )
      end))
    end
  elseif state == 3 then
    btn:Hide()
    img_suc_tip:Show()
  elseif state == 4 or not data.access or string.len(data.access) < 1 then 
    btn:Hide()
    img_fail_tip:Show()
  end
  UIbtn.MakeBtn(btn, text, func)
  wolf.UnitUIMgr:GetUINode(btn,"btn"):SetUIState(btn_state)
end

function ReturnView:ShowBuyView( datas )
  self.con_panels:SetIndex(4)
  local panel = self.con_panels:GetCurControl()
  local box   = wolf.UnitUIMgr:GetUINode(panel, "box")
  box:SetItemNum(#datas.tasks)
end

function ReturnView:ShowBuyBox( evt, index )
  local idx = nil
  local ui = nil

  local panel = self.con_panels:GetCurControl()
  local box   = wolf.UnitUIMgr:GetUINode(panel, "box")

  if evt then
      local item = evt:GetData_object()
      idx = item:GetIndex()
      ui = item:GetUIControl()
  elseif index then
      idx = index - 1
      local item = box:GetItemControl(idx)
      ui = item
  end

  local data = self.datas.tasks[idx + 1]

  local label_tip = wolf.UnitUIMgr:GetUINode(ui, "label_tip")
  label_tip:SetTextStr(data.requestList[1].requestName)

  local item = wolf.UnitUIMgr:GetUINode(ui, "item")
  local rwd = UIicon.VipItem(data.rewardList[1])
  UIicon.SetItem(item, rwd)

  local func = function ( ... )
      CostLimitMgr.CostDiamond(CostLimitMgr.Type.ReturnActBuy, data.cost, function()
                ReturnMgr.TryToBuyItem ( data.taskId,self.select,data.rewardList )
            end)
  end

  

  local text = "san_slg_common_buy"
  local btn_state = true
  local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
  --完成，已领取，未完成，失败
  if not data.requestList[1].completed then
    btn_state = false
  elseif data.requestList[1].completed then
    
  end
  UIbtn.MakeBtn(btn, text, func)
  wolf.UnitUIMgr:GetUINode(btn,"btn"):SetUIState(btn_state)
  rwd.quality = rwd.quality or (UIicon.GetQuality(rwd.type))
  local label_name = wolf.UnitUIMgr:GetUINode(ui, "label_name")
  local temp = "new_"..Utils.GetQuality(rwd.quality)
  local str = Utils.GenerateHtmlStr(
                      {rwd.name,temp,24},
                      {"("..data.requestList[1].currVal.."/"..data.requestList[1].needVal..")","new_common_24",24}
      )
  label_name:SetTextStr(str)
  local label_cost = wolf.UnitUIMgr:GetUINode(ui, "label_cost")
  label_cost:SetTextStr(data.cost)
end

function ReturnView:RefreshTabRed( datas )
    local red_points = string.split(datas,",")
    if not red_points or tonumber(red_points[1]) ==  nil then
      red_points = {}
      local fake_push_data = {tabId = 20,activityId = 32,promptType = "returnActivity",value = "NONE"}
      RedPointMgr.ItemPush(fake_push_data)
    end
    for i=1,6 do
      local panel = wolf.UnitUIMgr:GetUINode(self.panel_tab_red, "img_red"..i)
      panel:Hide()
    end
    for i=1,#red_points do
      local idx = tonumber(red_points[i])
      if idx == 6 then
        idx = 1
      else
        idx = idx + 2
      end
      local panel = wolf.UnitUIMgr:GetUINode(self.panel_tab_red, "img_red"..idx)
      panel:Show()
    end

end

return ReturnView