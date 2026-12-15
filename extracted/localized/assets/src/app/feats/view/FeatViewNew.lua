local function utf8len(input)
    local len  = string.len(input)
    local left = len
    local cnt  = 0
    local arr  = {0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc}
    while left ~= 0 do
        local tmp = string.byte(input, -left)
        local i   = #arr
        while arr[i] do
            if tmp >= arr[i] then
                left = left - i
                break
            end
            i = i - 1
        end
        cnt = cnt + 1
    end
    return cnt
end

local function utf8fill( input,row_max_num,target_num )
    local len  = string.len(input)
    local left = len
    local arr  = {0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc}
    local size = nil
    local total = 0
    local output = clone(input)
    while left ~= 0 do
        local tmp = string.byte(input, -left)
        local i   = #arr
        while arr[i] do
            if tmp >= arr[i] then
                left = left - i
                break
            end
            i = i - 1
        end

        if i > 1 then
            size = 1
        else
            size = 0.5
        end
        total = total + size
    end

    while total < target_num do
        output = output.."  "
        total = total + 0.5
    end
    return output
end

local FeatViewNew = class("FeatViewNew")

function FeatViewNew:ctor( )
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/feats.layout",true)
    wolf.UnitUIMgr:GetInstance():HideUI(self.ui)

    local layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    layout_feats:Hide()

    local Layout_matter = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_matter")
    Layout_matter:Hide()

    local btn_rank = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_top/btn_rank")
    UIbtn.MakeBtn(btn_rank, "feat_honor_rank", FeatMgr.EnterRankView)

    local btn_help = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_top/btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowRule()
    end)
    self.max_idx = -1
    local box = wolf.UnitUIMgr:GetUINode(layout_feats, "box_feat")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowHornorItem(event,nil)
    end)

    local btn_box = wolf.UnitUIMgr:GetUINode(layout_feats, "feats_box/btn")
    btn_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        FeatMgr.TryToOpenJungongChest(1)
    end)


    self.box_pro = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_top/box_pro")
    self.box_pro:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:UpdataFeatProItem(event)
    end)

    self.effects = wolf.UnitUIMgr:GetUINode(layout_feats, "img_effects")
    self.effects:Hide()
    self.matter_effect = wolf.UnitUIMgr:GetUINode(layout_feats, "matte_effects")
    self.matter_effect:Hide()
    self:HideRewards()
    self:HideItemTip()

    self.rotary_box = wolf.UnitUIMgr:GetUINode(layout_feats, "rotary_box")
    self.rotary_box:Hide()
    self.top_effects = wolf.UnitUIMgr:GetUINode(layout_feats, "img_top_effects")
    self.top_effects:Hide()
    self.feats_box = wolf.UnitUIMgr:GetUINode(layout_feats, "feats_box")
    self.feats_box:Hide()
    self.lock_recive = false
end

function FeatViewNew:Start( )
    
end

function FeatViewNew:Over( )
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)

    self.data_honorSection = nil
end

function FeatViewNew:Refresh( data,overlook )
    data.dailyQuestInfo.questList = data.dailyQuestInfo.questList or {}
    local count = #data.dailyQuestInfo.questList
    local Layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    Layout_feats:Show()
    self.finish_queue = {}
    local box = wolf.UnitUIMgr:GetUINode(Layout_feats, "box_feat")--panel_box
    box:SetItemNum(count)
    self:UpdataChestNum()
    self:UpdataTopPanel(data.honorInfo)
    self.data_honorSection = data.honorInfo.honorSection
    self:SetBoxRotary(data.honorInfo.chestNum)
    Layout_feats:Show()
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    FeatMgr.auto = true
    FeatMgr.CheckTask()
    -- Utils.DebugLog("Feat",self.finish_queue)
    -- if #self.finish_queue > 0 and not overlook then
    --  local idx = self.finish_queue[#self.finish_queue].idx
    --  self.timer = wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
    --         if self.timer then
    --             self.timer:TimerOver()
    --             self.timer = nil
    --         else
    --             return
    --         end
    --      FeatMgr.TryToFinishDaily( idx )
    --  end, 1, true)
    -- end
end

