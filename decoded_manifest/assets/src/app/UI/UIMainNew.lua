

local _MainUI = _MainUI or {}

_MainUI.ACTEVENT = 2
_MainUI.WORLDEVENT = 3

_MainUI.honorChestNum = nil
UIMainNew = _MainUI
require "src.app.worldbase.view.WEvtMessageInfo"
require "src.app.crossShot.CrossShot"
function _MainUI.Init()
    -- Utils.DebugLog("_MainUI","_MainUINewInit")
    _MainUI.live = true
    _MainUI.code_nodes = {}
    _MainUI.is_show_red = false
    Utils.SetLogTagEnable( "_MainUI",false )
    _MainUI.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/ui_main_new.layout", true)
    wolf.UnitUIMgr:GetInstance():HideUI(_MainUI.ui)
    _MainUI.HornorTaskQue = {}
    _MainUI.InitBtns()
    _MainUI.ShowOthers()
    _MainUI.act_config_mgr = require "src.app.UI.UIMainActivityConfigMgr"

    --功勋
    local ui_feat = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_btn/btn_chest")
    local function OnClickFeat()
        FeatMgr.GotoMainPanel()
    end
    UnLockMgr.AddBtnEventLua(ui_feat,UnLock.GXB,OnClickFeat,UnLockMgr.CR,false)

    _MainUI.featTaskUIs = {}
    for idx=1,3 do
        local label_value = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_feat_task/img_label_bg"..idx.."/label/label_value")
        _MainUI.featTaskUIs["honor"..idx] = label_value
    end

    ui_feat = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_btn/btn_pro")
    UnLockMgr.AddBtnEventLua(ui_feat,UnLock.GXB,OnClickFeat,UnLockMgr.CR,false)
    _MainUI.is_touch = false
    local btn = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_feat_task/btn")
    local isfinish = false
    local function OnClickSearch()
        if isfinish then return end
        isfinish = true
        WCityMgr.SearchEnemyCity(function ()
            isfinish = false
            GuideMgr.CheckShow()
        end)
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,OnClickSearch)

    local img_db = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/img_finish_effects")
    img_db:Hide()

    img_db = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/img_finish_effects")
    img_db:Hide()
    local btn_top = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/img_pro_bg/btn")
    UnLockMgr.AddBtnEventLua(btn_top,UnLock.GXB,OnClickFeat,UnLockMgr.CR,false)

    local warlyt = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_war")
    local events_panel = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/events_panel")
    _MainUI.eventMgr = require "src.app.UI.UIMainEventMgr"
    _MainUI.eventMgr:BindPanel(events_panel)
    _MainUI.actives = {}
    _MainUI.events = {}
    _MainUI:AddTopVisibleBtn()
    --国家结盟
    local union = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_right/panel/nation_union")
    local function OnNationUnion()
        --显示国家结盟面板
        NationMgr.ShowUnionTip()
    end
    wolf.UnitUIMgr:GetUINode(union,"showbtn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,OnNationUnion)
    _MainUI.HideNationTasks()
    _MainUI.ChangeResLabelAnchorPoint()

    local panel_web_close = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout/web_main/panel_web_close")
    local close = wolf.UnitUIMgr:GetUINode(panel_web_close, "close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,_MainUI.CloseMainWeb)
    _MainUI.CloseMainWeb()
    -- _MainUI.AddActivetyByName(Utils.GetString("sign_in_sign"),function ( ... )
    --     PageMgr.OpenView("src.app.sign_in.control.SignInMgr")
    -- end)
    
    _MainUI.ReSetBlueRootParent()
    --资源提示界面初始化
    local panel_res_tip = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res_tip")
    local close = wolf.UnitUIMgr:GetUINode(panel_res_tip, "close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        panel_res_tip:Hide()
    end)

    local btn = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/food/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        panel_res_tip:Show()
    end)

    local Layout_top = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel")
    _MainUI.top_pos = Layout_top:GetLocalPos()

    local Layout_left = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel")
    _MainUI.left_pos = Layout_left:GetLocalPos()

    local Layout_right = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_right/panel")
    _MainUI.right_pos = Layout_right:GetLocalPos()

    local Layout_top_left = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel")
    _MainUI.top_left_pos = Layout_top_left:GetLocalPos()

    local Layout_bottom_left = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel")
    _MainUI.bottom_left_pos = Layout_bottom_left:GetLocalPos()

    local Layout_bottom_right = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel")
    _MainUI.bottom_right_pos = Layout_bottom_right:GetLocalPos()

    _MainUI.chat_pos = ChatWidgetMini.panel_chat_widget_mini:GetLocalPos()

    _MainUI.panel_res = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res")
    _MainUI.panel_feat = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat")
    _MainUI.nation_task = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/nation_task")
    _MainUI.panel_mission = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_mission")
    _MainUI.nation_union = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_right/panel/nation_union")
    _MainUI.panel_player = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player")
    _MainUI.mini_map_bg = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg")
    _MainUI.scroll_bg = wolf.UnitUIMgr:GetUINode(_MainUI.panel_mission, "scroll_bg")
    --
    CrossShot.Init()
    --
    _MainUI.UIMainMore = require ("src.app.UI.UIMainMore").new(_MainUI.ui)
    _MainUI.GMTServerTime = nil
    _MainUI.GMTUpdateTimer = nil
end

function _MainUI.Free()
    _MainUI.UIMainMore:Over()
    --
    _MainUI.Clear()
    wolf.UnitUIMgr:GetInstance():RemoveUI(_MainUI.ui)
    _MainUI.ui = nil
    _MainUI.live = false
    CrossShot.Free()
end

function _MainUI.Clear( )
    local i = 1
    --处理非统一管理接口的事件
    WKfyzMgr.FreeIconList()

    local count = #_MainUI.actives
    while i <= count do
        local active = _MainUI.actives[i]
        _MainUI.RemoveActivetyByName(active.name)
        count = #_MainUI.actives
        i = i + 1
    end
    _MainUI.actives = {}

    local ids = {}
    for id,v in pairs(_MainUI.events) do
        ids[#ids + 1] = id
    end
    for i=1,#ids do
        local id = ids
        _MainUI.RemoveWorldEvents(id)
    end

    _MainUI.type = nil
    _MainUI.cross_dataNT = nil
    _MainUI.events = {}
    -- _MainUI.eventMgr.Clear()
    _MainUI.FreeValueModify()
    _MainUI.ClearLTTimer()
    _MainUI.ClearCrossLTTimer()
    _MainUI.ClearConfrontationEnterTimer()
    _MainUI.last_act_num = nil
    if _MainUI.timer then
        _MainUI.timer:TimerOver()
        _MainUI.timer = nil
    end
    --
    if _MainUI.GMTUpdateTimer then
        _MainUI.GMTUpdateTimer:TimerOver()
        _MainUI.GMTUpdateTimer = nil
    end

    _MainUI.eventMgr:ClearItems()
    _MainUI.GMTServerTime = nil
    _MainUI.frist_red = nil
end

function _MainUI.Intent()
    --更多
    _MainUI.UIMainMore:Intent()
    --红点
    _MainUI.InitRedPoint()
    RedPointMgr.UpdatePageRp()
    --战力动画
    local target = ValueModify.GetValue(ValueModify.type.player_fight)
    local dis = _MainUI.force_value - target
    if dis ~= 0 then
        local panel_player = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player")
        local label_force_value = wolf.UnitUIMgr:GetUINode(panel_player, "label_force_value")

        label_force_value.numValue = _MainUI.force_value
        Utils.PlayNumChangeAction(label_force_value, nil, target,false)
        _MainUI.force_value = target
    end

    
    _MainUI.RefreshHonorMission()

    _MainUI.AddChatUI()
end

function _MainUI.ReSetBlueRootParent( )
    MessageInfo.ReSetBlueRootParent(_MainUI.ui)
end

function _MainUI.InitRedPoint()
    local btn_DuiWu = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/btn_troop")
    RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.DuiWu,{},btn_DuiWu)
    local btn_RenWu = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_2/btn_mission")
    RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.RenWu,{},btn_RenWu)
    local btn_RenWu = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_4/btn_camp")
    RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.ZhengZhan,{},btn_RenWu)
    local img_red = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/img_red")
    RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.GongXunBang,{},img_red)
    local btn_more = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_2/btn_more")
    RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.GengDuo,{},btn_more)
    local btn_corps = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/btn_corps")
    RedPointMgr.AddRdEvent(PageMgr.GetCurPageName(),RedPointType.JTSQ,{},btn_corps) 

    local idx = nil
    for i=1,#_MainUI.actives do
        local active = _MainUI.actives[i]
        if active.item then
            local item_page = active.item.node

            if item_page then
                local item = wolf.UnitUIMgr:GetUINode(item_page, "item")
                if active.name == "seven_name_text" then
                    RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.QiRiHuoDong,{},item) 
                end
                if active.name == "active_name" then
                    local red = RedPointMgr.GetActiveState()
                    if not red then
                        red = PlayerData.isShowPseudoRed
                    end
                    wolf.UnitUIMgr:GetUINode(item_page, "img_red"):SetVisible(red)
                end
                if active.name == "title_chongzhi" then
                    RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.VipLiBao,{},item)
                end
                if active.name == "seven_sg" then
                    RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.JiaNianHua,{},item)
                end
            end
        end
    end
end

function _MainUI.UpdateHuoDongRp()
    -- local idx = nil
    -- for i=1,#_MainUI.actives do
    --     local active = _MainUI.actives[i]

    --     local item_page = active.item.node
    --     if item_page then
    --         if active.name == "active_name" then
    --             local red = RedPointMgr.GetActiveState()
    --             if not red then
    --                 red = PlayerData.isShowPseudoRed
    --             end
    --             wolf.UnitUIMgr:GetUINode(item_page, "img_red"):SetVisible(red)
    --         end
    --     end
    -- end
end

function _MainUI.SetMainBtnRed( )
    if _MainUI.btn_main then
        local rp = wolf.UnitUIMgr:GetUINode(_MainUI.btn_main, "rp")
        if PageMgr.IsInWorldScene() then
            rp:SetVisible(RedPointMgr.GetCaptialState())
        else
            rp:SetVisible(false)
        end
    end
end

function _MainUI.AddWldCrsBtn()
    if WGroupMgr.IsInWld() == true then
        _MainUI.AddActivetyByName("title_Kuafuguozhan",function ( ... )
            KFGZEntranceMgr.ShowKFGZView()
        end)
    else
        _MainUI.ClearCNKTimer()
        _MainUI.RemoveActivetyByName("title_Kuafuguozhan")
    end
end

function _MainUI.ChangeResLabelAnchorPoint()
    --资源
    local res_names = {"lumber","food","gold","diamond"}
    local label = nil
    local pos = nil
    local size = nil
    for i=1,#res_names do
        label = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/"..res_names[i].."/num")
        size = label:GetSize()
        pos = label:GetLocalPos()
        label:SetAnchorPoint(cc.p(0.5,0.5))
        label:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
    end

    --战力
    label = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player/label_force_value")
    size = label:GetSize()
    pos = label:GetLocalPos()
    label:SetAnchorPoint(cc.p(0.5,0.5))
    label:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
end

