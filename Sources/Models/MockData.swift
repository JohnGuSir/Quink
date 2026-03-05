import Foundation

struct MockData {
    static let records: [Record] = {
        let calendar = Calendar.current
        let now = Date()

        return [
            Record(
                id: UUID(),
                text: "明天下午三点有一个产品评审会议，需要准备好最新的原型设计稿和竞品分析报告，记得提前十分钟到会议室调试投影设备。",
                audioFilePath: "recording_20260305_143200.m4a",
                duration: 12.5,
                createdAt: calendar.date(byAdding: .minute, value: -15, to: now)!,
                isFavorite: true,
                language: "zh-Hans",
                outputMethod: "input"
            ),
            Record(
                id: UUID(),
                text: "The quarterly report shows a 23% increase in user engagement compared to last quarter. We should highlight this in the upcoming board meeting presentation.",
                audioFilePath: "recording_20260305_112000.m4a",
                duration: 8.3,
                createdAt: calendar.date(byAdding: .hour, value: -3, to: now)!,
                isFavorite: false,
                language: "en-US",
                outputMethod: "clipboard"
            ),
            Record(
                id: UUID(),
                text: "和设计团队确认一下新版首页的配色方案，主色调用紫色渐变，卡片采用圆角毛玻璃效果，整体风格偏向柔和现代感。",
                audioFilePath: "recording_20260305_094500.m4a",
                duration: 15.2,
                createdAt: calendar.date(byAdding: .hour, value: -5, to: now)!,
                isFavorite: true,
                language: "zh-Hans",
                outputMethod: "input"
            ),
            Record(
                id: UUID(),
                text: "买菜清单：西红柿两斤、鸡蛋一盒、牛奶两升、全麦面包一袋、三文鱼一块、西兰花一颗、洋葱两个。",
                audioFilePath: "recording_20260305_081200.m4a",
                duration: 6.8,
                createdAt: calendar.date(byAdding: .hour, value: -7, to: now)!,
                isFavorite: false,
                language: "zh-Hans",
                outputMethod: "clipboard"
            ),
            Record(
                id: UUID(),
                text: "周末去参加读书会的分享主题已经定了，讲《思考快与慢》第三部分关于认知偏差的内容，准备几个生活中的案例会比较生动。",
                audioFilePath: "recording_20260304_201500.m4a",
                duration: 18.6,
                createdAt: calendar.date(byAdding: .day, value: -1, to: calendar.date(bySettingHour: 20, minute: 15, second: 0, of: now)!)!,
                isFavorite: true,
                language: "zh-Hans",
                outputMethod: "input"
            ),
            Record(
                id: UUID(),
                text: "Remember to send the API documentation to the frontend team by end of day. They need the updated endpoint specs for the new search feature integration.",
                audioFilePath: "recording_20260304_160800.m4a",
                duration: 9.1,
                createdAt: calendar.date(byAdding: .day, value: -1, to: calendar.date(bySettingHour: 16, minute: 8, second: 0, of: now)!)!,
                isFavorite: false,
                language: "en-US",
                outputMethod: "input"
            ),
            Record(
                id: UUID(),
                text: "项目进度同步：后端接口开发完成百分之八十，前端页面搭建完成百分之六十，预计下周三可以进行第一轮联调测试。",
                audioFilePath: "recording_20260304_103000.m4a",
                duration: 11.4,
                createdAt: calendar.date(byAdding: .day, value: -1, to: calendar.date(bySettingHour: 10, minute: 30, second: 0, of: now)!)!,
                isFavorite: false,
                language: "zh-Hans",
                outputMethod: "input"
            ),
            Record(
                id: UUID(),
                text: "健身计划调整：周一胸肌加三头，周三背部加二头，周五腿部训练，周末安排一次有氧跑步五公里，注意每次训练后做十五分钟拉伸。",
                audioFilePath: "recording_20260303_192000.m4a",
                duration: 14.7,
                createdAt: calendar.date(byAdding: .day, value: -2, to: calendar.date(bySettingHour: 19, minute: 20, second: 0, of: now)!)!,
                isFavorite: true,
                language: "zh-Hans",
                outputMethod: "clipboard"
            ),
            Record(
                id: UUID(),
                text: "这个 bug 的根本原因是在并发场景下数据库写入没有加锁，导致两个线程同时写入同一条记录时产生数据冲突。解决方案是使用串行队列来管理所有数据库写入操作。",
                audioFilePath: "recording_20260303_142200.m4a",
                duration: 20.3,
                createdAt: calendar.date(byAdding: .day, value: -2, to: calendar.date(bySettingHour: 14, minute: 22, second: 0, of: now)!)!,
                isFavorite: false,
                language: "zh-Hans",
                outputMethod: "input"
            ),
            Record(
                id: UUID(),
                text: "客户反馈整理：一、希望增加批量导出功能；二、搜索结果需要高亮关键词；三、移动端适配需要优化，特别是iPad横屏模式下的布局问题。",
                audioFilePath: "recording_20260302_110000.m4a",
                duration: 16.9,
                createdAt: calendar.date(byAdding: .day, value: -3, to: calendar.date(bySettingHour: 11, minute: 0, second: 0, of: now)!)!,
                isFavorite: false,
                language: "zh-Hans",
                outputMethod: "input"
            ),
            Record(
                id: UUID(),
                text: "下个月团建活动初步方案：周六上午去郊外徒步，中午烧烤聚餐，下午自由活动或者组队玩飞盘。预算每人三百元左右，需要提前预定场地。",
                audioFilePath: "recording_20260301_153000.m4a",
                duration: 13.2,
                createdAt: calendar.date(byAdding: .day, value: -4, to: calendar.date(bySettingHour: 15, minute: 30, second: 0, of: now)!)!,
                isFavorite: true,
                language: "zh-Hans",
                outputMethod: "clipboard"
            ),
            Record(
                id: UUID(),
                text: "Book recommendation from the podcast: Atomic Habits by James Clear. Key takeaway is that small improvements of one percent every day compound into remarkable results over time.",
                audioFilePath: "recording_20260228_090000.m4a",
                duration: 10.5,
                createdAt: calendar.date(byAdding: .day, value: -5, to: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: now)!)!,
                isFavorite: false,
                language: "en-US",
                outputMethod: "input"
            ),
        ]
    }()

    static var statistics: AppStatistics {
        let uniqueDays = Set(records.map { Calendar.current.startOfDay(for: $0.createdAt) }).count
        let totalChars = records.reduce(0) { $0 + $1.text.count }
        return AppStatistics(totalDays: uniqueDays, totalCharacters: totalChars)
    }

    static var favoriteRecords: [Record] {
        records.filter { $0.isFavorite }
    }

    static func groupedByDate(_ records: [Record]) -> [(key: String, records: [Record])] {
        let grouped = Dictionary(grouping: records) { $0.dateSectionKey }
        let sortedKeys = grouped.keys.sorted { key1, key2 in
            let date1 = records.first { $0.dateSectionKey == key1 }?.createdAt ?? Date.distantPast
            let date2 = records.first { $0.dateSectionKey == key2 }?.createdAt ?? Date.distantPast
            return date1 > date2
        }
        return sortedKeys.map { key in
            (key: key, records: grouped[key]!.sorted { $0.createdAt > $1.createdAt })
        }
    }
}
