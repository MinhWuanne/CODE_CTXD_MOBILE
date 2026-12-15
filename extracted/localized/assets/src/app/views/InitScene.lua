
local InitScene = class("InitScene", cc.load("mvc").ViewBase)

--------------------------------------------------------------------------

local ui_node = nil

function InitScene:DEBUG_MODE_CC()
    if 1 == self.update_count then
        local root = display.getRootTop()
        --root:ClearChild()
        local node = display.newNode()
        root:AddChild(node)
        --
        --require "src.app.common.Common"
        --Common.Init()
        --require "src.app.func.DownloadMgr"
        --DownloadMgr.Init()
        --
        local ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/test.layout", true)
        ui_node = ui
        --
        local function Btn1_1()
            --
        end
        local function Btn1_2()
            --
        end
        local function Btn1_3()
            --
        end
        local function Btn1_4()
            --
        end
        --
        local function Btn2_1()
            --
        end
        local function Btn2_2()
            --
        end
        local function Btn2_3()
            --
        end
        local function Btn2_4()
            --
        end
        --
        local function Btn3_1()
            --
            node:ClearChild()
        end
        local function Btn3_2()
            --
            MakeMoreMemory(true)
        end
        local function Btn3_3()
            --
        end
        local function Btn3_4()
            --
        end
        --
        local btn1_1 = wolf.UnitUIMgr:GetUINode(ui, "btn1/btn1")
        local btn1_2 = wolf.UnitUIMgr:GetUINode(ui, "btn1/btn2")
        local btn1_3 = wolf.UnitUIMgr:GetUINode(ui, "btn1/btn3")
        local btn1_4 = wolf.UnitUIMgr:GetUINode(ui, "btn1/btn4")
        btn1_1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn1_1)
        btn1_2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn1_2)
        btn1_3:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn1_3)
        btn1_4:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn1_4)
        local btn2_1 = wolf.UnitUIMgr:GetUINode(ui, "btn2/btn1")
        local btn2_2 = wolf.UnitUIMgr:GetUINode(ui, "btn2/btn2")
        local btn2_3 = wolf.UnitUIMgr:GetUINode(ui, "btn2/btn3")
        local btn2_4 = wolf.UnitUIMgr:GetUINode(ui, "btn2/btn4")
        btn2_1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn2_1)
        btn2_2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn2_2)
        btn2_3:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn2_3)
        btn2_4:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn2_4)
        local btn3_1 = wolf.UnitUIMgr:GetUINode(ui, "btn3/btn1")
        local btn3_2 = wolf.UnitUIMgr:GetUINode(ui, "btn3/btn2")
        local btn3_3 = wolf.UnitUIMgr:GetUINode(ui, "btn3/btn3")
        local btn3_4 = wolf.UnitUIMgr:GetUINode(ui, "btn3/btn4")
        btn3_1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn3_1)
        btn3_2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn3_2)
        btn3_3:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn3_3)
        btn3_4:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn3_4)
        --
        self.update_count = self.update_count + 1
    else
        --
    end
end

--------------------------------------------------------------------------

function InitScene:onCreate()
    self.init_over = false
    self.jump_login = false
    --
    self.ui = nil
    self.ui_bar = nil
    self.ui_tips = nil
    --
    self.update_count = 1
    self.enable_update_AssetMgr = false
    -- 记录需要热更新的模块
    self.update_module = {}
    -- 记录热更新资源
    self.update_resource = {}
    --
    self.data_mgr_count = 1
    -- 背景图
    self.bg_list = {
        ["22000101"] = 4,
        ["22000102"] = 3,
        ["22000103"] = 2,
        ["22000104"] = 6,
        ["22000105"] = 1,
        ["22000106"] = 5,
    }
end

