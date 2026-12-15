--------------------------------------------------------------------------
-- chengzhijun 2015
-- for Global
--------------------------------------------------------------------------

local mgr_file = {}
local function Require(path)
    table.insert(mgr_file, path)
end

local mgr      = nil
local mgr_name = nil
local function DoRequire()
    if mgr then
        return mgr, mgr_name
    end
    --
    mgr      = {}
    mgr_name = {}
    --
    print(mgr_file)
    for __, path in pairs(mgr_file) do
        loadstring("require '" .. path .. "'")()
    end
    --
    for __, path in pairs(mgr_file) do
        local pos = string.find(path, "%.")
        while 1 do
            local tmp = pos
            pos = string.find(path, "%.", pos+1)
            if not pos then
                pos = tmp
                break
            end
        end
        local name = string.sub(path, pos+1, -1)
        local m = loadstring("return " .. name)()
        if not m then
            print("DoRequire error: " .. name)
        end
        table.insert(mgr, m)
        table.insert(mgr_name, name)
    end
    --
    return mgr, mgr_name
end

-- 注意！！
-- Require()只加载带有Init/Free/Start/Over的Mgr
-- 其他的全局文件使用普通的require "xxx"来加载
--
-- 顺序不是随意的！！
-- 会按照这里的顺序进行初始化Init
Require("src.app.common.Common")
Require("src.app.UI.UICloudMgr")
Require("src.app.views.PageMgr")
Require("src.app.guide.GuideMgr")
Require("src.app.costLimit.CostLimitMgr")
Require("src.app.upgrade.VersionMgr")
Require("src.app.upgrade.UnLockMgr")
Require("src.app.chat.model.ChatMgr")
Require("src.app.UI.UIMainNew")
Require("src.app.UI.UIViewMgr")
Require("src.app.UI.UIActiveMgr")
Require("src.app.show.control.ShowMgr")
Require("src.app.worldbase.control.WGroupMgr")
Require("src.app.worldbase.control.WBaseMgr")
Require("src.app.worldbase.control.WCatchMgr")
Require("src.app.worldreal.control.WorldMgr")
Require("src.app.worldcross.control.CrossMgr")
Require("src.app.worldpve.control.WorldPveMgr")
Require("src.app.worldept.control.EptMgr")
Require("src.app.worldconfrontation.control.CFTMgr")
Require("src.app.story.control.StoryMgr")
Require("src.app.capital.CapitalMgr")
Require("src.app.UI.MarqueeMgr")
Require("src.app.chapter.ChapterMgr")
Require("src.app.feats.control.FeatMgr")
Require("src.app.feats.model.RanklistMgr")
Require("src.app.drawCard.DrawCardMgr")
Require("src.app.hero.HeroMgr")
Require("src.app.equipment.EquipmentMgr")
Require("src.app.bag.BagMgr")
Require("src.app.mail.MailMgr")
Require("src.app.UI.CiViewsMgr")
Require("src.app.battle.BattleMgr")
Require("src.app.login.LoginMgr")
Require("src.app.countrySelect.model.CountrySelectMgr")
Require("src.app.emperorCity.EmperorCityMgr")
Require("src.app.emperorCity.EmperorRewardMgr")
Require("src.app.mission.model.MissionMgr")
Require("src.app.mission.model.MissionViewMgr")
Require("src.app.technologyNew.TechnologyMgr")
Require("src.app.sacrifice.model.SacrificeMgr")
Require("src.app.townHall.TownHallMgr")
Require("src.app.store.model.StoreMgr")
Require("src.app.equipmentReplica.model.EquipmentReplicaMgr")
Require("src.app.nation.model.NationMgr")
Require("src.app.nation.model.NationCounsellorMgr")
Require("src.app.threeKindomBattle.ThreeKindomBattleMgr")
Require("src.app.campaignEntrance.controller.CampaignEntranceMgr")
Require("src.app.battleUIMgr.BattleUIMgr")
Require("src.app.upgrade.UpgradeMgr")
Require("src.app.upgrade.FunctionNewMgr")
Require("src.app.heroFormation.HeroFormationMgr")
Require("src.app.charge.control.ChargeMgr")
Require("src.app.views.OrderMgr")
Require("src.app.chain.model.ChainMgr")
Require("src.app.roleInfo.model.RoleInfoMgr")
Require("src.app.roleInfo.model.FuncCheckMgr")
Require("src.app.heroCard.HeroCardMgr")
Require("src.app.seven.control.SevenMgr")
Require("src.app.addiction.control.AddictionMgr")
Require("src.app.battleMacro.BattleMacroMgr")
Require("src.app.recycle.RecycleMgr")
Require("src.app.redpoint.RedPointMgr")
Require("src.app.activity.control.ActivityMgr")
Require("src.app.common.utility.CfgMgr")
Require("src.app.playerRank.control.PlayerRankMgr")
Require("src.app.gossip.model.GossipMgr")
Require("src.app.nationTask.NationTaskMgr")
Require("src.app.kfgzEntrance.KFGZEntranceMgr")
Require("src.app.boundlessDungeon.BoundlessDungeonMgr")
Require("src.app.workshop.controller.WorkShopMgr")
Require("src.app.chariotQue.controller.ChariotQueMgr")
Require("src.app.chariotDevelop.controller.ChariotDevelopMgr")
Require("src.app.powerAccess.PowerAccessMgr")
Require("src.app.essayQuestion.EssayQuestionMgr")
Require("src.app.arena.ArenaMgr")
Require("src.app.treasureHall.TreasureHallMgr")
Require("src.app.kirinCourt.controller.KirinCourtMgr")
Require("src.app.download.DownloadPackageMgr")
Require("src.app.package.ZipPackageMgr")
Require("src.app.red_generals.RedGeneralsMgr")
Require("src.app.god_generals.GodGeneralsMgr")
Require("src.app.kfgzInfo.KfgzTaskMgr")
Require("src.app.heroStar.HeroStarMgr")
Require("src.app.astrology.AstrologyMgr")
Require("src.app.congratulate.CongratulateMgr")
Require("src.app.areanCelebrate.ArenaCelebrateMgr")
Require("src.app.suits.SuitsMgr")
Require("src.app.suitsChapter.SuitsChapterMgr")
Require("src.app.comment.CommentMgr")
Require("src.app.uncharted.UnchartedMgr")
Require("src.app.kfyzTask.KfyzTaskMgr")
Require("src.app.dynasty.DynastyMgr")
Require("src.app.team.TeamMgr")
Require("src.app.generalsEnter.GeneralsEnterMgr")
Require("src.app.generalsConversion.GeneralsConversionMgr")
Require("src.app.kfyzEntrance.KfyzEntranceMgr")
Require("src.app.decoSetsManager.DecoSetsMgr")
-- Require("src.app.nationCamp.NationCampMgr")
Require("src.app.corps.CorpsMgr")
Require("src.app.return_act.control.ReturnMgr")
Require("src.app.costActRank.control.CostActRankMgr")
Require("src.app.secretArena.SecretArenaMgr")
Require("src.app.confrontationEnter.ConfrontationEnterMgr")
Require("src.app.gem.GemMgr")
Require("src.app.worldbossInfo.model.WorldBossInfoMgr")
Require("src.app.final_god_generals.FinalGodGeneralsMgr")
Require("src.app.activity_yysz.YunYouShenZhouMgr")
Require("src.app.countryChange.CountryChangeMgr")
Require("src.app.common.utility.JumpMgr")
---------------------------------------------------------------

