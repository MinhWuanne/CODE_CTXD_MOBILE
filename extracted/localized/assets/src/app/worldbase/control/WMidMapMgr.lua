--全屏地图
WMidMapMgr = tableEx("WMidMapMgr",WMidMapMgr)
WMidMapMgr.__name = "WMidMapMgr"
WMidMapMgr.active = false

local MENU_CITY,MENU_BASE = 1,2
local path = "Data/Art/Layout/world_midmap.layout"

--世界坐标转小地图坐标
local function WLD_MID_POS(pos)
   return cc.p(pos.x/WCoe.MAP_BIG_MID.x,pos.y/WCoe.MAP_BIG_MID.y)
end

function WMidMapMgr.Init()
end

function WMidMapMgr.Start() 
    --1.是否激活
    WMidMapMgr.active   = true
    --2.城市列表
    WMidMapMgr.citylist = {}
    WMidMapMgr.firelist = {}
    WMidMapMgr.armylist = {}
    WMidMapMgr.evtlist  = {}
    WMidMapMgr.tasklist = {}
    WMidMapMgr.cvlist   = {}
    WMidMapMgr.jshllist = {}
    WMidMapMgr.sdzlist  = {}
    WMidMapMgr.mwzlist  = {}
    WMidMapMgr.tjxrlist = {}
    --3.当前选中
    WMidMapMgr.select   = MENU_BASE

    WMidMapMgr.mapnode  = nil


    WMidMapMgr.rootview = wolf.UnitUIMgr:GetInstance():GetUI(path, true)
    WMidMapMgr.rtmap    = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmap/mini_map") 
    WMidMapMgr.pnbtl    = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmap/pnbtl") 
    WMidMapMgr.pncity   = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmap/pncity") 
    WMidMapMgr.ivrect   = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmap/mini_rect") 
    WMidMapMgr.pnjshl   = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmap/pnbtl/pnjshl") 
    WMidMapMgr.pnsdz    = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmap/pnbtl/pnsdz") 
    WMidMapMgr.pnmwz    = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmap/pnbtl/pnsdz") 
    WMidMapMgr.pnhjrw   = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmap/pnbtl/pnhjrw") 

    --返回
    WMidMapMgr.bkbtn = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmenu/backbtn") 
    WMidMapMgr.bkbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,PageMgr.Back)

    --战况
    WMidMapMgr.fightbtn   = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmenu/fightbtn") 
    WMidMapMgr.cvlist[MENU_BASE]  = wolf.UnitUIMgr:GetUINode(WMidMapMgr.fightbtn, "ivcover") 
    WMidMapMgr.fightbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        WMidMapMgr.select = MENU_BASE
        WMidMapMgr.cvlist[MENU_BASE]:Hide()
        WMidMapMgr.cvlist[MENU_CITY]:Show()
        WMidMapMgr.ShowBattle()
    end)

    --城市
    WMidMapMgr.citybtn   = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmenu/citybtn") 
    WMidMapMgr.cvlist[MENU_CITY] = wolf.UnitUIMgr:GetUINode(WMidMapMgr.citybtn, "ivcover") 
    WMidMapMgr.citybtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        WMidMapMgr.select = MENU_CITY
        WMidMapMgr.cvlist[MENU_CITY]:Hide()
        WMidMapMgr.cvlist[MENU_BASE]:Show()
        WMidMapMgr.ShowCity()
    end)

    --分享
    WMidMapMgr.pnshare   = wolf.UnitUIMgr:GetUINode(WMidMapMgr.rootview, "rootview/pnmenu/pnshare") 
    WMidMapMgr.pnshare:SetVisible(SdkMgr.CallGetShareEnable())

    WMidMapMgr.sharebtn = wolf.UnitUIMgr:GetUINode(WMidMapMgr.pnshare, "sharebtn") 
    WMidMapMgr.sharebtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        WMiniMgr.ReturnMapNode()
        --
        PageMgr.OpenView("src.app.share.view.ShareView", Common.Pack(nil), Common.Pack(1, nil), false)
    end)

    WMidMapMgr.ShowBattle()
    UICloudMgr.Show(WMidMapMgr.rootview)

    WMidMapMgr.cvlist[MENU_BASE]:Hide()
    WMidMapMgr.cvlist[MENU_CITY]:Show()
end

function WMidMapMgr.UpdatePos()
end

function WMidMapMgr.Over()
    WMidMapMgr.FreeNode()
