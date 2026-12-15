--国家诏令
local WNationTaskView = class("WNationTaskView")
local TaskTypes = {
    None = 0,
    Defeat = 1,      -- 攻守城池
    Expansion = 2,   -- 开疆扩土
    Savage = 3,      -- 蛮族入侵
    TJXR = 4,        -- 天降祥瑞
    SDZ = 5,         -- 闪电战
}

function WNationTaskView:ctor(root)
    self.type = TaskTypes.None
    self.tjxr_occupy = {[1] = {}, [2] = {}, [3] = {}, [4] = {}, [5] = {},} -- 各个势力占领的城池
    self.sdz_turn = nil  -- 当前闪电战轮次
    self.root = root
    self.root:Hide()
    self.max_city = WCityMgr.GetCityNum()

    self.cityInfo = Config.GetDataWithId("world_city", "id")
end

function WNationTaskView:Start()
    self:Refresh()
end

function WNationTaskView:SetVisible(visible)
    
    if visible then
        self:Start()
    else
        self.root:Hide()
    end
end

function WNationTaskView:Refresh()
    self:RequestTask(function(data, state)
        self.tjxr_occupy = {[1] = {}, [2] = {}, [3] = {}, [4] = {}, [5] = {},}
        self:UpdataUI(data, state)
    end)
end

local function fill( target,sign_texts,text_item )
    local texts = ""
    local pos_s,pos_e = string.find(target,sign_texts)
    local pos_f = 0
    while pos_s do
        texts = texts..string.sub(target,pos_f,pos_s - 1)
        texts = texts..text_item
        pos_f = pos_e + 1
        pos_s,pos_e = string.find(target,sign_texts,pos_f)
    end
    texts = texts..string.sub(target,pos_f)
    return texts
end


function WNationTaskView:UpdataUI(data, state)
    self.type = data.taskId
    local left_time = data["taskData"..self.type].leftMilsec
    local panel_next_task_tip = wolf.UnitUIMgr:GetUINode(self.root, "panel_next_task_tip")
    local nation_data = data["taskData"..self.type]

    if WNTaskMgr.STATE.OVER ~= state then
        panel_next_task_tip:Hide()
    else
        local tip = "nation_task_end_tip"
        panel_next_task_tip:Show()
        if (self.type == TaskTypes.Expansion or self.type == TaskTypes.Savage) and data["taskData"..self.type].turn < 3 then
            tip = "nation_task_turn_end_tip"
        else
            if self.type == TaskTypes.SDZ then
                local bRet = true
                for _, turnInfo in ipairs(nation_data.turns) do
                    if turnInfo.requestList and not (not turnInfo.requestList[1].canReward and turnInfo.requestList[1].failState == 2) then
                        bRet = false
                        break
                    end
                end
                panel_next_task_tip:SetVisible(bRet)
            else
                if nation_data.requestList and not (not nation_data.requestList[1].canReward and nation_data.requestList[1].failState == 2 and not nation_data.requestList[2].canReward and nation_data.requestList[2].failState == 2) then
                    panel_next_task_tip:Hide()
                end
            end
        end

        tip = wolf.TranslateMgr:GetInstance():GetText(tip)

        tip = fill(tip,"\\n","\n")
        local label = wolf.UnitUIMgr:GetUINode(panel_next_task_tip, "label")
        label:SetTextStr(tip)
    end
    self:ChangeTaskViewByType(data)
end

