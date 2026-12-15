local BattleResultView = class("BattleResultView")
--战斗结果界面
function BattleResultView:ctor(ui)
    self.ui = ui

    self.fightResult = nil  -- 战报
    self.resultData = nil
    self.sectionInfo = nil -- 轮换战斗结算数据
    self.battleType = nil
    self.hasStar = false -- 是否有星级评定

    self.ARMY_LV_LIMIT = {1, 14, 36}

    self.OFFSETX = {  -- 不太战斗类型偏移量
        0,      -- 有星级
        57,     -- 无星级
    }

    self.HERO_OFFY = {
        cc.p(0, -45),
        cc.p(0, 0),
        cc.p(0, 45),
    }

    self.otherType = {   -- 标识结算结果额外动画
        BattleConstants.BattleType.EmperorCity,
        BattleConstants.BattleType.BoundlessDungeon,
        BattleConstants.BattleType.SuitsChapter,
        BattleConstants.BattleType.WorldDuel,
        BattleConstants.BattleType.ThreeKindomBattle,
        BattleConstants.BattleType.EmperorCityFastBattle,
        BattleConstants.BattleType.Arena,
        BattleConstants.BattleType.CrossArena,
    }

    self.layout        = wolf.UnitUIMgr:GetUINode(self.ui, "layout_result")
    self.ui_root       = wolf.UnitUIMgr:GetUINode(self.ui, "layout_result/root")
    self.panel_title   = wolf.UnitUIMgr:GetUINode(self.ui_root, "panel_title")
    self.panel_achive  = wolf.UnitUIMgr:GetUINode(self.ui_root, "panel_achive")
    self.panel_result  = wolf.UnitUIMgr:GetUINode(self.ui_root, "panel_result")
    self.panel_heros   = wolf.UnitUIMgr:GetUINode(self.ui_root, "panel_heros")
    self.lbl_close     = wolf.UnitUIMgr:GetUINode(self.ui_root, "lbl_close")
    self.panel_tech   = wolf.UnitUIMgr:GetUINode(self.ui_root, "panel_tech")

    self.panel_pt      = wolf.UnitUIMgr:GetUINode(self.panel_achive, "panel_pt")
    self.panel_star    = wolf.UnitUIMgr:GetUINode(self.panel_achive, "panel_star")
    self.lbl_eCity     = wolf.UnitUIMgr:GetUINode(self.panel_achive, "lbl_emperorCity")
    self.panel_wduel   = wolf.UnitUIMgr:GetUINode(self.panel_achive, "panel_wduel")
    self.panel_lsyj    = wolf.UnitUIMgr:GetUINode(self.panel_achive, "panel_lsyj")
    self.panel_arena   = wolf.UnitUIMgr:GetUINode(self.panel_achive, "panel_arena")
    --
    self.panel_reward  = wolf.UnitUIMgr:GetUINode(self.panel_result, "panel_reward")
    self.btn_power     = wolf.UnitUIMgr:GetUINode(self.panel_result, "power")
    self.lbl_result    = wolf.UnitUIMgr:GetUINode(self.panel_title, "panel_info/lbl_result")
    self.exp_bar       = wolf.UnitUIMgr:GetUINode(self.panel_title, "panel_info/bar_bg/exp_bar")
    self.lbl_num       = wolf.UnitUIMgr:GetUINode(self.panel_title, "panel_info/bar_bg/lbl_num")

    self.screen_close = wolf.UnitUIMgr:GetUINode(self.ui, "screen/btn")
    self.lbl_close:SetVisible(false)
    self.screen_close:SetVisible(false)

    self.ui_root:Hide()

    if HighWolfVer("1.0.12") then
        for i = 1, 3 do
            local clip = wolf.UnitUIMgr:GetUINode(self.panel_heros, string.format("bg%d/clip", i))
            clip:SetClipStrData("9,0,285,0,425,750,140,750")
        end
    end

    --失败
    self.btn_power:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.OpenMgr("PowerAccessMgr", Common.Pack(0, 0))    --点击我要变强
    end)
    
    local function Close()
        if DEBUG_MODE_CC == 3 then
            PageMgr.CloseMgr()
            return
        end
        if true == self.isWin then
            if GuideMgr.IsCheckJump() then return end
            local function Callback()
                BattleUIMgr.BackPressCallback(BattleUIMgr.BattleUIExitCode.Success, self.fightResult)
            end
            --开启升级页面状态
            local isShowUpgrade = UpgradeMgr.SetLevelUpState(true, Callback)
            if false == isShowUpgrade then
                Callback()
            end
            print(tostring(isShowUpgrade))
        else
            BattleUIMgr.BackPressCallback(BattleUIMgr.BattleUIExitCode.Failure, self.fightResult)
        end
    end
    self.screen_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Close)