end

function WMidMapMgr.Free()
    WMidMapMgr.FreeNode()
end

function WMidMapMgr.FreeNode()
    for k,wname in pairs(WMidMapMgr.citylist) do
        WPoolMgr.ReturnName(wname)
    end
    WMidMapMgr.citylist = {}
    for k,wname in pairs(WMidMapMgr.firelist) do
        WPoolMgr.ReturnFire(wname)
    end
    WMidMapMgr.RemoveJshlMarks()
    WMidMapMgr.RemoveMWZMarks()
    WMidMapMgr.RemoveTJXRMarks()
    WHjrwMgr.FreeMarkList2()
    WZybdMgr.FreeMarkList2()
    WJjbhMgr.FreeMarkList2()
    WYsbdMgr.FreeMarkList2()
    WZdrwMgr.FreeMarkList2()
    WMidMapMgr.firelist = {}
    WMidMapMgr.citylist = {}
    WMidMapMgr.evtlist  = {}

    WMiniMgr.ReturnMapNode()
    WMidMapMgr.active  = false
    WMidMapMgr.mapnode = nil
    WMidMapMgr.select  = nil
    wolf.UnitUIMgr:GetInstance():RemoveUI(path)
end

--战况显示(默认显示)
function WMidMapMgr.ShowBattle()
    WMidMapMgr.pnbtl:Show()
    WMidMapMgr.pncity:Hide()
    if WMidMapMgr.mapnode then 
        WMidMapMgr.mapnode:Show()
    end

    -- 1.3个国家的势力范围
    WMidMapMgr.InitMidMap()
    -- 2.处于战斗中的城池
    WMidMapMgr.InitFightFire()
    -- 3.玩家3个部队的位置
    WMidMapMgr.InitMyArmy()
    -- 4.城池事件
    WMidMapMgr.InitCityEvt()
    -- 5.国家任务
    WMidMapMgr.InitNationTask()
    -- 6.军师号令
    WMidMapMgr.InitJshlMarks()
    -- 8.迷雾战
    WMidMapMgr.AddMWZMark(WFogMgr.GetFogAtkPos())
    -- 9.天降祥瑞
    WMidMapMgr.InitTJXRMarks()
    -- 10.红将任务
    WHjrwMgr.InitMarkList2(WMidMapMgr.pnhjrw)
    -- 11.资源部队
    WZybdMgr.InitMarkList2(WMidMapMgr.pnhjrw)
    -- 12.废墟城池
    WJjbhMgr.InitMarkList2(WMidMapMgr.pnhjrw)
    -- 14.押送部队
    WYsbdMgr.InitMarkList2(WMidMapMgr.pnhjrw)
    -- 15.组队任务
    WZdrwMgr.InitMarkList2(WMidMapMgr.pnhjrw)
end

--初始化地图(会自动更新)
function WMidMapMgr.InitMidMap()
    if WMidMapMgr.mapnode then
        WMiniMgr.ReturnMapNode()
        WMidMapMgr.mapnode = nil
    end
    WMidMapMgr.mapnode  = WMiniMgr.GetMapNode()
    WMidMapMgr.mapnode:LeaveParent()
    WMidMapMgr.mapnode:SetLocalScale(WCoe.MAP_MID_SML)
    WMidMapMgr.rtmap:AddChild(WMidMapMgr.mapnode)
    WMidMapMgr.rtmap:AddEventLua(Evt.Evt_Core_UI_TouchArea_Rect, function(evt_data)
        local pos    = evt_data:GetData_pos()
        local maxpos = TouchMgr.GetMaxPoint()
        TouchMgr.SetOffSet(cc.p(pos.x*(-maxpos.x),pos.y*(-maxpos.y)))

        local offset = TouchMgr.GetOffSet()
        local xs,ys = math.abs(offset.x/maxpos.x), math.abs(offset.y/maxpos.y)
        WMidMapMgr.ivrect:SetLocalPos(cc.p(xs*(WPix.MAP_MID_W-127),ys*(WPix.MAP_MID_H-87)-4))
        PageMgr.Back()
    end)

    local offset = TouchMgr.GetOffSet()
    local maxpos = TouchMgr.GetMaxPoint()
    local xs,ys = math.abs(offset.x/maxpos.x), math.abs(offset.y/maxpos.y)
    WMidMapMgr.ivrect:SetLocalPos(cc.p(xs*(WPix.MAP_MID_W-127),ys*(WPix.MAP_MID_H-87)-4))
    WMidMapMgr.rtmap:SetTouchRect(xs,ys)
