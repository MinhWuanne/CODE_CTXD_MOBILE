local JPTermsServiceView = class("JPTermsServiceView",require("src.app.common.view.UIDialogNew"))
--rule
function JPTermsServiceView:ctor(callBack)
    self.root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/service.layout", true)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.root)
    self.super.ctor(self, DialogType.tishi)
    self.panel = wolf.UnitUIMgr:GetUINode(self.root, "Layout/panel_content")
    self.box = wolf.UnitUIMgr:GetUINode(self.root, "Layout/panel_content/box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowContents(event)
    end)
    self.callBack = callBack
end

function JPTermsServiceView:Start(isShowBtn)
    self.super.Start(self, self.panel, false, true, nil, false, false)
    self:SetTitle("sixwavejp_service_title")
    self:SetBtn("town_hall_info_9", function ( ... )
                self:SetAccecpt(true)
            end,"tech_addspeed_no",function ( ... )
                self:ShowConfirmView()
        end)
    self:LoadService()
    self.box:SetItemNum(#self.contexts)
end


function JPTermsServiceView:LoadService( )
    --
    local contexts = ""
    contexts = cc.FileUtils:getInstance():getStringFromFile("Data/Font/JP/service.txt")
    if not contexts or contexts:len() < 2 then
        contexts = "没有读取成功!"
    end
    --
    local StrUtils = require "src.app.roleInfo.view.StrUtils"
    self.contexts = StrUtils.utf8PageArr(contexts,cc.p(1000,520),22)
    -- print(self.contexts)
end

function JPTermsServiceView:SetAccecpt( accecpt )
    self.accecpt = accecpt
    RoleLocalData.SetValueForKey("isAccecpt",self.accecpt)
    PageMgr.CloseView()
    -- 埋点
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.TermsServiceOk)
    Utils.Delay(function ( ... )
            SixWaveJPMgr.ShowLoginView()
        end,0.2)
end

function JPTermsServiceView:Over()
    self.super.Over(self)
end

function JPTermsServiceView:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.root)
    if self.callBack then
        self.callBack(self.accecpt)
    end
end

--rule
function JPTermsServiceView:ShowContents( evt )
    local item = evt:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    local label = wolf.UnitUIMgr:GetUINode(ui, "label_text")
    label:SetTextStr(self.contexts[idx + 1])
end

function JPTermsServiceView:ShowConfirmView(  )

    local function Confirm( ... )
        os.exit(0)
    end

    local function Cancel( ... )
        PageMgr.CloseView()
        Utils.Delay(function ( ... )
            PageMgr.OpenView("src.app.hwsdk.sixwavesJP.service.JPTermsServiceView")
        end,0.5)
    end

    PageMgr.CloseView()
    Utils.Delay(function ( ... )
            local tip = Utils.GenerateHtmlStr({"sixwavejp_service_comfirm_tip", "new_common", 30})
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("sixwavejp_service_title", tip, nil--[[txt2]], "sixwavejp_service_comfirm_btn1", Cancel,"sixwavejp_service_comfirm_btn2",Confirm))
        end,0.5)

    
end

return JPTermsServiceView
