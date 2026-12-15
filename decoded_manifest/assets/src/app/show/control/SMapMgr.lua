--世界地图秀
SMapMgr = SMapMgr or {}
SMapMgr.__name = "SMapMgr"

function SMapMgr.Init()
end

function SMapMgr.Start()
	SMapMgr.mp = cc.p(wolf.SystemData:GetScreenW()/2,wolf.SystemData:GetScreenH()/2)
    SMapMgr.mapview1 = nil
    if ProductLine.useMobo == true then
	   SMapMgr.mapview1 = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/show_map_1.layout", true)
    else
       SMapMgr.mapview1 = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/show_map_2.layout", true)
    end
	SMapMgr.mapview1:SetLocalPos(SMapMgr.mp)
	
	-- --1.根
	SMapMgr.mapview1.rtview = wolf.UnitUIMgr:GetUINode(SMapMgr.mapview1, "rootview") 
    SMapMgr.mapview1.rdview = wolf.UnitUIMgr:GetUINode(SMapMgr.mapview1, "roadroot") 
    if ShowMgr.IsFirst() then
        SMapMgr.mapview1.rtview:SetLocalScale(cc.p(0.5,0.5))
        SMapMgr.mapview1.rtview:RunAction(wolf.DoScaleTo:Create(2, 1))
    end

	--2.迷雾
	SMapMgr.mapview1.fgview = wolf.UnitUIMgr:GetUINode(SMapMgr.mapview1, "fogview") 

	if ShowMgr.IsFirst() then
        SMapMgr.fogact = display.newAction()
        SMapMgr.fogact:NotReleaseByParent()
        SMapMgr.fogact:SetFileInfo("Data/Art/Action/cloudOpen.action")
        SMapMgr.fogact:SetAction("cloudOpen")
        SMapMgr.fogact:Play()
        SMapMgr.fogact:AddEventLua(Evt.Evt_Core_Action_Over, function()
	    	SMapMgr.fogact:LeaveParent()
	    	SMapMgr.fogact:UnActive()
	    	SMapMgr.fogact = nil
            Utils.Delay(function ()
                StoryMgr.Show(10259,function()
                    SArmyMgr.ShowXiangYangArmies()
                    TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueGuideStart)
                end)
            end,0.5)
    	end)
        SMapMgr.mapview1.fgview:AddChild(SMapMgr.fogact)
    else
        SMapMgr.mapview1.rtview:SetLocalScale(cc.p(1.3,1.3))
        SWldMgr.Intent()
    end

    --3.点击按钮
    SMapMgr.btn1 = wolf.UnitUIMgr:GetUINode(SMapMgr.mapview1.rtview, "btn1") 
    SMapMgr.btn1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function() 
        TrackerMgr.SendClickStoryEvent()
    	SMenuMgr.ShowMenu()
    end)
    SMapMgr.btn1:SetUIState(false)

    --4.点击突进城池
    SMapMgr.btnTJ = wolf.UnitUIMgr:GetUINode(SMapMgr.mapview1.rtview, "tujin") 
    SMapMgr.actWJ = wolf.UnitUIMgr:GetUINode(SMapMgr.mapview1.rtview, "cwj") 
    SMapMgr.btn2  = wolf.UnitUIMgr:GetUINode(SMapMgr.mapview1.rtview, "btn2")
    SMapMgr.actWJ:Hide() 

    SMapMgr.dbtj = display.newDragonBones()
    SMapMgr.dbtj:SetFileInfo("Data/Art/DragonBones/world/tujin/tujin.xml")
    SMapMgr.dbtj:SetResData("afafawe/tujin")
    SMapMgr.dbtj:Hide()
    SMapMgr.actWJ:AddChild(SMapMgr.dbtj)

    SMapMgr.btn2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function() 
        TrackerMgr.SendClickStoryEvent()
    	SMapMgr.btnTJ:SetVisible(true)
        SMapMgr.ShowTeach(7)
    end)
    SMapMgr.btnTJ:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        SMapMgr.btn2:Hide()
        SMapMgr.btnTJ:Hide()
        SMapMgr.actWJ:Hide()
        SMapMgr.actWJ:PlayShow()

        local rotate = -Utils.CalAngleByRadius(Utils.GetRotateByPoints(cc.p(1745,377),cc.p(1424,67)))+20
        SMapMgr.dbtj:SetLocalRotate(rotate)
        SMapMgr.dbtj:SetLocalPos(cc.p(0,0))
        SMapMgr.dbtj:Play()
        SMapMgr.dbtj:Show()  
        
        SMapMgr.actWJ:AddEventLua(Evt.Evt_Core_UI_Show_Over, function()
            TrackerMgr.SendClickStoryEvent()
            if  SMapMgr.dbtj then
                SMapMgr.dbtj:Stop()
                SMapMgr.dbtj:Hide()
                SMapMgr.dbtj:LeaveParent()
                SMapMgr.dbtj = nil
            end
            if SMapMgr.actWJ then
                SMapMgr.actWJ:Hide()
                SMapMgr.actWJ:ClearChild()
                SMapMgr.actWJ:LeaveParent()
                SMapMgr.actWJ = nil
            end
            SWldMgr.ShowStory()
        end)
        TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueGuideStart)
    end)

    SMapMgr.btnTJ:Hide()
    SMapMgr.actWJ:Hide()
    SMapMgr.btn2:SetUIState(false)
end

function SMapMgr.Over()
	if SMapMgr.fogact then
		SMapMgr.fogact:LeaveParent()
		SMapMgr.fogact:UnActive()
		SMapMgr.fogact = nil
	end
	if SMapMgr.mapview1 then
		wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/show_map_1.layout")
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/show_map_2.layout")
	end
    SMapMgr.mapview1 = nil
end

function SMapMgr.Free()

end

function SMapMgr.SetVisible(visible)
    if SMapMgr.mapview1 then
        SMapMgr.mapview1:SetVisible(visible)
    end
end

function SMapMgr.SetBtn2State(state)
    if SMapMgr.btn2 then
        SMapMgr.btn2:SetVisible(state)
    end
end

function SMapMgr.ShowTeach(id,cb)
	if SMapMgr.btn1 and (id == 1 or id == 4) then
		SMapMgr.btn1:SetUIState(true)
		STeachMgr.Show(SMapMgr.btn1,id,function ()
            SMapMgr.btn1:SetUIState(false)
        end)
	end
	if SMapMgr.btn2 and id == 6 then
		SMapMgr.btn2:SetUIState(true)
		STeachMgr.Show(SMapMgr.btn2,id)
	end
    if SMapMgr.btnTJ and id == 7 then
        STeachMgr.Show(SMapMgr.btnTJ,7)
    end
end

function SMapMgr.ShowCWJ()
    if SMapMgr.actWJ then
        SMapMgr.actWJ:Show()
    end 
end

function SMapMgr.CameraToCWJ(callback)
    local sw,sh      = wolf.SystemData:GetScreenW()/1334,wolf.SystemData:GetScreenH()/750
    local moveAction = wolf.DoMoveBy:Create(1, cc.p(126*sw,250*sh))
    local easeAction = wolf.DoEaseInOut:Create(moveAction, 1)
    easeAction:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        if callback then callback() end
    end)
    SMapMgr.mapview1:RunAction(easeAction)
end