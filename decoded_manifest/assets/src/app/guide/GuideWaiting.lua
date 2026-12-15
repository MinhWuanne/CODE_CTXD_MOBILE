local GuideWaiting = class("GuideWaiting")

function GuideWaiting:ctor()
    --
    GuideWaiting.waitingTimer   = nil
    GuideWaiting.waitingTimerEx = nil
    GuideWaiting.has_wait       = false
    GuideWaiting.has_ignore     = false
    GuideWaiting.in_story       = false
    GuideWaiting.in_waiting     = false
    GuideWaiting.popup_times    = 0
    --
    PageMgr.AddPageEvt(PEvent.ON_UPLV_PAGE_STT, GuideWaiting.OnUpgradeViewShow)
    PageMgr.AddPageEvt(PEvent.ON_NAUP_PAGE_STT, GuideWaiting.OnPopupShow)
    PageMgr.AddPageEvt(PEvent.ON_NATB_PAGE_STT, GuideWaiting.OnPopupShow)
    PageMgr.AddPageEvt(PEvent.ON_NATE_PAGE_STT, GuideWaiting.OnPopupShow)
    PageMgr.AddPageEvt(PEvent.ON_NAUV_PAGE_STT, GuideWaiting.OnPopupShow)
    PageMgr.AddPageEvt(PEvent.ON_ADDI_PAGE_STT, GuideWaiting.OnPopupShow)
    PageMgr.AddPageEvt(PEvent.ON_ACTIVE_PAGE_STT, GuideWaiting.OnPopupShow)

    PageMgr.AddPageEvt(PEvent.ON_UPLV_PAGE_END, GuideWaiting.OnUpgradeViewClose)
    PageMgr.AddPageEvt(PEvent.ON_NAUP_PAGE_END, GuideWaiting.OnPopupClose)
    PageMgr.AddPageEvt(PEvent.ON_NATB_PAGE_END, GuideWaiting.OnPopupClose)
    PageMgr.AddPageEvt(PEvent.ON_NATE_PAGE_END, GuideWaiting.OnPopupClose)
    PageMgr.AddPageEvt(PEvent.ON_NAUV_PAGE_END, GuideWaiting.OnPopupClose)
    PageMgr.AddPageEvt(PEvent.ON_ADDI_PAGE_END, GuideWaiting.OnPopupClose)
    PageMgr.AddPageEvt(PEvent.ON_ACTIVE_PAGE_END, GuideWaiting.OnPopupClose)
end

function GuideWaiting:Free()
    --
    if GuideWaiting.waitingTimer then
        GuideWaiting.waitingTimer:TimerOver()
        GuideWaiting.waitingTimer = nil
    end
    if GuideWaiting.waitingTimerEx then
        GuideWaiting.waitingTimerEx:TimerOver()
        GuideWaiting.waitingTimerEx = nil
    end
    --
    if GuideWaiting.in_waiting then
        Waiting.Hide()
    end
    --
    PageMgr.RmvPageEvt(PEvent.ON_UPLV_PAGE_STT)
    PageMgr.RmvPageEvt(PEvent.ON_NAUP_PAGE_STT)
    PageMgr.RmvPageEvt(PEvent.ON_NATB_PAGE_STT)
    PageMgr.RmvPageEvt(PEvent.ON_NATE_PAGE_STT)
    PageMgr.RmvPageEvt(PEvent.ON_NAUV_PAGE_STT)
    PageMgr.RmvPageEvt(PEvent.ON_ADDI_PAGE_STT)
    PageMgr.RmvPageEvt(PEvent.ON_ACTIVE_PAGE_STT)

    PageMgr.RmvPageEvt(PEvent.ON_UPLV_PAGE_END)
    PageMgr.RmvPageEvt(PEvent.ON_NAUP_PAGE_END)
    PageMgr.RmvPageEvt(PEvent.ON_NATB_PAGE_END)
    PageMgr.RmvPageEvt(PEvent.ON_NATE_PAGE_END)
    PageMgr.RmvPageEvt(PEvent.ON_NAUV_PAGE_END)
    PageMgr.RmvPageEvt(PEvent.ON_ADDI_PAGE_END)
    PageMgr.RmvPageEvt(PEvent.ON_ACTIVE_PAGE_END)
    --
    GuideWaiting.has_wait       = false
    GuideWaiting.has_ignore     = false
    GuideWaiting.in_story       = false
    GuideWaiting.in_waiting     = false
    GuideWaiting.popup_times    = 0
end