local error_count = 0

---------------------------------------------------------------

-- 需要时加入，不需要时移除，并且会在C++中运行，lua报错后不影响别的
-- Update分为16级，1级最先up，默认9级，同级不保证先后顺序
local _Updata_func = {}
-- Touch没有先后优先级
local _Touch_func  = {}
-- Push没有先后优先级
local _Push_func   = {}

---------------------------------------------------------------

AppUser = AppUser or {}

function AppUser.GetMgr()
    return DoRequire()
end

function AppUser.GetMgrNum()
    return #mgr_file
end

function AppUser.InitOver()
    AppUser.init_over = true
    --
    cc.disable_global()
    --
    for i=1,16 do
        _Updata_func[i] = {}
    end
    AppUser.AddUpdate("Network", Network.Update, 1)
    AppUser.AddUpdate("PageMgr",PageMgr.Update)
    AppUser.AddUpdate("ChatMgr", ChatMgr.Update)
    AppUser.AddUpdate("DrawCardMgr", DrawCardMgr.Update)
    AppUser.AddUpdate("FeatMgr", FeatMgr.Update)
    AppUser.AddUpdate("SdkMgr", SdkMgr.Update)
    AppUser.AddUpdate("GuideMgr", GuideMgr.Update)
    AppUser.AddUpdate("CampaignEntranceMgr", CampaignEntranceMgr.Update)
end

---------------------------------------------------------------

local _lua_error = nil

-- 运行一个lua函数，函数内lua报错不影响外面的lua环境
function AppUser.DoSafeFunc(func)
    _lua_error = nil
    wolf.Utility:DoLuaFunc(func)
end

-- 若DoSafeFunc中lua报错，由此得到报错信息，无报错返回nil
function AppUser.GetLuaError()
    return _lua_error
end

local error_info_ui = nil
local debug_mode_ui = nil

---------------------------------------------------------------

