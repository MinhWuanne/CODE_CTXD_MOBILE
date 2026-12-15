local ShareView = class("ShareView")

local array_btns =
{
    {
        name = "activity_share_btn_wechat",
        img = "fenxiang_weixin",
        limit = (ProductLine.UseMainland == true),
        share_type = 1,
        screen_shot = true,
    },
    {
        name = "activity_share_btn_wechat_zone",
        img = "fenxiang_pwngyouquan",
        limit = (ProductLine.UseMainland == true),
        share_type = 2,
        screen_shot = true,
    },
    {
        name = "activity_share_btn_qq",
        img = "fenxiang_QQ",
        limit = (ProductLine.UseMainland == true),
        share_type = 3,
        screen_shot = true,
    },
    {
        name = "activity_share_btn_qq_zone",
        img = "fenxiang_kongjian",
        limit = (ProductLine.UseMainland == true),
        share_type = 4,
        screen_shot = true,
    },
    {
        name = "activity_share_btn_facebook",
        img = "fenxiang_facebook_vn",
        limit = (SdkMgr.CallIsSupportFunction("share_to_facebook") and ProductLine.useMobo),
        share_type = 5,
        screen_shot = true,
    },
    {
        name = "activity_share_btn_facebook_like",
        img = "like_facebook_vn",
        limit = (SdkMgr.CallIsSupportFunction("like_to_facebook") and false),
        share_type = 6,
        screen_shot = false,
    },
    {
        name = "activity_share_btn_kakao",
        img = "fenxiang_kakaotalk",
        limit = (SdkMgr.CallIsSupportFunction("sharesdk_show_share_efun") and ProductLine.useEfun),
        share_type = 11,
        screen_shot = false,
    },
    {
        name = "activity_share_btn_facebook",
        img = "fenxiang_facebook",
        limit = (SdkMgr.CallIsSupportFunction("sharesdk_show_share_efun") and ProductLine.useEfun and not ProductLine.efunAnroidTS ),
        share_type = 12,
        screen_shot = true,
    },
    {
        name = "activity_share_btn_twitter",
        img = "fenxiang_twitter",
        limit = (SdkMgr.CallIsSupportFunction("sharesdk_show_share_efun") and ProductLine.efunRPIN),
        share_type = 20,
        screen_shot = true,
    },
    {
        name = "activity_share_btn_facebook",
        img = "fenxiang_facebook",
        limit = (SdkMgr.CallIsSupportFunction("sharesdk_show_share_efun") and (ProductLine.efunRPIN or ProductLine.efunXM)),
        share_type = 21,
        screen_shot = true,
    },
    {
        name = "activity_share_btn_line",
        img = "fenxiang_line",
        limit = (SdkMgr.CallIsSupportFunction("sharesdk_show_share_efun") and ProductLine.efunRPIN),
        share_type = 22,
        screen_shot = true,
    },
}

