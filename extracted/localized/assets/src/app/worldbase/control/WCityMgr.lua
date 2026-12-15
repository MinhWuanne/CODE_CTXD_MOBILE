WCityMgr = WCityMgr or {}
WCityMgr.__name = "WCityMgr"

function WCityMgr._InitAttr()
    --城市数据列表
    WCityMgr.citylist        = {}
    --屏幕中城市
    WCityMgr.screencitys     = {}
    --是否需要更新小地图
    WCityMgr.ischange        = false
    --计时器
    WCityMgr.timer           = 0
    --搜索城市ID
    WCityMgr.searchCid       = 0
    --执行攻城部队
    WCityMgr.searchAid       = 0
    --选中城市id
    WCityMgr.curAreaId       = 0
    --声音控制
    WCityMgr.soundplaying    = false
end

function WCityMgr.StartAttr()
    --小兵列表
    WCityMgr.unitlist = {}
end

function WCityMgr.Init()
    WCityMgr._InitAttr()
    WCityMgr._InitCityList()
end

function WCityMgr.Free()
    WCityMgr._FreeCityView()
    WMiniMgr.Over()
    WCityMgr._InitAttr()
end

function WCityMgr.Start()
    WCityMgr.StartAttr()
end

function WCityMgr.Over()
    WCityMgr._FreeCityView()
    WCityMgr.screencitys = {}
    WCityMgr.StartAttr()
    WCityMgr.timer = 0
    WCityMgr.ischange = false
    WCityMgr.CloseSound()
end

function WCityMgr.Update(delta)
    if WCityMgr.ischange then 
        WCityMgr.timer = WCityMgr.timer + delta
        if WCityMgr.timer > 0.5 then
            WMiniMgr.DrawMapColor()
            WCityMgr.timer = 0
            WCityMgr.ischange = false
        end
    end
end

function WCityMgr.HandCitysLive(borrows,returns)
    local nationLv = WNTaskMgr.GetNationLevel(PlayerData.force) or 1
    local nationtk = WNTaskMgr.GetNTaskState() == true 

    for k,areaId in pairs(borrows) do
        WCityMgr.citylist[areaId]:BorrowCity(nationLv,nationtk)
    end
    for k,areaId in pairs(returns) do
        WCityMgr.citylist[areaId]:ReturnCity()
    end
end

--初始化城市配置数据
function WCityMgr._InitCityList()
    local citys = Config.GetData("world_city")

    for key, citydata in pairs(citys) do
        local id = tonumber(citydata.id)
        WCityMgr.citylist[id] = WCityModel.new(citydata)
        local wcity = WCityMgr.citylist[id]

        WRectMgr.AddRect(id,wcity.data.pos,wcity.data.type)
    end
end

--销毁城市View
function WCityMgr._FreeCityView()
    for var, wcity in pairs(WCityMgr.citylist) do
        wcity:Free()
    end
end


--销毁募兵区
function WCityMgr.FreeMbqList()
    for var, wcity in pairs(WCityMgr.citylist) do
        wcity:ReturnMbq()
    end
end


--显示募兵区
function WCityMgr.ShowMbqList()
    local nationLv = WNTaskMgr.GetNationLevel(PlayerData.force) or 1
    for var, wcity in pairs(WCityMgr.citylist) do
        wcity:BorrowMbq(nationLv)
    end
end

--初始化城市信息
function WCityMgr.UpdateCityList(citys)
    for key, city in pairs(citys) do
        local wcity = WCityMgr.GetCityById(city.areaId)
        if wcity then
            wcity:InitNetData(city)
            wcity:UpdateState()
            WCcxlMgr.PushAreaHpChange(city,true)
            WBwzMgr.AddBwzList(wcity.data.id,wcity.data.pos,wcity.data.closeType)
        end
    end
    WMiniMgr.InitMapColor()
end

--推送城市状态
function WCityMgr.UpdateCityState(msg)
    local wcity = WCityMgr.GetCityById(msg.data.areaId)
    if wcity then
        wcity:PushNetData(msg)

        if 1 == msg.state then
            wcity.data.attackers = {}
        end

        wcity:UpdateState()

        WCityMgr.CheckSound() 
        WMzTipMgr.CheckMZTip(msg.data.areaId)
        WMiniMgr.UpdateCityState(msg.data.areaId,msg.data.owner)
        WCityMgr.ischange = true
        WMidMapMgr.UpdateCity(wcity.data.id,wcity.data.owner)
    end
end

--推送据点部队的变化
function WCityMgr.UpdateCityArmyChange(msg)
    local wcity = WCityMgr.GetCityById(msg.data.areaId)
    if wcity then
        wcity.data.attackers = msg.data.attackers
        wcity:UpdateState()
    end
end

--推送据点战斗结束的变化
function WCityMgr.UpdateCityBattleEnd(msg)
    local wcity = WCityMgr.GetCityById(msg.areaId)
    if wcity then
        wcity.data.attackers = {}
        wcity:UpdateState()
    end
end

--推送主城血量变化(wei shu wu xiangyang)
function WCityMgr.UpdateMainAreaHpChange(data)
    local wcity = WCityMgr.GetCityById(data.areaId)
    if wcity then
       wcity.data:SetHpValue(data.areaHp,data.areaMaxHp)
    end