function _MainUI.Start(type)
    -- if  (type ~= "WorldMgr" and type ~= "CapitalMgr" and type ~= "CrossMgr") or
    --     type == _MainUI.type
    -- then
    --     wolf.UnitUIMgr:GetInstance():HideUI(_MainUI.ui)
    --     return
    -- end
    if not PlayerData.firstChargeBag then
        _MainUI.AddActivetyQue(4)
    end
    _MainUI.is_show_red = not ClientLocalData.UserInfo["code_show"] and ProductLine.efunXM
    local panel_player = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player")
    local img_red      = wolf.UnitUIMgr:GetUINode(panel_player, "img_red")
    _MainUI.ShowCodeRed(img_red,"player")
    _MainUI.AddActivetyQue(5)
    _MainUI.AddActivetyQue(3000)
    _MainUI.AddActivetyQue(3049)
    _MainUI.AddActivetyByName("active_name",function ( ... )
        PageMgr.OpenMgr("ActivityMgr", Common.Pack(2))
    end)
    _MainUI.CloseMainWeb()
    wolf.UnitUIMgr:GetInstance():ShowUI(_MainUI.ui)
    _MainUI.type = type
    local btn_level = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/btn_level")
    -- local honorchestbtn = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/btn_chest")
    local enable = VersionMgr.IsEnable(VersionMgr.FuncEnum.SDJX) and "WorldMgr" == _MainUI.type
    wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/btnzd"):SetVisible(enable)
    if "WorldMgr" == _MainUI.type or "EptMgr" == _MainUI.type then
        _MainUI.DelayCal(function ( ... )
            _MainUI.eventMgr:SetFristType(_MainUI.ACTEVENT)
        end,0.8,wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res"))
        _MainUI.SwitchMainBtn(false)
        -- honorchestbtn:Show()
        if UnLockMgr.GetUnLockState(UnLock.GXB) and WNTaskMgr.is_carring then
            wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Show()
        else
            wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Hide()
        end
        -- wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_national_task/task_root"):Show()
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg"):Show()
        -- wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_state/root"):Show()
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_right/panel/nation_union"):Hide()
        
        _MainUI.SetSeasonVisible(true)

        if "EptMgr" == _MainUI.type then
            wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/btnzd"):Hide()
        else 
            _MainUI.RequestWorldBoss()
        end

        if WNTaskMgr.GetNTaskState() then
            AudioMgr.PlayMusic(AudioMgr.MusicType.CountryWar)
        else
            AudioMgr.PlayMusic(AudioMgr.MusicType.WorldBg)
        end
        _MainUI.btn_search:SetVisible(UnLockMgr.GetUnLockState(UnLock.CONVENE))
        _MainUI.InitRedPoint()
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/lumber"):Hide()
        _MainUI.LayoutResPanel({wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/food"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/gold"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/diamond"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/time")})
        _MainUI.ReShowActivity( )
        _MainUI.ReShowEvents()
        _MainUI.RequestWorldTask()
        --
        _MainUI.RequestNationTaskViewVisible()
        _MainUI.ShowOthers(false)
    elseif "CapitalMgr" == _MainUI.type then
        _MainUI.DelayCal(function ( ... )
            _MainUI.eventMgr:SetFristType(_MainUI.ACTEVENT)
        end,0.8,wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res"))
        WUnionMgr.SetUnionVisible(false)
        _MainUI.LayoutResPanel({wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/lumber"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/food"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/gold"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/diamond"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/time")})
        _MainUI.HideWorldEvents(WEvtMgr.TP.TJL)
        _MainUI.HideWorldEvents(WEvtMgr.TP.GYL)
        _MainUI.SwitchMainBtn(true)
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/lumber"):Show()
        -- if UnLockMgr.GetUnLockState(UnLock.GXB) then
        --     wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/panel_feat"):Show()
        -- else
        --     wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/panel_feat"):Hide()
        -- end
        -- honorchestbtn:Hide()
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Hide()
        -- wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_national_task/task_root"):Hide()
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg"):Hide()
        -- wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_state/root"):Hide()
        _MainUI.btn_search:Hide()
        -- _MainUI.SwitchMissionUI()
        _MainUI.ReShowActivity( )
        AudioMgr.PlayMusic(AudioMgr.MusicType.CapitalBg)
        _MainUI.InitRedPoint()
        MainUI.SetTokenVisible(false)
        --
        _MainUI.ShowOthers(false)
        WKfyzMgr.SetIconVisible(true)
    elseif "CrossMgr" == _MainUI.type or "CFTMgr" == _MainUI.type then
        _MainUI.DelayCal(function ( ... )
            _MainUI.eventMgr:SetFristType(_MainUI.WORLDEVENT)
            local page = _MainUI.GetWorldEventNode( WEvtMgr.TP.LXGC )
            if page then
                page:Hide()
            end
        end,1,wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res"))
        if UnLockMgr.GetUnLockState(UnLock.GXB) and WNTaskMgr.is_carring then
            wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Show()
        else
            wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Hide()
        end
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg"):Show()
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_right/panel/nation_union"):Hide()
        _MainUI.SetSeasonVisible(false)
        WUnionMgr.SetUnionVisible(false)
        
        if WNTaskMgr.GetNTaskState() then
            AudioMgr.PlayMusic(AudioMgr.MusicType.CountryWar)
        else
            AudioMgr.PlayMusic(AudioMgr.MusicType.WorldBg)
        end
        _MainUI.btn_search:Hide()
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/lumber"):Hide()
        _MainUI.LayoutResPanel({wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/food"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/gold"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/diamond"),wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/time")})
        MainUI.HideOthers(false,true) 
        _MainUI.HideActivity()
        _MainUI.SwitchMainBtn(true)
        NationMgr.ChangeCounsellorEnable()
        _MainUI.SetCorpBtnVisible(false)
    end
    if _MainUI.is_hide_mission then
        _MainUI:HideNationTasks()
    end
    wolf.UnitUIMgr:GetInstance():ShowUI(_MainUI.ui)
    wolf.UnitUIMgr:GetInstance():ToTop(_MainUI.ui)

    local showRoleInfo = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player/btn")
    showRoleInfo:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (  )
        PageMgr.OpenMgr("RoleInfoMgr")
    end)
    
    _MainUI.InitMissionMgr()
    _MainUI.SwitchMissionUI()
    _MainUI.SetHsrwMenu(false)
    MainUI.InitBtns()
    _MainUI.AddChatUI()
    _MainUI.CheckActivetyQue()
    _MainUI.UnlockPush()
    _MainUI.RefreshHonorMission()
    _MainUI.CheckHornorGuideTips()
    _MainUI.SetVisible(true)
    -- if UnLockMgr.GetUnLockState(UnLock.GXB) then
    --     wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Show()
    -- else
    --     wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Hide()
    -- end
    --
    _MainUI.RequestLTInfo()
    _MainUI.RequestCrossLTInfo()
    _MainUI.RequestLTGXInfo()
    _MainUI.RequestConfrontationEnter()
    _MainUI.UIMainMore:Start(_MainUI.type)
    _MainUI.ShowGMTTime()
end

function _MainUI.Over(tp)
    if _MainUI.IsLive() == true then
        Utils.DebugLog("_MainUI","_MainUI.Over")
        RedPointMgr.ClearPageRp(tp)
        _MainUI.ClearHornorAction()
        wolf.UnitUIMgr:GetInstance():HideUI(_MainUI.ui)
        RoleInfoMgr.Over()
        MissionMgr.Over()
        MainUI.ClearTipPanel()
        _MainUI.ui:RemoveAllAction()
        _MainUI.ui:SetLocalAlpha(255)
        wolf.UnitUIMgr:GetInstance():HideUI(_MainUI.ui)
        _MainUI.HideNationTasks()
        _MainUI.type = nil
    end
end

function _MainUI.InitBtns( )
    _MainUI.btn_main = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/btn_main")

    _MainUI.btn_switch = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_1/btn_switch")
    
    _MainUI.panel_btn = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn")

    --更多
    local btn_more = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_2/btn_more")
    local function OnClickMore()
        _MainUI.UIMainMore:TryShow()
    end
    UnLockMgr.AddBtnEventLua(btn_more,UnLock.BAG,OnClickMore,UnLockMgr.CR,false)

    --任务
    local btn_mission = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_2/btn_mission")
    local function OnClickRenwu()
        PageMgr.OpenMgr("MissionViewMgr")
    end
    UnLockMgr.AddBtnEventLua(btn_mission,UnLock.TASK,OnClickRenwu,UnLockMgr.CR,false)

    --征战
    local btn_camp = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_4/btn_camp")
    local function OnClickWar()
        PageMgr.OpenMgr("CampaignEntranceMgr")
    end
    UnLockMgr.AddBtnEventLua(btn_camp,UnLock.CAMP,OnClickWar,UnLockMgr.CR,false)

    --国家
    local btn_nation = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_2/btn_nation")
    local function OnClickWar()
        PageMgr.OpenMgr("NationMgr")
    end
    UnLockMgr.AddBtnEventLua(btn_nation,UnLock.GJRW,OnClickWar,UnLockMgr.CR,false)

    local name = wolf.UnitUIMgr:GetUINode(btn_nation, "name")
    name:SetTextStr("mission_mission_national")

    if PlayerData.dynastySection and PlayerData.dynastySection > 0 and VersionMgr.IsEnable(VersionMgr.FuncEnum.WC) then
        name:SetTextStr("nation_dynasty_name")
    end

    --队伍
    local btn_troop = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/btn_troop")
    local function OnClickArmy()
        RedPointMgr.ClearPageRp("WorldMgr")
        PageMgr.OpenMgr("HeroCardMgr", Common.Pack(HeroCardMgr.RECRUIT_TYPE.Recruit))
    end
    UnLockMgr.AddBtnEventLua(btn_troop,UnLock.TEAM,OnClickArmy,UnLockMgr.CR,false)
    --搜城
    _MainUI.btn_search = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left_btn/panel/btn_search")

    _MainUI.isfinish = false
    local function OnClickSearch()
        WRydMgr.CloseRwjxRyd("UIMainNew")
        if _MainUI.isfinish == true then return end
        _MainUI.isfinish = true
        WCityMgr.SearchEnemyCity(function ()
            _MainUI.isfinish = false
            if WCityMgr.GetSearchCity() == 0 then
                GuideMgr.CleanLocalShow()
            else
                GuideMgr.CheckShow()
            end
        end)
    end
    _MainUI.btn_search:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,OnClickSearch)

    --军令详情
    _MainUI.btn_token = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left_btn/panel/btn_token")
    local function OnClickToken()
        PageMgr.OpenMgr("WOrderMgr")
    end
    _MainUI.btn_token:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,OnClickToken)
    _MainUI.btn_token:SetVisible(WNTaskMgr.GetNTaskState() and _MainUI.type == "WorldMgr")

    local btn_counsellor = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left_btn/panel/btn_counsellor")
    local function OnClickC()
        NationMgr.ChangeCounsellorEnable()
        _MainUI.SetCounsellorStatue()
    end
    btn_counsellor:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,OnClickC)
    btn_counsellor:SetVisible(PlayerData.isCounsellor)
    _MainUI.SetCounsellorStatue()
    -- _MainUI.btn_search:SetVisible(false)

    local btn_counsellor_info = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/btn_counsellor_info")

    local function OnClick()
        PageMgr.OpenMgr("NationCounsellorMgr")
    end
    btn_counsellor_info:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,OnClick)
    btn_counsellor_info:SetVisible(PlayerData.isCounsellor)

    --等级预告
    local btn_level = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/btn_level")
    if not btn_level.o_pos then
        btn_level.o_pos = btn_level:GetLocalPos()
    end
    local level_control = require "src.app.fun_other.level_tip.LevelTipControl"
    level_control.BindBtn(btn_level)

    --全屏地图
    local btnmap = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/btnmap")
    btnmap:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
         PageMgr.OpenMgr("WMidMapMgr")
    end)

    --季节
    local btnssn = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/btnseason")
    btnssn:SetVisible(WJjbhMgr.IsEnable() and WJjbhMgr.GetSeason() ~= WTag.SEASON_NONE and WGroupMgr.IsInWld() == true)
    btnssn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        PageMgr.OpenView("src.app.worldbase.view.WJjbhView")
    end)

    --组队
    local btnzd = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/btnzd")
    local enable = VersionMgr.IsEnable(VersionMgr.FuncEnum.SDJX)
    if enable == true then
        btnzd:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
            if UnLockMgr.GetUnLockState(UnLock.ZDRW) then
                PageMgr.OpenMgr("TeamMgr")
            else
                MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(UnLock.ZDRW))
            end
        end)
    end

    --军团
    local btn_corps = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/btn_corps")
    btn_corps:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        CorpsMgr.TryToOpenCorpsOfficerView()
    end)
    -- btn_corps:Show()
        
    local btn_sdk = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/btn_sdk")
    btn_sdk:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        MessageInfo.ShowMsgError("hw_sdk_limit_tip")
    end)
    if ProductLine.useMobo then
        btn_sdk:Show()
    else
        btn_sdk:Hide()
    end
    
    local btn_charge = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/btn_charge")
    btn_charge:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        SdkMgr.CallFunction("ShowWebView")
    end)
    btn_charge:Hide()
    if ProductLine.useMobo then
        btn_sdk:Show()
    end
end

function _MainUI.SetJoinCorpsState( state )
    local item = MainUI.GetActivityItem(10)
    if WorldMgr.IsLegionEnable() == true and item then
        local btn_active = wolf.UnitUIMgr:GetUINode(item, "item/btn_active")
        local label = wolf.UnitUIMgr:GetUINode(btn_active, "label")
        local text = ""
        if state then
            text = "corps_mainui_join_tip"
        else
            text = "corps_mainui_quit_tip"
        end
        label:SetTextStr(text)
    end
end

function _MainUI.SetCorpBtnVisible( visible )
    if not _MainUI.ui then
        return
    end
    local btn_corps = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/btn_corps")
    local btn_level = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/btn_level")
    if visible then
        btn_corps:Show()
        btn_level:Hide()
    else
        btn_corps:Hide()
        btn_level:Show()
    end
end

function _MainUI.SetCounsellorStatue( )
    local btn_counsellor = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left_btn/panel/btn_counsellor")
    local enable = NationMgr.IsCounsellorEnable()
    local label_statue = wolf.UnitUIMgr:GetUINode(btn_counsellor, "label_statue")
    
    local img = wolf.UnitUIMgr:GetUINode(btn_counsellor, "img")
    local texts = " "
    local temp = nil
    if not enable then
        img:SetImageInfo("btn_icon_zhihui_guanbi")
        texts = "chapter_close"
        temp = "new_ts4"
    else
        img:SetImageInfo("btn_icon_zhihui")
        texts = "upgrade_info_4"
        temp = "new_ts2"
    end
    label_statue:SetTextStr(texts)
    label_statue:SetTextTemplate(temp)
end

function _MainUI.SetCounsellorVisible( visible )
    local btn_counsellor = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left_btn/panel/btn_counsellor")
    local btn_counsellor_info = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/btn_counsellor_info")

    if not WNTaskMgr.is_carring or MainUI.IsType("CrossMgr") or MainUI.IsType("CFTMgr") then
        visible = false
    end

    if visible then
        btn_counsellor:Show()
        btn_counsellor_info:Show()
    else
        btn_counsellor:Hide()
        btn_counsellor_info:Hide()
    end

    if not ProductLine.UseMainland then
        btn_counsellor_info:Hide()
    end
end

function _MainUI.ShowCodeRed( node,key )

    if not _MainUI.is_show_red then
        node:Hide()
        return
    end
    _MainUI.code_nodes[key] = node
    node:Show()
end

function _MainUI.SetCodeRed( is_red )
    if not _MainUI.is_show_red then
        return
    end

    ClientLocalData.UserInfo["code_show"] = is_red
    ClientLocalData.SaveUserInfo()
    _MainUI.is_show_red = not ClientLocalData.UserInfo["code_show"] and ProductLine.efunXM

    if _MainUI.is_show_red then
        for k,node in pairs(_MainUI.code_nodes) do
            node:Show()
        end
    else
        for k,node in pairs(_MainUI.code_nodes) do
            node:Hide()
        end
    end
end

function _MainUI.RemoveCodeRedNode( key )
    if not _MainUI.is_show_red then
        return
    end
    _MainUI.code_nodes[key] = nil
end

function _MainUI.ShowOthers( isAnim )
    
    if _MainUI.isAnim then
        return
    end

    --显示控件
    -- local btn_troop = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/btn_troop")
    -- btn_troop:Show()

    -- local img_notch_2 = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_2")
    -- img_notch_2:Show()

    -- local img_notch_3 = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_3")
    -- img_notch_3:Show()
    local name = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/btn_troop/name")
    name:Show()
    local pos = cc.p(-721,_MainUI.panel_btn:GetLocalPos().y)
    if isAnim then
        _MainUI.isAnim = true
        _MainUI.MoveTo(_MainUI.panel_btn,pos,0.8,function (  )
            -- Utils.DebugLog("_MainUI","callback1")
            _MainUI.isAnim = false
            _MainUI.ShowOthers()
        end)
        return
    end

    local img_arror = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_1/img_arror")
    img_arror:SetLocalScale(cc.p(1,1))
    img_arror:SetLocalPos(cc.p(62 , 53))
    _MainUI.btn_switch:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        _MainUI.HideOthers(true)
    end)
    _MainUI.panel_btn:SetLocalPos(pos)
end
--460
function _MainUI.HideOthers( isAnim,isShowSeq )
    
    if _MainUI.isAnim then
        return
    end
    local pos = cc.p(-155,_MainUI.panel_btn:GetLocalPos().y)
    local func = function ( ... )
        _MainUI.ShowOthers(true)
    end
    if isShowSeq then
        pos = cc.p(100,2)
        func = nil
    end

    if isAnim then
        _MainUI.isAnim = true
        _MainUI.MoveTo(_MainUI.panel_btn,pos,0.8,function (  )
            -- Utils.DebugLog("_MainUI","callback2")
            local name = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/btn_troop/name")
            name:Hide()
            _MainUI.isAnim = false
            _MainUI.HideOthers()
        end)
        return
    end
    _MainUI.panel_btn:SetLocalPos(pos)
    local img_arror = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_1/img_arror")
    img_arror:SetLocalScale(cc.p(-1,1))
    img_arror:SetLocalPos(cc.p(62 + img_arror:GetSize().x , 53))
    _MainUI.btn_switch:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,func)
    
    --隐藏ui控件
    -- local btn_troop = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/btn_troop")
    -- btn_troop:Hide()

    -- local img_notch_2 = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_2")
    -- img_notch_2:Hide()

    -- local img_notch_3 = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel/panel_btn/img_notch_3")
    -- img_notch_3:Hide()
end