end

--初始化战火
function WMidMapMgr.InitFightFire()
    local pnfire = wolf.UnitUIMgr:GetUINode(WMidMapMgr.pnbtl, "pnfire") 
    if table.GetN(WMidMapMgr.firelist) == 0 then
        for var, wcity in pairs(WCityMgr.citylist) do
            if wcity:IsFire() then
                local fireview = WPoolMgr.BorrowFire(pnfire)
                fireview:SetLocalPos(WLD_MID_POS(wcity.data.pos))
                fireview:SetAction("fire")
                fireview:Play()
                WMidMapMgr.firelist[wcity.data.id] = fireview
            end
        end
    end
end

--更新战火
function WMidMapMgr.UpdateFightFire(cityid,state)
    if WMidMapMgr.active == false or WMidMapMgr.select ~= MENU_BASE then return end

    if WMidMapMgr.firelist[cityid] == nil then
        if state == WTag.CITY_FIGHT then
            local pnfire = wolf.UnitUIMgr:GetUINode(WMidMapMgr.pnbtl, "pnfire") 
            local fireview = WPoolMgr.BorrowFire(pnfire)
            local wcity = WCityMgr.GetCityById(cityid)
            fireview:SetLocalPos(WLD_MID_POS(wcity.data.pos))
            fireview:Play()
            WMidMapMgr.firelist[wcity.data.id] = fireview
        end
    else
        if state == WTag.CITY_PEACE then
            local fireview = WMidMapMgr.firelist[cityid]
            if fireview then
                WPoolMgr.ReturnFire(fireview)
                WMidMapMgr.firelist[cityid] = nil
            end
        end
    end
end

--初始化部队
function WMidMapMgr.InitMyArmy()
    WMidMapMgr.pnarmy = wolf.UnitUIMgr:GetUINode(WMidMapMgr.pnbtl, "pnarmy") 
    if table.GetN(WMidMapMgr.armylist) == 0 then
        local list = WArmyMgr.GetArmyList()
        for k,warmy in pairs(list) do
            local uiarmy = wolf.UnitUIMgr:CreateUITemplate("world_map_army", true)
            local ivicon = wolf.UnitUIMgr:GetUINode(uiarmy, "icon_clip/iv_icon")

            UIicon.SetIcon(ivicon,102,warmy.data.mainGeneralPic)
            local pos =  WArmyMgr.GetLocalPos(warmy.data.id)
            if pos then
                uiarmy:SetLocalPos(cc.p(pos.x/WCoe.MAP_BIG_MID.x-20,pos.y/WCoe.MAP_BIG_MID.y-20))
            end
            WMidMapMgr.pnarmy:AddChild(uiarmy)
            WMidMapMgr.armylist[warmy.data.id] = uiarmy

            local bgnum  = wolf.UnitUIMgr:GetUINode(uiarmy, "bgnum")
            local idlist = WArmyMgr.GetArmyIdsByCityId(warmy.data.areaId)
            local idnum  = table.GetN(idlist)
            bgnum:SetVisible(idnum > 1)
            if idnum > 1 then
                wolf.UnitUIMgr:GetUINode(uiarmy, "bgnum/lbnum"):SetTextStr("X"..idnum)
            end
        end
    end
end

--更新部队
function WMidMapMgr.UpdateMyArmy(id,pos)
    if WMidMapMgr.active == false or WMidMapMgr.select ~= MENU_BASE then return end

    local uiarmy = WMidMapMgr.armylist[id]
    if uiarmy then
        local bgnum  = wolf.UnitUIMgr:GetUINode(uiarmy, "bgnum")
        local army   = WArmyMgr.GetArmyDataById(id)
        local idlist = WArmyMgr.GetArmyIdsByCityId(army.areaId)
        local idnum  = table.GetN(idlist)
        bgnum:SetVisible(idnum > 1)
        if idnum > 1 then
            wolf.UnitUIMgr:GetUINode(uiarmy, "bgnum/lbnum"):SetTextStr("X"..idnum)
        end

        local parent = uiarmy:GetParent()
        uiarmy:LeaveParent()
        parent:AddChild(uiarmy)
        uiarmy:SetLocalPos(cc.p(pos.x/WCoe.MAP_BIG_MID.x-20,pos.y/WCoe.MAP_BIG_MID.y-20))
    else
        print("warning:not find this army "..id)
    end