end

--推送国号
function WCityMgr.PushNewNation(owner,forcename)
    for var, wcity in pairs(WCityMgr.citylist) do
        if wcity.data.owner == owner then
            wcity:PushNewNation(forcename)
        end
    end
end

--获取城市配置数据
function WCityMgr.GetCityList()
    return WCityMgr.citylist or {}
end

--获得城市总数
function WCityMgr.GetCityNum()
    return table.GetN(WCityMgr.citylist)
end

--获取城市配置信息
function WCityMgr.GetCityById(cityId)
    return WCityMgr.citylist[cityId] or nil
end

--获取城市的势力
function WCityMgr.GetCityOwner(cityId)
    local wcity = WCityMgr.GetCityById(cityId)
    if wcity then
        return wcity.data.owner
    else
        return 0
    end
end

--获取城市地形
function WCityMgr.GetCityTerrain(cityId)
    local citymodel = WCityMgr.citylist[cityId]
    if citymodel then
        return citymodel.data.terrain
    else
        print("error:can not find this city "..cityId)
        return 0
    end
end

--获取城市地名字
function WCityMgr.GetCityName(cityId)
    local wcity = WCityMgr.citylist[cityId]
    if wcity then
        return wcity.data.name
    else
        print("error:can not find this city "..cityId)
        return nil
    end
end

--获取暗道的目标city
function WCityMgr.GetTnlCity(cityId)
    local wcity = WCityMgr.citylist[cityId]
    if wcity then
        return wcity.data.andao
    else
        return nil
    end
end

--获取城市的世界坐标
function WCityMgr.GetCityWPos(cityId)
    local wcity = WCityMgr.citylist[cityId]
    if wcity then
        return wcity.data.rect
    end
    return nil
end

--选择城市
function WCityMgr.SelectCity(x, y)
    local touchpos = WViewMgr.GetDsnPos(cc.p(x, y))
    print("XP:x,y "..x.." " ..y)
    for var, cityid in pairs(WCityMgr.screencitys) do
        local wcity = WCityMgr.GetCityById(cityid)
        if(cc.rectContainsPoint(wcity.data.rect, touchpos)) then
            if wcity:IsRuins() == true then
                MessageInfo.ShowMsgNormal("world_season_msg1")
                return false
            end

            if WFogMgr.IsCityInFog(wcity.data.id) then
                return false
            else
                WDragMgr.CloseDrag(true) 
                WorldMgr.SetUIVisible(false)
                WMenuMgr.OnTouchCity(wcity.data.id)
                return true
            end
        end
    end
    if WMenuMgr.IsVisible() then
        WMenuMgr.SetVisible(false)
        WCityMgr.curAreaId = 0
        WCityMgr.ClearStrategy()
    end
    return false
end

--显示当前城市部队的导航先
function WCityMgr.ShowArmysLine(cityId)
    local idlist = WArmyMgr.GetArmyIdsByCityId(cityId)
    for k,armyUid in pairs(idlist) do
         WHandMgr.ShowLineByAid(armyUid)
    end
end

--更新城市状态
function WCityMgr.UpdateCityById(areaId)
    local wcity = WCityMgr.GetCityById(areaId)
    if wcity then
        wcity:UpdateState()
    end
end

--清除策略
function WCityMgr.ClearStrategy()
    for var, wcity in pairs(WCityMgr.citylist) do
        if WTag.CELUE_IDLE ~= wcity.data.celue then
            wcity.data.celue = WTag.CELUE_IDLE
            wcity:UpdateState()
        end
    end
end

--添加屏幕内的城市
function WCityMgr.AddScreenCity(cityid)
    WCityMgr.screencitys[cityid] = cityid
end

--添加屏幕内的城市
function WCityMgr.DelScreenCity(cityid)
    WCityMgr.screencitys[cityid] = nil
end

--获取屏幕内城市
function WCityMgr.GetSceenCitys()
    return WCityMgr.screencitys
end

--获取屏幕内城市(屏幕坐标)
function WCityMgr.GetCityByPos(pos)
    for var, cityid in pairs(WCityMgr.screencitys) do
        local wcity = WCityMgr.GetCityById(cityid)
        if(cc.rectContainsPoint(wcity:GetRect(), pos)) then
            if WGroupMgr.IsInWld() == true and WFogMgr.IsCityInFog(wcity.data.id) then
                return nil
            else
                return cityid
            end
        end
    end
    return nil
end

--获取城市周边的据点
function WCityMgr.GetAreaRoundAreas(areaId)
    local areas = {}
    local roads = Config.GetData("world_city_road")
    for key, item in ipairs(roads) do
        local cityid = tonumber(item.from_city_id)
        if cityid == areaId then
            local id = tonumber(item.to_city_id)
            areas[id] = id 
        end
    end
    for key, item in ipairs(roads) do
         local cityid = tonumber(item.to_city_id)
        if cityid == areaId then
            local id = tonumber(item.from_city_id)
            areas[id] = id 
        end
    end
    return areas
end

