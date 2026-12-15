local ProclamationView = class("ProclamationView",require("src.app.common.view.UIDialogNew"))

ProclamationView.Constant = 
{
    MaxRule = 20, --规则的条数
    RuleContentPageWidth = 980,
    RuleContentSize = 30,
}

--rule
function ProclamationView:ctor(contents,callBack)
	self.root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/proclamation.layout", true)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.root)
    self.super.ctor(self, DialogType.tishi)
    self.title = contents.title
    self.contents = {}
    if contents then
        self.contents[1] = contents.announcement
        self.contents[1] = Utils.GenerateHtmlStr({self.contents[1], "new_common", ProclamationView.Constant.RuleContentSize})
    end

    self.rule = wolf.UnitUIMgr:GetUINode(self.root, "Layout_proclamation/panel_proclamation")
    self.rule:Show()
    self.callBack = callBack
    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function ProclamationView:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    -- self:SetFootIcon(DialogSign.emperor)
    
    if # self.contents < 1 then
        self:RequestAnnoucement()
    else
        self:SetAnnoucementTitle()
        self:ShowContents()
    end
end

function ProclamationView:RequestAnnoucement( )
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.title = recv_data.data.title
            self:SetAnnoucementTitle()
            self.contents[1] = recv_data.data.announcement
            self.contents[1] = Utils.GenerateHtmlStr({self.contents[1], "new_common", ProclamationView.Constant.RuleContentSize})
            self:ShowContents()
        end
    end
    Network.Send_A("gmt@getGameAnnouncement", {}, Recv)

end

function ProclamationView:SetAnnoucementTitle( )
    self.title = self.title or "game_announcement"
    self:SetTitle(self.title)
end

function ProclamationView:Over()
    self.rule:Hide()
    local callBack = self.callBack
    self.super.Over(self)
    self:DelayRemove(callBack)
end

function ProclamationView:DelayRemove( callBack )
	local delay = wolf.DoDelayTime:Create(0.25)

    local callBack = wolf.DoCallFunc:Create(function ( )
    	wolf.UnitUIMgr:GetInstance():RemoveUI(self.root)
    	if callBack then
	    	callBack()
	    end
    end)

    local sequence = wolf.DoSequence:Create(delay, callBack)
    self.root:RunAction(sequence)
end

--rule
function ProclamationView:ShowContents()
    self.rule_page:ClearPage()
    for i = 1, #self.contents do
        local content = self.contents[i]
        -- local index = Utils.GenerateHtmlStr({i .. ".", "new_common", ProclamationView.Constant.RuleContentSize})
        local richText = UIHelper.CreateRichText(content, ProclamationView.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.center)
        self.rule_page:AddPage(richText)
    end
end



return ProclamationView
