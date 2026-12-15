RedPointModel = class("RedPointModel")

function RedPointModel:ctor(key,data)
	self.type     = key                 --模板类型
	self.last     = data.last    	   	--上个类型
	self.next     = data.next or {}		--下个类型
	self.cell 	  = data.cell			--树种层级
	self.base     = data.base           --是否叶点
	self.from     = data.from           --从属模块
	self.dpid     = data.dpid or {}     --id组成
	self.args     = {}                  --计算参数
	self.lyot     = data.lyot or RedPointLoc.RTop --位置
	self.opos     = data.opos or cc.p(0,0)		  --偏移
	
    self.state    = false
	self.isshow   = false 
	self.view     = nil
	self.parent   = nil
    
	self:UpdateData(data)
end

function RedPointModel:SetState(state)
	self.state = (state == "RED")
end

function RedPointModel:UpdateData(data)
    self:SetState(data.value)
    --
	if table.Container(self.dpid,RedPointKey.heroVid) then
		self.args.heroVid      = data.heroVid or nil
	end
	if table.Container(self.dpid,RedPointKey.bagId) then
		self.args.bagId        = data.bagId   or nil
	end
	if table.Container(self.dpid,RedPointKey.chariotVid) then
		self.args.chariotVid   = data.chariotVid or nil
	end
end

function RedPointModel:UpdateState(base)
	if #self.dpid == 1 and self.dpid[1] == RedPointKey.heroVid then 
		if base.args.heroVid == self.args.heroVid then
			self.state = base.state
		end
	elseif #self.dpid == 1 and self.dpid[1] == RedPointKey.chariotVid then 
		if base.args.chariotVid == self.args.chariotVid then
			self.state = base.state
		end
	elseif #self.dpid == 2 and self.dpid[1] == RedPointKey.heroVid and self.dpid[2] == RedPointKey.bagId then
		if base.args.heroVid == self.args.heroVid and base.args.bagId == self.args.bagId then
			self.state = base.state
		end
	else
		self.state = base.state
	end
end

function RedPointModel:Show()
	if self.view then
		self:Return()
	end

	if self.parent then
		self.view = RedPointPool.BorrowRP() 
		self.view:SetParent(self.parent)
        self.view:SetName(self:GetModelId())

		local rect = self.parent:GetRect()

		if self.type == RedPointType.YingXiongLieBiao then
			if PageMgr.GetCurPageName() ~= "HeroCardMgr" then
				self.lyot = RedPointLoc.LTop
			else
				self.lyot = RedPointLoc.RTop
			end
		end

		if self.type == RedPointType.JingYingFuBen then
			self.view:SetLocalPos(cc.p(rect.w-15,rect.h-15))
		else
			local ofs = 15
			local coe = (self.lyot == RedPointLoc.RTop) and rect.w-ofs or ofs
			local pos = cc.pAdd(cc.p(coe,rect.h-ofs),self.opos)
			self.view:SetLocalPos(pos)
		end
	end
end

function RedPointModel:SetVisible(state)
	if self.view then
		self.view:SetVisible(state)
	end
end

function RedPointModel:SetParent(parent)
	self.parent = parent
end

function RedPointModel:Return()
	if self.view then
		RedPointPool.ReturnRP(self.view)
		self.view = nil
	end
end

function RedPointModel:GetModelId()
	local cnt = table.GetN(self.dpid)
	if cnt == 0 then
		return RedPointMgr.DEFAULT_ID
	else
        local heroVid      = nil
        local bagId        = nil
        local chariotVid   = nil
        
		if table.Container(self.dpid,RedPointKey.heroVid) then
			heroVid = self.args.heroVid
		end
		if table.Container(self.dpid,RedPointKey.bagId) then
            assert(heroVid)
            if self.args.bagId then
			    bagId = self.args.bagId
            end
		end
		if table.Container(self.dpid,RedPointKey.chariotVid) then
            if self.args.chariotVid then
			    chariotVid = self.args.chariotVid
            end
		end
        local id = RedPointMgr.CalcID(heroVid, bagId, chariotVid)
		return id
	end
end