end

--初始化城池事件
function WMidMapMgr.InitCityEvt()
    WMidMapMgr.pnevt = wolf.UnitUIMgr:GetUINode(WMidMapMgr.pnbtl, "pnevt") 
    if table.GetN(WMidMapMgr.evtlist) == 0 then
        local list = WEvtMgr.GetEvtList()
        for k,wevt in pairs(list) do
            local uievt = wolf.UnitUIMgr:CreateUITemplate("world_map_evt", true)
            local ivIcon = wolf.UnitUIMgr:GetUINode(uievt, "ivIcon")
            if wevt.data.type == WTag.XSRW_EVT or wevt.data.type == WTag.BFMS_EVT or wevt.data.type == WTag.SJBS_EVT then
                ivIcon:SetImageFileInfo("Data/Art/UI_new/pic_hero_120.plist")
                ivIcon:SetImageInfo(wevt.data.pic)
            elseif WTag.CFT_PHA_EVT == wevt.data.type then
                ivIcon:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
                ivIcon:SetImageInfo("icon_shengji_wujiang")
                ivIcon:SetLocalScale(cc.p(1.4,1.4))
            elseif WTag.CFT_TOK_EVT == wevt.data.type then
                ivIcon:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
                ivIcon:SetImageInfo("icon_junling_zhaobingling")
            elseif WTag.CFT_BUF_EVT == wevt.data.type then
                ivIcon:SetImageFileInfo("Data/Art/UI_new/icon_new_item.plist")
                ivIcon:SetImageInfo("icon_buff_evt")
                ivIcon:SetLocalScale(cc.p(0.5,0.5))
            else
                ivIcon:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
                ivIcon:SetImageInfo(wevt.data.pic)
            end

            local pos = WRoadMgr.GetCityPos(wevt.data.cityid)
            if pos then
                uievt:SetLocalPos(cc.p(pos.x/WCoe.MAP_BIG_MID.x-20,pos.y/WCoe.MAP_BIG_MID.y-20))
            end
            WMidMapMgr.pnevt:AddChild(uievt)
            WMidMapMgr.evtlist[wevt.data.id] = uievt
        end
    end
end

--更新城池事件
function WMidMapMgr.UpdateCityEvt(event,action)
    if WMidMapMgr.active == false or WMidMapMgr.select ~= MENU_BASE then return end
    if action == WTag.XSL_ADD then
        local uievt  = wolf.UnitUIMgr:CreateUITemplate("world_map_evt", true)
        local ivIcon = wolf.UnitUIMgr:GetUINode(uievt, "ivIcon")
        if event.type == WTag.XSRW_EVT or event.type == WTag.BFMS_EVT or event.type == WTag.SJBS_EVT then
            ivIcon:SetImageFileInfo("Data/Art/UI_new/pic_hero_120.plist")
            ivIcon:SetImageInfo(event.pic)
        elseif WTag.CFT_PHA_EVT == event.type then
            ivIcon:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
            ivIcon:SetImageInfo("icon_shengji_wujiang")
            ivIcon:SetLocalScale(cc.p(1.4,1.4))
        elseif WTag.CFT_TOK_EVT == event.type then
            ivIcon:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
            ivIcon:SetImageInfo("icon_junling_zhaobingling")
        elseif WTag.CFT_BUF_EVT == event.type then
            ivIcon:SetImageFileInfo("Data/Art/UI_new/icon_new_item.plist")
            ivIcon:SetImageInfo("icon_buff_evt")
            ivIcon:SetLocalScale(cc.p(0.5,0.5))
        else
            ivIcon:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
            ivIcon:SetImageInfo(event.pic)
        end
        

        local pos = WRoadMgr.GetCityPos(event.areaId)
        if pos then
            uievt:SetLocalPos(cc.p(pos.x/WCoe.MAP_BIG_MID.x-20,pos.y/WCoe.MAP_BIG_MID.y-20))
        end
        WMidMapMgr.pnevt:AddChild(uievt)
        WMidMapMgr.evtlist[event.id] = uievt
    else
        local uievt = WMidMapMgr.evtlist[event.id]
        if uievt then
            uievt:Hide()
            uievt:LeaveParent()
        end
        WMidMapMgr.evtlist[event.id] = nil
    end
end