function AppUser.AppInit()
    error_count = 0
    AppUser.init_over = false
    --
    wolf.Utility:DebugMode("0" ~= ClientLocalData.UserInfo.debug)
    cc.Director:getInstance():setDisplayStats(ConstantConfig.isDebug)
    --
    if ConstantConfig.isDebug then
        error_info_ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/error.layout", true)
        error_info_ui:Hide()
        wolf.UnitUIMgr:GetInstance():SetUILevel(error_info_ui, 13)
    end
    --
    AudioMgr.Init()
    RoleLocalData.Init()
    SdkMgr.Init()
    AndroidKeyMgr.Init()
    -- 初始化安全区域
    if HighWolfVer("1.0.20") then
        wolf.SystemData:InitScreenSafeData(SdkMgr.CallGetPhoneSafeArea().top, SdkMgr.CallGetPhoneSafeArea().bottom, SdkMgr.CallGetPhoneSafeArea().left, SdkMgr.CallGetPhoneSafeArea().right)
    end
end

function AppUser.AppFree()
    if AssetMgr.IN_PROGRESS then
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.UpdateFailure)
    end
    --
    if mgr ~= nil then
        for k,v in pairs(mgr) do
            print("free: " .. mgr_name[k])
            v.Free()
        end
        mgr = {}
    end
    --
    AndroidKeyMgr.Free()
    SdkMgr.Free()
    DownloadMgr.Free()
    RoleLocalData.Free()
    AudioMgr.Free()
end

function AppUser.AppPause()
    --
    if AppUser.init_over then
        AudioMgr.AppPause()
        WorldMgr.AppPause()
        AndroidKeyMgr.AppPause()
    end
end

function AppUser.AppResume()
    Network.Heartbeat_A()
    --
    if AppUser.init_over then
        BattleMgr.AppResume()
        BattleMacroMgr.AppResume()
        WorldMgr.AppResume()
        AudioMgr.AppResume()
        AndroidKeyMgr.AppResume()
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GameResume)
    end
end

function AppUser.GamePause()
    --
end

function AppUser.GameResume()
    --
end

---------------------------------------------------------------

function AppUser.AddUpdate(name, func, level)
    if not name or "string" ~= type(name) or "" == name then return end
    if not func or "function" ~= type(func) then return end
    if not level or "number" ~= type(level) or level < 0 or level > 16 then level = 9 end
    --
    _Updata_func[level][name] = func
end

function AppUser.RemoveUpdate(name)
    if not name or "string" ~= type(name) or "" == name then return end
    --
    for idx,list in pairs(_Updata_func) do
        local flag = false
        for sign,func in pairs(list) do
            if sign == name then
                _Updata_func[idx][sign] = nil
                flag = true
                break
            end
        end
        if flag then
            break
        end
    end
end

function AppUser.AppUpdate(_delta)
    if not AppUser.init_over then return end
    --
    local index = 0
    local name  = ""
    local function Updata()
        _Updata_func[index][name](_delta)
    end
    for idx,list in pairs(_Updata_func) do
        index = idx
        for sign,func in pairs(list) do
            name = sign
            AppUser.DoSafeFunc(Updata)
        end
    end
    --
    error_count = 0
end

---------------------------------------------------------------

function AppUser.AppError(_error)
    if type(_error) == "string" then
        AppUser.Log("error form c++:\n" .. _error)
    end
end

function AppUser.AppDebug(on)
    local function SyncState()
        local function SetState(lable, state)
            if state then
                lable:SetTextStr("on");
            else
                lable:SetTextStr("off");
            end
        end
        --
        local debug_state = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/debug/btn/state")
        local log_state   = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/log/btn/state")
        local gm_state    = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/gm/btn/state")
        --
        SetState(debug_state, ConstantConfig.isDebug)
        SetState(log_state,   ConstantConfig.enableLog)
        SetState(gm_state,    ConstantConfig.enableGM)
    end
    --
    if not debug_mode_ui then
