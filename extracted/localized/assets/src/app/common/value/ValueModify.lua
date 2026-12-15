
ValueModify = ValueModify or {}

ValueModify.value_int    = 1
ValueModify.value_float  = 2
ValueModify.value_bool   = 3
ValueModify.value_string = 4

ValueModify.type = {}
--需要客户端自己更新的数据，调用ModifyValue完成
ValueModify.type.player_id                      = "playerId"
ValueModify.type.player_name                    = "playerName"
ValueModify.type.player_pic                     = "playerPic"
ValueModify.type.headframe                      = "headframe"
ValueModify.type.nation                         = "forceId"
ValueModify.type.server_id                      = "serverId"
ValueModify.type.user_id                        = "userId"
ValueModify.type.ymn_pay_notify_url             = "ymnPayNotifyUrl"
ValueModify.type.recruitCoin                    = "recruitCoin"                 -- 招贤币
--服务器会更新的数据
ValueModify.type.player_lv                      = "playerLv"
ValueModify.type.player_vip                     = "vipLv"
ValueModify.type.player_exp                     = "playerExp"
ValueModify.type.next_Lv_exp                    = "nextLvNeedExp"
ValueModify.type.officialNick                   = "officialNick"
ValueModify.type.officialLv                     = "officialLv"
ValueModify.type.player_fight                   = "fightPower"
ValueModify.type.lumber                         = "lumber"                      -- 木材
ValueModify.type.food                           = "food"                        -- 粮草
ValueModify.type.gold                           = "gold"                        -- 铜币
ValueModify.type.diamond                        = "diamond"                     -- 金币
ValueModify.type.free_jiebing                   = "freeDuplicationTimes"        -- 免费借兵次数
ValueModify.type.use_jiebing_timers             = "usedTimes"                   -- 今日使用幻影次数
ValueModify.type.max_jiebing_timers             = "maxTimes"                    -- 免费借兵次数
ValueModify.type.honor                          = "honor"                       -- 功勋
ValueModify.type.maxHonor                       = "maxHonor"                    -- 当前临界功勋
ValueModify.type.honorChest                     = "honorChest"                  -- 当前宝箱数
ValueModify.type.honorQuestRefreshTimes         = "honorQuestRefreshTimes"      -- 剩余刷新次数
ValueModify.type.maxHonorQuestRefreshTimes      = "maxHonorQuestRefreshTimes"   -- 最大刷新次数
ValueModify.type.honorQuestAcceptTimes          = "honorQuestAcceptTimes"       -- 领取次数
ValueModify.type.unreadMailCount                = "unreadMailCount"             -- 未读邮件数量
ValueModify.type.skillPoint                     = "skillPoint"                  -- 英雄养成技能点
ValueModify.type.contendOpen                    = "contendOpen"                 -- 三国争霸此轮活动是否开启
ValueModify.type.tech                           = "tech"                        -- 科技点
ValueModify.type.duel                           = "duel"                        -- 尊荣值
ValueModify.type.daobi                          = "daobi"                       -- 黄金刀币
ValueModify.type.juedou                         = "juedou"                      -- 决斗之证
ValueModify.type.celerationBi                   = "celerationBi"                -- 庆功勋章
ValueModify.type.banquetBi                      = "banquet"                     -- 宴会币
ValueModify.type.dynastySection                 = "dynastySection"              -- 王朝等级

local check_que = {}

function ValueModify.InitValue(_key, _value)
    if not _value then
        return
    end
    --
    if HighWolfVer("1.0.22") then
        if "number" == type(_value) then
            wolf.ValueModifyMgr:GetInstance():CreateValue_float(_key, _value)
        elseif "boolean" == type(_value) then
            wolf.ValueModifyMgr:GetInstance():CreateValue_bool(_key, _value)
        elseif "string" == type(_value) then
            wolf.ValueModifyMgr:GetInstance():CreateValue_str(_key, _value)
        end
    else
        wolf.ValueModifyMgr:GetInstance():CreateValue(_key, _value)
    end