end

function BattleResultView:Start(battle_type, fightResult)
    self.battleType = battle_type
    --
    self:FormatResultData(fightResult)

    -- self.panel_reward:SetVisible(self.isWin)
    -- self.btn_power:SetVisible(not self.isWin)
    if true == self.isWin then
        AudioMgr.PlayMusic(AudioMgr.MusicType.BattleWin, false)
    else
        AudioMgr.PlayMusic(AudioMgr.MusicType.BattleLose, false)
    end
    self:UpdateUI()
    self.ui_root:Show()
    --
    self:RunAction()
end

function BattleResultView:Over()
    self.ui_root:Hide()
    -- UIPic.ReleasePicMult()
    UICreature.Release("BattleResultView")
    --关闭升级页面状态
    UpgradeMgr.SetLevelUpState(false)
    --还原背景音乐
    AudioMgr.PlayMusic(AudioMgr.previous_music)
end

function BattleResultView:FormatResultData(fightResult)
    self.fightResult= fightResult
    self.star_num   = fightResult.star and tonumber(fightResult.star) or 0
    self.hasStar    = (fightResult.star and tonumber(fightResult.star) > 0) and true or false
    self.resultData = fightResult.result
    self.resource   = fightResult.resource or {}
    self.reward     = fightResult.reward or {}
    self.unlockTech = fightResult.unlockTech or ""
    --
    -- PlayerData.id = 31
    if BattleConstants.BattleType.Arena == self.battleType or
        BattleConstants.BattleType.CrossArena == self.battleType then
        if PlayerData.uniqueId == fightResult.attUniqueId then
            self.sectionInfo= fightResult.attSectionResult or {}
            self.generals = self.resultData.attacker.generals or {}
            self.curHp = self.resultData.attacker.curHp or 0
            self.maxHp = self.resultData.attacker.maxHp or 1
            self.isWin = self.resultData.isWin
            self.point = fightResult.attScore
            self.glory = fightResult.attGlory
            self.glory_ex = fightResult.attGloryExt
            self.own_win = self.fightResult.attWin
            self.vs_win = self.fightResult.defWin
            self.army_cnt = #self.generals
        elseif PlayerData.uniqueId == fightResult.defUniqueId then
            self.sectionInfo= fightResult.defSectionResult or {}
            self.generals = self.resultData.defender.generals or {}
            self.curHp = self.resultData.defender.curHp or 0
            self.maxHp = self.resultData.defender.maxHp or 1
            self.isWin = not self.resultData.isWin
            self.point = fightResult.defScore
            self.glory = fightResult.defGlory
            self.glory_ex = fightResult.defGloryExt
            self.own_win = self.fightResult.defWin
            self.vs_win = self.fightResult.attWin
            self.army_cnt = #self.generals
        end
    else
        --
        self.sectionInfo= fightResult.sectionResult or {}
        self.generals = self.resultData.attacker.generals or {}
        self.curHp = self.resultData.attacker.curHp or 0
        self.maxHp = self.resultData.attacker.maxHp or 1
        self.isWin = self.resultData.isWin
        self.army_cnt   = #self.generals
    end
end

function BattleResultView:UpdateUI()
    self:UpdateHeros()
    self:UpdateTitle()
    self:UpdateRewardsList()
    self:UpdateResultStar()
    self:UpdateTechOpened()