--        if not ConstantConfig.isDebug then
--            return
--        end
        --
        debug_mode_ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/debug.layout", true)
        debug_mode_ui:Hide()
        wolf.UnitUIMgr:GetInstance():SetUILevel(debug_mode_ui, 14)
        --
        local function DebugMode()
            ConstantConfig.isDebug = not ConstantConfig.isDebug
            SyncState()
            cc.Director:getInstance():setDisplayStats(ConstantConfig.isDebug)
            if ConstantConfig.isDebug then
                if not error_info_ui then
                    error_info_ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/error.layout", true)
                    error_info_ui:Hide()
                    wolf.UnitUIMgr:GetInstance():SetUILevel(error_info_ui, 13)
                end
            end
        end
        local debug_btn = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/debug/btn")
        debug_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, DebugMode)
        --
        local function LogMode()
            ConstantConfig.enableLog = not ConstantConfig.enableLog
            SyncState()
        end
        local log_btn = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/log/btn")
        log_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, LogMode)
        --
        local function GmMode()
            ConstantConfig.enableGM = not ConstantConfig.enableGM
            SyncState()
        end
        local gm_btn = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/gm/btn")
        gm_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, GmMode)
        --
        local function LogToFile()
            AppUser.LogToFile()
        end
        local log_to_file = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/file/btn")
        log_to_file:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, LogToFile)
        --
        local function Restart()
            wolf.Utility:RestartLua()
        end
        local restart_lua = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/restart/btn")
        restart_lua:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Restart)
        --
        local function TexInfo()
            wolf.Utility:PrintTexInfo()
        end
        local tex_info = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/tex/btn")
        tex_info:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, TexInfo)
        --
        local function MemCheck()
            wolf.Utility:MemoryLeakCheck()
        end
        local mem_check = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/memory/btn")
        mem_check:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, MemCheck)
        --
        local function Hide()
            debug_mode_ui:Hide()
        end
        local hide_me = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/hide/btn")
        hide_me:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Hide)
        --
        local function func_1()
            --
        end
        local func_1_lua = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/func_1/btn")
        func_1_lua:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func_1)
        --
        local function func_2()
            --
        end
        local func_2_lua = wolf.UnitUIMgr:GetUINode(debug_mode_ui, "root/root/func_2/btn")
        func_2_lua:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func_2)
    end
    --
    if on then
        debug_mode_ui:Show()
    else
        debug_mode_ui:Hide()
    end
    --
    SyncState()
end

function AppUser.AppCommonEvt(evt, info)
    --print(string.format("AppUser.AppCommonEvt(%d, %s)", tonumber(evt), tostring(info)))
    if type(evt) ~= "number" or type(info) ~= "string" then
        return
    end
    if not info or "" == info then
        return
    end
    --
    if evt == Evt.Evt_Core_UI_PushButton_Click then
        AudioMgr.PlayUISound(info)
    elseif evt == Evt.Evt_Core_UI_Tab_Change then
        AudioMgr.PlayUISound(info)
    elseif evt == Evt.Evt_Core_UI_Tab_On then
        AudioMgr.PlayUISound(info)
    end
end

---------------------------------------------------------------

-- 游戏登出时的回调
function AppUser.NetReLogin()
    PageMgr.ReLogin()
    FeatMgr.Clear()
	MainUI.Clear()
end

-- 网络错误弹窗时的回调
function AppUser.NetShowEvtEvt()
    MainUI.CloseMainWeb()
    GuideMgr.NetShowEvtEvt()
end

-- 网络重连成功后
function AppUser.NetReConnect()
    MissionMgr.JudgeUnLock()
    WGroupMgr.ReConnect()
    GuideMgr.NetReConnect()
end

function AppUser.TouchEffect(state, x, y)
    if not AppUser.init_over then return end
    --
    if Touch.press == state then
        TouchEffect.Touch(x, y)
        --TouchEffect.TouchRipple(x, y)
    end
    TouchEffect.TouchFunc(state, x, y)
end

---------------------------------------------------------------

function AppUser.AddTouch(name, press, release, move, cancel)
    if not name or "string" ~= type(name) or "" == name then return end
    if press   and "function" ~= type(press)   then return end
    if release and "function" ~= type(release) then return end
    if move    and "function" ~= type(move)    then return end
    if cancel  and "function" ~= type(cancel)  then return end
    --
    _Touch_func[name] = {}
    _Touch_func[name][Touch.press]   = press
    _Touch_func[name][Touch.release] = release
    _Touch_func[name][Touch.move]    = move
    _Touch_func[name][Touch.cancel]  = cancel
end

function AppUser.RemoveTouch(name)
    if not name or "string" ~= type(name) or "" == name then return end
    --
    _Touch_func[name] = nil
end

function AppUser.SingleTouch(state, x, y)
    if not AppUser.init_over then return end
    --
    local name = ""
    local function Touch()
        _Touch_func[name][state](x, y)
    end
    for sign,func in pairs(_Touch_func) do
        if func[state] then
            name = sign
            AppUser.DoSafeFunc(Touch)
        end
    end
end

function AppUser.MultiTouchs(_id, state, x, y)
    if not AppUser.init_over then return end
    --
    if Touch.press == state then
        --
    elseif Touch.release == state then
        --
    elseif Touch.move == state then
        --
    elseif Touch.cancel == state then
        --
    end
end

---------------------------------------------------------------