function WNationTaskView:ChangeTaskViewByType( data )
    
    if self.type == TaskTypes.Defeat or self.type == TaskTypes.SDZ then
        local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_1")
        local panel_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip")
        panel_tip:Hide()
        local panel_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro")
        panel_pro:Hide()
        local panel_tjxr = wolf.UnitUIMgr:GetUINode(panel, "panel_tjxr")
        panel_tjxr:Hide()
        wolf.UnitUIMgr:GetUINode(panel, "panel_btns"):SetVisible(self.type == TaskTypes.SDZ)
        wolf.UnitUIMgr:GetUINode(panel, "panel_title/img_sdz"):SetVisible(self.type == TaskTypes.SDZ)

        local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_2")
        local panel_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip")
        panel_tip:Hide()
        local panel_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro")
        panel_pro:Hide()
        local panel_tjxr = wolf.UnitUIMgr:GetUINode(panel, "panel_tjxr")
        panel_tjxr:Hide()
        if self.type == TaskTypes.Defeat then
            self:UpdataDefeat(data)
        else
            self:UpdataSDZ(data)
        end
    elseif self.type == TaskTypes.Expansion then
        local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_1")
        local panel_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city")
        panel_city:Hide()
        local panel_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip")
        panel_tip:Hide()
        local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward")
        panel_reward:Hide()
        local panel_tjxr = wolf.UnitUIMgr:GetUINode(panel, "panel_tjxr")
        panel_tjxr:Hide()
        local panel_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro")
        panel_pro:Show()

        local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_2")
        local panel_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip")
        panel_tip:Show()
        local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward")
        panel_reward:Show()
        local panel_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city")
        panel_city:Hide()
        local panel_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro")
        panel_pro:Hide()
        local panel_tjxr = wolf.UnitUIMgr:GetUINode(panel, "panel_tjxr")
        panel_tjxr:Hide()
        self:UpdataExpansion(data)
    elseif self.type == TaskTypes.Savage then
        local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_1")
        local panel_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city")
        panel_city:Hide()
        local panel_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip")
        panel_tip:Hide()
        local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward")
        panel_reward:Hide()
        local panel_tjxr = wolf.UnitUIMgr:GetUINode(panel, "panel_tjxr")
        panel_tjxr:Hide()
        local panel_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro")
        panel_pro:Show()

        local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_2")
        local panel_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip")
        panel_tip:Show()
        local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward")
        panel_reward:Show()
        local panel_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city")
        panel_city:Hide()
        local panel_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro")
        panel_pro:Hide()
        local panel_tjxr = wolf.UnitUIMgr:GetUINode(panel, "panel_tjxr")
        panel_tjxr:Hide()
        self:UpdataSavage(data)
    elseif self.type == TaskTypes.TJXR then
        local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_1")
        local panel_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city")
        panel_city:Hide()
        local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward")
        panel_reward:Hide()
        local panel_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip")
        panel_tip:Hide()
        local panel_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro")
        panel_pro:Hide()
        local img_statue = wolf.UnitUIMgr:GetUINode(panel, "img_statue")
        img_statue:Hide()
        local panel_tjxr = wolf.UnitUIMgr:GetUINode(panel, "panel_tjxr")
        panel_tjxr:Show()

        local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_2")
        local panel_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip")
        panel_tip:Hide()
        local panel_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city")
        panel_city:Hide()
        local panel_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_pro")
        panel_pro:Hide()
        local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward")
        panel_reward:Show()
        local img_statue = wolf.UnitUIMgr:GetUINode(panel, "img_statue")
        img_statue:Hide()
        local panel_tjxr = wolf.UnitUIMgr:GetUINode(panel, "panel_tjxr")
        panel_tjxr:Show()

        self:UpdateTJXRView(data)
    else
        return
    end

    self.root:Show()
end

local typs = {Defeat = 0,Attack = 1}

--攻守
function WNationTaskView:UpdataDefeat( data )
    local task_name = nil
    local city_name = nil
    local left_time = data["taskData"..self.type].leftMilsec
    local task_time = nil
    local rewards = {base = {},other = {}}
    local statue = nil
    local next_time = nil
    local city_id = nil
    local turn = nil
    local nation_rank = data["taskData"..self.type].nationRank
    local forceProcess = nil
    local requestList = data["taskData"..self.type].requestList or {}
    local task = nil
    local panel = nil
    local pro = nil
    local taskIntro = ""
    local mode = 0
    --攻守城池
    for i=1,#requestList do
        task = requestList[i]
        task_name = task.requestName
        rewards.base = task.basicReward
        rewards.other = task.taskReward
        taskIntro = task.taskIntro
        local _city_id = task.areaId
        -- task_time = 
        statue = task.isSucc
        mode = task.mode

        panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_"..i)

        local img_statue = wolf.UnitUIMgr:GetUINode(panel, "img_statue")

        if statue then
            img_statue:SetImageInfo("guojiarenwu_shengli")
        else
            img_statue:SetImageInfo("guojiarenwu_shibai")
        end
        wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Hide()
        local tip = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/label_tip")
        tip:SetTextStr(" ")
        if task.turnState ~= 2 then
            img_statue:Hide()
        else
            img_statue:Show()
            if not statue then
                wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Show()
                tip:SetTextStr("emperor_rule_info_4")
                tip:SetTextTemplate("new_ts4")
            else
                wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Hide()
                tip:SetTextStr("emperor_rule_info_3")
                tip:SetTextTemplate("new_ts2")
            end
        end

        local img_name = nil

        if mode == typs.Defeat then
            img_name = "common_guojiarenwu_shou"
        else
            img_name = "common_guojiarenwu_gong"
        end
        self:SetTitle(panel,task_name,img_name)
        local timer = wolf.UnitUIMgr:GetUINode(panel, "panel_city/timer")
        self:SetTimerUI( timer,left_time,function ( ... )
            self:Refresh()
        end )   
        local label = wolf.UnitUIMgr:GetUINode(panel, "panel_city/label")
        label:SetTextStr(taskIntro.." :")
        local label_task_exp_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_city/label_task_exp_tip")
        label_task_exp_tip:SetTextStr("胜利国家经验+3，失败+1")
        local btn_to_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city/btn_to_city")
        btn_to_city:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            -- Utils.DebugLog("WNationTaskView",_city_id)
            if not _city_id then
                return
            end
            PageMgr.CloseMgr()
            local timer = nil
            local function ArrowOver()
                local arrow = WViewMgr.NTNd:GetChildByName("arrow")
                if arrow then
                    arrow:UnActive()
                    arrow = nil
                    if timer then wolf.TimerMgr:GetInstance():RemoveTimer(timer) end
                    timer = nil
                end
            end
            
            local function ShowArrow(  )
                ArrowOver()
                WViewMgr.MoveTo(WRoadMgr.GetCityPos(_city_id), true)
                local arrow = display.newAction()
                arrow:SetFileInfo("Data/Art/Action/city/effect.action")
                arrow:SetAction("arrow")
                arrow:SetNodeName("arrow")
                arrow:Play()
                WViewMgr.NTNd:AddChild(arrow) 
                arrow:SetLocalPos(cc.pAdd(WRoadMgr.GetCityPos(_city_id), cc.p(0, 70)))
                timer = wolf.TimerMgr:GetInstance():CreateTimer(ArrowOver, 5)
            end

            if PageMgr.IsInWorldScene() then
                ShowArrow()
            else
                PageMgr.EnterScene("WorldScene",nil,ShowArrow)
            end
        end)
        local terrain = WCityMgr.GetCityTerrain(_city_id)
        local img_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city/img_city")
        img_city:SetImageInfo(tostring(terrain))
        local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_1")
        self:SetRewards(panel_reward,rewards.base)

        local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2")
        self:SetRewards(panel_reward,rewards.other)

        local btn_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/btn_reward")
        local idx = i
        self:SetBtn(btn_reward,task.canReward,task.failState,function ( ... )
            self:RecvRewards(idx - 1)
        end)
        local label_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/label_tip")
        label_tip:Hide()
    end    