end
-- 
function BattleResultView:UpdateHeros()
    local function GetArmyResult(idx)
        if PlayerData.uniqueId == self.fightResult.defUniqueId then
            -- 守方result为2时胜利
            if self.sectionInfo[idx] and 2 == self.sectionInfo[idx].result then
                return true
            else
                return false
            end
        else
            -- 攻方result为1时胜利
            if self.sectionInfo[idx] and 1 == self.sectionInfo[idx].result then
                return true
            else
                return false
            end
        end
    end
    for i = 1, 3 do
        local bg = wolf.UnitUIMgr:GetUINode(self.panel_heros, "bg"..i)
        local lbl_nobody = wolf.UnitUIMgr:GetUINode(bg, "lbl_nobody")
        local panel_tuzhang = wolf.UnitUIMgr:GetUINode(bg, "panel_tuzhang")
        local hero       = wolf.UnitUIMgr:GetUINode(bg, "clip/hero")
        local img_herobg = wolf.UnitUIMgr:GetUINode(bg, "clip/hero_bg")
        local img_nobody = wolf.UnitUIMgr:GetUINode(bg, "clip/img_nobody")
        hero:SetVisible(i<=self.army_cnt)
        img_herobg:SetVisible(i<=self.army_cnt)
        img_nobody:SetVisible(i>self.army_cnt)
        panel_tuzhang:SetVisible(not self:_IsWheelFight())
        if i <= self.army_cnt then
            local heroDef = self.generals[i][1] -- 第一个为主将
            local champId = HeroConfig.GetHeroInfoByName(heroDef.pic)
            local pos = HeroConfig.GetPos(champId, HeroConfig.TARGET.HEROFATE)
            local file = "Data/Art/Creature/hero/" .. heroDef.pic .. ".CreaExport/" .. heroDef.pic .. "_character_data.creature_pack"
            -- local creatureExist = cc.FileUtils:getInstance():isFileExist(file)
            -- if not creatureExist then
            --     UIPic.CreatePicMult(hero, PicType.card, heroDef.pic, pos, HeroConfig.GetFlipX(champId, HeroConfig.TARGET.HEROFATE))
            -- else
                pos = cc.pAdd(pos, cc.p(0, 88))
                pos = cc.pAdd(pos, self.HERO_OFFY[i])

                local taget = HeroConfig.TARGET.Card
                if HeroConfig.IsExistTarget(champId, HeroConfig.TARGET.BattleResult) then
                    taget = HeroConfig.TARGET.BattleResult
                end
                UICreature.Set("BattleResultView", hero, false, champId, taget, true, pos, false)
            -- end
        end
        --
        if not self:_IsWheelFight() then
            local result = GetArmyResult(i)
            if self.sectionInfo[i] and result then
                hero:SetUIState(true)
                img_herobg:SetUIState(true)
                UIHelper.SetTuZhang(panel_tuzhang, "common_tuzhang_bg2", self:_GetResultText(i, true), "new_tuzhang2")
                lbl_nobody:SetVisible(false)
            else
                hero:SetUIState(false)
                img_herobg:SetUIState(false)
                lbl_nobody:SetVisible(i > self.army_cnt)
                if self.sectionInfo[i] and 0 == self.sectionInfo[i].result then
                    UIHelper.SetTuZhang(panel_tuzhang, "common_tuzhang_bg3", self:_GetResultText(i, false), "new_tuzhang3")
                    panel_tuzhang:SetVisible(true)
                    lbl_nobody:SetVisible(false)
                else
                    panel_tuzhang:SetVisible(false)
                    lbl_nobody:SetVisible(true)
                end
            end
        else
            lbl_nobody:SetVisible(false)
            if self.isWin then
                hero:SetUIState(true)
                img_herobg:SetUIState(true)
            else
                hero:SetUIState(false)
                img_herobg:SetUIState(false)
            end
        end
        if PlayerData.player_lv < self.ARMY_LV_LIMIT[i] then
            if not lbl_nobody:IsVisible() then -- 优先对方无人应战
                lbl_nobody:SetVisible(true)
                lbl_nobody:SetTextStr(string.format(Utils.GetString("battle_result_army_open_limit"), self.ARMY_LV_LIMIT[i]))
            end
        end
    end
