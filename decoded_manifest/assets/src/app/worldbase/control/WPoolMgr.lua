--世界服用池
WPoolMgr = WPoolMgr or {}

WPoolMgr.LIMITS = {
    ["CITY"]  = 15,
    ["ARMY1"] = 30,
    ["ARMY2"] = 12,
    ["POINT"] = 120,
    ["BPOINT"]= 45,
    ["DIRE"]  = 15,
    ["FOG"]   = 20,
    ["MFOG"]  = 32,
    ["FOGATK"]= 1,
    ["FLAG"]  = 3,
    ["MZTip"] = 3,
    ["EVT"]   = 3,
    ["BOX"]   = 10,
    ["Hand"]  = 3,
    ["Line"]  = 20,
    ["CIRCLE"]= 4,
    ["FIRE"]  = 10,
    ["FIGHT"] = 8,
    ["TOKEN"] = 10,
    ["SPRITE"]= 12,
    ["NAME"]  = 40,
    ["RGD"]   = 4,
    ["TJXR"]  = 3,
    ["WWIN"]  = 1,
    ["WF"]    = 1,
    ["GZKS"]  = 1,
    ["MBQ"]   = 2,
    ["TIP"]   = 10,
    ["JLZB"]  = 1,
    ["JSHL"]  = 3,
    ["GSCC"]  = 2,
    ["BIRD"]  = 3,
    ["AIR"]   = 3,
    ["BOAT"]  = 3,
    ["RYD"]   = 4,
    ["BWZ"]   = 15,
    ["RWJX"]  = 1,
    ["HZDT"]  = 2,
    ["HJRW"]  = 2,
    ["ZYBD"]  = 4,
    ["RUINS"] = 6,
    ["YSBD"]  = 2,
    ["HSZC"]  = 2,
    ["HSMB"]  = 2,
    ["CCXL"]  = 1,
    ["ZDRW"]  = 2,
    ["JJJL"]  = 2,
    ["JJMZ"]  = 2,
}

