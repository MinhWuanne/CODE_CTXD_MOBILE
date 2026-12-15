local TeamApplyListView = class("TeamApplyListView", require "src.app.common.view.UIDialogNew")

function TeamApplyListView:ctor(ui)
	self.ui = ui

	self.applyList = {}

	self.btn_clear = wolf.UnitUIMgr:GetUINode(self.ui, "btn_clear")
	self.box 	   = wolf.UnitUIMgr:GetUINode(self.ui, "box")

	UIbtn.MakeBtn(self.btn_clear, "team_join_info_17", function()
		self:ClearApplyList()
	end)
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
		self:SetBoxItem(event)
	end)
    
    self.super.ctor(self, DialogType.tishi)
end

function TeamApplyListView:Start()
    self:RequestList()
	--
    self.super.Start(self, self.ui, "team_join_info_14")
end

function TeamApplyListView:Over()
	self.ui:Hide()
    self.super.Over(self)
end

function TeamApplyListView:RequestList()
    local function Callback(list)
        self.applyList = list
        self.box:SetItemNum(#self.applyList)
        self.ui:Show()
    end
    TeamMgr.GetTeamApplyList(Callback)
end

function TeamApplyListView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.applyList[index]
    --
    local btn_refuse  = wolf.UnitUIMgr:GetUINode(ui, "btn_refuse")
    local btn_agree   = wolf.UnitUIMgr:GetUINode(ui, "btn_agree")
    local img_confirm = wolf.UnitUIMgr:GetUINode(ui, "img_confirm")
    local lbl_name 	  = wolf.UnitUIMgr:GetUINode(ui, "lbl_name")
    local lbl_fp 	  = wolf.UnitUIMgr:GetUINode(ui, "lbl_fp")
    --
    img_confirm:Hide()
    lbl_name:SetTextStr(data.playerName)
    lbl_fp:SetTextStr(Utils.NumberFormat(data.fightPower))
    --
    local function DealCallback(state)
        if "success" == state then
        	table.remove(self.applyList, index)
        	self.box:SetItemNum(#self.applyList)
            TeamMgr.teamInfoView:SetListRedVisible(#self.applyList~=0)
        elseif "fail" == state then
            self:RequestList()
        end
   	end
    local function RefuseApply()
    	TeamMgr.DealApply(data.uniqueId, 0, DealCallback)
    end
    UIbtn.MakeBtn(btn_refuse, "team_join_info_18", RefuseApply)
    local function AgreeApply()
    	TeamMgr.DealApply(data.uniqueId, 1, DealCallback)
    end
    UIbtn.MakeBtn(btn_agree, "team_join_info_19", AgreeApply)
end

function TeamApplyListView:ClearApplyList()
	local function Callback()
		self.applyList = {}
    	self.box:SetItemNum(#self.applyList)
        TeamMgr.teamInfoView:SetListRedVisible(false)
	end
	TeamMgr.ClearApplyList(Callback)
end

return TeamApplyListView