function InitScene:onEnter()
    print('InitScene:onEnter')
    --
    if 2 ~= DEBUG_MODE_CC then
        -- 埋点
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.AppLaunch)
        -- 初始化显示
        self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/init.layout", true)
        self.ui_bar  = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar")
        self.ui_tips = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/tips")
        self.ui_box  = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_box/root")
        self.ui_waiting = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main/waiting")
        self.ui_act = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_act/act")
        self.ui_act:SetLocalPos(cc.p(0, 0))
        self.init_over = false
        self.jump_login = false
        local panel_315 = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/panel_315")
        if not ProductLine.UseMainland then
            panel_315:Hide()
        end
        --self.ui_bar:SetMaxNum(0)
        --self.ui_bar:SetCurNum(0, true)
        -- 显示背景和logo
        if ProductLine.useEfun == true and cc.PLATFORM_OS_ANDROID == TargetPlatform then
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImageInfo(Utils.GetRandomBgName())
        elseif ProductLine.efunRPIN == true then
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImageInfo(Utils.GetRandomBgName())
        elseif ProductLine.efunXM == true then
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImageInfo(Utils.GetRandomBgName())
        else
            if "801" == ConstantConfig.buildChannel then
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImageFileInfo("Data/Art/UI_new/gut/gut.module")
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImageInfo("menglongguojiang")
            elseif "821" == ConstantConfig.buildChannel
                or "822" == ConstantConfig.buildChannel then
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImageFileInfo("Data/Art/UI_new/gut/gut.module")
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImageInfo("xq_sanguozhiqunying")
            elseif SdkMgr.CallGetChannelId() == "22000500" then
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImageFileInfo("Data/Art/UI_new/gut/gut.module")
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImageInfo("mouqujiuzhou")
            else
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImage("Data/Art/UI_new/login_bg_chientet.jpg")
                local panel_gc = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/panel_gc")
                if panel_gc then panel_gc:Hide() end
            end
        end
        -- 显示查看论坛
        if ProductLine.efunRPIN == true then
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_rb/root"):Show()
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_rb/root/btn_social"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
                Utils.JumpToBrowser("https://www.facebook.com/172747206665723")
            end)
        else
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_rb/root"):Hide()
        end
        -- 显示logo
        if SdkMgr.CallGetShowLogo() == true then
            local logoNode = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main/Logo")
            logoNode:Show()
            logoNode:SetImage("Data/Art/UI_new/login_logo_vn.png")
        else
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main/Logo"):Hide()
        end
        if SdkMgr.CallCopyrightEnable() == true then
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip"):Hide()
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_1"):Show()
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):Show()
        else
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip"):Show()
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_1"):Hide()
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):Hide()
        end
        if false and ProductLine.efunAnroidTS == true then
            wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/onstore"):Show()
        end
        self:onUpdateTips(240)
        self:onPreloadInit()
        --
        local game_version = string.format('<FONT template=new_touxiang_caozuo2 size=24>%s</FONT><FONT template=new_touxiang_caozuo size=24>%s</FONT>', Utils.GetString("game_version"), ClientLocalData.ClientVersion())
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_lb/root/label"):SetTextStr(game_version)
        local wolf_version = string.format('<FONT template=new_touxiang_caozuo2 size=24>%s</FONT><FONT template=new_touxiang_caozuo size=24>%s</FONT>', Utils.GetString("wolf_version"), ConstantConfig.buildVersion)
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_lb/root/label_ex"):SetTextStr(wolf_version)
        --
        AudioMgr.PlayMusic(AudioMgr.MusicType.LoginBg)

        local root_tip_android = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_lb/root_tip_android")
        root_tip_android:Hide()
        -- if cc.PLATFORM_OS_ANDROID == TargetPlatform and  ProductLine.UseSixWaves then
        --     root_tip_android:Show()
        -- else
        --     root_tip_android:Hide()
        -- end
    end
    require "src.app.common.config.GameConfig"        
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        self:RequestMofangEnable()
    else
        --初始化
        self:scheduleUpdate(handler(self, self.step))
    end
end

