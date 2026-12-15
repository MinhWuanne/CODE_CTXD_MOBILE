local RoleInfoMainView = class("RoleInfoMainView",require("src.app.common.view.UIDialogNew"))


--rule
function RoleInfoMainView:ctor(root,ower)
    print("RoleInfoMainView:ctor(root,ower)!!!!!!!!!!!!!!!!!!!!")
    self.super.ctor(self,DialogType.tishi)
    root = RoleInfoMgr.view.ui
    RoleInfoMgr.view.layout_main = self
    self.system = wolf.UnitUIMgr:GetUINode(root, "Layout_main/Panel_content/Panel_system")
    self.push = wolf.UnitUIMgr:GetUINode(root, "Layout_main/Panel_content/Panel_push")
    self.info = wolf.UnitUIMgr:GetUINode(root, "Layout_main/Panel_content/Panel_info")
    self.code = wolf.UnitUIMgr:GetUINode(root, "Layout_main/Panel_content/Panel_code")
    self.tips = wolf.UnitUIMgr:GetUINode(root, "Layout_main/Panel_content/panel_tips")
    self:Hide()
    self.Layout_main =  wolf.UnitUIMgr:GetUINode(root, "Layout_main/Panel_content")
    local label_version = wolf.UnitUIMgr:GetUINode(root, "Layout_main/Panel_content/label_version/label_value")
    label_version:SetTextStr(tostring(ClientLocalData.ClientVersion()))
    self.timer = nil
    self.is_cd = false
    self.web = wolf.UnitUIMgr:GetUINode(root, "Layout_main/Panel_content/web_main")
    local function Close( ... )
        PageMgr.CloseView()
        self.web:Hide()
    end
    local close = wolf.UnitUIMgr:GetUINode(self.web, "panel_web_close/close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,Close)

    local img_red = wolf.UnitUIMgr:GetUINode(self.system, "img_red")
    MainUI.ShowCodeRed(img_red,"code")
end

function RoleInfoMainView:Start()
    print("RoleInfoMainView:Start(root,ower)!!!!!!!!!!!!!!!!!!!!!!!!!!")
    self.super.Start(self, self.Layout_main, "role_info_set", nil, nil, false, nil)

    self:ShowInfo()
end

function RoleInfoMainView:Over()
    DownloadMgr.DeleteAllDownload("RoleInfoMainView")
    MainUI.RemoveCodeRedNode("code")
    self:CLearTimer()
    self:Hide()
    self.super.Over(self,not RoleInfoMgr.isJump)
end

--rule
function RoleInfoMainView:ShowCode( )
    MainUI.SetCodeRed(1)
    self.code:Show()
    MainUI.SetCodeRed(true)
    local EditBox_input = wolf.UnitUIMgr:GetUINode(self.code, "Panel_editBox/EditBox_input")
    EditBox_input:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        RoleInfoMgr.code = EditBox_input:GetText()
    end)

    local btn_ok = wolf.UnitUIMgr:GetUINode(self.code, "btn_ok")
    UIbtn.MakeBtn(btn_ok,"san_slg_common_ok",function()
        RoleInfoMgr.code = EditBox_input:GetText()
        RoleInfoMgr.TryToGetCodeRewards()
    end)

    local close = wolf.UnitUIMgr:GetUINode(self.code, "close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowSystem()
    end)
end