function FeatViewNew:GetRotaryDatas( rotary_str )
    local datas = {}
    local str = clone(rotary_str)
    local pos = string.find(str,"-")
    local pos_s = 0
    

    while pos do
        local temp = string.sub(str,pos_s,pos - 1)
        local key = tonumber(temp)
        pos_s = pos + 1

        pos = string.find(str,",",pos_s)
        pos = pos or (string.len(str) + 1)
        temp = string.sub(str,pos_s,pos - 1)
        local value = tonumber(temp)

        if value > 0 then
            datas[#datas + 1] = {["key"] = key,["value"] = value}
        end
        
        pos_s = pos + 1
        pos = string.find(str,"-",pos_s)
    end
    self.rotary_datas = datas
    return datas 
end

function FeatViewNew:SetBoxRotary( rotary_str )
    
    rotary_str = rotary_str or " "

    local datas = self:GetRotaryDatas(rotary_str)

    local count = #datas


    local function PanelShow( evt,index )

        if not index then
            local objectData = evt:GetData_object()
            index = objectData:GetKey()
            local key = objectData:GetKey()
        end
        local data = datas[index + 1]
        local item = self.rotary_box:GetItem(index)
        local img_name = self:GetBoxImag(data.key)
        local img_box = wolf.UnitUIMgr:GetUINode(item, "img_box")
        img_box:SetImageInfo(img_name)
        local num = data.value
        local label = wolf.UnitUIMgr:GetUINode(item, "label")
        label:Hide()
        -- label:SetTextStr("X"..data.value)

        local btn = wolf.UnitUIMgr:GetUINode(item, "btn")
        btn:Hide()
    end

    self.rotary_box:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_C, PanelShow)
    self.rotary_box:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_NC, PanelShow)
    self.rotary_box:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Active, function ( event )
        local objectData = event:GetData_object()
        local index = objectData:GetKey() + 1
        self.act_idx = index - 1
        local data = datas[index]
        self:ChangeChestBox(data.key,data.value)
    end)


    self.rotary_box:SetItemNum(count)
    self.rotary_box:SetLogicNum(count)
    self.rotary_box:Show()

    -- self.feats_box:Show()

    for i = 0,count - 1 do
        PanelShow(nil,i)
    end

    self.rotary_box:SetActiveItem(count - 1,true)

    if count == 0 then
        self.feats_box:Hide()
        self:HideChangeChestBtn()
    elseif count > 1 then
        self:ShowChangeChestBtn()
    else
        self:HideChangeChestBtn()
    end
end

function FeatViewNew:ChangeChestBox( type,num )
    local img_name = self:GetBoxImag(type)
    local img_box = wolf.UnitUIMgr:GetUINode(self.feats_box, "img_box")
    img_box:SetImageInfo(img_name)
    local label = wolf.UnitUIMgr:GetUINode(self.feats_box, "label")
    -- label:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("feat_chest_num_tip"),num))
    label:SetTextStr(" ")

    local btn = wolf.UnitUIMgr:GetUINode(self.feats_box, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if self.lock_recive then
            return
        end
        self.lock_recive = true
        if self.data_honorSection[type].isRandom then
            FeatMgr.TryToOpenRandomChest(1, type, num)
        else
            FeatMgr.TryToOpenJungongChest(1, type, num )
        end
    end)
    self.feats_box:Show()
    self.effects:Hide()
    self.effects:SetLocalScale(cc.p(0.7,0.7))
    -- Utils.Delay(function ( ... )
    --     self.effects:Hide()
    -- end,0.5)
end

function FeatViewNew:UpdataChestNum( chest_num )
    -- local Layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    -- local label_chest_num = wolf.UnitUIMgr:GetUINode(Layout_feats, "label_chest_num")
 --    chest_num = chest_num or  ValueModify.GetValue(ValueModify.type.honorChest)
 --    label_chest_num:SetTextStr("X"..chest_num)
end

