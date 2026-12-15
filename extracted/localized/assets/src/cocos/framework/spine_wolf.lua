local function SafeCallOtherFunc( func,node,... )
    local parm = {...}
    parm[1] = node
    func(unpack(parm))
end


local Spine = class("Spine")

function Spine:ctor( skeletonDataFile,  atlasFile, scale )
    self.spine_wolf = display.newSpine( skeletonDataFile,  atlasFile, scale )
    self.spine_node = self.spine_wolf:GetAnimation()
    self:RegisterOtherFunc()
end

function Spine:RegisterOtherFunc( )

    local wolf_node = self.spine_wolf
    local spine_node = self.spine_node

    local metable = getmetatable(self)
    local newtable = {
        __index = function ( t,k )

            if metable.__index and metable.__index[k] then
                return metable.__index[k]
            elseif wolf_node[k] then
                if "function" == type(wolf_node[k]) then
                    local func = function ( ... )
                        SafeCallOtherFunc(wolf_node[k],wolf_node,...)
                    end
                    return func
                end
                return self.spine_wolf[k]
            elseif spine_node[k] then
                if "function" == type(spine_node[k]) then
                    local func = function ( ... )
                        SafeCallOtherFunc(spine_node[k],spine_node,...)
                    end
                    return func
                end

                return self.spine_node[k]
            end

        end,
        __newindex = metable.__newindex
    }
    setmetatable(self,newtable)
end

function Spine:SetParent( node )
    node:AddChild(self.spine_wolf)
end

-- function Spine:SetLocalPos( pos )
--     self.spine_wolf:SetLocalPos(pos)
-- end

-- function Spine:GetLocalPos( )
--     return self.spine_wolf:GetLocalPos()
-- end

-- function Spine:GetWorldPos( )
--     return self.spine_wolf:GetWorldPos()
-- end

-- function Spine:SetLocalScale( scale )
--     self.spine_wolf:SetLocalScale(scale)
-- end

-- function Spine:SetLocalAlpha( alpha )
--     self.spine_wolf:SetLocalAlpha(alpha)
-- end
return Spine