function RoleInfoMainView:ShowSystem()
    self.system:Show()
    self.push:Hide()
    self.info:Hide()
    self.code:Hide()
    self.tips:Hide()
    --self:SetTitle("role_info_system_title")
    -- hdsjfaksdjfk  = 111
    local switch = wolf.UnitUIMgr:GetUINode(self.system, "img_switch_music/switch")
    switch:SetStatus(RoleInfoMgr.others.funcs.music)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_0,function ( ... )
        RoleInfoMgr.SetMusic( false )
    end)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_1,function ( ... )
        RoleInfoMgr.SetMusic( true )
    end)

    switch = wolf.UnitUIMgr:GetUINode(self.system, "img_switch_effects/switch")
    switch:SetStatus(RoleInfoMgr.others.funcs.sounds)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_0,function ( ... )
        RoleInfoMgr.SetSounds( false )
    end)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_1,function ( ... )
        RoleInfoMgr.SetSounds( true )
    end)

    switch = wolf.UnitUIMgr:GetUINode(self.system, "img_switch_saving_mode/switch")
    switch:SetStatus(RoleInfoMgr.others.funcs.saving_mode)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_0,function ( ... )
        RoleInfoMgr.SetSavingMode( false )
    end)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_1,function ( ... )
        RoleInfoMgr.SetSavingMode( true )
    end)
    if not ProductLine.UseMainland then 
        wolf.UnitUIMgr:GetUINode(self.system, "img_switch_saving_mode"):Hide() 
        wolf.UnitUIMgr:GetUINode(self.system, "label_saving_mode"):Hide() 
    end

    local ui_btn_lb_server = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_server")
    UIbtn.MakeBtn(ui_btn_lb_server, "role_info_service_title", function ( ... )
        self:ShowServerView()
    end)
    if not ProductLine.GetUseTermsService() then
        ui_btn_lb_server:Hide()
    end

    if ProductLine.useEfun then
        local function openUser(  )
            SdkMgr.CallFunction("openUserCenter")
        end
        UIbtn.MakeBtn(ui_btn_lb_server, "role_info_account_title", openUser)
        ui_btn_lb_server:Show()
    end

    local ui_btn_lb_bug = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_bug")
    if ProductLine.useEfun == true then
        UIbtn.MakeBtn(ui_btn_lb_bug, "Cafe", function ()
            SdkMgr.CallFunction("showCafeHome",SdkMgr.cjson.encode({roleId = SdkMgr.uid}))
        end)
        ui_btn_lb_bug:Show()
    elseif ProductLine.UseSixWaves == true or ProductLine.UseJPSixWaves then
       UIbtn.MakeBtn(ui_btn_lb_bug, "role_info_account_title", SdkMgr.CallAccoutManager)
       ui_btn_lb_bug:Show()
    elseif ProductLine.efunRPIN == true or ProductLine.efunXM or ConstantConfig.isDebug == true then
        UIbtn.MakeBtn(ui_btn_lb_bug, "language_title", function ( ... )
            PageMgr.OpenView("src.app.roleInfo.view.LanguageView")
        end)
        ui_btn_lb_bug:Show()
    else
        ui_btn_lb_bug:Hide()
    end

    local ui_btn_lb_code = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_code")
    UIbtn.MakeBtn(ui_btn_lb_code, "role_info_code", function ( ... )
        self:ShowCode()
    end)
    if  RecentServerData.ServerInfo.serverId == "490001" 
        or RecentServerData.ServerInfo.serverId == "290001" 
        or RecentServerData.ServerInfo.serverId == "590001" 
        or RecentServerData.ServerInfo.serverId == "690001"
        or SdkMgr.CallGetChannelId() == "22000365"
        or SdkMgr.CallGetChannelId() == "22000370"
        or SdkMgr.CallGetChannelId() == "22000371" 
        or SdkMgr.CallGetChannelId() == "22000440" 
        then
        ui_btn_lb_code:Hide()
    end
    ui_btn_lb_code:SetVisible(SdkMgr.CallRedeemCodeEnable())

    local ui_btn_gm = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_Gm")
    UIbtn.MakeBtn(ui_btn_gm, "GM", function()
        PageMgr.OpenView("src.app.common.utility.GMView")
    end)

    if not ConstantConfig.enableGM then
        ui_btn_gm:Hide()
    end

    local ui_btn_lb_blackList = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_blackList")
    UIbtn.MakeBtn(ui_btn_lb_blackList, "role_info_black_list_title", function ( ... )
        RoleInfoMgr.LoadBlackList( )
    end)

    local ui_btn_lb_adition = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_adition")
    if not SdkMgr.hasAuth then
        ui_btn_lb_adition:Show()
        UIbtn.MakeBtn(ui_btn_lb_adition, "role_info_addiction_title", function ( ... )
            if cc.PLATFORM_OS_ANDROID == TargetPlatform then
                YmnSdkMgr.AuthRealNameCallBack = function (  )
                    if not SdkMgr.hasAuth or  SdkMgr.isNonage then -- 未成年不关闭弹窗view，如果强制关闭的话就退出游戏
                        MessageInfo.ShowMsgError("请去对应的认证界面认证身份证!")
                        return 
                    end
                    SdkMgr.GetRoleInfoComplete()
                    MessageInfo.ShowMsgError("同步成功")
                    return
                end
                YmnSdkMgr.CallYmnCallFunction("show_verify_realname", SdkMgr.cjson.encode({}))
                return
            end
            PageMgr.OpenView("src.app.addiction.view.addictionView", Common.Pack(nil), Common.Pack(nil), false)
        end)
    else
        ui_btn_lb_adition:Hide()
    end
    local ui_btn_lb_contact_us = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_contact_us")
    local ui_btn_lb_showFAQ    = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_showFAQ")
    local ui_btn_lb_shareFB    = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_shareFB")
    local ui_btn_tw_share      = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_tw_share")
    local ui_btn_lb_hw_code    = wolf.UnitUIMgr:GetUINode(self.system, "ui_btn_lb_hw_code")
    ui_btn_lb_hw_code:Hide()
    ui_btn_tw_share:Hide()
    --
    if ProductLine.UseSixWaves == true then
        UIbtn.MakeBtn(ui_btn_lb_contact_us, "role_contact_us_title", function ( ... )
            SdkMgr.CallFunction("showConversation")
        end)
        UIbtn.MakeBtn(ui_btn_lb_showFAQ, "role_showFAQ_title", function ( ... )
            SdkMgr.CallFunction("showFAQ")
        end)
        ui_btn_lb_contact_us:Show()
        ui_btn_lb_showFAQ:Show()
    elseif ProductLine.UseJPSixWaves then
        UIbtn.MakeBtn(ui_btn_lb_contact_us, "role_contact_official_website", function ( ... )
            self:ShowWebView("http://three.6waves.jp")
        end)
        UIbtn.MakeBtn(ui_btn_lb_showFAQ, "login_social_show", function ( ... )
            self:ShowWebView("http://three.6waves.jp/user/contact/support.php")
        end)
        UIbtn.MakeBtn(ui_btn_lb_hw_code, "role_hw_code_title", function ( ... )
            self:ShowWebView("http://three.6waves.jp/item-code-page")
        end)
        UIbtn.MakeBtn(ui_btn_lb_code, "activity_share_btn_twitter", function ( ... )
            self:ShowWebView("https://twitter.com/three_6w")
        end)
        ui_btn_lb_contact_us:Show()
        ui_btn_lb_showFAQ:Show()
        ui_btn_lb_hw_code:Show()
    elseif ProductLine.useEfun == true then
        UIbtn.MakeBtn(ui_btn_lb_contact_us, "role_bind_phone", function ( ... )
            local msg = {roleId = PlayerData.uniqueId ,serverCode = PlayerData.serverId}
            SdkMgr.CallFunction("showBindingMoblePhoneView",SdkMgr.cjson.encode(msg))
        end)
        UIbtn.MakeBtn(ui_btn_lb_showFAQ, "role_viste_website", function ( ... )
            local msg = {uid = SdkMgr.uid, roleId = PlayerData.uniqueId ,serverCode = PlayerData.serverId}
            SdkMgr.CallFunction("showOfficeSite",SdkMgr.cjson.encode(msg))
        end)
        ui_btn_lb_contact_us:Show()
        ui_btn_lb_showFAQ:Show()
    else
        ui_btn_lb_contact_us:Hide()
        ui_btn_lb_showFAQ:Hide()
    end

    local btn_proclamation = wolf.UnitUIMgr:GetUINode(self.system, "btn_proclamation")
    UIbtn.MakeBtn(btn_proclamation, "login_announcement", RoleInfoMgr.TryToShowProclamation)


    local btn_log = wolf.UnitUIMgr:GetUINode(self.system, "logbtn")
    btn_log:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        RedPointMgr.UploadLog()
        GuideMgr.UploadLog()
    end)

    local btn_login_out = wolf.UnitUIMgr:GetUINode(self.system, "btn_login_out")
    UIbtn.MakeBtn(btn_login_out, "san_slg_common_login_out", RoleInfoMgr.LoginOut)
    btn_login_out:Show()
