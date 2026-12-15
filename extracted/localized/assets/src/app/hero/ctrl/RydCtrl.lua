local RydCtrl = class("RydCtrl")
RydCtrl.LIMITS = 4

function RydCtrl:ctor()
	self.rydpool = {}  -- 软引导缓存池
	self.rydlist = {}
end

function RydCtrl:Start()
	for i = 1, RydCtrl.LIMITS do
		table.insert(self.rydpool, WRydView.new())
	end
end

function RydCtrl:Over()
    for _, item in pairs(self.rydpool) do
        item:Free()
    end
end

--借出引导
function RydCtrl:BorrowRyd(parent, right)
    if #self.rydpool > 0 then
        local rydview = table.remove(self.rydpool)
        rydview:SetParent(parent, right)
        -- print("借出引导,剩余:"..#self.rydpool)
        return rydview
    end
end

--归还引导
function RydCtrl:ReturnRyd(rydview)
    if rydview then
        rydview:LeaveParent()
        table.insert(self.rydpool, rydview)
        -- print("归还引导,剩余:"..#self.rydpool)
    end
end
--------
function RydCtrl:ShowHandRyd(name, ui, msg)
	if GuideMgr.IsInGuide() == true then return end
	if self.rydlist[name] then return end
	self.rydlist[name] = self:BorrowRyd(ui)
	self.rydlist[name]:SetMsg(msg)
end

function RydCtrl:HideHandRyd(name)
	local rydview = self.rydlist[name]
	if rydview then
		self:ReturnRyd(rydview)
	end
	self.rydlist[name] = nil
end

return RydCtrl