end

--开疆扩土
function WNationTaskView:UpdataExpansion( data )
    local nationRank = data["taskData"..self.type].nationRank
    local city_num = nil
    local label = nil
    local pro = nil
    local turn = data["taskData"..self.type].turn

    self:SetTitle(wolf.UnitUIMgr:GetUINode(self.root, "panel_1"),"nation_task_expansion_city_tip")
    -- local label_title = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_title/label_title")
    -- label_title:SetTextStr("nation_task_expansion_city_tip")
    local results = data["taskData"..self.type].resultMap
    for i=1,3 do
        city_num = nationRank[i].value
        label = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_pro/img_force_"..i.."/img_label/label")
        label:SetTextStr(tostring(city_num))

        pro = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_pro/panel_pro_"..i.."/pro")
        pro:SetMaxNum(self.max_city)
        pro:SetCurNum(city_num,true)

        for idx=1,3 do
            local result = results[idx]
            local img = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_pro/panel_pro_"..i.."/img_"..idx)
            if idx > turn then
                img:Hide()
            elseif idx == turn and data["taskData"..self.type].turnState ~= 2 then
                img:SetImageInfo("guojiarenwu_wenhao")
            else
                if result[tostring(i)] then
                    img:SetImageInfo("guojiarenwu_shen")
                else
                    img:SetImageInfo("guojiarenwu_fu")
                end
                img:Show()
            end
        end

    end
    local img_statue = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/img_statue")
    img_statue:Hide()

    
    local leftMilsec = data["taskData"..self.type].leftMilsec
    local cur = data["taskData"..self.type].currVal
    local max = data["taskData"..self.type].needVal
    local taskIntro = data["taskData"..self.type].taskIntro
    local rewards = data["taskData"..self.type].taskReward
    local baseRewards = data["taskData"..self.type].basicReward
    local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_2")

    self:SetTitle(panel,data["taskData"..self.type].taskName)

    -- local label_title = wolf.UnitUIMgr:GetUINode(panel, "panel_title/label_title")
    -- label_title:SetTextStr(data["taskData"..self.type].taskName)

    local label_task_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip/label_task_tip")
    label_task_tip:SetTextStr("nation_task_expansion_tip")

    local left_time = data["taskData"..self.type].leftMilsec
    local timer = wolf.UnitUIMgr:GetUINode(panel, "panel_tip/timer")
    self:SetTimerUI( timer, left_time)
    local label_task_exp_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip/label_task_exp_tip")
    label_task_exp_tip:SetTextStr("每轮胜利国家经验+2，失败+1")
    local rich_task_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_tip/rich_task_pro")
    local rich_text = string.format(wolf.TranslateMgr:GetInstance():GetText("nation_task_turn_tip"),
        wolf.TranslateMgr:GetInstance():GetText("san_slg_num_"..turn))
    local template = "new_ts2"
    if cur < max then
        template = "new_ts4"
    end
    rich_text = Utils.GenerateHtmlStr(
            {rich_text, "new_common2", 24},
            {cur.."/"..max, template, 20}
        )
    rich_task_pro:SetTextStr(rich_text)

    local text = " "
    if turn > 1 and data["taskData"..self.type].isSucc then
        text = string.format(wolf.TranslateMgr:GetInstance():GetText("nation_task_savage_reward"),turn - 1,turn - 1)
    end
    local label_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/label_tip")
    label_tip:SetTextStr(text)
    label_tip:Hide()
    local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_1")
    self:SetRewards(panel_reward,baseRewards)

    local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2")
    self:SetRewards(panel_reward,rewards)

    local btn_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/btn_reward")
    self:SetBtn(btn_reward,data["taskData"..self.type].canReward,data["taskData"..self.type].failState,function ( ... )
        self:RecvRewards()
    end)

    local statue = data["taskData"..self.type].isSucc
    local img_statue = wolf.UnitUIMgr:GetUINode(panel, "img_statue")
    
    if statue then
        img_statue:SetImageInfo("guojiarenwu_shengli")
    else
        img_statue:SetImageInfo("guojiarenwu_shibai")
    end
    wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Hide()
    local tip = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/label_tip")
    tip:SetTextStr(" ")
    if data["taskData"..self.type].turnState ~= 2 then
        img_statue:Hide()
    else
        img_statue:Show()
        if not statue then
            wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Show()
            tip:SetTextStr("emperor_rule_info_4")
            tip:SetTextTemplate("new_ts4")
        else
            wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Hide()
            tip:SetTextStr("emperor_rule_info_3")
            tip:SetTextTemplate("new_ts2")
        end
    end
