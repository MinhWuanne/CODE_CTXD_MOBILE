PFogMgr = PFogMgr or {}
PFogMgr.__name = "PFogMgr"

--迷雾解锁顺序
PFogMgr.UNLOCK_ORDER = {[1] = {1,2,3},[2] = {4,5,6,7}}
--解锁迷雾聚焦的城市ID
PFogMgr.UNLOCK_CITY  = {702,703,705,707,709,710,712} 

PFogMgr.FOGIN  = 1 --迷雾内聚
PFogMgr.FOGOUT = 2 --迷雾外扩

--初次进入游戏
PFogMgr.isfirst = true

function PFogMgr.Init()
    --迷雾配置列表
    PFogMgr.fogcfg  = PFogMgr._GetFogList()
    --迷雾基础数据
    PFogMgr.fogmaps = PFogCfg[PGroupMgr.GetWarIdx()]
    --是否战胜迷雾
    PFogMgr.ispass  = false
    --是否初始化完毕
    PFogMgr.isinit  = false
    --迷雾是否打完
    PFogMgr.isover  = false
    --上次攻打迷雾ID
    PFogMgr.lfogid  = nil
    --当前迷雾view
    PFogMgr.curfog  = nil
    --返回定位
    PFogMgr.isback  = false
end

function PFogMgr.Free()
    PFogMgr._FreeFogAction()
    PFogMgr.FreeFogList()
    PFogMgr.curfog  = nil
    PFogMgr.lfogid  = nil
    PFogMgr.fogcfg  = nil
    PFogMgr.fogmaps = nil
    PFogMgr.ispass  = false
    PFogMgr.isinit  = false
    PFogMgr.isover  = false
    PFogMgr.isfirst = true
end

function PFogMgr.Start()
    --迷雾buf列表 
    PFogMgr.foglist        = {}
end

function PFogMgr.Over()
    PFogMgr._FreeFogAction()
    PFogMgr.FreeFogList()
end

function PFogMgr.UpdatePos()
    if PFogMgr.isinit == false then return end
    for k,fogatk in pairs(PFogMgr.foglist) do
        fogatk:UpdatePos()
    end
end

---------------------------------------------

--初始化迷雾信息列表
function PFogMgr.InitFogList(data)
    --0.网络重连
    PFogMgr.FreeFogList()

    --1.迷雾通关
    if table.nums(data) == 0 then
        PFogMgr.isover = true
        PFogMgr.InitPos(true)
        print("XP:迷雾通关")
        return 
    end

    --2.迷雾未通关
    local fogdata  = data[1]
    PFogMgr.curfog = fogdata
    PFogMgr.InitPos(PFogMgr.GetFogId() == 0)
    PFogMgr.fogactor = PFogMgr._CreatFogAction()

    local cotinue = false 
    local idxs = PFogMgr.UNLOCK_ORDER[PGroupMgr.GetWarIdx()]
    for idx,fogid in ipairs(idxs) do
        if fogid == fogdata.fogId then
            local posdata  = PFogMgr.fogmaps[fogid]
            fogdata.atkpos = posdata.ftpos  --攻击
            fogdata.cdpos  = posdata.child  --迷雾
            fogdata.mpos   = posdata.mpos   --小迷雾
            fogdata.state = true
            PFogMgr.foglist[fogid] = PFogAtkModel.new(fogdata)
            cotinue = true
        end
        if cotinue and not PFogMgr.foglist[fogid] then
            fogdata.state = false

            local fogdata  = {}
            local posdata  = PFogMgr.fogmaps[fogid]
            fogdata.atkpos = posdata.ftpos  
            fogdata.cdpos  = posdata.child
            fogdata.mpos   = posdata.mpos   
            PFogMgr.foglist[fogid] = PFogAtkModel.new(fogdata)
        end
    end

    PFogMgr.isinit = true

    PFogMgr.UpdatePos()
    PFogMgr.UpdateFogAction()
end

--销毁迷雾信息列表
function PFogMgr.FreeFogList()
    PFogMgr.isinit = false

    if PFogMgr.foglist then
        for k,v in pairs(PFogMgr.foglist) do
            v:Free()
        end
    end
    PFogMgr.foglist = {}
end

--推送:通关进度
function PFogMgr.RecvFogPush(data)
    PFogMgr.ispass = true
    PFogMgr.lfogid = PFogMgr.curfog.fogId
    
end