--添加玩家信息监听
function _MainUI.AddPlayerInfoListener(  )
    _MainUI.listeners.player = {}
    local panel_player = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player")
    local img_red      = wolf.UnitUIMgr:GetUINode(panel_player, "img_red")
    _MainUI.ShowCodeRed(img_red,"player")
    local img_lv_bg = wolf.UnitUIMgr:GetUINode(panel_player, "img_lv_bg")
    local label_lv = wolf.UnitUIMgr:GetUINode(panel_player, "img_lv_bg/label")
    if img_lv_bg and label_lv then
        local bgSz = img_lv_bg:GetSize()
        if bgSz and bgSz.x > 0 and bgSz.y > 0 then
            label_lv:SetAnchorPoint(cc.p(0.5, 0.5))
            label_lv:SetLocalPos(cc.p(bgSz.x * 0.5, bgSz.y * 0.5 + 2))
            if label_lv.SetHorAligment then label_lv:SetHorAligment(HorAligment.center) end
            if label_lv.SetVerAligment then label_lv:SetVerAligment(VerAligment.center) end
        end
    end
    local label_name = wolf.UnitUIMgr:GetUINode(panel_player, "label_name")
    local label_vip = wolf.UnitUIMgr:GetUINode(panel_player, "label_vip")
    local label_force_value = wolf.UnitUIMgr:GetUINode(panel_player, "label_force_value")
    local player_exp = wolf.UnitUIMgr:GetUINode(panel_player, "pro_exp")
    local btn_vip = wolf.UnitUIMgr:GetUINode(panel_player, "btn_vip")
    btn_vip:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        PageMgr.OpenMgr("ChargeMgr",{ChargeMgr.types.Vip})
    end)
    local isInit = true
    local function FormatNum(ui, num)
        if num >= 100000000 then
            local format = "%.1f" .. wolf.TranslateMgr:GetInstance():GetText("san_slg_unit_yi")
            ui:SetTextStr(string.format(format, num/100000000))
        elseif num >= 100000 then
            local format = "%d" .. wolf.TranslateMgr:GetInstance():GetText("san_slg_unit_wan")
            ui:SetTextStr(string.format(format, num/10000))
        else
            ui:SetTextStr(num)
        end
    end

    local function RefreshPlayerLv()
        local lv = ValueModify.GetValue(ValueModify.type.player_lv)
        label_lv:SetTextStr(tostring(lv))
        _MainUI.InitBtns()
        local level_control = require "src.app.fun_other.level_tip.LevelTipControl"
        level_control.RequestTip(level_control.SetBtnLevelTip)
        MissionBar.AddUpdateCommand()
        if not isInit and lv > 4  then
            _MainUI.CheckActivetyQue()
        end
        isInit = false
        _MainUI.eventMgr:SetBtnVisible(lv > 4)
    end
    local function RefreshPlayerName()
        label_name:SetTextStr(ValueModify.GetValue(ValueModify.type.player_name))
    end
    local function RefreshPlayerFight()
        if label_force_value.numValue then
            Utils.PlayNumChangeAction( label_force_value, nil, tonumber(ValueModify.GetValue(ValueModify.type.gold)), false)
        else
            FormatNum(label_force_value,ValueModify.GetValue(ValueModify.type.player_fight))
        end
    end
    local function RefreshPlayerVip()
        local vip = ValueModify.GetValue(ValueModify.type.player_vip)
        label_vip:SetTextStr(tostring(vip))
        if _MainUI.frist_red and vip > 0 then
            _MainUI.frist_red:Show()
        end
    end
    local function RefreshPlayerExp()
        local scale = ValueModify.GetValue(ValueModify.type.player_exp) / ValueModify.GetValue(ValueModify.type.next_Lv_exp)
        scale = math.min(1.0,scale)
        player_exp:SetLocalScale(cc.p(scale,1))
    end

    
    _MainUI.listeners.player[1] = {id = ValueModify.AddEventListen(ValueModify.type.player_lv, RefreshPlayerLv), type = ValueModify.type.player_lv}
    _MainUI.listeners.player[2] = {id = ValueModify.AddEventListen(ValueModify.type.player_name, RefreshPlayerName), type = ValueModify.type.player_name}
    -- _MainUI.listeners.player[3] = {id = ValueModify.AddEventListen(ValueModify.type.player_fight, RefreshPlayerFight), type = ValueModify.type.player_fight}
    _MainUI.listeners.player[3] = {id = ValueModify.AddEventListen(ValueModify.type.player_vip, RefreshPlayerVip), type = ValueModify.type.player_vip}
    _MainUI.listeners.player[4] = {id = ValueModify.AddEventListen(ValueModify.type.player_exp, RefreshPlayerExp), type = ValueModify.type.player_exp}
    _MainUI.listeners.player[5] = {id = ValueModify.AddEventListen(ValueModify.type.unreadMailCount, ChatWidgetMini.RefreshMailUnRead), type = ValueModify.type.unreadMailCount}

    
    RefreshPlayerLv()
    RefreshPlayerName()
    RefreshPlayerFight()
    _MainUI.force_value = ValueModify.GetValue(ValueModify.type.player_fight)
    RefreshPlayerVip()
    RefreshPlayerExp()
    ChatWidgetMini.RefreshMailUnRead()

end

function _MainUI.RemovePlayerInfoListener( )
    if not _MainUI.listeners.player then
        return
    end
    for i=1,#_MainUI.listeners.player do
        local listener = _MainUI.listeners.player[i]
        ValueModify.RemoveEventListen(listener.type, listener.id)
    end
    _MainUI.listeners.player = {}
end

--添加资源信息监听
function _MainUI.AddResourcesListener(  )
    Utils.DebugLog("_MainUI","_MainUI.AddResourcesListener!")
    _MainUI.listeners.res = {}
    local panel_res = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res")
    local lumber_main = wolf.UnitUIMgr:GetUINode(panel_res, "lumber/num")
    local food_main = wolf.UnitUIMgr:GetUINode(panel_res, "food/num")
    local gold_main = wolf.UnitUIMgr:GetUINode(panel_res, "gold/num")
    local diamond_main = wolf.UnitUIMgr:GetUINode(panel_res, "diamond/num")

    local gold_buy = wolf.UnitUIMgr:GetUINode(panel_res, "gold/buy")
    gold_buy:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        if UnLockMgr.GetUnLockStateMsg(UnLock.JSJB) then
            PageMgr.OpenMgr("SacrificeMgr",{SacrificeMgr.prayTypes.Gold,"earth"})
        end
    end)
    local diamond_buy = wolf.UnitUIMgr:GetUINode(panel_res, "diamond/buy")
    diamond_buy:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        PageMgr.OpenMgr("ChargeMgr")
    end)

    local function FormatNum(ui, num)
        if num >= 100000000 then
            local format = "%.1f" .. wolf.TranslateMgr:GetInstance():GetText("san_slg_unit_yi")
            ui:SetTextStr(string.format(format, num/100000000))
        elseif num >= 100000 then
            local format = "%d" .. wolf.TranslateMgr:GetInstance():GetText("san_slg_unit_wan")
            ui:SetTextStr(string.format(format, num/10000))
        else
            ui:SetTextStr(num)
        end
    end

    local function LumberModify()
        if lumber_main.numValue and lumber_main:IsVisible() then
            Utils.PlayNumChangeAction( lumber_main, nil, tonumber(ValueModify.GetValue(ValueModify.type.lumber)))
        else
            local str = Utils.GetValueStr(ValueModify.GetValue(ValueModify.type.lumber))
            lumber_main:SetTextStr(str)
        end
    end

    local function FoodModify()
        if food_main.numValue then
            Utils.PlayNumChangeAction( food_main, nil, tonumber(ValueModify.GetValue(ValueModify.type.food)))
        else
            local str = Utils.GetValueStr(ValueModify.GetValue(ValueModify.type.food))
            food_main:SetTextStr(str)
        end
    end
    local function GoldModify()
        Utils.DebugLog("_MainUI",gold_main.numValue)
        if gold_main.numValue then
            Utils.PlayNumChangeAction( gold_main, nil, tonumber(ValueModify.GetValue(ValueModify.type.gold)))
        else
            local str = Utils.GetValueStr(ValueModify.GetValue(ValueModify.type.gold))
            gold_main:SetTextStr(str)
        end
    end
    local function DiamondModify()
        if diamond_main.numValue then
            Utils.PlayNumChangeAction( diamond_main, nil, tonumber(ValueModify.GetValue(ValueModify.type.diamond)),nil,nil,nil,true)
        else
            local str = Utils.GetSPValueStr(ValueModify.GetValue(ValueModify.type.diamond))
            diamond_main:SetTextStr(str)
        end
    end

    _MainUI.listeners.res[1] = {id = ValueModify.AddEventListen(ValueModify.type.gold, GoldModify), type = ValueModify.type.gold}
    _MainUI.listeners.res[2] = {id = ValueModify.AddEventListen(ValueModify.type.diamond, DiamondModify), type = ValueModify.type.diamond}
    _MainUI.listeners.res[3] = {id = ValueModify.AddEventListen(ValueModify.type.food, FoodModify), type = ValueModify.type.food}
    _MainUI.listeners.res[4] = {id = ValueModify.AddEventListen(ValueModify.type.lumber, LumberModify), type = ValueModify.type.lumber}
    LumberModify()
    lumber_main.numValue = ValueModify.GetValue(ValueModify.type.lumber)
    GoldModify()
    gold_main.numValue = ValueModify.GetValue(ValueModify.type.gold)
    DiamondModify()
    diamond_main.numValue = ValueModify.GetValue(ValueModify.type.diamond)
    FoodModify()
    food_main.numValue = tonumber(ValueModify.GetValue(ValueModify.type.food))
end


function _MainUI.RemoveResourcesListener(  )
    if not _MainUI.listeners.res then
        return
    end
    for i=1,#_MainUI.listeners.res do
        local listener = _MainUI.listeners.res[i]
        ValueModify.RemoveEventListen(listener.type, listener.id)
    end
    _MainUI.listeners.res = {}
end

function _MainUI.AddHornorListener( )
    _MainUI.listeners.hor = {}
    local honor_main = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/label_honor")
    local honor_bar = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/pro_honor")
    local honor_chest_num = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/btn_chest/label")
    local last_max = nil
    local function RefreshHonor()
        local honor = ValueModify.GetValue(ValueModify.type.honor)
        local maxHonor = ValueModify.GetValue(ValueModify.type.maxHonor)
        local panel_btn = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_btn")
        local pos = panel_btn:GetLocalPos()
        pos.y = honor_bar:GetLocalPos().y + honor_bar:GetSize().y / 2 - panel_btn:GetSize().y * panel_btn:GetLocalScale().y / 2
        panel_btn:SetLocalPos(pos)
        _MainUI.CheckHornorGuideTips()
        if last_max ~= nil and last_max ~= maxHonor and _MainUI.hornor_box_func == nil then
            local function FinishAction (  )
                _MainUI.is_tip = true
                last_max = maxHonor
                local img_db = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/img_finish_effects")
                local targetPos = honor_main:GetWorldPos().y + honor_main:GetSize().y * honor_main:GetWorldScale().y / 2 - img_db:GetSize().y * img_db:GetWorldScale().y / 2
                img_db:SetWorldPos(cc.p(img_db:GetWorldPos().x,targetPos))
                local label = wolf.UnitUIMgr:GetUINode(img_db, "label")
                label:RemoveAllAction()
                local function boxAction(  )
                    local offset = 1.5
                    local durtion = 0.3
                    local move = wolf.DoMoveTo:Create(durtion,cc.p(panel_btn:GetLocalPos().x,pos.y + offset))
                    local reverse = wolf.DoMoveTo:Create(durtion,cc.p(panel_btn:GetLocalPos().x,pos.y - offset * 2))
                    local seq = wolf.DoSequence:Create(move,reverse)
                    local action = wolf.DoRepeatForever:Create(seq)
                    panel_btn:RunAction(action)
                    _MainUI.DelayCal(function ( ... )
                        _MainUI.is_tip = false
                        panel_btn:RemoveAllAction()
                        panel_btn:SetLocalPos(pos)
                        local honor = ValueModify.GetValue(ValueModify.type.honor)
                        local maxHonor = ValueModify.GetValue(ValueModify.type.maxHonor)
                        honor_main:SetTextStr(honor.."/"..maxHonor)
                        -- honor_main:SetMaxNum(maxHonor)
                        -- honor_main:SetCurNum(honor, true)
                        local scale = honor / maxHonor
                        scale = math.min(1.0,scale)
                        honor_bar:SetLocalScale(cc.p(scale,1))
                        _MainUI.hornor_box_func = nil
                    end,1.5)
                end
                UIHelper.RunImageDB(img_db,boxAction)
                label:Show()
                _MainUI.DelayCal(function ( ... )
                    label:Hide()
                end,1,label)
            end
            _MainUI.hornor_box_func = FinishAction
            return
        elseif _MainUI.hornor_box_func or _MainUI.is_tip then
                return
        end
        last_max = maxHonor
        honor_main:SetTextStr(honor.."/"..maxHonor)
        -- honor_main:SetMaxNum(maxHonor)
        -- honor_main:SetCurNum(honor, true)
        local scale = honor / maxHonor
        scale = math.min(1.0,scale)
        honor_bar:SetLocalScale(cc.p(scale,1))
    end

    local function RefreshHonorChest()
        honor_chest_num:SetTextStr("X"..tostring(ValueModify.GetValue(ValueModify.type.honorChest)))
    end

    _MainUI.listeners.hor[1] = {id = ValueModify.AddEventListen(ValueModify.type.honor, RefreshHonor),type = ValueModify.type.honor}
    _MainUI.listeners.hor[2] = {id = ValueModify.AddEventListen(ValueModify.type.maxHonor, RefreshHonor),type =ValueModify.type.maxHonor}
    -- ValueModify.AddEventListen(ValueModify.type.honorChest, RefreshHonorChest)

    RefreshHonor()
    -- RefreshHonorChest()
end

function _MainUI.RemoveHornorListener(  )
    if not _MainUI.listeners.hor then
        return
    end
    for i=1,#_MainUI.listeners.hor do
        local listener = _MainUI.listeners.hor[i]
        ValueModify.RemoveEventListen(listener.type, listener.id)
    end
    _MainUI.listeners.hor = {}
end

function _MainUI.CheckHornorGuideTips( )

    if not PageMgr.IsInWorldScene() then
        return
    end

    local ui = _MainUI.guide_hornor_ui

    local is_red = RedPointMgr.GetFuncState(RedPointType.GongXunBang)
    local lv = ValueModify.GetValue(ValueModify.type.player_lv)
    Utils.DebugLog("_MainUI","CheckTips",is_red,lv,ui,type(is_red))

    if is_red and lv < 20 and not ui then
        Utils.DebugLog("_MainUI","EnterTips")
        local tips = Utils.GenerateHtmlStr(
            {"feat_guide_tips", "new_zhanli", 22}
        )
        _MainUI.guide_hornor_ui = _MainUI.ShowGuideTips(tips,"honor")
    elseif not is_red and lv >= 20 and ui then
        _MainUI.HideGuideTips(ui)
        _MainUI.guide_hornor_ui = nil
        Utils.DebugLog("_MainUI","HideTips")
    end
end

function _MainUI.SetMainBtnState(state)
    if  _MainUI.btn_main then
        _MainUI.btn_main:SetUIState(state)
    end
end

function _MainUI.AddTopVisibleBtn(  )
    
    local item_page = wolf.UnitUIMgr:CreateUITemplate("item_active")
    local btn_active = wolf.UnitUIMgr:GetUINode(item_page, "item/btn_active")
    local label = wolf.UnitUIMgr:GetUINode(btn_active, "label")
    local label_tip =  wolf.UnitUIMgr:GetUINode(item_page, "label_tip")
    local img_red = wolf.UnitUIMgr:GetUINode(item_page, "img_red")
    local size = btn_active:GetSize()
    img_red:Hide()
    label:SetTextStr("less")
    btn_active:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( )
        _MainUI.eventMgr:ChangeVisible()
    end)

    --计算label_tip的位置
    local pos = label:GetWorldPos()
    local l_size = label:GetSize()
    local _size = label:GetContentSize()
    local scale = label:GetWorldScale()
    l_size.x = l_size.x * scale.x
    l_size.y = l_size.y * scale.y
    _size.x = _size.x * scale.x
    _size.y = _size.y * scale.y
    pos.y = pos.y + l_size.y - _size.y
    _size = label_tip:GetSize()
    scale = label_tip:GetWorldScale()
    _size.x = _size.x * scale.x
    _size.y = _size.y * scale.y
    pos.y = pos.y - 5 - _size.y / 2
    pos.x = label_tip:GetWorldPos().x
    label_tip:SetWorldPos(pos)
    local Image_1 = wolf.UnitUIMgr:GetUINode(btn_active, "Image_1")
    Image_1:SetImageInfo("switch_top_btn")
    Image_1:SetLocalScale(cc.p(-1,1))
    Image_1:SetLocalPos(cc.p(size.x / 2 - Image_1:GetSize().x / 2 * Image_1:GetLocalScale().x,size.y / 2 - Image_1:GetSize().y / 2  * Image_1:GetLocalScale().y))

    local function ChangeState( visible )
        if visible then
            label:SetTextStr("less")
            Image_1:SetLocalScale(cc.p(-1,1))
        else
            label:SetTextStr("more")
            Image_1:SetLocalScale(cc.p(1,1))
        end
        Image_1:SetLocalPos(cc.p(size.x / 2 - Image_1:GetSize().x / 2 * Image_1:GetLocalScale().x,size.y / 2 - Image_1:GetSize().y / 2  * Image_1:GetLocalScale().y))
    end

    _MainUI.eventMgr:BindVisibleBtnItem(item_page,ChangeState)
end