function ShareView:ctor(share_type, data_1, data_2, data_3)
    self.ui_layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/share.layout", true)

    self.share_type = share_type
    self.share_task = nil
    self.EventType  = ""
    self.isActivity = true
    self.like_btn_pos = nil

    if     share_type == 1 then
        self.EventType = "Mini_World_Map"
        -- 世界
        self.root = wolf.UnitUIMgr:GetUINode(self.ui_layout, "Layout_world/root")
        --
        self.mapnode  = WMiniMgr.GetMapNode()
        self.mapnode:LeaveParent()
        self.mapnode:SetLocalScale(WCoe.MAP_MID_SML)
        wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_ss/pnmap/panel_map"):AddChild(self.mapnode)
    elseif share_type == 2 then
        self.EventType = "New_Hero"
        -- 新英雄(data_1 champId, data_2 name, data_3 aptitude)
        self.root = wolf.UnitUIMgr:GetUINode(self.ui_layout, "layout_hero/root")
        --
        local panel_info = wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info")
        UICreature.Set("ShareView", wolf.UnitUIMgr:GetUINode(panel_info, "panel_hero"), nil, data_1, nil, true, cc.p(340, 0), true)
        local function GetBgByAptitude(prefix)
            local aftfix = {"zi", "cheng", "hong"}
            return prefix .. aftfix[tonumber(data_3)-3]
        end
        wolf.UnitUIMgr:GetUINode(panel_info, "img_name/lbl_name"):SetTextStr(data_2)
        wolf.UnitUIMgr:GetUINode(panel_info, "img_name/lbl_name"):SetTextTemplate(string.format("new_%s2", Utils.GetColorByAptitude(data_3)))
        wolf.UnitUIMgr:GetUINode(panel_info, "img_name"):SetImageInfo(GetBgByAptitude("texing_title_"))
        wolf.UnitUIMgr:GetUINode(panel_info, "panel_bg/img_bg1"):SetImageInfo(GetBgByAptitude("texing_bg_"))
    elseif share_type == 3 then
        self.EventType = "Red_Hero"
        -- 红将获得
        self.root = wolf.UnitUIMgr:GetUINode(self.ui_layout, "layout_red_hero/root")
        --
        local heros = {}
        for _, champId in pairs(HeroConfig.GetAllHeroId()) do
            if tonumber(champId) <= 45 then
                table.insert(heros, tonumber(champId))
            end
        end
        local panel_info = wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info")
        wolf.UnitUIMgr:GetUINode(panel_info, "panel_name/label"):SetTextStr(data_2)
        wolf.UnitUIMgr:GetUINode(panel_info, "panel_hero/panel_hero/Box_Hero"):AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
            local objectData = event:GetData_object()
            local index = objectData:GetIndex() + 1
            local item = objectData:GetUIControl()

            if index == 2 then
                self:_OnUpdateHeroCard(item, data_1, true)
            else
                self:_OnUpdateHeroCard(item, heros[math.random(1, #heros)], false)
            end
        end)
        wolf.UnitUIMgr:GetUINode(panel_info, "panel_hero/panel_hero/Box_Hero"):SetItemNum(10)
        -- 设置透视
        if HighWolfVer("1.0.11") then
            wolf.UnitUIMgr:GetUINode(panel_info, "panel_hero/panel_hero"):SetLocalRotation3D(1.2, 12, -4.8)
        end
        UICreature.Set("ShareView", wolf.UnitUIMgr:GetUINode(panel_info, "panel_hero/panel/creature"), nil, data_1, nil, true, nil, true)
    elseif share_type == 4 then
        self.EventType = "World_Battle"
        -- 第一次国战
        self.root = wolf.UnitUIMgr:GetUINode(self.ui_layout, "layout_default/root")
        wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info/img_info"):SetImageInfo("fenxiang_p4")
    elseif share_type == 5 then
        self.EventType = "Boundless_Dungeon"
        -- 第一次逆转三国
        self.root = wolf.UnitUIMgr:GetUINode(self.ui_layout, "layout_default/root")
        wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info/img_info"):SetImageInfo("fenxiang_p2")
    elseif share_type == 6 then
        self.EventType = "Hero_Upgrade"
        -- 第一次武将突破6级
        self.root = wolf.UnitUIMgr:GetUINode(self.ui_layout, "layout_default/root")
        wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info/img_info"):SetImageInfo("fenxiang_p3")
    else
        self.EventType = "Activity_Share"
        self.share_task = data_1
        -- 默认
        if data_2 ~= nil then
            self.root = wolf.UnitUIMgr:GetUINode(self.ui_layout, "layout_default/root")
            wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info/img_info"):SetImageInfo(data_2)
        else
            self.root = wolf.UnitUIMgr:GetUINode(self.ui_layout, "layout_default/root")
            wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info/img_info"):SetImageInfo("fenxiang_p1")
        end
    end
    self.panel_qrcode = wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info/panel_qrcode")

    --
    self.share_tips = wolf.UnitUIMgr:GetUINode(self.ui_layout, "layout_tips/root/panel_tips")
    self.btn_cancel = wolf.UnitUIMgr:GetUINode(self.share_tips, "panel_cancel/btn_cancel")
    self.btn_cancel:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function(event)
        self:_OnShareCancel()
    end)
    self.share_btn = wolf.UnitUIMgr:GetUINode(self.ui_layout, "layout_tips/root/panel_btn")
    self.btn_save = wolf.UnitUIMgr:GetUINode(self.share_btn, "btn_save")
    self.btn_save:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function(event)
        self:_OnSavePicture()
    end)
    self.btn_share = wolf.UnitUIMgr:GetUINode(self.share_btn, "btn_share")
    self.btn_share:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function(event)
        self:_OnSharePicture()
    end)
    --
    local share_types = {}
    for idx = 1, #array_btns do
        if array_btns[idx].limit == true then
            table.insert(share_types, array_btns[idx])
        end
    end
    self.box_share = wolf.UnitUIMgr:GetUINode(self.share_tips, "panel_share/box_share")
    self.box_share:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()

        wolf.UnitUIMgr:GetUINode(item, "btn_share/image"):SetImageInfo(share_types[index].img)
        wolf.UnitUIMgr:GetUINode(item, "btn_share/label"):SetTextStr(share_types[index].name)
        wolf.UnitUIMgr:GetUINode(item, "btn_share"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function(event)
            self:_OnShareComfirm(share_types[index].share_type, share_types[index].screen_shot)
        end)

        -- 特殊处理
        wolf.UnitUIMgr:GetUINode(item, "btn_share"):Show()
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            if ProductLine.useMobo then
                wolf.UnitUIMgr:GetUINode(item, "btn_share/label"):SetTextStr("")
            end
            if share_types[index].share_type == 6 then
                wolf.UnitUIMgr:GetUINode(item, "btn_share"):Hide()
                self.like_btn_pos = wolf.UnitUIMgr:GetUINode(item, "btn_share/image"):GetWorldPos()
            end
        end
    end)
    self.box_share:SetItemNum(#share_types)
    --
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ClickShare, { self.EventType })
end