end

function BattleResultView:UpdateTechOpened()
    self.panel_tech:SetVisible(""~=self.unlockTech)
    if "" ~= self.unlockTech then
        -- wolf.UnitUIMgr:GetUINode(self.panel_tech, "tech_name"):SetTextStr(self.unlockTech)
        -- local img_lock = wolf.UnitUIMgr:GetUINode(self.panel_tech, "lock")
        -- img_lock:SetVisible(not self.isWin)
        --
        local rich_tech = wolf.UnitUIMgr:GetUINode(self.panel_tech, "rich_tech")
        if self.isWin then
            rich_tech:SetTextStr(string.format(Utils.GetString("battle_result_achive_tech"), "common_suoding_suo", self.unlockTech))
        else
            rich_tech:SetTextStr(string.format(Utils.GetString("battle_result_achive_tech"), "common_suoding_suo", self.unlockTech))
        end
    end  
end

function BattleResultView:UpdateTitle()
    local percent = (self.curHp/self.maxHp < 0.01 and self.curHp ~= 0) and 0.01 or math.floor(self.curHp/self.maxHp*100)/100
    self.lbl_result:SetTextStr(self:_GetResultTxt())
    self.exp_bar:SetPercentage(percent, true)
    self.lbl_num:SetTextStr(percent*100 .. "%")
    self.lbl_num:SetVisible(false)
    if self.isWin then
        wolf.UnitUIMgr:GetUINode(self.panel_title, "result_bg"):SetImageInfo("jiesuan_shengli_bg")
    else
        wolf.UnitUIMgr:GetUINode(self.panel_title, "result_bg"):SetImageInfo("jiesuan_shibai_bg")
    end
end

function BattleResultView:UpdateRewardsList()
    local rewards = table.mergeArray(clone(self.resource), self.reward)
    local cnt = #rewards
    wolf.UnitUIMgr:GetUINode(self.ui_root, "img_line"):SetVisible(cnt > 0 or not self.isWin)
    if self.battleType == BattleConstants.BattleType.ThreeKindomBattle then
        self.panel_reward:SetVisible(false and cnt > 0)
        self.btn_power:SetVisible(false and cnt <= 0)
        for i = 1, 5 do
            local reward_item = wolf.UnitUIMgr:GetUINode(self.panel_reward, "reward" .. i)
            reward_item:SetVisible(i>=5)
            if i >= 5 then
                UIicon.SetItem(reward_item, UIicon.KindomBattle_Reward(rewards[1]))
            end
        end
    elseif self.battleType == BattleConstants.BattleType.Arena then
        self.panel_reward:SetVisible(false)
        self.btn_power:SetVisible(false)
    elseif self.battleType == BattleConstants.BattleType.CrossArena then
        self.panel_reward:SetVisible(false)
        self.btn_power:SetVisible(false)
    else
        self.panel_reward:SetVisible(false and cnt > 0 and self.isWin)
        if cnt > 0 then
            for i = 1, 4 do
                local reward_item = wolf.UnitUIMgr:GetUINode(self.panel_reward, "reward" .. i)
                reward_item:SetVisible(i<=cnt)
                if i <= cnt then
                    UIicon.SetItem(reward_item, UIicon.BattleResultRwdIcon(rewards[i]))
                end
            end
            wolf.UnitUIMgr:GetUINode(self.panel_reward, "reward5"):SetVisible(false)
        end
    end
end

