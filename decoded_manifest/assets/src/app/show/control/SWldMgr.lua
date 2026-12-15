--世界秀
SWldMgr = SWldMgr or {}

function SWldMgr.Init()
	SWldMgr.Handel("Init")
end

function SWldMgr.Start()
	SWldMgr.Handel("Start")
    
    -- Utils.Delay(function ()
    --     PageMgr.OpenView("src.app.show.view.ShowCardView", Common.Pack(function() 
    --         PageMgr.OpenView("src.app.show.view.ShowChptView")
    --     end))
    -- end,1)

    -- Utils.Delay(function ()
    --     SArmyMgr.ShowGYLArmies()
    -- end)
end

function SWldMgr.Free()
	SWldMgr.Handel("Free")
end

function SWldMgr.Over()
	SWldMgr.Handel("Over")
end

function SWldMgr.Update(delta)
    if SWldMgr.cardview then
        SWldMgr.cardview:Update(delta)
    end
    SCardMgr.Update(delta)
    SCrossMgr.Update(delta)
end

function SWldMgr.Intent()
    if ShowMgr.GetIsOver() then return end
    for k,v in pairs(ShowCfg.firelist) do
        SCityMgr.PlayFightFire(k)
    end
    SMapMgr.CameraToCWJ(function ()
        Utils.Delay(function()
            StoryMgr.Show(10532,function()
                STeachMgr.UpdateTeach(6,false)
                SMapMgr.ShowTeach(6)
            end,true)
        end,0.5)
    end)
end

function SWldMgr.ShowStory()
    StoryMgr.Show(10537,function()
        AudioMgr.PlaySound("story_start/8")
        SMenuMgr.ShowMenu()
    end,true)
end

function SWldMgr.Handel(evt)
    local mgrs = {
            SCardPool,SSpritePool,SMapMgr,SArmyMgr,SCityMgr,SMenuMgr,SHandMgr,STeachMgr,SCrossMgr,SSpriteMgr
        } 
    for i,mgr in ipairs(mgrs) do
    	if evt == "Init"  then if mgr.Init  then mgr.Init()  end end
        if evt == "Free"  then if mgr.Free  then mgr.Free()  end end
        if evt == "Start" then if mgr.Start then mgr.Start() end end
        if evt == "Over"  then if mgr.Over  then mgr.Over()  end end
    end
end
