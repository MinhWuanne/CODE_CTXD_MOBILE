PCityMgr = PCityMgr or {}
PCityMgr.__name = "PCityMgr"

function PCityMgr._InitAttr()
    --城市数据列表
    PCityMgr.citylist        = {}
    --屏幕中城市
    PCityMgr.screencitys     = {}
    --计时器
    PCityMgr.timer           = 0
    --搜索城市ID
    PCityMgr.searchCid       = 0
    --执行攻城部队
    PCityMgr.searchAid       = 0
    --选中城市id
    PCityMgr.touchCity       = 0
    --声音控制
    PCityMgr.soundplaying    = false
end

function PCityMgr.Init()
    PCityMgr._InitAttr()
    PCityMgr.campcity = Config.GetData("camp_city")
end

function PCityMgr.Free()
    PCityMgr._FreeCityList()
    PCityMgr._InitAttr()
    PCityMgr.campcity = nil
end

function PCityMgr.Start()
    --战役中返回不用弹出选中的菜单
    if PCityMgr.touchCity ~= 0 then 
        local wcity = PCityMgr.GetCityById(PCityMgr.touchCity)
        PViewMgr.MoveTo(wcity.data.pos,true,function() 
            local pos = PCityMgr.GetCityWPos(PCityMgr.touchCity)
            PCityMgr.SelectCity(pos.x+pos.width/2, pos.y+pos.height/2)
            PCityMgr.touchCity = 0 
        end)
    end
    PCityMgr.unitlist = {}
    PCityMgr._InitCityList()
end

function PCityMgr.Over()
    PCityMgr._FreeCityList()
    PCityMgr.screencitys = {}
    PCityMgr.unitlist = {}
    PCityMgr.timer = 0
    PCityMgr.CloseSound()
end

function PCityMgr.Intent()
    PCityMgr.CheckMenuShow()
end

function PCityMgr.CheckMenuShow()
    if PCityMgr.inCityId and PCityMgr.inCityId ~= 0 then 
        local wcity = PCityMgr.GetCityById(PCityMgr.inCityId)
        PViewMgr.MoveTo(wcity.data.pos,true,function() 
            if PCityMgr.inCityId ~= 0 then 
                local pos = PCityMgr.GetCityWPos(PCityMgr.inCityId)
                PCityMgr.SelectCity(pos.x+pos.width/2, pos.y+pos.height/2)
                PCityMgr.inCityId = 0 
            end
        end)
    end
end

function PCityMgr.HandCitysLive(borrows,returns)
    local nationLv = WNTaskMgr.GetNationLevel(PlayerData.force)
    for k,areaId in pairs(borrows) do
        PCityMgr.citylist[areaId]:BorrowCity(nationLv)
    end
    for k,areaId in pairs(returns) do
        PCityMgr.citylist[areaId]:ReturnCity()
    end
end


--初始化城市配置数据
function PCityMgr._InitCityList()
    local pg = tostring(PGroupMgr.GetPveId())
    for key, citydata in pairs(PCityMgr.campcity) do
        if citydata.world_id == pg then
            local id = tonumber(citydata.id)
            PCityMgr.citylist[id] = PCityModel.new(citydata)
            local wcity = PCityMgr.citylist[id]
            PRectMgr.AddRect(id,wcity.data.pos,wcity.data.type)
        end
    end
end

--销毁城市UI数据
function PCityMgr._FreeCityList()
    for var, wcity in pairs(PCityMgr.citylist) do
        wcity:Free()
    end
    PCityMgr.citylist = {}
end

--初始化城市信息
function PCityMgr.UpdateCityList(citys)
    for key, city in pairs(citys) do
        local wcity = PCityMgr.citylist[city.areaId]
        if wcity then
            wcity:InitNetData(city)
            wcity:UpdateState()
        end
    end
end

--推送城市状态
function PCityMgr.UpdateCityState(msg)
    local wcity = PCityMgr.GetCityById(msg.data.areaId)
    if wcity then
        wcity:PushNetData(msg)
        wcity:UpdateState()
        PCityMgr.CheckSound() 
        if wcity.data.id == 705 and wcity.data.state == WTag.CITY_PEACE and PArmyMgr.IsArmyInCity(705) == true then
            PBurnMgr.Show()
        end
    end
end

--推送据点部队的变化
function PCityMgr.UpdateCityArmyChange(msg)
    local wcity = PCityMgr.GetCityById(msg.data.areaId)
    if wcity then
        wcity.data.attackers = msg.data.attackers
        wcity:UpdateState()
    end
end