function FeatViewNew:UpdataTopPanel( datas )
    if not datas then
        return
    end

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local panel = wolf.UnitUIMgr:GetUINode(layout, "panel_top")
    local honor = ValueModify.GetValue(ValueModify.type.honor)
    local exp = ValueModify.GetValue(ValueModify.type.player_exp)
    local max_exp = ValueModify.GetValue(ValueModify.type.next_Lv_exp)
    local label_value = wolf.UnitUIMgr:GetUINode(panel, "img_hornor_bg/label_value")
    label_value:SetTextStr(tostring(honor))
    local cur = datas.honor
    local label_hornor_tip = wolf.UnitUIMgr:GetUINode(panel, "label_hornor_tip")
    label_hornor_tip:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("feat_honor_exp_reward")..math.min(cur,1000).."/"..1000)--
    self.hornor_infos = datas.honorSection
    self.box_pro:SetItemNum(#self.hornor_infos)
    for i=1,#self.hornor_infos do
        local recv = self.hornor_infos[i].alreadyReceive
        self.max_idx = i
        if not recv then
            break
        end
    end
    if self.max_idx  > -1 then
        self.box_pro:SetFirstItem(self.max_idx - 1)
    end
end

function FeatViewNew:UpdataFeatProItem( event,index )
    local idx = nil
    local ui = nil
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local box = self.box_pro

    if event then
        local item = event:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
        -- MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("store_buy_suc_tip"))
    end

    local data = self.hornor_infos[idx + 1]
    local last = 0

    if self.hornor_infos[idx] then
        last = self.hornor_infos[idx].honor
    end

    if not data then
        ui:Hide()
        return
    end

    local cur = ValueModify.GetValue(ValueModify.type.honor)
    local i = idx + 1
    local box = wolf.UnitUIMgr:GetUINode(ui, "img_box")
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn_1")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if data.honor <= cur then
            FeatMgr.TryToReceiveChestRewards( i )
        elseif data.alreadyReceive then
            -- FeatMgr.TryToReceiveChestRewards( i )
        else
            FeatMgr.GetChestRewardInfo(i,function ( rewards )
                local texts = nil 
                if data.isRandom then
                    texts = string.format(wolf.TranslateMgr:GetInstance():GetText("feat_chest_reward_hornor_sp_tip"),data.honor)
                else
                    texts = string.format(wolf.TranslateMgr:GetInstance():GetText("feat_chest_reward_hornor_tip"),data.honor)
                end
                PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewards, RewardsState.unavailable, "mission_reward_chest", texts, DialogSign.none))
            end)
        end
    end)
    local label = wolf.UnitUIMgr:GetUINode(box, "label")
    -- label:SetTextStr("X"..tostring(data.chestNum))
    label:SetTextStr(" ")

    local img_ok = wolf.UnitUIMgr:GetUINode(ui, "img_ok_1")
    img_ok:Hide()

    local line = wolf.UnitUIMgr:GetUINode(ui, "img_line")
    label = wolf.UnitUIMgr:GetUINode(line, "label")
    label:SetTextStr(tostring(data.honor))
    self:HideBoxParticle(box)

    if data.alreadyReceive then
        -- box:SetImageFileInfo("Data/Art/UI/icon_item.plist")
        box:SetImageInfo(self:GetBoxImag(data.chestType,true))
        self:HideBoxParticle(box)
        -- self:HideHalo(box)
        img_ok:Show()
    else
        -- box:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
        box:SetImageInfo(self:GetBoxImag(data.chestType))
    end

    local pro = wolf.UnitUIMgr:GetUINode(ui, "pro")
    pro:SetMaxNum(100)
    local img_pro = wolf.UnitUIMgr:GetUINode(ui, "img_pro")
    img_pro:Hide()
    if data.honor >= cur then
        local dis = data.honor - last
        local cur_num =  cur - last
        cur_num = math.max(0,cur_num)
        cur_num = cur_num / dis
        pro:SetCurNum(cur_num * 100,true)
        pro:Show()
        line:SetUIState(false)
    else
        -- box:SetUIState(true)
        line:SetUIState(true)
        -- pro:SetCurNum(400,true)
        pro:Hide()
        img_pro:Show()
        if not data.alreadyReceive then
            self:ShowBoxParticle(box)
        end

        if not data.alreadyReceive then
            self:ShowBtnEffects(box)
        else
            self:HideBtnEffects(box)
        end
    end

    local clip_start = wolf.UnitUIMgr:GetUINode(ui, "clip_start")
    clip_start:Hide()
    if i == 1 then
        clip_start:Show()
    end

    local clip_end = wolf.UnitUIMgr:GetUINode(line, "clip_end")
    if #self.hornor_infos == i then
        line:SetImageInfo("")
        clip_end:Show()
    else
        line:SetImageInfo("common_miwu_duihuabian")
        clip_end:Hide()
    end

end