function WPoolMgr.Init()
    --城市
    WPoolMgr.citypool  = {}
    --部队1
    WPoolMgr.armypool1 = {}
    --部队2
    WPoolMgr.armypool2 = {}
    --路线
    WPoolMgr.pointpool = {}
    --路线方向
    WPoolMgr.direpool  = {}
    --折线
    WPoolMgr.linepool  = {}
    --迷雾
    WPoolMgr.fogpool   = {}
    --mini迷雾
    WPoolMgr.mfogpool  = {}
    --迷雾攻击
    WPoolMgr.fogatkpool= {}
    --地图
    WPoolMgr.mappool   = {}
    --定旗
    WPoolMgr.flagpool  = {}
    --蛮族提示
    WPoolMgr.mztippool = {}
    --事件
    WPoolMgr.evtpool   = {}
    --宝箱
    WPoolMgr.boxpool   = {}
    --手操
    WPoolMgr.handpool  = {}
    --圆圈
    WPoolMgr.circlepool= {}
    --战火(minimap)
    WPoolMgr.firepool  = {}
    --战火(bigmap)
    WPoolMgr.fightpool = {}
    --官員令
    WPoolMgr.tokenpool = {}
    --精灵
    WPoolMgr.spritepool= {}
    --地图名字
    WPoolMgr.namepool  = {}
    --守卫动画
    WPoolMgr.rgdpool   = {}
    --天降祥瑞
    WPoolMgr.tjxrpool  = {}
    --战斗胜利
    WPoolMgr.wwinpool  = {}
    WPoolMgr.wwinsigle = nil
    --占领胜利
    WPoolMgr.wfpool    = {}
    --国战开始
    WPoolMgr.gzkspool  = {}
    --募兵区
    WPoolMgr.mbqpool   = {}
    --暗道
    WPoolMgr.bppool    = {}
    --军令提示
    WPoolMgr.tippool   = {}
    --君令战报
    WPoolMgr.jlzbpool  = {}
    --军师号令
    WPoolMgr.jshlpool  = {}
    --闪电战
    WPoolMgr.gsccpool  = {}
    --鸟
    WPoolMgr.birdpool  = {}
    --云
    WPoolMgr.airpool   = {}
    --船
    WPoolMgr.boatpool  = {}
    --软引导
    WPoolMgr.rydpool   = {}
    --包围战
    WPoolMgr.bwzpool   = {}
    --任务教学
    WPoolMgr.rwjxpool  = {}
    --绘制地图
    WPoolMgr.hzdtpool  = {}
    --红将任务
    WPoolMgr.hjrwpool  = {}
    --资源部队任务
    WPoolMgr.zybdpool  = {}
    --废墟
    WPoolMgr.ruinspool = {}
    --押送部队
    WPoolMgr.ysbdpool  = {}
    --护送战车
    WPoolMgr.hszcpool  = {}
    --护送目标
    WPoolMgr.hsmbpool  = {}
    --主城血量
    WPoolMgr.ccxlpool  = {}
    --组队任务
    WPoolMgr.zdrwpool  = {}
    --将军军令
    WPoolMgr.jjjlpool  = {}
    --将军名字
    WPoolMgr.jjmzpool  = {}

    for idx=1,WPoolMgr.LIMITS["CITY"] do
    	table.insert(WPoolMgr.citypool,WCityView.new())
    end

    for idx=1,WPoolMgr.LIMITS["ARMY1"]  do
        table.insert(WPoolMgr.armypool1,WArmyView.new())
    end

    for idx=1,WPoolMgr.LIMITS["ARMY2"]  do
        table.insert(WPoolMgr.armypool2,WArmyView.new())
    end

    for idx=1,WPoolMgr.LIMITS["POINT"]  do
        table.insert(WPoolMgr.pointpool,WPointView.new())
    end

    for idx=1,WPoolMgr.LIMITS["DIRE"]  do
        table.insert(WPoolMgr.direpool ,WDireView.new())
    end
    for idx=1,WPoolMgr.LIMITS["FOG"] do
        table.insert(WPoolMgr.fogpool,WFogView.new())
    end

    for idx=1,WPoolMgr.LIMITS["FOGATK"] do
        table.insert(WPoolMgr.fogatkpool,WFogAtkView.new())
    end

    for idx=1,WPoolMgr.LIMITS["FLAG"] do
        table.insert(WPoolMgr.flagpool,WFlagView.new())
    end

    for idx=1,WPoolMgr.LIMITS["MZTip"] do
        table.insert(WPoolMgr.mztippool,WMzTipView.new())
    end

    for idx=1,WPoolMgr.LIMITS["EVT"] do
        table.insert(WPoolMgr.evtpool,WEvtView.new())
    end

    for idx=1,WPoolMgr.LIMITS["BOX"] do
        table.insert(WPoolMgr.boxpool,WBoxView.new())
    end

    for idx=1,WPoolMgr.LIMITS["Hand"] do
        table.insert(WPoolMgr.handpool,WHandView.new())
    end

    for idx=1,WPoolMgr.LIMITS["Line"] do
        table.insert(WPoolMgr.linepool,WLineView.new())
    end

    for idx=1,WPoolMgr.LIMITS["MFOG"] do
        table.insert(WPoolMgr.mfogpool,WMiniFogView.new())
    end

    for idx=1,WPoolMgr.LIMITS["CIRCLE"] do
        table.insert(WPoolMgr.circlepool,WCircleView.new())
    end

    for idx=1,WPoolMgr.LIMITS["FIRE"] do
        table.insert(WPoolMgr.firepool,WFireView.new())
    end

    for idx=1,WPoolMgr.LIMITS["FIGHT"] do
        table.insert(WPoolMgr.fightpool,WFightView.new())
    end

    for idx=1,WPoolMgr.LIMITS["TOKEN"] do
        table.insert(WPoolMgr.tokenpool,WTokenView.new())
    end

    for idx=1,WPoolMgr.LIMITS["SPRITE"] do
        table.insert(WPoolMgr.spritepool,WSpriteView.new())
    end

    for idx=1,WPoolMgr.LIMITS["NAME"] do
        table.insert(WPoolMgr.namepool,WNameView.new())
    end

    for idx=1,WPoolMgr.LIMITS["RGD"] do
        table.insert(WPoolMgr.rgdpool,WRegardView.new())
    end

    for idx=1,WPoolMgr.LIMITS["TJXR"] do
        table.insert(WPoolMgr.tjxrpool,WTJXRView.new())
    end

    -- for idx=1,WPoolMgr.LIMITS["WWIN"] do
    --     table.insert(WPoolMgr.wwinpool,WWinView.new())
    -- end

    for idx=1,WPoolMgr.LIMITS["GZKS"] do
        table.insert(WPoolMgr.gzkspool,WGzksView.new())
    end

    for idx=1,WPoolMgr.LIMITS["MBQ"] do
        table.insert(WPoolMgr.mbqpool,WMbqView.new())
    end
    for idx=1,WPoolMgr.LIMITS["BPOINT"] do
        table.insert(WPoolMgr.bppool,WBPointView.new())
    end
    for idx=1,WPoolMgr.LIMITS["TIP"] do
        table.insert(WPoolMgr.tippool,WTipView.new())
    end
    for idx=1,WPoolMgr.LIMITS["JLZB"] do
        table.insert(WPoolMgr.jlzbpool,WJlzbView.new())
    end
    for idx=1,WPoolMgr.LIMITS["JSHL"] do
        table.insert(WPoolMgr.jshlpool,WJshlView.new())
    end
    for idx=1,WPoolMgr.LIMITS["GSCC"] do
        table.insert(WPoolMgr.gsccpool,WGsccView.new())
    end
    for idx=1,WPoolMgr.LIMITS["BIRD"] do
        table.insert(WPoolMgr.birdpool,WBirdView.new())
    end
    for idx=1,WPoolMgr.LIMITS["AIR"] do
        table.insert(WPoolMgr.airpool,WAirView.new())
    end
    for idx=1,WPoolMgr.LIMITS["BOAT"] do
        table.insert(WPoolMgr.boatpool,WBoatView.new())
    end
    for idx=1,WPoolMgr.LIMITS["RYD"] do
        table.insert(WPoolMgr.rydpool,WRydView.new())
    end
    for idx=1,WPoolMgr.LIMITS["WF"] do
        table.insert(WPoolMgr.wfpool,WForceView.new())
    end
    for idx=1,WPoolMgr.LIMITS["BWZ"] do
        table.insert(WPoolMgr.bwzpool,WBwzView.new())
    end
    for idx=1,WPoolMgr.LIMITS["RWJX"] do
        table.insert(WPoolMgr.rwjxpool,WRwjxView.new())
    end
    for idx=1,WPoolMgr.LIMITS["HZDT"] do
        table.insert(WPoolMgr.hzdtpool,WHzdtView.new())
    end
    for idx=1,WPoolMgr.LIMITS["HJRW"] do
        table.insert(WPoolMgr.hjrwpool,WHjrwView.new())
    end
    for idx=1,WPoolMgr.LIMITS["ZYBD"] do
        table.insert(WPoolMgr.zybdpool,WZybdView.new())
    end
    for idx=1,WPoolMgr.LIMITS["RUINS"] do
        table.insert(WPoolMgr.ruinspool,WRuinsView.new())
    end
    for idx=1,WPoolMgr.LIMITS["YSBD"] do
        table.insert(WPoolMgr.ysbdpool,WYsbdView.new())
    end
    for idx=1,WPoolMgr.LIMITS["HSZC"] do
        table.insert(WPoolMgr.hszcpool,WHszcView.new())
    end
    for idx=1,WPoolMgr.LIMITS["HSMB"] do
        table.insert(WPoolMgr.hsmbpool,WHsmbView.new())
    end
    for idx=1,WPoolMgr.LIMITS["CCXL"] do
        table.insert(WPoolMgr.ccxlpool,WCcxlView.new())
    end
    for idx=1,WPoolMgr.LIMITS["ZDRW"] do
        table.insert(WPoolMgr.zdrwpool,WZdrwView.new())
    end
    for idx=1,WPoolMgr.LIMITS["JJJL"] do
        table.insert(WPoolMgr.jjjlpool,WJjjlView.new())
    end
    for idx=1,WPoolMgr.LIMITS["JJMZ"] do
        table.insert(WPoolMgr.jjmzpool,WJjmzView.new())
    end

end

function WPoolMgr.Start()
end

function WPoolMgr.Over()
end