end

--[[
+playerExp [0]
     +buildLvLimit [1]
     +vipLv [0]
     +fightPower [6851]
     +playerId [19]
     +playerPic [zhaoyun]
     +peerageCeil [100]
     +playerName [管承教]
     +peerage [0]
     +nextLvNeedExp [20]
     +playerLv [1]
     +officialLvName [男爵]
     +heroLvLimit [1]
     +officialName [平民]
     +officialLvlevel [1]
     +forceId [1]  
    
]]

function RoleInfoMainView:ShowInfo()
    self.system:Hide()
    self.push:Hide()
    self.code:Hide()
    self.info:Show()
    self.tips:Hide()
    --self:SetTitle("role_info")
    local info_player = RoleInfoMgr.dataMgr.info_player

    local name = info_player.playerName
    local level = info_player.playerLv
    local vip_level = info_player.vipLv
    local uid = PlayerData.uniqueId
    local nation = info_player.forceId
    local pic_avatar = info_player.playerPic
    local offial = info_player.officialName
    local knighthood = info_player.officialLvName
    local hornor = ValueModify.GetValue(ValueModify.type.honor)
    local max_hornor = ValueModify.GetValue(ValueModify.type.maxHonor)
    local power = ValueModify.GetValue(ValueModify.type.player_fight)
    local generals_limit = info_player.heroLvLimit
    local building_limit = info_player.buildLvLimit
    local exp = ValueModify.GetValue(ValueModify.type.player_exp)
    local maxExp = ValueModify.GetValue(ValueModify.type.next_Lv_exp)
    local revertArmiesTime = info_player.revertArmiesTime
    local addtion_time = info_player.onlineTime
    local data = {
        pic = pic_avatar,
        headframe = info_player.headframe
    }

    local user_icon = wolf.UnitUIMgr:GetUINode(self.info, "user_icon")
    UIicon.SetItem(user_icon, UIicon.RolePics(data))
    DownloadMgr.AddDownloadPic("RoleInfoMainView", info_player.playerPic, user_icon, 1)

    local Label_nickname = wolf.UnitUIMgr:GetUINode(self.info, "Label_nickname")
    Label_nickname:SetTextStr(name)

    local label = wolf.UnitUIMgr:GetUINode(self.info, "Label_level/label_value")
    label:SetTextStr(tostring(level))

    label = wolf.UnitUIMgr:GetUINode(self.info, "Label_vip/label_value")
    label:SetTextStr(tostring(vip_level))

    label = wolf.UnitUIMgr:GetUINode(self.info, "Label_uid/label_value")
    label:SetTextStr(tostring(uid))

    label = wolf.UnitUIMgr:GetUINode(self.info, "Label_nation/label_value")
    label:SetTextStr(Utils.GetNationName(nation))

    label = wolf.UnitUIMgr:GetUINode(self.info, "Label_power/label_value")
    -- label:SetTextStr(tostring(power))
    label:SetTextStr(Utils.NumberFormat(power))

    label = wolf.UnitUIMgr:GetUINode(self.info, "Label_generals_level/label_value")
    label:SetTextStr(tostring(generals_limit))

    label = wolf.UnitUIMgr:GetUINode(self.info, "Label_buliding_level/label_value")
    label:SetTextStr(tostring(building_limit))

    label = wolf.UnitUIMgr:GetUINode(self.info, "Label_official/label_value")
    label:SetTextStr(offial)


    local progressBar = wolf.UnitUIMgr:GetUINode(self.info, "Panel_progress/Image_bg/ProgressBar")
    progressBar:SetMaxNum(maxExp)
    progressBar:SetCurNum(exp)

    local Label_exp = wolf.UnitUIMgr:GetUINode(self.info, "Panel_progress/Image_bg/Label_exp")
    Label_exp:SetTextStr(exp.."/"..maxExp)

    local btn_nk = wolf.UnitUIMgr:GetUINode(self.info, "btn_nk")
    UIbtn.MakeBtn(btn_nk, "role_info_md_nickname", RoleInfoMgr.ShowNickNamePanel)
    -- btn_nk:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,RoleInfoMgr.ShowNickNamePanel)

    local btn_phone_gift = wolf.UnitUIMgr:GetUINode(self.info, "btn_phone_gift")
    UIbtn.MakeBtn(btn_phone_gift, "role_phone_gift", function ( ... )
        self:ShowXMPhoneGift()
    end)
    if ProductLine.efunXM then
        btn_phone_gift:Show()
    else
        btn_phone_gift:Hide()
    end

    local btn_avatar = wolf.UnitUIMgr:GetUINode(self.info, "btn_avatar")
    -- btn_avatar:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,RoleInfoMgr.TryToShowAvatarPanel)
    UIbtn.MakeBtn(btn_avatar, "role_info_md_avatar", function()
        RoleInfoMgr.ShowHeadView()
    end)

    --reset
    self:CLearTimer()
    local label_time_reset = wolf.UnitUIMgr:GetUINode(self.info, "label_time_reset")
    local label_addtion_time = wolf.UnitUIMgr:GetUINode(self.info, "label_addtion_time")
    if not revertArmiesTime or revertArmiesTime < 1 then
        self.is_cd = false
        label_time_reset:Hide()
    else
        self.is_cd = true
        self.timer = Utils.SetTextTimerUI(label_time_reset,revertArmiesTime,function ( ... )
            self:CLearTimer()
            self.is_cd = false
            RoleInfoMgr.LoadPlayInfo()
        end,{hours = true},"san_slg_common_time",true)
        label_time_reset:Show()
    end

    if not addtion_time or addtion_time < 1 then
        label_addtion_time:Hide()
    else
        self.addiction_timer = Utils.SetTextAddTimerUI(label_addtion_time,addtion_time,function ( ... )
            self:CLearTimer()
            RoleInfoMgr.LoadPlayInfo()
        end,{hours = true},"san_slg_common_addtion_time",true)
        label_addtion_time:Show()
    end


    local btn_reset = wolf.UnitUIMgr:GetUINode(self.info, "btn_reset")
    btn_reset:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if self.is_cd then
            return
        end
        --revertArmiesTime and revertArmiesTime > 0
        local function Reset(  )
            RoleInfoMgr.TryToRevertArmiesTime()
        end
        --function UIDialogBox:Start(title_text, read_text_1, read_text_2, text_1, func_1, text_2, func_2, show_close,select_func,select_tip)
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack("message_box_title", Utils.GenerateHtmlStr({"role_info_reset_tip", "new_common_24", 24}), nil--[[txt2]], "role_info_reset_button", Reset,"tech_addspeed_no",function ( ... )

        end))
        -- 
    end)

    -- local btn_knight = wolf.UnitUIMgr:GetUINode(self.info, "btn_knight")
    -- UIbtn.MakeBtn(btn_knight, "role_info_md_knighthood", function ( ... )
    --     -- body
    -- end)
