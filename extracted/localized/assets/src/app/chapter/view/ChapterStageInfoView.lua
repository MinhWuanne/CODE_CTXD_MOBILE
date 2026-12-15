local ChapterStageInfoView = class("ChapterStageInfoView")

function ChapterStageInfoView:ctor()
	self.ui_root  = ChapterMgr.stage_root
    -- self.ui_pic   = ChapterMgr.stage_pic

	self.chapter_type = ChapterMgr.Constant.ChapterType_Zhuxian
	self.section = ChapterMgr.Constant.Section_Default
	self.level = ChapterMgr.Constant.Level_Default
    self.pittura_plist = nil

    self.levelInfoID = nil

	self.stage_info 	= wolf.UnitUIMgr:GetUINode(self.ui_root, "frame/satge_info")
	self.hero_pic   	= wolf.UnitUIMgr:GetUINode(self.ui_root, "hero")
	self.img_obtain     = wolf.UnitUIMgr:GetUINode(self.stage_info, "img_obtain")
    self.btn_challenge  = wolf.UnitUIMgr:GetUINode(self.stage_info, "btn_challenge")
	self.lbl_unlock     = wolf.UnitUIMgr:GetUINode(self.stage_info, "lbl_unlock")
	self.rewards	    = wolf.UnitUIMgr:GetUINode(self.stage_info, "rewards")
	self.target 	    = wolf.UnitUIMgr:GetUINode(self.stage_info, "target")

    self.bg_pic         = wolf.UnitUIMgr:GetUINode(self.ui_root, "pic")    

	local function OnChallenge()
        PageMgr.CloseView()
        ChapterMgr.FightLevel(self.chapter_type, self.section, self.level, self.level_name)
	end
    self.btn_challenge:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OnChallenge)
end

function ChapterStageInfoView:Start(chapter_type, section, level)
	self.chapter_type = chapter_type
	self.section = section
	self.level = level

    local function Callback(level_data)
        if not level_data then            
            PageMgr.CloseView()
            return
        end
        self.map = level_data.terrian
        self.star = level_data.star
        self.level_name = level_data.name
        self.level_intro = level_data.intro
        self.unlock_tech = level_data.unlockTech
        self.pic = level_data.pic
        
        self.ui_root:Show()
        -- self.ui_pic:Show()
        self:RefreshUI()
        UITitle.SetTitle(ChapterStageInfoView, "chapter.layout", 0, self.level_name, nil, nil, TitleType.sp)
        GuideMgr.CheckShow()
    end
    self.levelInfoID = DoEvent.RequestEvent(Evt.Evt_Chapter_Level_Info, Callback, {type = self.chapter_type, section = self.section, level = self.level})
end

function ChapterStageInfoView:Over()
    self.ui_root:Hide()
    -- self.ui_pic:Hide()
    if self.pittura_plist then
        wolf.FrameMgr:GetInstance():RemoveFile(self.pittura_plist)
        self.pittura_plist = nil
    end
    UICreature.Release("ChapterStageInfoView")
    DoEvent.RemoveEvent(Evt.Evt_Chapter_Level_Info, self.levelInfoID)
end

function ChapterStageInfoView:RefreshUI()
    self.img_obtain:SetVisible(self.star >= 1)
    if self.unlock_tech then
	   self.lbl_unlock:SetTextStr(string.format(Utils.GetString("chapter_unlock_technology"), self.unlock_tech))
    end
    self.lbl_unlock:SetVisible(nil ~= self.unlock_tech)
	local champId = HeroConfig.GetHeroInfoByName(self.pic)
	-- UIPic.SetPic(self.hero_pic, PicType.hero, self.pic, HeroConfig.GetPos(champId), HeroConfig.GetFlipX(champId))
    UICreature.Set("ChapterStageInfoView", self.hero_pic, false, champId, nil, true, nil, true)
    for i = 0, 2 do
        local target = wolf.UnitUIMgr:GetUINode(self.target, "target" .. i)
        if i+1 <= self.star then
            wolf.UnitUIMgr:GetUINode(target, "txt"):SetTextTemplate("new_ts2")
            wolf.UnitUIMgr:GetUINode(target, "star"):SetUIState(true)
        else
            wolf.UnitUIMgr:GetUINode(target, "txt"):SetTextTemplate("new_common2")
            wolf.UnitUIMgr:GetUINode(target, "star"):SetUIState(false)
        end
    end
    local list = ChapterMgr.ChapterLevelCtrl:GetRewardList(self.chapter_type, self.section, self.level)
    local reward_cnt = #list > 3 and 3 or #list
    for i = 1, 3 do
    	local icon_reward = wolf.UnitUIMgr:GetUINode(self.rewards, "reward" .. i)
    	icon_reward:SetVisible(i <= reward_cnt)
    	if i <= reward_cnt then
        	UIicon.SetItem(icon_reward, UIicon.ChapterSaodangRewData(list[i]))
        end
    end
    local pittura = HeroConfig.GetHeroPittura(self.pic, true)
    if pittura and "" ~= pittura then
        self.bg_pic:SetImageFileInfo("Data/Art/UI_new/gut/gut.module")
        self.bg_pic:SetImageInfo(pittura)
        self.pittura_plist = "Data/Art/UI_new/"..pittura..".plist"
    end
end

return ChapterStageInfoView