end

function ValueModify.ModifyValue(_key, _value)
    if not _value then
        return
    end

    local removes = {}
    local value = nil
    for i=1,#check_que do
        local temp = check_que[i]
        value = ValueModify.AddEventListen(temp.key, temp.value)
        if value ~= 0 then
            removes[#removes + 1] = i
        end
    end
    for i=#removes,1,-1 do
        table.remove(check_que,i)
    end
    --
    if HighWolfVer("1.0.22") then
        if "number" == type(_value) then
            wolf.ValueModifyMgr:GetInstance():ModifyValue_float(_key, _value)
        elseif "boolean" == type(_value) then
            wolf.ValueModifyMgr:GetInstance():ModifyValue_bool(_key, _value)
        elseif "string" == type(_value) then
            wolf.ValueModifyMgr:GetInstance():ModifyValue_str(_key, _value)
        end
    else
        wolf.ValueModifyMgr:GetInstance():ModifyValue(_key, _value)
    end
end

function ValueModify.GetValue(_key)
    local v = wolf.ValueModifyMgr:GetInstance():GetValue(_key)
    if v then
        if ValueModify.value_float == v:GetValueType() then
            return v:GetValue_float()
        elseif ValueModify.value_bool == v:GetValueType() then
            return v:GetValue_bool()
        elseif ValueModify.value_string == v:GetValueType() then
            return v:GetValue_str()
        end
    end
    return nil
end

function ValueModify.AddEventListenQue( _key, _fun )
    local temp = {["key"] = _key, ["value"] = _fun}
    check_que[#check_que + 1] = temp
end

function ValueModify.AddEventListen(_key, _fun)
    local v = wolf.ValueModifyMgr:GetInstance():GetValue(_key)
    if v then
        return v:AddEventLuaMult(Evt.Evt_Core_Value_Modify, _fun)
    end
    return 0
end

function ValueModify.RemoveEventListen(_key, _fun_id)
    local v = wolf.ValueModifyMgr:GetInstance():GetValue(_key)
    if v then
        v:RemoveEventLuaMult(Evt.Evt_Core_Value_Modify, _fun_id)
    end
end

function ValueModify.Init(_msg)
    wolf.ValueModifyMgr:GetInstance():ClearValue()
    for _key, _value in pairs(_msg) do
        ValueModify.InitValue(_key, _value)
    end
    --将客户端自己需要更新的数据创建出来
    if not ValueModify.GetValue(ValueModify.type.lumber) then
        ValueModify.InitValue(ValueModify.type.lumber,   500000)
    end 

    ValueModify.InitValue(ValueModify.type.player_id,   PlayerData.id)
    ValueModify.InitValue(ValueModify.type.player_name, PlayerData.name)
    ValueModify.InitValue(ValueModify.type.nation,      PlayerData.force)
    ValueModify.InitValue(ValueModify.type.player_pic,  PlayerData.playerPic)
    ValueModify.InitValue(ValueModify.type.headframe,  PlayerData.headframe)
    ValueModify.InitValue(ValueModify.type.server_id,   PlayerData.serverId)
    ValueModify.InitValue(ValueModify.type.user_id,     PlayerData.userId)
    ValueModify.InitValue(ValueModify.type.ymn_pay_notify_url, PlayerData.ymnPayNotifyUrl)
    ValueModify.InitValue(ValueModify.type.recruitCoin, PlayerData.recruitCoin)
    --
    PlayerData.InitValueModify()
    MainUI.InitValueModify()
    UITitle.InitValueModify()
end

function ValueModify.Update(_msg)
    for _key, _value in pairs(_msg["data"]) do
        if ValueModify.GetValue(_key) ~= _value then
            ValueModify.ModifyValue(_key, _value)
        end
    end
end