function BattleResultView:UpdateResultStar()
    local img_line = wolf.UnitUIMgr:GetUINode(self.panel_achive, "img_line")
    local lbl_reach = wolf.UnitUIMgr:GetUINode(self.panel_achive, "lbl_reach")
    --
    lbl_reach:SetTextStr("battle_result_reach")
    self.lbl_eCity:SetVisible((self.battleType == BattleConstants.BattleType.EmperorCity) or (self.battleType == BattleConstants.BattleType.EmperorCityFastBattle))
    self.panel_pt:SetVisible(self.battleType == BattleConstants.BattleType.ThreeKindomBattle and self.isWin)
    self.panel_wduel:SetVisible(self.battleType == BattleConstants.BattleType.WorldDuel)
    self.panel_lsyj:SetVisible(self.battleType == BattleConstants.BattleType.BoundlessDungeon or self.battleType == BattleConstants.BattleType.SuitsChapter)
    self.panel_arena:SetVisible(self.battleType == BattleConstants.BattleType.Arena or self.battleType == BattleConstants.BattleType.CrossArena)
    if self.battleType == BattleConstants.BattleType.ThreeKindomBattle then
        self.panel_star:SetVisible(false)
        local posx = self.isWin and self.OFFSETX[1] or self.OFFSETX[2]
        self.panel_heros:SetLocalPos(cc.p(posx, 0))
        if self.isWin then
            local lbl_pt_total  = wolf.UnitUIMgr:GetUINode(self.panel_pt, "lbl_pt_total")
            local lbl_pt_own    = wolf.UnitUIMgr:GetUINode(self.panel_pt, "lbl_pt_own")
            local lbl_pt_nation = wolf.UnitUIMgr:GetUINode(self.panel_pt, "lbl_pt_nation")
            lbl_pt_total:SetTextStr(string.format(Utils.GetString("kindom_battle_dialogbox_info_25"), self.fightResult.allMyScore or 0))
            lbl_pt_own:SetTextStr(string.format(Utils.GetString("kindom_battle_dialogbox_info_23"), self.fightResult.personScoreAdd or 0))
            lbl_pt_nation:SetTextStr(string.format(Utils.GetString("kindom_battle_dialogbox_info_24"), self.fightResult.nationScoreAdd or 0))
        end
    elseif self.battleType == BattleConstants.BattleType.EmperorCity or self.battleType == BattleConstants.BattleType.EmperorCityFastBattle then
        self.panel_heros:SetLocalPos(cc.p(self.OFFSETX[1], 0))
        lbl_reach:SetTextStr("emperor_reward")
        --
        local pt = self.isWin and 2 or 1
        self.lbl_eCity:SetTextStr(string.format(Utils.GetString("battle_result_info_7"), pt))
    elseif self.battleType == BattleConstants.BattleType.WorldDuel then
        local lbl_tips = wolf.UnitUIMgr:GetUINode(self.panel_wduel, "lbl_tips")
        local lbl_kill = wolf.UnitUIMgr:GetUINode(self.panel_wduel, "lbl_kill")
        local killCnt = self.resultData.defender.maxHp - self.resultData.defender.curHp
        lbl_tips:SetTextStr("battle_result_tips_"..(self.isWin and 1 or 2))
        local function TransferNum(cnt)
            if cnt > 1000000 then
                return math.floor(cnt/10000) .. wolf.TranslateMgr:GetInstance():GetText("san_slg_unit_wan")
            else
                return math.floor(cnt)
            end
        end
        lbl_kill:SetTextStr(string.format(Utils.GetString("battle_result_kill_enemy_cnt"), TransferNum(killCnt)))
    elseif self.battleType == BattleConstants.BattleType.BoundlessDungeon or self.battleType == BattleConstants.BattleType.SuitsChapter then
        local lbl_condition = wolf.UnitUIMgr:GetUINode(self.panel_lsyj, "lbl_condition")
        local img_result    = wolf.UnitUIMgr:GetUINode(self.panel_lsyj, "panel_result/frame")
        local lbl_result    = wolf.UnitUIMgr:GetUINode(self.panel_lsyj, "panel_result/lbl_result")
        img_result:SetImageInfo(self.isWin and "common_tuzhang_bg1" or "common_tuzhang_bg2")
        lbl_result:SetTextStr(self.isWin and "battle_result_pass_stage" or "battle_result_lose_stage")
        lbl_result:SetTextTemplate(self.isWin and "new_tuzhang1" or "new_tuzhang2")
        lbl_condition:SetTextStr(self.fightResult.limitStr)
    elseif self.battleType == BattleConstants.BattleType.Arena or self.battleType == BattleConstants.BattleType.CrossArena then
        local lbl_glory = wolf.UnitUIMgr:GetUINode(self.panel_arena, "lbl_glory")
        local lbl_extra = wolf.UnitUIMgr:GetUINode(self.panel_arena, "lbl_extra")
        local lbl_score = wolf.UnitUIMgr:GetUINode(self.panel_arena, "lbl_score")
        local lbl_pt = wolf.UnitUIMgr:GetUINode(self.panel_arena, "lbl_pt")
        --
        lbl_score:SetTextStr(self.own_win..":"..self.vs_win)
        lbl_pt:SetTextStr(string.format(Utils.GetString("arena_fight_point_add_1"), self.point))
        lbl_glory:SetTextStr(string.format(Utils.GetString("arena_fight_glory_add_1"), self.glory))
        if self.battleType == BattleConstants.BattleType.Arena then
            lbl_extra:SetTextStr(string.format(Utils.GetString("arena_fight_glory_extra_add"), self.glory_ex))
        else
            lbl_extra:SetTextStr(string.format(Utils.GetString("arena_fight_honor_extra_add"), self.glory_ex))
        end
        lbl_extra:SetVisible(self.glory_ex~=0)
    else
        img_line:SetVisible(self.hasStar)
        lbl_reach:SetVisible(self.hasStar)
        self.panel_star:SetVisible(self.hasStar)
        local posx = self.hasStar and self.OFFSETX[1] or self.OFFSETX[2]
        self.panel_heros:SetLocalPos(cc.p(posx, 0))
        if self.hasStar then
            local star = self.star_num
            for i = 1, 3 do
                local img_star = wolf.UnitUIMgr:GetUINode(self.panel_star, string.format("%d/panel_star/Image_star", i))
                local desc     = wolf.UnitUIMgr:GetUINode(self.panel_star, string.format("%d/lbl_desc", i))
                if i <= star then
                    img_star:SetUIState(true)
                    desc:SetTextTemplate("new_ts2")
                else
                    img_star:SetUIState(false)
                    desc:SetTextTemplate("new_common2_24")
                end
            end
        end
    end