function InitScene:RequestMofangEnable(  )
    if not ProductLine.moFangSwitch then
        self:scheduleUpdate(handler(self, self.step))
        return
    end

    local function Recv( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if recv_data and UserDefine.MsgRecvOK == recv_data.state then
            local enable = recv_data.data.value
            if enable == "true" then
                enable = true
            else
                enable = false
            end
            self:SetMofangEnable(enable)
        end
    end

    local net_msg = {}
    net_msg["key"] = "cubeSwitch"
    url = Network.CalcURL(LoginFileServer.host)
    Network.Send_http(url, "front@getGlobalConfig", net_msg, Recv)
end

function InitScene:SetMofangEnable( enable )
    enable = enable or false
    if SdkMgr.CheckBuildVersion( 51023 ) then
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "setUseMofang", {tostring(enable)}, "(Ljava/lang/String;)V")
    end
    --初始化
    self:scheduleUpdate(handler(self, self.step))
end

function InitScene:onExit()
    print('InitScene:onExit')
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/init.layout")
    --
    self:unscheduleUpdate()
    --
    wolf.GameRoot:GetMgrEventNode():RemoveEventLua(Evt.Evt_Core_Data_Frame_Finish)
end

function InitScene:onEnterTransitionFinish()
    print('InitScene:onEnterTransitionFinish')
end

function InitScene:EnableUpdate(enable)
    self.enable_update_AssetMgr = enable
end

--------------------------------------------------------------------------

local data_mgr = {
    wolf.FrameMgr:GetInstance(),
    wolf.ModuleMgr:GetInstance(),
    wolf.ActionMgr:GetInstance(),
    wolf.ParticleMgr:GetInstance(),
    --wolf.UIMgr:GetInstance(),
    --wolf.DragonBonesMgr:GetInstance(),
    --wolf.CreatureMgr:GetInstance(),
}

local mgr        = nil
local mgr_name   = nil
local mgr_second = 1

local wait_restart = nil

local HOT_UPDATE_START          = 1
local HOT_UPDATE_PROGRESS       = 2
local HOT_UPDATE_DOWNLOAD_END   = 3
local HOT_UPDATE_COMPLETE       = 4

