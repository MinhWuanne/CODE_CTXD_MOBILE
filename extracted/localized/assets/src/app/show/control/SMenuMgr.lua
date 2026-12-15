--部队秀管理
SMenuMgr = SMenuMgr or {}
SMenuMgr.__name = "SMenuMgr"

--四支部队
function SMenuMgr.Init()
end

function SMenuMgr.Free()
end

function SMenuMgr.Start()
	--常驻
    SMenuMgr.rtview = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/show_menu.layout", true)

    --1.城市菜单
    SMenuMgr.pnlmenu = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "city_state") 
    local function OnTouchToken(btn,index)
        if index == 2 then
            SMenuMgr.tokenbtn3:SetLocalPos(cc.p(0,0))
            wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn3, "ivsel"):Hide()
            TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueLifeMode)
        end

        if index == 3 then
            SMenuMgr.tokenbtn2:SetLocalPos(cc.p(0,0))
            wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn2, "ivsel"):Hide()
            TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueLifeMode)
        end
        
        wolf.UnitUIMgr:GetUINode(btn, "ivsel"):Show()
        TrackerMgr.SendClickStoryEvent(index)
        btn:SetLocalPos(cc.p(0,50))
        SMenuMgr.OnShowTokenDetail(index)
        SMenuMgr.pltalk2:Hide()
        SMenuMgr.pltalk3:Hide()
    end

    --2.城市令牌
    SMenuMgr.bxtoken1 = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "token_box1/bxtoken1")
    SMenuMgr.bxtoken2 = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "token_box2/bxtoken2") 
    SMenuMgr.bxtoken3 = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "token_box2/bxtoken3")  
    SMenuMgr.pltalk2  = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "token_box2/pltalk2")
    SMenuMgr.pltalk3  = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "token_box2/pltalk3")

    SMenuMgr.pltalk2:LeaveParent()
    SMenuMgr.bxtoken2:AddChild(SMenuMgr.pltalk2)
    SMenuMgr.pltalk2:SetLocalPos(cc.p(-3,442))

    SMenuMgr.pltalk3:LeaveParent()
    SMenuMgr.bxtoken3:AddChild(SMenuMgr.pltalk3)
    SMenuMgr.pltalk3:SetLocalPos(cc.p(-3,442))

    SMenuMgr.tokenbtn1 = wolf.UnitUIMgr:GetUINode(SMenuMgr.bxtoken1, "button") 
    wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn1, "ivsel"):Hide()
    SMenuMgr.tokenbtn1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        OnTouchToken(SMenuMgr.tokenbtn1,1)
    end)
    wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn1, "lbname"):SetTextStr(Utils.GetString("world_title_gyl")) 

    SMenuMgr.tokenbtn2 = wolf.UnitUIMgr:GetUINode(SMenuMgr.bxtoken2, "button") 
    wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn2, "ivsel"):Hide()
    SMenuMgr.tokenbtn2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        OnTouchToken(SMenuMgr.tokenbtn2,2)
    end)
    wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn2, "lbname"):SetTextStr(Utils.GetString("story_chapter_qxzm")) 

    SMenuMgr.tokenbtn3 = wolf.UnitUIMgr:GetUINode(SMenuMgr.bxtoken3, "button") 
    wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn3, "ivsel"):Hide()
    SMenuMgr.tokenbtn3:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        OnTouchToken(SMenuMgr.tokenbtn3,3)
    end)
    wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn3, "lbname"):SetTextStr(Utils.GetString("story_chapter_hbzj")) 

    --3.令牌详情
    SMenuMgr.tkdtl  = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "token_detail") 

    --4.观战
    SMenuMgr.wthbtn = wolf.UnitUIMgr:GetUINode(SMenuMgr.pnlmenu, "FightPanel/btnwatch")
    SMenuMgr.wthbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (evt)
        SMenuMgr.GoBattleMacroMgr()
    end)

    local ivleft1  = wolf.UnitUIMgr:GetUINode(SMenuMgr.pnlmenu, "FightPanel/ivleft1")
    local ivright1 = wolf.UnitUIMgr:GetUINode(SMenuMgr.pnlmenu, "FightPanel/ivright1")
    ivleft1:SetImageInfo(ProductLine.useMobo == true and "common_zhenying_wei_hw" or "common_zhenying_wei")
    ivright1:SetImageInfo(ProductLine.useMobo == true and "common_zhenying_han_hw" or "common_zhenying_han")

    --5.招募令开牌
    SMenuMgr.pnlopen = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "tokenopen") 
    SMenuMgr.eftbg   = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "effectbg") 
    SMenuMgr.pnlefct = wolf.UnitUIMgr:GetUINode(SMenuMgr.rtview, "tokenopen/lx") 

    SMenuMgr.CloseMenu()
end

function SMenuMgr.GoBattleMacroMgr()
    TrackerMgr.SendClickStoryEvent()
    UIMeteor.Close()
    StoryMgr.Close()
    STeachMgr.CloseJump()
    PageMgr.OpenMgr("BattleMacroMgr", Common.Pack(nil, require "src.app.battleMacro.specificBattle.storyBattle.scripts.Script1"))
    SMenuMgr.CloseMenu()
end