function GuideWaiting.Check()
    local _ShowTimeOut = function()
        GuideWaiting.waitingTimerEx = nil
        --
        Waiting.Hide()
        GuideWaiting.in_waiting = false
        GuideWaiting.has_wait = false
        -- Avoid kicking players back to login screen when a guide step cannot trigger
        if GuideMgr and GuideMgr.StopGuide then
            pcall(GuideMgr.StopGuide)
        end
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GuideWaitingTimeout)
    end

    local _ReconnectGuide = function()
        if GuideWaiting.waitingTimerEx then
            GuideWaiting.waitingTimerEx:TimerOver()
            GuideWaiting.waitingTimerEx = nil
        end
        GuideWaiting.waitingTimer = nil

        GuideMgr.TaskListGet()
        GuideWaiting.waitingTimerEx = Utils.Delay(_ShowTimeOut, 30)
    end

    if GuideWaiting.in_waiting then
        GuideWaiting.waitingTimer = Utils.Delay(_ReconnectGuide, 10)
    else
        if GuideWaiting.waitingTimer then
            GuideWaiting.waitingTimer:TimerOver()
            GuideWaiting.waitingTimer = nil
        end
        if GuideWaiting.waitingTimerEx then
            GuideWaiting.waitingTimerEx:TimerOver()
            GuideWaiting.waitingTimerEx = nil
        end
    end
end

function GuideWaiting.OnUpgradeViewShow()
    local guide = GuideMgr.gsearch:GetCurGuide(GuideMgr.curpid)
    if guide ~= nil and guide.page == "UpgradeView" then
        GuideWaiting.has_ignore = true
    end

    if GuideWaiting.has_ignore == false then
        GuideWaiting.OnPopupShow()
    end
end

function GuideWaiting.OnUpgradeViewClose()
    if GuideWaiting.has_ignore == false then
        GuideWaiting.OnPopupClose()
    end

    GuideWaiting.has_ignore = false
end

function GuideWaiting.OnPopupShow()
    print("GuideWaiting.OnPopupShow()")
    GuideWaiting.popup_times = GuideWaiting.popup_times + 1
    --
    if not GuideMgr.funcctr then return end
    --
    StoryMgr.Close()
    GuideMgr.CheckShow()
    --
    if GuideWaiting.in_waiting and GuideWaiting.popup_times == 1 then
        Waiting.Hide()

        if GuideWaiting.waitingTimer then
            GuideWaiting.waitingTimer:TimerOver()
            GuideWaiting.waitingTimer = nil
        end
        if GuideWaiting.waitingTimerEx then
            GuideWaiting.waitingTimerEx:TimerOver()
            GuideWaiting.waitingTimerEx = nil
        end
    end
end

function GuideWaiting.OnPopupClose()
    print("GuideWaiting.OnPopupClose()")
    GuideWaiting.popup_times = GuideWaiting.popup_times - 1
    --
    if not GuideMgr.funcctr then return end
    --
    if GuideWaiting.in_waiting and GuideWaiting.popup_times == 0 then
        Waiting.Show()
    end
    --
    GuideMgr.CheckShow()
end

function GuideWaiting.Show(in_guide, need_waiting, ignore_battle)
    --
    if not GuideMgr.funcctr or not ShowMgr.GetIsOver() then
        return
    end
    --
    if ignore_battle == nil and PageMgr.IsInBattleScene() then
        return
    end
    --
    if need_waiting == false then
        GuideWaiting.has_wait = false
        return
    end
    --
    if GuideWaiting.has_wait == false then
        GuideWaiting.has_wait = true
    end

    if in_guide then
        Waiting.Show()
        GuideWaiting.in_story = false
        GuideWaiting.in_waiting = true
    else
        Waiting.Show()
        GuideWaiting.in_story = false
        GuideWaiting.in_waiting = true
    end
    --
    GuideWaiting.Check()
end

function GuideWaiting.Hide(in_guide)
    --
    if PageMgr.IsInBattleScene() or not ShowMgr.GetIsOver() then
        return
    end
    --
    if GuideWaiting.has_wait == false then
        return
    end
    --
    if in_guide then
        Waiting.Hide()
        GuideWaiting.in_waiting = false
    else
        if GuideWaiting.in_story then
            print("GuideWaiting.Hide(do nothing)")
        else
            Waiting.Hide()
            GuideWaiting.in_waiting = false
        end
        GuideWaiting.in_story = true
    end
    --
    GuideWaiting.Check()
end

return GuideWaiting