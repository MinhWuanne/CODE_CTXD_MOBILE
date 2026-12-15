local SelExpTreasureView = class("SelExpTreasureView", require "src.app.common.view.UIDialogNew")

function SelExpTreasureView:ctor(ui)
    self.ui = ui
    
    self.curSelectBtnPos = -1
    self.selectStrengthItem = {}
    self.materials_list = {}

    -- self.btn_ok 	= wolf.UnitUIMgr:GetUINode(self.ui, "btn_ok")
    self.sel_num_bg	= wolf.UnitUIMgr:GetUINode(self.ui, "select_nums")
    self.sel_num 	= wolf.UnitUIMgr:GetUINode(self.ui, "select_nums/num")
    self.box_items  = wolf.UnitUIMgr:GetUINode(self.ui, "box_items")
    
    self.super.ctor(self, DialogType.tishi)

    -- UIbtn.MakeBtn(self.btn_ok, "san_slg_common_ok", SelectOK)
    self.box_items:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetEquipSelectBox(event) end)

    self.had_selected_treasure_exp = 0
end

function SelExpTreasureView:Start(sel_index, callback, total_exp)
    self.curSelectBtnPos = sel_index
    self.callback		 = callback
    self.materials_list  = EquipmentMgr.materials_list
    self.total_exp       = total_exp --升级到最高级所需经验

    local function SelectOK()
        table.walk(self.selectStrengthItem, function(v, k)
        	NEquipmentData.StrengthBtnFlag[k] = {["select"]=v.select, ["index"]=v.index, ["bagVid"]=v.bagVid}
        end)
        if self.callback then
        	self.callback()
        end
        PageMgr.CloseView()
    end
    self.super.Start(self, self.ui, "equip_select_holy_item")
    self.super.SetBtn(self, nil, SelectOK)

    self:UpdateUI()
end

function SelExpTreasureView:Over()
    self.super.Over(self)
end

function SelExpTreasureView:UpdateUI()
    table.walk(NEquipmentData.StrengthBtnFlag, function(v, k)
    	self.selectStrengthItem[k] = {["select"]=v.select, ["index"]=v.index, ["bagVid"]=v.bagVid}

        if v.select then
            self.had_selected_treasure_exp = self.had_selected_treasure_exp + self.materials_list[v.index + 1].transExp
        end
    end)
    
    local count = 0
    for _, v in pairs(NEquipmentData.StrengthBtnFlag) do
        if v.select then
            count = count + 1
        end
    end
    self.sel_num_bg:SetVisible(0 ~= count)
    self.sel_num:SetTextStr(count)

    self.box_items:SetItemNum(#self.materials_list)
end

function SelExpTreasureView:SetEquipSelectBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex()

    local btn_select 	= wolf.UnitUIMgr:GetUINode(ui, "ui_btn_select")
    local img_yes 		= wolf.UnitUIMgr:GetUINode(ui, "img_yes")
    local hero_icon 	= wolf.UnitUIMgr:GetUINode(ui, "common_item_90")
    local rich_exp 		= wolf.UnitUIMgr:GetUINode(ui, "rich_exp")
    local equip_name 	= wolf.UnitUIMgr:GetUINode(ui, "name")
    local quality_bg 	= wolf.UnitUIMgr:GetUINode(ui, "qual_bg")    
    
    local material_def = self.materials_list[index + 1]
    if not material_def then
        MessageInfo.ShowMsgError("未获得装备列表")
        return
    end

    img_yes:Hide()
    for _, v in pairs(self.selectStrengthItem) do
        if v.index == index then
            img_yes:Show()
            break
        end
    end

    local function SelectTreasure()
        local also_select_num = 0
        local tmp_index = {}
        local tmp_select = {}
        for k, v in pairs(self.selectStrengthItem) do
            if v.select then
                also_select_num = also_select_num + 1
                tmp_index[k] = v.index
                tmp_select[v.index] = v.index
                tmp_select[v.bagVid] = v.bagVid
            end
        end
        local key = table.keyof(tmp_index, index)
        if key then
            self.selectStrengthItem[key].select = false
            self.selectStrengthItem[key].index = -1
            self.selectStrengthItem[key].bagVid = -1
            also_select_num = also_select_num - 1
            img_yes:Hide()
        else
            if also_select_num >= 4 then
                MessageInfo.ShowMsgError("equip_select_treasure_limit") 
            else

                local function checkIsBeyoundMaxLv(index)
                    if self.had_selected_treasure_exp >= self.total_exp and also_select_num > 0 then
                        MessageInfo.ShowMsgError("equip_select_treasure_beyound_max_lv")
                        return true
                    else
                        self.had_selected_treasure_exp = self.had_selected_treasure_exp + self.materials_list[index + 1].transExp
                    end
                    return false
                end  

                if not self.selectStrengthItem[self.curSelectBtnPos].select then
                    if not checkIsBeyoundMaxLv(index) then
                        self.selectStrengthItem[self.curSelectBtnPos].select = true
                        self.selectStrengthItem[self.curSelectBtnPos].index = index
                        self.selectStrengthItem[self.curSelectBtnPos].bagVid = material_def.bagVid
                        also_select_num = also_select_num + 1
                        img_yes:Show()
                    end
                else
                    for k, v in pairs(self.selectStrengthItem) do
                        if not v.select then

                            if checkIsBeyoundMaxLv(index) then
                                break
                            end
                            
                            v.select = true
                            v.index = index
                            v.bagVid = material_def.bagVid
                            also_select_num = also_select_num + 1
                            img_yes:Show()
                            break
                        end
                    end
                end
            end
        end
        self.sel_num_bg:SetVisible(0 ~= also_select_num)
        self.sel_num:SetTextStr(also_select_num)
    end
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectTreasure)
        
    UIicon.SetItem(hero_icon, UIicon.SoliderEquipData(material_def.current))
    --
    local html_str = Utils.GenerateHtmlStr({"equip_treasure_strength", "new_ts1", 24}, {"+" .. material_def.transExp, "new_common_24", 24})
    rich_exp:SetTextStr(html_str)
    local quality = material_def.current.quality and material_def.current.quality or 1
    equip_name:SetTextStr(material_def.current.name)
    Utils.UpdateFontColorByQuality(equip_name, quality, "new_")
    quality_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))
end

return SelExpTreasureView