function InitScene:step(delta)
    if 2 == DEBUG_MODE_CC then
        self:DEBUG_MODE_CC()
    else
        -- 调用 AssetMgr update
        if self.enable_update_AssetMgr then
            AssetMgr.Update(delta)
        end
        -----
        if     self.update_count == HOT_UPDATE_START then
            self.update_count = self.update_count + 1
            AssetMgr.Start(self)
        elseif self.update_count == HOT_UPDATE_PROGRESS then
            -- do nothing.
        elseif self.update_count == HOT_UPDATE_DOWNLOAD_END then
            --
            if #self.update_module > 0 or #self.update_resource > 0 then
                self.update_count = HOT_UPDATE_PROGRESS
                wait_restart = true
                --
                wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/init.layout")
                --
                AppSystem.RestartLua()
            else
                self.update_count = HOT_UPDATE_COMPLETE
            end
        elseif self.update_count == HOT_UPDATE_COMPLETE then
            mgr, mgr_name = AppUser.GetMgr()
            self.update_count = self.update_count + 1
            self:onUpdateDescription(108)
            self.ui_bar:SetMaxNum(#mgr)
            self.ui_bar:SetCurNum(0, true)
        elseif self.update_count > HOT_UPDATE_COMPLETE then
            local count = self.update_count - HOT_UPDATE_COMPLETE
            if not self.init_over then
                if count > #mgr then
                    self.init_over = true
                    --
                    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.LoadingResEnd)
                    --
                    -- 有猫腻初始化
                    SdkMgr.Start()
                    -- 静默加载初始化
                    DownloadMgr.Init()
                    -- 更新非强制引导的标识
                    ClientLocalData.UserInfo.show_update = "0"
                    ClientLocalData.SaveUserInfo()
                    --
                    AppUser.InitOver()
                else
                    local time = 0
                    --
                    wolf.Utility:TraceTimeBegin(0)
                    mgr[count].Init()
                    time = time + wolf.Utility:TraceTimeEnd(string.format("init %d %s", count, mgr_name[count]))
                    --
                    if count > 14 and time < 1 and self.data_mgr_count <= #data_mgr then
                        if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
                            self.data_mgr_count = #data_mgr + 1
                        else
                            wolf.Utility:TraceTimeBegin(0)
                            data_mgr[self.data_mgr_count]:LoadAllFiles()
                            wolf.Utility:TraceTimeEnd(string.format("res data init %d: ", self.data_mgr_count))
                            self.data_mgr_count = self.data_mgr_count + 1
                        end
                    end
                    --
                    while (time < 30 and count < #mgr and self.data_mgr_count > #data_mgr)
                    do
                        self.update_count = self.update_count + 1
                        count = self.update_count - HOT_UPDATE_COMPLETE
                        --
                        wolf.Utility:TraceTimeBegin(0)
                        mgr[count].Init()
                        time = time + wolf.Utility:TraceTimeEnd(string.format("init %d %s", count, mgr_name[count]))
                    end
                    --
                    self.ui_bar:SetCurNum(count, true)
                end
            else
                if SdkMgr.InitSuccess == nil then
                    -- 更新进度条显示
                    local index = math.floor(self.update_count) % 100
                    if     index == 0 then
                        self:onUpdateDescription(201)
                    elseif index == 30 then
                        self:onUpdateDescription(202)
                    elseif index == 60 then
                        self:onUpdateDescription(203)
                    else
                        -- do nothing.
                    end
                else
                    if SdkMgr.InitSuccess == true then
                        if self.jump_login == false then
                            self.jump_login = true
                            PageMgr.EnterScene("LoginScene")
                        else
                            -- do nothing.
                        end
                    else
                        -- 提示重新初始化
                        SdkMgr.InitSuccess = nil
                        self:onShowNoticeBox(AssetMgr.Error.Error_SDK_Init_Fail)
                    end
                end
            end
            self.update_count = self.update_count + 1
        end

        if wait_restart == nil then
            if ClientLocalData.UserInfo.download_zip == "0" then
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip"):Show()
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_1"):Hide()
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):Hide()
                -- 刷洗Tips
                self:onUpdateTips(240)
                self:onUpdateBackground(300)
                self:onUpdateBanner(300)
                mgr_second = mgr_second + 1
            elseif ProductLine.useEfun == true or ProductLine.efunRPIN == true then
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip"):Show()
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_1"):Hide()
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):Hide()
                -- 刷洗Tips
                self:onUpdateTips(240)
                self:onUpdateBackground(180)
                self:onUpdateBanner(180)
                mgr_second = mgr_second + 1
            else
                 if SdkMgr.CallCopyrightEnable() == true then
                    wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip"):Hide()
                    wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_1"):Show()
                    wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):Show()
                    if ConstantConfig.buildChannel == "791" or ConstantConfig.buildChannel == "811" then
                        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):SetTextStr("hot_update_tips_cxsg")
                    elseif ConstantConfig.buildChannel == "801" then
                        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):SetTextStr("hot_update_tips_mlgj")
                    elseif ConstantConfig.buildChannel == "851" then
                        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):SetTextStr("hot_update_tips_sgyh")
                    else
                        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):SetTextStr("hot_update_tips_2")
                    end
                else
                    wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip"):Show()
                    wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_1"):Hide()
                    wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip_2"):Hide()
                end
            end

            -- 更新动画
            if self.ui_act and self.ui_bar then
                self.ui_act:SetLocalPos(cc.p(self.ui_bar:GetSize().x*self.ui_bar:GetPercentage(), 0))
            end
        end
    end
    --
    return self
end

-- 显示通信时的等待动画（转菊花）
function InitScene:onUpdateWaiting(show)
    if self.ui_waiting ~= nil then
        if show == true then
            self.ui_waiting:Show()
        else
            self.ui_waiting:Hide()
        end
    end
end