function ShareView:Start()
    UITitle.SetTitle("ShareView", "share.layout", 0, "activity_share_btn_share", nil, nil, 2)

    self.root:Show()
    self.share_tips:Hide()
    self.share_btn:Show()

    -- Ẩn mã QR Trung Quốc
    local img_qr = wolf.UnitUIMgr:GetUINode(self.panel_qrcode, "image_qrcode")
    if img_qr then img_qr:Hide() end
    local forces = {"san_slg_wei", "san_slg_shu", "san_slg_wu"}
    local text_str = string.format("%s %s\n%s",  wolf.TranslateMgr:GetInstance():GetText(forces[PlayerData.force]), PlayerData.name, LoginMgr.last_login_info.serverName)
    wolf.UnitUIMgr:GetUINode(self.panel_qrcode, "label_text"):SetTextStr(text_str)

    -- Cập nhật Logo Việt hóa Quyền Khuynh Tam Quốc
    local cc_logo = wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info/CC_logo")
    if cc_logo then
        cc_logo:SetIndex(0)
        local image_logo = wolf.UnitUIMgr:GetUINode(cc_logo, "normal")
        if image_logo then
            image_logo:SetImage("Data/Art/UI_new/login_logo_vn.png")
            image_logo:SetImageScale(0.32)
        end
    end

    --
    DoEvent.AddListenEvent(Evt.Evt_Share_Result, function ( ... ) end)
end