function _MainUI.SwitchMainBtn( isCity )
    local func = nil
    local text = nil
    local img_name = nil
    if "CapitalMgr" == _MainUI.type then
        func = function (  )
            if WKfyzMgr.IsCanInKfyz() == true then
                PageMgr.EnterScene("EptScene")
            else
                PageMgr.EnterScene("WorldScene")
            end
            _MainUI.btn_main:SetUIState(false)
        end
        text = "world_city_world"
        img_name = "btn_world"
        _MainUI.btn_main:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,func)
    elseif "WorldMgr" == _MainUI.type or "EptMgr" == _MainUI.type or "CFTMgr" == _MainUI.type then
        func = function (  )
            PageMgr.EnterScene("CapitalScene")
            _MainUI.btn_main:SetUIState(false)
            --PageMgr.OpenMgr("BattleMacroMgr", Common.Pack(nil, require "src.app.battleMacro.specificBattle.storyBattle.scripts.Script1"))
        end
        text = "world_city_zhucheng"
        img_name = "btn_cap"
        UnLockMgr.AddBtnEventLua(_MainUI.btn_main,UnLock.CAPT,func,UnLockMgr.CR,false)
    elseif "CrossMgr" == _MainUI.type then
        func = function (  )
            PageMgr.BackScene()
            _MainUI.btn_main:SetUIState(false)
            --PageMgr.OpenMgr("BattleMacroMgr", Common.Pack(nil, require "src.app.battleMacro.specificBattle.storyBattle.scripts.Script1"))
        end
        text = "san_slg_common_back"
        img_name = "btn_world"
        UnLockMgr.AddBtnEventLua(_MainUI.btn_main,UnLock.CAPT,func,UnLockMgr.CR,false)
    end
    local img = wolf.UnitUIMgr:GetUINode(_MainUI.btn_main, "img")
    img:SetImageInfo(img_name)
    img:SetLocalPos(cc.p(_MainUI.btn_main:GetSize().x / 2 - img:GetSize().x * img:GetLocalScale().x  / 2, _MainUI.btn_main:GetSize().y / 2 - img:GetSize().y * img:GetLocalScale().y / 2))
    local label = wolf.UnitUIMgr:GetUINode(_MainUI.btn_main, "name")
    label:SetTextStr(text)
end

function _MainUI.GetMiniMap()
    return wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/mini_map_bg", true)
end

function _MainUI.GetMiniUnion()
    local mini_union = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/ivunion", true)
    return mini_union
end


function _MainUI.GetMainWebView(  )
    local web_main = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout/web_main")
    return web_main
end

function _MainUI.AddCloseWebCalBack( calback )
    if calback then
        _MainUI.web_close_calback = calback
    end
end

function _MainUI.CloseMainWeb(  )
    local web_main = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout/web_main")
    web_main:Hide()
    if _MainUI.web_close_calback then
        local cal = _MainUI.web_close_calback
        _MainUI.web_close_calback = nil
        cal()
    end
end

function _MainUI.SetUnionVisible(visible)
    local unionUI = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_right/panel/nation_union")
    _MainUI.visible_union = visible
    unionUI:SetVisible(false)

    local unionUI = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/ivunion")
    _MainUI.visible_union = visible
    unionUI:SetVisible(visible)
end

--设置军令详情的Visible
function _MainUI.SetTokenVisible(visible)

    if _MainUI.type == "CapitalMgr" then
        visible = false
    end

    if _MainUI.btn_token then
        _MainUI.btn_token:SetVisible(visible)
    end
end

function _MainUI.SetUnionTips( tips )
    local path = "Layout_right/panel/nation_union/showbtn/name"
    wolf.UnitUIMgr:GetUINode(_MainUI.ui, path):SetTextStr(tips)
end

function _MainUI.GetResNode( key )
    local node = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/"..key.."/icon")
    return node
end

function _MainUI.GetLvNode( )
    local node = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player/img_lv_bg/label")
    return node
end

function _MainUI.GetPanelByKey( key )
    _MainUI.panel_res = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res")
    _MainUI.panel_feat = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat")
    _MainUI.nation_task = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/nation_task")
    _MainUI.panel_mission = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_mission")
    _MainUI.nation_union = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_right/panel/nation_union")
    _MainUI.panel_player = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player")
    _MainUI.mini_map_bg = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg")

    local panel = nil

    if key == "res" then
        panel = _MainUI.panel_res
    elseif key == "feat" then
        panel = _MainUI.panel_feat
    elseif key == "nation_task" then
        panel = _MainUI.nation_task
    elseif key == "mission" then
        panel = _MainUI.panel_mission
    elseif key == "union" then
        panel = _MainUI.nation_union
    elseif key == "player" then
        panel = _MainUI.panel_player
    elseif key == "mini_map" then
        panel = _MainUI.mini_map_bg
    elseif key == "UI" then
        panel = _MainUI.ui
    elseif key == "Layout" then
        panel = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout/panel")
    end

    return panel
end

function _MainUI.ClearTipPanel(  )
    local panel = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout/panel")
    for i = 0, panel:GetChildNum()-1 do
        panel:GetChildAt(i):Hide()
    end
end

function _MainUI.AddActivetyByName( name, enterFunc ,datas )
    local activity_info = { ["name"] = name, ["func"] = enterFunc }

    for i=1,#_MainUI.actives do
        local name = _MainUI.actives[i].name
        if name == activity_info.name then
            print("ACT HAVE CHECK!")
            return
        end
    end
    local _type = false
    if name == "active_name" then
        _type = true
        activity_info.img = "btn_coin9"
    end

    _MainUI.actives[#_MainUI.actives + 1] = {name = activity_info.name,func = activity_info.func,img = activity_info.img, data = datas, show_type = _type}
    _MainUI.CheckActivetyQue()
end

function _MainUI.AddActivetyQue( active_id, datas,item_node )
    Utils.DebugLog("_MainUI","AddActivetyQue",datas)
    if datas and datas.activityType == "operation_seven" then
        active_id = datas.activityType
    end
    local activity_info = _MainUI.act_config_mgr.GetActInfo( active_id )
    Utils.DebugLog("_MainUI",active_id,activity_info)

    if not activity_info then
        return    
    end

    if datas then
        activity_info.name = datas.outName or activity_info.name
        activity_info.img  = datas.outIcon or activity_info.img
    end

    if datas and datas.entranceName then
        activity_info.name = datas.entranceName
    end

    if datas and datas.entranceIcon then
        activity_info.img = datas.entranceIcon
    end

    if datas and datas.entranceName then
        activity_info.name = datas.entranceName
    end

    for i=1,#_MainUI.actives do
        local name = _MainUI.actives[i].name
        if name == activity_info.name then
            return
        end
    end
    --
    
    Utils.DebugLog("_MainUI",_MainUI.actives)

    if item_node then
        local temp = {id = active_id,name = activity_info.name,func = activity_info.func,img = activity_info.img, data = datas,page =  item_node,show_type = activity_info.type }
        local idx = _MainUI.last_act_num or 0
        temp.item = _MainUI.eventMgr:AddItem(item_node,_MainUI.ACTEVENT)
        table.insert(_MainUI.actives,idx + 1,temp)
    else
        _MainUI.actives[#_MainUI.actives + 1] = {id = active_id,name = activity_info.name,func = activity_info.func,img = activity_info.img, data = datas,page =  item_node,show_type = activity_info.type }
    end

    --若已经初始化完成，则立刻加入到page当中
    -- local idx = _MainUI.eventMgr:GetStartIdxByType(_MainUI.ACTEVENT)
    -- local item = _MainUI.eventMgr:GetItem(idx)
    -- if item then
    --     _MainUI.CheckActivetyQue()
    -- end
    _MainUI.CheckActivetyQue()

end

function _MainUI.CheckActivetyQue(  )
    local visible = _MainUI.eventMgr:GetVisibleItemsByType(_MainUI.ACTEVENT)
    if not _MainUI.type or visible == false then
        return
    end

    if PlayerData.player_lv < 5 or _MainUI.last_act_num and _MainUI.last_act_num == #_MainUI.actives then
        return
    end
    local start  = _MainUI.last_act_num or 1

    if start > 1 then
        start = start + 1
    end
    Utils.DebugLog("_MainUI","_MainUI.CheckActivetyQue")
    Utils.DebugLog("_MainUI",start)
    _MainUI.last_act_num = #_MainUI.actives
    local active = nil
    local temp = {}--clone(_MainUI.actives)
    for i=1,#_MainUI.actives do
        temp[i] = _MainUI.actives[i]
    end
    for i=start,#_MainUI.actives do
        active = temp[i]
        if active and not active.page then
            active.item = _MainUI.AddActivety( active.name,active.func,active.img,active.data,active.id, active.show_type )
        end
    end
end

function _MainUI.AddActivety( activeName,enterFunc,img, data,id ,show_type )
    -- _MainUI.actives[#_MainUI.actives + 1] = activeName
    Utils.DebugLog("_MainUI","AddActivety",activeName,data)
    local item_page = wolf.UnitUIMgr:CreateUITemplate("item_active")
    local btn_active = wolf.UnitUIMgr:GetUINode(item_page, "item/btn_active")
    local label = wolf.UnitUIMgr:GetUINode(btn_active, "label")
    local label_tip =  wolf.UnitUIMgr:GetUINode(item_page, "label_tip")
    local img_red = wolf.UnitUIMgr:GetUINode(item_page, "img_red")
    local size = btn_active:GetSize()
    img_red:Hide()
    label:SetTextStr(activeName)
    btn_active:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( )
        enterFunc(data)
    end)

    --计算label_tip的位置
    local pos = label:GetWorldPos()
    local l_size = label:GetSize()
    local _size = label:GetContentSize()
    local scale = label:GetWorldScale()
    l_size.x = l_size.x * scale.x
    l_size.y = l_size.y * scale.y
    _size.x = _size.x * scale.x
    _size.y = _size.y * scale.y
    pos.y = pos.y + l_size.y - _size.y
    _size = label_tip:GetSize()
    scale = label_tip:GetWorldScale()
    _size.x = _size.x * scale.x
    _size.y = _size.y * scale.y
    pos.y = pos.y - 5 - _size.y / 2
    pos.x = label_tip:GetWorldPos().x
    label_tip:SetWorldPos(pos)
    local item_info = _MainUI.eventMgr:AddItem(item_page,_MainUI.ACTEVENT,show_type)
    local Image_1 = wolf.UnitUIMgr:GetUINode(btn_active, "Image_1")
    Image_1:SetLocalScale(1)
    if img then
        Image_1:SetImageInfo(img)
    end
    Image_1:SetLocalPos(cc.p(size.x / 2 - Image_1:GetSize().x / 2,size.y / 2 - Image_1:GetSize().y / 2))
    local item = wolf.UnitUIMgr:GetUINode(item_page, "item")
    if activeName == "seven_name_text" then
        RedPointMgr.AddRdEvent(PageMgr.GetCurPageName(),RedPointType.QiRiHuoDong,{},item) 
    end
    if activeName == "sign_in_sign" then
        RedPointMgr.AddRdEvent(PageMgr.GetCurPageName(),RedPointType.QianDao,{},item) 
    end

    if activeName == "title_return" then
        RedPointMgr.AddRdEvent(PageMgr.GetCurPageName(),RedPointType.ReturnAct,{},item) 
    end

    if activeName == "active_name" then
        local red = RedPointMgr.GetActiveState()
        if not red then
            red = PlayerData.isShowPseudoRed
        end
        wolf.UnitUIMgr:GetUINode(item_page, "img_red"):SetVisible(red)
        Image_1:SetLocalScale(0.7)
        Image_1:SetLocalPos(cc.p(size.x / 2 - Image_1:GetSize().x / 2 * 0.7 ,size.y / 2 - Image_1:GetSize().y / 2 * 0.7))
    end
    if activeName == "question_name_text" then
        img_red:Hide()
    end

    if activeName == "title_chongzhi" then
        RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.VipLiBao,{},item)
    end

    if activeName == "seven_sg" then
        RedPointMgr.AddRdEvent(_MainUI.type,RedPointType.JiaNianHua,{},item)
    end

    local vip = ValueModify.GetValue(ValueModify.type.player_vip)

    if activeName == "frist_charge" then
        _MainUI.frist_red = img_red
        if vip > 0 then
            img_red:Show()
        end
    end

    if activeName == "duel_title" then
        Utils.Delay(function ( ... )
            _MainUI.ShowLTIconInfo(item_page,data)
        end,0.5)
        
    end

    if activeName == "cross_duel_title" then
        Utils.Delay(function ( ... )
           _MainUI.ShowCrossLTIconInfo(item_page,data)
        end,0.5)
    end

    if activeName == "title_Kuafuguozhan" then
        Utils.Delay(function ( ... )
           _MainUI.ShowCrossNationTask(item_page,data)
        end,0.5)
    end

    if activeName == "preferential_activity" then
        Utils.Delay(function ( ... )
           _MainUI.ShowXSTHActivity(item_page,data,id)
        end,0.5)
        
    end

    if activeName == "cross_nation_confrontation" then
        Utils.Delay(function ( ... )
           _MainUI.ShowConfrontationEnterIconInfo(item_page,data)
        end,0.5)
    end

    if _MainUI.type == "CrossMgr" then
        item_page:Hide()
    end

    if data and data.update_func then
        data.update_func(item_page)
    end

    if "generals_activity" == activeName then
        _MainUI.has_seek_general = true
    end
    return item_info
end

function _MainUI.AddActivetyRedPointEvent( activeName,item )
    local rd_type = nil
    if activeName == "seven_name_text" then
        rd_type = RedPointType.QiRiHuoDong
    end
    if activeName == "sign_in_sign" then
        rd_type = RedPointType.QianDao
    end

    if activeName == "title_return" then
        rd_type = RedPointType.ReturnAct
    end

    if activeName == "title_chongzhi" then
        rd_type = RedPointType.VipLiBao
    end

    if activeName == "seven_sg" then
        rd_type = RedPointType.JiaNianHua
    end

    if activeName == "active_name" then
        rd_type = RedPointType.HuoDong
    end

    if activeName == "more" then
        rd_type = RedPointType.More
    end

    if rd_type then
        RedPointMgr.AddRdEvent(nil,rd_type,{},item)
    end
end

function _MainUI.GetActivityItem( active_id , name )
    local activity_info = _MainUI.act_config_mgr.GetActInfo( active_id )
    if not activity_info and not name then
        return
    end

    local activeName = name or activity_info.name
    local item = nil
    local active = nil
    for i=1,#_MainUI.actives do
        active = _MainUI.actives[i]
        if active.name == activeName then
            print("GetActivityItem")
            print(activeName)
            Utils.DebugLog("_MainUI","RemoveActivety__Find")
            if active.item then
                item = active.item.node
            end
            break
        end
    end
    return item
end

function _MainUI.RemoveActivety( active_id , name)
    Utils.DebugLog("_MainUI","RemoveActivety")
    local activity_info = _MainUI.act_config_mgr.GetActInfo( active_id )
    if not activity_info then
        return
    end
    Utils.DebugLog("_MainUI","RemoveActivety",activity_info)
    local activeName = activity_info.name

    if name then
        activeName = name
    end

    _MainUI.RemoveActivetyByName(activeName,active_id)
end

function _MainUI.RemoveActivetyByName( activeName,id )
    local active = nil
    local idx = nil
    if activeName == "duel_title" then
        _MainUI.ClearLTTimer()
    end

    if activeName == "cross_duel_title" then
        _MainUI.ClearCrossLTTimer()
    end

    if activeName == "title_Kuafuguozhan" then
        _MainUI.ClearCNKTimer()
    end

    local temp = clone(_MainUI.actives)
    for i=1,#_MainUI.actives do
        active = temp[i]
        if active.name == activeName and (not id or (id and id == active.id ) ) then
            print("RemoveActivety__Find--------------->")
            print(active)
            Utils.DebugLog("_MainUI","RemoveActivety__Find")
            local item = active.item
            idx = item.idx
            _MainUI.eventMgr:RemoveItemIdx(idx)
            table.remove(_MainUI.actives,i)
            Utils.DebugLog("_MainUI",i)
            if _MainUI.last_act_num then
                _MainUI.last_act_num = _MainUI.last_act_num - 1
            end
            print(_MainUI.last_act_num)
            break
        end
    end

    if activeName == "frist_charge" then
        _MainUI.frist_red = nil
    end

    if "generals_activity" == activeName then
        _MainUI.has_seek_general = false
    end

end

function _MainUI.AddAttack( data )
    --acceptKeepAttack
    Utils.DebugLog("_MainUI","AddAttack",data)

    if _MainUI.events[WEvtMgr.TP.LXGC] then
        return
    end

    local ui = wolf.UnitUIMgr:CreateUITemplate("world_evt_item")
    ui:Show()
    local btn_evt = wolf.UnitUIMgr:GetUINode(ui, "btn_evt")
    local is_accecpt = false
    local time = nil
    local start_time = os.clock()

    local function accept( )
        is_accecpt = true
        local function TimeOut( ... )
            -- body
        end
        local recv = function ( evt_data )
            local recv_data = Network.RecvEvt(evt_data)
            -- Utils.DebugLog("PlayerRank",recv_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                PageMgr.CloseView()
            else
                -- Utils.DebugLog("PlayerRank",recv_data.data.msg)
            end
        end
        local ret = Network.Send_A_2("acceptKeepAttack",nil,recv,TimeOut)
        if ret == -1 then
            TimeOut()
        end
    end

    btn_evt:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        
        local datas = clone(data)
        datas.title = string.format(wolf.TranslateMgr:GetInstance():GetText("world_event_begain"),wolf.TranslateMgr:GetInstance():GetText("world_event_attack_name"))
        datas.des = data.description
        datas.leftTime = data.leftTime - (os.clock() - start_time) * 1000
        PageMgr.OpenView("src.app.worldbase.view.WEvtDialog", nil,Common.Pack(1, datas, accept))
    end)

    if PageMgr.IsInWorldMgr() then
        local datas = clone(data)
        datas.title = string.format(wolf.TranslateMgr:GetInstance():GetText("world_event_begain"),wolf.TranslateMgr:GetInstance():GetText("world_event_attack_name"))
        datas.des = data.description
        datas.leftTime = data.leftTime - (os.clock() - start_time) * 1000
        PageMgr.OpenView("src.app.worldbase.view.WEvtDialog", nil,Common.Pack(1, datas, accept))
    end

    local label_sign = wolf.UnitUIMgr:GetUINode(btn_evt, "label_sign")
    label_sign:SetTextStr("world_event_attack_sign")
    -- label_sign:SetTextStr(Utils.GetNumTexts(20))

    local label_des = wolf.UnitUIMgr:GetUINode(btn_evt, "label_des")
    label_des:SetTextStr("world_event_accecpt")

    time = wolf.UnitUIMgr:GetUINode(btn_evt, "time")
    local totalMilsec = 1 * 24 * 3600 * 1000
    time:Show()
    time:SetProgressTime(totalMilsec/1000)
    time:SetMaxNum(totalMilsec)
    time:SetCurNum(data.leftTime, true)
    time:SetCurNum(0, false)
    _MainUI.AddWorldEvents(WEvtMgr.TP.LXGC,ui)
    time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function ( ... )
        _MainUI.RemoveWorldEvents(WEvtMgr.TP.LXGC)
    end)
    if _MainUI.type == "CrossMgr" then
        ui:Hide()
    end
