local UIMainActivityConfigMgr = {}
UIMainActivityConfigMgr.UITYPE = {
                                    EXTERNAL = 0,--外部
                                    -- INTERNAL = 1--内部
}
UIMainActivityConfigMgr.STAICSIGNS = {
                                        MORE            = "more",
                                        SIGN            = 0,
                                        FRISTCHARGE     = 4,
                                        CHARGE          = 5,
                                        DOWNLOAD        = 6,
                                        CORPS           = 10,
                                        XSTH            = "special_charge",
                                        RETURN          = "return_activity",
                                        VIPSIGN         = 1024,
                                        LT              = 2048,
                                        KFLT            = 2049,
                                        QQVIPGIFT       = 3000,
                                        HJGH            = 3001,
                                        LTGH            = 2050,
                                        REINCUSTOM      = 3049,
                                        SECREATARENA    = 3069,
                                        COSTRANK        = "diamond_rank",
                                        CONFRONTATION   = "CONFRONTATION",
                                        GODGENERAL      = "seek_hero",
                                        BIGDAILYGIFT    = "daily_gift",
                                        YUNYOUSHENZHOU  = "dice",
                                        ALLSTARGAME     = "all_star",
                                    }

local Activities = {}

Activities[UIMainActivityConfigMgr.STAICSIGNS.SIGN] = {
    name = "sign_in_sign",
    func = function ( datas )
        PageMgr.OpenView("src.app.sign_in.control.SignInMgr")
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_icon_qiandao"
}

Activities["seven_day"] = {
    name = "seven_name_text",
    func = function (  )
        PageMgr.OpenMgr("SevenMgr")
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    effect = true,
    img = "seven_icon"
}

Activities["question"] = {
    name = "question_name_text",
    func = function ( datas )
        local question = require "src.app.fun_other.Questionnaire"
        question.Start(datas)
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = nil
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.FRISTCHARGE] = {
    name = "frist_charge",
    func = function ( datas )
        PageMgr.OpenView("src.app.activity.subAct.FirstCharge.FirstChargeView")
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    img = "icon_shengji_shouchong"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.CHARGE] = {
    name = "title_chongzhi",
    func = function ( datas )
        PageMgr.OpenMgr("ChargeMgr")
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    img = "icon_shengji_chongzhi"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.DOWNLOAD] = {
    name = "download_package_main_ui",
    func = function ( datas )
        PageMgr.OpenView("src.app.package.view.ZipPackageView", Common.Pack(nil), Common.Pack(nil), false)
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_xiazai"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.CORPS] = {
    name = "corps",
    func = function ( datas )
        PageMgr.OpenMgr("CorpsMgr")
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    img = "icon_shengji_wujiang"
}

Activities["operation_seven"] = {
    name = "seven_sp_title",
    func = function ( datas )
        PageMgr.OpenMgr("SevenMgr",{true,nil,datas.entranceName})
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    effect = true,
    img = "btn_seven"
}

Activities["new_operation_seven"] = {
    name = "seven_sg",
    func = function ( datas )
        PageMgr.OpenMgr("SevenMgr",{true,true,datas.entranceName})
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    effect = true,
    img = "btn_seven"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.SECREATARENA] = {
    name = "title_secretArena",
    func = function ( datas )
        PageMgr.OpenMgr("SecretArenaMgr", Common.Pack(nil))
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_icon_longzhenghudou"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.GODGENERAL] = {
    name = "generals_activity",
    func = function ( datas )
        PageMgr.OpenView("src.app.activity.subAct.GeneralAct.GeneralActView",Common.Pack(datas.activityId))
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    effect = true,
    img = "btn_icon_zhanhuoshenjiang"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.BIGDAILYGIFT] = {
    name = "大篷车",
    func = function ( datas )
        PageMgr.OpenView("src.app.activity.subAct.BigDailyGiftAct.BigDailyGiftView")
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_icon_zhanhuoshenjiang"
}

--new_operation_seven

-- 渠道特别需求
if SdkMgr.CallGetVIPEnable() == true then
    Activities[UIMainActivityConfigMgr.STAICSIGNS.VIPSIGN] = {
        name = "vip_sign",
        func = function ( datas )
            PageMgr.OpenView("src.app.highVip.HighVipView")
        end,
        type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
        img = "btn_icon_vip"
    }
end