function ShareView:Over()
    self.isActivity = nil
    --
    if self.share_type == 1 then
        WMiniMgr.ReturnMapNode()
        WMidMapMgr.InitMidMap()
    end
    --
    DoEvent.RemoveEvent(Evt.Evt_Share_Result, self.resultID)
    DoEvent.RemoveListenEvent(Evt.Evt_Share_Result)
    --
    self.root:Hide()
    self.share_tips:Hide()
    self.share_btn:Hide()
    --
    UICreature.Release("ShareView")
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/share.layout")
    --
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        if ProductLine.useMobo and false then
            local args = {}
            args[1] = "false"
            args[2] = "exit"
            SdkMgr.CallFunction("like_to_facebook", SdkMgr.cjson.encode(args), nil , nil)
        end
    end
end

function ShareView:_OnShareComplete()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if self.share_type == 0 then
                DoEvent.ResponseEvent(Evt.Evt_Share_Activity_Update)
            end
        end
    end

    local net_msg = {}
    if self.share_task == nil then
        net_msg["type"] = tostring(self.share_type) .. ","
    else
        net_msg["type"] = "4," .. tostring(self.share_task)
    end
    Network.Send_A("share@shareRecord", net_msg, Recv)
end

function ShareView:_OnSavePicture()
    --
    TouchEffect.Clear()
    --
    SdkMgr.CallSaveImageToAlbum(true, wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info"), function (code)
        if self.isActivity == nil then return end
        --
        if code == 0 then
            Utils.Delay(function() MessageInfo.ShowMsgError("activity_share_save_success") end, 0.0)
        else
            Utils.Delay(function() MessageInfo.ShowMsgError("activity_share_save_failed") end, 0.0)
        end
    end)
    --
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ClickSavePicture, { self.EventType })
end

function ShareView:_OnSharePicture()
    self.share_tips:Show()
    self.share_btn:Hide()
    --
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ClickShareComfirm)
    --
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        if ProductLine.useMobo and false then
            local args = {}
            args[1] = "true"
            args[2] = "https://www.facebook.com/Liên-Quân-3Q-MEM-503209393370108"
            if self.like_btn_pos ~= nil then
                args[3] = tostring(self.like_btn_pos.x)
                args[4] = tostring(self.like_btn_pos.y)
            else
                args[3] = tostring(301)
                args[4] = tostring(166)
            end
            SdkMgr.CallFunction("like_to_facebook", SdkMgr.cjson.encode(args), nil , nil)
        end
    end
end

function ShareView:_OnShareCancel()
    self.share_tips:Hide()
    self.share_btn:Show()
    --
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        if ProductLine.useMobo and false then
            local args = {}
            args[1] = "false"
            args[2] = "exit"
            SdkMgr.CallFunction("like_to_facebook", SdkMgr.cjson.encode(args), nil , nil)
        end
    end
end

function ShareView:_OnShareComfirm(type_to, screen_shot)
    self.resultID = DoEvent.RequestEvent(Evt.Evt_Share_Result, function ( ... ) self:_OnShareComplete() end)
    --
    self:_OnShareCancel()
    --
    if screen_shot == true then
        -- 截图并保存
        TouchEffect.Clear()
        SdkMgr.CallScreenShot(wolf.UnitUIMgr:GetUINode(self.root, "panel_center/panel_info"), function ( ... )
            --
            if self.isActivity == nil then return end
            --
            local args = {}
            args[1] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
            args[2] = "984"
            args[3] = "551"
            SdkMgr.CallFunction("sharesdk_image_compress_w_h", SdkMgr.cjson.encode(args), nil , nil)
            --
            Waiting.Show()
            Utils.Delay(function( ... )
                --
                Waiting.Hide()
                --
                if self.isActivity == nil then return end
                self:_OnShareHandler(type_to)
            end, 0.5)
        end)
    else
        self:_OnShareHandler(type_to)
    end
end