--推送:迷雾状态发生变化(升级)
function PFogMgr.RecvFogUpdatePush(data)
    if PageMgr.IsInPreWarScene() and data ~= nil then
        local posdata  = PFogMgr.fogmaps[data.fogId]
        if posdata ~= nil then
            data.atkpos = posdata.ftpos  
            data.cdpos  = posdata.child
            data.state  = true

            local fogatk = PFogMgr.foglist[data.fogId]
            if fogatk then
                fogatk:UpdateData(data)
                fogatk:SetUIState(true)
            end
            if PFogMgr.curfog then
                PFogMgr.lfogid = PFogMgr.curfog.fogId
            end
            PFogMgr.curfog = data
        end
    end
end


---------------------------------------------

--初始化迷雾动画
function PFogMgr._GetFogList()
    local list = {}
    local foglist = Config.GetData("camp_fog")
    for k,fog in pairs(foglist) do
        table.insert(list,fog)
    end
    return list
end

--初始化迷雾动画
function PFogMgr._CreatFogAction()
    local action = display.newAction()
    action:NotReleaseByParent()
    action:SetLocalPos(cc.pAdd(cc.pMul(PViewMgr.GetMapPos(),-1),PViewMgr.DsnC))
    action:SetLocalScale(cc.p(1.5,1.5))
    action:SetRenderLayer(2)
    PViewMgr.FogNd:AddChild(action)
    return action
end

--销毁迷雾动画
function PFogMgr._FreeFogAction()
    if PFogMgr.fogactor then
        PFogMgr.fogactor:LeaveParent()
        PFogMgr.fogactor:UnActive()
        PFogMgr.fogactor = nil
    end
end

--执行迷雾的动作:action:"IN" 内聚 "OUT" 外散
function PFogMgr.PlayFogAction(action)
    if not PFogMgr.fogactor then return end
    PFogMgr.fogactor:Show()
    PFogMgr.fogactor:SetFileInfo("Data/Art/Action/city/effect.action")
    if action == PFogMgr.FOGIN then
        PFogMgr.fogactor:SetAction("fog_appear")
        PFogMgr.fogactor:Play()
        return
    end
    if action == PFogMgr.FOGOUT then
        PFogMgr.fogactor:SetAction("fog_dispel")
        PFogMgr.fogactor:AddEventLua(Evt.Evt_Core_Action_Over,PFogMgr._FreeFogAction)
        PFogMgr.fogactor:Play()
        return
    end
end

--更新解锁迷雾
function PFogMgr.UpdateFogAction()
    --没有通关迷雾
    if PFogMgr.ispass == false then 
        GuideMgr.CheckShow() 
        return 
    end

    local storyId = PFogMgr.GetFogStroy(PFogMgr.GetFogId()) 
    if storyId then
        StoryMgr.Show(storyId, GuideMgr.CheckShow)
    else
        GuideMgr.CheckShow()
    end
    PFogMgr.PlayFogAction(PFogMgr.FOGOUT)
end

--初始化迷雾位置 isover:是否完成所有的迷雾
function PFogMgr.InitPos(isover)
    if PageMgr.IsInWorldPveMgr() == true then
        PFogMgr.isback = false
        if PFogMgr.isfirst == true or isover == true or PlayerData.player_lv > 15 then
            PFogMgr.isfirst = false
            local cityId = GroupMgr.GetWarIdx() == 1 and 701 or 707
            PViewMgr.MoveTo(PRoadMgr.GetCityPos(cityId),true)
        else
            local fogid = PFogMgr.lfogid or PFogMgr.GetFogId()
            local cityId = PFogMgr.UNLOCK_CITY[fogid]
            local pos    = PRoadMgr.GetCityPos(cityId)
            PViewMgr.MoveTo(cc.pAdd(cc.p(-100,-100),pos),true)
        end
    else
        PFogMgr.isback = true
    end
end


function PFogMgr.Intent()
    if PFogMgr.isback == true then
        if PFogMgr.isover == true then
            PFogMgr.InitPos(true)
        else
            PFogMgr.InitPos(PFogMgr.GetFogId() == 0)
        end
    end
end
--获取迷雾名称
function PFogMgr.GetFogName(fogid)
    for key, value in pairs(PFogMgr.fogcfg) do
        if tostring(fogid) == value.id then
            return value.name
        end
    end
    return nil
end

--获取迷雾剧情
function PFogMgr.GetFogStroy(fogid)
    local fid = tostring(fogid)
    for key, fog in pairs(PFogMgr.fogcfg) do
        if fid == fog.id then
            if fog.dialogue then
                return fog.dialogue
            end
        end
    end
    return nil
end

--获取迷雾战mark
function PFogMgr.GetFogMWZ()
    local mark = display.newFrame()
    mark:NotReleaseByParent()
    mark:SetFileInfo("Data/Art/UI_new/world/world_map.plist") 
    mark:SetFrame("shijie_map_icon_zhandou")
    return mark