Activities[UIMainActivityConfigMgr.STAICSIGNS.LT] = {
    name = "duel_title",
    func = function ( datas )
        ArenaMgr.EnterArena(ArenaMgr.ARENA_TYPE.Native)
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_icon_leitai"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.KFLT] = {
    name = "cross_duel_title",
    func = function ( datas )
        ArenaMgr.EnterArena(ArenaMgr.ARENA_TYPE.Cross)
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_shijie_kuafu"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.LTGH] = {
    name = "title_arenaCelebrate",
    func = function ( datas )
        PageMgr.OpenMgr("ArenaCelebrateMgr", Common.Pack(nil))
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_shijie_kuafu"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.HJGH] = {
    name = "congratulate_info_name",
    func = function ( datas )
        CongratulateMgr.ShowCongratulateList(true)
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_shijie_gonghehongjiang"
}

if ProductLine.efunRPIN then
    Activities[UIMainActivityConfigMgr.STAICSIGNS.REINCUSTOM] = {
        name = "title_rpin_custom",
        func = function ( datas )
            Utils.OpenUrl("https://www.facebook.com/172747206665723")
        end,
        type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
        img = "btn_shijie_gonghehongjiang"
    }
end

Activities[UIMainActivityConfigMgr.STAICSIGNS.XSTH] = {
    name = "preferential_activity",
    func = function ( datas )
        PageMgr.OpenView("src.app.activity.subAct.Preferential.PreferentialView", Common.Pack(datas.activityId))
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = nil
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.RETURN] = {
    name = "title_return",
    func = function ( datas )
        PageMgr.OpenMgr("ReturnMgr")
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_icon_x_chongfansanguo"
}

Activities[WEvtMgr.TP.KFYZ] = {
    name = "title_Kuafuyuanzheng",
    func = function ( datas )
        
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_shijie_gonghehongjiang"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.COSTRANK] = {
    name = "activity_cost_rank_title",
    func = function ( datas )
        PageMgr.OpenMgr("CostActRankMgr",{datas.activityId})
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    img = "btn_shijie_paihang"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.CONFRONTATION] = {
    name = "cross_nation_confrontation",
    func = function ( datas )
        PageMgr.OpenMgr("ConfrontationEnterMgr")
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_icon_qunxiongzhulu"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.ALLSTARGAME] = {
    name = "all_star_game",
    func = function ( datas )
        PageMgr.OpenMgr("AllStarGameEnterMgr")
    end,
    type = UIMainActivityConfigMgr.UITYPE.INTERNAL,
    img = "btn_icon_all_star"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.MORE] = {
    name = "more",
    func = function ( datas )
        MainUI.ChangeActivetyVisible()
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    img = "btn_shijie_icon_gengduo"
}

Activities[UIMainActivityConfigMgr.STAICSIGNS.YUNYOUSHENZHOU] = {
    name = "yysz_title",
    func = function ( datas )
        PageMgr.OpenMgr("YunYouShenZhouMgr")
    end,
    type = UIMainActivityConfigMgr.UITYPE.EXTERNAL,
    img = "btn_icon_yunyoushenzhou"
}

function UIMainActivityConfigMgr.GetActInfo( active_id,icon_name )
    print("UIMainActivityConfigMgr:GetActInfo")
    if type(active_id) == "string" then
        local pos = string.find(active_id,"+")
        if pos then
            active_id = string.sub(active_id,1,pos - 1)
        end
    end
    
    return clone(Activities[active_id])
end
--16,24 -12,-13 -25,15 -11,47 16,60 44,45 57,15 46,-13
function UIMainActivityConfigMgr.RunNodeBGAction( node )
    -- local xTime = MissionBarConstant.BarWidth / MissionBarConstant.ParticleSpeed
    -- local yTime = richTextSize.y / MissionBarConstant.ParticleSpeed
    local time = 0.6
    local moveAction1 = wolf.DoMoveTo:Create(time, cc.p(-12,-13))
    local mvoeActoin2 = wolf.DoMoveTo:Create(time, cc.p(-25,15))
    local moveAction3 = wolf.DoMoveTo:Create(time, cc.p(-11,47))
    local mvoeActoin4 = wolf.DoMoveTo:Create(time, cc.p(16,60))
    local mvoeActoin5 = wolf.DoMoveTo:Create(time, cc.p(44,45))
    local mvoeActoin6 = wolf.DoMoveTo:Create(time, cc.p(57,15))
    local mvoeActoin7 = wolf.DoMoveTo:Create(time, cc.p(46,-13))
    local mvoeActoin8 = wolf.DoMoveTo:Create(time, cc.p(16,-24))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4,mvoeActoin5,mvoeActoin6,mvoeActoin7,mvoeActoin8)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    node:RemoveAllAction()
    node:SetLocalPos(cc.p(16,-24))
    node:Show()
    node:RunAction(repeatForver)
end

return UIMainActivityConfigMgr