end

function _MainUI.ChangeAttack( data )
    Utils.DebugLog("_MainUI","ChangeAttack",data)
    local page = _MainUI.GetWorldEventNode( WEvtMgr.TP.LXGC )

    --处理退出后再登录icon显示问题
    if not page then
        page = wolf.UnitUIMgr:CreateUITemplate("world_evt_item")
        _MainUI.AddWorldEvents(WEvtMgr.TP.LXGC,page)
    end
    local time = nil
    local btn_evt = wolf.UnitUIMgr:GetUINode(page, "btn_evt")
    local start_time = os.clock()
    btn_evt:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        local datas = clone(data)
        datas.title = "world_event_attack_name"
        datas.des = "world_event_attack_des"
        datas.leftTime = data.leftTime - (os.clock() - start_time) * 1000
        datas.rewards = {{key = "honor",num = data.nextHonor},{key = "time",num = data.nextTimeGain}}
        PageMgr.OpenView("src.app.worldbase.view.WEvtDialog", nil,Common.Pack(2, datas, accept))
    end)

    local num_texts = Utils.GetNumTexts(data.process)

    local label_sign = wolf.UnitUIMgr:GetUINode(btn_evt, "label_sign")
    label_sign:SetTextStr(num_texts)

    local label_des = wolf.UnitUIMgr:GetUINode(btn_evt, "label_des")
    label_des:SetTextStr("world_event_attack_name")

    time = wolf.UnitUIMgr:GetUINode(btn_evt, "time")
    time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    local totalMilsec = 1 * 24 * 3600 * 1000
    time:Show()
    time:SetProgressTime(totalMilsec/1000)
    time:SetMaxNum(totalMilsec)
    time:SetCurNum(data.leftTime, true)
    time:SetCurNum(0, false)
    time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function ( ... )
        _MainUI.RemoveWorldEvents(WEvtMgr.TP.LXGC)
    end)
    if data.process > 0 then
        local datas = {}
        datas.title = string.format(wolf.TranslateMgr:GetInstance():GetText("world_event_attack_process_tip"),data.process)
        datas.name = data.description
        datas.rewards = {{key = "honor",num = data.currHonor},{key = "time",num = data.currTimeGain}}
        WEvtMessageInfo.AddSectionMessage(datas)
    end
    if _MainUI.type == "CapitalMgr" then
        _MainUI.HideWorldEvents()
        MessageInfo.ShowMsgNormal("world_event_attack_process_text")
    elseif _MainUI.type == "CrossMgr" then
        page:Hide()
    end
end

function _MainUI.GetEventMgrState( )
    return _MainUI.eventMgr.state
end

function _MainUI.AddWorldEvents( event_id,ui )
    if _MainUI.events[event_id] then
        event_id = tonumber(event_id) + 1
    end
    
    local show_type = false
    if event_id == WEvtMgr.TP.ZDRW 
        or event_id == WEvtMgr.TP.TJL then
        show_type = true
    end
    _MainUI.events[event_id] = _MainUI.eventMgr:AddItem(ui,_MainUI.WORLDEVENT,show_type)
end

function _MainUI.GetWorldEventNode( event_id )
    local item = _MainUI.events[event_id]
    local page = nil

    if item then 
        page = item.node
    end

    return page
end

function _MainUI.HideWorldEvents( )
    _MainUI.h_events = _MainUI.h_events or {}
    _MainUI.eventMgr:SetVisibleItemsByType(_MainUI.WORLDEVENT,false)

end

function _MainUI.ReShowEvents( )
    _MainUI.eventMgr:SetVisibleItemsByType(_MainUI.WORLDEVENT,true)
end

function _MainUI.HideActivity( )
    _MainUI.eventMgr:SetVisibleItemsByType(_MainUI.ACTEVENT,false)

end

function _MainUI.ReShowActivity( )
    _MainUI.eventMgr:SetVisibleItemsByType(_MainUI.ACTEVENT,true)
end

function _MainUI.RemoveWorldEvents( event_id )
    print("MainUI.RemoveWorldEvents")
    print(event_id)
    local item = _MainUI.events[event_id]
    if item then
        print(item)
        local idx = item.idx
        _MainUI.eventMgr:RemoveItemIdx(idx)
        _MainUI.events[event_id] = nil
    else
        print("_MainUI.RemoveWorldEvents,notyet")
    end
end

function _MainUI.InitValueModify()
    _MainUI.listeners = {}
    _MainUI.AddPlayerInfoListener()
    _MainUI.AddResourcesListener()
    _MainUI.AddHornorListener()
end

function _MainUI.RequestLTInfo(  )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            if data.isOpen then
                local item = _MainUI.GetActivityItem(2048)
                if item then
                    _MainUI.ShowLTIconInfo( item,data )
                else
                    MainUI.AddActivetyQue(2048,data)
                end
                
            else
                _MainUI.ClearLTTimer()
                MainUI.RemoveActivety(2048)
            end
            
        else
            _MainUI.ClearLTTimer()
            MainUI.RemoveActivety(2048)
        end
    end
    local net_params = {}
    Network.Send_A("arenaState",net_params,recv)
end

function _MainUI.ClearLTTimer( )
    if _MainUI.LT_timer then
        _MainUI.LT_timer:TimerOver()
    end
    _MainUI.LT_timer = nil
end

function _MainUI.RequestLTGXInfo()
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            if data.open then
                local item = _MainUI.GetActivityItem(2050)
                if item then
                    _MainUI.ShowLTGHIconInfo( item,data )
                else
                    MainUI.AddActivetyQue(2050,data)
                end
                
            else
                MainUI.RemoveActivety(2050)
            end            
        else
            MainUI.RemoveActivety(2050)
        end
    end
    local net_params = {}
    Network.Send_A("celebration@isPeriod",net_params,recv)
end

function _MainUI.ShowLTIconInfo( item,data )
    if not data.isOpen then
        _MainUI.ClearLTTimer()
        MainUI.RemoveActivety(2048)
        return
    end

    item = item or _MainUI.GetActivityItem(2048)
    if not item then
        return
    end

    _MainUI.ClearLTTimer()
    local label_tip = wolf.UnitUIMgr:GetUINode(item, "label_tip")
    if data.isMatch then
        label_tip:SetTextStr("LT_match")
        Utils.Delay(_MainUI.RequestLTInfo,data.nextMatchLeftTime)
    else
        _MainUI.LT_timer = Utils.SetTextTimerUI( label_tip,data.nextMatchLeftTime,function ( ... )
            _MainUI.ClearLTTimer()
            _MainUI.RequestLTInfo()
        end,{hours = true},"san_slg_common_time")
    end
    if _MainUI.type == "CrossMgr" then
        item:Hide()
    end
end

function _MainUI.ShowLTGHIconInfo( item,data )
    if not data.open then
        MainUI.RemoveActivety(2050)
        return
    end

    item = item or _MainUI.GetActivityItem(2050)
    if not item then
        return
    end

    -- local label_tip = wolf.UnitUIMgr:GetUINode(item, "label_tip")
    -- label_tip:SetTextStr(data.name)
end

function _MainUI.RequestCrossLTInfo(  )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            if data.isOpen then
                local item = _MainUI.GetActivityItem(2049)
                if item then
                    _MainUI.ShowCrossLTIconInfo( item,data )
                else
                    MainUI.AddActivetyQue(2049,data)
                end
                
            else
                _MainUI.ClearCrossLTTimer()
                MainUI.RemoveActivety(2049)
            end
            
        else
            _MainUI.ClearCrossLTTimer()
            MainUI.RemoveActivety(2049)
        end
    end
    local net_params = {}
    Network.Send_A("cross@arenaState",net_params,recv)
end

function _MainUI.ClearCrossLTTimer( )
    if _MainUI.CrossLT_timer then
        _MainUI.CrossLT_timer:TimerOver()
    end
    _MainUI.CrossLT_timer = nil
end

function _MainUI.ShowCrossLTIconInfo( item,data )
    if not data.isOpen then
        _MainUI.ClearCrossLTTimer()
        MainUI.RemoveActivety(2049)
        return
    end

    item = item or _MainUI.GetActivityItem(2049)
    if not item then
        return
    end
    data.nextMatchLeftTime = math.max(0,data.nextMatchLeftTime)
    _MainUI.ClearCrossLTTimer()
    local label_tip = wolf.UnitUIMgr:GetUINode(item, "label_tip")

    if data.isMatch and data.nextMatchLeftTime ~= 0 then
        label_tip:SetTextStr("LT_match")
        Utils.Delay(_MainUI.RequestCrossLTInfo,data.nextMatchLeftTime)
    else
        _MainUI.CrossLT_timer = Utils.SetTextTimerUI( label_tip,data.nextMatchLeftTime,function ( ... )
            _MainUI.ClearCrossLTTimer()
            _MainUI.RequestCrossLTInfo()
        end,{hours = true},"san_slg_common_time")
    end
    if _MainUI.type == "CrossMgr" then
        item:Hide()
    end
end

function _MainUI.ClearCNKTimer( )
    if _MainUI.CNK_timer then
        _MainUI.CNK_timer:TimerOver()
    end
    
    _MainUI.CNK_timer = nil
end

function _MainUI.ShowCrossNationTask( item,data )
    if _MainUI.time_SNT and _MainUI.cross_dataNT then
        local time = os.clock() - _MainUI.time_SNT
        _MainUI.cross_dataNT.cd = _MainUI.cross_dataNT.cd - time * 1000
    end

    data = data or _MainUI.cross_dataNT
    local lv = ValueModify.GetValue(ValueModify.type.player_lv)
    if not data then
        return
    end
    if lv < 25 or not data then
        _MainUI.ClearCNKTimer()
        _MainUI.RemoveActivetyByName("title_Kuafuguozhan")
        return
    end

    item = item or _MainUI.GetActivityItem(nil,"title_Kuafuguozhan")

    if not item then
        _MainUI.AddActivetyByName("title_Kuafuguozhan",function ( ... )
            KFGZEntranceMgr.ShowKFGZView()
        end,data)
        return
    end

    _MainUI.cross_dataNT = data
    _MainUI.time_SNT = os.clock()
    local cd = data.cd

    local statue = data.action
    local statueStr = ""
    local temp = "new_ts4"
    if statue == "init" then
        statueStr = wolf.TranslateMgr:GetInstance():GetText("world_kfgz_enter_time_statue1")
        cd = 0
    elseif statue == "turnStart" then
        statueStr = wolf.TranslateMgr:GetInstance():GetText("world_kfgz_enter_time_statue2")
    elseif statue == "taskStart" then
        temp = "new_ts2"
        statueStr = wolf.TranslateMgr:GetInstance():GetText("world_kfgz_enter_time_statue3")
        cd = 0
    elseif statue == "taskEnd" then
        temp = "new_ts2"
        statueStr = wolf.TranslateMgr:GetInstance():GetText("world_kfgz_enter_time_statue4")
        cd = 0
    end

    _MainUI.ClearCNKTimer()
    local label_tip = wolf.UnitUIMgr:GetUINode(item, "label_tip")
    label_tip:SetTextTemplate(temp)
    if cd == 0 then
        --领奖阶段
        label_tip:SetTextStr(statueStr)
        -- Utils.Delay(_MainUI.RequestLTInfo,cd)
    else
        _MainUI.CNK_timer = Utils.SetTextTimerUI( label_tip,cd,function ( ... )
            _MainUI.ClearCNKTimer()
        end,{hours = true},"san_slg_common_time",nil,"00:00:00")
    end
    if _MainUI.type == "CrossMgr" then
        item:Hide()
    end
end

function _MainUI.ShowXSTHActivity( item,data,act_id )
    if not data then
        _MainUI.ClearXSTHTimer(act_id)
        _MainUI.RemoveActivety(act_id)
        return
    end
    _MainUI.XSTHSTime = _MainUI.XSTHSTime or {}
    _MainUI.XSTHdatas = _MainUI.XSTHdatas or {}

    if _MainUI.XSTHSTime[act_id] and _MainUI.XSTHdatas[act_id] then
        local time = os.clock() - _MainUI.XSTHSTime[act_id]
        _MainUI.XSTHdatas[act_id].leftMilsec = _MainUI.XSTHdatas[act_id].leftMilsec - time * 1000
    end
    data = data or _MainUI.XSTHdatas[act_id] 

    item = item or _MainUI.GetActivityItem(act_id)

    if not item then
        _MainUI.AddActivetyQue(act_id,data)
        return
    end

    local cd = data.leftMilsec

    local statue = data.action
    local temp = "new_ts4"

    _MainUI.ClearCNKTimer()
    local label_tip = wolf.UnitUIMgr:GetUINode(item, "label_tip")
    label_tip:SetTextTemplate(temp)

    _MainUI.XSTHTimers = _MainUI.XSTHTimers or {}
    _MainUI.CNK_timer = Utils.SetTextTimerUI( label_tip,cd,function ( ... )
            _MainUI.ClearXSTHTimer()
        end,{hours = true},"san_slg_common_time",nil,"00:00:00")
end

function _MainUI.ClearXSTHTimer( act_id )
    if not _MainUI.XSTHTimers or ( act_id and not _MainUI.XSTHTimers[act_id] ) then
        return
    end

    if act_id then
        _MainUI.XSTHTimers[act_id]:TimerOver()
        _MainUI.XSTHTimers[act_id] = nil
    else
        for k,v in pairs(_MainUI.XSTHTimers) do
            v:TimerOver()
            _MainUI.XSTHTimers[k] = nil
        end
    end

end


--------------------------1v1------------------------
function _MainUI.RequestConfrontationEnter(  )
    if not VersionMgr.IsEnable(VersionMgr.FuncEnum.CFT) or not ProductLine.UseMainland then
        return
    end

    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            local sign = _MainUI.act_config_mgr.STAICSIGNS.CONFRONTATION
            if data.state > 0 then
                local item = _MainUI.GetActivityItem(sign)
                if item then
                    _MainUI.ShowConfrontationEnterIconInfo( item,data )
                else
                    MainUI.AddActivetyQue(sign,data)
                end
                
            else
                _MainUI.ClearConfrontationEnterTimer()
                MainUI.RemoveActivety(sign)
            end
            
        else
            _MainUI.ClearConfrontationEnterTimer()
            MainUI.RemoveActivety(sign)
        end
    end
    local net_params = {}
    Network.Send_A("ovo@getOvoState",net_params,recv)