local log_flag  = false
local log_count = 0
local log_limit = 12
function AppUser.Log(info)
    local flag = false
    --
    if type(info) == "string" then
        if string.find(info, "+++lua+++") or string.find(info, "+++cpp+++") then
            return
        end
        local pos = string.find(info, "stack traceback:")
        if pos and pos > 10 then
            flag = true
        end
    end
    --
    if flag then
        if not _lua_error then
            _lua_error = info
        end
    end
    --
    if flag and log_count < log_limit then
        if ConstantConfig.isDebug and not log_flag then
            if error_info_ui then
                error_info_ui:Show()
                --
                local label = wolf.UnitUIMgr:GetUINode(error_info_ui, "Layout_info/info")
                label:SetTextStr(info)
                --
                local function Hide()
                    error_info_ui:Hide()
                    log_flag = false
                end
                local btn = wolf.UnitUIMgr:GetUINode(error_info_ui, "Layout_bg/btn")
                btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Hide)
            end
            --
            log_flag = true
        end
        --
        if ConstantConfig.enableErrorLog then
            if 0 == error_count then
                error_count = 1
                --
                if Network.IsLogin() then
                    local _info = "\n[+++lua+++]\n" .. "first\n" .. "Ver1: " .. ConstantConfig.buildVersion .. "\n" .. "Ver2: " .. ClientLocalData.ClientVersion() .. "\n" .. info
                    Network.Send_C("remoteLog", {["log"] = _info})
                end
            else
                if Network.IsLogin() then
                    local _info = "\n[+++lua+++]\n" .. "second\n" .. "Ver1: " .. ConstantConfig.buildVersion .. "\n" .. "Ver2: " .. ClientLocalData.ClientVersion() .. "\n" .. info
                    Network.Send_C("remoteLog", {["log"] = _info})
                end
            end
        end
        --
        log_count = log_count + 1
    end
end

local log_to_file       = nil
local log_to_file_path  = nil
local log_to_file_count = 1
local log_to_file_limit = 512
function AppUser.LogToFile(info)
    if not log_to_file then
        log_to_file = {}
        for i=1, log_to_file_limit do
            log_to_file[i] = ""
        end
    end
    --
    if not log_to_file_path then
        log_to_file_path = wolf.Utility:GetUserSaveDirectory()
        if cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local path = Utils.GetStorageDirectory()
            wolf.Utility:Print("sd path: " .. path)
            if path and path ~= "" then
                log_to_file_path = path
            end
        end
        log_to_file_path = log_to_file_path .. "san_slg/"
        --
        if not cc.FileUtils:getInstance():isDirectoryExist(log_to_file_path) then
            cc.FileUtils:getInstance():createDirectory(log_to_file_path)
        end
    end
    --
    if not info then
        local data = log_to_file[log_to_file_count]
        log_to_file[log_to_file_count] = data .. "\n\n\n###############################\n\n\n"
        --
        local file_name = log_to_file_path .. wolf.Utility:GetYearTimeString() .. ".log"
        cc.FileUtils:getInstance():writeValueVectorToFile(log_to_file, file_name)
        --
        log_to_file[log_to_file_count] = data
    else
        if log_to_file_count <= log_to_file_limit then
            log_to_file[log_to_file_count] = info
        else
            log_to_file_count = 1
            log_to_file[log_to_file_count] = info
        end
        log_to_file_count = log_to_file_count + 1
    end
end

---------------------------------------------------------------

function AppUser.AddPush(cmd, name, func)
    if not cmd or "string" ~= type(cmd) or "" == cmd then return end
    if not name or "string" ~= type(name) or "" == name then return end
    if not func or "function" ~= type(func) then return end
    --
    _Push_func[cmd]       = _Push_func[cmd] or {}
    _Push_func[cmd][name] = func
end

function AppUser.RemovePush(cmd, name)
    if not cmd or "string" ~= type(cmd) or "" == cmd then return end
    if not name or "string" ~= type(name) or "" == name then return end
    --
    if _Push_func[cmd] then
        _Push_func[cmd][name] = nil
    end
end