--初始化城池事件
function WMidMapMgr.InitNationTask()
    local nationTask = WNTaskMgr.GetTaskList()
    if nationTask then
        WMidMapMgr.UpdateNationTask(nationTask)
    end
end

function WMidMapMgr.UpdateNationTask(nationTask)
    if WMidMapMgr.active == false or WMidMapMgr.select ~= MENU_BASE then return end

    WMidMapMgr.pntask = wolf.UnitUIMgr:GetUINode(WMidMapMgr.pnbtl, "pnnt") 
    WMidMapMgr.pntask:ClearChild()

    local function AddTag(cityid,tp)
        local wcity  = WCityMgr.GetCityById(cityid)
        local uitask = wolf.UnitUIMgr:CreateUITemplate("world_map_task", true)
        local ivtip  = wolf.UnitUIMgr:GetUINode(uitask, "ivtip")
        local lbname = wolf.UnitUIMgr:GetUINode(uitask, "name")
        local lbforce = wolf.UnitUIMgr:GetUINode(uitask, "lbforce")

        local pic,name,force = nil,nil,nil
        if tp == 1 then
            pic  = "shijie_map_icon_gong"
            name = Utils.GetString("world_map_gongzhan")..wcity.data.name 
            force = Utils.GetString("nation_task_gong")
            lbforce:SetTextTemplate("new_common")
        elseif tp == 0 then
            pic  = "shijie_map_icon_shou"
            name = Utils.GetString("world_map_shouwei")..wcity.data.name 
            force = Utils.GetString("nation_task_shou")
            lbforce:SetTextTemplate("new_common")
        elseif tp == 3 then
            pic  = "guojiarenwu_shandian_gong"
            name = Utils.GetString("world_map_gongzhan")..wcity.data.name 
            force = Utils.GetString("nation_task_gong")
            lbforce:SetTextTemplate("new_shandian_hong")
        elseif tp == 2 then
            pic  = "guojiarenwu_shandian_shou"
            name = Utils.GetString("world_map_shouwei")..wcity.data.name 
            force = Utils.GetString("nation_task_shou")
            lbforce:SetTextTemplate("new_shandian_lv")
        else
            pic  = "shijie_map_icon_man"
            name = Utils.GetString("world_map_manzuruqin")
            force = Utils.GetString("nation_task_man")
            lbforce:SetTextTemplate("new_common")
        end
        ivtip:SetImageInfo(pic)
        lbname:SetTextStr(name)
        lbforce:SetTextStr(force)

        local pos = wcity.data.pos
        uitask:SetLocalPos(cc.p(pos.x/WCoe.MAP_BIG_MID.x,pos.y/WCoe.MAP_BIG_MID.y))
        WMidMapMgr.pntask:AddChild(uitask)
    end

    if WTag.TASK_GSCC == nationTask.taskId then
        local tasks = nationTask["taskData"..nationTask.taskId].requestList
        if not tasks then return end 
        for k,v in pairs(tasks) do
            AddTag(v.areaId,v.mode)
        end
    end

    if WTag.TASK_MZRQ == nationTask.taskId then
        if nationTask.taskData3.taskState  ~= 2 then return end
        local citys = {124,224,324}
        AddTag(citys[PlayerData.force],2)
    end

    if WTag.TASK_SDGS == nationTask.taskId then
        if nationTask.taskData5.taskState ~= 2 then return end
        local turns = nationTask.taskData5.turns
        if not turns then return end 
        for k,turn in pairs(turns) do
            for k,v in pairs(turn.requestList) do
                if turn.isQuick == true then
                    AddTag(v.areaId,v.mode+2)
                else
                    AddTag(v.areaId,v.mode)
                end
            end
        end
    end
end

function WMidMapMgr.InitTJXRMarks()
    local nationTask = WNTaskMgr.GetTaskList()
    if nationTask then
        local function GetFrame(cityid)
            local pos = WRoadMgr.GetCityPos(cityid)
            local fg = display.newFrame()
            fg:SetAnchorPoint(cc.p(0, 0))
            fg:SetLocalPos(WLD_MID_POS(pos))
            fg:SetFileInfo("Data/Art/UI_new/world/world_map.plist")
            WMidMapMgr.pntask:AddChild(fg)
            return fg
        end

        if WTag.TASK_TJXR == nationTask.taskId then
            if nationTask.taskData4.taskState == 2 then
                local list = nationTask.taskData4.requestList
                if list then
                    WMidMapMgr.tjxrlist = {}
                    for k,item in pairs(list) do
                        WMidMapMgr.tjxrlist[item.areaId] = GetFrame(item.areaId)
                        local owner = WCityMgr.GetCityOwner(item.areaId)
                        WMidMapMgr.tjxrlist[item.areaId]:SetFrame("map_dian_"..owner)
                    end
                end
            else
                WMidMapMgr.RemoveTJXRMarks()
            end
        end
    end