end

function _MainUI.ClearConfrontationEnterTimer( )
    if _MainUI.CE_timer then
        _MainUI.CE_timer:TimerOver()
    end
    _MainUI.CE_timer = nil
end
function _MainUI.ShowConfrontationEnterIconInfo( item,data )

    print("MainUI.ShowConfrontationEnterIconInfo")


    local sign = _MainUI.act_config_mgr.STAICSIGNS.CONFRONTATION
    local function ReLoad(  )
        _MainUI.CE_timer = nil
        _MainUI.RequestConfrontationEnter()
    end
    if data.state < 1 then
        _MainUI.ClearConfrontationEnterTimer()
        MainUI.RemoveActivety(sign)
        Utils.Delay(ReLoad,data.stateEndTime)
        return
    end

    item = item or _MainUI.GetActivityItem(sign)
    if not item then
        return
    end

    _MainUI.ClearConfrontationEnterTimer()
    
    local label_tip = wolf.UnitUIMgr:GetUINode(item, "label_tip")
    label_tip:SetTextTemplate("new_ts2")
    local time_str = Utils.GetString("cross_nation_confrontation_state"..data.state).. "("..Utils.GetString("san_slg_common_time")..")"
    _MainUI.CE_timer = Utils.SetTextTimerUI( label_tip,data.stateEndTime,function ( ... )
         _MainUI.ClearConfrontationEnterTimer()
         _MainUI.RequestConfrontationEnter()
        end,{hours = true},time_str,true)

    -- if data.turnInfo then
    --     -- _MainUI.CE_timer = Utils.Delay(ReLoad,data.turnInfo.turnEndTime)
    -- elseif data.stateEndTime ~= 0 then
    --     -- _MainUI.CE_timer = Utils.Delay(ReLoad,data.stateEndTime)
    -- end

    -- Utils.Delay(ReLoad,data.stateEndTime)
    if _MainUI.type == "CrossMgr" then
        item:Hide()
    end
end

function _MainUI.FreeValueModify()

    if not _MainUI.listeners then
        return
    end

    _MainUI.RemovePlayerInfoListener()
    _MainUI.RemoveResourcesListener()
    _MainUI.RemoveHornorListener()
    _MainUI.listeners = {}
end

function _MainUI.InitMissionMgr()
    if "CrossMgr" == _MainUI.type then
        return
    end
    MissionMgr.Start()
end

function _MainUI.SwitchMissionUI()
    --控制左边的任务栏和功勋任务显示与否
    if true == WNTaskMgr.is_carring then
        -- wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_gongxun/gongxun_root"):Show()
        -- wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_national_task/task_root"):Show()
        --背景音乐
        if _MainUI.WORLD == _MainUI.type then
            AudioMgr.PlayMusic(AudioMgr.MusicType.CountryWar)
        end
    else
        --背景音乐
        if _MainUI.WORLD == _MainUI.type then
            AudioMgr.PlayMusic(AudioMgr.MusicType.WorldBg)
        end
    end
end


function _MainUI.RemoveToken(_id)
end

--主界面显示(默认排除小地图)
function _MainUI.SetVisible(visible)
    print("Menu.SetVisible visible:"..tostring(visible))
    local target = 0
    local fade_type = 1
    local func = function ( node )
        node:Show()
    end

    if not visible then
        target = 300
        func = function ( node )
            node:Hide()
        end
        fade_type = 0
    end

    local duration = 0.25
    local Layout_top = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel")
    Layout_top:RemoveAllAction()
    Layout_top:Show()
    _MainUI.Fade(Layout_top,fade_type,duration,function ( ... )
        func(Layout_top)
    end)
    -- _MainUI.MoveTo(Layout_top,cc.p(_MainUI.top_pos.x,_MainUI.top_pos.y + target),duration,function ( ... )
    --     func(Layout_top)
    -- end)

    local Layout_left = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel")
    Layout_left:RemoveAllAction()
    Layout_left:Show()
    _MainUI.Fade(Layout_left,fade_type,duration,function ( ... )
        func(Layout_left)
    end)

    local Layout_left_btn = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left_btn/panel")
    Layout_left_btn:RemoveAllAction()
    Layout_left_btn:Show()
    _MainUI.Fade(Layout_left_btn,fade_type,duration,function ( ... )
        func(Layout_left_btn)
    end)
    -- _MainUI.MoveTo(Layout_left,cc.p(_MainUI.left_pos.x-target,_MainUI.left_pos.y),duration,function ( ... )
    --     func(Layout_left)
    -- end)

    local Layout_right = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_right/panel")
    Layout_right:RemoveAllAction()
    Layout_right:Show()
    -- _MainUI.MoveTo(Layout_right,cc.p(_MainUI.right_pos.x + target,_MainUI.right_pos.y),duration,function ( ... )
    --     func(Layout_right)
    -- end)
    _MainUI.Fade(Layout_right,fade_type,duration,function ( ... )
        func(Layout_right)
    end)

    local Layout_top_left = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel")
    Layout_top_left:RemoveAllAction()
    Layout_top_left:Show()
    -- _MainUI.MoveTo(Layout_top_left,cc.p(_MainUI.top_left_pos.x - target / 2,_MainUI.top_left_pos.y + target / 2),duration,function ( ... )
    --     func(Layout_top_left)
    -- end)
    _MainUI.Fade(Layout_top_left,fade_type,duration,function ( ... )
        func(Layout_top_left)
    end)

    local Layout_bottom_left = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel")
    Layout_bottom_left:RemoveAllAction()
    Layout_bottom_left:Show()
    -- _MainUI.MoveTo(Layout_bottom_left,cc.p(_MainUI.bottom_left_pos.x - target,_MainUI.bottom_left_pos.y - target),duration,function ( ... )
    --     func(Layout_bottom_left)
    -- end)
    _MainUI.Fade(Layout_bottom_left,fade_type,duration,function ( ... )
        func(Layout_bottom_left)
    end)

    local Layout_bottom_right = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel")
    Layout_bottom_right:RemoveAllAction()
    Layout_bottom_right:Show()
    -- _MainUI.MoveTo(Layout_bottom_right,cc.p(_MainUI.bottom_right_pos.x + target,_MainUI.bottom_right_pos.y - target),duration,function ( ... )
    --     func(Layout_bottom_right)
    -- end)
    _MainUI.Fade(Layout_bottom_right,fade_type,duration,function ( ... )
        func(Layout_bottom_right)
    end)

    local chatUI = ChatWidgetMini.panel_chat_widget_mini
    chatUI:RemoveAllAction()
    chatUI:Show()
    -- _MainUI.MoveTo(chatUI,cc.p(_MainUI.chat_pos.x - target,_MainUI.chat_pos.y - target),duration,function ( ... )
    --     func(chatUI)
    -- end)
    _MainUI.Fade(chatUI,fade_type,duration,function ( ... )
        func(chatUI)
    end)

    if WFuncMgr.GXTip then
        local o_pos = WFuncMgr.GXTip.o_pos
        local node = WFuncMgr.GXTip.root
        if not o_pos then
            WFuncMgr.GXTip.o_pos = node:GetLocalPos()
            o_pos = WFuncMgr.GXTip.o_pos
        end
        node:RemoveAllAction()
        node:Show()
        -- _MainUI.MoveTo(node,cc.p(o_pos.x - target,o_pos.y),duration,function ( ... )
        --     func(node)
        -- end)
        _MainUI.Fade(node,fade_type,duration,function ( ... )
            func(node)
        end)
    end

    if _MainUI.guide_hornor_ui then
        local o_pos = _MainUI.guide_hornor_ui.o_pos
        local node = _MainUI.guide_hornor_ui.root
        if not o_pos then
            _MainUI.guide_hornor_ui.o_pos = node:GetLocalPos()
            o_pos = _MainUI.guide_hornor_ui.o_pos
        end
        node:RemoveAllAction()
        node:Show()
        -- _MainUI.MoveTo(node,cc.p(o_pos.x - target,o_pos.y),duration,function ( ... )
        --     func(node)
        -- end)
        _MainUI.Fade(node,fade_type,duration,function ( ... )
            func(node)
        end)
    end

end

function _MainUI.SetScrollVisible( visible,scale )
    scale = scale or cc.p(1,1)
    _MainUI.scroll_bg:SetLocalScale(scale)
    if visible then
        _MainUI.scroll_bg:Show()
    else
        _MainUI.scroll_bg:Hide()
    end
end

function _MainUI.ResetChatUI( )
    local chatUI = ChatWidgetMini.panel_chat_widget_mini
    chatUI:RemoveAllAction()
    chatUI:SetLocalPos(_MainUI.chat_pos)
    chatUI:SetLocalAlpha(255)
    chatUI:Show()
end

--搜索敌城状态重置
function _MainUI.ResetSearchEnemyState()
    _MainUI.isfinish = false
end

function _MainUI.IsVisible( )
    return wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel"):IsVisible()
end

function _MainUI.SetUIVisible( visible )
    if visible then
        _MainUI.ui:Show()
    else
        _MainUI.ui:Hide()
    end
end


--聊天UI显示状态
function _MainUI.SetChatUIVisible(visible)
    ChatWidgetMini.layout:SetVisible(visible)
    ChatWidget.layout:SetVisible(visible)
    ChatWidget.layout_emotion:SetVisible(visible)
end

function _MainUI.AddChatUI()
    ChatMgr.AddToView(_MainUI.ui, 0, ChatMode.NORMAL,200)
end



--世界和主城的UI显示状态
function _MainUI.SetWLdUIVisible(visible)
    -- local ltlist = {"Layout_btn","Layout_scene","Layout_role","Layout_coin","Layout_gongxun","Layout_mission","Layout_active/Panel_active/page"}
    -- for k,v in pairs(ltlist) do
    --      wolf.UnitUIMgr:GetUINode(_MainUI.ui, v):SetVisible(visible)
    -- end
    -- _MainUI.SetChatUIVisible(visible)
end

function _MainUI.DelayCal( cal, time, node, loop )
    node = node or wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout/img_delay_cal")
    local delay = wolf.DoDelayTime:Create(time)
    local calfuc = wolf.DoCallFunc:Create(function (  )
        cal()
    end)
    local actions = {delay,calfuc}
    local action = wolf.DoSequence:Create(unpack(actions))
    if loop then
        action = wolf.DoRepeatForever:Create(action)
    end
    node:RunAction(action)
end

function _MainUI.ClearDelayCal( )
    if _MainUI.ui ~= nil then
        local node = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout/img_delay_cal")
        node:RemoveAllAction()
    end
end

--获取季节的按钮
function _MainUI.SetSeasonIcon(seasontype)
    local btseason = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/btnseason")
    local ivseason = wolf.UnitUIMgr:GetUINode(btseason, "ivseason")
    ivseason:SetImageInfo("jijie_btn_icon"..seasontype)

    if seasontype == WTag.SEASON_SPRING then
        ivseason:SetLocalPos(cc.p(6,8))
    else
        ivseason:SetLocalPos(cc.p(4,6))
    end
    btseason:SetVisible(WJjbhMgr.IsEnable() and seasontype ~= WTag.SEASON_NONE)
end

function _MainUI.SetSeasonVisible(visible)
   wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/btnseason"):SetVisible(WJjbhMgr.IsEnable() and visible and WJjbhMgr.IsHaveReason())
end

function _MainUI.GetKeyByTypeAndId( type,id )
    local key = nil
    if type == 11 then
        key = "honor"
    elseif type == 1 then
        key = "diamond"
    elseif type == 2 then
        key = "gold"
    elseif type == 15 then
        key = "exp"
    end
    return key
end

function _MainUI.ShowGuideTips( tips,key )
    if _MainUI.is_touch then
        return 
    end

    _MainUI.RefreshHonorMission()
    local panel_player = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player")
    local ui = {}
    ui.root,ui.texts = MessageInfo.ShowMsgBlueImage( tips )
    local pos = panel_player:GetWorldPos()
    pos.x = pos.x + panel_player:GetSize().x * panel_player:GetWorldScale().x - 50
    local _pos,size = _MainUI.GetHomeWPos(key)
    pos.y = _pos.y - ui.root:GetAABBRect().h / 2
    Utils.DebugLog("_MainUI","ShowGuideTips",_pos,size)
    pos = ui.root:GetParent():PosWorld2Local(pos)
    ui.root:SetLocalPos(pos)

    --动画
    local offset = 10
    local move = wolf.DoMoveTo:Create(0.8, cc.p(pos.x - 10,pos.y))
    local reverse = wolf.DoMoveTo:Create(0.8,pos)
    local seq = wolf.DoSequence:Create(move,reverse)
    local action = wolf.DoRepeatForever:Create(seq)
    ui.root:RunAction(action)

    return ui
end

function _MainUI.HideGuideTips( ui )
    if ui then
        ui.root:LeaveParent()
        ui.root:UnActive()
        ui = nil
    end
end

function _MainUI.FlyHomeByKey( target,key,calback )
    if not target or not key then
        return 
    end
    local parent = target:GetParent()

    local pos = _MainUI.GetHomeWPos(key)
    local size = target:GetSize()
    local scale = target:GetWorldScale()
    size.x = size.x * scale.x
    size.y = size.y * scale.y
    pos.x = pos.x - size.x / 2
    pos.y = pos.y - size.y / 2

    pos = parent:PosWorld2Local(pos)
    -- target:SetLocalPos(pos)
    _MainUI.MoveTo(target,pos,0.7,calback)
end

function _MainUI.GetHomeWPos( key )
    local wPos = cc.p(0,0)
    local size = cc.p(0,0)
    if not key then
        return wPos,size
    end

    local node = nil

    if key == "exp" then
        node = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player/btn")
        wPos = node:GetWorldPos()
        size = node:GetSize()
        local scale = node:GetWorldScale()
        size.x = size.x * scale.x
        size.y = size.y * scale.y
        wPos.x = wPos.x + size.x / 2
        wPos.y = wPos.y + size.y / 2
    elseif key == "food" then
        node = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/food/num")
        wPos = node:GetWorldPos()
        size = node:GetSize()
        local scale = node:GetWorldScale()
        size.x = size.x * scale.x
        size.y = size.y * scale.y
        wPos.x = wPos.x + size.x / 2
        wPos.y = wPos.y + size.y / 2
    elseif key == "gold" then
        node = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/gold/num")
        wPos = node:GetWorldPos()
        size = node:GetSize()
        local scale = node:GetWorldScale()
        size.x = size.x * scale.x
        size.y = size.y * scale.y
        wPos.x = wPos.x + size.x / 2
        wPos.y = wPos.y + size.y / 2
    elseif key == "diamond" then
        node = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/diamond/num")
        wPos = node:GetWorldPos()
        size = node:GetSize()
        local scale = node:GetWorldScale()
        size.x = size.x * scale.x
        size.y = size.y * scale.y
        wPos.x = wPos.x + size.x / 2
        wPos.y = wPos.y + size.y / 2
    elseif key == "honor" then
        node = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/pro_honor")
        wPos = node:GetWorldPos()
        size = node:GetSize()
        local scale = node:GetWorldScale()
        size.x = size.x * scale.x
        size.y = size.y * scale.y
        wPos.x = wPos.x + size.x
        wPos.y = wPos.y + size.y / 2
    elseif key == "honor_box" then
        node = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_feat_task/img_label_bg2")
        wPos = node:GetWorldPos()
        size = node:GetSize()
        local scale = node:GetWorldScale()
        size.x = size.x * scale.x
        size.y = size.y * scale.y
        wPos.x = wPos.x + size.x
        wPos.y = wPos.y + size.y / 2
    elseif _MainUI.featTaskUIs[key] then
        node = _MainUI.featTaskUIs[key]
        wPos = node:GetWorldPos()
        size = node:GetSize()
        local scale = node:GetWorldScale()
        size.x = size.x * scale.x
        size.y = size.y * scale.y
        wPos.x = wPos.x + size.x / 2
        wPos.y = wPos.y + size.y / 2
    end

    return wPos,size