end

--获取迷雾攻击点位置
function PFogMgr.GetFogAtkPos()
    return PFogMgr.atkpos
end

--获取当前世界迷雾列表
function PFogMgr.GetWFogList()
    return PFogMgr.foglist
end

--获取引导迷雾点矩形区域和点击事件
function PFogMgr.GetBtnRectAndClickFunc()
    local fogatk = PFogMgr.foglist[PFogMgr.GetFogId()]
    local func   = function() fogatk:OnClick() end
    return PViewMgr.GetNodeWldPos(fogatk:GetATKBtn()),func
end

--设置迷雾攻击点位置
function PFogMgr.SetFogAtkPos(pos)
    PFogMgr.atkpos = pos
end

--获取当前迷雾进度
function PFogMgr.GetFogId()
    if PFogMgr.curfog then
        return PFogMgr.curfog.fogId
    else
        return 0
    end
end

-- 判断城市是否在迷雾下方
function PFogMgr.IsCityInFog(cityId)
    if PFogMgr.isover then return false end

    function GetCityId(fogid)
        for k, v in pairs(PFogMgr.fogcfg) do
            if tostring(fogid) == v.id then
                local str = v.city_id
                return string.split(str, ',')
            end
        end
        return {}
    end

    for fogId, wfog in pairs(PFogMgr.foglist) do
        local cids = GetCityId(fogId)
        for key, cid in pairs(cids) do
            if tostring(cityId) == cid then
                return true
            end
        end
    end
    return false
end

--第一个迷雾是否通过
function PFogMgr.IsPassFirstFog()
    return PFogMgr.UNLOCK_ORDER[GroupMgr.GetWarIdx()] ~= PFogMgr.GetFogId()
end

--定位当前可攻击的迷雾
function PFogMgr.LocateFogAtk()
    local wfog = PFogMgr.foglist[PFogMgr.GetFogId()]
    if wfog == nil then return end
    PViewMgr.MoveTo(wfog:GetLocalPos(), false,function ()
        GuideMgr.CheckShow()
        PFogMgr.ShowSoftGuide()
    end)
end

--关闭当前攻击的软引导
function PFogMgr.CloseSoftGuide()
    print("XP:PFogMgr.GetFogId()--"..PFogMgr.GetFogId())
    local fogatk = PFogMgr.foglist[PFogMgr.GetFogId()]
    if fogatk then
        fogatk:CloseGuide()
    end
end

--显示当前当前攻击的软引导
function PFogMgr.ShowSoftGuide()
    local fogatk = PFogMgr.foglist[PFogMgr.GetFogId()]
    if fogatk then
        fogatk:ShowGuide()
    end
end

--获取当前国家的都城
function PFogMgr.IsPassFog6()
    print("XP:PFogMgr.GetFogId()--"..PFogMgr.GetFogId())
    return PFogMgr.GetFogId() > 6
end

--获取当前国家的都城
function PFogMgr.GetCapital()
    return 701
end

-- cfg Tools
function PFogMgr._MakeCfg()
    local map_ui = wolf.UnitUIMgr:GetUIData("Data/Game/Map/campaign2.layout", false)
    local fog_ui = map_ui:GetChildByName("Fog_layout", true)
    local fog_nb = fog_ui:GetChildNum()
    for var = 0, fog_nb-1 do

        local fog_area = fog_ui:GetChildAt(var)
        local fog_name = tonumber(fog_area:GetNodeName())
        local frg_numb = fog_area:GetChildNum()

        PFogMgr.fogmaps[fog_name] = {}
        PFogMgr.fogmaps[fog_name]["pos"]   = cc.p(fog_area:GetPosX(), fog_area:GetPosY())
        PFogMgr.fogmaps[fog_name]["child"] = {}
        
        for i = 0, frg_numb-1 do
            local frag = fog_area:GetChildAt(i)
            local pos1 = cc.p(frag:GetPosX(), frag:GetPosY())
            local pos2 = cc.p(pos1.x+frag:GetWidth()/2, pos1.y+frag:GetHeight()/2)

            if "pos" == frag:GetNodeName() then
                PFogMgr.fogmaps[fog_name]["ftpos"]      = pos2
            elseif "pos1" == frag:GetNodeName() then
                PFogMgr.fogmaps[fog_name]["mpos"]       = pos1
            else
                PFogMgr.fogmaps[fog_name]["child"][i+1] = pos1
            end
        end
    end
    LuaLog(PFogMgr.fogmaps)
end