end

----------------------private----------------------

-- 是否车轮战（只有皇城战和副本战斗是兵分三路）
function BattleResultView:_IsWheelFight()
    if self.battleType == BattleConstants.BattleType.Replica or
        self.battleType == BattleConstants.BattleType.EmperorCity or
        self.battleType == BattleConstants.BattleType.EmperorCityFastBattle or
        self.battleType == BattleConstants.BattleType.Arena or
        self.battleType == BattleConstants.BattleType.CrossArena or
        self.battleType == BattleConstants.BattleType.BoundlessDungeonOther then
        return false
    else
        return true
    end
end

-- 大胜、小胜、惜败、惨败
function BattleResultView:_GetResultTxt()
    if not self:_IsWheelFight() then
        local win_cnt, lose_cnt = 0, 0
        for _, info in ipairs(self.sectionInfo) do
            if PlayerData.uniqueId == self.fightResult.defUniqueId then
                if info.result == 2 then
                    win_cnt = win_cnt + 1
                else
                    lose_cnt = lose_cnt + 1
                end
            else
                if info.result == 1 then
                    win_cnt = win_cnt + 1
                else
                    lose_cnt = lose_cnt + 1
                end
            end
        end
        if self.isWin then
            if lose_cnt > 0 then
                return "battle_result_2"
            else
                return "battle_result_1"
            end
        else
            if win_cnt > 0 then
                return "battle_result_3"
            else
                return "battle_result_4"
            end
        end
    else
        if self.isWin then
            return "battle_result_1"
        else
            return "battle_result_4"
        end
    end
end

function BattleResultView:_GetResultImage(road, isWin)
    if isWin then
        return "jiesuan_shengli_wenzi" .. road
    else
        return "jiesuan_shibai_wenzi" .. road
    end
end

