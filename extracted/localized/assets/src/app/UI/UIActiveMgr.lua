
UIActiveMgr = tableEx("UIActiveMgr",UIActiveMgr)

function UIActiveMgr.Init()
end

function UIActiveMgr.Start()
end

function UIActiveMgr.Over()
    UIActiveMgr.ischeck = false
    UIActiveMgr.cursor  = 0
	UIActiveMgr.counts = 0 
    UIActiveMgr.list = {}
end

function UIActiveMgr.Free() 
end

function UIActiveMgr.GetCheck()
    return UIActiveMgr.ischeck
end

function UIActiveMgr.SetCheck(ischeck)
    UIActiveMgr.ischeck = ischeck
end

function UIActiveMgr.GetCheck()
    return UIActiveMgr.ischeck
end

function UIActiveMgr.SendCheck(callback)
    Network.Send_A("ad@clickAd",{hasClicked = UIActiveMgr.ischeck}, function (eventData)
        if callback then callback() end
    end)
end

function UIActiveMgr.InitList(data)
    UIActiveMgr.ischeck = false
    UIActiveMgr.cursor  = 0
    UIActiveMgr.list = {}
    UIActiveMgr.counts  = 0 

    if data ~= nil then
        if data.adInfo ~= nil then
            UIActiveMgr.list = data.adInfo.adList
            UIActiveMgr.counts = UIActiveMgr.GetCanShowNum()
        end
    end
end

function UIActiveMgr.GetCanShowNum()
    local num = 0
    if UIActiveMgr.list then
        for i,data in pairs(UIActiveMgr.list) do
            if data.ifShow == true then
               num = num + 1
            end
        end
    end
    return num
end

function UIActiveMgr.CheckShow()
    if UIActiveMgr.list and table.nums(UIActiveMgr.list) > 0 then
        local data = table.remove(UIActiveMgr.list,1)
        if data.ifShow == true then
            UIActiveMgr.cursor = UIActiveMgr.cursor + 1
            data.idx = UIActiveMgr.cursor
            data.sum = UIActiveMgr.counts
            PageMgr.OpenView("src.app.UI.UIActiveView",Common.Pack(data,function ( ... )
                if UIActiveMgr.cursor == UIActiveMgr.counts then
                    UIActiveMgr.SendCheck(function ()
                        PageMgr.CloseView()
                        return
                    end)
                end
                PageMgr.CloseView()
                UIActiveMgr.CheckShow()
            end))
        else
            UIActiveMgr.CheckShow()
        end
    end
end