--推送据点战斗结束的变化
function PCityMgr.UpdateCityBattleEnd(msg)
    local wcity = PCityMgr.GetCityById(msg.areaId)
    if wcity then
        wcity.data.attackers = {}
        wcity:UpdateState()
    end
end

--获取城市配置数据
function PCityMgr.GetCityList()
    return PCityMgr.citylist or {}
end

--获得城市总数
function PCityMgr.GetCityNum()
    return table.GetN(PCityMgr.citylist)
end

--获取城市配置信息
function PCityMgr.GetCityById(cityId)
    return PCityMgr.citylist[cityId] or nil
end

--获取城市的势力
function PCityMgr.GetCityOwner(cityId)
    local wcity = PCityMgr.GetCityById(cityId)
    if wcity then
        return wcity.data.owner
    else
        return 0
    end
end

--获取城市地形
function PCityMgr.GetCityTerrain(cityId)
    local citymodel = PCityMgr.citylist[cityId]
    if citymodel then
        return citymodel.data.terrain
    else
        print("error:can not find this city "..cityId)
        return 0
    end
end

--获取城市地名字
function PCityMgr.GetCityName(cityId)
    local wcity = PCityMgr.citylist[cityId]
    if wcity then
        return wcity.data.name
    else
        print("error:can not find this city "..cityId)
        return nil
    end
end

--获取暗道的目标city
function PCityMgr.GetTnlCity(cityId)
    local wcity = PCityMgr.citylist[cityId]
    if wcity then
        return wcity.data.andao
    else
        return nil
    end
end

--获取城市的世界坐标
function PCityMgr.GetCityWPos(cityId)
    local wcity = PCityMgr.citylist[cityId]
    if wcity then
        return wcity.data.rect
    end
    return nil
end

--选择城市
function PCityMgr.SelectCity(x, y)
    local touchpos = PViewMgr.GetDsnPos(cc.p(x, y))
    for var, cityid in pairs(PCityMgr.screencitys) do
        local wcity = PCityMgr.GetCityById(cityid)
        if(cc.rectContainsPoint(wcity.data.rect, cc.p(x, y))) then
            if PFogMgr.IsCityInFog(wcity.data.id) then
                PCityMgr.ResetInCity()
                return false
            else
                PDragMgr.CloseDrag(true) 
                PreWarMgr.SetUIVisible(false)
                PMenuMgr.OnTouchCity(wcity.data.id)
                return true
            end
        else
            PCityMgr.ResetInCity()
        end
    end

    if PMenuMgr.IsVisible() then
        PMenuMgr.SetVisible(false)
        PCityMgr.touchCity = 0
        PCityMgr.ClearStrategy()
    end
    return false
end

--显示当前城市部队的导航先
function PCityMgr.ShowArmysLine(cityId)
    local idlist = PArmyMgr.GetArmyIdsByCityId(cityId)
    for k,armyUid in pairs(idlist) do
         PHandMgr.ShowLineByAid(armyUid)
    end
end

--更新城市状态
function PCityMgr.UpdateCityById(areaId)
    local wcity = PCityMgr.GetCityById(areaId)
    if wcity then
        wcity:UpdateState()
    end
end

--清除策略
function PCityMgr.ClearStrategy()
    for var, wcity in pairs(PCityMgr.citylist) do
        if WTag.CELUE_IDLE ~= wcity.data.celue then
            wcity.data.celue = WTag.CELUE_IDLE
            wcity:UpdateState()
        end
    end
end

--添加屏幕内的城市
function PCityMgr.AddScreenCity(cityid)
    PCityMgr.screencitys[cityid] = cityid
end

--添加屏幕内的城市
function PCityMgr.DelScreenCity(cityid)
    PCityMgr.screencitys[cityid] = nil
end

--获取屏幕内城市
function PCityMgr.GetSceenCitys()
    return PCityMgr.screencitys
end

--获取屏幕内城市(屏幕坐标)
function PCityMgr.GetCityByPos(pos)
    for var, cityid in pairs(PCityMgr.screencitys) do
        local wcity = PCityMgr.GetCityById(cityid)
        if(cc.rectContainsPoint(wcity:GetRect(), pos)) then
            if PFogMgr.IsCityInFog(wcity.data.id) then
                return nil
            else
                return cityid
            end
        end
    end
    return nil
end

--获取城市周边的据点
function PCityMgr.GetAreaRoundAreas(areaId)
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
function PCityMgr.GetInPeaceState(cityid)
    local wcity = PCityMgr.GetCityById(cityid)
    return wcity.data.state ~= WTag.CITY_FIGHT 
end