end

function RoleInfoMainView:CLearTimer( )
    if self.timer then
        self.timer:TimerOver()
    end

    self.timer = nil

    if self.addiction_timer then
        self.addiction_timer:TimerOver()
    end
    self.addiction_timer = nil
end

function RoleInfoMainView:ShowPush(  )
    self.system:Hide()
    self.push:Show()
    self.code:Hide()
    self.info:Hide()
    self.tips:Hide()
    --self:SetTitle("role_info_push_title")

    local switch = wolf.UnitUIMgr:GetUINode(self.push, "img_switch_foods/switch")
    switch:SetStatus(RoleInfoMgr.others.pushs.foods)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_0,function ( ... )
        RoleInfoMgr.SetPushValueByKey( "foods", false )
    end)

    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_1,function ( ... )
        RoleInfoMgr.SetPushValueByKey( "foods", true )
    end)
    
    switch = wolf.UnitUIMgr:GetUINode(self.push, "img_switch_task/switch")
    switch:SetStatus(RoleInfoMgr.others.pushs.task)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_0,function ( ... )
        RoleInfoMgr.SetPushValueByKey( "task", false )
    end)

    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_1,function ( ... )
        RoleInfoMgr.SetPushValueByKey( "task", true )
    end)

    switch = wolf.UnitUIMgr:GetUINode(self.push, "img_switch_team/switch")
    switch:SetStatus(RoleInfoMgr.others.pushs.team)
    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_0,function ( ... )
        RoleInfoMgr.SetPushValueByKey( "team", false )
    end)

    switch:AddEventLua(Evt.Evt_Core_UI_SwitchButton_1,function ( ... )
        RoleInfoMgr.SetPushValueByKey( "team", true )
    end)

    local btn_back = wolf.UnitUIMgr:GetUINode(self.push, "btn_back")
    UIbtn.MakeBtn(btn_back, "san_slg_common_ok", function ( ... )
        self:ShowSystem()
    end)