end

--蛮族
function WNationTaskView:UpdataSavage( data )
    local forceProcess = data["taskData"..self.type].forceProcess
    local turn_num = nil
    local turnCount = data["taskData"..self.type].turnCount
    local label = nil
    local pro = nil

    self:SetTitle(wolf.UnitUIMgr:GetUINode(self.root, "panel_1"),"nation_task_savage_tip")    
    -- local label_title = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_title/label_title")
    -- label_title:SetTextStr("nation_task_savage_tip")
    for i=1,3 do
        turn_num = forceProcess[i].turnId
        label = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_pro/img_force_"..i.."/img_label/label")
        local text = string.format(wolf.TranslateMgr:GetInstance():GetText("nation_task_turn_tip"),
        wolf.TranslateMgr:GetInstance():GetText("san_slg_num_"..turn_num))
        label:SetTextStr(text)

        pro = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_pro/panel_pro_"..i.."/pro")
        pro:SetMaxNum(turnCount)
        pro:SetCurNum(turn_num,true)

        local img_1 = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_pro/panel_pro_"..i.."/img_1")
        img_1:Hide()
        local img_2 = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_pro/panel_pro_"..i.."/img_2")
        img_2:Hide()
        local img_3 = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_pro/panel_pro_"..i.."/img_3")
        img_3:Hide()
    end
    local img_statue = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/img_statue")
    img_statue:Hide()

    local turn = data["taskData"..self.type].turn
    local leftMilsec = data["taskData"..self.type].leftMilsec
    local cur = data["taskData"..self.type].turn
    local max = turnCount
    local taskIntro = data["taskData"..self.type].taskIntro
    local rewards = {}
    rewards.base = data["taskData"..self.type].basicReward
    rewards.other = data["taskData"..self.type].taskReward
    local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_2")

    -- local label_title = wolf.UnitUIMgr:GetUINode(panel, "panel_title/label_title")
    -- label_title:SetTextStr(data["taskData"..self.type].taskName)

    self:SetTitle(panel,data["taskData"..self.type].taskName)    

    local label_task_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip/label_task_tip")
    label_task_tip:SetTextStr(taskIntro)

    local left_time = data["taskData"..self.type].leftMilsec
    local timer = wolf.UnitUIMgr:GetUINode(panel, "panel_tip/timer")
    self:SetTimerUI( timer, left_time)
    local label_task_exp_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_tip/label_task_exp_tip")
    label_task_exp_tip:SetTextStr("每轮胜利国家经验+1，失败+0")
    local rich_task_pro = wolf.UnitUIMgr:GetUINode(panel, "panel_tip/rich_task_pro")
    local rich_text = string.format(wolf.TranslateMgr:GetInstance():GetText("nation_task_turn_tip"),
        wolf.TranslateMgr:GetInstance():GetText("san_slg_num_"..turn))
    rich_text = Utils.GenerateHtmlStr(
            {cur.."/"..max, "new_common2", 24}
            -- {cur.."/"..max, "new_ts2", 20}
        )
    rich_task_pro:SetTextStr(rich_text)

    local text = " "
    if turn > 1 and data["taskData"..self.type].isSucc then
        text = string.format(wolf.TranslateMgr:GetInstance():GetText("nation_task_savage_reward"),turn - 1,turn - 1)
    end
    local label_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/label_tip")
    label_tip:SetTextStr(text)
    label_tip:Hide()
    local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_1")
    self:SetRewards(panel_reward,rewards.base)

    local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2")
    self:SetRewards(panel_reward,rewards.other)

    local btn_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/btn_reward")
    self:SetBtn(btn_reward,data["taskData"..self.type].canReward,data["taskData"..self.type].failState,function ( ... )
        self:RecvRewards()
    end)

    local statue = data["taskData"..self.type].isSucc
    local img_statue = wolf.UnitUIMgr:GetUINode(panel, "img_statue")
    
    if statue then
        img_statue:SetImageInfo("guojiarenwu_shengli")
    else
        img_statue:SetImageInfo("guojiarenwu_shibai")
    end
    wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Hide()
    local tip = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/label_tip")
    tip:SetTextStr(" ")
    if data["taskData"..self.type].turnState ~= 2 then
        img_statue:Hide()
    else
        img_statue:Show()
        if not statue then
            wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Show()
            tip:SetTextStr("emperor_rule_info_4")
            tip:SetTextTemplate("new_ts4")
        else
            wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Hide()
            tip:SetTextStr("emperor_rule_info_3")
            tip:SetTextTemplate("new_ts2")
        end
    end
