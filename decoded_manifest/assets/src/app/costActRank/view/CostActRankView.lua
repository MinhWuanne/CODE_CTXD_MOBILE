local CostActRankView = class("CostActRankView")
function CostActRankView:ctor( )
  local states = {}
  self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/ui_cost_rank_activity.layout",true)
  wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
  local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")

  self.btn_help = wolf.UnitUIMgr:GetUINode(layout, "btn_help")
  self.btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    self:ShowRuleView()
  end)
  self.btn_help:Hide()

  self.btn_help_rank = wolf.UnitUIMgr:GetUINode(layout, "btn_help_rank")
  self.btn_help_rank:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    self:ShowRuleView()
  end)
  self.btn_help_rank:Hide()

  self.panel_rank = wolf.UnitUIMgr:GetUINode(layout, "panel_rank")

  self.tab = wolf.UnitUIMgr:GetUINode(self.panel_rank, "Panel_tab/Tab")
  self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
            local idx = event:GetData_int()
            self:SwitchView(idx)
    end)
  -- self.label_time = wolf.UnitUIMgr:GetUINode(self.root, "label_time")

  self.small_rank = wolf.UnitUIMgr:GetUINode(self.panel_rank, "small_rank")

  self.score_rank = wolf.UnitUIMgr:GetUINode(self.panel_rank, "score_rank")
  local rank = wolf.UnitUIMgr:GetUINode(self.score_rank, "rank")
  rank:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowScoreRankItem(...)
    end)

  self.panel_reward_box = wolf.UnitUIMgr:GetUINode(self.panel_rank, "panel_reward_box")
  local box = wolf.UnitUIMgr:GetUINode(self.panel_reward_box, "box")
  box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowRankRewardItem(...)
    end)
  
  self.panel_score = wolf.UnitUIMgr:GetUINode(self.panel_rank, "panel_score")
  local btn_rewards = wolf.UnitUIMgr:GetUINode(self.panel_score, "btn_rewards")
  UIbtn.MakeBtn(btn_rewards, "guide_ctn_060_04", CostActRankMgr.TryToGetRankReward)
  self.panel_rank:Hide()

  self.panel_rule = wolf.UnitUIMgr:GetUINode(layout, "panel_rule")
  self.panel_rule:Hide()  
end

function CostActRankView:Start( idx )
    idx = idx or 0
    self.tab:InitTab(idx)
    self.panel_rank:Show()

    RedPointMgr.AddRdEvent("CostActRankView", RedPointType.XiaoFeiPaiHangReward,{}, self.tab:GetTabControl(2))
end

function CostActRankView:Over()
    self:ClearTimer()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function CostActRankView:SwitchView( idx )
  if self.select == idx then
    return
  end
  self.select = idx
  CostActRankMgr.LoadViewInfo(idx)
end

function CostActRankView:UpdateScoreAndRank( limit,score )
    local label_limit = wolf.UnitUIMgr:GetUINode(self.panel_score, "label_limit/label")
    label_limit:SetTextStr(limit)
    self.limit = limit
    local label_score = wolf.UnitUIMgr:GetUINode(self.panel_score, "label_score/label")
    label_score:SetTextStr(score)
    self.score = score
end

function CostActRankView:UpdateTime( time )
  self:ClearTimer()
  self.timer = Utils.SetTextTimerUI( self.label_time,time,function (  )
    self:ClearTimer()
  end,{day = true},"return_time_format")
end

function CostActRankView:ClearTimer(  )
  if self.timer then
    self.timer:TimerOver()
  end
  self.timer = nil
end