function SMenuMgr.OnShowTokenDetail(index)
    SMenuMgr.pnlmenu:Hide()
    SMenuMgr.tkdtl:Show()

    local function OnTimeBack()
		SMenuMgr.CloseMenu()
        SCityMgr.CloseSound()
        PageMgr.OpenView("src.app.show.view.ShowCardView", Common.Pack(function() 
            PageMgr.OpenView("src.app.show.view.ShowChptView")
            STeachMgr.ShowJumpToTop()
        end))
        STeachMgr.ShowJumpToTop()
    end

    SMenuMgr.bkbtn = wolf.UnitUIMgr:GetUINode(SMenuMgr.tkdtl, "btnclose")
    SMenuMgr.bkbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function() 
        SMenuMgr.tkdtl:Hide()
        SMenuMgr.tokenbtn2:SetLocalPos(cc.p(0,0))
        SMenuMgr.tokenbtn3:SetLocalPos(cc.p(0,0))
        SMenuMgr.pltalk2:Show()
        SMenuMgr.pltalk3:Show()
        wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn1, "ivsel"):Hide()
        wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn2, "ivsel"):Hide()
        wolf.UnitUIMgr:GetUINode(SMenuMgr.tokenbtn3, "ivsel"):Hide()
    end)

    SMenuMgr.okbtn = wolf.UnitUIMgr:GetUINode(SMenuMgr.tkdtl, "btnok/btn")
    SMenuMgr.okbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function() 
        SMenuMgr.pnlmenu:Hide()
        SMenuMgr.tkdtl:Hide()
        TrackerMgr.SendClickStoryEvent()
        if index == 1 then
            TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueUserToken)
            SMenuMgr.bxtoken1:SetLocalPos(cc.p(-1000,-1000))
            SMenuMgr.bxtoken1:Hide()
            SMenuMgr.pnlopen:Show()
            SMenuMgr.eftbg:Show()
            UIMeteor.Show(SMenuMgr.pnlefct)
            STeachMgr.ShowJump(STeachMgr.JUMP1, 0 ,ShowMgr.GoSelectCountry)

            local ivopen = wolf.UnitUIMgr:GetUINode(SMenuMgr.pnlopen, "open")
            local action = ivopen:GetImage():GetAction():Play()
            action:AddEventLua(Evt.Evt_Core_Action_Over, function()
                UIMeteor.Close()
                SArmyMgr.ShowGYLArmies()
				SMenuMgr.CloseMenu()
            end)
            return 
        end

        SMenuMgr.CloseMenu() 
        if index == 2 then
            StoryMgr.Show(10542,OnTimeBack)
            STeachMgr.ShowJump(STeachMgr.JUMP4, 3 ,ShowMgr.GoSelectCountry)
        end
        if index == 3 then
            StoryMgr.Show(10550,OnTimeBack)
            STeachMgr.ShowJump(STeachMgr.JUMP4, 3, ShowMgr.GoSelectCountry)
        end
    end)
    STeachMgr.Show(SMenuMgr.okbtn,3)

    local msg0,msg1,msg2 = "","",""
    if index == 1 then
        msg0 = Utils.GetString("world_title_gyl")
        msg1 = Utils.GenerateHtmlStr(
                {Utils.GetString("world_info_qdsy1"),"new_common_24", 25},
                {Utils.GetString("world_city_xiangyang"), "new_talk", 25},
                {Utils.GetString("world_info_qdsy2"), "new_common_24", 25}
            )
        msg2 = Utils.GetString("world_info_qdsy3")
    end

    if index == 2 then
        msg0 = Utils.GetString("story_chapter_qxzm")
        msg1 = Utils.GenerateHtmlStr(
                {Utils.GetString("story_chapter_msg3"),"new_common_24", 25}
            )
        msg2 = Utils.GetString("story_chapter_msg1")
    end

    if index == 3 then
        msg0 = Utils.GetString("story_chapter_hbzj")
        msg1 = Utils.GenerateHtmlStr(
                {Utils.GetString("story_chapter_msg3"),"new_common_24", 25}
            )
        msg2 = Utils.GetString("story_chapter_msg2")
    end

    wolf.UnitUIMgr:GetUINode(SMenuMgr.tkdtl, "token/lbname"):SetTextStr(msg0) 
    wolf.UnitUIMgr:GetUINode(SMenuMgr.tkdtl, "lbdetail"):SetTextStr(msg1) 
    wolf.UnitUIMgr:GetUINode(SMenuMgr.tkdtl, "token/lbdesc"):SetTextStr(msg2)  
end

function SMenuMgr.ShowMenu()
    wolf.UnitUIMgr:GetInstance():ToTop(SMenuMgr.rtview)
	SMenuMgr.rtview:Show()
	SMenuMgr.pnlmenu:Show()

    local teachover = STeachMgr.IsOver()
	SMenuMgr.bxtoken1:SetVisible(not teachover)
    SMenuMgr.bxtoken2:SetVisible(teachover)
    SMenuMgr.bxtoken3:SetVisible(teachover)
    SMenuMgr.pnlmenu:SetVisible(not teachover)
    if teachover then
        SMapMgr.SetBtn2State(false)
    end

    STeachMgr.Show(SMenuMgr.tokenbtn1,2)
    STeachMgr.Show(SMenuMgr.wthbtn,5)
end

function SMenuMgr.CloseMenu()
	SMenuMgr.rtview:Hide()
    SMenuMgr.pnlmenu:Hide()
    SMenuMgr.bxtoken1:Hide()
    SMenuMgr.bxtoken2:Hide()
    SMenuMgr.bxtoken3:Hide()
    SMenuMgr.tkdtl:Hide()
    SMenuMgr.pnlopen:Hide()
    SMenuMgr.eftbg:Hide()
end

function SMenuMgr.Over()
    if SMenuMgr.rtview then
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/show_menu.layout")
        SMenuMgr.rtview = nil
    end
end