end

-- 天降祥瑞
function WNationTaskView:UpdateTJXRView(data)
    local taskInfo = data["taskData"..self.type]
    local nationRank = taskInfo.nationRank
    local turn = taskInfo.turn
    local turnCnt = taskInfo.turnCount
    local winNationExp = taskInfo.winNationExp
    local loseNationExp = taskInfo.loseNationExp
    local leftMilsec = taskInfo.leftMilsec
    local totalMilsec = taskInfo.totalMilsec
    --
    self:SetOccupyCityByForceId(taskInfo.requestList)

    self:SetTitle(wolf.UnitUIMgr:GetUINode(self.root, "panel_1"), "nation_task_tjxr_curr_fighting")
    self:SetTitle(wolf.UnitUIMgr:GetUINode(self.root, "panel_2"), "nation_task_occupy_city")

    local panel_tjxr = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_tjxr")
    local panel_rank = wolf.UnitUIMgr:GetUINode(panel_tjxr, "panel_n_ranking")
    local page_result = wolf.UnitUIMgr:GetUINode(panel_tjxr, "panel_result/page_result")
    page_result:ClearPage()
    for i = 1, 3 do
        local panel_result = wolf.UnitUIMgr:GetUINode(panel_rank, tostring(i))
        local icon_union   = wolf.UnitUIMgr:GetUINode(panel_result, "icon_union")
        local lbl_pt       = wolf.UnitUIMgr:GetUINode(panel_result, "lbl_pt")
        local lbl_ranking  = wolf.UnitUIMgr:GetUINode(panel_result, "lbl_ranking")
        local icon_nation  = wolf.UnitUIMgr:GetUINode(panel_result, "icon_nation")
        local con_bar      = wolf.UnitUIMgr:GetUINode(panel_result, "bar_bg/con_bar")
        --
        icon_union:SetVisible(nationRank[i].isLeague)
        lbl_ranking:SetTextStr(string.format(Utils.GetString("world_task_tjxr_ranking"), nationRank[i].rank))
        lbl_pt:SetTextStr(string.format(Utils.GetString("nation_task_occupy_pt"), nationRank[i].point))
        icon_nation:SetImageInfo(Utils.GetForceIcon(nationRank[i].forceId))
        con_bar:SetIndex(nationRank[i].forceId-1)
        local bar = con_bar:GetControlByIndex(nationRank[i].forceId-1)
        bar:SetPercentage(nationRank[i].point/6, true)
    end
    --
    for forceid, _tOccupyInfo in pairs(self.tjxr_occupy) do
        local cnt = #_tOccupyInfo
        --
        if cnt > 0 then
            local ocy_city_bg  = wolf.UnitUIMgr:CreateUITemplate("panel_nt_city_occupy_bg")
            local lbl_nation   = wolf.UnitUIMgr:GetUINode(ocy_city_bg, "lbl_nation")
            local img_bg       = wolf.UnitUIMgr:GetUINode(ocy_city_bg, "img_bg")

            lbl_nation:SetTextStr(Utils.GetAreaName2(forceid))
            img_bg:SetImageInfo("guojiarenwu_xiangrui_guojia_bg"..forceid)
            local total_h = cnt*68
            UIHelper.SetUISize(img_bg, nil, total_h)
            UIHelper.SetUISize(ocy_city_bg, nil, total_h)
            local word_h = lbl_nation:GetContentSize().y
            lbl_nation:SetLocalPos(cc.p(lbl_nation:GetLocalPos().x, (total_h-word_h)/2+5))
            --
            local _tOcy = {}
            for i, ocyInfo in ipairs(_tOccupyInfo) do
                local ocy_city     = wolf.UnitUIMgr:CreateUITemplate("panel_nt_city_occupy")
                local btn_location = wolf.UnitUIMgr:GetUINode(ocy_city, "btn_location")
                local lbl_city     = wolf.UnitUIMgr:GetUINode(ocy_city, "lbl_city")
                local icon_nation  = wolf.UnitUIMgr:GetUINode(ocy_city, "icon_nation")
                local img_fg       = wolf.UnitUIMgr:GetUINode(ocy_city, "img_fg")

                local cityName = self.cityInfo[tostring(ocyInfo.areaId)].name
                lbl_city:SetTextStr(Utils.GetString(string.format(Utils.GetString("nation_task_tjxr_city_point"), cityName, taskInfo.basePoint)))
                icon_nation:SetImageInfo(Utils.GetForceIcon(forceid))
                img_fg:SetVisible(i < cnt)
                btn_location:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                    self:MoveTo(ocyInfo.areaId)
                end)
                table.insert(_tOcy, ocy_city)
                ocy_city_bg:AddChild(ocy_city)
                ocy_city:SetLocalPos(cc.p(0, (cnt-i)*68))
            end
            page_result:AddPage(ocy_city_bg)
        end
    end

    --    
    local panel_tjxr  = wolf.UnitUIMgr:GetUINode(self.root, "panel_2/panel_tjxr")
    local panel_tishi = wolf.UnitUIMgr:GetUINode(panel_tjxr, "panel_tishi")
    local panel_tip   = wolf.UnitUIMgr:GetUINode(panel_tjxr, "panel_tip")
    local btn_detail  = wolf.UnitUIMgr:GetUINode(panel_tip, "btn_detail")
    local lbl_rst_tip = wolf.UnitUIMgr:GetUINode(panel_tip, "lbl_task_result_tip")
    local lbl_round   = wolf.UnitUIMgr:GetUINode(panel_tip, "lbl_round")
    local rich_rank   = wolf.UnitUIMgr:GetUINode(panel_tip, "rich_ranking")
    local ui_timer    = wolf.UnitUIMgr:GetUINode(panel_tip, "timer")

    self:SetTimerUI(ui_timer, leftMilsec)

    local own_rank = 0
    for _, v in ipairs(nationRank) do
        if v.forceId == PlayerData.force then
            own_rank = v.rank
        end
    end
    lbl_round:SetTextStr(string.format(Utils.GetString("nation_task_turn_tip"), Utils.GetString("san_slg_num_"..turn)))
    local html_str = ""
    if own_rank > 1 then
        html_str = Utils.GenerateHtmlStr(
                        {string.format(Utils.GetString("world_task_tjxr_ranking"), own_rank), "new_common_24"},
                        {"left_bt", "new_common_24"},
                        {"nation_task_tjxr_obtain_help", "new_ts2", 24},
                        {"right_bt", "new_common_24"}
                    )
    else
        html_str = Utils.GenerateHtmlStr(
                        {string.format(Utils.GetString("world_task_tjxr_ranking"), own_rank), "new_common_24"}
                    )
    end
    rich_rank:SetTextStr(html_str)
    lbl_rst_tip:SetTextStr(string.format(Utils.GetString("world_task_tjxr_nation_exp_result"), 1, winNationExp, loseNationExp))
    local function ShowDetail()
        panel_tishi:SetVisible(not panel_tishi:IsVisible())
    end
    btn_detail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ShowDetail)

    local panel_reward = wolf.UnitUIMgr:GetUINode(self.root, "panel_2/panel_reward/panel_item_1")
    self:SetRewards(panel_reward, taskInfo.basicReward)
    local panel_reward = wolf.UnitUIMgr:GetUINode(self.root, "panel_2/panel_reward/panel_item_2")
    self:SetRewards(panel_reward, taskInfo.taskReward)

    local btn_reward = wolf.UnitUIMgr:GetUINode(self.root, "panel_2/panel_reward/btn_reward")
    self:SetBtn(btn_reward, taskInfo.canReward, taskInfo.failState, function()
        self:RecvRewards()
    end)
    --
    wolf.UnitUIMgr:GetUINode(self.root, "panel_2/panel_reward/label_tip"):Hide()
    wolf.UnitUIMgr:GetUINode(self.root, "panel_2/panel_reward/panel_item_2/label_tip"):SetTextStr("")
