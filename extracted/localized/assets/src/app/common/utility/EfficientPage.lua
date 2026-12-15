local EfficientPage = class("EfficientPage")

function EfficientPage:ctor(page, itemNum, createItemFunc, destroyItemFunc, getItemHeightFunc)
    self.page = page
    self.page:NotReleasePage()
    self:AddPageListeners_()

    self.createItemFunc = createItemFunc
    self.destroyItemFunc = destroyItemFunc
    self.getItemHeightFunc = getItemHeightFunc

    self.itemsShowing = {}

    self.itemNum = 0
    self.initing = false
    self:SetInitItemNum(itemNum)
end

function EfficientPage:Dispose()
    self.itemsShowing = nil

    self:RemovePageListeners_()
    self.page = nil

    self.createItemFunc = nil
    self.destroyItemFunc = nil
    self.getItemHeightFunc = nil

    self.itemNum = nil
    self.initing = false
end

function EfficientPage:SetInitItemNum(itemNum)
    if self.itemNum > 0 then
        self:Clear()
    end

    self.itemNum = itemNum

    if self.itemNum > 0 then
        self.initing = true
        
        local itemHeight
        for i = 1, itemNum do
            itemHeight = self.getItemHeightFunc(i)
            self.page:AddPage(itemHeight)
        end

        self.page:SetCurScroll(self.page:GetScrollLength(), true)

--        local idx = itemNum
--        while idx > 0 do
--            if not table.indexof(self.itemsShowing) then break end

--            self.page:SetPage(idx - 1, self.createItemFunc(idx))
--            self.page:SetCurScroll(self.page:GetScrollLength(), true)

--            idx = idx - 1
--        end

        for _, idx in pairs(self.itemsShowing) do
            self.page:SetPage(idx - 1, self.createItemFunc(idx))
        end

        self.initing = false
    end
end

function EfficientPage:Push(forceToTail)
    self.itemNum = self.itemNum + 1
    
    local itemHeight = self.getItemHeightFunc(self.itemNum)

    if forceToTail or self.page:GetScrollLength() - self.page:GetCurScroll() <= itemHeight then
        self.page:AddPage(itemHeight)
        self.page:SetCurScroll(self.page:GetScrollLength(), true)

        return true
    
    else
        self.page:AddPage(itemHeight)

        return false
    end
end

function EfficientPage:Clear()
    self.itemNum = 0
    
    self.page:ClearPage()

    for _, idx in pairs(self.itemsShowing) do
        self.destroyItemFunc(idx)
    end
    self.itemsShowing = {}
end

function EfficientPage:OnItemShow_(idx)
    if false ~= table.indexof(self.itemsShowing, idx) then return end

    table.insert(self.itemsShowing, idx)

    if not self.initing then
    --    self:RemovePageListeners_()
        self.page:SetPage(idx - 1, self.createItemFunc(idx))
    --    self:AddPageListeners_()
    end
end

function EfficientPage:OnItemHide_(idx)
    local pos = table.indexof(self.itemsShowing, idx)
    if false == pos then return end

    table.remove(self.itemsShowing, pos)

    if not self.initing then
        self.page:SetPage(idx - 1)
        self.destroyItemFunc(idx)
    end
end

function EfficientPage:AddPageListeners_()
    self.page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show, function(event)
        self:OnItemShow_(event:GetData_int() + 1)
    end)
    self.page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Hide, function(event)
        self:OnItemHide_(event:GetData_int() + 1)
    end)
end

function EfficientPage:RemovePageListeners_()
    self.page:RemoveEventLua(Evt.Evt_Core_UI_Box_Page_Show)
    self.page:RemoveEventLua(Evt.Evt_Core_UI_Box_Page_Hide)
end

return EfficientPage