end

function _MainUI.ShowNationTasks( not_change_rank )
    
    if not UnLockMgr.GetUnLockState(UnLock.GJRW) then
        return
    end

    FeatMgr.SetAuto(false)
    FeatMgr.LockAuto()
    

    _MainUI.SetCounsellorVisible(PlayerData.isCounsellor)
    local layout =  wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel")
    local nation_task = wolf.UnitUIMgr:GetUINode(layout, "nation_task")
    nation_task:Show()
    _MainUI.ClearHornorAction()
    wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Hide()
    MissionMgr.HideMissionBar()
    local panel_kiil_rank = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_kiil_rank")
    if not panel_kiil_rank:IsVisible() or "CrossMgr" == _MainUI.type then
        _MainUI.ChangeKillRank()
    end
end

function _MainUI.HideNationTasks( not_show )
    Utils.DebugLog("WNTaskMgr","HideNationTasks")
    _MainUI.SetCounsellorVisible(false)
    local layout =  wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel")
    local nation_task = wolf.UnitUIMgr:GetUINode(layout, "nation_task")
    nation_task:Hide()

    if "CrossMgr" == _MainUI.type then
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Hide()
        _MainUI.is_hide_mission = true
        return
    end
    _MainUI.is_hide_mission = false
    if _MainUI.CAPITAL ~= _MainUI.type and UnLockMgr.GetUnLockState(UnLock.GXB) then
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Show()
    else
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat"):Hide()
    end
    --国战结束
    _MainUI.HideKillRank()
    if not not_show then
        MissionMgr.ShowMissionBar()
    end
    WNTaskMgr.is_carring = false
    FeatMgr.SetAutoAll()
    FeatMgr.UnlockAuto()
    FeatMgr.SetAuto(true)
    _MainUI.RequestWorldTask()
end

function _MainUI.DelayChangeKillRank( data )
    Utils.Delay(function ( ... )
        _MainUI.ChangeKillRank( data )
    end,0.5)
end

function _MainUI.ChangeKillRank( data )
    local panel_kiil_rank = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_kiil_rank")
    if not UnLockMgr.GetUnLockState(UnLock.GJRW) or not FeatMgr.isLock then
        return
    end

    data = data or {}
    local rank = data.rank or 0
    local rank_str = tostring(rank)
    local title = data.title or ""
    local kill = data.killNum or 0
    if rank == 0 then
        rank_str = "feat_no_rank"
    end
    local panel_kiil_rank = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_kiil_rank")
    local panel_rank = wolf.UnitUIMgr:GetUINode(panel_kiil_rank, "panel_rank")
    local label_rank = wolf.UnitUIMgr:GetUINode(panel_rank, "label_rank")
    rank_str = Utils.GenerateHtmlStr({Utils.GetString(rank_str),"new_common",24})
    rank_str = Utils.GetStrToolInstance().richTextAdapter(rank_str,label_rank:GetSize(),cc.p(0,2))
    label_rank:SetTextStr(rank_str)

    local label_name = wolf.UnitUIMgr:GetUINode(panel_rank, "label_name")
    label_name:SetTextStr(title)

    local label_kill = wolf.UnitUIMgr:GetUINode(panel_rank, "label_kill")
    label_kill:SetTextStr(Utils.GetValueStr(kill))

    local btn_feat = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_kiil_rank/panel_feat/img_bg/btn_feat")
    btn_feat:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        FeatMgr.GotoMainPanel()
    end)
    panel_kiil_rank:Show()

    local btn_rank = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_kiil_rank/panel_rank/btn_rank")
    btn_rank:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if WGroupMgr.IsInCrs() then
            PageMgr.OpenMgr("KfgzTaskMgr",Common.Pack(KfgzTaskMgr.SHOW_TAB.RankReward))
        elseif WGroupMgr.IsInEpt() then
            PageMgr.OpenMgr("KfyzTaskMgr",Common.Pack(KfyzTaskMgr.TAB_IDX.RANK))
        else
            PageMgr.OpenMgr("NationTaskMgr",Common.Pack(NationTaskMgr.SHOW_TAB.RankReward))
        end
    end)

    local panel_feat = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_kiil_rank/panel_feat")
    panel_rank:SetLocalPos(cc.p(40,panel_rank:GetLocalPos().y))
    panel_feat:Show()
    if "CrossMgr" == _MainUI.type then
        panel_rank:SetLocalPos(cc.p(0,panel_rank:GetLocalPos().y))
        panel_feat:Hide()
    end
    
end

function _MainUI.HideKillRank( )
    local panel_kiil_rank = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_kiil_rank")
    panel_kiil_rank:Hide()
end

--主UI是否显示
function _MainUI.IsVisible()
    local panel = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_right/panel")
    return panel:IsVisible()
end

function _MainUI.IsLive()
    return _MainUI.live
end

function _MainUI.AddCounsellorMessage( message )

    if not NationMgr.IsCounsellorEnable() then
        return
    end

    local message_ui = wolf.UnitUIMgr:CreateUITemplate("world_city_haoling")
    local size  = message_ui:GetSize()
    message_ui:SetLocalPos(cc.p(-size.x / 2,-400 - size.y / 2))
    local rt = wolf.UnitUIMgr:GetUINode(message_ui, "rt")
    local text = Utils.GenerateHtmlStr({Utils.GetString("world_jnhl_5"),"new_white2",24},{message,"new_red2",24})
    rt:SetTextStr(text)
    MessageInfo.message_info_blue_image_layout:AddChild(message_ui)
    MessageInfo.SetMsgBlueImageVisible(true)

    message_ui:SetLocalAlpha(0)

    local time_fade_in = 0.3
    local time_show = 10.0
    local time_fade_out = 0.4

    local actions = {}
    local offset = message_ui:GetSize().y * 7
    local fade_in = wolf.DoFadeIn:Create(time_fade_in)
    local move = wolf.DoMoveBy:Create(time_fade_in, cc.p(0, offset))
    local spawn = wolf.DoSpawn:Create(fade_in, move)
    local delay = wolf.DoDelayTime:Create(time_show)
    local fade_out = wolf.DoFadeOut:Create(time_fade_out)
    local _move = wolf.DoMoveBy:Create(time_fade_out, cc.p(0,offset))
    local _spawn = wolf.DoSpawn:Create(fade_out, _move)
    local calfuc = wolf.DoCallFunc:Create(function ( ... )
        message_ui:LeaveParent()
        message_ui:UnActive()
    end)
    actions[#actions + 1] = spawn
    actions[#actions + 1] = delay
    actions[#actions + 1] = _spawn
    actions[#actions + 1] = calfuc
    local action = wolf.DoSequence:Create(unpack(actions))
    message_ui:RunAction(action)
end

--解锁推送更新
function _MainUI.UnlockPush()

    if "CapitalMgr" ~= _MainUI.type and not WNTaskMgr.is_carring then
        local featview = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat")
        featview:SetVisible(UnLockMgr.GetUnLockState(UnLock.GXB))
    end
    

    --解锁搜索敌城
    if "CapitalMgr" == _MainUI.type  or "CFTMgr" == _MainUI.type then
        _MainUI.btn_search:Hide()
        return
    end

    _MainUI.btn_search:SetVisible(UnLockMgr.GetUnLockState(UnLock.CONVENE))
end

--小地图隐藏
function _MainUI.SetTopRightVisible(visible)
    wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel"):SetVisible(visible)
end

function _MainUI.Show(anim)
    _MainUI.ui:RemoveAllAction()
    _MainUI.ui:Show()
    if anim then
        _MainUI.ui:SetLocalAlpha(0)
        local fadeIn = wolf.DoFadeIn:Create(0.3)
        _MainUI.ui:RunAction(fadeIn)
    end
end

function _MainUI.Hide(anim)
    _MainUI.ui:RemoveAllAction()
    if anim then
        local fadeOut = wolf.DoFadeOut:Create(0.3)
        fadeOut:AddEventLua(Evt.Evt_Core_DoAction_Over, function() _MainUI.ui:Hide() end)
        _MainUI.ui:RunAction(fadeOut)
    else
        _MainUI.ui:Hide()
    end
end

function _MainUI.MoveTo(node,targetPos,duration,callback,scale)
    local ui_scale = node:GetLocalScale()
    scale = scale or ui_scale.x
    -- Utils.DebugLog("_MainUI","_MainUI.MoveTo(node,targetPos,duration,callback)")
    local moveAction = wolf.DoMoveTo:Create(duration, targetPos)
    local scaleAction = wolf.DoScaleTo:Create(duration, scale)
    local easeMoveAction = wolf.DoEaseInOut:Create(moveAction, 2)
    local easeScaleAction = wolf.DoEaseInOut:Create(scaleAction, 2)
    local actionRoot = wolf.DoSpawn:Create(easeMoveAction, easeScaleAction)
    actionRoot:AddEventLua(Evt.Evt_Core_DoAction_Over, callback)
    node:RunAction(actionRoot)
end

function _MainUI.Fade( node,type,duration,callback )
    -- Utils.DebugLog("_MainUI","_MainUI.MoveTo(node,targetPos,duration,callback)")

    local fadeAction = nil
    if type == 1 then
        fadeAction = wolf.DoFadeIn:Create(duration)
    else
        fadeAction = wolf.DoFadeOut:Create(duration)
    end
    local easeMoveAction = wolf.DoEaseInOut:Create(fadeAction, 2)
    local actionRoot = easeMoveAction
    actionRoot:AddEventLua(Evt.Evt_Core_DoAction_Over, callback)
    node:RunAction(actionRoot)
end

function _MainUI.ShowFlyEffects( target,offset,pos )
    -- target:RemoveAllAction()
    target:RemoveAllAction()
    target:SetLocalPos(pos)

    local up = wolf.DoMoveTo:Create(0.6,cc.p(pos.x ,pos.y + offset))
    local center_1 = wolf.DoMoveTo:Create(0.6,pos)
    local down = wolf.DoMoveTo:Create(0.6,cc.p(pos.x ,pos.y - offset))
    local center_2 = wolf.DoMoveTo:Create(0.6,pos)
    local sq = wolf.DoSequence:Create(up,center_1,down,center_2)
    local action = wolf.DoRepeatForever:Create(sq)
    target:RunAction(action)
end

function _MainUI.LayoutResPanel( res_ui_arr )
    local start_pos = 0
    local ui = nil
    local interval = 10
    for i=1,#res_ui_arr do
        ui = res_ui_arr[i]
        ui:SetLocalPos(cc.p(start_pos,ui:GetLocalPos().y))
        start_pos = start_pos + ui:GetSize().x + interval
    end
end

--[[
    世界
    09:38 [lua] --   Recv(User)  
+state [1]
+data+isOpen [true]
     +worldAreaId [333]
     +leftTime [106]
     +playerRewardCount [0]  
]]
function _MainUI.RequestWorldTask( )
        
    if _MainUI.type ~= MainUI.WORLD then
        return
    end

    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            MainUI.ShowWorldTask( data )
        else
            MainUI.HideWorldTask()
        end
    end

    local net_params = {}
    Network.Send_A("world@getWorldTask",net_params,recv)
end

function _MainUI.ShowWorldTask( data )

   if not data.isOpen then
        _MainUI.HideWorldTask()
        return
   end

   local cid = data.worldAreaId
   local c_name = WCityMgr.GetCityName(cid)

   local time = data.leftTime * 1000
   local time_out = time <= 0

   local playerRewardCount = data.playerRewardCount
   local playerRewardMax = data.playerRewardMaxCount
   local panel_world_task = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_world_task")
   local label_time = wolf.UnitUIMgr:GetUINode(panel_world_task, "label_time")

   local panel_tip = wolf.UnitUIMgr:GetUINode(panel_world_task, "panel_tip")
   local close = wolf.UnitUIMgr:GetUINode(panel_tip, "close")
   close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        panel_tip:Hide()
   end)
   
   if _MainUI.timer then
        _MainUI.timer:TimerOver()
        _MainUI.timer = nil
   end
   local calback = function ( ... )
        if _MainUI.timer then
            _MainUI.timer:TimerOver()
            _MainUI.timer = nil
        end
        time_out = true
   end
   _MainUI.timer = Utils.SetTextTimerUI( label_time,time,calback,{},"worldTask_time" , nil ,"worldTask_timeOut")
   local rich_task_name = wolf.UnitUIMgr:GetUINode(panel_world_task, "rich_task_name")
   if cid == 0 then
        rich_task_name:SetTextStr(Utils.GenerateHtmlStr({"worldTask_next_attack", "new_zhanli2", 20}))
   else
        rich_task_name:SetTextStr(Utils.GenerateHtmlStr({"worldTask_attack", "new_zhanli2", 20},{c_name, "new_green", 20}))
   end
   
   local label_pro = wolf.UnitUIMgr:GetUINode(panel_world_task, "label_pro")
   label_pro:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("worldTask_pro"),playerRewardCount,playerRewardMax))
   local panel_tip = wolf.UnitUIMgr:GetUINode(panel_world_task, "panel_tip")
   local btn_help = wolf.UnitUIMgr:GetUINode(panel_world_task, "btn_help")
   btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
       panel_tip:Show()
   end)

   local btn_location = wolf.UnitUIMgr:GetUINode(panel_world_task, "btn_location")
   btn_location:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if cid == 0 or time_out then
            MessageInfo.ShowMsgError("worldTask_wait_tip")
            return
        end
       WViewMgr.MoveTo(WRoadMgr.GetCityPos(cid), true)
   end)

   local panel_feat_task = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_feat_task")
   panel_feat_task:Hide()
   panel_world_task:Show()
   -- if not WNTaskMgr.is_carring then
   --      panel_feat_task
   -- else
        
   -- end
end

function _MainUI.HideWorldTask(  )
    local panel_world_task = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_world_task")
    panel_world_task:Hide()
    local panel_feat_task = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_feat_task")
    if not WNTaskMgr.is_carring then
        panel_feat_task:Show()
    else
        panel_feat_task:Hide()
    end
    MissionMgr.ShowMissionBar()
end

function _MainUI.RequestWorldBoss(  )
    if _MainUI.type ~= MainUI.WORLD then
        return
    end
    if PlayerData.player_lv < 25 then
        return
    end

    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            MainUI.ShowWorldBossEnter( data )
        else
            MainUI.HideWorldBossEnter()
        end
    end

    local net_params = {}
    Network.Send_B_2("boss@bossInfo",net_params,recv)
end

function _MainUI.ShowWorldBossEnter( data )
    if not data.hasBoss then
        _MainUI.HideWorldBossEnter()
        return
    end
    _MainUI.HideWorldBossEnter()
    local item = _MainUI.GetWorldEventNode(WEvtMgr.TP.SJBS)
    if not item then
        item = wolf.UnitUIMgr:CreateUITemplate("item_active")
        _MainUI.AddWorldEvents(WEvtMgr.TP.SJBS,item)
    end
    _MainUI.ClearBossTimer()
    local label_tip = wolf.UnitUIMgr:GetUINode(item, "label_tip")
    MissionMgr.ClearTopTask()
    MissionBar.AddUpdateCommand()
    local img_red = wolf.UnitUIMgr:GetUINode(item, "img_red")
    img_red:Hide()
    _MainUI.boss_name =  " "
    if data.state == 0 then
        --手动添加城池事件
        local event_data = {}
        event_data.areaId = data.areaId
        event_data.id = 102491
        event_data.type = WTag.SJBS_EVT
        event_data.num = 1
        event_data.leftMillis = data.leftTime
        event_data.pic = data.bossIcon
        event_data.visible = true
        WEvtMgr.PushEvents(event_data)

        --手动添加任务....
        local mission_data = clone(event_data)
        mission_data.taskId = 102491
        mission_data.taskVid = 102491
        mission_data.completed = false
        mission_data.requestList = {{["currVal"] = 0, ["needVal"] = 1}}
        mission_data.leftMilsec = event_data.leftMillis
        mission_data.name       = data.bossName
        mission_data.totalMilsec = 2 * 3600 * 1000
        mission_data.is_world_boss = true
        MissionMgr.AddTopTask(mission_data)
        MissionBar.AddUpdateCommand()
        -- _MainUI.boss_timer = Utils.SetTextTimerUI( label_tip,data.leftTime,function ( ... )
        --     _MainUI.ClearBossTimer()
        --     _MainUI.RequestWorldBoss()
        -- end,{hours = true},data.bossName..Utils.GetString("worldBossRank_time"))
        _MainUI.boss_name = data.bossName
        _MainUI.boss_areaId = data.areaId
    else
        WEvtMgr.Remove(102491)
        label_tip:SetTextStr("tech_show_tech_lock")
        _MainUI.boss_areaId = -1
    end

    local btn   = wolf.UnitUIMgr:GetUINode(item,"item/btn_active")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenMgr("WorldBossInfoMgr")
    end)
    local label = wolf.UnitUIMgr:GetUINode(btn, "label")
    label:SetTextStr(data.bossName)
    label:SetLocalPos(cc.p(-28,-25))
    local icon  = wolf.UnitUIMgr:GetUINode(btn, "Image_1")
    icon:SetImageInfo(data.rewardIcon)
