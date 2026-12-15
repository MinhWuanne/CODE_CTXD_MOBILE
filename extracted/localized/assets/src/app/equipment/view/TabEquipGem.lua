local TabEquipGem = class("TabEquipGem")

function TabEquipGem:ctor(ui)
    self.ui = ui
    self.bagVid = nil
    self.equipDef = nil
    self.gemstones = {}
    self.gemholes = 0 -- 当前装备孔的数量
    --
    self.gemItemList = {}
    self.select_list = {-1}
    --
    self.fp_listener = nil
    self.gemListID = nil

    self.panel_gems = wolf.UnitUIMgr:GetUINode(self.ui, "panel_gems")
    --
    self.btn_switch  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_switch")
    self.btn_switch:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()        
        PageMgr.OpenMgr("GemMgr", Common.Pack(self.heroVid, self.bagVid, self.equipPos, 1))
    end)
    --
    self.ui:Hide()
end

function TabEquipGem:Start(heroVid, equipPos)
    self.heroVid = heroVid
    self.equipPos = equipPos

    self.equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.heroVid, self.equipPos)
    self.bagVid = self.equipDef.bagVid
    local function RefreshUI(gemList)
        if not gemList then
            print("--- server error ---")
        else
            --
            self.gemholes  = gemList.gemholes
            self.gemstones = gemList.gemstones
            self:UpdateUI()
            self.ui:Show()
        end
    end
    self.gemListID = DoEvent.RequestEvent(Evt.Evt_Equip_Gem_List, RefreshUI, self.bagVid)
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:DoFpTips()
        end)
    end
end

function TabEquipGem:Over()
    self.select_list = {[1]=-1}
    self.ui:Hide()
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_Equip_Gem_List, self.gemListID)
end

function TabEquipGem:UpdateUI()
    for i = 1, 6 do
        self:UpdateGem(i)
    end
end

function TabEquipGem:UpdateGem(pos)
    local icon_gem = wolf.UnitUIMgr:GetUINode(self.panel_gems, tostring(pos))
    --
    local status = EquipmentMgr.gemListCtrl:GetGemholeState(self.bagVid, pos)
    local function PlusFunc()
        self:ShowGemSelectView(pos)
    end
    local function ClickFunc()
        if not EquipmentMgr.eqiupView:IsGemLocked() then
            PageMgr.OpenMgr("GemMgr", Common.Pack(self.heroVid, self.bagVid, self.equipPos, pos))
        else
            MessageInfo.ShowMsgError("gem_info_1")
        end
    end
    if not self.gemItemList[pos] then
        self.gemItemList[pos] = require("src.app.gem.view.GemItem").new(icon_gem)
    end
    local info = EquipmentMgr.gemListCtrl:GetGemDefByPos(self.bagVid, pos)
    self.gemItemList[pos]:Start(info, pos, status, PlusFunc, ClickFunc)
end

-- 宝石选择弹窗
function TabEquipGem:ShowGemSelectView(pos)
    local function Callback(gemTypeList, gemList)
        local function ConfirmFunc(selectList)
            self.select_list = selectList
            if -1 ~= self.select_list[1] then
                --
                self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
                local info = self:GetSelectGemInfo(gemList, self.select_list[1])
                GemMgr.DressStone(self.heroVid, self.bagVid, self.select_list[1], pos, function()
                    --
                    local tmp = info.itemInfo
                    tmp.lv = info.lv
                    tmp.gemstoneId = info.stoneId
                    tmp.pos = pos
                    EquipmentMgr.gemListCtrl:LoadGem(self.bagVid, tmp)
                    EquipmentMgr.eqiupView:UpdateHeroAttr()
                    --
                    self.select_list = {[1]=-1}
                    self:UpdateGem(pos)
                    PageMgr.CloseView()
                end)
            else
                PageMgr.CloseView()
            end
        end
        --
        PageMgr.OpenView("src.app.gem.view.GemSelectView", Common.Pack(gemTypeList, gemList, 1, self.select_list, 1, nil, ConfirmFunc))
    end
    --
    GemMgr.GemCanLoadStones(Callback)
end

function TabEquipGem:GetSelectGemInfo(gemList, bagVid)
    for _, _tInfo in pairs(gemList) do
        for _, info in ipairs(_tInfo) do
            if info.itemInfo.bagVid == bagVid then
                return info
            end
        end
    end
end

-- 战力提升飘字
function TabEquipGem:DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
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

return TabEquipGem