function WPoolMgr.Free()

    local function Free(pool)
        for k,item in pairs(pool) do
            item:Free()
        end
        pool = {}
    end
    Free(WPoolMgr.citypool)
    Free(WPoolMgr.armypool1)
    Free(WPoolMgr.armypool2)
    Free(WPoolMgr.pointpool)
    Free(WPoolMgr.direpool)
    Free(WPoolMgr.linepool)
    Free(WPoolMgr.fogpool)
    Free(WPoolMgr.mfogpool)
    Free(WPoolMgr.fogatkpool)
    Free(WPoolMgr.mappool)
    Free(WPoolMgr.flagpool)
    Free(WPoolMgr.mztippool)
    Free(WPoolMgr.evtpool)
    Free(WPoolMgr.boxpool)
    Free(WPoolMgr.handpool)
    Free(WPoolMgr.circlepool)
    Free(WPoolMgr.firepool)
    Free(WPoolMgr.fightpool)
    Free(WPoolMgr.tokenpool)
    Free(WPoolMgr.spritepool)
    Free(WPoolMgr.namepool)
    Free(WPoolMgr.rgdpool)
    Free(WPoolMgr.tjxrpool)
    if #WPoolMgr.wwinpool < 1 then
        -- WPoolMgr.wwinsigle:Free()
    end
    Free(WPoolMgr.wwinpool)
    WPoolMgr.wwinsigle = nil
    Free(WPoolMgr.wfpool)
    Free(WPoolMgr.gzkspool)
    Free(WPoolMgr.mbqpool)
    Free(WPoolMgr.bppool)
    Free(WPoolMgr.tippool)
    Free(WPoolMgr.jlzbpool)
    Free(WPoolMgr.jshlpool)
    Free(WPoolMgr.gsccpool)
    Free(WPoolMgr.birdpool)
    Free(WPoolMgr.airpool)
    Free(WPoolMgr.boatpool)
    Free(WPoolMgr.rydpool)
    Free(WPoolMgr.bwzpool)
    Free(WPoolMgr.rwjxpool)
    Free(WPoolMgr.hzdtpool)
    Free(WPoolMgr.hjrwpool)
    Free(WPoolMgr.zybdpool)
    Free(WPoolMgr.ruinspool)
    Free(WPoolMgr.ysbdpool)
    Free(WPoolMgr.ccxlpool)
    Free(WPoolMgr.zdrwpool)
    Free(WPoolMgr.jjjlpool)
end

--释放池子资源
function WPoolMgr.FreeRes(pool)
    if pool == nil then return end
    for k,model in pairs(pool) do
        model:FreeRes()
    end
end

--加载池子资源
function WPoolMgr.LoadRes(pool)
    if pool == nil then return end
    for k,model in pairs(pool) do
        model:LoadRes()
    end
end

function WPoolMgr.FreeTargetRes()
    WPoolMgr.FreeRes(WPoolMgr.armypool1)
    WPoolMgr.FreeRes(WPoolMgr.armypool2)
    WPoolMgr.FreeRes(WPoolMgr.evtpool)
end

function WPoolMgr.LoadTargetRes()
    WPoolMgr.LoadRes(WPoolMgr.evtpool)
end

--加载池子资源
function WPoolMgr.LoadRes(pool)
    if pool == nil then return end
    for k,model in pairs(pool) do
        model:LoadRes()
    end
end

