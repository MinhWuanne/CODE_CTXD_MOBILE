
PlayerData = PlayerData or {}

PlayerData.item = {}
PlayerData.item.jiebing                 = 1     -- 借兵
PlayerData.item.zhengzhaoling           = 2     -- 征召令
PlayerData.item.cuizi                   = 3     -- 锤子
PlayerData.item.vip_gongxunbaoxiang     = 4     -- vip功勋宝箱

function PlayerData.InitID( data )
    PlayerData.id                              = data["playerId"]
    PlayerData.uniqueId                        = data["uniqueId"]
end

function PlayerData.InitSimple(data)
    PlayerData.id                           = data["playerId"]
    PlayerData.name                         = data["playerName"]
    PlayerData.force                        = data["forceId"]
    PlayerData.sessionKey                   = data["sessionKey"]
    PlayerData.serverId                     = data["serverId"]
    PlayerData.userId                       = data["userId"]
    PlayerData.uniqueId                     = data["uniqueId"]
    PlayerData.player_lv                    = data["playerLv"]
    PlayerData.player_vip                   = data["vipLv"]
end

function PlayerData.Init(data)
    PlayerData.id                           = data["playerId"]
    PlayerData.name                         = data["playerName"]
    PlayerData.force                        = data["forceId"]
    PlayerData.playerPic                    = data["playerPic"]
    PlayerData.headframe                    = data["headframe"]
    PlayerData.changeNameTimes              = data["changeNameTimes"]
    PlayerData.sessionKey                   = data["sessionKey"]
    PlayerData.chargeItemTip                = data["chargeItemTip"]
    PlayerData.isAdult                      = data["isAdult"] --防沉迷
    PlayerData.serverId                     = data["serverId"]
    PlayerData.userId                       = data["userId"]
    PlayerData.ymnPayNotifyUrl              = data["ymnPayNotifyUrl"]
    PlayerData.uniqueId                     = data["uniqueId"] --显示在玩家信息的id
    PlayerData.firstChargeBag               = data.updateData["firstChargeBag"]
    PlayerData.officialLv                   = data["officialLv"]
    PlayerData.isCounsellor                 = data["isCounsellor"]
    PlayerData.counsellorMode               = data["counsellorMode"]
    PlayerData.isShowPseudoRed              = data.updateData["isShowPseudoRed"]
    PlayerData.shareUrl                     = data["shareUrl"]
    PlayerData.shareServerUrl               = data["shareServerUrl"]
    PlayerData.isAdult                      = data["isAdult"]
    PlayerData.isAuth                       = data["isAuth"]
    PlayerData.recruitCoin                  = data.updateData["recruitCoin"]
    PlayerData.goldenVipEntrySwitch         = data.updateData["goldenVipEntrySwitch"]
    PlayerData.startServerDay               = data["startServerDay"]
    PlayerData.forceInfo                    = data["forceInfo"] or {}
    PlayerData.celerationBi                 = data["celerationBi"] or 0
    PlayerData.banquetBi                    = data["banquet"] or 0
    PlayerData.dynastySection               = data["dynastySection"] or 0
    if PlayerData.goldenVipEntrySwitch == 1 and not ProductLine.UseSixWaves then
        MainUI.AddActivetyQue(1024)
    else
        MainUI.RemoveActivety(1024)
    end
    PlayerData.CheckPseudoRed()
    NationMgr.SetCounsellorEnable()
    --
    SdkMgr.GetRoleInfoComplete()
end

