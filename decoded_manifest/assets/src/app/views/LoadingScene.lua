local LoadingScene = class("LoadingScene", cc.load("mvc").ViewBase)

----------------------------------

local cur_scene  = ""
local next_scene = ""

local function PreLoadNum()
    if "WorldScene" == next_scene then
        return WorldMgr.PreLoadNum()
    elseif "CrossScene" == next_scene then
        return CrossMgr.PreLoadNum()
    elseif "EptScene" == next_scene then
        return EptMgr.PreLoadNum()
    elseif "CFTScene" == next_scene then
        return CFTMgr.PreLoadNum()
    elseif "BattleScene" == next_scene then
        return BattleMgr.PreLoadNum()
    elseif "CapitalScene" == next_scene then
        return CapitalMgr.PreLoadNum()
    elseif "WorldPveScene" == next_scene then
        return WorldPveMgr.PreLoadNum()
    elseif "QMXScene" == next_scene then
        return QMXMgr.PreLoadNum()
    else
        return ""
    end
end

local function PreLoad(first)
    if "WorldScene" == next_scene then
        return WorldMgr.PreLoad(first)
    elseif "CrossScene" == next_scene then
        return CrossMgr.PreLoad(first)
    elseif "EptScene" == next_scene then
        return EptMgr.PreLoad(first)
    elseif "CFTScene" == next_scene then
        return CFTMgr.PreLoad(first)
    elseif "BattleScene" == next_scene then
        return BattleMgr.PreLoad(first)
    elseif "CapitalScene" == next_scene then
        return CapitalMgr.PreLoad(first)
    elseif "WorldPveScene" == next_scene then
        return WorldPveMgr.PreLoad(first)
    elseif "QMXScene" == next_scene then
        return QMXMgr.PreLoad(first)
    else
        return ""
    end
end

local function PreLoadFree()
    if "WorldScene" == cur_scene then
        WorldMgr.PreLoadFree()
    elseif "CrossScene" == cur_scene then
        CrossMgr.PreLoadFree()
    elseif "EptScene" == cur_scene then
        EptMgr.PreLoadFree()
    elseif "CFTScene" == cur_scene then
        CFTMgr.PreLoadFree()
    elseif "BattleScene" == cur_scene then
        BattleMgr.PreLoadFree()
    elseif "CapitalScene" == cur_scene then
        CapitalMgr.PreLoadFree()
    elseif "WorldPveScene" == cur_scene then
        WorldPveMgr.PreLoadFree()
    elseif "QMXScene" == cur_scene then
        QMXMgr.PreLoadFree()
    else
        --
    end
end

----------------------------------
local loading_image_step  = 1
local loading_image_count = 1
if ProductLine.UseNation == "Vietnam" then
    loading_image_step  = 1
    loading_image_count = 7
end

--sceneName:下个场景@xp
--OnLastSceneExitCb  :上一个场景完全销毁(执行OnExit)
--OnNextSceneFinishCb:下一个场景完全加载(执行onEnterTransitionFinish)
function LoadingScene:setNextScene(sceneName, OnLastSceneExitCb, OnNextSceneFinishCb)
    self.nextScene           = sceneName
    self.OnLastSceneExitCb   = OnLastSceneExitCb
    self.OnNextSceneFinishCb = OnNextSceneFinishCb
    --
    cur_scene  = next_scene
    next_scene = sceneName
end

function LoadingScene:onCreate()
    self.nextScene = ""
    self.preload_over = 0
    self.ui = nil
    self.ui_bar = nil
    self.ui_act = nil
end

local bg_list = {
"gongdian",
"jitanshifa",
"liangjunduizhi",
"liezhenchubing",
"shiji",
"shuizhan",
"zhuangyuan"
}
local first_loading = true