function CostActRankView:ShowRankRewardPanel( datas )
    self.score_rank:Hide()
    self.small_rank:Hide()
    self.btn_help:Hide()

    local box   = wolf.UnitUIMgr:GetUINode(self.panel_reward_box, "box")
    box:SetItemNum(#datas.rankInfoList)
    self:UpdateTopTip(datas)
    self.btn_help_rank:Show()
    self.panel_reward_box:Show()
    local btn_rewards = wolf.UnitUIMgr:GetUINode(self.panel_score, "btn_rewards")
    if datas.canReceiveReward then
        btn_rewards:Show()
    else
        btn_rewards:Hide()
    end
end

function CostActRankView:UpdateTopTip( data )
  local rank = data.myRank
  local cur_power = self.score
  local next_power = data.nextRankScore
  if not next_power or next_power == 0 then
    next_power = self.limit
  end
  local left_time = data.leftTime
  local rewards = data.myRankRewardList or {}
  local isGetReward = data.isGetReward
  local isRunning = false
  local cur_time = data.currentTime
  local begain_str = nil
  local end_str = nil

  if data.stopTaskTime  > cur_time then
    isRunning = true
  end
  local panel_top_rank = wolf.UnitUIMgr:GetUINode(self.panel_reward_box, "panel_top_rank")
  local label = wolf.UnitUIMgr:GetUINode(panel_top_rank, "label_rank/label")
  if rank > 0 then
      label:SetTextStr(rank)
  else
      label:SetTextStr("feat_no_rank")
  end

  label = wolf.UnitUIMgr:GetUINode(panel_top_rank, "label_fight/label")
  label:SetTextStr(cur_power)

  label = wolf.UnitUIMgr:GetUINode(panel_top_rank, "label_next/label")
  label:SetTextStr(next_power)
  local count = #rewards
  local panel_reward = wolf.UnitUIMgr:GetUINode(panel_top_rank, "panel_reward")
  local item = nil
  for i=1,6 do
      item = wolf.UnitUIMgr:GetUINode(panel_reward, "item"..i)
      if i > count then
          item:Hide()
      else
          local reward = rewards[i]
          UIicon.SetItem(item, UIicon.SevenRewardItem(reward))
          item:Show()
      end
  end

  local img_suc_tip = wolf.UnitUIMgr:GetUINode(panel_top_rank, "img_suc_tip")
  local img_fail_tip = wolf.UnitUIMgr:GetUINode(panel_top_rank, "img_fail_tip")
  img_suc_tip:Hide()
  img_fail_tip:Hide()

  local label_time_title = wolf.UnitUIMgr:GetUINode(panel_top_rank, "label_time_title")
  local label_time = wolf.UnitUIMgr:GetUINode(panel_top_rank, "panel_tip/label_left_time/label")
  local label_unrakn_tip = wolf.UnitUIMgr:GetUINode(panel_top_rank, "panel_reward/label_unrakn_tip")
  local label_unrank = wolf.UnitUIMgr:GetUINode(panel_top_rank, "panel_reward/label_unrank")
  label_unrakn_tip:Hide()
  label_unrank:Hide()
  if left_time > 0 then
      self:ClearTimer()
      self.timer = Utils.SetTextTimerUI( label_time,left_time,function ( ... )
          if isRunning then
            CostActRankMgr.LoadViewInfo( self.select )
          else
            PageMgr.CloseMgr()
          end
      end,{day = true},"activity_rank_time")
      label_time:Show()
  else
      if rank > 0 then
          if isGetReward == 0 then
          else
              img_suc_tip:Show()
          end
      else
          img_fail_tip:Show()
          label_unrakn_tip:Show()
      end
      label_time:Hide()
  end
  if count == 0 then
      label_unrank:Show()
  end

  local panel_tip = wolf.UnitUIMgr:GetUINode(panel_top_rank, "panel_tip")

  if isRunning then
    begain_str = self:GetSortTime(data.beginTime)
    end_str = self:GetSortTime(data.stopTaskTime)

    local label_act_time = wolf.UnitUIMgr:GetUINode(panel_tip, "label_act_time")
    label_act_time:SetTextStr("activity_cost_rank_act_time_title")
    local label = wolf.UnitUIMgr:GetUINode(label_act_time, "label")
    label:SetTextStr(begain_str.."--"..end_str)
  else
    begain_str = self:GetSortTime(data.stopTaskTime)
    end_str = self:GetSortTime(data.endTime)

    local label_act_time = wolf.UnitUIMgr:GetUINode(panel_tip, "label_act_time")
    label_act_time:SetTextStr("activity_cost_rank_rwd_time_title")
    local label = wolf.UnitUIMgr:GetUINode(label_act_time, "label")
    label:SetTextStr(begain_str.."--"..end_str)
  end

end

function CostActRankView:GetSortTime( time )
  local str = os.date("%Y.%m.%d",time / 1000)
  str = string.sub(str,3,#str)
  return str
end

function CostActRankView:ShowRankRewardItem( evt, idx )
    local ui = nil
    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    else
        ui = self.box:GetItemControl(idx)
    end
  
    local data = CostActRankMgr.GetRewardByIdx(idx + 1)
    local id = data.id
    local leftRank = data.leftRank
    local rightRank = data.rightRank
    local rewardList = data.rewardList
    local rankNum = 100
    local rank_str = nil
    if leftRank == rightRank then
        rankNum = leftRank
        rank_str = tostring(rankNum)
    else
        rank_str = string.format(wolf.TranslateMgr:GetInstance():GetText("activity_rank_range"),leftRank,rightRank)
    end

    local rank = wolf.UnitUIMgr:GetUINode(ui, "rank")
    local num     = wolf.UnitUIMgr:GetUINode(rank, "num")
    local num_img = wolf.UnitUIMgr:GetUINode(rank, "img")
    local no_list = wolf.UnitUIMgr:GetUINode(rank, "no_list")
    local no_list_rang = wolf.UnitUIMgr:GetUINode(rank, "no_list_rang")
    num    :Hide()
    num_img:Hide()
    no_list:Hide()
    no_list_rang:Hide()

    if rankNum >= 1 and rankNum <= 3 then
        num_img:Show()
        num_img:SetIndex(rankNum - 1)
    else
        num:Show()
        num:SetTextStr(rank_str)
    end

    local count = #rewardList
    local panel_reward = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")
    local item = nil
    for i=1,6 do
        item = wolf.UnitUIMgr:GetUINode(panel_reward, "item"..i)
        if i > count then
            item:Hide()
        else
            local reward = rewardList[i]
            UIicon.SetItem(item, UIicon.SevenRewardItem(reward))
            item:Show()
        end
    end
end

function CostActRankView:ShowRankPanel(datas,idx)
  self.score_rank:Hide()
  self.panel_reward_box:Hide()
  self.btn_help:Hide()

  local function GetData( idx )
      return datas[idx + 1]
  end
  UIRank.InitUI(self.small_rank, 369, #datas, GetData, "kindom_battle_rank_info_9", "kindom_battle_dialogbox_info_20", "capital_nation", "kindom_battle_rank_info_11", nil, nil,nil, nil,true)

  if idx then
      local rank = wolf.UnitUIMgr:GetUINode(self.small_rank, "rank")
      rank:SetFirstItem(idx)
  end

  local scroll_bg = wolf.UnitUIMgr:GetUINode(self.small_rank, "scroll_bg")
  if #datas > 4 then
    scroll_bg:Show()
  else
    scroll_bg:Hide()
  end

  self.btn_help_rank:Show()
  self.small_rank:Show()
end

function CostActRankView:ShowScorePanel( datas )
  self.small_rank:Hide()
  self.panel_reward_box:Hide()
  self.btn_help_rank:Show()

  local panel = self.score_rank
  local box   = wolf.UnitUIMgr:GetUINode(panel, "rank")
  box:SetItemNum(#datas.taskList)
  self.score_rank:Show()
end


function CostActRankView:ShowScoreRankItem( evt, index )
  local idx = nil
  local ui = nil

  local box   = wolf.UnitUIMgr:GetUINode(self.score_rank, "rank")

  if evt then
      local item = evt:GetData_object()
      idx = item:GetIndex()
      ui = item:GetUIControl()
  elseif index then
      idx = index - 1
      local item = box:GetItemControl(idx)
      ui = item
  end

  local data = CostActRankMgr.GetScoreRewardByIdx(idx + 1)
  local score = data.requestList[1].needVal
  local rewardList = data.rewardList
  local state = data.state
  local id = data.taskId
  local completed = data.completed

  local num = wolf.UnitUIMgr:GetUINode(ui, "num")
  num:SetTextStr(tostring(score))

  local count = #rewardList
  local panel_reward = wolf.UnitUIMgr:GetUINode(ui, "reward")
  for i=1,5 do
    local item = wolf.UnitUIMgr:GetUINode(panel_reward, "reward_"..i)
    if i > count then
          item:Hide()
      else
          local reward = rewardList[i]
          UIicon.SetItem(item, UIicon.SevenRewardItem(reward))
          item:Show()
      end
  end

  local func = nil
  local text = nil
  local btn_state = true
  local img_suc_tip = wolf.UnitUIMgr:GetUINode(ui,"img_suc_tip")
  img_suc_tip:Hide()
  local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
  btn:Show()
  --完成，已领取，未完成，失败
  if state == 2 and data.requestList[1].completed then
    text = "mission_panel_bt_get"
    func = function ( ... )
      CostActRankMgr.TryToGetScoreRankItemReward ( id, rewardList )
    end
  elseif state == 3 then
    btn:Hide()
    img_suc_tip:Show()
  elseif state == 4 or not data.access or string.len(data.access) < 1 then
    text = "battle_result_lose_stage"
    btn:Show()
    btn_state = false
  end
  UIbtn.MakeBtn(btn, text, func)
  wolf.UnitUIMgr:GetUINode(btn,"btn"):SetUIState(btn_state)
end

function CostActRankView:ShowRuleView( )
  PageMgr.OpenView("src.app.costActRank.view.CostRankRuleView",nil,{self.panel_rule})
end


return CostActRankView