function BattleResultView:_GetResultText(road, isWin)
    if isWin then
        return "battle_result_road_win_" .. road
    else
        return "battle_result_road_fail_" .. road
    end
end

----------------action--------------

function BattleResultView:RunAction()
    local function ShowHeros()
        if self.isWin then
            DoAction.RunAction(self.ui_root, DoActionConfig.BattleResultWin)
        else
            local function ShowPower()
                if self.battleType ~= BattleConstants.BattleType.ThreeKindomBattle and
                    self.battleType ~= BattleConstants.BattleType.Arena and
                    self.battleType ~= BattleConstants.BattleType.CrossArena then
                    self.btn_power:SetVisible(true)
                    self.lbl_close:SetVisible(true)
                    self.screen_close:SetVisible(true)
                end
            end
            DoAction.RunAction(self.ui_root, DoActionConfig.BattleResultLose, {}, {ShowPower})
        end
        wolf.UnitUIMgr:GetUINode(self.ui_root, "img_shine"):SetVisible(self.isWin)
    end
    local function TextBg()
        if self.isWin then
            wolf.UnitUIMgr:GetUINode(self.ui_root, "img_shine"):Show()
        end
    end
    local function ProgExp()
        wolf.UnitUIMgr:GetUINode(self.ui_root, "img_shine"):Hide()
        local function ProgEnd()
            self.lbl_num:SetVisible(true)
        end
        self.exp_bar:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, ProgEnd)
        local curHp = self.curHp or 0
        local maxHp = self.maxHp or 1
        self.exp_bar:SetMaxNum(maxHp)
        self.exp_bar:SetCurNum(0, true)
        self.exp_bar:SetCurNum(curHp, false)
    end
    local function PlayResult()
        if table.indexof(self.otherType, self.battleType) == false then
            if ""~=self.unlockTech then
                self:_RunTech()
            elseif self.hasStar then
                self:_RunStar()
            elseif self.isWin then
                local rewards = table.mergeArray(clone(self.resource), self.reward)
                local cnt = #rewards
                if cnt > 0 then
                    self:_RunReward(cnt)
                else
                    self.lbl_close:SetVisible(true)
                    self.screen_close:SetVisible(true)
                end
            else
                self.lbl_close:SetVisible(true)
                self.screen_close:SetVisible(true)
            end
        else
            local function ShowReward()
                local rewards = table.mergeArray(clone(self.resource), self.reward)
                if #rewards > 0 then
                    self:_RunReward(#rewards)
                else
                    self.lbl_close:SetVisible(true)
                    self.screen_close:SetVisible(true)
                end
            end
            local function Callback()
                if self.battleType == BattleConstants.BattleType.EmperorCity or
                    self.battleType == BattleConstants.BattleType.EmperorCityFastBattle then
                    DoAction.RunAction(self.lbl_eCity, DoActionConfig.BattleResultOther, {}, {ShowReward})
                elseif self.battleType == BattleConstants.BattleType.ThreeKindomBattle then
                    if self.isWin then
                        DoAction.RunAction(self.panel_pt, DoActionConfig.BattleResultOther, {}, {ShowReward})
                    else
                        ShowReward()
                    end
                elseif self.battleType == BattleConstants.BattleType.BoundlessDungeon or 
                    self.battleType == BattleConstants.BattleType.SuitsChapter then
                    DoAction.RunAction(self.panel_lsyj, DoActionConfig.BattleResultOther, {}, {ShowReward})
                elseif self.battleType == BattleConstants.BattleType.WorldDuel then
                    DoAction.RunAction(self.panel_wduel, DoActionConfig.BattleResultOther, {}, {ShowReward})
                elseif self.battleType == BattleConstants.BattleType.Arena then
                    DoAction.RunAction(self.panel_arena, DoActionConfig.BattleResultOther, {}, {ShowReward})
                elseif self.battleType == BattleConstants.BattleType.CrossArena then
                    DoAction.RunAction(self.panel_arena, DoActionConfig.BattleResultOther, {}, {ShowReward})
                end
            end
            if self.battleType == BattleConstants.BattleType.ThreeKindomBattle and not self.isWin then
                ShowReward()
            else
                DoAction.RunAction(self.panel_achive, DoActionConfig.BattleResultLblFg, {}, {Callback})
            end
        end
    end
    DoAction.RunAction(self.ui_root, DoActionConfig.BattleResult, {}, {ShowHeros, TextBg, ProgExp, PlayResult})
end

function BattleResultView:_RunTech()
    local function UnLock()
        -- local img_lock = wolf.UnitUIMgr:GetUINode(self.panel_tech, "lock")
        local rich_tech = wolf.UnitUIMgr:GetUINode(self.panel_tech, "rich_tech")
        local img_open = wolf.UnitUIMgr:GetUINode(self.panel_tech, "img_open")

        local function Callback()
            if self.hasStar then
                self:_RunStar()
            elseif self.isWin then
                local rewards = table.mergeArray(clone(self.resource), self.reward)
                local cnt = #rewards
                if cnt > 0 then
                    self:_RunReward(cnt)
                else
                    self.lbl_close:SetVisible(true)
                    self.screen_close:SetVisible(true)
                end
            else
                self.lbl_close:SetVisible(true)
                self.screen_close:SetVisible(true)
            end
        end
        if self.isWin then
            -- img_lock:SetImageInfo("common_suoding_dakai")
            rich_tech:SetTextStr(string.format(Utils.GetString("battle_result_achive_tech"), "common_suoding_dakai", self.unlockTech))
            local size = rich_tech:GetContentSize()
            img_open:SetLocalPos(cc.p(232-size.x+12, 14))
            UIHelper.RunImageDB(img_open, Callback)
        else
            Callback()
        end
    end
    DoAction.RunAction(self.panel_tech, DoActionConfig.BattleResultTech, {}, {UnLock})
end

function BattleResultView:_RunStar()
    local function Callback()
        local idx = 1
        self.panel_star:SetVisible(true)
        local function ShowStar()
            if idx <= self.star_num then
                local img_xing = wolf.UnitUIMgr:GetUINode(self.panel_star, string.format("%s/img_xing", idx))
                UIHelper.RunImageDB(img_xing)
                self.layout:PlayUser(UIAct.user_0)
            end
            --
            if idx >= 3 then
                if self.isWin then
                    local rewards = table.mergeArray(clone(self.resource), self.reward)
                    local cnt = #rewards
                    if cnt > 0 then
                        self:_RunReward(cnt)
                    else
                        self.lbl_close:SetVisible(true)
                        self.screen_close:SetVisible(true)
                    end
                end
            end
            idx = idx + 1
        end
        DoAction.RunAction(self.panel_star, DoActionConfig.BattleResultStar, {}, {ShowStar, ShowStar, ShowStar})
    end
    DoAction.RunAction(self.panel_achive, DoActionConfig.BattleResultLblFg, {}, {Callback})
end

function BattleResultView:_RunReward(cnt)
    local function ShowEffect()
        wolf.UnitUIMgr:GetUINode(self.ui_root, "img_line"):SetVisible(true)
        self.panel_reward:SetVisible(true)
        --
        local function Callback()
            self.lbl_close:SetVisible(true)
            self.screen_close:SetVisible(true)
        end
        if self.battleType ~= BattleConstants.BattleType.ThreeKindomBattle then
            for i = 1, cnt do
                wolf.UnitUIMgr:GetUINode(self.panel_reward, "reward"..i):SetVisible(true)
                local img_eff = wolf.UnitUIMgr:GetUINode(self.panel_reward, "img_effect"..i)
                UIHelper.RunImageAction(img_eff, Callback)
            end
        else
            wolf.UnitUIMgr:GetUINode(self.panel_reward, "reward5"):SetVisible(true)
            local img_eff = wolf.UnitUIMgr:GetUINode(self.panel_reward, "img_effect5")
            UIHelper.RunImageAction(img_eff, Callback)
        end
    end
    DoAction.RunAction(self.panel_reward, DoActionConfig.BattleResultReward, {}, {ShowEffect})
end

return BattleResultView 