function ShareView:_OnShareHandler(type_to)
    --
    if     type_to == 1 then
        local args = {}
        args[1] = "2"
        args[2] = "标题"
        args[3] = "分享文字"
        args[4] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        args[5] = "http://www.bfqqsg.com"
        args[6] = "1"
        SdkMgr.CallFunction("sharesdk_show_share_wx", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_wx" })
    elseif type_to == 2 then
        local args = {}
        args[1] = "2"
        args[2] = "标题"
        args[3] = "分享文字"
        args[4] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        args[5] = "http://www.bfqqsg.com"
        args[6] = "2"
        SdkMgr.CallFunction("sharesdk_show_share_wx", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_wx_zone" })
    elseif type_to == 3 then
        local args = {}
        args[1] = "2"
        args[2] = "标题"
        args[3] = "分享文字"
        args[4] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        args[5] = "http://www.bfqqsg.com"
        SdkMgr.CallFunction("sharesdk_show_share_qq", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_qq" })
    elseif type_to == 4 then
        local args = {}
        args[1] = "2"
        args[2] = "标题"
        args[3] = "分享文字"
        args[4] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        args[5] = "http://www.bfqqsg.com"
        args[6] = "站点"
        args[7] = "http://www.bfqqsg.com"
        SdkMgr.CallFunction("sharesdk_show_share_qzone", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
            if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
                DoEvent.ResponseEvent(Evt.Evt_Share_Result)
            end
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_qq_zone" })
    elseif type_to == 5 then
        local args = {}
        args[1] = "1"
        args[2] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        args[3] = "http://www.bfqqsg.com"
        args[4] = "分享说明"
        args[5] = "http://www.bfqqsg.com"
        SdkMgr.CallFunction("share_to_facebook", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_facebook" })
    elseif type_to == 6 then
        local args = {}
        args[1] = "true"
        args[2] = "https://www.facebook.com/Liên-Quân-3Q-MEM-503209393370108"
        SdkMgr.CallFunction("like_to_facebook", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "like_to_facebook" })
    elseif type_to == 11 then
        local args = {}
        args[1] = "1"
        args[2] = "삼국지라이브"
        args[3] = ""
        args[4] = "아스카키라라의 실시간 하드코어 전략게임!\n라이브로 즐겨라! 삼국지라이브 전격오픈!\n\n#게임특징 BIG 5\n1. 라이브2D가 적용된 아스카키라라의 튜토리얼\n2. 24시간 실시간으로 펼쳐지는 라이브 국가전\n3. 퀘스트만 완료해도 막퍼주는 금화지급 시스템\n4. 전략게임치곤 상당한 수준의 고퀄리티 그래픽\n5. MMORPG의 스케일을 넘어선 떼규모 MMOSLG\n\n#공식커뮤니티\n1. 카카오플친 - https://pf.kakao.com/_eLMxnxl\n2. 네이버카페 - http://cafe.naver.com/efunlive"
        args[5] = "https://image-download.vsplay.com/m01/M00/17/00/CgEPelntnrWANdz7AAWNXrQvPSE193.jpg"
        SdkMgr.CallFunction("sharesdk_show_share_efun", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_kakao" })
    elseif type_to == 12 then
        local args = {}
        args[1] = "2"
        args[2] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        SdkMgr.CallFunction("sharesdk_show_share_efun", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_facebook" })
    elseif type_to == 13 then
        local args = {}
        args[1] = "3"
        args[2] = "삼국지라이브"
        args[3] = "https://efunlive.efunkr.com/fbshare/index.html"
        args[4] = "24시간 실시간 세력전쟁 RPG X SLG!\n라이브로 즐겨라! 삼국지라이브!\n\n#1차 대규모 업데이트!\n국가전을 뛰어넘어 실시간 서버전의 업데이트\n\n#게임특징 BIG 3\n1. 24시간 실시간으로 펼쳐지는 라이브 국가전\n2. 최대 3000명 동시접속의 실시간 전쟁스케일\n3. 전략게임치곤 상당한 수준의 고퀄리티 그래픽\n\n#공식커뮤니티\n1. 카카오플친 -  https://pf.kakao.com/_eLMxnxl\n2. 네이버카페 -  http://cafe.naver.com/efunlive\n3. 페이스북 -  https://www.facebook.com/kr.efunlive"
        args[5] = "https://image-download.vsplay.com/m01/M00/1E/13/CgEPelpxa6CAHRMmAAMzOubAOXE633.jpg"
        SdkMgr.CallFunction("sharesdk_show_share_efun", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_facebook" })
    elseif type_to == 20 then
        local args = {}
        args[1] = "5"
        args[2] = ""
        args[3] = ""
        args[4] = ""
        args[5] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        SdkMgr.CallFunction("sharesdk_show_share_efun", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_twitter" })
    elseif type_to == 21 then
        local args = {}
        args[1] = "2"
        args[2] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        SdkMgr.CallFunction("sharesdk_show_share_efun", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_facebook" })
    elseif type_to == 22 then
        local args = {}
        args[1] = "4"
        args[2] = ""
        args[3] = ""
        args[4] = ""
        args[5] = wolf.Utility:GetUserSaveDirectory() .. "ScreenShot.png"
        SdkMgr.CallFunction("sharesdk_show_share_efun", SdkMgr.cjson.encode(args), nil , function ( ... )
            MessageInfo.ShowMsgError("activity_share_unsupport")
        end)

        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShareType, { "share_kakao" })
    end
end

function ShareView:_OnUpdateHeroCard(item, champ_id, share)
    local data = Config.GetDataWithId("hero", "champ_id")[tostring(champ_id)]
    print(data)
    wolf.UnitUIMgr:GetUINode(item, "panel/clip/icon"):SetImageInfo(data.pic)
    wolf.UnitUIMgr:GetUINode(item, "panel/img_frame"):SetImageInfo("card_new_" .. Utils.GetQuality(tonumber(data.aptitude)))
    wolf.UnitUIMgr:GetUINode(item, "panel/img_bz"):SetImageInfo(Utils.GetHeroArms(tonumber(data.role)))
    wolf.UnitUIMgr:GetUINode(item, "panel/label_name"):SetTextStr("fromserver_hero_" .. tostring(10000 + champ_id))
    wolf.UnitUIMgr:GetUINode(item, "panel/label_name"):SetTextTemplate("new_" .. Utils.GetQuality(tonumber(data.aptitude)))

    if share == true then
        wolf.UnitUIMgr:GetUINode(item, "panel"):SetLocalPos(cc.p(-18, -30))
        wolf.UnitUIMgr:GetUINode(item, "panel"):SetLocalScale(0.65)
        --
        wolf.UnitUIMgr:GetUINode(item, "panel/img_bz"):SetRenderLayer(1)
        wolf.UnitUIMgr:GetUINode(item, "panel/img_frame"):SetRenderLayer(1)
        wolf.UnitUIMgr:GetUINode(item, "panel/clip"):SetRenderLayer(1)
        wolf.UnitUIMgr:GetUINode(item, "panel/img_bg"):SetRenderLayer(1)
        wolf.UnitUIMgr:GetUINode(item, "panel/label_name"):SetRenderLayer(1)
    else
        wolf.UnitUIMgr:GetUINode(item, "panel"):SetLocalPos(cc.p(0, 0))
        wolf.UnitUIMgr:GetUINode(item, "panel"):SetLocalScale(0.55)
        --
        wolf.UnitUIMgr:GetUINode(item, "panel/img_bz"):SetRenderLayer(0)
        wolf.UnitUIMgr:GetUINode(item, "panel/img_frame"):SetRenderLayer(0)
        wolf.UnitUIMgr:GetUINode(item, "panel/clip"):SetRenderLayer(0)
        wolf.UnitUIMgr:GetUINode(item, "panel/img_bg"):SetRenderLayer(0)
        wolf.UnitUIMgr:GetUINode(item, "panel/label_name"):SetRenderLayer(0)
    end
end

return ShareView