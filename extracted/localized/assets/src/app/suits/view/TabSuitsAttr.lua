local TabSuitsAttr = class("TabSuitsAttr")

function TabSuitsAttr:ctor(ui)
    self.ui = ui
    --
    self.heroVid = HeroMgr.heroVid_NONE
    self.decoPos = -1
    self.decoInfoID = nil
    self.fp_listener = nil
    self.select_list = {[1]=-1}
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    --
    self.rich_title = wolf.UnitUIMgr:GetUINode(self.ui, "rich_title")
    self.decoAttr = wolf.UnitUIMgr:GetUINode(self.ui, "attr")
    self.suitsEff = wolf.UnitUIMgr:GetUINode(self.ui, "suits_eff")
    self.btn_switch = wolf.UnitUIMgr:GetUINode(self.ui, "btn_switch")
    self.btn_unload = wolf.UnitUIMgr:GetUINode(self.ui, "btn_unload")
    --
    UIbtn.MakeBtn(self.btn_unload, "suits_attr_info_4", function()
        self:UnLoadDecoration(self.decoPos)
    end)
    UIbtn.MakeBtn(self.btn_switch, "suits_attr_info_5", function()
        self:SwitchDecoration(self.decoPos)
    end)
    --
    self.ui:Hide()
end

function TabSuitsAttr:Start(heroVid, pos)
    self.heroVid = heroVid
    self.decoPos = pos
    --
    if 3 ~= SuitsMgr.decoListCtrl:GetDecoLoadStatus(self.heroVid, self.decoPos) then
        self:ResetView()
        self.ui:Show()
    else
        self.bagVid = SuitsMgr.decoListCtrl:GetDecoVid(self.heroVid, self.decoPos)
        self:RequestDecoInfo()
    end
    --
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:DoFpTips()
        end)
    end
end

function TabSuitsAttr:Over()
    self.ui:Hide()
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_Suits_Deco_Info, self.decoInfoID)
end

function TabSuitsAttr:RequestDecoInfo()
    local function RefreshUI(decoInfo)
        if not decoInfo then
            print("--- server error ---")
        else
            self.decoInfo = decoInfo
            --
            UIbtn.ActiveBtn(self.btn_unload)
            self:UpdateUI()
            self.ui:Show()
        end
    end
    self.decoInfoID = DoEvent.RequestEvent(Evt.Evt_Suits_Deco_Info, RefreshUI, {self.bagVid, self.heroVid, self.decoPos})
end

function TabSuitsAttr:UpdateUI()
    local str = string.format(Utils.GetString("suits_attr_info_2"), "new_"..Utils.GetQuality(self.decoInfo.quality).."2", self.decoInfo.name, self.decoInfo.upLv.currLv, self.decoInfo.upStar.currStar)
    self.rich_title:SetTextStr(str)
    self:UpdateDecoAttr()
    self:UpdateSuitsAttr()
end

function TabSuitsAttr:ResetView()
    self.rich_title:SetTextStr(Utils.GenerateHtmlStr({"--", "new_common2", 22}))
    wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_base"):SetTextStr("--")
    for i = 1, 6 do
        wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_addition"..i):SetTextStr("--")
    end
    -- for i = 1, 2 do
    --     wolf.UnitUIMgr:GetUINode(self.suitsEff, "lbl_eff"..i):SetTextStr("--")
    -- end
    wolf.UnitUIMgr:GetUINode(self.suitsEff, "rich_eff"):SetTextStr(Utils.GenerateHtmlStr({"--", "new_common2", 22}))
    UIbtn.ForbidBtn(self.btn_unload)
end
-- 饰品属性
function TabSuitsAttr:UpdateDecoAttr()
    local lbl_base = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_base")
    lbl_base:SetTextStr(self.decoInfo.mainAttrEx:GetNameString()..self.decoInfo.mainAttrEx:GetValueString()..Utils.GetString("suits_attr_info_8"))
    for i = 1, 6 do
        local attrDef = self.decoInfo.extraAttrEx[i]
        local lbl_attr = wolf.UnitUIMgr:GetUINode(self.decoAttr, "lbl_addition"..i)
        if attrDef then
            lbl_attr:SetTextStr(attrDef:GetNameString()..attrDef:GetValueString())
            if self.decoInfo.extraAttr.attrs[i].isActivated then
                lbl_attr:SetTextTemplate("new_tuzhang4")
            else
                lbl_attr:SetTextTemplate("new_tuzhang3")
            end
        else
            lbl_attr:SetTextStr("")
        end
    end
end
-- 套装效果
function TabSuitsAttr:UpdateSuitsAttr()
    local effList = self.decoInfo.setAdd.setNumAddList
    local str = ""
    for i = 1, 2 do
        local effInfo = effList[i]
        if effInfo then
            -- local template = ""
            -- if effInfo.num > self.decoInfo.setAdd.hasSetNum then
            --     template = "new_common2"
            -- else
            --     template = "new_zhanli2"
            -- end
            -- str = str .. string.format(Utils.GetString("suits_attr_info_7"), "new_common2", ((i==1) and "" or "\n")..effInfo.intro .. '')
            str = str ..  ((i==1) and "" or "\n") .. effInfo.intro
        end
    end
    local lbl_eff1 = wolf.UnitUIMgr:GetUINode(self.suitsEff, "lbl_eff1")
    lbl_eff1:SetTextStr(str)
end
-- 卸载饰品
function TabSuitsAttr:UnLoadDecoration(pos)
    SuitsMgr.UnLoadDeco(self.bagVid, self.heroVid, pos, function()
        self:ResetView()
        SuitsMgr.suitView:UpdateDeco(pos)
    end)
end
-- 更换饰品
function TabSuitsAttr:SwitchDecoration(pos)
    local function ConfirmFunc(selectList)
        self.select_list = selectList
        if -1 ~= self.select_list[1] then
            self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            local info = self:GetSelectDecoInfo(self.select_list[1])
            SuitsMgr.DressDeco(info, self.heroVid, pos, function(isAchive)
                self.bagVid = self.select_list[1]
                self.select_list = {[1]=-1}
                if isAchive then
                    SuitsMgr.suitView:RunSuitsEff()
                end
                SuitsMgr.suitView:UpdateDeco(pos)
                self:RequestDecoInfo()
                PageMgr.CloseView()
            end)
        else
            PageMgr.CloseView()
        end
    end
    SuitsMgr.GetCanLoadDeco(pos, function(decoTypeList, decoList)
        self.decoTypeList = decoTypeList
        self.decoDressList = decoList
        PageMgr.OpenView("src.app.suits.view.SuitDecoSelectView", Common.Pack(
            decoTypeList,
            decoList,
            1,
            self.select_list,
            1,
            "suits_deco_select_info_1",
            ConfirmFunc))
    end)
end

function TabSuitsAttr:GetSelectDecoInfo(vid)
    for _, _tInfo in pairs(self.decoDressList) do
        for _, info in ipairs(_tInfo) do
            if info.bagVid == vid then
                return info
            end
        end
    end
end

function TabSuitsAttr:DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
    print("----------------DoFpTips-------------------")
    print(self.pre_fp)
    print(cur_fp)
    print("----------------DoFpTips-------------------")
    if fp_add > 0 then
        local _t_tips = {
            title = "",
            sub_title = "",
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = true,
            attrs = {
                att = -1,
                def = -1,
                maxHp = -1,
            },
            TipsType = 2,
            callback = function()                
                self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            end
        }
        TipsMgr.AddTips(_t_tips)
        --
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    end
end

return TabSuitsAttr