function AppUser.ServerMsg(_cmd, _body)
    local name = ""
    local function Push()
        _Push_func[_cmd][name](_body)
    end
    if _Push_func[_cmd] then
        for sign,func in pairs(_Push_func[_cmd]) do
            name = sign
            AppUser.DoSafeFunc(Push)
        end
    end
    --
    if "push@update" == _cmd then
        ValueModify.Update(_body)
    end

    --世界消息处理
    if RMsgMgr.netlist[_cmd] ~= nil then
        RMsgMgr.handleWldPush(_cmd,_body)
    end
    
    --跨服国战消息处理
    if CMsgMgr.netlist[_cmd] ~= nil then
        CMsgMgr.handleCrsPush(_cmd,_body)
    end

    --1v1消息处理
    if CFTMsgMgr.netlist[_cmd] ~= nil then
        CFTMsgMgr.handleCFTPush(_cmd,_body)
    end

    --远征消息处理
    if EMsgMgr.netlist[_cmd] ~= nil then-- and PageMgr.IsInEptScene()
        EMsgMgr.handleEptPush(_cmd,_body)
    end
    
    if "push@forceName" == _cmd then
        PlayerData.ModifyNationName(_body["data"].forceInfo)
    end    

    if "push@evaluation" == _cmd then
        CommentMgr.PushData(_body["data"])
    end

    if "push@evaluationRed" == _cmd then
        CommentMgr.PushRedData(_body["data"])
    end
    
    if "push@redHeroTaskChange" == _cmd then
        RedGeneralsMgr.RecvPush( _body["data"] )
        GodGeneralsMgr.RecvPush( _body["data"] )
        GeneralsConversionMgr.RecvPush( _body["data"] )
    end

    if "push@nationTaskChange" == _cmd or "cross@push@nationTaskChange" == _cmd or "yz@push@nationTaskChange" == _cmd or "ovo@push@nationTaskChange" == _cmd then
        WNTaskMgr.NationTaskChange(_body["data"])
    elseif "push@nationTaskRequestChange" == _cmd or "cross@push@nationTaskRequestChange" == _cmd or "yz@push@nationTaskRequestChange" == _cmd or "ovo@push@TaskRequestChange" == _cmd then
        WNTaskMgr.NationTaskRequestChange(_body["data"])
        MissionMgr.NationTaskChange(_body)
    elseif "push@edictTaskChange" == _cmd or "cross@push@edictTaskChange" == _cmd or "yz@push@edictTaskChange" == _cmd or "ovo@push@edictTaskChange" == _cmd then
        NationTaskMgr.PushEdict(_body["data"])
        WNTaskMgr.PushEdict(_body["data"])
    elseif "push@nationTaskEnd" == _cmd or "cross@push@nationTaskEnd" == _cmd or "yz@push@nationTaskEnd" == _cmd then
        WNTaskMgr.NationTaskEnd(_body["data"])
        MissionMgr.NationTaskEnd(_body)
    elseif "push@nationLevelUp" == _cmd then
        NationMgr.TryToShowNationUpgradeView(_body["data"]["nationLevel"])
    elseif "push@battle" == _cmd then
        if 1 == _body.data.type then
            BattleMgr.RecvBattleEndData(_body.data)
        elseif 4 == _body.data.type then
            BattleMgr.RecvWaitCountData(_body.data)
        elseif 6 ==  _body.data.type then
            BattleMgr.RecvOccupyCDData(_body.data)
        elseif 8 == _body.data.type then
            BattleMgr.RecvMaxRoundData(_body.data)
        elseif 2 == _body.data.type or nil == _body.data.type then
            BattleMgr.RecvRoundsData(_body.data)
            EmperorCityMgr.QuickBattleResult(_body.data)
            SecretArenaMgr.QuickBattleResult(_body.data)
        end
    elseif "push@war" == _cmd then
        if 1 == _body.data.type then
            BattleMacroMgr.RecvCityBattleEndData(_body.data)
        elseif 4 == _body.data.type then
            BattleMacroMgr.RecvCityBattleWaitCountData(_body.data)
        elseif 6 == _body.data.type then
            BattleMacroMgr.RecvCityBattleOccupyCDData(_body.data)
        elseif 100 == _body.data.type then
            BattleMgr.RecvMacroActionsData(_body.data)
            BattleMacroMgr.RecvCityBattleActionsData(_body.data)
        elseif 101 == _body.data.type then
            BattleMgr.RecvMacroBattleSnapData(_body.data)
            BattleMacroMgr.RecvCityBattleSnapData(_body.data)
        end
    elseif "push@chat" == _cmd then
        if _body.data.chatType == ChatChannelType.NATIONTASKSHOT then
            print("find ....")
            if ChatMgr.delegate then
                print("find delegate")
                local data = {}
                data.name = _body.data.from.name
                data.content = _body.data.content
                data.forceId = _body.data.from.forceId
                ChatMgr.delegate:AddShot(data,_body.data.to.extra)
            end
            return
        end

        ChatMgr.RecvChatTextData(_body.data)
        if _body.data.from.isCounsellor then
            MainUI.AddCounsellorMessage(_body.data.content)
        end
    elseif "push@nationReportLikeUpdate" == _cmd then
        local data = _body.data
        if ChatMgr.delegate then
            ChatMgr.delegate:RecvPushLike(data)
        end
    elseif "push@voice" == _cmd then
        ChatMgr.RecvChatVoiceData(_body.data)
    elseif "push@nationChatCache" == _cmd then
        ChatMgr.RecvNationChatCache(_body.data)
    elseif "push@buildingUpgrade" == _cmd then
        CapitalMgr.RecvBuildingUpgradedData(_body.data)
    elseif "push@drawCardFree" == _cmd then
        CapitalMgr.RecvFreeDrawCardData(_body.data)
    elseif "push@ngaTimes" == _cmd then
        CapitalMgr.RecvTownHallTaskData(_body.data)
    elseif "push@hasPrivateMail" == _cmd then
        MailMgr.RecvPrivyUnReadChange(_body.data)
    elseif "push@newPrivateMail" == _cmd then
        MailMgr.RecvPrivateMailChange(_body.data)
    elseif "push@fog" == _cmd then
        WFogMgr.RecvFogPush(_body.data)
    elseif "push@fog@update" == _cmd then
        WFogMgr.RecvFogUpdatePush(_body.data)
    elseif "push@battleResult" == _cmd then
        EmperorCityMgr.RecvBattleResult(_body.data)
    elseif "push@taskRequestChange" == _cmd then
        MissionMgr.TaskRequestChange(_body.data)
    elseif "push@taskChange" == _cmd then
        MissionMgr.TaskStateChange(_body.data)
    elseif "push@dailyLiveness" == _cmd then
        MissionMgr.DailyLiveness(_body.data)
    elseif "push@techLv" == _cmd then
        TechnologyMgr.PushTechLv(_body.data)
    elseif "push@heroAttr" == _cmd then
        HeroMgr.ShowTips(_body.data)
    elseif "push@moniqi" == _cmd then
        BattleMgr.RecvBattleSimData(_body.data)
    elseif "push@smallMoniqi" == _cmd then
        BattleMgr.RecvBattleSimAdvData(_body.data)
    elseif "push@ngaState" == _cmd then
        TownHallMgr.TaskStatePush(_body.data)
    elseif "push@contend" == _cmd then
        ThreeKindomBattleMgr.PushContend(_body.data)
    elseif "push@playerLvUp" == _cmd then
        UpgradeMgr.PlayerLvUp(_body.data)
        GuideMgr.PlayerLvUpPush(_body.data)
    elseif "push@func" == _cmd then
        -- FunctionNewMgr.FunctionNew(_body.data)
        UnLockMgr.push(_body.data)
    elseif "push@guideTask" == _cmd then
        GuideMgr.ReloadList(_body.data)
    elseif "push@showAd" == _cmd then
        UIActiveMgr.InitList(_body.data)
    elseif "push@goldenVip" == _cmd then
        if 1 == _body.data.goldenVipEntry then
            MainUI.AddActivetyQue(1024)
        end
    elseif "push@armyChain" == _cmd then
        ChainMgr.AccepetPush(_body.data)
        EquipmentMgr.RecvArmyChain(_body.data)
    elseif "push@activityStart" == _cmd then
        local data = nil
        local act_id = _body.data.activityType
        if type(act_id) == "string" then
            act_id = act_id .."+".._body.data.activityId
        end
        for k,v in pairs(_body.data) do
            data = data or {}
            data[k] = v
        end
        if data then
            data.id = act_id
        end

        if PlayerData.uniqueId and not PlayerData.isShowPseudoRed then
            PlayerData.SetPseudoRed(data.isShowPseudoRed)
        end
        MainUI.AddActivetyQue( act_id, data)
        -- ActivityMgr.CheckUpDateAcitityList( _body.data )
    elseif "push@activityEnd" == _cmd then
        local act_id = _body.data.activityType
        if type(act_id) == "string" then
            act_id = act_id .."+".._body.data.activityId
        end

        if _body.data.activityType == "operation_seven" then
            act_id = _body.data.activityType
        end

        if ( act_id == "operation_seven" or act_id == "seven_day") and PageMgr.GetCurMgrName() == "SevenMgr" then
            PageMgr.CloseMgr()
        end



        MainUI.RemoveActivety(act_id, _body.data.entranceName)
        ActivityMgr.CheckUpDateAcitityList( _body.data )
    elseif "push@strengthenMasterFinish" == _cmd then
        EquipmentMgr.StrengthMasterFinish(_body.data)
    elseif "push@antiAddiction" == _cmd then
        AddictionMgr.ShowTip( AddictionMgr.TipTypes.MessageBox_1, _body.data)
    elseif "push@army" == _cmd then
        
    elseif "push@red" == _cmd then
        RedPointMgr.ItemPush(_body.data)
    elseif "push@ymnPay" == _cmd then
        local data = _body.data
        if data.success then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("charge_suc"))
            TrackerMgr.SendChargeSuccessed(data)
            ChargeMgr.CheckRefresh()
        else
            TrackerMgr.SendChargeFailure(data)
            local texts = Utils.GenerateHtmlStr({"charge_fail", "new_common", 35})
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("title_chongzhi", texts, nil, "san_slg_common_ok", PageMgr.CloseView))
        end
    elseif "push@orderPay" == _cmd then
        SdkMgr.ReceiptGoods(_body.data)
        if _body.data.success then
            TrackerMgr.SendChargeSuccessed(_body.data)
        else
            TrackerMgr.SendChargeFailure(_body.data)
        end
    elseif "push@firstOfficialReward" == _cmd then
        EmperorCityMgr.FirstOfficialReward(_body.data)
    elseif "push@log" == _cmd then
        TrackerMgr.VirtualCurrencyChange(_body.data)
    elseif "push@hasNewBuilding" == _cmd then
        CapitalMgr.RecvBuildingNewData(_body.data)
    elseif "push@worldTaskChange" == _cmd then
        MainUI.ShowWorldTask(_body.data)
    elseif "push@arenaMatchState" == _cmd then
        MainUI.ShowLTIconInfo(nil,_body.data)
        MainUI.ShowCrossLTIconInfo( nil,_body.data )
    elseif "push@buyBuildForceEnd" == _cmd then
        CapitalMgr.RecvBuildingConstructorExpiredData(_body.data)
    elseif "push@buildForceOpen" == _cmd then
        CapitalMgr.RecvBuildingConstructorOpenedPermanentData(_body.data)
    elseif "push@horseLampAnn"  == _cmd then
        RaceLampMgr.AddRaceLampInfo(_body.data)
    elseif "push@keepAttackAccept"  == _cmd then
        MainUI.AddAttack(_body.data)
    elseif "push@keepAttackProcess"  == _cmd then
        MainUI.ChangeAttack(_body.data)
    elseif "push@appointmentNotice"  == _cmd then
        PlayerData.isCounsellor = _body.data.isAppointment
        MainUI.SetCounsellorVisible(PlayerData.isCounsellor)
    elseif "push@counsellorMode" == _cmd then
        PlayerData.counsellorMode = _body.data.counsellorMode
        NationMgr.SetCounsellorEnable()
    elseif "push@killRank"  == _cmd then
        MainUI.ChangeKillRank(_body.data)
    elseif "cross@push@killRank" == _cmd then
        if WGroupMgr.IsInCrs() then
            MainUI.ChangeKillRank(_body.data)
        end
    elseif "yz@push@killRank" == _cmd then
        if WGroupMgr.IsInEpt() then
            MainUI.ChangeKillRank(_body.data)
        end
    elseif "ovo@push@killRank" == _cmd then
        if WGroupMgr.IsInCFT() then
            MainUI.ChangeKillRank(_body.data)
        end
    elseif "push@playerDuplicationChange" == _cmd then
        ValueModify.ModifyValue(ValueModify.type.free_jiebing, _body.data.freeDuplicationTimes)
        ValueModify.ModifyValue(ValueModify.type.use_jiebing_timers, _body.data.usedTimes)
        ValueModify.ModifyValue(ValueModify.type.max_jiebing_timers, _body.data.maxTimes)
    elseif "push@keepAttackEnd"  == _cmd then
        MainUI.RemoveWorldEvents(WEvtMgr.TP.LXGC)
        local datas = {}
        datas.title = string.format(wolf.TranslateMgr:GetInstance():GetText("world_event_end"),wolf.TranslateMgr:GetInstance():GetText("world_event_attack_name"))
        datas.des = "world_event_end_des"
        datas.resluts = {title = "world_event_attack_result_title",num = _body.data.process,addStr = "world_event_attack_result_str"}
        datas.rating = _body.data.score
        datas.rewards = {{key = "honor",num = _body.data.honorSum}}
        WEvtMessageInfo.AddResultMessage(datas)
    elseif "push@officialFresh" == _cmd then
        -- tbd.
    elseif "push@cross" == _cmd then
        local item = MainUI.GetActivityItem(nil,"title_Kuafuguozhan")
        local data = _body.data
        if not item then
            MainUI.AddActivetyByName("title_Kuafuguozhan",function ( ... )
            KFGZEntranceMgr.ShowKFGZView()
        end,data)
        else
            MainUI.ShowCrossNationTask(item,data)
        end
    elseif "push@barrage" == _cmd then
        local data = _body.data
        CrossShot.RecvPushShotMsg(data)
    elseif "push@newNationBuff" == _cmd then
        local data = _body.data
        WBuffMgr.PushBuffChange(data)
    elseif "push@nationBuffEnd" == _cmd then
        local data = _body.data
        WBuffMgr.PushBuffRemove(data)
    elseif "push@bossStartCountdown" == _cmd then
        local data = _body.data
        WorldBossInfoMgr.BeginCD(data)
    elseif "push@bossStart" == _cmd then
        MainUI.RequestWorldBoss()
    elseif "push@bossDispatch" == _cmd then
        WorldBossInfoMgr.TipArmyWarnning()
    elseif "push@bossEnd" == _cmd then
        local data = _body.data
        WorldBossInfoMgr.ShowResults(data)
        MainUI.RequestWorldBoss()
    elseif "push@bossEliteDispatch" == _cmd then
        WorldBossInfoMgr.SpecailArmyTip()
    end
end

---------------------------------------------------------------
