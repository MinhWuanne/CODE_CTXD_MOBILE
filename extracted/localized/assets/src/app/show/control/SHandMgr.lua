--手操管理
SHandMgr = SHandMgr or {}
SHandMgr.__name = "SHandMgr"

--四支部队
function SHandMgr.Init()
end

function SHandMgr.Free()
end

function SHandMgr.Start()
    SHandMgr.rtview = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/show_hand.layout", true)
    SHandMgr.rtview:Hide()
end

function SHandMgr.InitEvt()
    local menu2 = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand2/root_menu/menu") 
    local menu3 = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand3/root_menu/menu") 
    local talk2 = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand2/root_talk/pltalk") 
    local talk3 = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand3/root_talk/pltalk") 

    local click2 = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand2/root_move/click") 
    local click3 = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand3/root_move/click") 

    local chuji2 = wolf.UnitUIMgr:GetUINode(menu2, "1/icon") 
    local chuji3 = wolf.UnitUIMgr:GetUINode(menu3, "1/icon") 

    local state2 = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand2/root_icon/state_bg/lbstate") 
    local state3 = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand3/root_icon/state_bg/lbstate") 

    local function Hide()
        click2:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        click3:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)

        menu2:PlayHide()
        menu3:PlayHide()
        talk2:PlayHide()
        talk3:PlayHide()
    end

    local function Atk(id,code)
        Hide()
        BattleMacroMgr.scheduler:GoToScript(code)
        if id == 2 then
            state2:SetTextStr(Utils.GetString("world_unit_duel"))
        else
            state3:SetTextStr(Utils.GetString("world_unit_duel"))
        end
        STeachMgr.ShowJump(STeachMgr.JUMP2, 3, function()
            StoryMgr.Close()
            STeachMgr.CloseJump()
            ShowMgr.GoSelectCountry()
        end)
        TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueAtkHero)
    end

    chuji2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        Atk(2,"script2_1")
    end)

    chuji3:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        Atk(3,"script2_2")
    end)

    click2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        Atk(2,"script2_1")
    end)

    click3:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        Atk(3,"script2_2")
    end)
end

function SHandMgr.ShowGuanYuDead()
    local lbstate = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand3/root_icon/state_bg/lbstate") 
    lbstate:SetTextStr(Utils.GetString("world_ui_siwang"))
    local pnlicon = wolf.UnitUIMgr:GetUINode(SHandMgr.rtview, "show_hand/hand3") 
    pnlicon:UseShader(ShaderType.grey, true)
end

function SHandMgr.Show()
	SHandMgr.rtview:Show()
    SHandMgr.rtview:SetLocalPos(cc.p(wolf.SystemData:GetScreenW(),wolf.SystemData:GetScreenH()/2))
    wolf.UnitUIMgr:GetInstance():ToTop(SHandMgr.rtview)
    AudioMgr.PlaySound("story_start/5")
    SHandMgr.InitEvt()
end

function SHandMgr.CloseMenu()
	SHandMgr.rtview:Hide()
end

function SHandMgr.Over()
    if SHandMgr.rtview then
        SHandMgr.CloseMenu()
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/show_hand.layout")
        SHandMgr.rtview = nil
    end
end