function LoadingScene:onEnter()
    print("生命周期:LoadingScene:onEnter")
    --
    self:scheduleUpdate(handler(self, self.step))
    --
    local ui_tip = wolf.UnitUIMgr:GetUINode(wolf.Utility:LoadingLayerUI(), "Layout_bar/bar_tip")
    ui_tip:SetTextStr(Utils.GetLoadingTips())
    --
    local bg = wolf.UnitUIMgr:GetUINode(wolf.Utility:LoadingLayerUI(), "Layout_bg/bg_up/bg_up")
    if first_loading and not (ProductLine.useEfun == true and cc.PLATFORM_OS_ANDROID == TargetPlatform) then
        first_loading = false
        bg:SetImage("Data/Art/UI_new/login_bg_chientet.jpg")
    else
        bg:SetImage("Data/Art/UI_new/login_bg_chientet.jpg")
    end
    --
    if ProductLine.UseMainland == false then
        wolf.UnitUIMgr:GetUINode(wolf.Utility:LoadingLayerUI(), "Layout_info/root"):Show()
        if ProductLine.UseNation == "Vietnam" then
        --     local image_info = wolf.UnitUIMgr:GetUINode(wolf.Utility:LoadingLayerUI(), "Layout_info/root/image_info")
        --     image_info:SetImageInfo("hw_3q_" .. tostring(loading_image_step))

        --     loading_image_step = loading_image_step + 1
        --     if loading_image_step > loading_image_count then
        --         loading_image_step = 1
        --     end
        elseif ProductLine.UseNation == "Korea" then
            -- if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            --     local image_info = wolf.UnitUIMgr:GetUINode(wolf.Utility:LoadingLayerUI(), "Layout_info/root/image_info")
            --     image_info:SetImageInfo("sgz_hx_" .. tostring(loading_image_step))
            --     image_info:SetLocalPos(cc.p(640.0, 350.0))

            --     wolf.UnitUIMgr:GetUINode(wolf.Utility:LoadingLayerUI(), "Layout_info_bottom/root"):Show()
            --     local image_ny = wolf.UnitUIMgr:GetUINode(wolf.Utility:LoadingLayerUI(), "Layout_info_bottom/root/image_info")
            --     image_ny:SetImageInfo("sgz_ny_" .. tostring(loading_image_step))
            -- end

            -- loading_image_step = loading_image_step + 1
            -- if loading_image_step > loading_image_count then
            --     loading_image_step = 1
            -- end
        end
    end
end

function LoadingScene:onExit()
    print("生命周期:LoadingScene:onExit")
    --
    self:unscheduleUpdate()
    --
    if self.OnNextSceneFinishCb then
        self.OnNextSceneFinishCb()
    end 
end

function LoadingScene:onEnterTransitionFinish()
    print("生命周期:LoadingScene:onEnterTransitionFinish")
    --
    if self.OnLastSceneExitCb then
        self.OnLastSceneExitCb()
    end
end

----------------------------------

local count_limit = 7

function LoadingScene:step(delta)
    local count = wolf.Utility:LoadingLayerCount()
    if 1 == count then
        self.ui = wolf.Utility:LoadingLayerUI()
        self.ui_bar = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar")
        self.ui_act = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bar/bar_act/act")
        self.ui_act:SetLocalPos(cc.p(0, 0))
    elseif 2 == count then
        --
    elseif 3 == count then
        PreLoadFree()
    elseif 4 == count then
        --
    elseif 5 == count then
        MakeMoreMemory(true)
    elseif count < count_limit then
        --
    elseif count == count_limit then
        self.preload_over = 0
        --
        if "" ~= PreLoad(true) then
            self.ui_bar:SetMaxNum(PreLoadNum())
            self.ui_bar:SetCurNum(0, true)
        end
    elseif count > count_limit then
        if self.preload_over < 2 then
            if 1 == self.preload_over then
                self.preload_over = 2
                self:getApp():enterScene(self.nextScene, 'FLIPX', 0, cc.TRANSITION_ORIENTATION_RIGHT_OVER)
            else
                wolf.Utility:TraceTimeBegin(0)
                local preload = PreLoad(false)
                wolf.Utility:TraceTimeEnd("preload: " .. preload)
                if "" ~= preload then
                    if preload == PreLoadNum() then
                        self.preload_over = 1
                    end
                    self.ui_bar:SetCurNum(preload, true)
                else
                    self.preload_over = 1
                    self.ui_bar:SetCurNum(self.ui_bar:GetMaxNum(), true)
                end
                --
                self.ui_act:SetLocalPos(cc.p(
                    self.ui_bar:GetSize().x*self.ui_bar:GetPercentage(), 0))
            end
        end
    end
    --
    return self
end

return LoadingScene
