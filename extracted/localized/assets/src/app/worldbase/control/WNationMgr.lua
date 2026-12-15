--国家任务,召令
WNationMgr = tableEx("WNationMgr",WNationMgr)

function WNationMgr.Allow()
	WNationMgr.tabIdx   = 0
    WNationMgr.tablist  = {}
    WNationMgr.viewlist = {}
end

function WNationMgr.Init(target)
    target = target or 0
	WNationMgr.Allow()
    WNationMgr.rootview = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/wnation.layout")
    UITitle.SetTitle("WNationMgr", "wnation.layout", 0, "title_guojiarenwu")

    --tabs
    WNationMgr.tabroot = wolf.UnitUIMgr:GetUINode(WNationMgr.rootview, "RootView/tab/Tab_type")
    for i=1,3 do
        WNationMgr.tablist[i] = wolf.UnitUIMgr:GetUINode(WNationMgr.tabroot, "tab"..i.."/con_txt")
        WNationMgr.tablist[i]:SetIndex(i == 1 and 0 or 1) 
    end

    WNationMgr.tabroot:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function (event)
        WNationMgr.SetSelect(event:GetData_int()+1)
    end)

    --排行
    local rankroot = wolf.UnitUIMgr:GetUINode(WNationMgr.rootview, "RootView/panel_rank")
    WNationMgr.viewlist[3] = require ("src.app.worldbase.view.WRankView").new(rankroot)
    --诏令
    local edictroot = wolf.UnitUIMgr:GetUINode(WNationMgr.rootview, "RootView/panel_edict")
    WNationMgr.viewlist[2] = require ("src.app.worldbase.view.WEdictView").new(edictroot)
    --任务
    local taskroot = wolf.UnitUIMgr:GetUINode(WNationMgr.rootview, "RootView/panel_task")
    WNationMgr.viewlist[1] = require ("src.app.worldbase.view.WNationTaskView").new(taskroot)

    WNationMgr.viewlist[3]:SetVisible(false)
    WNationMgr.viewlist[2]:SetVisible(false)

    WNationMgr.tabroot:InitTab(target)
    WNationMgr.UpdateTabButtonRed()
end

function WNationMgr.Start(target)
    WNationMgr.Init(target)
    
end

function WNationMgr.Over()
    DownloadMgr.DeleteAllDownload("UIRank")
    WNationMgr.Allow()
    wolf.UnitUIMgr:GetInstance():RemoveUI(WNationMgr.rootview)
    WNationMgr.rootview = nil
end

function WNationMgr.Free()
   
end

function WNationMgr.SetSelect(index)
	if WNationMgr.tabIdx == index then return end
    if WNationMgr.tabIdx > 0 then
       WNationMgr.viewlist[WNationMgr.tabIdx]:SetVisible(false)
       WNationMgr.tablist[WNationMgr.tabIdx]:SetIndex(1)
    end
	WNationMgr.viewlist[index]:SetVisible(true)
    WNationMgr.tablist[index]:SetIndex(0)
	WNationMgr.tabIdx = index
end

function WNationMgr.UpdateTabButtonRed( )
    
    if not WNationMgr.rootview then
        return
    end

    local datas = WNTaskMgr.GetRedPointDatas() or {}
    local keys = {"task","edict"}
    for i=1,2 do
        local new = wolf.UnitUIMgr:GetUINode(WNationMgr.tablist[i], "panel_s1/new")
        local visible = datas[keys[i]]
        if visible then
            new:Show()
        else
            new:Hide()
        end
        new = wolf.UnitUIMgr:GetUINode(WNationMgr.tablist[i], "panel_s2/new")
        if visible then
            new:Show()
        else
            new:Hide()
        end
    end
    local new = wolf.UnitUIMgr:GetUINode(WNationMgr.tablist[3], "panel_s1/new")
    new:Hide()
    new = wolf.UnitUIMgr:GetUINode(WNationMgr.tablist[3], "panel_s2/new")
    new:Hide()
end

function WNationMgr:RefreshRedPoint(  )
end

--国家诏令更新推送
function WNationMgr.PushEdict(data)
    if WNationMgr.viewlist and WNationMgr.viewlist[2] then
        WNationMgr.viewlist[2]:UpdateView(data)
    end
end