end

-- 闪电战
function WNationTaskView:UpdataSDZ( data )
    local taskInfo = data["taskData"..self.type]
    local turnsInfo = taskInfo.turns
    self.preTurn = nil
    self.sdzInfo = {}
    self.commonInfo = {}
    for _, info in ipairs(turnsInfo) do
        if info.isQuick then
            table.insert(self.sdzInfo, info)
        else
            table.insert(self.commonInfo, info)
        end
    end
    if not self.sdz_turn then
        self.sdz_turn = 1
        for _, info in ipairs(self.sdzInfo) do
            if self.sdz_turn < info.turn then
                self.sdz_turn = info.turn
            end
        end
    end
    local lbl_sdz = wolf.UnitUIMgr:GetUINode(self.ui, "panel_1/panel_title/lbl_sdz")
    lbl_sdz:SetVisible(taskInfo.quickObj and true or false)
    lbl_sdz:SetTextStr(taskInfo.quickObj and "nation_task_sdz_turn_chn_"..taskInfo.quickObj.quickType or "")
    wolf.UnitUIMgr:GetUINode(self.ui, "panel_1/panel_title/img_sdz"):SetVisible(taskInfo.quickObj and false or true)
    self:UpdateSDZView(self.sdzInfo[self.sdz_turn], 1)
    self:UpdateSDZView(self.commonInfo[1], 2)
    self:UpdateSDZBtnStatus()