-- 更新提示文本的显示
function InitScene:onUpdateTips(times)
    if (mgr_second % (times + 1)) == times then
        local label_text = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_tip")
        if 1 == math.random(1, 2) then
            label_text:SetTextStr(
                wolf.TranslateMgr:GetInstance():GetText("loading_tips_event_" .. math.random(1, 54)))
        else
            label_text:SetTextStr(
                wolf.TranslateMgr:GetInstance():GetText("loading_tips_skill_" .. math.random(1, 18)))
        end
    end
end

-- 更新背景图片
function InitScene:onUpdateBackground(times)
    
    if self.preload_bg_steped < times then
        self.preload_bg_steped = self.preload_bg_steped + 1
    end
    --
    if self.preload_bg_begin == false then
        self.preload_bg_begin = true
        self.preload_bg_finish = false
        self.preload_bg_name = Utils.GetRandomBgName()
        if ProductLine.useEfun == true and cc.PLATFORM_OS_ANDROID == TargetPlatform then
            wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/UI_new/loading/KOR/" .. self.preload_bg_name .. ".plist")
        elseif ProductLine.efunRPIN == true then
            wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/UI_new/loading/IDN/" .. self.preload_bg_name .. ".plist")
        elseif ProductLine.efunXM == true then
            wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/UI_new/loading/XM/" .. self.preload_bg_name .. ".plist")
        else
            wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/UI_new/gut/" .. self.preload_bg_name .. ".plist")
        end
    else
        if self.preload_bg_finish == false or self.preload_bg_steped < times then
            -- do nothing.
        else
            local image_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login")
            image_bg:SetImageInfo(self.preload_bg_name)

            local file = SdkMgr.GetFristLoadingFileName()
            if file then
                wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg/bg_login"):SetImage(file)
            end
            
            self.preload_bg_begin = false
            self.preload_bg_steped = 0
        end
    end
end

-- 更新广告页
local loading_image_step  = 1
function InitScene:onUpdateBanner(times)
    if     ProductLine.UseNation == "Vietnam" then
        self:onUpdateBannerVN(times)
    elseif ProductLine.UseNation == "Korea" then
        -- self:onUpdateBannerKOR(times)
    end
end

-- 越南广告
function InitScene:onUpdateBannerVN(times)
    --
    if self.preload_banner_steped < times then
        self.preload_banner_steped = self.preload_banner_steped + 1
    end
    --
    if self.preload_banner_begin == false then
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_info/root"):Show()
        self.preload_banner_begin = true
        self.preload_banner_finish = false
        self.preload_banner_name = "hw_3q_" .. tostring(loading_image_step)
        wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/UI_new/loading/VN/" .. self.preload_banner_name .. ".plist")
        loading_image_step = loading_image_step + 1
        if loading_image_step > 7 then loading_image_step = 1 end
    else
        if self.preload_banner_finish == false or self.preload_banner_steped < times then
            -- do nothing.
        else
            local image_info = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_info/root/image_info")
            image_info:SetImageInfo(self.preload_banner_name)
            self.preload_banner_begin = false
            self.preload_banner_steped = 0
        end
    end
end

-- 韩国广告
function InitScene:onUpdateBannerKOR(times)
    --
    if self.preload_banner_steped < times then
        self.preload_banner_steped = self.preload_banner_steped + 1
    end
    --
    if self.preload_banner_begin == false then
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_info/root"):Show()
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_info_bottom/root"):Show()
        self.preload_banner_begin = true
        self.preload_banner_finish = false
        self.preload_banner_name = "sgz_ny_" .. tostring(loading_image_step)
        wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/UI_new/loading/KOR/" .. self.preload_banner_name .. ".plist")
        wolf.FrameMgr:GetInstance():PreloadFile("Data/Art/UI_new/loading/KOR/sgz_hx_" .. tostring(loading_image_step) .. ".plist")
        loading_image_step = loading_image_step + 1
        if loading_image_step > 7 then loading_image_step = 1 end
    else
        if self.preload_banner_finish == false or self.preload_banner_steped < times then
            -- do nothing.
        else
            local bg_name = string.gsub(self.preload_banner_name, "sgz_ny_", "sgz_hx_")
            local image_info = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_info/root/image_info")
            image_info:SetImageInfo(bg_name)
            image_info:SetLocalPos(cc.p(640.0, 350.0))

            local image_ny = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_info_bottom/root/image_info")
            image_ny:SetImageInfo(self.preload_banner_name)
            print(self.preload_banner_name)
            self.preload_banner_begin = false
            self.preload_banner_steped = 0
        end
    end