--当前城市是否是玩家国家属地
function PCityMgr.GetIsLocalArea(cityid)
    local wcity = PCityMgr.GetCityById(cityid)
    return wcity.data.owner == PlayerData.force
end

--获取国家随机城市的Id
function PCityMgr.GetRandCity(owner)
    local cityId = math.random(0, 629)
    local wcity = PCityMgr.citylist[cityId]
    if wcity and wcity.data.owner == owner then
        return cityId
    else
        return PCityMgr.GetRandCity(owner)
    end
end

--在指定城市显示插旗
function PCityMgr.ShowFlag(armyuid,cityid)
    local wcity = PCityMgr.GetCityById(cityid)
    local army = PArmyMgr.GetArmyById(armyuid)
    wcity:ShowFlagAmr(army.data.mainGeneralPic,army.data.mainGeneralName)
end

-- 搜寻敌城
-- 1.随即定位一个能从主城走过去的有敌人的城市                
-- 2.如果是自己的城，但是有敌人在里面也算                
function PCityMgr.SearchEnemyCityReq(callback)
    local min = nil
    for k,wcity in pairs(PCityMgr.citylist) do
        if PFogMgr.IsCityInFog(wcity.data.id) == false and wcity:IsOwerNotHuangJin() == false and wcity.data.id < 713 then
            if min == nil or (min and min > wcity.data.id) then
                min = wcity.data.id 
            end
        end
    end
    if min == nil then
        PCityMgr.searchCid = 0
    end
    PCityMgr.searchCid = (min == nil) and 0 or min
    PCityMgr.searchAid = 1
    callback(PCityMgr.searchCid,PCityMgr.searchAid) 
end

--搜城操作
function PCityMgr.SearchEnemyCity(callback)
    print("XP:SearchEnemyCity")
    local list = PCityMgr.citylist
    PCityMgr.SearchEnemyCityReq(function (cityId,armyId)
        print("XP:SearchEnemyCity--"..cityId.."   "..armyId)
        if cityId == 0 then   
            MessageInfo.ShowMsgError("world_info_wkgd")
            if callback then callback() end
            return
        end
        if PArmyMgr.IsArmyIdle(1) == false then
            MessageInfo.ShowMsgError("world_info_bnfm")
            if callback then callback() end
            return
        end

        local citypos = PRoadMgr.GetCityPos(cityId)
        PViewMgr.MoveTo(citypos,false,function ( ... )
            PDragMgr.ShowDrag(armyId)
            PArrowMgr.Show(cc.pAdd(citypos,cc.p(0,100)))
            if callback then callback() end
            --
            if PCityMgr.GetSearchCity() == 0 then
                GuideMgr.CleanLocalShow()
            else
                GuideMgr.CheckShow()
            end
        end)
    end)
end

--获取搜城的坐标位置
function PCityMgr.GetSearchCityPos()
    if PCityMgr.searchCid then
        return PRoadMgr.GetCityPos(PCityMgr.searchCid)
    end
    return cc.p(0,0)
end

--获取当前搜索定位到的城市
function PCityMgr.GetSearchCity()
    return PCityMgr.searchCid,PCityMgr.searchAid
end

--检查是否播放战火音效
function PCityMgr.CheckSound()
    if not PageMgr.IsInWorldPveMgr() then return end

    -- local function IsHaveFire()
    --     for var, cityid in pairs(PCityMgr.screencitys) do
    --         local wcity = PCityMgr.GetCityById(cityid)
    --         if wcity.data.state == WTag.CITY_FIGHT then
    --             return true
    --         end
    --     end
    --     return false 
    -- end
    -- if IsHaveFire() then
    --     if not PCityMgr.soundplaying then
    --         AudioMgr.PlaySound(AudioMgr.AmbienceSound.Fire, true)
    --         PCityMgr.soundplaying = true
    --     end
    -- else
    --     if PCityMgr.soundplaying then 
    --         AudioMgr.StopSound(AudioMgr.AmbienceSound.Fire)
    --         PCityMgr.soundplaying = false
    --     end
    -- end
end

function PCityMgr.CloseSound()
    if PCityMgr.soundplaying then
        AudioMgr.StopSound(AudioMgr.AmbienceSound.Fire)
    end
    PCityMgr.soundplaying = false
end

--重置点击据点
function PCityMgr.ResetInCity()
    PCityMgr.inCityId = 0
end

--设置当前计入的城市
function PCityMgr.SetInCity(cityid)
    PCityMgr.inCityId = cityid
end

--设置当前计入的城市
function PCityMgr.GetInCity()
    return PCityMgr.inCityId
end