-- 1.杀敌2.攻城3.取将首级
function FeatViewNew:ShowHornorItem( evt,index )
    local idx = nil
    local ui = nil
    local addStrs = {[3] = wolf.TranslateMgr:GetInstance():GetText("san_slg_score"),[1] = " ",[2]=" "}

    if ProductLine.UseJPSixWaves then
        addStrs[3] = wolf.TranslateMgr:GetInstance():GetText("arena_fight_point")
    end

    local layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")

    local box = wolf.UnitUIMgr:GetUINode(layout_feats, "box_feat")

    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
    end

    --数据
    local data = FeatMgr.GetHonorInfoByIndex(idx + 1)
    local taskInfo = {}
    data.requestList[1].last_num = data.requestList[1].last_num or 0
    taskInfo.completed = data.requestList[1].completed
    taskInfo.requestName = data.requestList[1].requestName
    taskInfo.currVal = data.requestList[1].currVal
    taskInfo.needVal = data.requestList[1].needVal
    taskInfo.requestId = data.requestList[1].requestId
    taskInfo.last_num = data.requestList[1].last_num
    taskInfo.taskVid = data.taskVid
    Utils.DebugLog("Feat",data)
    local cur = taskInfo.currVal - taskInfo.last_num
    local need = taskInfo.needVal - taskInfo.last_num
    local name = data.name
    local honor = data.rewardList[1].num
    local img_names = "common_gongxun_renwukuang_diwen"..data.taskVid
    --ui
    local img_sign = wolf.UnitUIMgr:GetUINode(ui, "img_sign")
    img_sign:SetImageInfo(img_names)
    local label_title = wolf.UnitUIMgr:GetUINode(ui, "label_title")
    label_title:SetTextStr(name)
    Utils.DebugLog("Feat","set")
    Utils.DebugLog("Feat",name)
    -- label_title:Hide()
    local label = wolf.UnitUIMgr:GetUINode(ui, "img_pro_bg/label")
    label:SetTextStr(Utils.GetValueStr(taskInfo.currVal).."/"..Utils.GetValueStr(taskInfo.needVal)..addStrs[data.taskVid])

    local pro = wolf.UnitUIMgr:GetUINode(ui, "img_pro_bg/pro")
    pro:SetMaxNum(need)
    pro:SetCurNum(cur, true)

    local label_value = wolf.UnitUIMgr:GetUINode(ui, "label_value")
    label_value:SetTextStr("+"..honor)

    local btn_help = wolf.UnitUIMgr:GetUINode(ui, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        local tip = "feat_task_tip"..taskInfo.taskVid
        self:ShowItemTip(idx,tip)
    end)

    if cur >= need then
        Utils.DebugLog("Feat","autoGet"..cur.."/"..need)
        table.insert(self.finish_queue,1,{idx = idx + 1,task = data})
        -- FeatMgr.TryToFinishDaily(idx + 1)
    end

end

function FeatViewNew:ShowGetChestBoxEffects( idx )
    MessageInfo.ShowMsgError("feat_recv_tip")
    self.matter_effect:Show()
    local layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local item = self.box_pro:GetItemControl(idx - 1)
    -- local box = wolf.UnitUIMgr:GetUINode(item, "panel_top/panel_pro/img_box_"..idx)
    local btn = wolf.UnitUIMgr:GetUINode(item, "btn_1")
    local pos = btn:GetWorldPos()
    local data = FeatMgr.dataMgr:GetHonorInfo().honorInfo.honorSection[idx]
    self.effects:SetImageInfo(self:GetBoxImag(data.chestType))
    self.effects:SetWorldPos(pos)
    self.effects:Show()
    self:MoveToChestBox()
    -- self:ShowBtnEffects( btn )

end

function FeatViewNew:ShowBtnEffects( box )
    self:HideBtnEffects(box)
    box:PlayUser(UIAct.user_0)
    box:AddEventLua(Evt.Evt_Core_UI_Action_Over, function ( ... )
        box:PlayUser(UIAct.user_0)
    end)
end

function FeatViewNew:HideBtnEffects( box )
    box:AddEventLua(Evt.Evt_Core_UI_Action_Over, function ( ... )
    end)
    box:BreakPlay()
end