--借出城池子
function WPoolMgr.BorrowCity()
    if #WPoolMgr.citypool > 0 then
        local cityview = table.remove(WPoolMgr.citypool)
        cityview:SetParent(WViewMgr.CityNd)
        -- print("XP:借出城市,剩余:"..#WPoolMgr.citypool)
        return cityview
    else
        table.insert(WPoolMgr.citypool,WCityView.new())
        return WPoolMgr.BorrowCity()
    end
end

--归还城池
function WPoolMgr.ReturnCity(node)
    if node then
        node:LeaveParent()
        table.insert(WPoolMgr.citypool, node)
        -- print("XP:归还城市,剩余:"..#WPoolMgr.citypool)
    end
end

--借出部队
function WPoolMgr.BorrowArmy1()
    if #WPoolMgr.armypool1 > 0 then
        local armyview = table.remove(WPoolMgr.armypool1)
        armyview:SetParent(WViewMgr.ArmyNd)
        --print("借出部队1,剩余:"..#WPoolMgr.armypool1)
        return armyview
    else
        -- print("army user over.....")
    end
end

--归还部队
function WPoolMgr.ReturnArmy1(node)
    if node then
        node:LeaveParent()
        table.insert(WPoolMgr.armypool1, node)
        --print("归还部队1,剩余:"..#WPoolMgr.armypool1)
    end
end

--借出部队扩展
function WPoolMgr.BorrowArmy2()
    if #WPoolMgr.armypool2 > 0 then
        local armyview = table.remove(WPoolMgr.armypool2)
        armyview:SetParent(WViewMgr.ArmyNd)
        --print("借出部队2,剩余:"..#WPoolMgr.armypool2)
        return armyview
    else
        -- print("army user over.....")
    end
end

--归还部队扩展
function WPoolMgr.ReturnArmy2(node)
    if node then
        node:LeaveParent()
        table.insert(WPoolMgr.armypool2, node)
        --print("归还部队2,剩余:"..#WPoolMgr.armypool2)
    end
end

--借出路线点
function WPoolMgr.BorrowPoint()
    if #WPoolMgr.pointpool > 0 then
        local pointview = table.remove(WPoolMgr.pointpool)
        pointview:SetNodeName("Point")
        pointview:SetParent(WViewMgr.RoadNd)
        
        -- print("借出路标,剩余:"..#WPoolMgr.pointpool)
        return pointview
    else
        table.insert(WPoolMgr.pointpool,WPointView.new())
        return WPoolMgr.BorrowPoint()
    end
end

--借出路线
function WPoolMgr.ReturnPoint(pointview)
    if pointview then
        pointview:LeaveParent()
        table.insert(WPoolMgr.pointpool, pointview)
        -- print("归还路标,剩余:"..#WPoolMgr.pointpool)
    end
end

--借出路线点
function WPoolMgr.BorrowBPoint()
    if #WPoolMgr.bppool > 0 then
        local bpointview = table.remove(WPoolMgr.bppool)
        bpointview:SetParent()
        -- print("借出黑路标,剩余:"..#WPoolMgr.bppool)
        return bpointview
    else
        table.insert(WPoolMgr.bppool,WBPointView.new())
        return WPoolMgr.BorrowBPoint()
    end
end

--借出路线
function WPoolMgr.ReturnBPoint(bpointview)
    if bpointview then
        bpointview:LeaveParent()
        table.insert(WPoolMgr.bppool, bpointview)
        -- print("归还黑路标,剩余:"..#WPoolMgr.bppool)
    end
end


--借出路线方向
function WPoolMgr.BorrowDire()
    if #WPoolMgr.direpool  > 0 then
        local direview = table.remove(WPoolMgr.direpool)
        direview:SetNodeName("Dire")
        direview:SetParent(WViewMgr.RoadNd)
        -- print("借出路标方向,剩余:"..#WPoolMgr.direpool)
        return direview
    else
        table.insert(WPoolMgr.direpool ,WDireView.new())
        return WPoolMgr.BorrowDire()
    end
end

--借出路线方向
function WPoolMgr.ReturnDire(direview)
    if direview then
        direview:LeaveParent()
        table.insert(WPoolMgr.direpool , direview)
        -- print("归还路标方向,剩余:"..#WPoolMgr.direpool)
    end
end

--借出路线点
function WPoolMgr.BorrowLine()
    if #WPoolMgr.linepool > 0 then
        local lineview = table.remove(WPoolMgr.linepool)
        lineview:SetNodeName("Line")
        lineview:SetParent(WMiniMgr.RD_ROOT)
        -- print("借出折线,剩余:"..#WPoolMgr.linepool)
        return lineview
    else
        table.insert(WPoolMgr.linepool,WLineView.new())
        return WPoolMgr.BorrowLine()
    end
end

--借出路线
function WPoolMgr.ReturnLine(lineview)
    if lineview then
        lineview:LeaveParent()
        table.insert(WPoolMgr.linepool, lineview)
        -- print("归还折线,剩余:"..#WPoolMgr.linepool)
    end
end

--借出迷雾攻击
function WPoolMgr.BorrowFogAtk()
    if #WPoolMgr.fogatkpool > 0 then
        local fogview = table.remove(WPoolMgr.fogatkpool)
        fogview:SetParent()
        --print("XP:借出迷雾攻击,剩余:"..#WPoolMgr.fogatkpool)
        return fogview
    else
        table.insert(WPoolMgr.fogatkpool,WFogAtkView.new())
        return WPoolMgr.BorrowFogAtk()
        --print("XP:迷雾攻击使用完毕")
    end
end

--归还迷雾攻击攻击
function WPoolMgr.ReturnFogAtk(fogatkview)
    if fogatkview then
        fogatkview:LeaveParent()
        table.insert(WPoolMgr.fogatkpool, fogatkview)
        --print("XP:归还迷雾攻击,剩余:"..#WPoolMgr.fogatkpool)
    end
end

--借出圆圈
function WPoolMgr.BorrowCircle(isred)
    if #WPoolMgr.circlepool > 0 then
        local circleview = table.remove(WPoolMgr.circlepool)
        circleview:SetParent()
        circleview:SetColor(isred)
        -- print("借出圆圈,剩余:"..#WPoolMgr.circlepool)
        return circleview
    else
        -- table.insert(WPoolMgr.circlepool,WCircleView.new())
        -- return WPoolMgr.BorrowCircle(isred)
    end
end

--归还圆圈
function WPoolMgr.ReturnCircle(circleview)
    if circleview then
        circleview:LeaveParent()
        table.insert(WPoolMgr.circlepool, circleview)
        -- print("归还圆圈,剩余:"..#WPoolMgr.circlepool)
    end
end

--借出迷雾
function WPoolMgr.BorrowFog()
    if #WPoolMgr.fogpool > 0 then
        local fogview = table.remove(WPoolMgr.fogpool)
        fogview:SetParent()
        -- print("借出迷雾,剩余:"..#WPoolMgr.fogpool)
        return fogview
    else
        table.insert(WPoolMgr.fogpool,WFogView.new())
        return WPoolMgr.BorrowFog()
    end
end

--归还迷雾
function WPoolMgr.ReturnFog(fogview)
    if fogview then
        fogview:LeaveParent()
        table.insert(WPoolMgr.fogpool, fogview)
        -- print("归还迷雾,剩余:"..#WPoolMgr.fogpool)
    end
end

--借出mini迷雾
function WPoolMgr.BorrowMiniFog()
    if #WPoolMgr.mfogpool > 0 then
        local mfogview = table.remove(WPoolMgr.mfogpool)
        mfogview:SetParent()
        -- print("借出MINI迷雾,剩余:"..#WPoolMgr.mfogpool)
        return mfogview
    else
        table.insert(WPoolMgr.mfogpool,WMiniFogView.new())
        return WPoolMgr.BorrowMiniFog()
    end
end

--归还mini迷雾
function WPoolMgr.ReturnMiniFog(mfogview)
    if mfogview then
        mfogview:LeaveParent()
        table.insert(WPoolMgr.mfogpool, mfogview)
    end
    -- print("归还迷雾,剩余:"..#WPoolMgr.fogpool)
end

--借出定旗
function WPoolMgr.BorrowFlag()
    if #WPoolMgr.flagpool > 0 then
        local flagview = table.remove(WPoolMgr.flagpool)
        flagview:SetParent()
        -- print("借出定旗,剩余:"..#WPoolMgr.flagpool)
        return flagview
    else
        table.insert(WPoolMgr.flagpool,WFlagView.new())
        return WPoolMgr.BorrowFlag()
    end
end

--归还定旗子
function WPoolMgr.ReturnFlag(flagview)
    if flagview then
        flagview:LeaveParent()
        table.insert(WPoolMgr.flagpool, flagview)
        -- print("归还定旗,剩余:"..#WPoolMgr.flagpool)
    end
end

--借出蛮族倒计时提示
function WPoolMgr.BorrowMzTip()
    if #WPoolMgr.mztippool > 0 then
        local mztipview = table.remove(WPoolMgr.mztippool)
        mztipview:SetParent()
        -- print("XP:借出蛮族提示,剩余:"..#WPoolMgr.mztippool)
        return mztipview
    else
        table.insert(WPoolMgr.mztippool,WMzTipView.new())
        return WPoolMgr.BorrowMzTip()
    end
end

--归还蛮族倒计时提示
function WPoolMgr.ReturnMzTip(mztipview)
    if mztipview then
        mztipview:LeaveParent()
        table.insert(WPoolMgr.mztippool, mztipview)
        -- print("XP:归还蛮族提示,剩余:"..#WPoolMgr.mztippool)
    end
end


--借出事件
function WPoolMgr.BorrowEvt()
    if #WPoolMgr.evtpool > 0 then
        local evtview = table.remove(WPoolMgr.evtpool)
        evtview:SetParent()
        evtview:SetVisible(true)
        --print("借出事件,剩余:"..#WPoolMgr.evtpool)
        return evtview
    else
        table.insert(WPoolMgr.evtpool,WEvtView.new())
        return WPoolMgr.BorrowEvt()
    end
end

--归还事件
function WPoolMgr.ReturnEvt(evtview)
    if evtview then
        --evtview:SetVisible(false)
        evtview:LeaveParent()
        table.insert(WPoolMgr.evtpool, evtview)
        -- print("归还事件,剩余:"..#WPoolMgr.evtpool)
    end
end

--借出宝箱
function WPoolMgr.BorrowBox()
    if #WPoolMgr.boxpool > 0 then
        local boxview = table.remove(WPoolMgr.boxpool)
        boxview:SetParent()
        -- print("借出宝箱,剩余:"..#WPoolMgr.boxpool)
        return boxview
    else
        table.insert(WPoolMgr.boxpool,WBoxView.new())
        return WPoolMgr.BorrowBox()
    end
end

--归还宝箱
function WPoolMgr.ReturnBox(boxview)
    if boxview then
        boxview:LeaveParent()
        table.insert(WPoolMgr.boxpool, boxview)
        -- print("归还宝箱,剩余:"..#WPoolMgr.boxpool)
    end
end

--借出手操
function WPoolMgr.BorrowHand()
    if #WPoolMgr.handpool > 0 then
        local handview = table.remove(WPoolMgr.handpool)
        handview:SetParent()
        -- print("借出手操,剩余:"..#WPoolMgr.handpool)
        return handview
    else
        table.insert(WPoolMgr.handpool,WHandView.new())
        return WPoolMgr.BorrowHand()
    end
end

--归还手操
function WPoolMgr.ReturnHand(handview)
    if handview then
        handview:LeaveParent()
        table.insert(WPoolMgr.handpool, handview)
        -- print("归还手操,剩余:"..#WPoolMgr.handpool)
    end
end

--借出战火(minimap)
function WPoolMgr.BorrowFire(parent)
    if #WPoolMgr.firepool > 0 then
        local fireview = table.remove(WPoolMgr.firepool)
        fireview:SetParent(parent)
        -- print("借出战火,剩余:"..#WPoolMgr.firepool)
        return fireview
    else
        table.insert(WPoolMgr.firepool,WFireView.new())
        return WPoolMgr.BorrowFire(parent)
    end
end

--归还战火(minimap)
function WPoolMgr.ReturnFire(fireview)
    if fireview then
        fireview:LeaveParent()
        table.insert(WPoolMgr.firepool, fireview)
        -- print("归还战火,剩余:"..#WPoolMgr.firepool)
    end
end

--借出战火(bigmap)
function WPoolMgr.BorrowFight(parent)
    if #WPoolMgr.fightpool > 0 then
        local fightview = table.remove(WPoolMgr.fightpool)
        fightview:SetParent(parent)
        -- print("借出战火Big,剩余:"..#WPoolMgr.fightpool)
        return fightview
    else
        table.insert(WPoolMgr.fightpool,WFightView.new())
        return WPoolMgr.BorrowFight(parent)
    end
end

--归还战火(bigmap)
function WPoolMgr.ReturnFight(fightview)
    if fightview then
        fightview:LeaveParent()
        table.insert(WPoolMgr.fightpool, fightview)
        -- print("归还战火Big,剩余:"..#WPoolMgr.fightpool)
    end
end


--借出官員令
function WPoolMgr.BorrowToken()
    if #WPoolMgr.tokenpool > 0 then
        local tokenview = table.remove(WPoolMgr.tokenpool)
        tokenview:SetParent()
        -- print("借出官員令,剩余:"..#WPoolMgr.tokenpool)
        return tokenview
    else
        table.insert(WPoolMgr.tokenpool,WTokenView.new())
        return WPoolMgr.BorrowToken(parent)
    end
end

--归还官員令
function WPoolMgr.ReturnToken(tokenview)
    if tokenview then
        tokenview:LeaveParent()
        table.insert(WPoolMgr.tokenpool, tokenview)
        -- print("归还官員令,剩余:"..#WPoolMgr.tokenpool)
    end
end


--借出精灵
function WPoolMgr.BorrowSprite()
    if #WPoolMgr.spritepool > 0 then
        local spriteview = table.remove(WPoolMgr.spritepool)
        spriteview:SetParent()
        -- print("借出精灵,剩余:"..#WPoolMgr.spritepool)
        return spriteview
    else
        table.insert(WPoolMgr.spritepool,WSpriteView.new())
        return WPoolMgr.BorrowSprite()
    end
end

--归还精灵
function WPoolMgr.ReturnSprite(spriteview)
    if spriteview then
        spriteview:LeaveParent()
        table.insert(WPoolMgr.spritepool, spriteview)
        -- print("归还精灵,剩余:"..#WPoolMgr.spritepool)
    end
end

--借出名字
function WPoolMgr.BorrowName(parent,zorder)
    if #WPoolMgr.namepool > 0 then
        local nameview = table.remove(WPoolMgr.namepool)
        nameview:SetParent(parent,zorder)
        --print("借出名字,剩余:"..#WPoolMgr.namepool)
        return nameview
    else
        table.insert(WPoolMgr.namepool,WNameView.new())
        return WPoolMgr.BorrowName(parent,zorder)
    end
end

--归还名字
function WPoolMgr.ReturnName(nameview)
    if nameview then
        nameview:LeaveParent()
        table.insert(WPoolMgr.namepool, nameview)
        --print("归还名字,剩余:"..#WPoolMgr.namepool)
    end
end


--借出守卫动画
function WPoolMgr.BorrowRgd(parent)
    if #WPoolMgr.rgdpool > 0 then
        local rgdview = table.remove(WPoolMgr.rgdpool)
        rgdview:SetParent(parent)
        --print("借出守卫动画,剩余:"..#WPoolMgr.rgdpool)
        return rgdview
    else
        table.insert(WPoolMgr.rgdpool,WRegardView.new())
        return WPoolMgr.BorrowRgd(parent)
    end
end

--归还守卫动画
function WPoolMgr.ReturnRgd(rgdview)
    if rgdview then
        rgdview:LeaveParent()
        table.insert(WPoolMgr.rgdpool, rgdview)
        --print("归还守卫动画,剩余:"..#WPoolMgr.rgdpool)
    end
end

--借出天降祥瑞
function WPoolMgr.BorrowTJXR()
    if #WPoolMgr.tjxrpool > 0 then
        local tjxrview = table.remove(WPoolMgr.tjxrpool)
        tjxrview:SetParent()
        -- print("借出天降祥瑞,剩余:"..#WPoolMgr.tjxrpool)
        return tjxrview
    else
        table.insert(WPoolMgr.tjxrpool,WTJXRView.new())
        return WPoolMgr.BorrowTJXR()
    end
end

--归还天降祥瑞
function WPoolMgr.ReturnTJXR(tjxrview)
    if tjxrview then
        tjxrview:LeaveParent()
        table.insert(WPoolMgr.tjxrpool, tjxrview)
        -- print("归还天降祥瑞,剩余:"..#WPoolMgr.tjxrpool)
    end
end

--借出部队战胜
function WPoolMgr.BorrowWin()
    if #WPoolMgr.wwinpool > 0 then
        table.remove(WPoolMgr.wwinpool)
        WPoolMgr.wwinsigle:SetParent()
        -- print("借出部队战胜,剩余:"..#WPoolMgr.wwinpool)
        return WPoolMgr.wwinsigle
    elseif WPoolMgr.wwinsigle == nil then
        WPoolMgr.wwinsigle = WWinView.new()
        table.insert(WPoolMgr.wwinpool,WPoolMgr.wwinsigle)
        return WPoolMgr.BorrowWin()
    end
end

--归还部队战胜
function WPoolMgr.ReturnWin(winview)
    if winview and winview == WPoolMgr.wwinsigle then
        WPoolMgr.wwinsigle:LeaveParent()
        table.insert(WPoolMgr.wwinpool, WPoolMgr.wwinsigle)
        -- print("归还部队战胜,剩余:"..#WPoolMgr.wwinpool)
    end
end

--借出占领城池
function WPoolMgr.BorrowForce()
    if #WPoolMgr.wfpool > 0 then
        local forceview = table.remove(WPoolMgr.wfpool)
        forceview:SetParent()
        -- print("借出占领城池,剩余:"..#WPoolMgr.wwinpool)
        return forceview
    else
        table.insert(WPoolMgr.wfpool,WForceView.new())
        return WPoolMgr.BorrowForce()
    end
end

--归还占领城池
function WPoolMgr.ReturnForce(forceview)
    if forceview then
        forceview:LeaveParent()
        table.insert(WPoolMgr.wfpool, forceview)
        -- print("归还占领城池,剩余:"..#WPoolMgr.wwinpool)
    end
end

--借出国战开始
function WPoolMgr.BorrowGZKS()
    if #WPoolMgr.gzkspool > 0 then
        local gzksview = table.remove(WPoolMgr.gzkspool)
        gzksview:SetParent()
        -- print("借出国战开始,剩余:"..#WPoolMgr.gzkspool)
        return gzksview
    else
        table.insert(WPoolMgr.gzkspool,WGzksView.new())
        return WPoolMgr.BorrowGZKS()
    end
end

--归还国战开始
function WPoolMgr.ReturnGZKS(gzksview)
    if gzksview then
        gzksview:LeaveParent()
        table.insert(WPoolMgr.gzkspool, gzksview)
        -- print("归还国战开始,剩余:"..#WPoolMgr.gzkspool)
    end
end

--借出募兵区
function WPoolMgr.BorrowMBQ()
    if #WPoolMgr.mbqpool > 0 then
        local mbqview = table.remove(WPoolMgr.mbqpool)
        mbqview:SetParent()
        -- print("XP:借出募兵区,剩余:"..#WPoolMgr.mbqpool)
        return mbqview
    else
        table.insert(WPoolMgr.mbqpool,WMbqView.new())
        return WPoolMgr.BorrowMBQ()
    end
end

--归还募兵区
function WPoolMgr.ReturnMBQ(mbqview)
    if mbqview then
        mbqview:LeaveParent()
        table.insert(WPoolMgr.mbqpool, mbqview)
        -- print("XP:归还募兵区,剩余:"..#WPoolMgr.mbqpool)
    end
end

--借出军令提示
function WPoolMgr.BorrowTip()
    if #WPoolMgr.tippool > 0 then
        local tipview = table.remove(WPoolMgr.tippool)
        tipview:SetParent()
        -- print("XP:借出军令提示,剩余:"..#WPoolMgr.tippool)
        return tipview
    else
        table.insert(WPoolMgr.tippool,WTipView.new())
        return WPoolMgr.BorrowTip()
    end
end

--归还募兵区
function WPoolMgr.ReturnTip(tipview)
    if tipview then
        tipview:LeaveParent()
        table.insert(WPoolMgr.tippool, tipview)
        -- print("XP:归还军令提示,剩余:"..#WPoolMgr.tippool)
    end
end

--借出军令战报
function WPoolMgr.BorrowJlzb()
    if #WPoolMgr.jlzbpool > 0 then
        local jlzbview = table.remove(WPoolMgr.jlzbpool)
        jlzbview:SetParent()
        -- print("借出军令战报,剩余:"..#WPoolMgr.jlzbpool)
        return jlzbview
    else
        table.insert(WPoolMgr.jlzbpool,WJlzbView.new())
        return WPoolMgr.BorrowJlzb()
    end
end

--归还军令战报
function WPoolMgr.ReturnJlzb(jlzbview)
    if jlzbview then
        jlzbview:LeaveParent()
        table.insert(WPoolMgr.jlzbpool, jlzbview)
        -- print("归还军令战报,剩余:"..#WPoolMgr.jlzbpool)
    end
end

--借出军师号令战报
function WPoolMgr.BorrowJshl()
    if #WPoolMgr.jshlpool > 0 then
        local Jshlview = table.remove(WPoolMgr.jshlpool)
        Jshlview:SetParent()
        -- print("借出军师号令战报,剩余:"..#WPoolMgr.jshlpool)
        return Jshlview
    else
        table.insert(WPoolMgr.jshlpool,WJshlView.new())
        return WPoolMgr.BorrowJshl()
    end
end

--归还军师号令战报
function WPoolMgr.ReturnJshl(Jshlview)
    if Jshlview then
        Jshlview:LeaveParent()
        table.insert(WPoolMgr.jshlpool, Jshlview)
        -- print("归还军师号令战报,剩余:"..#WPoolMgr.jshlpool)
    end
end

--借出闪电战
function WPoolMgr.BorrowGscc()
    if #WPoolMgr.gsccpool > 0 then
        local gsccview = table.remove(WPoolMgr.gsccpool)
        gsccview:SetParent()
        --print("XP:借出闪电战,剩余:"..#WPoolMgr.gsccpool)
        return gsccview
    else
        table.insert(WPoolMgr.gsccpool,WGsccView.new())
        return WPoolMgr.BorrowGscc()
    end
end

--归还闪电战
function WPoolMgr.ReturnGscc(gsccview)
    if gsccview then
        gsccview:LeaveParent()
        table.insert(WPoolMgr.gsccpool, gsccview)
        --print("XP:归还闪电战,剩余:"..#WPoolMgr.gsccpool)
    end
end

--借出飞鸟
function WPoolMgr.BorrowBird()
    if #WPoolMgr.birdpool > 0 then
        local birdview = table.remove(WPoolMgr.birdpool)
        birdview:SetParent()
        -- print("借出飞鸟,剩余:"..#WPoolMgr.birdpool)
        return birdview
    else
        table.insert(WPoolMgr.birdpool,WBirdView.new())
        return WPoolMgr.BorrowBird()
    end
end

--归还飞鸟
function WPoolMgr.ReturnBird(birdview)
    if birdview then
        birdview:LeaveParent()
        table.insert(WPoolMgr.birdpool, birdview)
        -- print("归还飞鸟,剩余:"..#WPoolMgr.birdpool)
    end
end

--借出白云
function WPoolMgr.BorrowAir()
    if #WPoolMgr.airpool > 0 then
        local airview = table.remove(WPoolMgr.airpool)
        airview:SetParent()
        -- print("借出白云,剩余:"..#WPoolMgr.airpool)
        return airview
    else
        table.insert(WPoolMgr.airpool,WAirView.new())
        return WPoolMgr.BorrowAir()
    end
end

--归还白云
function WPoolMgr.ReturnAir(airview)
    if airview then
        airview:LeaveParent()
        table.insert(WPoolMgr.airpool, airview)
        -- print("归还白云,剩余:"..#WPoolMgr.airpool)
    end
end

--借出小船
function WPoolMgr.BorrowBoat()
    if #WPoolMgr.boatpool > 0 then
        local boatview = table.remove(WPoolMgr.boatpool)
        boatview:SetParent()
        -- print("借出小船,剩余:"..#WPoolMgr.boatpool)
        return boatview
    else
        table.insert(WPoolMgr.boatpool,WBoatView.new())
        return WPoolMgr.BorrowBoat()
    end
end

--归还小船
function WPoolMgr.ReturnBoat(boatview)
    if boatview then
        boatview:LeaveParent()
        table.insert(WPoolMgr.boatpool, boatview)
        -- print("归还小船,剩余:"..#WPoolMgr.boatpool)
    end
end

--借出引导
function WPoolMgr.BorrowRyd(parent,right)
    if #WPoolMgr.rydpool > 0 then
        local rydview = table.remove(WPoolMgr.rydpool)
        rydview:SetParent(parent,right)
        --print("XP:借出引导,剩余:"..#WPoolMgr.rydpool)
        return rydview
    end
end

--归还引导
function WPoolMgr.ReturnRyd(rydview)
    if rydview then
        rydview:LeaveParent()
        table.insert(WPoolMgr.rydpool, rydview)
        --print("XP:归还引导,剩余:"..#WPoolMgr.rydpool)
    end
end

--借出包围战
function WPoolMgr.BorrowBwz()
    if #WPoolMgr.bwzpool > 0 then
        local bwzview = table.remove(WPoolMgr.bwzpool)
        bwzview:SetParent()
        -- print("借出包围战,剩余:"..#WPoolMgr.bwzpool)
        return bwzview
    else
        table.insert(WPoolMgr.bwzpool,WBwzView.new())
        return WPoolMgr.BorrowBwz()
    end
end

--归还包围战
function WPoolMgr.ReturnBwz(bwzview)
    if bwzview then
        bwzview:LeaveParent()
        table.insert(WPoolMgr.bwzpool, bwzview)
        -- print("归还包围战,剩余:"..#WPoolMgr.bwzpool)
    end
end

--借出任务教学
function WPoolMgr.BorrowRwjx()
    if #WPoolMgr.rwjxpool > 0 then
        local rwjxview = table.remove(WPoolMgr.rwjxpool)
        rwjxview:SetParent()
        -- print("借出任务教学,剩余:"..#WPoolMgr.rwjxpool)
        return rwjxview
    else
        table.insert(WPoolMgr.rwjxpool,WRwjxView.new())
        return WPoolMgr.BorrowRwjx()
    end
end

--归还任务教学
function WPoolMgr.ReturnRwjx(rwjxview)
    if rwjxview then
        rwjxview:LeaveParent()
        table.insert(WPoolMgr.rwjxpool, rwjxview)
        -- print("归还任务教学,剩余:"..#WPoolMgr.rwjxpool)
    end
end

--借出任务教学
function WPoolMgr.BorrowHzdt(parent)
    if #WPoolMgr.hzdtpool > 0 then
        local hzdtview = table.remove(WPoolMgr.hzdtpool)
        hzdtview:SetParent(parent)
        -- print("借出绘制地图,剩余:"..#WPoolMgr.hzdtpool)
        return hzdtview
    else
        table.insert(WPoolMgr.hzdtpool,WHzdtView.new())
        return WPoolMgr.BorrowHzdt(parent)
    end
end

--归还任务教学
function WPoolMgr.ReturnHzdt(hzdtview)
    if hzdtview then
        hzdtview:LeaveParent()
        table.insert(WPoolMgr.hzdtpool, hzdtview)
        -- print("归还绘制地图,剩余:"..#WPoolMgr.hzdtpool)
    end
end

--借出红将任务
function WPoolMgr.BorrowHjrw(parent)
    if #WPoolMgr.hjrwpool > 0 then
        local hjrwview = table.remove(WPoolMgr.hjrwpool)
        hjrwview:SetParent(parent)
        -- print("借出红将任务,剩余:"..#WPoolMgr.hjrwpool)
        return hjrwview
    else
        table.insert(WPoolMgr.hjrwpool,WHjrwView.new())
        return WPoolMgr.BorrowHjrw(parent)
    end
end

--归还红将任务
function WPoolMgr.ReturnHjrw(hjrwview)
    if hjrwview then
        hjrwview:LeaveParent()
        table.insert(WPoolMgr.hjrwpool, hjrwview)
        -- print("归还红将任务,剩余:"..#WPoolMgr.hjrwpool)
    end
end

--借出资源部队
function WPoolMgr.BorrowZybd(parent)
    if #WPoolMgr.zybdpool > 0 then
        local zybdview = table.remove(WPoolMgr.zybdpool)
        zybdview:SetParent(parent)
        -- print("XP:借资源部队,剩余:"..#WPoolMgr.zybdpool)
        return zybdview
    else
        table.insert(WPoolMgr.zybdpool,WZybdView.new())
        return WPoolMgr.BorrowZybd(parent)
    end
end

--归还资源部
function WPoolMgr.ReturnZybd(zybdview)
    if zybdview then
        zybdview:LeaveParent()
        table.insert(WPoolMgr.zybdpool, zybdview)
        -- print("XP:归还募兵区,剩余:"..#WPoolMgr.mbqpool)
    end
end

--借出资源部队
function WPoolMgr.BorrowRuins(parent)
    if #WPoolMgr.ruinspool > 0 then
        local ruinsview = table.remove(WPoolMgr.ruinspool)
        ruinsview:SetParent(parent)
        -- print("XP:借出废墟,剩余:"..#WPoolMgr.ruinspool)
        return ruinsview
    else
        table.insert(WPoolMgr.ruinspool,WRuinsView.new())
        return WPoolMgr.BorrowRuins(parent)
    end
end

--归还资源部
function WPoolMgr.ReturnRuins(ruinsview)
    if ruinsview then
        ruinsview:LeaveParent()
        table.insert(WPoolMgr.ruinspool, ruinsview)
        -- print("XP:归还废墟,剩余:"..#WPoolMgr.mbqpool)
    end
end

--借出押送部队
function WPoolMgr.BorrowYsbd(parent)
    if #WPoolMgr.ysbdpool > 0 then
        local ysbdview = table.remove(WPoolMgr.ysbdpool)
        ysbdview:SetParent(parent)
        -- print("XP:借出押送部队,剩余:"..#WPoolMgr.ysbdpool)
        return ysbdview
    else
        table.insert(WPoolMgr.ysbdpool,WYsbdView.new())
        return WPoolMgr.BorrowYsbd(parent)
    end
end

--归还押送部队
function WPoolMgr.ReturnYsbd(ysbdview)
    if ysbdview then
        ysbdview:LeaveParent()
        table.insert(WPoolMgr.ysbdpool, ysbdview)
        -- print("XP:归还押送部队,剩余:"..#WPoolMgr.mbqpool)
    end
end

--借出护送战车
function WPoolMgr.BorrowHszc(parent)
    if #WPoolMgr.hszcpool > 0 then
        local hszcview = table.remove(WPoolMgr.hszcpool)
        hszcview:SetParent(parent)
        print("XP:借出护送战车,剩余:"..#WPoolMgr.hszcpool)
        return hszcview
    else
        table.insert(WPoolMgr.hszcpool,WHszcView.new())
        return WPoolMgr.BorrowHszc(parent)
    end
end

--归还护送战车
function WPoolMgr.ReturnHszc(hszcview)
    if hszcview then
        hszcview:LeaveParent()
        table.insert(WPoolMgr.hszcpool, hszcview)
        print("XP:归还护送目标,剩余:"..#WPoolMgr.hszcpool)
    end
end

--借出护送目标
function WPoolMgr.BorrowHsmb()
    if #WPoolMgr.hsmbpool > 0 then
        local hsmbview = table.remove(WPoolMgr.hsmbpool)
        hsmbview:SetParent()
        print("XP:借出护送目标,剩余:"..#WPoolMgr.hsmbpool)
        return hsmbview
    else
        table.insert(WPoolMgr.hsmbpool,WHsmbview.new())
        return WPoolMgr.BorrowHsmb()
    end
end

--归还护送目标
function WPoolMgr.ReturnHsmb(hsmbview)
    if hsmbview then
        hsmbview:LeaveParent()
        table.insert(WPoolMgr.hsmbpool, hsmbview)
        print("XP:归还护送目标,剩余:"..#WPoolMgr.hsmbpool)
    end
end

--借出城池血量
function WPoolMgr.BorrowCcxl(parent)
    if #WPoolMgr.ccxlpool > 0 then
        local ccxlview = table.remove(WPoolMgr.ccxlpool)
        ccxlview:SetParent(parent)
        print("XP:借出城池血量,剩余:"..#WPoolMgr.ccxlpool)
        return ccxlview
    else
        table.insert(WPoolMgr.ccxlpool,WCcxlView.new())
        return WPoolMgr.BorrowCcxl(parent)
    end
end

--归还城池血量
function WPoolMgr.ReturnCcxl(ccxlview)
    if ccxlview then
        ccxlview:LeaveParent()
        table.insert(WPoolMgr.ccxlpool, ccxlview)
        print("XP:归还城池血量,剩余:"..#WPoolMgr.ccxlpool)
    end
end

--借出组队任务
function WPoolMgr.BorrowZdrw(parent)
    if #WPoolMgr.zdrwpool > 0 then
        local zdrwview = table.remove(WPoolMgr.zdrwpool)
        zdrwview:SetParent(parent)
        print("XP:借出组队任务,剩余:"..#WPoolMgr.zdrwpool)
        return zdrwview
    else
        table.insert(WPoolMgr.zdrwpool,WZdrwView.new())
        return WPoolMgr.BorrowZdrw(parent)
    end
end

--归还组队任务
function WPoolMgr.ReturnZdrw(zdrwview)
    if zdrwview then
        zdrwview:LeaveParent()
        table.insert(WPoolMgr.zdrwpool, zdrwview)
        print("XP:归还组队任务,剩余:"..#WPoolMgr.zdrwpool)
    end
end

--借出将军军令
function WPoolMgr.BorrowJjjl(parent)
    if #WPoolMgr.jjjlpool > 0 then
        local jjjlview = table.remove(WPoolMgr.jjjlpool)
        jjjlview:SetParent(parent)
        print("XP:借出将军军令,剩余:"..#WPoolMgr.jjjlpool)
        return jjjlview
    else
        table.insert(WPoolMgr.jjjlpool,WJjjlView.new())
        return WPoolMgr.BorrowJjjl(parent)
    end
end

--归还将军军令
function WPoolMgr.ReturnJjjl(jjjlview)
    if jjjlview then
        jjjlview:LeaveParent()
        table.insert(WPoolMgr.jjjlpool, jjjlview)
        print("XP:归还将军军令,剩余:"..#WPoolMgr.jjjlpool)
    end
end

--借出将军军令
function WPoolMgr.BorrowJjmz(parent)
    if #WPoolMgr.jjmzpool > 0 then
        local jjmzview = table.remove(WPoolMgr.jjmzpool)
        jjmzview:SetParent(parent)
        print("XP:借出将军名字,剩余:"..#WPoolMgr.jjmzpool)
        return jjmzview
    else
        table.insert(WPoolMgr.jjmzpool,WJjmzView.new())
        return WPoolMgr.BorrowJjmz(parent)
    end
end

--归还将军军令
function WPoolMgr.ReturnJjmz(jjmzview)
    if jjmzview then
        jjmzview:LeaveParent()
        table.insert(WPoolMgr.jjmzpool, jjmzview)
        print("XP:归还将军名字,剩余:"..#WPoolMgr.jjmzpool)
    end
end