local TrackerAdjustConstant = TrackerAdjustConstant or {}

local ADEventToken = { 
	UpdateFileSize 			= "xos2mz",--A-2:确认更新数据
	HotUpdateComplete 		= "v820ol",--A-3：下载更新数据
	SdkInit 				= "eydxdn",--A-4：SDK初始化
	LoginGameSuccess 		= "752lie",-- A-5：登陆成功
	CountrySelectWhat 		= "tury3x",--B-1：国家选择
	FirstPay 				= "thiog7",--C-1：首次充值
	StrengthOnce			= "hp86uw",--I-1：强化一次
	StrengthMore			= "5d02yf",--I-2：强化多次
	BoundlessBattleBegin	= "svzbv1",--G-1：进入乱世英杰
	BoundlessBattleEnd		= "cnpp7w",--G-2：通关乱世英杰
	ArenaRegist				= "4sw62j",--G-3：擂台报名
	ClickShareComfirm 		= "pozgkd",--H-1：分享图片
	ShowOffTreasure 		= "8ufk61",--分享宝物
	UpdateFileSize  		= "0060_6w_patch_start",--热更开始
	HotUpdatePercent25  	= "0070_6w_patch_25%",--热更到25%
	HotUpdatePercent50  	= "0080_6w_patch_50%",--热更到50%
	HotUpdatePercent75  	= "0090_6w_patch_75%",--热更到75%
	HotUpdatePercent100 	= "0100_6w_patch_complete",--热更完成100%
	UnzipFilesStart         = "0110_6w_unzip_start",--解压开始
    UnzipFilesFinish        = "0120_6w_unzip_complete",--解压完成
	LoginButtonClick1st 	= "0130_6w_1st_login_init",--首次点击登陆
	LoginButtonClick		= "0150_6w_login_init",--点击登陆
	LoginProcess1st 		= "0140_6w_1st_login_success",--首次登陆进度条读条完成
	LoginProcess			= "0160_6w_login_success",--登陆进度条读条完成
	ChargeEvent				= "3bgwb1"
}

local ADChargeToken = {
	platinum = "gvg3rk",
	gold = "7rfkqb",
	["60yb"] = "c8q8a7",
	["300yb"] = "kl46i8",
	["980yb"] = "1t1f0l",
	["2000yb"] = "yxomd9",
	["3380yb"] = "3qh6f5",
	["6780yb"] = "y0ozz2",
	["1020yb"] = "8adlmz",
	["2020yb"] = "yv2uj4",
	["3440yb"] = "h9har8",
	["7060yb"] = "hm6ktt"
}
local ADMissionToken = {
	["3010001"] = "3uiiwz",
	["50010002"] = "v6cikw",
	["3010002"] = "zfw85w",
	["3010003"] = "4e9hyg",
	["3010004"] = "vptej9",
	["3010005"] = "nqiffb",
	["3010006"] = "pqr8wz",
	["3010007"] = "h3p3s8",
	["3010008"] = "pzgqfe"
}
local ADplayerLevelToken = {
	[2] 	= "8b5k5h",
	[3] 	= "ygeh8z",
	[4] 	= "jhsdf4",
	[5]		= "wg1yy8",
	[6] 	= "igxqgq",
	[7] 	= "knkohc",
	[8] 	= "25wplh",
	[9] 	= "4lzj7w",
	[10] 	= "uust5b",
	[11]	= "s0dgy5",
	[12]	= "sr3cao",
	[20]	= "tioceq",
	[30]	= "lyh5oh",
	[40]	= "oqkvkj",
	[50]	= "ps6yq6",
	[60]	= "k2v2om",
	[70]	= "1dghue",
	[80]	= "rw85ir",
	[90]	= "kktlci",
	[100]	= "iur2n8",
	[110]	= "3cqcxg",
	[120]	= "jhuk0f",
	[130]	= "m6zr5g",
	[140]	= "6w959a",
	[150]	= "q9myjk"
}

local ADMainCityLevelToken = {
	"",
	"yrlpr3",
	"hjjms7",
	"ofh2m8",
	"y550lc",
	"cpe0py",
	"kl8171",
	"4wj29t",
	"9jb1v2",
	"h13mk8",
	"601umw"
}

local ADLoginDayToken = {
	"867fw3",
	"d7j1qs",
	"8maztk",
	"n59a1h",
	"yj00pc",
	"sg27so",
	"aotv40"
}
function TrackerAdjustConstant.GetEventToken( sign )
	return ADEventToken[sign]
end

function TrackerAdjustConstant.GetChargeToken( sign )
	return ADChargeToken[sign]
end

function TrackerAdjustConstant.GetMissionToken( sign )
	return ADMissionToken[sign]
end

function TrackerAdjustConstant.GetLevelToken( level )
	return ADplayerLevelToken[level]
end

function TrackerAdjustConstant.GetCityLevelToken( level )
	return ADMainCityLevelToken[level]
end

function TrackerAdjustConstant.GetLoginDayToken( day )
	return ADLoginDayToken[day]
end

return TrackerAdjustConstant