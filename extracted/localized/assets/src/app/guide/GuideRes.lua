--引导的程序的资源配置

GuideRes = GuideRes or {}
--Mgr的方法就直接配置
--CLZ的方法通过下配置

--前置引导序列
GuideRes.ToCaptl = 1
GuideRes.ToWorld = 2

--引导获取Btn的方式
GuideRes.TEMPLATE = 1 --模板
GuideRes.LAYOUT   = 2 --Layt
GuideRes.CODE     = 3 --Func 
GuideRes.USERDEF  = 4 --自定义(rect,func)

--首次进入都城
GuideRes.Capital   = 2010
--主城科技
GuideRes.ALTAR     = 18010
--武器升级到绿色
GuideRes.EquipUp   = 22010
--打完国战领奖
GuideRes.MISSION   = 13010
--武器升到绿色
GuideRes.EpGreen   = 21010
--经验祭祀点击
GuideRes.JsClick   = 19010
--经验祭祀确认
GuideRes.JsComfirm = 19020
--战车铸造点击
GuideRes.ZzClick   = 29010
--战车铸造确认
GuideRes.ZzComfirm = 29020
--搜索敌城
GuideRes.WorldSSDC = 12010

--特殊情况
    --拖动华雄
    GuideRes.DragHXId  = "30-3"
    --页面返回列表
    GuideRes.BackList = {
        ["CapitalMgr"]         = true,        --主城
        ["DrawCardMgr"]     = true,     --抽卡结果
        ["HeroMgr"]         = true,     --养成返回
        ["HeroCardMgr"]     = true,     --英雄列表
        ["TechnologyMgr"]   = true,     --科技列表
        ["WorldMgr"]        = true,     --世界列表
    }

function GuideRes.Init()
    GuideRes.funclist = {}
    GuideRes.pathlist = {}
    GuideRes.InitFuncList()
    GuideRes.InitPathList()
    GuideRes.itentlist = {}
end

function GuideRes.Free()
    GuideRes.funclist = {}
    GuideRes.pathlist = {}
    GuideRes.itentlist = {}
end

--页面返回时机新手响应
function GuideRes.BackPage()
    local name = PageMgr.GetCurPageName()
    if name and GuideRes.BackList[name] then
        GuideMgr.CheckShow()
    end
end

--执行动作
function GuideRes.DoAction(tag)
    local dt = 1.5
    
    if     1 == tag then
        --移动到主城
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.PALACE, true, dt, nil)
    elseif 2 == tag then
        --移动到酒馆
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.TAVERN, false, dt, nil)
    elseif 3 == tag then
        --打开主城菜单
        MainUI.ShowOthers(false)
        if PageMgr.IsInWorldMgr() then
            print("Menu:GuideRes.DoAction")
            MainUI.SetVisible(true)
        end
        dt = 0.0
    elseif 4 == tag then
        --移动到民居1
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.HOUSE_1, false, dt, nil)
    elseif 5 == tag then
        --移动到民居1并且显示菜单
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.HOUSE_1, true, dt, nil)
    elseif 6 == tag then
        --移动皇城
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.EMPEROR_CITY, false, dt, nil)
    elseif 7 == tag then
        --移动科技
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.INSTITUTE, false, dt, nil)
    elseif 8 == tag then
        --日常任务移动到今日登录
        MissionViewMgr.ScrollToDes(MissionType.Daily_Task, MissionViewMgr.GuideLoignType)
        dt = 0.0
    elseif 9 == tag then
        --世界让MainUI显示
        WorldMgr.SetUIVisible(true)
        dt = 0.0
    elseif 10 == tag then
        --成就任务移动到升级14级
        MissionViewMgr.ScrollToDes(MissionViewType.Task_Achievement, MissionViewMgr.GuideUp14Type)
        dt = 0.0
    elseif 11 == tag then
        --移动到神秘商店
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.BLACKMARKET, false, dt, nil)
    elseif 12 == tag then
        --移动到装备商店
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.SHOP, false, dt, nil)
    elseif 13 == tag then
        --移动到乱世英杰
        CampaignEntranceMgr.MoveToPage(58, nil)
        dt = 0.0
    elseif 14 == tag then
        --移动到祭祀
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.ALTAR, false, dt, nil)
    elseif 15 == tag then
        --自动装备宝物
        dt = HeroMgr.SetAutoUseTreasure()
    elseif 16 == tag then
        --移动到祭祀战车工坊
        CapitalMgr.MoveToBuilding(CapitalConstants.BuildingId.SMITHY, false, dt, nil)
    else
        dt = 0.0
    end

    return dt
end

--执行回调
function GuideRes.DoCallback(tag)
    if     1 == tag then
        --弹出首冲礼包
        if not PlayerData.firstChargeBag then
            Utils.Delay(function ( ... )
                PageMgr.OpenView("src.app.activity.subAct.FirstCharge.FirstChargeView")
            end, 0.5)
        end
    else
        -- do nothing.
    end
end

--设置地图的移动
function GuideRes.SetMovable(name,args)
    --世界
    if name == "WorldMgr" then
        WorldMgr.SetCanMove(args)
    end
    --主城
    if name == "CapitalMgr" then
        CapitalMgr.SetMapMovable(args)
    end
    --征战
    if name == "CampaignEntranceMgr" then
        CampaignEntranceMgr.SetMapMovable(args)
    end
    --皇城
    if name == "EmperorCityMgr" then
        EmperorCityMgr.SetMapMovable(args)
    end