end

function WNationTaskView:UpdateSDZView(taskInfo, i)
    local turn = taskInfo.turn
    local left_time = taskInfo.leftMilsec
    local total_time = taskInfo.totalMilsec
    local task = taskInfo.requestList[1]
    local task_name = task.requestName
    local taskIntro = task.taskIntro
    local _city_id = task.areaId
    local statue = task.isSucc
    local mode = task.mode
    local rewards = {}
    rewards.base = task.basicReward
    rewards.other = task.taskReward

    local panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_"..i)

    local img_statue = wolf.UnitUIMgr:GetUINode(panel, "img_statue")
    if statue then
        img_statue:SetImageInfo("guojiarenwu_shengli")
    else
        img_statue:SetImageInfo("guojiarenwu_shibai")
    end
    wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Hide()
    local tip = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/label_tip")
    tip:SetTextStr(" ")
    if task.turnState ~= 2 then
        img_statue:Hide()
    else
        img_statue:Show()
        if not statue then
            wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Show()
            tip:SetTextStr("emperor_rule_info_4")
            tip:SetTextTemplate("new_ts4")
        else
            wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2/panel_mask"):Hide()
            tip:SetTextStr("emperor_rule_info_3")
            tip:SetTextTemplate("new_ts2")
        end
    end

    local img_name = nil

    if mode == typs.Defeat then
        img_name = "common_guojiarenwu_shou"
    else
        img_name = "common_guojiarenwu_gong"
    end
    self:SetTitle(panel,task_name,img_name)
    local timer = wolf.UnitUIMgr:GetUINode(panel, "panel_city/timer")
    timer:SetVisible(left_time and left_time >= 0)
    if not self.preTurn then
        self:SetTimerUI( timer,left_time,function ( ... )
            self:Refresh()
        end )
    end
    local label = wolf.UnitUIMgr:GetUINode(panel, "panel_city/label")
    label:SetTextStr(taskIntro.." :")
    local label_task_exp_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_city/label_task_exp_tip")
    label_task_exp_tip:SetTextStr("胜利国家经验+3，失败+1")
    local btn_to_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city/btn_to_city")
    btn_to_city:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        -- Utils.DebugLog("WNationTaskView",_city_id)
        if not _city_id then
            return
        end
        PageMgr.CloseMgr()
        local timer = nil
        local function ArrowOver()
            local arrow = WViewMgr.NTNd:GetChildByName("arrow")
            if arrow then
                arrow:UnActive()
                arrow = nil
                if timer then wolf.TimerMgr:GetInstance():RemoveTimer(timer) end
                timer = nil
            end
        end
        
        local function ShowArrow(  )
            ArrowOver()
            WViewMgr.MoveTo(WRoadMgr.GetCityPos(_city_id), true)
            local arrow = display.newAction()
            arrow:SetFileInfo("Data/Art/Action/city/effect.action")
            arrow:SetAction("arrow")
            arrow:SetNodeName("arrow")
            arrow:Play()
            WViewMgr.NTNd:AddChild(arrow) 
            arrow:SetLocalPos(cc.pAdd(WRoadMgr.GetCityPos(_city_id), cc.p(0, 70)))
            timer = wolf.TimerMgr:GetInstance():CreateTimer(ArrowOver, 5)
        end

        if PageMgr.IsInWorldScene() then
            ShowArrow()
        else
            PageMgr.EnterScene("WorldScene",nil,ShowArrow)
        end
    end)
    local terrain = WCityMgr.GetCityTerrain(_city_id)
    local img_city = wolf.UnitUIMgr:GetUINode(panel, "panel_city/img_city")
    img_city:SetImageInfo(tostring(terrain))
    local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_1")
    self:SetRewards(panel_reward,rewards.base)

    local panel_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/panel_item_2")
    self:SetRewards(panel_reward,rewards.other)

    local btn_reward = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/btn_reward")
    self:SetBtn(btn_reward,task.canReward,task.failState, function()
        self:RecvRewards(turn)
    end)
    local label_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_reward/label_tip")
    label_tip:Hide()
end

function WNationTaskView:UpdateSDZBtnStatus()
    local panel_btns = wolf.UnitUIMgr:GetUINode(self.root, "panel_1/panel_btns")
    local btn_left   = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_left")
    local btn_right  = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_right")
    btn_left:SetUIState(self.sdz_turn ~= 1)
    btn_right:SetUIState(self.sdz_turn == 1)

    btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self.sdz_turn = 1
        self.preTurn = 1
        self:UpdateSDZView(self.sdzInfo[1], 1)
        self:UpdateSDZBtnStatus()
    end)    
    btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if self.sdzInfo[2] then
            self.sdz_turn = 2
            self.preTurn = 2
            self:UpdateSDZView(self.sdzInfo[2], 1)
            self:UpdateSDZBtnStatus()
        else
            MessageInfo.ShowMsgError("第二轮未开始")
        end
    end)
end