end

function WMidMapMgr.RemoveTJXRMarks()
    for k,frame in pairs(WMidMapMgr.tjxrlist) do
        frame:LeaveParent()
        frame:UnActive()
    end
    WMidMapMgr.tjxrlist = {}
end

--城池显示
function WMidMapMgr.ShowCity()
    WMidMapMgr.pnbtl:Hide()
    WMidMapMgr.pncity:Show()
    if WMidMapMgr.mapnode then 
        WMidMapMgr.mapnode:Hide()
    end

    --1.关卡城市
    WMidMapMgr.pnname = wolf.UnitUIMgr:GetUINode(WMidMapMgr.pncity, "pnname") 
    if table.GetN(WMidMapMgr.citylist) == 0 then
        for var, wcity in pairs(WCityMgr.citylist) do
            if wcity.data.type < 5 and wcity.data.type > 1 then
                local wname = WPoolMgr.BorrowName(WMidMapMgr.pnname,10-wcity.data.type)
                local pos   = cc.p(wcity.data.pos.x/WCoe.MAP_BIG_MID.x,wcity.data.pos.y/WCoe.MAP_BIG_MID.y)
                wname:SetData(wcity.data.type,pos,wcity.data.name,wcity.data.owner)
                WMidMapMgr.citylist[wcity.data.id] = wname
            end
        end
    end
end

--城池状态变化
function WMidMapMgr.UpdateCity(cityId,owner)
    if WMidMapMgr.active == false or WMidMapMgr.select ~= MENU_CITY then return end

    local wname = WMidMapMgr.citylist[cityId]
    if wname then
        wname:SetNameColor(owner)
    end
end

--添加军师号令
function WMidMapMgr.InitJshlMarks()
    if WJshlMgr.list then
        for k,model in pairs(WJshlMgr.list) do
           WMidMapMgr.AddJshlMark(model.cid,model.tp) 
        end
    end
end

--添加军师号令
function WMidMapMgr.AddJshlMark(cityid,tp)
    if WMidMapMgr.active == false then return end
    WMidMapMgr.DelJshlMark(cityid)
    local mark = WJshlMgr.GetJshlMark(cityid,tp,1)
    WMidMapMgr.pnjshl:AddChild(mark)
    local pos = WRoadMgr.GetCityPos(cityid)
    mark:SetLocalPos(WLD_MID_POS(pos)) 
    WMidMapMgr.jshllist[cityid] = mark
end

--删除军师号
function WMidMapMgr.DelJshlMark(cityid)
    if WMidMapMgr.active == false then return end
    if WMidMapMgr.jshllist then
        local mark = WMidMapMgr.jshllist[cityid] 
        if mark then
            mark:LeaveParent()
            mark:UnActive()
        end
        WMidMapMgr.jshllist[cityid] = nil
    end
end

--删除所有军师号
function WMidMapMgr.RemoveJshlMarks()
    if WMidMapMgr.jshllist then
        for k,mark in pairs(WMidMapMgr.jshllist) do
            if mark then
                mark:LeaveParent()
                mark:UnActive()
            end
        end
    end
    WMidMapMgr.jshllist = {}
end

--添加迷雾战
function WMidMapMgr.AddMWZMark(wpos)
    WMidMapMgr.RemoveMWZMarks()
    if wpos == nil then return end

    local mark = WFogMgr.GetFogMWZ()
    WMidMapMgr.pnmwz:AddChild(mark)
    mark:SetLocalPos(cc.pAdd(WLD_MID_POS(wpos),cc.p(12,12)))
    table.insert(WMidMapMgr.mwzlist,mark)
end

--删除迷雾战
function WMidMapMgr.RemoveMWZMarks()
    if WMidMapMgr.mwzlist then
        for k,mark in pairs(WMidMapMgr.mwzlist) do
            mark:LeaveParent()
            mark:UnActive()
        end
    end
    WMidMapMgr.mwzlist = {}
end