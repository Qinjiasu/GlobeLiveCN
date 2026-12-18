import Foundation

/// GlobeLiveCN 的 127 家国内电台：来自 Mini-App `app.py` 实测可用的电台表。
///
/// 原生端不再经过 Mini-App 的 `app.py` 代理：蜻蜓 FM 电台优先直连其 HLS 流，
/// 失败时回退到 MP3 镜像；央广、澳门、港台等电台直连各自公开的 HLS / MP3 流。
enum StationCatalog {
    static let stations: [Station] = [
        Station(id: "zgzs", name: "中国之声", nameEn: "CNR-1 Voice of China", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr", "news"], genreZh: "新闻综合", genreEn: "News & talk", lat: 40.22, lng: 116.4, kind: "qt", qingtingID: "15318317", url: "", kbps: 64),
        Station(id: "jjzs", name: "经济之声", nameEn: "CNR-2 Business Radio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr", "news"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/jjzs/index.m3u8", kbps: 192),
        Station(id: "yyzs", name: "音乐之声", nameEn: "CNR-3 MusicRadio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr", "music"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/yyzs/index.m3u8", kbps: 192),
        Station(id: "wyzs", name: "文艺之声", nameEn: "CNR-9 Arts Radio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr", "music"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/wyzs/index.m3u8", kbps: 192),
        Station(id: "dszs", name: "经典音乐广播", nameEn: "CNR-4 Classic Music Radio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr", "music"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/dszs/index.m3u8", kbps: 192),
        Station(id: "gsgljtgb", name: "中国交通广播", nameEn: "CNR-15 China Traffic Radio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr", "traffic"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/gsgljtgb/index.m3u8", kbps: 192),
        Station(id: "lnzs", name: "老年之声", nameEn: "CNR-10 Senior Radio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/lnzs/index.m3u8", kbps: 192),
        Station(id: "xczs", name: "中国乡村之声", nameEn: "CNR-16 Countryside Radio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/xczs/index.m3u8", kbps: 192),
        Station(id: "hxzs", name: "大湾区之声", nameEn: "CNR-7 Greater Bay Area Radio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/hxzs/index.m3u8", kbps: 192),
        Station(id: "zhzs", name: "台海之声", nameEn: "CNR-5 Taiwan Strait Radio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/zhzs/index.m3u8", kbps: 192),
        Station(id: "xgzs", name: "香港之声", nameEn: "CNR-14 Hong Kong Radio", city: "全国", cityEn: "National", cc: "CN", categories: ["cnr"], genreZh: "央广", genreEn: "National", lat: 40.22, lng: 116.4, kind: "hls", qingtingID: "", url: "https://ngcdn001.cnr.cn/live/xgzs/index.m3u8", kbps: 192),
        Station(id: "qt339", name: "北京新闻广播", nameEn: "Beijing News Radio", city: "北京", cityEn: "Beijing", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 39.9, lng: 116.4, kind: "qt", qingtingID: "339", url: "", kbps: 64),
        Station(id: "qt336", name: "北京交通广播", nameEn: "Beijing Traffic Radio", city: "北京", cityEn: "Beijing", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 39.9, lng: 116.4, kind: "qt", qingtingID: "336", url: "", kbps: 64),
        Station(id: "qt332", name: "北京音乐广播", nameEn: "Beijing Music Radio", city: "北京", cityEn: "Beijing", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 39.9, lng: 116.4, kind: "qt", qingtingID: "332", url: "", kbps: 64),
        Station(id: "qt333", name: "北京文艺广播", nameEn: "Beijing Arts Radio", city: "北京", cityEn: "Beijing", cc: "CN", categories: ["city", "music"], genreZh: "文艺", genreEn: "Arts", lat: 39.9, lng: 116.4, kind: "qt", qingtingID: "333", url: "", kbps: 64),
        Station(id: "qt270", name: "上海新闻广播", nameEn: "Shanghai News Radio", city: "上海", cityEn: "Shanghai", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 31.23, lng: 121.47, kind: "qt", qingtingID: "270", url: "", kbps: 64),
        Station(id: "qt266", name: "上海交通广播", nameEn: "Shanghai Traffic Radio", city: "上海", cityEn: "Shanghai", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 31.23, lng: 121.47, kind: "qt", qingtingID: "266", url: "", kbps: 64),
        Station(id: "qt267", name: "上海经典音乐广播", nameEn: "Shanghai Classic Music Radio", city: "上海", cityEn: "Shanghai", cc: "CN", categories: ["music", "city"], genreZh: "经典音乐", genreEn: "Classical", lat: 31.23, lng: 121.47, kind: "qt", qingtingID: "267", url: "", kbps: 64),
        Station(id: "qt273", name: "上海经典金曲广播 FM103.7", nameEn: "Shanghai Golden Hits FM103.7", city: "上海", cityEn: "Shanghai", cc: "CN", categories: ["nostalgia", "music", "city"], genreZh: "怀旧金曲", genreEn: "Golden hits", lat: 31.23, lng: 121.47, kind: "qt", qingtingID: "273", url: "", kbps: 64),
        Station(id: "qt274", name: "上海动感101", nameEn: "Shanghai FM101.7", city: "上海", cityEn: "Shanghai", cc: "CN", categories: ["music", "city"], genreZh: "流行音乐", genreEn: "Pop", lat: 31.23, lng: 121.47, kind: "qt", qingtingID: "274", url: "", kbps: 64),
        Station(id: "qt269", name: "上海戏剧曲艺广播", nameEn: "Shanghai Theatre & Folk Arts Radio", city: "上海", cityEn: "Shanghai", cc: "CN", categories: ["opera", "city"], genreZh: "戏曲曲艺", genreEn: "Opera", lat: 31.23, lng: 121.47, kind: "qt", qingtingID: "269", url: "", kbps: 64),
        Station(id: "qt276", name: "上海第一财经广播", nameEn: "Shanghai Yicai Business Radio", city: "上海", cityEn: "Shanghai", cc: "CN", categories: ["news", "city"], genreZh: "财经", genreEn: "Business", lat: 31.23, lng: 121.47, kind: "qt", qingtingID: "276", url: "", kbps: 64),
        Station(id: "qt275", name: "上海东广新闻资讯广播", nameEn: "Shanghai News & Info Radio", city: "上海", cityEn: "Shanghai", cc: "CN", categories: ["news", "city"], genreZh: "新闻资讯", genreEn: "News", lat: 31.23, lng: 121.47, kind: "qt", qingtingID: "275", url: "", kbps: 64),
        Station(id: "qt1254", name: "广东新闻广播", nameEn: "Guangdong News Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "1254", url: "", kbps: 64),
        Station(id: "qt1260", name: "广东音乐之声", nameEn: "Guangdong Music Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "1260", url: "", kbps: 64),
        Station(id: "qt1262", name: "广东交通之声", nameEn: "Guangdong Traffic Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "1262", url: "", kbps: 64),
        Station(id: "qt1259", name: "广东珠江经济台", nameEn: "Guangdong Pearl River Economic Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["news", "city"], genreZh: "经济", genreEn: "Business", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "1259", url: "", kbps: 64),
        Station(id: "qt469", name: "广东城市之声", nameEn: "Guangdong City Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["city", "music"], genreZh: "城市", genreEn: "City life", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "469", url: "", kbps: 64),
        Station(id: "qt470", name: "广东南粤之声", nameEn: "Guangdong Nanyue Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["city", "news"], genreZh: "综合", genreEn: "General", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "470", url: "", kbps: 64),
        Station(id: "qt4848", name: "广州新闻资讯广播", nameEn: "Guangzhou News & Info Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["news", "city"], genreZh: "新闻资讯", genreEn: "News", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "4848", url: "", kbps: 64),
        Station(id: "qt20192", name: "广州金曲音乐广播", nameEn: "Guangzhou Golden Hits Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["nostalgia", "music", "city"], genreZh: "怀旧金曲", genreEn: "Golden hits", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "20192", url: "", kbps: 64),
        Station(id: "qt4955", name: "广州经济交通广播", nameEn: "Guangzhou Economic & Traffic Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "4955", url: "", kbps: 64),
        Station(id: "qt4847", name: "广东股市广播", nameEn: "Guangdong Stock Market Radio", city: "广州", cityEn: "Guangzhou", cc: "CN", categories: ["news", "city"], genreZh: "财经", genreEn: "Finance", lat: 23.13, lng: 113.26, kind: "qt", qingtingID: "4847", url: "", kbps: 64),
        Station(id: "qt1270", name: "深圳新闻广播", nameEn: "Shenzhen News Radio", city: "深圳", cityEn: "Shenzhen", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 22.54, lng: 114.06, kind: "qt", qingtingID: "1270", url: "", kbps: 64),
        Station(id: "qt1272", name: "深圳交通广播", nameEn: "Shenzhen Traffic Radio", city: "深圳", cityEn: "Shenzhen", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 22.54, lng: 114.06, kind: "qt", qingtingID: "1272", url: "", kbps: 64),
        Station(id: "qt1271", name: "深圳音乐广播", nameEn: "Shenzhen Music Radio", city: "深圳", cityEn: "Shenzhen", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 22.54, lng: 114.06, kind: "qt", qingtingID: "1271", url: "", kbps: 64),
        Station(id: "qt1273", name: "深圳生活广播", nameEn: "Shenzhen Life Radio", city: "深圳", cityEn: "Shenzhen", cc: "CN", categories: ["city"], genreZh: "生活", genreEn: "Life", lat: 22.54, lng: 114.06, kind: "qt", qingtingID: "1273", url: "", kbps: 64),
        Station(id: "qt20160", name: "深圳龙岗频道", nameEn: "Shenzhen Longgang Radio", city: "深圳", cityEn: "Shenzhen", cc: "CN", categories: ["city"], genreZh: "综合", genreEn: "General", lat: 22.54, lng: 114.06, kind: "qt", qingtingID: "20160", url: "", kbps: 64),
        Station(id: "qt4906", name: "四川新闻广播", nameEn: "Sichuan News Radio", city: "成都", cityEn: "Chengdu", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 30.57, lng: 104.07, kind: "qt", qingtingID: "4906", url: "", kbps: 64),
        Station(id: "qt4886", name: "四川交通广播", nameEn: "Sichuan Traffic Radio", city: "成都", cityEn: "Chengdu", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 30.57, lng: 104.07, kind: "qt", qingtingID: "4886", url: "", kbps: 64),
        Station(id: "qt1110", name: "四川音乐广播", nameEn: "Sichuan Music Radio", city: "成都", cityEn: "Chengdu", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 30.57, lng: 104.07, kind: "qt", qingtingID: "1110", url: "", kbps: 64),
        Station(id: "qt1111", name: "四川城市之音", nameEn: "Sichuan City Sound", city: "成都", cityEn: "Chengdu", cc: "CN", categories: ["music", "city"], genreZh: "流行音乐", genreEn: "Pop", lat: 30.57, lng: 104.07, kind: "qt", qingtingID: "1111", url: "", kbps: 64),
        Station(id: "qt1121", name: "成都经济广播", nameEn: "Chengdu Economic Radio", city: "成都", cityEn: "Chengdu", cc: "CN", categories: ["news", "city"], genreZh: "经济", genreEn: "Business", lat: 30.57, lng: 104.07, kind: "qt", qingtingID: "1121", url: "", kbps: 64),
        Station(id: "qt4892", name: "成都文化休闲广播", nameEn: "Chengdu Culture & Leisure Radio", city: "成都", cityEn: "Chengdu", cc: "CN", categories: ["city"], genreZh: "文化休闲", genreEn: "Culture", lat: 30.57, lng: 104.07, kind: "qt", qingtingID: "4892", url: "", kbps: 64),
        Station(id: "qt20500160", name: "成都年代音乐怀旧好声音", nameEn: "Chengdu Nostalgia Radio FM88.9", city: "成都", cityEn: "Chengdu", cc: "CN", categories: ["nostalgia", "music"], genreZh: "怀旧金曲", genreEn: "Nostalgia", lat: 30.57, lng: 104.07, kind: "qt", qingtingID: "20500160", url: "", kbps: 64),
        Station(id: "qt1133", name: "杭州交通经济广播", nameEn: "Hangzhou Traffic & Economy Radio", city: "杭州", cityEn: "Hangzhou", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 30.27, lng: 120.15, kind: "qt", qingtingID: "1133", url: "", kbps: 64),
        Station(id: "qt1163", name: "西湖之声", nameEn: "West Lake Sound", city: "杭州", cityEn: "Hangzhou", cc: "CN", categories: ["city", "music"], genreZh: "综合", genreEn: "General", lat: 30.27, lng: 120.15, kind: "qt", qingtingID: "1163", url: "", kbps: 64),
        Station(id: "qt15318146", name: "杭州潮流音乐电台 FM90.7", nameEn: "Hangzhou Trend Music FM90.7", city: "杭州", cityEn: "Hangzhou", cc: "CN", categories: ["music", "city"], genreZh: "潮流音乐", genreEn: "Music", lat: 30.27, lng: 120.15, kind: "qt", qingtingID: "15318146", url: "", kbps: 64),
        Station(id: "qt1149", name: "温州音乐之声", nameEn: "Wenzhou Music Radio", city: "杭州", cityEn: "Hangzhou", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 30.27, lng: 120.15, kind: "qt", qingtingID: "1149", url: "", kbps: 64),
        Station(id: "qt4963", name: "南京音乐广播", nameEn: "Nanjing Music Radio", city: "南京", cityEn: "Nanjing", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 32.06, lng: 118.8, kind: "qt", qingtingID: "4963", url: "", kbps: 64),
        Station(id: "qt4938", name: "江苏经典流行音乐广播", nameEn: "Jiangsu Classic Pop Radio", city: "南京", cityEn: "Nanjing", cc: "CN", categories: ["nostalgia", "music", "city"], genreZh: "怀旧金曲", genreEn: "Classic pop", lat: 32.06, lng: 118.8, kind: "qt", qingtingID: "4938", url: "", kbps: 64),
        Station(id: "qt2808", name: "苏州新闻广播", nameEn: "Suzhou News Radio", city: "南京", cityEn: "Nanjing", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 32.06, lng: 118.8, kind: "qt", qingtingID: "2808", url: "", kbps: 64),
        Station(id: "qt2806", name: "苏州交通经济广播", nameEn: "Suzhou Traffic & Economy Radio", city: "南京", cityEn: "Nanjing", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 32.06, lng: 118.8, kind: "qt", qingtingID: "2806", url: "", kbps: 64),
        Station(id: "qt20211622", name: "苏州戏曲广播", nameEn: "Suzhou Opera Radio", city: "苏州", cityEn: "Suzhou", cc: "CN", categories: ["opera", "city"], genreZh: "戏曲", genreEn: "Opera", lat: 31.3, lng: 120.58, kind: "qt", qingtingID: "20211622", url: "", kbps: 64),
        Station(id: "qt20198", name: "武汉新闻广播", nameEn: "Wuhan News Radio", city: "武汉", cityEn: "Wuhan", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 30.59, lng: 114.31, kind: "qt", qingtingID: "20198", url: "", kbps: 64),
        Station(id: "qt1297", name: "武汉经典音乐广播", nameEn: "Wuhan Classic Music Radio", city: "武汉", cityEn: "Wuhan", cc: "CN", categories: ["nostalgia", "music", "city"], genreZh: "怀旧金曲", genreEn: "Classic music", lat: 30.59, lng: 114.31, kind: "qt", qingtingID: "1297", url: "", kbps: 64),
        Station(id: "qt4665", name: "武汉交通广播", nameEn: "Wuhan Traffic Radio", city: "武汉", cityEn: "Wuhan", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 30.59, lng: 114.31, kind: "qt", qingtingID: "4665", url: "", kbps: 64),
        Station(id: "qt1303", name: "湖北之声", nameEn: "Hubei Voice", city: "武汉", cityEn: "Wuhan", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 30.59, lng: 114.31, kind: "qt", qingtingID: "1303", url: "", kbps: 64),
        Station(id: "qt1291", name: "湖北楚天交通广播", nameEn: "Hubei Chutian Traffic Radio", city: "武汉", cityEn: "Wuhan", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 30.59, lng: 114.31, kind: "qt", qingtingID: "1291", url: "", kbps: 64),
        Station(id: "qt1296", name: "湖北经典音乐广播", nameEn: "Hubei Classic Music Radio", city: "武汉", cityEn: "Wuhan", cc: "CN", categories: ["nostalgia", "music", "city"], genreZh: "怀旧金曲", genreEn: "Classic music", lat: 30.59, lng: 114.31, kind: "qt", qingtingID: "1296", url: "", kbps: 64),
        Station(id: "qt1295", name: "湖北经济广播", nameEn: "Hubei Economic Radio", city: "武汉", cityEn: "Wuhan", cc: "CN", categories: ["news", "city"], genreZh: "经济", genreEn: "Business", lat: 30.59, lng: 114.31, kind: "qt", qingtingID: "1295", url: "", kbps: 64),
        Station(id: "qt1600", name: "陕西新闻广播", nameEn: "Shaanxi News Radio", city: "西安", cityEn: "Xi'an", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 34.34, lng: 108.94, kind: "qt", qingtingID: "1600", url: "", kbps: 64),
        Station(id: "qt1601", name: "陕西交通广播", nameEn: "Shaanxi Traffic Radio", city: "西安", cityEn: "Xi'an", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 34.34, lng: 108.94, kind: "qt", qingtingID: "1601", url: "", kbps: 64),
        Station(id: "qt4873", name: "陕西音乐广播", nameEn: "Shaanxi Music Radio", city: "西安", cityEn: "Xi'an", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 34.34, lng: 108.94, kind: "qt", qingtingID: "4873", url: "", kbps: 64),
        Station(id: "qt1498", name: "重庆之声", nameEn: "Chongqing Voice", city: "重庆", cityEn: "Chongqing", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 29.56, lng: 106.55, kind: "qt", qingtingID: "1498", url: "", kbps: 64),
        Station(id: "qt1500", name: "重庆交通广播", nameEn: "Chongqing Traffic Radio", city: "重庆", cityEn: "Chongqing", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 29.56, lng: 106.55, kind: "qt", qingtingID: "1500", url: "", kbps: 64),
        Station(id: "qt647", name: "重庆音乐广播", nameEn: "Chongqing Music Radio", city: "重庆", cityEn: "Chongqing", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 29.56, lng: 106.55, kind: "qt", qingtingID: "647", url: "", kbps: 64),
        Station(id: "qt1502", name: "重庆私家车广播", nameEn: "Chongqing Car Radio", city: "重庆", cityEn: "Chongqing", cc: "CN", categories: ["traffic", "city"], genreZh: "汽车", genreEn: "Car radio", lat: 29.56, lng: 106.55, kind: "qt", qingtingID: "1502", url: "", kbps: 64),
        Station(id: "qt5022134", name: "天津新闻广播", nameEn: "Tianjin News Radio", city: "天津", cityEn: "Tianjin", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 39.13, lng: 117.2, kind: "qt", qingtingID: "5022134", url: "", kbps: 64),
        Station(id: "qt15318227", name: "天津经济广播", nameEn: "Tianjin Economic Radio", city: "天津", cityEn: "Tianjin", cc: "CN", categories: ["news", "city"], genreZh: "经济", genreEn: "Business", lat: 39.13, lng: 117.2, kind: "qt", qingtingID: "15318227", url: "", kbps: 64),
        Station(id: "qt20212227", name: "天津静海区广播电台", nameEn: "Tianjin Jinghai Radio", city: "天津", cityEn: "Tianjin", cc: "CN", categories: ["city"], genreZh: "区县", genreEn: "Local", lat: 39.13, lng: 117.2, kind: "qt", qingtingID: "20212227", url: "", kbps: 64),
        Station(id: "qt20024", name: "沈阳新闻广播", nameEn: "Shenyang News Radio", city: "沈阳", cityEn: "Shenyang", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 41.8, lng: 123.43, kind: "qt", qingtingID: "20024", url: "", kbps: 64),
        Station(id: "qt20025", name: "辽宁交通广播", nameEn: "Liaoning Traffic Radio", city: "沈阳", cityEn: "Shenyang", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 41.8, lng: 123.43, kind: "qt", qingtingID: "20025", url: "", kbps: 64),
        Station(id: "qt20021", name: "辽宁经典流行音乐广播", nameEn: "Liaoning Classic Pop Radio", city: "沈阳", cityEn: "Shenyang", cc: "CN", categories: ["nostalgia", "music", "city"], genreZh: "怀旧金曲", genreEn: "Classic pop", lat: 41.8, lng: 123.43, kind: "qt", qingtingID: "20021", url: "", kbps: 64),
        Station(id: "qt1101", name: "辽宁音乐广播", nameEn: "Liaoning Music Radio", city: "沈阳", cityEn: "Shenyang", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 41.8, lng: 123.43, kind: "qt", qingtingID: "1101", url: "", kbps: 64),
        Station(id: "qt4877", name: "长沙新闻广播", nameEn: "Changsha News Radio", city: "长沙", cityEn: "Changsha", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 28.23, lng: 112.94, kind: "qt", qingtingID: "4877", url: "", kbps: 64),
        Station(id: "qt20847", name: "长沙BIG RADIO流行音乐广播", nameEn: "Changsha Big Radio", city: "长沙", cityEn: "Changsha", cc: "CN", categories: ["music", "city"], genreZh: "流行音乐", genreEn: "Pop", lat: 28.23, lng: 112.94, kind: "qt", qingtingID: "20847", url: "", kbps: 64),
        Station(id: "qt3967", name: "长沙交通广播", nameEn: "Changsha Traffic Radio", city: "长沙", cityEn: "Changsha", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 28.23, lng: 112.94, kind: "qt", qingtingID: "3967", url: "", kbps: 64),
        Station(id: "qt4237", name: "长沙城市之音", nameEn: "Changsha City Sound", city: "长沙", cityEn: "Changsha", cc: "CN", categories: ["music", "city"], genreZh: "城市", genreEn: "City", lat: 28.23, lng: 112.94, kind: "qt", qingtingID: "4237", url: "", kbps: 64),
        Station(id: "qt4930", name: "长沙品味音乐广播", nameEn: "Changsha Taste Music Radio", city: "长沙", cityEn: "Changsha", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 28.23, lng: 112.94, kind: "qt", qingtingID: "4930", url: "", kbps: 64),
        Station(id: "qt4921", name: "郑州音乐广播", nameEn: "Zhengzhou Music Radio", city: "郑州", cityEn: "Zhengzhou", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 34.75, lng: 113.63, kind: "qt", qingtingID: "4921", url: "", kbps: 64),
        Station(id: "qt1211", name: "郑州交通广播", nameEn: "Zhengzhou Traffic Radio", city: "郑州", cityEn: "Zhengzhou", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 34.75, lng: 113.63, kind: "qt", qingtingID: "1211", url: "", kbps: 64),
        Station(id: "qt1221", name: "郑州经济广播", nameEn: "Zhengzhou Economic Radio", city: "郑州", cityEn: "Zhengzhou", cc: "CN", categories: ["news", "city"], genreZh: "经济", genreEn: "Business", lat: 34.75, lng: 113.63, kind: "qt", qingtingID: "1221", url: "", kbps: 64),
        Station(id: "qt1222", name: "郑州文化娱乐广播", nameEn: "Zhengzhou Culture & Entertainment Radio", city: "郑州", cityEn: "Zhengzhou", cc: "CN", categories: ["city"], genreZh: "文化娱乐", genreEn: "Culture", lat: 34.75, lng: 113.63, kind: "qt", qingtingID: "1222", url: "", kbps: 64),
        Station(id: "qt1223", name: "郑州经典音乐广播", nameEn: "Zhengzhou Classic Music Radio", city: "郑州", cityEn: "Zhengzhou", cc: "CN", categories: ["nostalgia", "music", "city"], genreZh: "怀旧金曲", genreEn: "Classic music", lat: 34.75, lng: 113.63, kind: "qt", qingtingID: "1223", url: "", kbps: 64),
        Station(id: "qt1673", name: "青岛新闻广播", nameEn: "Qingdao News Radio", city: "青岛", cityEn: "Qingdao", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 36.07, lng: 120.38, kind: "qt", qingtingID: "1673", url: "", kbps: 64),
        Station(id: "qt1676", name: "青岛交通广播", nameEn: "Qingdao Traffic Radio", city: "青岛", cityEn: "Qingdao", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 36.07, lng: 120.38, kind: "qt", qingtingID: "1676", url: "", kbps: 64),
        Station(id: "qt1677", name: "青岛音乐体育广播", nameEn: "Qingdao Music & Sports Radio", city: "青岛", cityEn: "Qingdao", cc: "CN", categories: ["music", "city"], genreZh: "音乐体育", genreEn: "Music & sports", lat: 36.07, lng: 120.38, kind: "qt", qingtingID: "1677", url: "", kbps: 64),
        Station(id: "qt1674", name: "青岛经济广播", nameEn: "Qingdao Economic Radio", city: "青岛", cityEn: "Qingdao", cc: "CN", categories: ["news", "city"], genreZh: "经济", genreEn: "Business", lat: 36.07, lng: 120.38, kind: "qt", qingtingID: "1674", url: "", kbps: 64),
        Station(id: "qt4956", name: "青岛老年广播", nameEn: "Qingdao Senior Radio", city: "青岛", cityEn: "Qingdao", cc: "CN", categories: ["city"], genreZh: "老年", genreEn: "Senior", lat: 36.07, lng: 120.38, kind: "qt", qingtingID: "4956", url: "", kbps: 64),
        Station(id: "qt1672", name: "济南故事广播", nameEn: "Jinan Story Radio", city: "济南", cityEn: "Jinan", cc: "CN", categories: ["story", "city"], genreZh: "评书故事", genreEn: "Storytelling", lat: 36.65, lng: 117.12, kind: "qt", qingtingID: "1672", url: "", kbps: 64),
        Station(id: "qt1737", name: "厦门综合广播", nameEn: "Xiamen General Radio", city: "厦门", cityEn: "Xiamen", cc: "CN", categories: ["news", "city"], genreZh: "综合", genreEn: "General", lat: 24.48, lng: 118.09, kind: "qt", qingtingID: "1737", url: "", kbps: 64),
        Station(id: "qt1739", name: "厦门音乐广播", nameEn: "Xiamen Music Radio", city: "厦门", cityEn: "Xiamen", cc: "CN", categories: ["music", "city"], genreZh: "音乐", genreEn: "Music", lat: 24.48, lng: 118.09, kind: "qt", qingtingID: "1739", url: "", kbps: 64),
        Station(id: "qt1738", name: "厦门经济交通广播", nameEn: "Xiamen Economy & Traffic Radio", city: "厦门", cityEn: "Xiamen", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 24.48, lng: 118.09, kind: "qt", qingtingID: "1738", url: "", kbps: 64),
        Station(id: "qt1731", name: "福建新闻综合广播", nameEn: "Fujian News Radio", city: "厦门", cityEn: "Xiamen", cc: "CN", categories: ["news", "city"], genreZh: "新闻", genreEn: "News", lat: 24.48, lng: 118.09, kind: "qt", qingtingID: "1731", url: "", kbps: 64),
        Station(id: "qt1733", name: "福建交通广播", nameEn: "Fujian Traffic Radio", city: "厦门", cityEn: "Xiamen", cc: "CN", categories: ["traffic", "city"], genreZh: "交通", genreEn: "Traffic", lat: 24.48, lng: 118.09, kind: "qt", qingtingID: "1733", url: "", kbps: 64),
        Station(id: "deyun", name: "德云社相声合集", nameEn: "Deyunshe Crosstalk Radio", city: "曲艺", cityEn: "Folk arts", cc: "CN", categories: ["opera", "story"], genreZh: "相声评书", genreEn: "Crosstalk", lat: 39.99, lng: 116.26, kind: "direct", qingtingID: "", url: "https://stream.zeno.fm/yqawwmweq8mtv", kbps: 128),
        Station(id: "qt1961", name: "合肥故事广播", nameEn: "Hefei Story Radio", city: "合肥", cityEn: "Hefei", cc: "CN", categories: ["story", "city"], genreZh: "评书故事", genreEn: "Storytelling", lat: 31.82, lng: 117.23, kind: "qt", qingtingID: "1961", url: "", kbps: 64),
        Station(id: "qt1951", name: "安徽小说评书广播", nameEn: "Anhui Novel & Storytelling Radio", city: "合肥", cityEn: "Hefei", cc: "CN", categories: ["story"], genreZh: "评书故事", genreEn: "Storytelling", lat: 31.82, lng: 117.23, kind: "qt", qingtingID: "1951", url: "", kbps: 64),
        Station(id: "qt20500182", name: "阿基米德故事会", nameEn: "Archimedes Story Radio", city: "上海", cityEn: "Shanghai", cc: "CN", categories: ["story"], genreZh: "评书故事", genreEn: "Storytelling", lat: 31.23, lng: 121.47, kind: "qt", qingtingID: "20500182", url: "", kbps: 64),
        Station(id: "qt5021940", name: "衡水交通评书广播", nameEn: "Hengshui Story Radio", city: "衡水", cityEn: "Hengshui", cc: "CN", categories: ["story", "traffic", "city"], genreZh: "评书故事", genreEn: "Storytelling", lat: 37.74, lng: 115.67, kind: "qt", qingtingID: "5021940", url: "", kbps: 64),
        Station(id: "qt1952", name: "安徽戏曲广播", nameEn: "Anhui Opera Radio", city: "合肥", cityEn: "Hefei", cc: "CN", categories: ["opera", "city"], genreZh: "戏曲", genreEn: "Opera", lat: 31.82, lng: 117.23, kind: "qt", qingtingID: "1952", url: "", kbps: 64),
        Station(id: "qt5054", name: "绍兴戏曲广播", nameEn: "Shaoxing Opera Radio", city: "绍兴", cityEn: "Shaoxing", cc: "CN", categories: ["opera", "city"], genreZh: "戏曲", genreEn: "Opera", lat: 30.0, lng: 120.58, kind: "qt", qingtingID: "5054", url: "", kbps: 64),
        Station(id: "qt4595", name: "潮州戏曲广播", nameEn: "Chaozhou Opera Radio", city: "潮州", cityEn: "Chaozhou", cc: "CN", categories: ["opera", "city"], genreZh: "戏曲", genreEn: "Opera", lat: 23.66, lng: 116.62, kind: "qt", qingtingID: "4595", url: "", kbps: 64),
        Station(id: "qt20500178", name: "听·越剧", nameEn: "Yue Opera Radio", city: "绍兴", cityEn: "Shaoxing", cc: "CN", categories: ["opera"], genreZh: "戏曲", genreEn: "Opera", lat: 30.0, lng: 120.58, kind: "qt", qingtingID: "20500178", url: "", kbps: 64),
        Station(id: "qt5022308", name: "500首华语经典", nameEn: "500 Mandarin Classics", city: "网络", cityEn: "Online", cc: "CN", categories: ["nostalgia", "music"], genreZh: "怀旧金曲", genreEn: "Golden hits", lat: 30.0, lng: 113.0, kind: "qt", qingtingID: "5022308", url: "", kbps: 64),
        Station(id: "qt5021555", name: "高阳怀旧金曲964", nameEn: "Gaoyang Nostalgia 964", city: "保定", cityEn: "Baoding", cc: "CN", categories: ["nostalgia", "music"], genreZh: "怀旧金曲", genreEn: "Golden hits", lat: 38.87, lng: 115.78, kind: "qt", qingtingID: "5021555", url: "", kbps: 64),
        Station(id: "qt5022038", name: "栾城怀旧金曲965", nameEn: "Luancheng Nostalgia 965", city: "石家庄", cityEn: "Shijiazhuang", cc: "CN", categories: ["nostalgia", "music"], genreZh: "怀旧金曲", genreEn: "Golden hits", lat: 38.04, lng: 114.65, kind: "qt", qingtingID: "5022038", url: "", kbps: 64),
        Station(id: "qt20211619", name: "涞水怀旧音乐广播895", nameEn: "Laishui Nostalgia 895", city: "保定", cityEn: "Baoding", cc: "CN", categories: ["nostalgia", "music"], genreZh: "怀旧金曲", genreEn: "Golden hits", lat: 38.87, lng: 115.78, kind: "qt", qingtingID: "20211619", url: "", kbps: 64),
        Station(id: "rthk1", name: "香港电台第一台", nameEn: "RTHK Radio 1", city: "香港", cityEn: "Hong Kong", cc: "HK", categories: ["news", "hmt"], genreZh: "新闻综合", genreEn: "News", lat: 22.3, lng: 114.17, kind: "direct", qingtingID: "", url: "http://stm1.rthk.hk/radio1", kbps: 64),
        Station(id: "rthk2", name: "香港电台第二台", nameEn: "RTHK Radio 2", city: "香港", cityEn: "Hong Kong", cc: "HK", categories: ["hmt", "music"], genreZh: "综合", genreEn: "General", lat: 22.3, lng: 114.17, kind: "direct", qingtingID: "", url: "http://stm2.rthk.hk/radio2", kbps: 64),
        Station(id: "rthkpth", name: "香港电台普通话台", nameEn: "RTHK Mandarin Radio", city: "香港", cityEn: "Hong Kong", cc: "HK", categories: ["news", "hmt"], genreZh: "普通话", genreEn: "Mandarin", lat: 22.3, lng: 114.17, kind: "direct", qingtingID: "", url: "http://stm.rthk.hk/radiopth", kbps: 64),
        Station(id: "rthk5", name: "香港电台第五台", nameEn: "RTHK Radio 5", city: "香港", cityEn: "Hong Kong", cc: "HK", categories: ["hmt", "story"], genreZh: "粤语曲艺", genreEn: "Cantonese arts", lat: 22.3, lng: 114.17, kind: "direct", qingtingID: "", url: "http://stm.rthk.hk/radio5", kbps: 128),
        Station(id: "cityfm", name: "澳门 CityFM 90.5", nameEn: "CityFM Macau 90.5", city: "澳门", cityEn: "Macau", cc: "MO", categories: ["hmt", "music"], genreZh: "音乐", genreEn: "Music", lat: 22.2, lng: 113.54, kind: "qt", qingtingID: "20500153", url: "", kbps: 64),
        Station(id: "tdm", name: "澳门电台 FM100.7", nameEn: "TDM Macau Radio FM100.7", city: "澳门", cityEn: "Macau", cc: "MO", categories: ["hmt", "news"], genreZh: "综合", genreEn: "General", lat: 22.2, lng: 113.54, kind: "hls", qingtingID: "", url: "https://globallive.tdm.com.mo/live/rch2a.live/playlist.m3u8", kbps: 128),
        Station(id: "macaofm", name: "澳门绿邨电台", nameEn: "Macau Green Village Radio", city: "澳门", cityEn: "Macau", cc: "MO", categories: ["hmt"], genreZh: "粤语", genreEn: "Cantonese", lat: 22.2, lng: 113.54, kind: "hls", qingtingID: "", url: "https://macaofm995.com/hls1/fm995.m3u8", kbps: 128),
        Station(id: "bcc", name: "中广新闻网", nameEn: "BCC News Radio", city: "台北", cityEn: "Taipei", cc: "TW", categories: ["news", "hmt"], genreZh: "新闻", genreEn: "News", lat: 25.03, lng: 121.57, kind: "direct", qingtingID: "", url: "https://n03.rcs.revma.com/78fm9wyy2tzuv", kbps: 128),
        Station(id: "bccpop", name: "中广流行网", nameEn: "BCC Pop Network", city: "台北", cityEn: "Taipei", cc: "TW", categories: ["music", "hmt"], genreZh: "流行音乐", genreEn: "Pop", lat: 25.03, lng: 121.57, kind: "direct", qingtingID: "", url: "https://n03.rcs.revma.com/aw9uqyxy2tzuv", kbps: 128),
        Station(id: "bccmusic", name: "中广音乐网", nameEn: "BCC Music Network", city: "台北", cityEn: "Taipei", cc: "TW", categories: ["music", "hmt"], genreZh: "音乐", genreEn: "Music", lat: 25.03, lng: 121.57, kind: "direct", qingtingID: "", url: "https://n03.rcs.revma.com/ndk05tyy2tzuv", kbps: 128),
        Station(id: "ufo", name: "飞碟联播网", nameEn: "UFO Radio Network", city: "台北", cityEn: "Taipei", cc: "TW", categories: ["news", "hmt"], genreZh: "综合", genreEn: "General", lat: 25.03, lng: 121.57, kind: "direct", qingtingID: "", url: "https://n10.rcs.revma.com/em90w4aeewzuv", kbps: 128),
        Station(id: "news98", name: "九八新闻台", nameEn: "News98", city: "台北", cityEn: "Taipei", cc: "TW", categories: ["news", "hmt"], genreZh: "新闻", genreEn: "News", lat: 25.03, lng: 121.57, kind: "direct", qingtingID: "", url: "https://n17a-eu.rcs.revma.com/pntx1639ntzuv", kbps: 128),
        Station(id: "asiafm", name: "AsiaFM 亚洲电台", nameEn: "AsiaFM Taiwan", city: "台北", cityEn: "Taipei", cc: "TW", categories: ["music", "hmt"], genreZh: "音乐", genreEn: "Music", lat: 25.03, lng: 121.57, kind: "direct", qingtingID: "", url: "https://n13.rcs.revma.com/xpgtqc74hv8uv", kbps: 128),
        Station(id: "qt4885", name: "陕西好听1055", nameEn: "Shaanxi Good Sound 1055", city: "西安", cityEn: "Xi'an", cc: "CN", categories: ["nostalgia", "music", "city"], genreZh: "怀旧金曲", genreEn: "Classic pop", lat: 34.34, lng: 108.94, kind: "qt", qingtingID: "4885", url: "", kbps: 64),
        Station(id: "qt20211678", name: "廊坊戏曲广播·飞扬105", nameEn: "Langfang Opera Radio FM105", city: "廊坊", cityEn: "Langfang", cc: "CN", categories: ["opera", "city"], genreZh: "戏曲", genreEn: "Opera", lat: 39.54, lng: 116.68, kind: "qt", qingtingID: "20211678", url: "", kbps: 64),
        Station(id: "qt5022511", name: "山西故事广播", nameEn: "Shanxi Story Radio", city: "太原", cityEn: "Taiyuan", cc: "CN", categories: ["story", "city"], genreZh: "评书故事", genreEn: "Storytelling", lat: 37.87, lng: 112.55, kind: "qt", qingtingID: "5022511", url: "", kbps: 64),
        Station(id: "qt20500092", name: "江西故事广播", nameEn: "Jiangxi Story Radio", city: "南昌", cityEn: "Nanchang", cc: "CN", categories: ["story", "city"], genreZh: "评书故事", genreEn: "Storytelling", lat: 28.68, lng: 115.86, kind: "qt", qingtingID: "20500092", url: "", kbps: 64),
        Station(id: "qt1744", name: "福建海峡之声", nameEn: "Strait Voice Radio", city: "福州", cityEn: "Fuzhou", cc: "CN", categories: ["news", "city"], genreZh: "综合", genreEn: "General", lat: 26.07, lng: 119.3, kind: "qt", qingtingID: "1744", url: "", kbps: 64),
    ]

    static let byID: [String: Station] = {
        var map: [String: Station] = [:]
        for station in stations { map[station.id] = station }
        return map
    }()

    static func station(_ id: String) -> Station? { byID[id] }

    /// 不落在地图上的特殊台（央广总台、曲艺、网络台）。
    static let offMapCities: Set<String> = ["全国", "曲艺", "网络"]

    /// 31 座城市，按电台表首次出现的顺序排列。
    static let cityNames: [String] = {
        var seen = Set<String>()
        var out: [String] = []
        for station in stations where !offMapCities.contains(station.city) {
            if seen.insert(station.city).inserted { out.append(station.city) }
        }
        return out
    }()

    /// 标签避让的优先级：排在前面的城市优先占据离自己最近的位置。
    static let cityPriority: [String] = [
        "北京", "上海", "广州", "深圳", "成都", "重庆", "杭州", "南京", "武汉", "西安",
        "天津", "沈阳", "长沙", "郑州", "青岛", "济南", "厦门", "合肥", "福州", "南昌", "太原",
        "石家庄", "香港", "澳门", "台北", "苏州", "绍兴", "潮州", "衡水", "保定", "廊坊"
    ]

    /// 地图上的 31 座城市：第一次出现的坐标、归一化后的投影位置与隶属电台。
    static let cityPins: [CityPin] = {
        var order: [String] = []
        var first: [String: Station] = [:]
        var ids: [String: [String]] = [:]
        for station in stations where !offMapCities.contains(station.city) {
            if first[station.city] == nil {
                first[station.city] = station
                order.append(station.city)
            }
            ids[station.city, default: []].append(station.id)
        }
        return order.compactMap { city in
            guard let station = first[city] else { return nil }
            let q = ChinaGeometry.normalized(lng: station.lng, lat: station.lat)
            let pri = cityPriority.firstIndex(of: city) ?? 99
            return CityPin(city: city, cityEn: station.cityEn, lat: station.lat, lng: station.lng,
                           nx: Double(q.x), ny: Double(q.y), pri: pri, ids: ids[city] ?? [])
        }
    }()

    /// 探索面板的分类筛选。
    static let categoryKeys: [String] = ["all", "cnr", "city", "news", "traffic", "music", "story", "opera", "nostalgia", "hmt"]
}