function WNationTaskView:MoveTo(areaId)
    if not areaId then return end
    PageMgr.CloseMgr()
    local function ArrowOver()
        local arrow = WViewMgr.NTNd:GetChildByName("arrow")
        if arrow then
            arrow:UnActive()
            arrow = nil
            if self.move_timer then
                wolf.TimerMgr:GetInstance():RemoveTimer(self.move_timer)
                self.move_timer = nil
            end
        end
    end
    
    local function ShowArrow()
        ArrowOver()
        WViewMgr.MoveTo(WRoadMgr.GetCityPos(areaId), true)
        local arrow = display.newAction()
        arrow:SetFileInfo("Data/Art/Action/city/effect.action")
        arrow:SetAction("arrow")
        arrow:SetNodeName("arrow")
        arrow:Play()
        WViewMgr.NTNd:AddChild(arrow) 
        arrow:SetLocalPos(cc.pAdd(WRoadMgr.GetCityPos(areaId), cc.p(0, 70)))
        self.move_timer = wolf.TimerMgr:GetInstance():CreateTimer(ArrowOver, 5)
    end

    if PageMgr.IsInWorldScene() then
        ShowArrow()
    else
        PageMgr.EnterScene("WorldScene",nil,function ()
            ShowArrow()
        end)
    end
end

function WNationTaskView:SetOccupyCityByForceId(requestList)
    for _, requestInfo in ipairs(requestList) do
        if self.tjxr_occupy[requestInfo.currVal] then
            table.insert(self.tjxr_occupy[requestInfo.currVal], requestInfo)
        end
    end
end

function WNationTaskView:SetRewards( panel,datas )

    if not datas or #datas == 0 then
        panel:Hide()
        return
    end

    local item = nil
    for i=1,2 do
        item = wolf.UnitUIMgr:GetUINode(panel, "item_"..i)

        if i > #datas then
            item:Hide()
        else
            UIicon.SetItem(item,UIicon.RwdData3ItemData(datas[i]))
            item:Show()
        end
    end
    panel:Show()
end

function WNationTaskView:SetTitle( panel,title,tip_img_name )
    
    local label_title = wolf.UnitUIMgr:GetUINode(panel, "panel_title/label_title")
    label_title:SetTextStr(title)

    local img_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_title/img_tip")
    
    if tip_img_name then
        img_tip:SetImageInfo(tip_img_name)
        local contentSize = label_title:GetContentSize()
        local size = label_title:GetSize()
        local pos = label_title:GetLocalPos()
        pos.x = pos.x + size.x / 2 - contentSize.x / 2 - 50
        pos.y = img_tip:GetLocalPos().y
        UIHelper.SetUISize(img_tip,contentSize.x + 50)
        img_tip:SetLocalPos(pos)
        img_tip:Show()
    else
        img_tip:Hide()
    end
end

function WNationTaskView:SetBtn( btn,statue,failState,callback )
    local text = "mission_reward_bt_info_2"
    local parent = btn:GetParent()
    local label = wolf.UnitUIMgr:GetUINode(parent, "label")
    label:Hide()
    if not statue and failState == 2 then
        text = "mission_reward_bt_info_1"
        label:SetTextStr(text)
        label:Show()
        btn:Hide()
        return
    end
    UIbtn.MakeBtn(btn, text, callback)
    if statue then
        UIbtn.ActiveBtn(btn)
    else
        UIbtn.ForbidBtn(btn)
    end
    btn:Show()
end

function WNationTaskView:SetTimerUI( ui_timer,leftTime )
    if not leftTime or leftTime <= 0 then
        ui_timer:Hide()
        return
    end
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, nil)
    local totalMilsec = 2 * 24 * 3600 * 1000
    ui_timer:Show()
    ui_timer:SetProgressTime(totalMilsec/1000)
    ui_timer:SetMaxNum(totalMilsec)
    ui_timer:SetCurNum(leftTime, true)
    ui_timer:SetCurNum(0, false)
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function ( ... )
        if self.root:IsVisible() then
            -- self:Refresh()
        end
    end)
end

function WNationTaskView:RequestTask(cb)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if cb then cb(recv_data.data, recv_data.state) end
        end
    end
    Network.Send_A("getNationTaskInfo", {}, Recv)
end

function WNationTaskView:RecvRewards( target )
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local rewardList = recv_data.data.rewardList
            if not rewardList then
                rewardList = {}
                for i=1,#recv_data.data.basicReward do
                    local reward = recv_data.data.basicReward[i]
                    rewardList[#rewardList + 1] = reward
                end

                recv_data.data.taskReward = recv_data.data.taskReward or {}
                for i=1,#recv_data.data.taskReward do
                    local reward = recv_data.data.basicReward[i]
                    rewardList[#rewardList + 1] = reward
                end
            end

            Utils.ShowRewards(rewardList)
            self:Refresh()
            WNationMgr.UpdateTabButtonRed()
        end
    end
    local tb = {}
    target = target or 0
    tb["target"] = target
    Network.Send_A("getNationTaskReward", tb, Recv)
end

return WNationTaskView