UpgradeMgr = tableEx("UpgradeMgr",UpgradeMgr)

UpgradeMgr.level_up_data = nil
UpgradeMgr.level_up_state = false --默认关闭 三国争霸 皇城 战斗中关闭 战斗结算 世界 主城开启
UpgradeMgr.close_call_back = nil

UpgradeMgr.ui_root = nil

function UpgradeMgr.Init()    
end

function UpgradeMgr.Free()
    UpgradeMgr.ui_root = nil
    UpgradeMgr.level_up_data = nil
end

function UpgradeMgr.Start()
end

function UpgradeMgr.Over()
end

function UpgradeMgr.ToTopView()
end

function UpgradeMgr.ShowUpgradeView(callback)
    local playerData, rewardList, futureList = UpgradeMgr.FormatLevelUpData(UpgradeMgr.level_up_data)
    PageMgr.OpenView("src.app.upgrade.UpgradeView", Common.Pack(playerData, rewardList, futureList, callback))
    UpgradeMgr.level_up_data = nil
end

function UpgradeMgr.FormatLevelUpData(metaData)
    if not metaData then return end
    local playerData = {playerLv = metaData.playerLv, prevLv = metaData.prevLv, curLv = metaData.curLv}
    local rewardList = {}
    --取最多三个数据
    local maxNum = 3
    if maxNum < #metaData.rewardList then
        for i = 1, maxNum do
            table.insert(rewardList, metaData.rewardList[i])
        end
    else
        rewardList = metaData.rewardList
    end
    local futureList = {}
    local leftNum = maxNum - #rewardList
    for i = 1, leftNum do
        table.insert(futureList, metaData.futureList[i])
    end
    return playerData, rewardList, futureList
end

--升级推送
function UpgradeMgr.PlayerLvUp(data)
    UpgradeMgr.level_up_data = data --只接受最后一条 覆盖原来的信息
    UpgradeMgr.CheckLevelUp()
    WorldMgr.PlayerLvUp()
end

--开启关闭levlup
function UpgradeMgr.SetLevelUpState(state, callback)
    UpgradeMgr.level_up_state = state
    return UpgradeMgr.CheckLevelUp(callback)
end

--主动show出开启界面
function UpgradeMgr.CheckLevelUp(callback)
    if true == UpgradeMgr.CanShowView() then
        UpgradeMgr.ShowUpgradeView(callback)
        return true
    end
    return false
end

--判断是否可以显示，依赖于所在的模块 功能开启的数据是否存在
function UpgradeMgr.CanShowView()
    if PageMgr.IsInWorldScene() or PageMgr.IsInCapitalScene() then
        if true == UpgradeMgr.level_up_state and nil ~= UpgradeMgr.level_up_data then
            return true
        else
            return false
        end
    else
        return false
    end
end

--判断页面是否在show
function UpgradeMgr.IsPlayerLvUpShow()
    return PageMgr.IsViewOpened("UpgradeView")
end