end

function _MainUI.HideWorldBossEnter( )
    _MainUI.boss_areaId = -1
    WEvtMgr.Remove(102491)--删除对应的城池事件
    _MainUI.RemoveWorldEvents(WEvtMgr.TP.SJBS)
end

function _MainUI.ClearBossTimer( )
    if _MainUI.boss_timer then
        _MainUI.boss_timer:TimerOver()
    end
    _MainUI.boss_timer = nil
end

function _MainUI.GetBossArear(  )
    return _MainUI.boss_areaId
end

function _MainUI.GetBossName(  )
    return _MainUI.boss_name
end

function _MainUI.SetLevelBtnPos( btn_count )
    local btn_level = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/btn_level")
    if not btn_level.o_pos then
        return
    end
    local o_pos = btn_level.o_pos
    if btn_count > 3 then
        btn_level:SetLocalPos(cc.p(o_pos.x + 100 , o_pos.y))
    else
        btn_level:SetLocalPos(o_pos)
    end

end


--获取搜城点击按钮
function _MainUI.GetSearchBtn()
    return wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left_btn/panel/btn_search")
end

--获取国家任务
function _MainUI.GetNationTask()
    return wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/nation_task")
end

--获取功勋按钮
function _MainUI.GetFeatBtn()
    return wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/btn_chest")
end

--获取组队列表
function _MainUI.GetTeamUI()
    return wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left_btn/panel/world_zdrw_view")
end

--获取组队申请红点
function _MainUI.GetTeamRp()
    return wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_right/panel/mini_map_bg/ivrp")
end

--获取护送任务菜单
function _MainUI.GetHsrwMenu()
    return _MainUI.hwrwmenu
end

--设置护送任务菜单
function _MainUI.SetHsrwMenu(state)
     _MainUI.hwrwmenu = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_bottom_left/panel/hsrw_menu")
     _MainUI.hwrwmenu:Hide()
end

--[[
    国家战报自动弹出
]]

function _MainUI.RequestNationTaskViewVisible( )
        
    if GuideMgr.inGuide then
        return
    end

    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        -- Utils.DebugLog("PlayerRank",recv_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local visible = recv_data.data.ifShow
            if visible then
                _MainUI.DelayCal(function ( ... )
                    _MainUI.ShowTaskView()
                end,1)
            end
        else
            -- Utils.DebugLog("PlayerRank",recv_data.data.msg)
        end
    end
    local ret = Network.Send_B_2("checkPlayerViewReport",nil,recv)
end

function _MainUI.SetShowNationTaskEndAct( act )
    _MainUI.auto_taskView_act = act
end

function _MainUI.SetShowNationTaskEndVisible( visible )
    _MainUI.auto_taskView_visible = visible
    if _MainUI.auto_taskView_act and visible then
        _MainUI.ShowTaskView()
        -- _MainUI.DelayCal(function ( ... )
        --     if not _MainUI.auto_taskView_visible then
        --         return 
        --     end
        --     _MainUI.ShowTaskView()
        -- end,1)
    end
end

function _MainUI.ShowTaskView( )
    local lv = ValueModify.GetValue(ValueModify.type.player_lv)
    if GuideMgr.inGuide or lv < 20 or "WorldMgr" ~= _MainUI.type then
        MainUI.SetShowNationTaskEndAct(false)
        return
    end

    PageMgr.OpenView("src.app.nationTaskUI.view.NationTaskEnd")
    _MainUI.SetShowNationTaskEndAct(false)
    _MainUI.SetShowNationTaskEndVisible(false)
end

--[[
    功勋榜任务相关
]]

function _MainUI.RefreshHonorMission( )
    local datas = FeatMgr.dataMgr.mDailyData
    local data = nil
    local idx = 1
    local panel_feat = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_feat_task")
    local addStrs = {[3] = wolf.TranslateMgr:GetInstance():GetText("san_slg_score"),[1] = " ",[2]=" "}
    
    for k,mission in pairs(datas) do
        local des = mission.requestList[1].requestName
        --若还没主动请求数据，就延迟刷新
        if not mission.requestList[1].last_num then
            return
        end

        local last_num = mission.requestList[1].last_num or 0
        local cur = mission.requestList[1].needVal - mission.requestList[1].currVal
        local max = mission.requestList[1].needVal - last_num

        local type = mission.taskVid
        local name = mission.name
        name = wolf.TranslateMgr:GetInstance():GetText(name)
        local img_label_bg = wolf.UnitUIMgr:GetUINode(panel_feat, "img_label_bg"..idx)

        local label = wolf.UnitUIMgr:GetUINode(img_label_bg, "label")
        label:SetTextStr(name.." :")
        local label_value = wolf.UnitUIMgr:GetUINode(label, "label_value")
        label_value:SetTextStr(Utils.GetValueStr(mission.requestList[1].currVal).."/"..Utils.GetValueStr(mission.requestList[1].needVal)..addStrs[mission.taskVid])
        idx = idx + 1
        _MainUI.featTaskUIs["honor"..type] = label_value
        local pro = wolf.UnitUIMgr:GetUINode(label, "pro")
        local scale = 1 - (cur / max)
        scale = math.max(0,scale)
        scale = math.min(1.0,scale)
        pro:SetLocalScale(cc.p(scale,1))  
        Utils.DebugLog("_MainUI","_MainUI.RefreshHonorMission")
        Utils.DebugLog("_MainUI",cur)
        Utils.DebugLog("_MainUI",max)
    end
end

function _MainUI.ClearHornorAction( )
    _MainUI.ClearDelayCal()
    _MainUI.is_tip = false
    MessageInfo.ClearAllBlueImage()
    WFuncMgr.FreeGXTip()
    --关闭完成骨骼动画
    -- local img_db = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/img_finish_effects")
    -- local img = img_db:GetImage()
    -- if img then
    --     local db = img:GetDragonBones()
    --     if db then
    --         db:Stop()
    --         img_db:Hide()
    --     end
    -- end

    -- if _MainUI.hornor_box_func then
    --     _MainUI.hornor_box_func()
    -- end

end

function _MainUI.ClearGuideHornorUI(  )
    _MainUI.guide_hornor_ui = nil
end

function _MainUI.PlayFinishTaskEffectsByHonorTaskVid( taskVid,calback )
    Utils.DebugLog("_MainUI","_MainUI.ShowFinishEffectsByHonorTaskVid")
    Utils.DebugLog("_MainUI",task)
    local panel_feat_task = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_feat_task")
    if not panel_feat_task:IsVisible() then
        calback()
        return
    end
    local target = _MainUI.featTaskUIs["honor"..taskVid]
    local img_db = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/img_finish_effects")
    local label = wolf.UnitUIMgr:GetUINode(img_db, "label")
    label:RemoveAllAction()
    local targetPos = target:GetWorldPos().y + target:GetSize().y * target:GetWorldScale().y / 2 - img_db:GetSize().y * img_db:GetWorldScale().y / 2
    img_db:SetWorldPos(cc.p(img_db:GetWorldPos().x,targetPos))
    UIHelper.RunImageDB(img_db,calback)
    label:Show()
    _MainUI.DelayCal(function ( ... )
                    label:Hide()
                end,1,label)
end

function _MainUI.ShowHornorTaskRewardsText( task )
    local names = task.name
    local rewards = task.rewardList
    local ui = nil
    print(task.taskVid)
    local panel_feat = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/panel_feat_task")
    local target = wolf.UnitUIMgr:GetUINode(panel_feat, "img_label_bg"..task.taskVid)
    local tips = {}
    tips[1] = Utils.GenerateHtmlStr(
        {wolf.TranslateMgr:GetInstance():GetText(names)..wolf.TranslateMgr:GetInstance():GetText("san_slg_common_finish").." :", "new_zhanli", 22}
    )

    local msg_uis = {}
    local keys = {}
    local num = nil
    for i=1,#rewards do
        local reward = rewards[i]
        tips[#tips + 1] = Utils.GenerateHtmlStr(
            {reward.name.."+"..reward.num, "new_zhanli", 22}
        )
        keys[#keys + 1] = _MainUI.GetKeyByTypeAndId(reward.type,reward.itemId)
        num = reward.num
    end
    local honor = ValueModify.GetValue(ValueModify.type.honor)
    if honor < 1000 then
        tips[#tips + 1] = Utils.GenerateHtmlStr(
            {wolf.TranslateMgr:GetInstance():GetText("san_slg_attribute_heroExp").."+"..num, "new_zhanli", 22}
        )
        local key = "exp"
        keys[#keys + 1] = key
    end
    ui = {}
    ui.root,ui.texts = MessageInfo.ShowMsgBlueImage( tips )
    ui.root:SetFileInfo("Data/Art/UI_new/ui_city.plist")
    ui.root:SetFrame("flag_2",{x = 0, y = 0, w = 1, h = 1})
    ui.root.arr:Hide()
    ui.texts[1]:Hide()
    ui.keys = keys
    msg_uis[#msg_uis + 1] = ui

    local panel_player = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top_left/panel/panel_player")
    local pos = panel_player:GetWorldPos()
    pos.x = pos.x + panel_player:GetSize().x * panel_player:GetWorldScale().x - 50
    pos.y = pos.y - ui.root:GetAABBRect().h - 120
    pos = ui.root:GetParent():PosWorld2Local(pos)
    ui.root:SetLocalPos(pos)

    ui = msg_uis[1]
    local pos = ui.root:GetLocalPos()
    local size = ui.root:GetRect()
    local idx = nil
    for i=2,#msg_uis do
        idx = math.floor((i - 1 ) / 2)

        local ui = msg_uis[i].root
        local u_pos = pos.y + size.y + (idx + 1) * 10 + idx * ui:GetRect().y
        if i % 2 == 0 then
            u_pos = pos.y  - (idx + 1) * 10 - idx * ui:GetRect().y
        end
        ui:SetLocalPos(pos)
    end

    local img_arrow = ui.root
    local targetPos = target:GetWorldPos().y - target:GetSize().y * target:GetWorldScale().y
    img_arrow:SetWorldPos(cc.p(img_arrow:GetWorldPos().x - 60,targetPos))

    return ui
end

function _MainUI.PlayRefreshTaskEffects( taskVid )
    local panel_feat = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat")
    local target = wolf.UnitUIMgr:GetUINode(panel_feat, "panel_feat_task/img_label_bg"..taskVid)
    local delay = wolf.DoDelayTime:Create(1.5)
    local fade_out = wolf.DoFadeOut:Create(0.5)
    local delay_2 = wolf.DoDelayTime:Create(0.2)
    local calfuc = wolf.DoCallFunc:Create( function (  )
        _MainUI.RefreshHonorMission()
    end)
    local fade_in = wolf.DoFadeIn:Create(0.75)
    local action = wolf.DoSequence:Create(delay,fade_out,delay_2,calfuc,fade_in)
    target:RunAction(action)
end

function _MainUI.CheckBoxAct( )
    if not _MainUI.is_tip and _MainUI.hornor_box_func then
        _MainUI.hornor_box_func()
    end

    return _MainUI.hornor_box_func
end

function _MainUI.HornorRewardsTextFlyEffects( msg_uis,calback )
    local key = nil
    local idx = nil
    for i=1,#msg_uis do
        local ui = msg_uis[i]
        local start = 1
        if #ui.texts > 1 then
            start = 2
        end
        idx = 1
        Utils.DebugLog("_MainUI","keys:    "..#ui.keys)
        local parent = ui.root:GetParent()
        local pos = nil
        for i=start,#ui.texts do
            local text = ui.texts[i]
            local key = ui.keys[idx]
            pos = parent:PosWorld2Local(text:GetWorldPos())
            text:LeaveParent()
            parent:AddChild(text)
            text:SetLocalPos(pos)
            local function clear(  )
                text:LeaveParent()
                text:UnActive()
                table.remove(ui.texts,1)
                if #ui.texts == start - 1 then
                    ui.root:LeaveParent()
                    ui.root:UnActive()
                    if calback then
                        calback()
                    end
                end
                if key == "honor" then
                    if _MainUI.hornor_box_func then
                        _MainUI.hornor_box_func()
                    else
                        local honor = ValueModify.GetValue(ValueModify.type.honor)
                        local maxHonor = ValueModify.GetValue(ValueModify.type.maxHonor)
                        local honor_main = wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_left/panel/panel_feat/label_honor")
                        honor_main:SetTextStr(honor.."/"..maxHonor)
                    end
                end
            end
            _MainUI.FlyHomeByKey(text,key,clear)
            idx = idx + 1
        end
        ui.root:Hide()
    end
end

--显示搜索敌城软引导
function _MainUI.ShowSsdcRyd()
    if _MainUI.btn_search then
        local ivguide =  wolf.UnitUIMgr:GetUINode(_MainUI.btn_search, "ivguide")
        WRydMgr.ShowRwjxRyd("UIMainNew",ivguide,nil,true)
    end
end

--显示GMT时间
function _MainUI.ShowGMTTime()
    local updateFunc = function ( ... )
        if _MainUI.GMTServerTime == nil then
            wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/time/num"):SetTextStr("")
        else
            _MainUI.GMTServerTime =  _MainUI.GMTServerTime + 1
            wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/time/num"):SetTextStr(os.date("%H:%M:%S", _MainUI.GMTServerTime))
        end
    end
    --
    if ProductLine.efunRPIN or ProductLine.efunXM then
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/time"):Show()
        if _MainUI.GMTUpdateTimer == nil then
            _MainUI.GMTUpdateTimer = wolf.TimerMgr:GetInstance():CreateTimer(updateFunc, 1, false)
        end
        --
        if true then
            Network.Send_A("player@getServerTime", {}, function (evt_data)
                local recv_data = Network.RecvEvt(evt_data)
                if UserDefine.MsgRecvOK == recv_data.state then
                    _MainUI.GMTServerTime = Utils.TimeToGMT(recv_data.data.timeStamp/1000)
                end
            end)
        else
            Utils.TimeToGMT(os.time())
        end
    else
        wolf.UnitUIMgr:GetUINode(_MainUI.ui, "Layout_top/panel/panel_res/time"):Hide()
    end
end

--[[
带废弃
]]

--战役UI显示状态
function _MainUI.SetWarUIVisible(visible)
    -- local ltlist = {"Layout_war","Layout_war_over","Layout_war_title","Layout_war_task"}
    -- for k,v in pairs(ltlist) do
    --      wolf.UnitUIMgr:GetUINode(_MainUI.ui, v):SetVisible(visible)
    -- end
end

function _MainUI.IsType( type )
    return type == _MainUI.type
end

function _MainUI.hasSeekGeneral( )
    return _MainUI.has_seek_general
end

MainUI = {}
local others = {}
setmetatable(MainUI,{__index = function ( t,k )
    
    local _type = type(_MainUI[k])

    if _type == "function" then
        return _MainUI[k]
    elseif _type == "nil" then
        return others[k]
    else
        assert(not t,"You can index a function value!!")
        return nil
    end
end,
__newindex = function ( t,k,v )
    if _MainUI[k] then
        assert(not t,"You can not change value!!")
        return
    end
    others[k] = v
end})


MainUI.WORLD   = "WorldMgr" 
MainUI.CAPITAL = "CapitalMgr"
MainUI.CROSS   = "CrossMgr"
MainUI.EPT     = "EptMgr"
MainUI.CFT     = "CFTMgr"