end

-- 初始化背景的预加载
function InitScene:onPreloadInit()
    --
    self.preload_bg_begin  = false
    self.preload_bg_finish = false
    self.preload_bg_name   = ""
    self.preload_bg_steped = 0
    --
    self.preload_banner_begin  = false
    self.preload_banner_finish = false
    self.preload_banner_name   = ""
    self.preload_banner_steped = 1000
    --
    wolf.GameRoot:GetMgrEventNode():AddEventLua(Evt.Evt_Core_Data_Frame_Finish, function (event)
        self:onPreloadComplete(event)
    end)
    --
    self:onUpdateBackground(0)
    self:onUpdateBanner(0)
end

-- 资源预加载完成
function InitScene:onPreloadComplete(event)
    local file = event:GetData_str()

    if file == tostring("Data/Art/UI_new/loading/VN/" .. self.preload_banner_name .. ".plist") then
        self.preload_banner_finish = true
    end
    if file == tostring("Data/Art/UI_new/loading/KOR/" .. self.preload_banner_name .. ".plist") then
        self.preload_banner_finish = true
    end

    if file == tostring("Data/Art/UI_new/gut/" .. self.preload_bg_name .. ".plist") then
        self.preload_bg_finish = true
    end
    if file == tostring("Data/Art/UI_new/loading/KOR/" .. self.preload_bg_name .. ".plist") then
        self.preload_bg_finish = true
    end
    if file == tostring("Data/Art/UI_new/loading/IDN/" .. self.preload_bg_name .. ".plist") then
        self.preload_bg_finish = true
    end
    if file == tostring("Data/Art/UI_new/loading/XM/" .. self.preload_bg_name .. ".plist") then
        self.preload_bg_finish = true
    end
end