end

--屏蔽地图的点击
function GuideRes.IntentPass()
    local pid = GuideMgr.GetDtlPid()
    for k,v in pairs(GuideRes.itentlist) do
        if v == pid then
            return false
        end
    end
    return true
end

function GuideRes.InitFuncList()
    GuideRes.funclist["UDR_OKBtn"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetConfirmBtn then
            return wolf.UnitUIMgr:GetUINode(page:GetConfirmBtn(), "btn")
        end
    end

    GuideRes.funclist["UDR_ScreenBtn"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetScreenBtn then
            return page:GetScreenBtn()
        end
    end

    GuideRes.funclist["HC_DJWJ1"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetChallengeBtn then
            return page:GetChallengeBtn()
        end
    end

    GuideRes.funclist["HC_DJJPGW"] = function()
        return EmperorCityMgr:GetOfficial9Btn()
    end

    GuideRes.funclist["HC_DJCJ"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetBtlBtn then
            return page:GetBtlBtn()
        end
    end

    GuideRes.funclist["CL_BuyBtn"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetBuyBtn then
            return page:GetBuyBtn()
        end
    end

    GuideRes.funclist["CP_MainHome"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.PALACE).pnlLock.btnLockEnable
    end

    GuideRes.funclist["CP_JSMJ"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.HOUSE_1).pnlLock.btnLockEnable
    end

    GuideRes.funclist["CP_JSKJ"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.INSTITUTE).pnlLock.btnLockEnable
    end

    GuideRes.funclist["CP_TLock"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.TAVERN).pnlLock.btnLockEnable
    end

    GuideRes.funclist["CP_JISI"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.ALTAR).pnlLock.btnLockEnable 
    end

    GuideRes.funclist["CP_JSHC"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.EMPEROR_CITY).pnlLock.btnLockEnable
    end

    GuideRes.funclist["CP_JSZBSD"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.SHOP).pnlLock.btnLockEnable
    end

    GuideRes.funclist["CP_JSSMSD"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.BLACKMARKET).pnlLock.btnLockEnable
    end

    GuideRes.funclist["CP_JSZCGF"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.SMITHY).pnlLock.btnLockEnable
    end
    
    GuideRes.funclist["CP_SHMJ"] = function(cb)
        return CapitalMgr.GetBuildingItem(CapitalConstants.BuildingId.HOUSE_1).btnReap
    end

    GuideRes.funclist["CP_ANKJ"] = function(cb)
        return CapitalMgr.stage:GetBuildingRectWithClickFunc(CapitalConstants.BuildingId.INSTITUTE) 
    end

    GuideRes.funclist["CP_DJHC"] = function(cb)
        return CapitalMgr.stage:GetBuildingRectWithClickFunc(CapitalConstants.BuildingId.EMPEROR_CITY) 
    end

    GuideRes.funclist["CP_DJJISI"] = function(cb)
        return CapitalMgr.stage:GetBuildingRectWithClickFunc(CapitalConstants.BuildingId.ALTAR) 
    end

    GuideRes.funclist["CP_DJZBSD"] = function(cb)
        return CapitalMgr.stage:GetBuildingRectWithClickFunc(CapitalConstants.BuildingId.SHOP) 
    end

    GuideRes.funclist["CP_DJSMSD"] = function(cb)
        return CapitalMgr.stage:GetBuildingRectWithClickFunc(CapitalConstants.BuildingId.BLACKMARKET) 
    end

    GuideRes.funclist["CP_Tavern"] = function(cb)
        return CapitalMgr.stage:GetBuildingRectWithClickFunc(CapitalConstants.BuildingId.TAVERN) 
    end

    GuideRes.funclist["CP_DJZCGF"] = function(cb)
        return CapitalMgr.stage:GetBuildingRectWithClickFunc(CapitalConstants.BuildingId.SMITHY) 
    end

    GuideRes.funclist["CP_DJCD"] = function(cb)
        return CapitalMgr.GetBuildingOperationBtn("func1") 
    end

    GuideRes.funclist["CP_ZXFB"] = function(cb)
        local page = PageMgr.GetCurPage()
        if page and page.GetZhuXianBtn then
            return page:GetZhuXianBtn()
        end
    end

    GuideRes.funclist["W_MissionBar"] = function()
        return MissionMgr.GetMissionBarBtn()
    end

    GuideRes.funclist["HM_SkillUp"] = function()
        return HeroMgr.GetSkillUp1Btn()
    end

    GuideRes.funclist["HM_ChoiceCWJ"] = function()
        return HeroCardMgr.GetCWJFrameBtn()
    end

    GuideRes.funclist["HM_ChoiceGP"] = function()
        return HeroCardMgr.GetGPFrameBtn()
    end

    GuideRes.funclist["DRAG_ARMY1"] = function()
        return WHandMgr.GetClickBtn(1)
    end

    GuideRes.funclist["DRAG_ARMY2"] = function()
        return WHandMgr.GetClickBtn(WArmyMgr.GetIdByArmyId(2))
    end

    GuideRes.funclist["TOUCH_CITY"] = function(cityid)
        return WRoadMgr.GetCityPos(cityid)
    end

    GuideRes.funclist["WATCH_BTL"] = function(cityid)
        return WMenuMgr.GetWatchBtn()
    end

    GuideRes.funclist["FULL_HP"] = function(cityid)
        return WHandMgr.GetFullHpBtn()
    end

    GuideRes.funclist["ATK_ARMY"] = function(cityid)
        return WMenuMgr.GetAtk1Btn()
    end

    GuideRes.funclist["W_ChestBtn"] = function()
        return MainUI.GetFeatBtn()
    end

    GuideRes.funclist["BACK_BTN"] = function()
        return UITitle.GetUIBackBtn()
    end

    GuideRes.funclist["HM_UpGrade"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetExpConsumeBtn then
            return page:GetExpConsumeBtn()
        end
    end

    GuideRes.funclist["HM_UGBack"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetCloseBtn then
            return page:GetCloseBtn()
        end
    end

    GuideRes.funclist["HM_UQBack"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetCloseBtn then
            return page:GetCloseBtn()
        end
    end

    GuideRes.funclist["TK_SPLQ"] = function()
        return MissionViewMgr.GetNewPlayerGuideButton()
    end
    
    GuideRes.funclist["FT_JS1"] = function()
        return FeatMgr.GetAccpetBtn(1)
    end

    GuideRes.funclist["FT_JS2"] = function()
        return FeatMgr.GetAccpetBtn(2)
    end

    GuideRes.funclist["FT_JS3"] = function()
        return FeatMgr.GetAccpetBtn(3)
    end

    GuideRes.funclist["HM_SPHC"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetOkBtn then
            return page:GetOkBtn()
        end
    end

    GuideRes.funclist["HM_DW2"] = function()
        return HeroFormationMgr.GetAnimyTwoButton()
    end

    GuideRes.funclist["ZZ_ZXFB"] = function()
        return CampaignEntranceMgr.GetPageBtn(0)
    end

    GuideRes.funclist["ZZ_LLYJ"] = function()
        return CampaignEntranceMgr.GetPageBtn(4)
    end

    GuideRes.funclist["ZZ_BQZ"] = function()
        return CampaignEntranceMgr.GetPageBtn(2)
    end

    GuideRes.funclist["ZZ_HC"] = function()
        return CampaignEntranceMgr.GetPageBtn(1)
    end

    GuideRes.funclist["ZZ_ZXGQ1"] = function()
        return ChapterMgr.GetStage1()
    end

    GuideRes.funclist["ZZ_LLYJ_C"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetChapterBtn then
            return page:GetChapterBtn()
        end
    end

    GuideRes.funclist["ZZ_LLYJ_L"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetChapterBtn then
            return page:GetChapterBtn()
        end
    end

    GuideRes.funclist["CP_XJJZ"] = function()
        return TechnologyMgr.GetFirstLevelBtn()
    end

    GuideRes.funclist["CP_KJYJ"] = function()
        return TechnologyMgr.GetDevlopeBtn()
    end

    GuideRes.funclist["HM_DYYX"] = function()
        return HeroCardMgr.GetFirstHeroBtn()
    end

    GuideRes.funclist["HM_DYCSYX"] = function()
        return HeroCardMgr.GetFirstCSHeroBtn()
    end

    GuideRes.funclist["HM_TreasureSelect"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetFirstTreasure then
            return page:GetFirstTreasure()
        end
    end

    GuideRes.funclist["HM_TreasureUse"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetConfirmBtn then
            return wolf.UnitUIMgr:GetUINode(page:GetConfirmBtn(), "btn")
        end
    end

    GuideRes.funclist["ZZ_JYTZ"] = function()
        local page = PageMgr.GetCurPage()
        if page and page.GetConfirmBtn then
            return page:GetConfirmBtn()
        end
    end

    GuideRes.funclist["HM_UpAwakeT"] = function()
        if VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE) then
            return HeroMgr.GetHeroTabBtn(4)
        else
            return HeroMgr.GetHeroTabBtn(3)
        end
    end

    GuideRes.funclist["HM_UpOfficialT"] = function()
        if VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE) then
            return HeroMgr.GetHeroTabBtn(5)
        else
            return HeroMgr.GetHeroTabBtn(4)
        end
    end

    GuideRes.funclist["CG_TreasureT"] = function()
        return EquipmentMgr.GetTreasureTabBtn(2)
    end

    GuideRes.funclist["CG_TreasureJT"] = function()
        return EquipmentMgr.GetTreasureTabBtn(4)
    end

    GuideRes.funclist["CG_CompsT"] = function()
        return EquipmentMgr.GetEquipTabBtn(3)
    end

    GuideRes.funclist["CG_JingT"] = function()
        return EquipmentMgr.GetEquipTabBtn(2)
    end

    GuideRes.funclist["W_QW"] = function()
        return WRwjxMgr.GetGoBtn()
    end

    GuideRes.funclist["W_FogAtkBtn"] = function(cb)
        return WFogMgr.GetBtnRectAndClickFunc()
    end

    GuideRes.funclist["HM_CarUse"] = function(cb)
        local page = PageMgr.GetCurPage()
        if page and page.GetEquipBtn then
            return page:GetEquipBtn()
        end
    end
end

function GuideRes.InitPathList()
--世界(W)
    --迷雾攻击引导WFMark
    GuideRes.pathlist["W_FogAtkGuide"]      = { page = "WorldMgr", path = {3,WFogMgr.GetFMBtn}}
    --迷雾攻击点的ICONBtn
    GuideRes.pathlist["W_FogAtkBtn"]        = { page = "WorldMgr", path = {4,GuideRes.funclist["W_FogAtkBtn"]}}
    --功勋宝箱
    GuideRes.pathlist["W_ChestBtn"]         = { page = "WorldMgr", path = {3,GuideRes.funclist["W_ChestBtn"]}}
    --主线任务
    GuideRes.pathlist["W_MissionBar"]       = { page = "WorldMgr-CapitalMgr", path = {3,GuideRes.funclist["W_MissionBar"]}}
    --队伍
    GuideRes.pathlist["W_DuiWuBtn"]         = { page = "WorldMgr-CapitalMgr", path = {2,"Data/Art/Layout/ui_main_new.layout","Layout_bottom_right/panel/panel_btn/btn_troop"}}
    --征战
    GuideRes.pathlist["W_ZhengZhanBtn"]     = { page = "WorldMgr-CapitalMgr", path = {2,"Data/Art/Layout/ui_main_new.layout","Layout_bottom_right/panel/panel_btn/img_notch_4/btn_camp"}}
    --任务
    GuideRes.pathlist["W_RenWu"]            = { page = "WorldMgr-CapitalMgr", path = {2,"Data/Art/Layout/ui_main_new.layout","Layout_bottom_right/panel/panel_btn/img_notch_2/btn_mission"}}
    --主城
    GuideRes.pathlist["W_Captial"]          = { page = "WorldMgr",   path = {2,"Data/Art/Layout/ui_main_new.layout","Layout_bottom_right/panel/btn_main"}}
    --世界
    GuideRes.pathlist["W_World"]            = { page = "CapitalMgr", path = {2,"Data/Art/Layout/ui_main_new.layout","Layout_bottom_right/panel/btn_main"}}
    --搜城
    GuideRes.pathlist["W_SC"]               = { page = "WorldMgr",   path = {2,"Data/Art/Layout/ui_main_new.layout","Layout_left_btn/panel/btn_search"}}
    --点击前往
    GuideRes.pathlist["W_QW"]               = { page = "WorldMgr",   path = {3,GuideRes.funclist["W_QW"]}}
    --拖动头像
    GuideRes.pathlist["DRAG_ARMY"]          = { page = "WorldMgr",   path = {3,GuideRes.funclist["DRAG_ARMY1"]}}

--通用模块
    --点击恭喜获得
    GuideRes.pathlist["CC_DJSJ"]            = { page = "UpgradeView",         path = {3,GuideRes.funclist["UDR_ScreenBtn"]}}
    --点击恭喜获得
    GuideRes.pathlist["CC_GXHD"]            = { page = "UIDialogPlayRewards", path = {3,GuideRes.funclist["UDR_ScreenBtn"]}}
    --点击获得武将
    GuideRes.pathlist["CC_HDWJ"]            = { page = "UINewHeroView",       path = {2,"Data/Art/Layout/new_hero_tip.layout","layout/btn_click"}}

--主城(CP)
    --主城
    GuideRes.pathlist["CP_MainHome"]        = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_MainHome"]}}
    --酒馆解锁
    GuideRes.pathlist["CP_TLock"]           = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_TLock"]}}
    --酒馆
    GuideRes.pathlist["CP_Tavern"]          = { page = "CapitalMgr", path = {4,GuideRes.funclist["CP_Tavern"]}}
    --祭祀
    GuideRes.pathlist["CP_JISI"]            = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_JISI"]}}
    --点击祭祀
    GuideRes.pathlist["CP_DJJISI"]          = { page = "CapitalMgr", path = {4,GuideRes.funclist["CP_DJJISI"]}}
    --主城升级
    GuideRes.pathlist["CP_ZCSJ"]            = { page = "CapitalMgr", path = {2,"Data/Art/Layout/capital.layout","Layout_capital_scene/Image_stage_container/Panel_capital_building_operation/btn_upgrade"}}
    --立即升级
    GuideRes.pathlist["CP_ZCLJSJ"]          = { page = "CapBuildingUpgrade", path = {2,"Data/Art/Layout/capital_lazy.layout","Layout_building_upgrade/Panel_building_upgrade/Panel_conditions/Btn_upgrade_no_cd/btn"}}
    --民居升级返回
    GuideRes.pathlist["CP_BackBtn"]         = { page = "CapBuildingUpgrade",  path = {3,GuideRes.funclist["BACK_BTN"]}}
    --解锁民居
    GuideRes.pathlist["CP_JSMJ"]            = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_JSMJ"]}}
    --收获民居
    GuideRes.pathlist["CP_SHMJ"]            = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_SHMJ"]}}
    --点击民居
    GuideRes.pathlist["CP_DJMJ"]            = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_JSMJ"]}}
    --解锁皇城
    GuideRes.pathlist["CP_JSHC"]            = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_JSHC"]}}
    --解锁装备商店
    GuideRes.pathlist["CP_JSZBSD"]          = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_JSZBSD"]}}
    --点击装备商店
    GuideRes.pathlist["CP_DJZBSD"]          = { page = "CapitalMgr", path = {4,GuideRes.funclist["CP_DJZBSD"]}}
    --解锁神秘商店
    GuideRes.pathlist["CP_JSSMSD"]          = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_JSSMSD"]}}
    --点击神秘商店
    GuideRes.pathlist["CP_DJSMSD"]          = { page = "CapitalMgr", path = {4,GuideRes.funclist["CP_DJSMSD"]}}
    --点击皇城
    GuideRes.pathlist["CP_DJHC"]            = { page = "CapitalMgr", path = {4,GuideRes.funclist["CP_DJHC"]}}
    --解锁科技
    GuideRes.pathlist["CP_JSKJ"]            = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_JSKJ"]}}
    --科技行军结阵
    GuideRes.pathlist["CP_XJJZ"]            = { page = "TechnologyMgr",     path = {3,GuideRes.funclist["CP_XJJZ"]}}
    --科技研究
    GuideRes.pathlist["CP_KJYJ"]            = { page = "TechnologyUpgrade", path = {3,GuideRes.funclist["CP_KJYJ"]}}
    --科技返回
    GuideRes.pathlist["CP_KJFH"]            = { page = "TechnologyMgr",     path = {3,GuideRes.funclist["BACK_BTN"]}}
    --按钮科技
    GuideRes.pathlist["CP_ANKJ"]            = { page = "CapitalMgr", path = {4,GuideRes.funclist["CP_ANKJ"]}}
    --科技菜单
    GuideRes.pathlist["CP_DJCD"]            = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_DJCD"]}}
    --主线副本
    GuideRes.pathlist["CP_ZXFB"]            = { page = "UIItemAccess", path = {3,GuideRes.funclist["CP_ZXFB"]}}
    --解锁战车工坊
    GuideRes.pathlist["CP_JSZCGF"]          = { page = "CapitalMgr", path = {3,GuideRes.funclist["CP_JSZCGF"]}}
    --点击神秘商店
    GuideRes.pathlist["CP_DJZCGF"]          = { page = "CapitalMgr", path = {4,GuideRes.funclist["CP_DJZCGF"]}}


    --点击返回
    GuideRes.pathlist["CP_BACK"]            = { page = "CapBuildingUpgrade", path = {3,GuideRes.funclist["BACK_BTN"]}}
    --祭祀ok
    GuideRes.pathlist["JS_OK"]              = { page = "SacrificeMgr",       path = {2,"Data/Art/Layout/sacrifice.layout","Layout_sacrifice/panel_btn/btns_sacrifice/btn"}}
    --祭祀购买确认
    GuideRes.pathlist["JS_BUY"]             = { page = "CostLimitView",      path = {3,GuideRes.funclist["CL_BuyBtn"]}}

--征战
    --主线副本
    GuideRes.pathlist["ZZ_ZXFB"]            = { page = "CampaignEntranceMgr", path = {3,GuideRes.funclist["ZZ_ZXFB"]}}
    --乱世英杰
    GuideRes.pathlist["ZZ_LLYJ"]            = { page = "CampaignEntranceMgr", path = {3,GuideRes.funclist["ZZ_LLYJ"]}}
    --兵器冢
    GuideRes.pathlist["ZZ_BQZ"]             = { page = "CampaignEntranceMgr", path = {3,GuideRes.funclist["ZZ_BQZ"]}}
    --皇城
    GuideRes.pathlist["ZZ_HC"]              = { page = "CampaignEntranceMgr", path = {3,GuideRes.funclist["ZZ_HC"]}}
    --主线关卡第一关
    GuideRes.pathlist["ZZ_ZXGQ1"]           = { page = "ChapterMgr",          path = {3,GuideRes.funclist["ZZ_ZXGQ1"]}}
    --主线挑战
    GuideRes.pathlist["ZZ_ZXTZ"]            = { page = "ChapterStageInfoView",      path = {2,"Data/Art/Layout/chapter.layout","rootview/root/frame/satge_info/btn_challenge"}}
    --乱世英杰第一章
    GuideRes.pathlist["ZZ_LLYJ_C"]          = { page = "BoundlessDungeonChapter",   path = {3,GuideRes.funclist["ZZ_LLYJ_C"]}}
    --乱世英杰第一关
    GuideRes.pathlist["ZZ_LLYJ_L"]          = { page = "BoundlessDungeonLevel",     path = {3,GuideRes.funclist["ZZ_LLYJ_L"]}}
    --乱世英杰开始挑战
    GuideRes.pathlist["ZZ_LLYJ_B"]          = { page = "BoundlessDungeonInfo",      path = {2,"Data/Art/Layout/boundless_dungeon.layout","Layout_info/root/frame/info/btn_challenge"}}
    --拖动第一个援军上阵
    GuideRes.pathlist["ZZ_LLYJ_D"]          = { page = "BoundlessDungeonBattle",    path = {1,1,"Data/Art/Layout/boundless_dungeon.layout","Layout_battle/root/panel_hero/box_heros_other",1,"panel_move/move"}}
    --乱世英杰挑战
    GuideRes.pathlist["BT_LSYJBegin"]       = { page = "BoundlessDungeonBattle",    path = {2,"Data/Art/Layout/boundless_dungeon.layout","Layout_battle/root/panel_duiwu/battle"}}
    --兵器冢挑战
    GuideRes.pathlist["ZZ_BQZTZ"]           = { page = "EquipmentReplicaMgr", path = {2,"Data/Art/Layout/equipmentReplica.layout","Layout_equipmentReplica/img_bg/ui_btn_hy/btn"}}
    --主线返回
    GuideRes.pathlist["ZZ_ZXFH"]            = { page = "ChapterMgr",          path = {3,GuideRes.funclist["BACK_BTN"]}}
    --征战返回
    GuideRes.pathlist["ZZ_FH"]              = { page = "CampaignEntranceMgr", path = {3,GuideRes.funclist["BACK_BTN"]}}


--领取日常任务
    --日常的升品按钮
    GuideRes.pathlist["TK_SPLQ"]            = { page = "MissionViewMgr", path = {3,GuideRes.funclist["TK_SPLQ"]}}
    --任务的返回
    GuideRes.pathlist["TK_RtBkBtn"]         = { page = "MissionViewMgr", path = {3,GuideRes.funclist["BACK_BTN"]}}

--功勋榜
    --功勋榜
    GuideRes.pathlist["FT_GXB"]             = { page = "WorldMgr", path = {2,"Data/Art/Layout/ui_main_new.layout","Layout_top_right/panel_feat/panel_btn/btn_chest"}}
    --接受1
    GuideRes.pathlist["FT_JS1"]             = { page = "FeatMgr",  path = {3,GuideRes.funclist["FT_JS1"]}}
    --接受2
    GuideRes.pathlist["FT_JS2"]             = { page = "FeatMgr",  path = {3,GuideRes.funclist["FT_JS2"]}}
    --接受3
    GuideRes.pathlist["FT_JS3"]             = { page = "FeatMgr",  path = {3,GuideRes.funclist["FT_JS3"]}}
    --返回
    GuideRes.pathlist["FT_Back"]            = { page = "FeatMgr",  path = {3,GuideRes.funclist["BACK_BTN"]}}


--酒馆(TN)
    --元宝抽卡
    GuideRes.pathlist["TN_BuyRecruit"]      = { page = "DrawCardMgr",      path = {2,"Data/Art/Layout/draw_card.layout","Layout_draw_card/Panel_draw_card/Panel_draw_super_img"}}
    --抽卡一次
    GuideRes.pathlist["TN_Recruit"]         = { page = "DrawCardMgr",      path = {2,"Data/Art/Layout/draw_card.layout","Layout_draw_card/panel_supper/panel_button_1/btn_draw/btn"}}
    --抽卡返回
    GuideRes.pathlist["TN_RtBkBtn"]         = { page = "DrawCardMgr",      path = {3,GuideRes.funclist["BACK_BTN"]}}
    --抽卡页面
    GuideRes.pathlist["TN_ResultOK"]        = { page = "DrawResultView",   path = {2,"Data/Art/Layout/draw_card.layout","Layout_draw_result_x1/Panel_draw_result_x1/Panel_buttons/Btn_ok/btn"}}
    

    --战斗-BT
    --战斗开始按钮
    GuideRes.pathlist["BT_BattleBegin"]     = { page = "BattleUIMgr",    path = {2,"Data/Art/Layout/battle_begin.layout","layout_center/battle"}}

    --3奖励(UDR)
    --奖励确定按钮
    GuideRes.pathlist["UDR_OKBtn"]          = { page = "UIDialogPlayRewards", path = {3,GuideRes.funclist["UDR_OKBtn"]}}

--英雄养成(HM)
    --英雄生品
    GuideRes.pathlist["HM_UpQual"]          = { page = "HeroMgr",          path = {2,"Data/Art/Layout/hero_quality.layout","layout/root/panel_cost/btn_upqual/btn"}}
    --升品关闭
    GuideRes.pathlist["HM_UQBack"]          = { page = "HeroQualityUpgradedView",    path = {3,GuideRes.funclist["HM_UQBack"]}}
    --选择英雄(蔡文姬)
    GuideRes.pathlist["HM_ChoiceCWJ"]       = { page = "HeroCardMgr",      path = {3,GuideRes.funclist["HM_ChoiceCWJ"]}}
    --选择英雄(关平)
    GuideRes.pathlist["HM_ChoiceGP"]        = { page = "HeroCardMgr",      path = {3,GuideRes.funclist["HM_ChoiceGP"]}}
    --选择第一个英雄
    GuideRes.pathlist["HM_DYYX"]            = { page = "HeroCardMgr",      path = {3,GuideRes.funclist["HM_DYYX"]}}
    --选择第一个橙色英雄
    GuideRes.pathlist["HM_DYCSYX"]          = { page = "HeroCardMgr",      path = {3,GuideRes.funclist["HM_DYCSYX"]}}
    --布阵
    GuideRes.pathlist["HM_Formation"]       = { page = "HeroCardMgr",      path = {2,"Data/Art/Layout/hero_card.layout","Layout_hero_card/panel_hero_card/btn_formation"}}
    --拖动英雄
    GuideRes.pathlist["HM_DragHero"]        = { page = "HeroFormationMgr", path = {1,1,"Data/Art/Layout/hero_formation_new.layout","layout_hero_formation/panel_hero/panel_heros/panel_heros/box_heros",0,"move/hero/item/common_hero"}}
    --点击队伍2
    GuideRes.pathlist["HM_DJDW2"]           = { page = "HeroFormationMgr", path = {2,"Data/Art/Layout/hero_formation_new.layout","layout_hero_formation/panel_duiwu/tab_armies/Btn_army_2"}}


    --生星Tab
    GuideRes.pathlist["HM_UpStarT"]         = { page = "HeroMgr", path = {2,"Data/Art/Layout/hero.layout","hero_root/panel_hero/panel_tabs/tabs/star"}}
    --升星
    GuideRes.pathlist["HM_UpStar"]          = { page = "HeroMgr", path = {2,"Data/Art/Layout/hero.layout","hero_root/panel_hero/panel_right/con_hero/panel_star/panel_elevate/panel_btns/ui_btn_yellow/btn"}} 
    --生阶
    GuideRes.pathlist["HM_UpLevel"]         = { page = "HeroMgr", path = {2,"Data/Art/Layout/hero.layout","hero_root/panel_hero/panel_right/con_hero/panel_star/panel_elevate/panel_btns/ui_btn_blue/btn"}} 
    --觉醒Tab
    GuideRes.pathlist["HM_UpAwakeT"]        = { page = "HeroMgr", path = {4,GuideRes.funclist["HM_UpAwakeT"]}}
    --觉醒
    GuideRes.pathlist["HM_UpAwake"]         = { page = "HeroMgr", path = {2,"Data/Art/Layout/hero_awake.layout","layout/root/panel_costs/1/btn_confirm/btn"}} 
    --晋升Tab
    GuideRes.pathlist["HM_UpOfficialT"]     = { page = "HeroMgr", path = {4,GuideRes.funclist["HM_UpOfficialT"]}}
    --晋升
    GuideRes.pathlist["HM_UpOfficial"]      = { page = "HeroMgr", path = {2,"Data/Art/Layout/hero_official.layout","layout/root/icon_jg/item/common_item/btn"}} 
    --升级Tab
    GuideRes.pathlist["HM_UpGradeT"]        = { page = "HeroMgr", path = {2,"Data/Art/Layout/hero.layout","hero_root/panel_hero/panel_left/panel_lv/btn_lv"}}
    --升级T
    GuideRes.pathlist["HM_UpGrade"]         = { page = "HeroLvUpgradeView", path = {3,GuideRes.funclist["HM_UpGrade"]}}
    --升级返回
    GuideRes.pathlist["HM_UGBack"]          = { page = "HeroLvUpgradeView", path = {3,GuideRes.funclist["HM_UGBack"]}}
    --技能
    GuideRes.pathlist["HM_Skill"]           = { page = "HeroMgr", path = {2,"Data/Art/Layout/hero.layout","hero_root/panel_hero/panel_tabs/tabs/skill"}}
    --强化5次
    GuideRes.pathlist["HM_Stren5"]          = { page = "EquipmentMgr", path = {2,"Data/Art/Layout/equipment_strength.layout","layout/root/panel_btns/btn_five/btn"}}
    --宝物强化Tab
    GuideRes.pathlist["CG_TreasureT"]       = { page = "EquipmentMgr", path = {4,GuideRes.funclist["CG_TreasureT"]}} 
    --宝物强化自动添加
    GuideRes.pathlist["CG_TreasureA"]       = { page = "EquipmentMgr", path = {2,"Data/Art/Layout/treasure_strength.layout","layout/root/btn_add/btn"}}
    --宝物强化
    GuideRes.pathlist["CG_TreasureC"]       = { page = "EquipmentMgr", path = {2,"Data/Art/Layout/treasure_strength.layout","layout/root/btn_strength/btn"}}
    --宝物精炼Tab
    GuideRes.pathlist["CG_TreasureJT"]      = { page = "EquipmentMgr", path = {4,GuideRes.funclist["CG_TreasureJT"]}} 
    --宝物精炼
    GuideRes.pathlist["CG_TreasureJL"]      = { page = "EquipmentMgr", path = {2,"Data/Art/Layout/treasure_awake.layout","layout/root/panel_costs/btn_awake/btn"}}
    --合成Tab
    GuideRes.pathlist["CG_CompsT"]          = { page = "EquipmentMgr", path = {4,GuideRes.funclist["CG_CompsT"]}} 
    --合成
    GuideRes.pathlist["CG_Comps"]           = { page = "EquipmentMgr", path = {2,"Data/Art/Layout/equipment_merge.layout","layout/root/panel_costs/btn_merge/btn"}}
    --精炼Tab
    GuideRes.pathlist["CG_JingT"]           = { page = "EquipmentMgr", path = {4,GuideRes.funclist["CG_JingT"]}} 
    --精炼
    GuideRes.pathlist["CG_Jing"]            = { page = "EquipmentMgr", path = {2,"Data/Art/Layout/equipment_refine.layout","layout/root/btn_up/btn"}}
    --装备返回
    GuideRes.pathlist["CG_BackBtn"]         = { page = "EquipmentMgr", path = {3,GuideRes.funclist["BACK_BTN"]}}
    --技能升级
    GuideRes.pathlist["HM_SkillUp"]         = { page = "HeroMgr",      path = {3,GuideRes.funclist["HM_SkillUp"]}} 
    --装备1
    GuideRes.pathlist["HM_Equip1"]          = { page = "HeroMgr",      path = {2,"Data/Art/Layout/hero_equip.layout","layout/root/panel_icons/1/item/common_item/btn"}}
    --宝物+号
    GuideRes.pathlist["HM_TreasureAdd"]     = { page = "HeroMgr",      path = {2,"Data/Art/Layout/hero_equip.layout","layout/root/panel_icons/5/item/common_item/btn"}}
    --第一个宝物
    GuideRes.pathlist["HM_TreasureSelect"]  = { page = "TreasureSelectView", path = {3,GuideRes.funclist["HM_TreasureSelect"]}}
    --装备宝物
    GuideRes.pathlist["HM_TreasureUse"]     = { page = "TreasureSelectView", path = {3,GuideRes.funclist["HM_TreasureUse"]}}
    --宝物1
    GuideRes.pathlist["HM_Treasure1"]       = { page = "HeroMgr",      path = {2,"Data/Art/Layout/hero_equip.layout","layout/root/panel_icons/5/item/common_item/btn"}}
    --养成返回
    GuideRes.pathlist["HM_BackBtn"]         = { page = "HeroMgr",      path = {3,GuideRes.funclist["BACK_BTN"]}}
    --阵容返回
    GuideRes.pathlist["HCM_BackBtn"]        = { page = "HeroCardMgr",  path = {3,GuideRes.funclist["BACK_BTN"]}}
    --布阵返回
    GuideRes.pathlist["HFM_BackBtn"]        = { page = "HeroFormationMgr", path = {3,GuideRes.funclist["BACK_BTN"]}}
    --未招募
    GuideRes.pathlist["HCM_WZM"]            = { page = "HeroCardMgr",      path = {2,"Data/Art/Layout/hero_card.layout","Layout_hero_card/panel_hero_card/panel_lantern/tab_species/tbtn_equipment"}}
    --碎片合成
    GuideRes.pathlist["HM_SPHC"]            = { page = "UINewHeroView",    path = {3,GuideRes.funclist["HM_SPHC"]}}
    --布阵队伍2
    GuideRes.pathlist["HM_DW2"]             = { page = "HeroFormationMgr", path = {4,GuideRes.funclist["HM_DW2"]}}
    --点击战车"+"
    GuideRes.pathlist["HM_CarAdd"]          = { page = "HeroFormationMgr",  path = {2,"Data/Art/Layout/hero_formation_new.layout","layout_hero_formation/panel_duiwu/panel_chariot/btn"}}
    --装备战车
    GuideRes.pathlist["HM_CarUse"]          = { page = "ChariotSelectView", path = {3,GuideRes.funclist["HM_CarUse"]}}

--征战(campaign:CG)
    --兵器冢
    GuideRes.pathlist["CG_BQZ"]             = { page = "CampaignEntranceMgr", path = {1,1,"Data/Art/Layout/campaign_entrance.layout","Layout_campaign_entrance/img_bg/panel_box/box_campaign",0,"btn_img"}}
    --兵器冢-挑战
    GuideRes.pathlist["CG_Chlg"]            = { page = "EquipmentReplicaMgr", path = {2,"Data/Art/Layout/equipmentReplica.layout","Layout_equipmentReplica/img_bg/ui_btn_hy/btn"}}
    --兵器冢返回
    GuideRes.pathlist["CG_Back"]            = { page = "EquipmentReplicaMgr", path = {3,GuideRes.funclist["BACK_BTN"]}}
    --征战返回
    GuideRes.pathlist["CG_ZZBack"]          = { page = "CampaignEntranceMgr", path = {3,GuideRes.funclist["BACK_BTN"]}}

--皇城 
    --点击九品官位
    GuideRes.pathlist["HC_DJJPGW"]          = { page = "EmperorCityMgr",       path = {4,GuideRes.funclist["HC_DJJPGW"]}}
    --点击武将1
    GuideRes.pathlist["HC_DJWJ1"]           = { page = "EmperorCityChallenge", path = {3,GuideRes.funclist["HC_DJWJ1"]}} 
    --点击出击
    GuideRes.pathlist["HC_DJCJ"]            = { page = "EmperorBattleInfo",    path = {3,GuideRes.funclist["HC_DJCJ"]}}  
    --皇城返回
    GuideRes.pathlist["HC_BackBtn"]         = { page = "EmperorCityMgr",       path = {3,GuideRes.funclist["BACK_BTN"]}}
    
--战车
    --点击铸造一次
    GuideRes.pathlist["ZC_ZZYC"]            = { page = "WorkShopMgr",          path = {2, "Data/Art/Layout/chariot_cast.layout","Layout/panel_normal/panel_btns/panel_btn_1/btn_cast/btn"}}
    --点击确定铸造
    GuideRes.pathlist["ZC_ZZQD"]            = { page = "UIDialogBox",          path = {3,GuideRes.funclist["UDR_OKBtn"]}}
    --铸造结果领取
    GuideRes.pathlist["ZC_LQZC"]            = { page = "SacrificeRewardsView", path = {2, "Data/Art/Layout/chariot_cast.layout","Layout_red/panel_reward/btn_left"}}
    --铸造返回
    GuideRes.pathlist["ZC_BackBtn"]         = { page = "WorkShopMgr",          path = {3,GuideRes.funclist["BACK_BTN"]}}

--战役
    --拖动头像
    GuideRes.pathlist["DRAG_ARMY1"]         = {path = {3,GuideRes.funclist["DRAG_ARMY1"]}}
    --拖动头像
    GuideRes.pathlist["DRAG_ARMY2"]         = {path = {3,GuideRes.funclist["DRAG_ARMY2"]}}
    --点击城池
    GuideRes.pathlist["TOUCH_CITY"]         = {path = {4}}
    --观战
    GuideRes.pathlist["WATCH_BTL"]          = {path = {3,GuideRes.funclist["WATCH_BTL"]}}
    --募兵
    GuideRes.pathlist["FULL_HP"]            = {path = {3,GuideRes.funclist["FULL_HP"]}}
    --出击
    GuideRes.pathlist["ATK_ARMY"]           = {path = {3,GuideRes.funclist["ATK_ARMY"]}}

--战斗(path 特殊,内容由战斗提供)
    --释放技能
    GuideRes.pathlist["BTL_SKILL"]          = {path = {}}
    --剧情观战
    GuideRes.pathlist["STORY_WATCH"]        = {path = {}}
end