function PlayerData.InitValueModify()
    --½«player³£ÓÃµÄÊý¾Ý³õÊ¼»¯
    PlayerData.player_lv    = ValueModify.GetValue(ValueModify.type.player_lv)
    PlayerData.player_vip   = ValueModify.GetValue(ValueModify.type.player_vip)
    PlayerData.player_exp   = ValueModify.GetValue(ValueModify.type.player_exp)
    PlayerData.next_Lv_exp  = ValueModify.GetValue(ValueModify.type.next_Lv_exp)
    PlayerData.player_fight = ValueModify.GetValue(ValueModify.type.player_fight)
    PlayerData.player_food  = ValueModify.GetValue(ValueModify.type.food)


    --¼àÌýÊý¾ÝµÄ±ä»¯
    local function PlayerName()
        PlayerData.name = tostring(ValueModify.GetValue(ValueModify.type.player_name))
    end
    ValueModify.AddEventListen(ValueModify.type.player_name, PlayerName)
    local function PlayerPic()
        PlayerData.playerPic = ValueModify.GetValue(ValueModify.type.player_pic)
    end
    ValueModify.AddEventListen(ValueModify.type.player_pic, PlayerPic)
    local function PlayerHeadframe()
        PlayerData.headframe = ValueModify.GetValue(ValueModify.type.headframe)
    end
    ValueModify.AddEventListen(ValueModify.type.headframe, PlayerHeadframe)
    local function PlayerLv()
        local o_level = PlayerData.player_lv
        PlayerData.player_lv = ValueModify.GetValue(ValueModify.type.player_lv)
        if ProductLine.UseSixWaves and o_level and o_level > 0 and PlayerData.player_lv > o_level then
            HwSdkMgr.SendLevelUpEvent( PlayerData.player_lv )
        end
        WFuncMgr.LevelUpdate()
        SdkMgr.CallSubmitData("levelUp")
    end
    ValueModify.AddEventListen(ValueModify.type.player_lv, PlayerLv)
    local function PlayerVip()
        local temp = PlayerData.player_vip
        PlayerData.player_vip = ValueModify.GetValue(ValueModify.type.player_vip)
        if ProductLine.useMobo then
            SdkMgr.CallSubmitData("vipUp")
        else
            SdkMgr.CallSubmitData("levelUp")
        end 
        -- TrackerMgr.SendRPinTrace(TrackerMgr.UserEventKey.RoleUpVIP,{})
        -- TrackerMgr.SendXMTrace(TrackerMgr.UserEventKey.RoleUpVIP,{})
        if temp ~= PlayerData.player_vip then
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.RoleUpVIP, PlayerData.player_vip)
        end
    end
    ValueModify.AddEventListen(ValueModify.type.player_vip, PlayerVip)

    local function PlayerExp()
        PlayerData.player_exp = ValueModify.GetValue(ValueModify.type.player_exp)
    end
    ValueModify.AddEventListen(ValueModify.type.player_exp, PlayerExp)

    local function PlayerNextLevelExp()
        PlayerData.next_Lv_exp = ValueModify.GetValue(ValueModify.type.next_Lv_exp)
    end
    ValueModify.AddEventListen(ValueModify.type.next_Lv_exp, PlayerNextLevelExp)

    local function PlayerFight()
        PlayerData.player_fight = ValueModify.GetValue(ValueModify.type.player_fight)
    end
    ValueModify.AddEventListen(ValueModify.type.player_fight, PlayerFight)

    local function PlayerFood()
        PlayerData.player_food = ValueModify.GetValue(ValueModify.type.food)
    end
    ValueModify.AddEventListen(ValueModify.type.food, PlayerFood)

    local function PlayerCelerationBi()
        PlayerData.celerationBi = ValueModify.GetValue(ValueModify.type.celerationBi)

    end
    ValueModify.AddEventListen(ValueModify.type.celerationBi, PlayerCelerationBi)

    local function PlayerBanquetBi()
        PlayerData.banquetBi = ValueModify.GetValue(ValueModify.type.banquetBi)
    end
    ValueModify.AddEventListen(ValueModify.type.banquetBi, PlayerBanquetBi)

    local function DynastySection(  )
        PlayerData.dynastySection = ValueModify.GetValue(ValueModify.type.dynastySection)
    end
    ValueModify.AddEventListen(ValueModify.type.dynastySection, DynastySection)
end

function PlayerData.GetChargeItemTip(item)
    return PlayerData.chargeItemTip[item]
end

--玩家是否是官员
function PlayerData.GetIsOffical()
    return PlayerData.officialLv < 5 and PlayerData.officialLv > 0
end

--玩家是否还有运营活动没有点击
function PlayerData.CheckPseudoRed( )
    print("PlayerData.CheckPseudoRed")
    local key = PlayerData.uniqueId .. "PseudoRed"
    local time = RoleLocalData.GetValueForKey(key.."_time")
    local value = RoleLocalData.GetValueForKey(tostring(key))
    local real_time = math.ceil(RoleInfoMgr.login_time / 1000) + (os.clock() - RoleInfoMgr.login_clock )
    local dis_day = 0
    if time and time:len() > 1 then
        time = tonumber(time)
        print(time)
        print(real_time)
        print(os.date("%m",time))
        print(os.date("%d",time))
        dis_day = tonumber(os.date("%d",real_time)) * 30 - tonumber(os.date("%d",time)) * 30 + tonumber(os.date("%m",real_time)) - tonumber(os.date("%m",time))
        print("dis_day")
        print(dis_day)
        print(value)
        if dis_day > 0 then
            time = tostring(real_time)
            value = PlayerData.isShowPseudoRed
            RoleLocalData.SetValueForKey(key.."_time",time)
            RoleLocalData.SetValueForKey(tostring(key),value)
        else
            PlayerData.isShowPseudoRed = value
            PlayerData.isShowPseudoRed = false
        end
    else
        time = tostring(real_time)
        RoleLocalData.SetValueForKey(key.."_time", time)
        RoleLocalData.SetValueForKey(tostring(key),PlayerData.isShowPseudoRed)
    end
end

function PlayerData.SetPseudoRed( value )
    print("PlayerData.SetPseudoRed")
    print(value)
    local real_time = math.ceil(RoleInfoMgr.login_time / 1000) + (os.clock() - RoleInfoMgr.login_clock )
    local key = PlayerData.uniqueId .. "PseudoRed"
    PlayerData.isShowPseudoRed = value
    RoleLocalData.SetValueForKey(key.."_time",tostring(real_time))
    RoleLocalData.SetValueForKey(tostring(key),PlayerData.isShowPseudoRed)
    local key = PlayerData.uniqueId .. "PseudoRed"
    local value = RoleLocalData.GetValueForKey(tostring(key))
    print(value)
end

function PlayerData.ModifyNationName( forceInfo )
    if forceInfo then
        PlayerData.forceInfo = forceInfo
    end
end