end

function RoleInfoMainView:ShowTipsSetting(  )
    self.system:Hide()
    self.push:Hide()
    self.code:Hide()
    self.info:Hide()
    self.tips:Show()

    local box_check = wolf.UnitUIMgr:GetUINode(self.tips, "box_check")
    box_check:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        local item = event:GetData_object()
        local ui   = item:GetUIControl()

        --
        local cost_type = CostLimitMgr.GetCostType(item:GetIndex() + 1)
        wolf.UnitUIMgr:GetUINode(ui, "Label"):SetTextStr("cost_limit_type_" .. tostring(cost_type))

        local toggle_button = wolf.UnitUIMgr:GetUINode(ui, "ToggleButton")
        if RoleLocalData.GetValueForKey(cost_type, false) == true then
            toggle_button:SetStatus(1)
        else
            toggle_button:SetStatus(0)
        end
        toggle_button:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function()
            RoleLocalData.SetValueForKey(cost_type, false)
        end)
        toggle_button:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function()
            RoleLocalData.SetValueForKey(cost_type, true)
        end)
    end)
    box_check:SetItemNum(CostLimitMgr.GetCostTypeCount())
end

function RoleInfoMainView:Hide(  )
    self.system:Hide()
    self.push:Hide()
    self.info:Hide()
    self.code:Hide()
end

function RoleInfoMainView:ShowKnighthoodDes(  )
    
end

function RoleInfoMainView:ShowServerView( )
    PageMgr.OpenView("src.app.roleInfo.view.TermsService")
end

function RoleInfoMainView:ShowXMPhoneGift(  )
    local url = string.format("https://m.efunen.com/bindPhone.html?uid=%s&sign=%s&timestamp=%s&language=en_US&gameCode=smqq",SdkMgr.uid,EfunXMSdkData.user_info.sign,EfunXMSdkData.user_info.timestamp)
    self:ShowWebView(url)
end

function RoleInfoMainView:ShowWebView( url )
    if type(url) ~= "string" then
        return
    end
    Utils.OpenUrl(url,false,nil,nil,nil,nil,nil,self.web)
end

function RoleInfoMainView:OnHideOver(  )
    print("RoleInfoMainView:OnHideOver")
    RoleInfoMgr.CloseMainView()
end

return RoleInfoMainView
