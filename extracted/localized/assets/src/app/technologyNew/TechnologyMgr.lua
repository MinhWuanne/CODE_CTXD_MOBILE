TechnologyMgr = tableEx("TechnologyMgr", TechnologyMgr)
require("src.app.technologyNew.model.TechnologyConfig")

TechnologyMgr.TechbtnStatus = 
{
    Locked = 0,  -- 未激活
    Study = 1,   -- 可研究
    Active = 2,  -- 已激活
    Shortage = 3,-- 资源不足
    Full = 4,    -- 小科技等级升满
}

TechnologyMgr.TechType = 
{
    Base = 0,
    SmallTech = 1,
    Chest = 2,
    BigTech = 3,
    HonorChest = 4,
}

function TechnologyMgr.Init()
end

function TechnologyMgr.Free()
end

function TechnologyMgr.Alloc()
    TechnologyMgr.view_root = nil
    TechnologyMgr.view_root = nil
    TechnologyMgr.view_class = nil
    TechnologyMgr.TechnologyDataCtrl = nil
    TechnologyMgr.TechnologyTopCtrl = nil
    TechnologyMgr.techCnt = 13 --科技数据默认

end

function TechnologyMgr.Start(techId)
    TechnologyMgr.Alloc()
    TechnologyMgr.view_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/technology.layout")

    TechnologyMgr.TechnologyDataCtrl = require("src.app.technologyNew.ctrl.TechnologyCtrl").new()
    TechnologyMgr.TechnologyDataCtrl:Start()
    TechnologyMgr.TechnologyTopCtrl = require("src.app.technologyNew.ctrl.TechnologyTopCtrl").new()
    TechnologyMgr.TechnologyTopCtrl:Start()
    
    TechnologyMgr.ShowTechnologyView(techId)

    TechnologyMgr.hero_data = Config.GetDataWithId("hero", "id")
end

function TechnologyMgr.Over()    
    if TechnologyMgr.view_class then
        TechnologyMgr.view_class:Over()
        TechnologyMgr.TechnologyTopCtrl:Over()

        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/technology.layout")

        AudioMgr.StopAllSounds()
        TechnologyMgr.Alloc()
    end
end

function TechnologyMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/technology.layout")
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/technology_top.layout")
end

function TechnologyMgr.ShowTechnologyView()
    TechnologyMgr.view_class = require("src.app.technologyNew.view.TechnologyView").new(TechnologyMgr.view_root)
    TechnologyMgr.view_class:Start()
    TechnologyMgr.can_touch = true

    UITitle.SetTitle("TechnologyMgr", "technology.layout", 0, "title_keji")
end

function TechnologyMgr.ShowChestReward(techId, child_info, callback)
    local cdt_name = TechnologyMgr.TechnologyDataCtrl:GetTechChildActiveCdt(techId, child_info.techId)

    local rewardList = {}
    for _, v in pairs(child_info.rewards) do
        table.insert(rewardList, UIicon.SacrificeRwdData(v))
    end
    if child_info.unlock then
        if not child_info.canUpgrade then
            PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewardList, RewardsState.received, "mission_reward_chest", cdt_name, DialogSign.none))
        else
            local function GetChest()
                TechnologyMgr.Upgrade(techId, child_info, true)
            end
            PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewardList, RewardsState.available, "mission_reward_chest", cdt_name, DialogSign.none, GetChest))
        end
    else
        PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewardList, RewardsState.unavailable, "mission_reward_chest", cdt_name, DialogSign.none))
    end
end

function TechnologyMgr.Upgrade(techId, child_info, getReward, closeself, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if closeself then
                PageMgr.CloseView()
            end
            TechnologyMgr.TechnologyDataCtrl:ResetTechInfoById(function()
                local idx = TechnologyMgr.TechnologyDataCtrl:GetTechChildIndex(techId, child_info.techId)
                TechnologyMgr.view_class:UpdateTechChildByIndex(techId, idx)
                if callback then
                    callback()
                end
            end)
            
            if true == getReward then
                local rewards = recv_data.data.reward
                local _r = {}
                for i=1,#rewards do
                    local reward = recv_data.data.reward[i]
                    local _t = {}
                    if 9 == reward.type then
                        _t.type = 9
                        _t.itemId = reward.itemId
                        _t.heroId = reward.heroInfo.heroId
                        _t.champId = reward.heroInfo.champId
                        _t.pic = reward.heroInfo.pic
                        _t.quality = tonumber(TechnologyMgr.hero_data[tostring(reward.heroInfo.heroId)].aptitude)
                        _t.name = reward.name
                        _t.num = reward.num
                    else
                        _t = reward
                    end
                    _r[#_r + 1] = _t
                end
                Utils.ShowRewards(rewards, function() end)
            else
                TechnologyMgr.ShowTips(child_info)
                AudioMgr.PlaySound(AudioMgr.UISound.Build, false)
            end
        end
    end
    local net_msg = {}
    net_msg["techId"] = child_info.techId
    Network.Send_A("tech@upLv", net_msg, Recv)
end

--------------------------------show tips---------------------------------

local tips_map = {"att", "def", "maxHp", "sp", "maxSp", "crit", "antiCrit", "hit", 
                    "dodge", "extraDamage", "reduceDamage", "multiAtt"}
function TechnologyMgr.ShowTips(child_info)
    local data = {}
    local title = Utils.GenerateHtmlStr({string.format(Utils.GetString("technology_child_tech_active"), child_info.name), "new_common", 30})
    table.insert(data, title)

    for i, attr in ipairs(child_info.nextattrs) do
        local attr_name = string.format(Utils.GetString("tech_tech_attr_promote"), child_info.intro .. attr:GetNameString())
        local attr_val  = attr:GetValueString()
        local html_str = Utils.GenerateHtmlStr({attr_name, "new_common", 30}, {" " .. attr_val, "new_ts2", 30})
        table.insert(data, html_str)
    end

    --
    local timer = nil
    local index = 1
    local count = table.nums(data)
    local function DelayTime()
        if index > count then
            wolf.TimerMgr:GetInstance():RemoveTimer(timer)
            timer = nil
            return
        end
        --
        MessageInfo.ShowMsgTechnology(data[index])
        --
        index = index + 1
    end
    DelayTime()
    timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 0.5, false)
end

function TechnologyMgr.GetFirstLevelBtn()
    return TechnologyMgr.view_class:GetTechIconByIdx(1)
end

--获取科技研究按钮
function TechnologyMgr.GetDevlopeBtn()
    return wolf.UnitUIMgr:GetUINode(PageMgr.GetCurPage():GetConfirmBtn(), "btn")
end