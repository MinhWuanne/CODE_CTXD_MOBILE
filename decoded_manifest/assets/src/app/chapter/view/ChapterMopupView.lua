local ChapterMopupView = class("ChapterMopupView", require "src.app.common.view.UIDialogNew")

function ChapterMopupView:ctor(ui)
    self.ui = ui
    UIHelper.InitLayout(ui)
    self.mIsInMopup = false
    self.isSpeedAlso = false
    self.mIsInMopup = false
    self.isSaodangFinish = false
    self.mopUpTimes = 0 -- 扫荡成功次数

    self.page_result = wolf.UnitUIMgr:GetUINode(self.ui, "page_result")

    self.super.ctor(self, DialogType.tishi)
end

function ChapterMopupView:Start(type, section, level, times, callback)
    self.callback = callback
    self.ui:Show()
    self.type, self.section, self.level, self.times = type, section, level, times

    local function OnSaodang()
        ChapterMgr.MopUpLevel(type, section, level, times, function(data, type, section, level)
            if self.callback then
                self.callback(data.fightTimes or 0)
            end
            self:RefreshUI(data, type, section, level)
        end)
    end
    local function OnClose()
        self.page_result:GetScroll():RemoveEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer)
        self.isSpeedAlso = false
        PageMgr.CloseView()
    end
    self.super.Start(self, self.ui, "chapter_saodan")
    self.super.SetBtn(self, "chapter_saodang_again", OnSaodang, "town_hall_button_info_3", OnClose)

    OnSaodang()
end

function ChapterMopupView:Over()
    self.super.Over(self)
end

function ChapterMopupView:OnHideOver()
    self.super.OnHideOver(self)
end

