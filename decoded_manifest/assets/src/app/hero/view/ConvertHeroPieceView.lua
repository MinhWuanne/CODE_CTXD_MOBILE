local ConvertHeroPieceView = class("ConvertHeroPieceView", require "src.app.common.view.UIDialogNew")

function ConvertHeroPieceView:ctor(ui)
    if nil == self.ui then
        self.ui = ui

        self.target_hero_vid = HeroMgr.HERO_VID_NONE
        self.need_num = 0
        self.has_num = 0
        self.callback = nil
    
        self.super.ctor(self, DialogType.tishi)
    end
end

function ConvertHeroPieceView:Start(target_hero_vid, need_num, has_num, callback)
    if nil == self.ui or (self.ui:IsVisible() and target_hero_vid == self.target_hero_vid) then return end

    self.target_hero_vid = target_hero_vid
    self.need_num = need_num
    self.has_num = has_num
    self.callback = callback

    local function ConvertX1()
        self:Convert_(1)
    end
    local function ConvertX10()
        self:Convert_(10)
    end
    self.super.Start(self, self.ui, "hero_piece_convert_tips")
    self.super.SetBtn(self, "solider_convert_piece_one", ConvertX1, "solider_convert_piece_ten", ConvertX10)

    self:UpdateUI_(false)

    self.ui:PlayShow()
end

function ConvertHeroPieceView:Over()
    if nil == self.ui or not self.ui:IsVisible() then return end

    self.ui:PlayHide()

    self.target_hero_vid = HeroMgr.HERO_VID_NONE
    self.need_num = 0
    self.has_num = 0
    self.callback = nil
    self.super.Over(self)
end

function ConvertHeroPieceView:UpdateUI_(animation)
    local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.target_hero_vid)
    if nil == hero_def then return end
    local generic_piece = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_content/Panel_generic_piece/common_item_120")
    local data = {}
    data.hasNum = HeroMgr.heroStarCtrl:GetHeroStarData(self.target_hero_vid).generic_piece_num
    UIicon.SetItem(generic_piece, UIicon.UniversalConvertPiece(data))

    local target_hero_piece_ui = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_content/Panel_target_piece/common_item_120")
    local data = hero_def
    data.hasNum = self.has_num
    UIicon.SetItem(target_hero_piece_ui, UIicon.SoliderAvatarPiece(data))

    local progress_bar = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_content/Image_progress_bg/ProgressBar")
    local progress_num = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_content/Image_progress_bg/label_num")
    progress_bar:SetMaxNum(self.need_num)
    progress_bar:SetCurNum(self.has_num, true)
    progress_bar:SetCurNum(self.has_num, not animation)
    progress_num:SetTextStr(self.has_num .. '/' .. self.need_num)
end

function ConvertHeroPieceView:Convert_(num)
    if tonumber(HeroMgr.heroStarCtrl:GetHeroStarData(self.target_hero_vid).generic_piece_num) == 0 then
        MessageInfo.ShowMsgError("solider_convert_piece_none")
    else
        HeroMgr.ConvertHeroPiece(self.target_hero_vid, num, function(hero_vid, num) self:OnConverted_(hero_vid, num) end)
    end
end

function ConvertHeroPieceView:OnConverted_(hero_vid, num)
    self.has_num = self.has_num + num
    if nil ~= self.callback then
        self.callback(hero_vid, self.has_num)
    end
    if nil == self.ui or not self.ui:IsVisible() then return end    
    self:UpdateUI_(true)
end

return ConvertHeroPieceView