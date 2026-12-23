import Foundation

// 与网页 login-log.html 的 AREA_MAP 一致：英文地区名 → 中文，长词优先替换
enum AreaMapper {
    static let map: [String: String] = [
        "China": "中国", "Guangdong": "广东", "Qingyuan": "清远", "Beijing": "北京",
        "Shanghai": "上海", "Guangzhou": "广州", "Shenzhen": "深圳", "Fujian": "福建",
        "Xiamen": "厦门", "Zhejiang": "浙江", "Hangzhou": "杭州", "Jiangsu": "江苏",
        "Nanjing": "南京", "Sichuan": "四川", "Chengdu": "成都", "Shandong": "山东",
        "Yunnan": "云南", "Hubei": "湖北", "Wuhan": "湖北", "Hunan": "湖南",
        "Henan": "河南", "Hebei": "河北", "Anhui": "安徽", "Jiangxi": "江西",
        "Chongqing": "重庆", "Tianjin": "天津", "Shaanxi": "陕西", "Xi'an": "西安",
        "Philippines": "菲律宾", "Metro Manila": "马尼拉大都会", "Manila": "马尼拉",
        "Pasig City": "帕西格市", "Cebu": "宿务", "Davao": "达沃", "Quezon City": "奎松市",
        "Hong Kong": "香港", "Taiwan": "台湾", "Taipei": "台北", "Kaohsiung": "高雄", "Macau": "澳门",
        "Japan": "日本", "Tokyo": "东京", "Osaka": "大阪", "Yokohama": "横滨",
        "Seoul": "首尔", "Korea": "韩国",
        "United States": "美国", "New York": "纽约", "Los Angeles": "洛杉矶",
        "San Francisco": "旧金山", "California": "加州", "Texas": "德州",
        "Singapore": "新加坡", "Malaysia": "马来西亚", "Kuala Lumpur": "吉隆坡",
        "Thailand": "泰国", "Bangkok": "曼谷", "Vietnam": "越南", "Hanoi": "河内",
        "Ho Chi Minh City": "胡志明市", "Indonesia": "印尼", "Jakarta": "雅加达",
        "India": "印度", "Mumbai": "孟买", "Moscow": "莫斯科", "Russia": "俄罗斯",
        "United Kingdom": "英国", "London": "伦敦", "Germany": "德国", "France": "法国",
        "Paris": "巴黎", "Canada": "加拿大", "Australia": "澳大利亚", "Sydney": "悉尼",
        "Brazil": "巴西", "Sao Paulo": "圣保罗", "Mexico": "墨西哥", "Mexico City": "墨西哥城",
        "UAE": "阿联酋", "Dubai": "迪拜", "Saudi Arabia": "沙特", "Turkey": "土耳其",
        "Istanbul": "伊斯坦布尔", "Egypt": "埃及", "Cairo": "开罗", "South Africa": "南非",
        "Nigeria": "尼日利亚", "Kenya": "肯尼亚", "Israel": "以色列", "Italy": "意大利",
        "Rome": "罗马", "Spain": "西班牙", "Madrid": "西班牙", "Netherlands": "荷兰",
        "Amsterdam": "阿姆斯特丹", "Sweden": "瑞典", "Stockholm": "斯德哥尔摩",
        "Switzerland": "瑞士", "Zurich": "苏黎世", "Poland": "波兰", "Warsaw": "华沙",
        "Ukraine": "乌克兰", "Argentina": "阿根廷", "Chile": "智利", "Colombia": "哥伦比亚",
        "Peru": "秘鲁", "New Zealand": "新西兰", "Pakistan": "巴基斯坦",
        "Bangladesh": "孟加拉", "Phnom Penh": "金边", "Cambodia": "柬埔寨",
        "Myanmar": "缅甸", "Sri Lanka": "斯里兰卡", "Nepal": "尼泊尔",
        "Kazakhstan": "哈萨克斯坦", "Uzbekistan": "乌兹别克斯坦", "Austria": "奥地利",
        "Vienna": "维也纳", "Belgium": "比利时", "Denmark": "丹麦", "Finland": "芬兰",
        "Norway": "挪威", "Greece": "希腊", "Portugal": "葡萄牙", "Ireland": "爱尔兰",
        "Czechia": "捷克", "Hungary": "匈牙利", "Romania": "罗马尼亚", "Bulgaria": "保加利亚",
        "Croatia": "克罗地亚", "Slovakia": "斯洛伐克", "Slovenia": "斯洛文尼亚",
        "Lithuania": "立陶宛", "Latvia": "拉脱维亚", "Estonia": "爱沙尼亚", "Iceland": "冰岛",
        "Luxembourg": "卢森堡", "Malta": "马耳他", "Cyprus": "塞浦路斯", "Georgia": "格鲁吉亚",
        "Armenia": "亚美尼亚", "Azerbaijan": "阿塞拜疆", "Mongolia": "蒙古",
        "Uruguay": "乌拉圭", "Paraguay": "巴拉圭", "Bolivia": "玻利维亚", "Venezuela": "委内瑞拉",
        "Guatemala": "危地马拉", "Costa Rica": "哥斯达黎加", "Panama": "巴拿马",
        "Puerto Rico": "波多黎各", "Dominican Republic": "多米尼加", "Honduras": "洪都拉斯",
        "El Salvador": "萨尔瓦多", "Nicaragua": "尼加拉瓜", "Jamaica": "牙买加",
        "Trinidad and Tobago": "特立尼达和多巴哥", "Bahamas": "巴哈马", "Barbados": "巴巴多斯",
        "Trinidad": "特立尼达", "Curacao": "库拉索", "Aruba": "阿鲁巴",
        "Sint Maarten": "圣马丁", "Guadeloupe": "瓜德罗普", "Martinique": "马提尼克",
        "French Guiana": "法属圭亚那", "Reunion": "留尼汪", "Mayotte": "马约特",
        "New Caledonia": "新喀里多尼亚", "French Polynesia": "法属波利尼西亚",
        "Wallis and Futuna": "瓦利斯和富图纳", "Saint Pierre and Miquelon": "圣皮埃尔和密克隆",
        "Saint Barthelemy": "圣巴泰勒米", "Saint Martin": "法属圣马丁", "Monaco": "摩纳哥",
        "Liechtenstein": "列支敦士登", "San Marino": "圣马力诺", "Vatican City": "梵蒂冈",
        "Andorra": "安道尔", "Maldives": "马尔代夫", "Mauritius": "毛里求斯",
        "Seychelles": "塞舌尔", "Madagascar": "马达加斯加", "Tanzania": "坦桑尼亚",
        "Uganda": "乌干达", "Ghana": "加纳", "Senegal": "塞内加尔",
        "Ivory Coast": "科特迪瓦", "Cameroon": "喀麦隆", "Ethiopia": "埃塞俄比亚",
        "Morocco": "摩洛哥", "Algeria": "阿尔及利亚", "Tunisia": "突尼斯", "Libya": "利比亚",
        "Sudan": "苏丹", "Angola": "安哥拉", "Mozambique": "莫桑比克", "Zimbabwe": "津巴布韦",
        "Zambia": "赞比亚", "Botswana": "博茨瓦纳", "Namibia": "纳米比亚",
        "Lesotho": "莱索托", "Eswatini": "斯威士兰", "Rwanda": "卢旺达", "Burundi": "布隆迪",
        "Djibouti": "吉布提", "Somalia": "索马里", "Eritrea": "厄立特里亚",
        "Equatorial Guinea": "赤道几内亚", "Gabon": "加蓬", "Congo": "刚果",
        "DR Congo": "刚果（金）", "Central African Republic": "中非", "Chad": "乍得",
        "Niger": "尼日尔", "Mali": "马里", "Burkina Faso": "布基纳法索", "Guinea": "几内亚",
        "Sierra Leone": "塞拉利昂", "Liberia": "利比里亚", "Togo": "多哥", "Benin": "贝宁",
        "Mauritania": "毛里塔尼亚"
    ]

    static func translate(_ raw: String?) -> String {
        guard let raw, !raw.isEmpty else { return "" }
        var out = raw
        // 长 key 优先，避免短词先替换破坏长词
        let keys = map.keys.sorted { $0.count > $1.count }
        for k in keys {
            out = out.replacingOccurrences(of: k, with: map[k]!)
        }
        return out
    }
}