function FeatViewNew:MoveToChestBox(  )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    
    local label_chest_num = wolf.UnitUIMgr:GetUINode(self.feats_box, "label")
    local scale = self.feats_box:GetWorldScale()
    local size = self.feats_box:GetSize()
    size.x = size.x * scale.x
    size.y = size.y * scale.y
    local to_scale = 3.2
    local o_scale = self.effects:GetLocalScale().x
    self.effects:SetLocalScale(cc.p(to_scale,to_scale))
    local pos = cc.p(self.feats_box:GetWorldPos().x ,self.feats_box:GetWorldPos().y)
    self.effects:SetLocalScale(cc.p(o_scale,o_scale))
    local orgin_pos = self.effects:GetLocalPos()
    self.effects:SetWorldPos(pos)
    pos = self.effects:GetLocalPos()
    self.effects:SetLocalPos(orgin_pos)

    local function Change( )
        -- self.effects:SetLocalScale(o_scale)
        self:ChangeChest()
    end

    local delay = function ( ... )
        local delay = wolf.DoDelayTime:Create(0)
        local change = wolf.DoCallFunc:Create(Change)
        local actions = {delay,change}
        local action = wolf.DoSequence:Create(unpack(actions))
        self.effects:RunAction(action)
    end
    MainUI.MoveTo(self.effects,pos,1.0,delay,to_scale)

    -- local move = wolf.DoMoveTo:Create(1.0, pos)
    -- local change = wolf.DoCallFunc:Create(function (  )
    --     self:ChangeChest()
    -- end)
    -- local delay = wolf.DoDelayTime:Create(0.1)
    -- local actions = {move,delay,change}
    -- local action = wolf.DoSequence:Create(unpack(actions))
    -- self.effects:RunAction(action)
end

function FeatViewNew:ChangeChest( )
    -- self.effects:Hide()
    self.top_effects:Hide()
    self.matter_effect:Hide()
    FeatMgr.LoadMainInfo()
end

function FeatViewNew:ShowHornorEffects( idx )
    MessageInfo.ShowMsgError("feat_recv_tip")
end

function FeatViewNew:ShowRewards( datas ,justShowRewards )
    self:ShowMask()
    local function Open(  )
        Utils.ShowRewards(datas.rewards,function ( ... )
            FeatMgr.view:SetBoxRotary( datas.chestNum )
            self.lock_recive = false
            self:HideMask()
        end)
    end
    if justShowRewards then
        Open()
    else
        self:PlayOpenEffects(Open)
    end
end

function FeatViewNew:PlayOpenEffects( calback )
    UIHelper.RunImageDB(self.top_effects,calback)
    local type = self.rotary_datas[self.act_idx + 1].key
    local image_info = self:GetBoxImag(type,true)
    
    local item = self.rotary_box:GetItem(self.act_idx)
    local img_box = wolf.UnitUIMgr:GetUINode(item, "img_box")
    img_box:SetImageInfo(image_info)
    
    local img_box = wolf.UnitUIMgr:GetUINode(self.feats_box, "img_box")
    -- img_box:Hide()
    img_box:SetImageInfo(image_info)
end

function FeatViewNew:SetRewardBoxPos( box,itemCount )
    local x = -468
    local size = box:GetSize()
    local item = box:GetItemControl(0)
    local itemSize = item:GetSize()
    local offset = 0
    if itemCount < 5 then
        offset = size.x / 2 - ( itemCount * itemSize.x ) / 2
    end
    
    box:SetLocalPos(cc.p(x + offset,box:GetLocalPos().y))
end

function FeatViewNew:HideRewards()
    local layout_box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local panel_reward = wolf.UnitUIMgr:GetUINode(layout_box, "panel_reward")
    panel_reward:Hide()
end

function FeatViewNew:CheckTexts( label,font_size )
    local size = label:GetSize()
    local str = label:GetTextStr()
    local _,row = Utils.GetStrToolInstance().utf8PageArr(str,size,font_size)
    return row
end