--当前城市是否是和平状态
function WCityMgr.GetInPeaceState(cityid)
    local wcity = WCityMgr.GetCityById(cityid)
    return wcity.data.state ~= WTag.CITY_FIGHT 
end

--当前城市的状态
function WCityMgr.GetCityState(cityid)
    local wcity = WCityMgr.GetCityById(cityid)
    if wcity then
        return wcity.data.state
    else
        print("citystate cityid is not right"..cityid)
    end
end

--当前城市是否是玩家国家属地
function WCityMgr.GetIsLocalArea(cityid)
    local wcity = WCityMgr.GetCityById(cityid)

    local self_force = PlayerData.force
    if WGroupMgr.IsInCFT() then
        self_force = CFTMgr.GetForce()
    end

    return wcity.data.owner == self_force
end

--获取国家随机城市的Id
function WCityMgr.GetRandCity(owner)
    local cityId = math.random(0, 629)
    local wcity = WCityMgr.citylist[cityId]
    if wcity and wcity.data.owner == owner then
        return cityId
    else
        return WCityMgr.GetRandCity(owner)
    end
end

--在指定城市显示插旗
function WCityMgr.ShowFlag(armyuid,cityid)
    local wcity = WCityMgr.GetCityById(cityid)
    local army = WArmyMgr.GetArmyById(armyuid)
    wcity:ShowFlagAmr(army.data.mainGeneralPic,army.data.mainGeneralName)
end

--在指定城市显示插旗
function WCityMgr.ShowHszcFlag(hszcpic,hszcname,cityid)
    local wcity = WCityMgr.GetCityById(cityid)
    wcity:ShowFlagAmr(hszcpic,hszcname)
end

--在指定城市显示插旗
function WCityMgr.ShowLegionFlag(cityid,pic,name)
    local wcity = WCityMgr.GetCityById(cityid)
    if wcity then
        wcity:ShowFlagAmr(pic,name)
    end
end

-- 搜寻敌城
-- 1.随即定位一个能从主城走过去的有敌人的城市                
-- 2.如果是自己的城，但是有敌人在里面也算                
function WCityMgr.SearchEnemyCityReq(callback)
    Network.Send_B(WPack("world@findEnemyArea"), {}, function(evt_data)
        local result = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == result.state then
            local areaIds = result.data.areaIds
            if #areaIds > 0 then
                WCityMgr.searchCid = areaIds[math.random(1,#areaIds)]
                WCityMgr.searchAid = result.data.armyId
                callback(WCityMgr.searchCid,result.data.armyId) 
            end
        else
            MessageInfo.ShowMsgError(result.data.msg)
            WCityMgr.searchAid = 0
            WCityMgr.searchCid = 0
            callback(0,0) 
        end
    end)
end

--搜城操作
function WCityMgr.SearchEnemyCity(callback)
    WCityMgr.SearchEnemyCityReq(function (cityId,armyId)
        if cityId == 0 then   
            if callback then callback() end
            return
        end
        if WViewMgr.RootNd == nil then 
            if callback then callback() end
            return
        end
        local citypos = WRoadMgr.GetCityPos(cityId)
        WViewMgr.MoveTo(citypos,false,function ( ... )
            WDragMgr.ShowDrag(armyId)
            WArrowMgr.Show(cc.pAdd(citypos,cc.p(0,100)))
            if callback then callback() end
        end)
    end)
end

--获取搜城的坐标位置
function WCityMgr.GetSearchCityPos()
    if WCityMgr.searchCid then
        return WRoadMgr.GetCityPos(WCityMgr.searchCid)
    end
    return cc.p(0,0)
end

--获取当前搜索定位到的城市
function WCityMgr.GetSearchCity()
    return WCityMgr.searchCid,WCityMgr.searchAid
end

--检查是否播放战火音效
function WCityMgr.CheckSound()
    if PageMgr.IsInWldOrCrsMgr() == false then return end

    local function IsHaveFire()
        for var, cityid in pairs(WCityMgr.screencitys) do
            local wcity = WCityMgr.GetCityById(cityid)
            if wcity.data.state == WTag.CITY_FIGHT then
                return true
            end
        end
        return false 
    end
    if IsHaveFire() then
        if not WCityMgr.soundplaying then
            AudioMgr.PlaySound(AudioMgr.AmbienceSound.Fire, true)
            WCityMgr.soundplaying = true
        end
    else
        if WCityMgr.soundplaying then 
            AudioMgr.StopSound(AudioMgr.AmbienceSound.Fire)
            WCityMgr.soundplaying = false
        end
    end
end

function WCityMgr.CloseSound()
    if WCityMgr.soundplaying then
        AudioMgr.StopSound(AudioMgr.AmbienceSound.Fire)
    end
    WCityMgr.soundplaying = false
end

--重置点击据点
function WCityMgr.ClearCurAreaId()
    WCityMgr.curAreaId = 0
end

--设置当前计入的城市
function WCityMgr.SetCurAreaId(cityid)
    WCityMgr.curAreaId = cityid
end

--设置当前计入的城市
function WCityMgr.GetCurAreaId()
    return WCityMgr.curAreaId
end