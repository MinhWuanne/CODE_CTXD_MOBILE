CostLimitMgr = CostLimitMgr or {}

-- 枚举购买限制的地方
-- 需要在语言表引入对应的文字
CostLimitMgr.Type =
{
    --
    SacrificeExp               = 111, -- 经验祭祀
    SacrificeCoin              = 112, -- 金币祭祀
    SacrificeFeat              = 113, -- 战功册祭祀
    SacrificeEquipment         = 114, -- 装备祭祀
    SacrificeEquipmentRefine   = 115, -- 装备精炼石祭祀
    SacrificeTreasure          = 116, -- 宝物祭祀
    SacrificeTreasureRefine    = 117, -- 宝物精炼丹祭祀
    SacrificeSuitsExp          = 118, -- 命格经验祭祀
    --
    CastingCar                 = 121, -- 铸造战车
    CastingCarMaterial         = 122, -- 熔炼神石
    --
    BaguashanDivination        = 131, -- 卦台山卜卦
    --
    BuyCoinToken               = 141, -- 购买招贤币招贤
    BuyExperienceBook          = 162, -- 购买经验卷轴
    BuyVipGift                 = 171, -- 购买VIP礼包
    BuyMysteriousProp          = 181, -- 神秘商店购买道具
    --
    HeroReborn                 = 151, -- 重生
    HeroReplaceAnother         = 152, -- 武将轮回
    --
    TreasureExchangeAttribute  = 161, -- 宝物交换随机属性
    --
    BuildingAcceleration       = 191, -- 建筑加速
    --
    EmperorCityChanllengeTimes = 201, -- 皇城挑战次数
    --
    HeroGhost                  = 211, -- 释放武将幻影
    --
    ActivityExchange           = 221, -- 活动兑换
    SearchFamous               = 222, -- 寻访名士

    ArenaDoubleReward          = 231, -- 擂台奖励翻倍
    Fund                       = 261, -- 开服基金
    FlopReset                  = 271, -- 翻牌活动重置次数
    SacrificeHeroStar          = 281, -- 将星祭祀
    SuitsExchange              = 291, -- 命格交换
    ReturnActBuy               = 292, -- 重返三国元宝购买

    LotteryActBuyCoin          = 301, -- 限时寻宝
}

function CostLimitMgr.Init()
    if ProductLine.UseMainland == true then
        if RoleLocalData.GetValueForKey(CostLimitMgr.Type.HeroGhost) == nil then
            RoleLocalData.SetValueForKey(CostLimitMgr.Type.HeroGhost, true)
        end
    else
        --do nothing.
    end
end

function CostLimitMgr.Free()
end

function CostLimitMgr.Start()
end

function CostLimitMgr.Over()
end

-- 因消费提示可提前设置不显示
function CostLimitMgr.PassGuide(cost_type)
    if cost_type == CostLimitMgr.Type.SacrificeExp then
        local guide = GuideMgr.gsearch:GetCurGuide(GuideMgr.curpid)
        if guide and guide.page then
            if string.find(guide.page, "CostLimitView") ~= nil then
                GuideMgr.gwaiting.Hide(true)
                GuideMgr.SkipGuideStep()
            end
        end
    end
end

function CostLimitMgr.CostDiamond(cost_type, cost_number, callback)
    if ProductLine.UseCostLimit == false or cost_type == nil or cost_number == nil or cost_number <= 0 then
        CostLimitMgr.PassGuide(cost_type)
        --
        if callback ~= nil then
            callback()
        end
    elseif RoleLocalData.GetValueForKey(cost_type, false) == true then
        CostLimitMgr.PassGuide(cost_type)
        --
        if callback ~= nil then
            callback()
        end
    else
        PageMgr.OpenView("src.app.costLimit.CostLimitView", Common.Pack(cost_type, cost_number, function (comfirm_buy, set_ignore)
            --
            if set_ignore == true then
                RoleLocalData.SetValueForKey(cost_type, true)
            end
            --
            if comfirm_buy == true and callback ~= nil then
                callback()
            end
        end))
    end
end

function CostLimitMgr.GetCostType(index)
    local key_index = 0
    for key, value in pairs(CostLimitMgr.Type) do
        key_index = key_index + 1
        if index == key_index then
            return value
        end
    end

    return CostLimitMgr.Type.SacrificeExp
end

function CostLimitMgr.GetCostTypeCount()
    local count = 0

    for key, value in pairs(CostLimitMgr.Type) do
        count = count + 1
    end
    
    return count
end