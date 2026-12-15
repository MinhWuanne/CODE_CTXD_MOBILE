PaymentInfo = PaymentInfo or {}

function PaymentInfo.pack(args) 
	-- 商品名称   
    PaymentInfo.gameProductName       = "diamond"  
    -- 服务器id 
    PaymentInfo.gameServerId          = PlayerData.serverId
    -- 角色id
    PaymentInfo.gameRoleId            = PlayerData.id
    -- 角色名字
    PaymentInfo.gameRoleName          = PlayerData.name
    -- 订单id
    PaymentInfo.gameOrderId           = os.date("%Y-%m-%d_%H:%M:%S")
    -- 商品价格
    PaymentInfo.gameProductAmount     = args.cost
    -- 商品数量
    PaymentInfo.gameProductCount      = 1 
    -- 商品id
    PaymentInfo.gameProductId         = args.pid
    -- 货币汇率
    PaymentInfo.gameCurrencyRate      = "RMB" 
    -- 额外信息
	PaymentInfo.gameExt1              = PlayerData.uniqueId
	-- 额外信息
	PaymentInfo.gameExt2              = "" 
	-- 服务器id 
    PaymentInfo.easySession           = PlayerData.sessionKey
    -- 支付通知
    PaymentInfo.gamepayurl            = PlayerData.ymnPayNotifyUrl

    return PaymentInfo
end