function FeatViewNew:ShowItemTip( idx,tip )
    Utils.DebugLog("Feat","FeatViewNew:ShowItemTip"..idx.." : "..tip)
    local layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local panel_help_tip = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_help_tip")
    local label_help = wolf.UnitUIMgr:GetUINode(panel_help_tip, "label_help")
    label_help:SetTextStr(tip)
    UIHelper.SetUISize(label_help,250,110)
    local font_size = 18
    local row = self:CheckTexts(label_help,font_size)
    local size = label_help:GetSize()
    size.y = font_size * row + 15
    UIHelper.SetUISize(label_help,nil,size.y)
    label_help:SetLocalPos(cc.p(20,0))
    -- size.y = size.y
    UIHelper.SetUISize(panel_help_tip,nil,size.y)
    local box = wolf.UnitUIMgr:GetUINode(layout_feats, "box_feat")
    local item = box:GetItemControl(idx)
    local btn_help = wolf.UnitUIMgr:GetUINode(item, "btn_help")
    local pos = btn_help:GetWorldPos()
    local size = btn_help:GetSize()
    local scale = btn_help:GetWorldScale()
    size.x = size.x * scale.x
    size.y = size.y * scale.y
    pos.x = pos.x + size.x * 1.3
    pos.y = pos.y + size.y / 2 - panel_help_tip:GetSize().y / 2 * panel_help_tip:GetWorldScale().y
    panel_help_tip:SetWorldPos(pos)
    panel_help_tip:Show()

    local btn_hide_tip = wolf.UnitUIMgr:GetUINode(layout_feats, "btn_hide_tip")
    btn_hide_tip:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:HideItemTip()
    end)
    btn_hide_tip:Show()
end

function FeatViewNew:HideItemTip( )
    local layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local panel_help_tip = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_help_tip")
    panel_help_tip:Hide()
    local btn_hide_tip = wolf.UnitUIMgr:GetUINode(layout_feats, "btn_hide_tip")
    btn_hide_tip:Hide()
end

function FeatViewNew:ShowRule(  )
    PageMgr.OpenView("src.app.feats.view.FeatsRule", nil,{self.ui})
end

function FeatViewNew:ShowBoxParticle( box )
    local particle = wolf.UnitUIMgr:GetUINode(box, "panel/particle")
    particle:Show()
end

function FeatViewNew:HideBoxParticle( box )
    local particle = wolf.UnitUIMgr:GetUINode(box, "panel/particle")
    particle:Hide()
end

function FeatViewNew:ShowChangeChestBtn( )
    local panel_left_btn = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats/panel_left_btn")
    panel_left_btn:Show()
    local btn = wolf.UnitUIMgr:GetUINode(panel_left_btn, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        local idx = self.act_idx + 1
        if idx > self.rotary_box:GetItemNum() - 1 then
            idx = 0
        end
        self.feats_box:Hide()
        self.rotary_box:SetActiveItem(idx)
    end)

    local panel_right_btn = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats/panel_right_btn")
    panel_right_btn:Show()
    local btn = wolf.UnitUIMgr:GetUINode(panel_right_btn, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        local idx = self.act_idx - 1
        if idx < 0 then
            idx = self.rotary_box:GetItemNum() - 1
        end
        self.feats_box:Hide()
        self.rotary_box:SetActiveItem(idx)
    end)
end

function FeatViewNew:HideChangeChestBtn( )
    local panel_left_btn = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats/panel_left_btn")
    panel_left_btn:Hide()

    local panel_right_btn = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats/panel_right_btn")
    panel_right_btn:Hide()
end

function FeatViewNew:ShowMask(  )
    
    local Layout_matter = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_matter")
    Layout_matter:Show()
end

function FeatViewNew:HideMask(  )
    local Layout_matter = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_matter")
    Layout_matter:Hide()
end

function FeatViewNew:GetBoxImag( type,isOpen )
    -- Utils.DebugLog("Feat","FeatViewNew:GetBoxImag")
    -- Utils.DebugLog("Feat",type)
    local imag_name = nil
    
    if not isOpen then
        if type == 1 or type == 3 or type == 4 or type == 6 then
            imag_name = "honorChest_1_close"
        elseif type == 2 or type == 5 then
            imag_name = "honorChest_2_close"
        elseif type == -4 then
            imag_name = "baowubaoxiang_purple"
        else
            imag_name = "honorChest_3_close"
        end
    else
        if type == 1 or type == 3 or type == 4 or type == 6 then
            imag_name = "honorChest_1_open"
        elseif type == 2 or type == 5 then
            imag_name = "honorChest_2_open"
        elseif type == -4 then
            imag_name = "baowubaoxiang_purple"
        else
            imag_name = "honorChest_3_open"
        end
    end

    return imag_name
end

-- function FeatViewNew:HideHalo( box )
--     box:RemoveAllAction()
--     box:UseShader(ShaderType.null, true)
-- end

return FeatViewNew