-- 显示错误弹出框
function InitScene:onShowNoticeBox(code, arg, arg2)
    local btn_blue = wolf.UnitUIMgr:GetUINode(self.ui_box, "content/ui_btn_blue")
    local btn_yellow = wolf.UnitUIMgr:GetUINode(self.ui_box, "content/ui_btn_yellow")
    local label_text = wolf.UnitUIMgr:GetUINode(self.ui_box, "content/label_text")
    --
    if     code == AssetMgr.Error.Error_Version_Too_Old then
        -- 版本过旧，需要整包更新
        self.ui_box:Show()
        btn_blue:Hide()
        btn_yellow:SetLocalPos(cc.p(594, 10))
        --
        local function downloadButton()
            self:DoJumpChannelURL(arg)
        end
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, downloadButton)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn/label"):SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_update"))
        label_text:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_"..code))
    elseif code == AssetMgr.Error.Error_Version_Was_Old then
        -- 版本比较旧，可以更新整包
        self.ui_box:Show()
        btn_blue:Show()
        btn_yellow:SetLocalPos(cc.p(714, 10))
        --
        local function ignoreButton()
            self.ui_box:Hide()
            -- 点击忽略
            ClientLocalData.UserInfo.show_update = "1"
            ClientLocalData.SaveUserInfo()
            --
            AssetMgr.ChooseReconnect()
        end
        wolf.UnitUIMgr:GetUINode(btn_blue, "btn"):RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        wolf.UnitUIMgr:GetUINode(btn_blue, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ignoreButton)
        --
        local function downloadButton()
            self:DoJumpChannelURL(arg)
        end
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, downloadButton)
        --
        label_text:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_"..code))
    elseif code == AssetMgr.Error.Error_Network then
        -- 网络错误
        self.ui_box:Show()
        btn_blue:Hide()
        btn_yellow:SetLocalPos(cc.p(594, 10))
        --
        local function downloadButton()
            self.ui_box:Hide()
            -- 点击重连
            AssetMgr.ChooseReconnect()
        end
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, downloadButton)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn/label"):SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_reconnect"))
        label_text:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_"..code))
    elseif code == AssetMgr.Error.Error_No_Wifi then
        -- 非Wifi连接，下载确认
        self.ui_box:Show()
        btn_blue:Hide()
        btn_yellow:SetLocalPos(cc.p(594, 10))
        --
        local function downloadButton()
            self.ui_box:Hide()
            -- 开始下载文件
            AssetMgr.ChooseDownload()
        end
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, downloadButton)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn/label"):SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_download"))
        local size = 0
        if arg <= 1024 then
            size = math.ceil(arg) .. "Byte"
        elseif arg <= 1024 * 1024 then 
            size = math.ceil(arg / 1024) .. "K"
        else
            size = math.ceil(arg / 1024 / 1024) .. "M"
        end
        label_text:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_"..code), size))
    elseif code == AssetMgr.Error.Error_Notice_Download then
        -- 获取更新后，提示玩家下载
        self.ui_box:Show()
        btn_blue:Hide()
        btn_yellow:SetLocalPos(cc.p(594, 10))
        --
        local function downloadButton()
            self.ui_box:Hide()
            -- 开始下载文件
            AssetMgr.ChooseDownload()
        end
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, downloadButton)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn/label"):SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_download"))
        local size = 0
        if arg <= 1024 then
            size = math.ceil(arg) .. "Byte"
        elseif arg <= 1024 * 1024 then 
            size = math.ceil(arg / 1024) .. "K"
        else
            size = math.ceil(arg / 1024 / 1024) .. "M"
        end
        local tips = wolf.TranslateMgr:GetInstance():GetText("hot_update_error_"..code)
        tips = string.gsub(tips, "{1}", arg2)
        tips = string.gsub(tips, "{2}", size)
        label_text:SetTextStr(tips)
    elseif code == AssetMgr.Error.Error_SDK_Init_Fail then
        -- 基础SDK初始化失败
        self.ui_box:Show()
        btn_blue:Hide()
        btn_yellow:SetLocalPos(cc.p(594, 10))
        --
        local function downloadButton()
            self.ui_box:Hide()
            -- 重新初始化
            SdkMgr.CallInitSdk()
        end
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, downloadButton)
        wolf.UnitUIMgr:GetUINode(btn_yellow, "btn/label"):SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_reconnect"))
        label_text:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hot_update_error_"..code))
    end
end

-- 更新提示文本的显示
function InitScene:onUpdateDescription(code, arg, arg2, arg3)
    local notice_text = nil

    if AssetMgr.Des.Des_Update_Download_Size == code then -- 更新下载文件大小
        local size = 0
        if arg <= 1024 then
            size = math.ceil(arg) .. "Byte"
        elseif arg <= 1024 * 1024 then 
            size = math.ceil(arg / 1024) .. "K"
        else
            size = math.ceil(arg / 1024 / 1024) .. "M"
        end
        notice_text = wolf.TranslateMgr:GetInstance():GetText("hot_update_info_"..code) .. size
        self.ui_bar:SetMaxNum(arg)
        self.ui_bar:SetCurNum(arg2, true)
        -- 埋点
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.UpdateFileSize)
    elseif AssetMgr.Des.Des_Update_Download_Progress == code then -- 下载文件百分比
        notice_text = string.format(wolf.TranslateMgr:GetInstance():GetText("hot_update_info_"..code), arg3) .. math.floor(arg / arg2 * 100) .. "%"
        self.ui_bar:SetCurNum(arg, true)
    elseif AssetMgr.Des.Des_Update_Version == code then
        local game_version = string.format('<FONT template=new_touxiang_caozuo2 size=24>%s</FONT><FONT template=new_touxiang_caozuo size=24>%s</FONT>', Utils.GetString("game_version"), ClientLocalData.ClientVersion())
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_lb/root/label"):SetTextStr(game_version)
    elseif code >= 100 then
        notice_text = wolf.TranslateMgr:GetInstance():GetText("hot_update_info_"..code)
    end

    if notice_text ~= nil then
        self.ui_tips:SetTextStr(notice_text)
    end