function ChapterMopupView:RefreshUI(data, type, section, level)
    if type ~= self.type or section ~= self.section or level ~= self.level then return end
    if not self.ui or not self.ui:IsVisible() then return end
    self.data = data
    local times = self.times

    self.page_result:ClearPage()
    self.page_result:SetCurScroll(0)
    local pageHeight = self.page_result:GetArea().h
    self.mopUpTimes = #data.mopUpList
    local index = 0
    local scroll = 0
    local func = 0
    local list = {}

    for i=1, self.mopUpTimes do
        local mop = data.mopUpList[i]
        local node = wolf.UnitUIMgr:CreateUITemplate("fb_mopup_result")
        table.insert(list, node)
        local bgNode = wolf.UnitUIMgr:GetUINode(node, "bg")
        bgNode:SetLocalAlpha(0)
        bgNode:RunAction(self:CreateFadeIn(index * 0.3))
        index = index + 1
        local titleNode = wolf.UnitUIMgr:GetUINode(node, "title")
        titleNode:SetLocalAlpha(0)
        titleNode:RunAction(self:CreateFadeIn(index * 0.3))
        index = index + 1
        local titleIndexLabel = wolf.UnitUIMgr:GetUINode(node, "title/mop_index")
        titleIndexLabel:SetTextStr(tostring(mop.times))
        local function OnFinishSeqReward()
            local nodeHeight = node:GetArea().h
            scroll = scroll + nodeHeight
            if scroll > pageHeight then
                --local func = 0
                local function OnScrollOnce()
                    local curScroll = self.page_result:GetCurScroll()
                    WLog("curScroll", curScroll, scroll - pageHeight)
                    if curScroll >= scroll - pageHeight then
                        curScroll = scroll - pageHeight
                        self.page_result:SetCurScroll(scroll - pageHeight + 50)
                        wolf.TimerMgr:GetInstance():RemoveTimer(func)
                        func = 0
                    else
                        curScroll = curScroll + 40
                        self.page_result:SetCurScroll(curScroll)
                    end
                end
                func = wolf.TimerMgr:GetInstance():CreateTimer(OnScrollOnce, 0.03, false)
            end
        end
        table.mergeArray(mop.rewardList, mop.fixedRewardList)
        local itemsNode = wolf.UnitUIMgr:GetUINode(node, "items")
        for j=1, #mop.rewardList do
            local item = wolf.UnitUIMgr:CreateUITemplate("common_item_120")
            UIicon.SetItem(item, UIicon.ChapterSaodangRewData(mop.rewardList[j]))
            itemsNode:AddChild(item)
            item:SetLocalPos(cc.p((j-1)*ChapterMgr._Items_Gap_X_Mopup, 4))
            item:SetLocalAlpha(0)
            local seq = self:CreateFadeIn(index * 0.3)
            item:RunAction(seq)
            if j == #mop.rewardList then
                seq:AddEventLua(Evt.Evt_Core_DoAction_Over, OnFinishSeqReward)
            end
            index = index + 1
        end
        if i == 1 then
            scroll = scroll + node:GetArea().h
        end
        self.page_result:AddPage(node)
    end
    -- 扫荡结束四个字
    local nodeFinish = wolf.UnitUIMgr:CreateUITemplate("fb_mopup_finish")
    nodeFinish:SetLocalAlpha(0)
    local seq_finish = self:CreateFadeIn(index * 0.3)
    table.insert(list, nodeFinish)
    local function OnFinishSeqChar()
        self.isSaodangFinish = true
        wolf.UnitUIMgr:GetUINode(nodeFinish, "lbl_finish"):PlayShow()
    end
    seq_finish:AddEventLua(Evt.Evt_Core_DoAction_Over, OnFinishSeqChar)
    nodeFinish:RunAction(seq_finish)
    index = index + 1
    self.page_result:AddPage(nodeFinish)
    -- 失败原因
    local nodeReason = wolf.UnitUIMgr:CreateUITemplate("fb_mopup_reason")
    nodeReason:SetLocalAlpha(0)
    nodeReason:RunAction(self:CreateFadeIn(index * 0.3))
    table.insert(list, nodeReason)
    index = index + 1
    local reasonLabel = wolf.UnitUIMgr:GetUINode(nodeReason, "reason")
    reasonLabel:SetTextStr(data.failReason)
    self.page_result:AddPage(nodeReason)
    local function OnSpeed()
        if self.isSpeedAlso or self.isSaodangFinish or self.mopUpTimes <= 1 then return end
        self.isSpeedAlso = true
        self.isSaodangFinish = false
        local height = self.page_result:GetScrollLength()
        if func ~= 0 then
            wolf.TimerMgr:GetInstance():RemoveTimer(func)     
        end
        for k, v in pairs(list) do
            for var=0, v:GetChildNum()-1 do
                local v1 = v:GetChildAt(var)
                v1:RemoveAllAction()
                v1:SetLocalAlpha(255)
                for var1=0, v1:GetChildNum()-1 do
                    local v2 = v1:GetChildAt(var1)
                    v2:RemoveAllAction()
                    v2:SetLocalAlpha(255)
                end
            end
            v:RemoveAllAction()
            v:SetLocalAlpha(255)
        end
        -- self.ui.p3.btn_again:RemoveAllAction()
        self.page_result:SetCurScroll(height, false)
    end
    -- self.ui.p3.btn_again:Hide()
    -- self.ui.p3.btn_exit:Hide()
    -- local delayBtn = wolf.DoDelayTime:Create(index * 0.3)
    local function OnDelayOverBtn()
        -- self.ui.p3.btn_again:Show()
        -- self.ui.p3.btn_exit:Show()
    end
    -- delayBtn:AddEventLua(Evt.Evt_Core_DoAction_Over, OnDelayOverBtn)
    -- self.ui.p3.btn_again:RunAction(delayBtn)
    local function OnTail(event)
        local index = event:GetData_float()
        if 0.9 <= index then
            self.page_result:GetScroll():RemoveEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer)
            OnDelayOverBtn()
            OnFinishSeqChar()
        end
    end
    self.page_result:GetScroll():SendEvtWhenChange()
    self.page_result:AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, OnTail)
    self.mIsInMopup = true
end

function ChapterMopupView:CreateFadeIn(time) 
    local delay = wolf.DoDelayTime:Create(time)
    local fadeIn = wolf.DoFadeIn:Create(0.3)
    local seq = wolf.DoSequence:Create(delay, fadeIn)
    return seq
end

return ChapterMopupView
