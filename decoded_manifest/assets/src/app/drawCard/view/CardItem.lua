local CardItem = class("CardItem")

function CardItem:ctor(res, index, theta)
    local function ResSpriteFrame(name)
        for i=1,3 do
            local frame = wolf.FrameMgr:GetInstance():GetSpriteFrame("Data/Art/Frame/pic/miniCard"..i..".plist", name)
            if frame then
                return frame
            end
        end
        return nil
    end
    --
    self.node = cc.Sprite:createWithSpriteFrame(ResSpriteFrame(res))

    --默认图片
    if not self.node then
        print("CardItem:ctor error: " .. res)
        self.node = cc.Sprite:createWithSpriteFrame(ResSpriteFrame("xiaoqiao"))
    end

    self.node:setScale(0.7)
    self.node:setCascadeColorEnabled(true)
    self.node:setCascadeOpacityEnabled(true)
    self.node:setCameraMask(cc.CameraFlag.USER1)

    self.index = index
    self.theta = theta

    self.state = DrawCardConstants.CardRotateState.IN_GROUP

    self.delta_pos_from_camera = cc.vec3(0, 0, 0)

    self.fly_time = 0
    self.fly_time_total = 0
end


function CardItem:Dispose()

end

return CardItem