end

function InitScene:HotUpdateModule(fileName)
    local moduleName = string.gsub(fileName, "/", ".")
    -- 去掉.lua后缀
    local extIndex = string.find(moduleName, ".lua")
    if nil ~= extIndex then
        local moduleName = string.sub(moduleName, 1, extIndex - 1)
        table.insert(self.update_module, moduleName)
    end
end

function InitScene:HotUpdateResource(fileName)
    table.insert(self.update_resource, fileName)
end

function InitScene:HotUpdateFinish()
    print("InitScene:HotUpdateFinish()")
    AssetMgr.Over()

    -- 埋点
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.UpdateEnd)

    self.update_count = HOT_UPDATE_DOWNLOAD_END
end

function InitScene:ReloadModule()
    if old_print then
        print = old_print
    end
    for _, moduleName in ipairs(self.update_module) do
        if nil ~= package.loaded[moduleName] then
            if moduleName ~= "src.app.views.InitScene" then
                package.loaded[moduleName] = nil
                require(moduleName)
                print("InitScene:ReloadModule()......................"..moduleName)
            end
        end
    end
    print = PrintTrace
end

-- 获取跳转链接
function InitScene:DoJumpToAppStore(channel_id)
    local normal_url = nil
    SdkMgr.channel_id = channel_id
    -- 获得服务器channel.xml文件
    local local_xml_path = wolf.Utility:GetUserSaveDirectory() .. "channel.xml"
    local code = wolf.Downloader:ReadUrlToFile("http://qqsgmgr.bianfeng.com/frontVersion/"..ConstantConfig.buildChannel.."/channel.xml", local_xml_path)
    if 0 == code then
        local xmlParser = require("src.wolf.utility.xmlParser").new()
        local nodeRemote = xmlParser:loadFile(local_xml_path)
        local sizeRemote = nodeRemote.versions:numChildren()

        for i=1, sizeRemote do
            local temNodeRemote = nil
            if 1 == sizeRemote then
                temNodeRemote = nodeRemote.versions.channel
            else
                temNodeRemote = nodeRemote.versions.channel[i]
            end
            local remoteVersion = temNodeRemote["@ID"]
            if channel_id == remoteVersion then
                normal_url = temNodeRemote["@url"]
                break
            end
        end
    end

    if normal_url ~= nil then
        Utils.JumpToBrowser(normal_url)
    else
        -- do nothing.
    end
end

function InitScene:DoJumpChannelURL(arg_url)
    if arg_url ~= nil and string.len(arg_url) > 10 then
        Utils.JumpToBrowser(arg_url)
    else
        local application = cc.Application:getInstance()
        if application then
            local platform = application:getTargetPlatform()
            if cc.PLATFORM_OS_WINDOWS == platform then
                -- do nothing.
            elseif cc.PLATFORM_OS_IPHONE == platform or cc.PLATFORM_OS_IPAD == platform then
                local luaoc = require "src.cocos.cocos2d.luaoc"

                local ok, ret = luaoc.callStaticMethod("RootViewController", "getChannelId",  { func = function(args) self:DoJumpToAppStore(args) end })
                if not ok then
                    print("...........InitScene.GetChannel was wrong!...........")
                else
                    print("...........InitScene.GetChannel is OK!...........")
                end
            elseif cc.PLATFORM_OS_ANDROID == platform then
                local luaj = require "src.cocos.cocos2d.luaj"

                local CallBack = {function(args) self:DoJumpToAppStore(args) end}
                local ok, ret = luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getChannelID", CallBack, "(I)V")
                if not ok then
                    print("...........InitScene.GetChannel was wrong!...........")
                else
                    print("...........InitScene.GetChannel is OK!...........")
                end
            end
        end
    end
end

return InitScene
