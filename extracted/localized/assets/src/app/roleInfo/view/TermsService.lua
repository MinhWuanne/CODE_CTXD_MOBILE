local TermsService = class("TermsService",require("src.app.common.view.UIDialogNew"))
--rule
function TermsService:ctor(callBack,title)
    self.root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/service.layout", true)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.root)
    self.super.ctor(self, DialogType.tishi, true)
    self.panel = wolf.UnitUIMgr:GetUINode(self.root, "Layout/panel_content")
    self.box = wolf.UnitUIMgr:GetUINode(self.root, "Layout/panel_content/box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowContents(event)
    end)
    self.callBack = callBack
    self.title = title or "role_info_service_title"
end

function TermsService:Start(isShowBtn,txt)
    self.super.Start(self, self.panel, false, true, nil, false, false)
    self:SetTitle(self.title)
    if isShowBtn then
        self:SetBtn("town_hall_info_9", function ( ... )
            if not txt or "service.txt" then
                self:SetAccecpt(true)
            else
                PageMgr.CloseView()
            end
        end )
    end

    self:LoadService(txt)
    self.box:SetItemNum(#self.contexts)
end


function TermsService:LoadService( txt )
    --
    txt = txt or "service.txt"
    local contexts = ""
    if ClientLocalData.UserInfo.language ~= nil and ClientLocalData.UserInfo.language == "2" then
        contexts = cc.FileUtils:getInstance():getStringFromFile("Data/Font/HK/"..txt)
    else
        contexts = cc.FileUtils:getInstance():getStringFromFile("Data/Font/CN/"..txt)
    end
    if not contexts or contexts:len() < 2 then
        contexts = "Không thể tải nội dung điều khoản!"
    end
    contexts = string.gsub(contexts, "\r\n", "\n")
    contexts = string.gsub(contexts, "\r", "\n")

    -- Wrap long lines cleanly and split into readable pages (~13 lines/page)
    local allLines = {}
    local maxCols = 68
    local function utf8Len(s)
        local n = 0
        local i = 1
        local len = #s
        while i <= len do
            local c = string.byte(s, i)
            if c >= 240 then i = i + 4
            elseif c >= 224 then i = i + 3
            elseif c >= 192 then i = i + 2
            else i = i + 1 end
            n = n + 1
        end
        return n
    end

    for rawLine in string.gmatch(contexts .. "\n", "(.-)\n") do
        if utf8Len(rawLine) <= maxCols then
            allLines[#allLines + 1] = rawLine
        else
            local cur = ""
            for word in string.gmatch(rawLine, "%S+") do
                if cur == "" then
                    cur = word
                elseif utf8Len(cur) + 1 + utf8Len(word) <= maxCols then
                    cur = cur .. " " .. word
                else
                    allLines[#allLines + 1] = cur
                    cur = word
                end
            end
            if cur ~= "" then
                allLines[#allLines + 1] = cur
            end
        end
    end

    local pages = {}
    local linesPerPage = 13
    local buf = {}
    for idx = 1, #allLines do
        buf[#buf + 1] = allLines[idx]
        if #buf >= linesPerPage then
            pages[#pages + 1] = table.concat(buf, "\n")
            buf = {}
        end
    end
    if #buf > 0 then
        pages[#pages + 1] = table.concat(buf, "\n")
    end
    if #pages == 0 then
        pages[1] = "Không thể tải nội dung điều khoản!"
    end
    self.contexts = pages
end

function TermsService:SetAccecpt( accecpt )
    self.accecpt = accecpt
    RoleLocalData.SetValueForKey("isAccecpt",self.accecpt)
    PageMgr.CloseView()
    -- 埋点
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.TermsServiceOk)
end

function TermsService:Over()
    self.super.Over(self)
end

function TermsService:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.root)
    if self.callBack then
        self.callBack(self.accecpt)
    end
end

--rule
function TermsService:ShowContents( evt )
    local item = evt:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    local label = wolf.UnitUIMgr:GetUINode(ui, "label_text")
    label:SetTextStr(self.contexts[idx + 1])
end



return TermsService
