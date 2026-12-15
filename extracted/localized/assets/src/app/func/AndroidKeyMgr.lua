AndroidKeyMgr = AndroidKeyMgr or {}

AndroidKeyMgr.AndroidKeyCode =
{
    KEYCODE_HOME = 2,
    KEYCODE_BACK = 4,
}

function AndroidKeyMgr.Init()
    -- 注册监听回调
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(key)
            AndroidKeyMgr.OnKeyDown(tonumber(key), nil) 
        end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "setYmnKeyBackFunc", { func }, "(I)V")
        --
        AndroidKeyMgr.enable = true
    else
        AndroidKeyMgr.enable = false
    end
    AndroidKeyMgr.isPause = false
    --
    -- local ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/test.layout", true)
    -- local function Btn1_1()
    --     AndroidKeyMgr.OnKeyBack(nil)
    -- end
    -- local btn1_1 = wolf.UnitUIMgr:GetUINode(ui, "btn1/btn1")
    -- btn1_1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Btn1_1)
    -- wolf.UnitUIMgr:GetInstance():ShowUI(ui)
    -- wolf.UnitUIMgr:GetInstance():SetUILevel(ui, 5)
end

function AndroidKeyMgr.Free()
    AndroidKeyMgr.enable = false
end

function AndroidKeyMgr.AppPause()
    --
    AndroidKeyMgr.isPause = true
end

function AndroidKeyMgr.AppResume()
    --
    AndroidKeyMgr.isPause = false
end

function AndroidKeyMgr.OnKeyDown(key, event)
    if AndroidKeyMgr.enable == true and AndroidKeyMgr.isPause == false then
        if     AndroidKeyMgr.AndroidKeyCode.KEYCODE_HOME == key then
            AndroidKeyMgr.OnKeyHome(event)
        elseif AndroidKeyMgr.AndroidKeyCode.KEYCODE_BACK == key then
            AndroidKeyMgr.OnKeyBack(event)
        else
            -- do nothing.
        end
    end
end

-- Home键
function AndroidKeyMgr.OnKeyHome(event)
    -- do nothing.
end

-- Back键
function AndroidKeyMgr.OnKeyBack(event)
    if GuideMgr.inGuide == true then
        -- 引导中
        AndroidKeyMgr.OnExitGame(Utils.GetString("exit_game_when_guide"), 2000)
    elseif ShowMgr.GetIsOver() == false then
        -- 剧情中
        AndroidKeyMgr.OnExitGame(Utils.GetString("exit_game_when_juqing"), 2000)
    else
        if PageMgr.GetCurView() ~= nil then
            if "SixWaveJPLogin" == PageMgr.GetCurViewName() and ProductLine.UseJPSixWaves then
                SixWaveJPMgr.BackToUrl()
                return 
            end

            if UITitle.pagelist[PageMgr.GetCurMgr().name] ~= nil then
                -- 当前有UI Title
                if UITitle.pagelist[PageMgr.GetCurMgr().name].func == UITitle.back_func then
                    UITitle.CloseTitle()
                else
                    UITitle.back_func()
                end
            elseif UITitle.pagelist[PageMgr.GetCurView().name] ~= nil then
                -- 当前有UI Title
                if UITitle.pagelist[PageMgr.GetCurView().name].func == UITitle.back_func then
                    UITitle.CloseTitle()
                else
                    UITitle.back_func()
                end
            else
                -- 当前只有view
                if "ZipPackageView" == PageMgr.GetCurViewName() or "LoginView" == PageMgr.GetCurViewName() then
                    AndroidKeyMgr.OnExitGame(Utils.GetString("exit_game_when_downloading"), 2000)
                else
                    PageMgr.CloseView()
                end
            end
        elseif PageMgr.GetCurMgr() ~= nil and PageMgr.GetCurMgr():IsMainMgr() == false then
            if UITitle.pagelist[PageMgr.GetCurMgr().name] ~= nil then
                -- 当前有UI Title
                if UITitle.pagelist[PageMgr.GetCurMgr().name].func == UITitle.back_func then
                    UITitle.CloseTitle()
                else
                    UITitle.back_func()
                end
            else
                PageMgr.Back()
            end
        else
            if PCore.curScene ~= nil and PCore.curScene.mmgr ~= nil then
                -- 当前在MainMgr
                local mgr_name = PCore.curScene.mmgr.name
                if     mgr_name == "WorldMgr" 
                    or mgr_name == "CapitalMgr" 
                    or mgr_name == "LoginMgr" 
                    or mgr_name == "CountrySelectMgr" then
                    AndroidKeyMgr.OnExitGame(Utils.GetString("exit_game_when_normal"), 2000)
                elseif mgr_name == "CrossMgr" then
                    --
                    AndroidKeyMgr.OnExitGame(Utils.GetString("exit_game_when_normal"), 2000)
                elseif mgr_name == "BattleMgr" then
                    BattleMgr.OnBackKey()
                    -- AndroidKeyMgr.OnExitGame(Utils.GetString("exit_game_when_normal"), 2000)
                else
                    PageMgr.Back()
                end
            else
                AndroidKeyMgr.OnExitGame(Utils.GetString("exit_game_when_normal"), 2000)
            end
        end
    end
end

-- 退出游戏
function AndroidKeyMgr.OnExitGame(des_text, time)
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "exitGame", { des_text, time }, "(Ljava/lang/String;I)V")
    else
        MessageInfo.ShowMsgError(des_text) 
    end
end