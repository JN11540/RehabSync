import SwiftUI

// MARK: - Step Guide Page（步驟解說頁）
//
// 版面：標題 → exercise 表所有動作，一個動作一張卡片，一列 2 張，整頁可捲動。
//
// ⚠️ 卡片外觀**比照**「統計 → 數值比較」（`DashboardStatistics.swift` 的
// `StatsSummaryCard`），但**只留標題**。這裡是**獨立的一份**，不共用元件：
// 統計頁改卡片樣式時這裡**不會**跟著變。
//
// ⚠️ 這個檔案也**自帶一份調色盤**（`StepGuidePalette`），理由與 `StatsPalette` 相同：
// `dashboard.swift` 的 `DashboardPalette`、統計頁的 `StatsPalette` 都是 `private`，跨檔案讀不到。

private enum StepGuidePalette {
    static let cardBlue = Color(red: 0.91, green: 0.93, blue: 0.99)
    static let cardPink = Color(red: 0.99, green: 0.91, blue: 0.91)
}

struct DashboardStepGuideContent: View {
    @State private var exerciseVM = ExerciseViewModel()

    /// 卡片要顯示動作圖片的 exercise id：膝關節終端伸展、部分蹲、登階運動、前跨步弓步蹲。
    /// 圖片與總覽頁「訓練菜單」同一組 asset（`Exercise\(id)`）。
    ///
    /// ⚠️ asset 目錄裡其實 1～22 都有 `Exercise\(id)`，**刻意只開這四個**——
    /// 其他動作的卡片維持只有名稱。要加動作時把 id 加進這裡就好。
    private static let imageExerciseIds: Set<Int64> = [2, 9, 12, 22]

    /// 點卡片要跳轉的頁面。**查不到 = 這張卡片點了沒反應。**
    ///
    /// ⚠️ 與上面的 `imageExerciseIds` 目前剛好是同一組 id，但**刻意分開兩份**：
    /// 「有沒有圖片」與「有沒有解說頁」是兩件事，日後可能各自增加。
    private static let stepGuideDestinations: [Int64: () -> AnyView] = [
        2:  { AnyView(StepGuide_2()) },
        9:  { AnyView(StepGuide_9()) },
        12: { AnyView(StepGuide_12()) },
        22: { AnyView(StepGuide_22()) },
    ]

    /// 目前要跳轉的 exercise id；`showStepGuide` 打開時從這裡查頁面。
    @State private var destinationId: Int64?
    @State private var showStepGuide = false

    /// 依 `id` 遞增（1 → 22）。
    /// 🔴 排序在這裡做：`ExerciseViewModel.fetchAll()` 沒有 `ORDER BY`，
    /// 順序不保證；那個函式是側邊欄、設定頁共用的，不要去改它。
    /// 已實作遊戲的四個動作（膝關節終端伸展／部分蹲／登階運動／前跨步弓步蹲），排在頁面最上面。
    /// ⚠️ 與 `imageExerciseIds`／`stepGuideDestinations` 目前是同一組 id，但意義不同（置頂順序），
    /// 刻意分開；與設定頁「參數設定」的 `pinnedExerciseIds`（settings-plan.md 附錄 D.8）是同一份清單的兩個副本。
    private static let pinnedExerciseIds: [Int64] = [2, 9, 12, 22]

    /// 卡片順序：`pinnedExerciseIds` 依 id 排最上面，其餘接在後面、依 `id` 遞增。
    /// 藍粉交錯依**排序後的位置**決定，所以置頂後第 1 張（膝關節終端伸展）仍是藍色。
    private var sortedExercises: [Exercise] {
        let all = exerciseVM.exercises.sorted { ($0.id ?? 0) < ($1.id ?? 0) }
        let pinned = all.filter { Self.pinnedExerciseIds.contains($0.id ?? -1) }
        let others = all.filter { !Self.pinnedExerciseIds.contains($0.id ?? -1) }
        return pinned + others
    }

    /// 卡片是固定大小（`StepGuideCard.size`），一列放幾張由螢幕寬度決定：
    /// `adaptive` 的上下限都設成卡片寬，等於「放得下幾張就排幾張」。
    ///
    /// | 情境 | 內容區寬（螢幕 − 側邊欄 220 − 左右 28×2） | 一列 |
    /// |---|---|---|
    /// | iPad 橫放（1180～1366） | 904～1090 | 2 張 |
    /// | iPad 直放（820～1024） | 544～748 | 1 張 |
    ///
    /// ⚠️ 不用 `.fixed` 兩欄：直放時兩張 372 塞不下，會超出畫面右緣。
    private let columns = [
        GridItem(.adaptive(minimum: StepGuideCard.size.width, maximum: StepGuideCard.size.width), spacing: 16),
    ]

    var body: some View {
        // ScrollView 包住標題，比照 `DashboardStatisticsContent`（標題跟著內容一起捲）。
        ScrollView(showsIndicators: false) {
            // spacing 20 與 `DashboardStatisticsContent` 一致。
            VStack(alignment: .leading, spacing: 20) {
                // ⚠️ 字級／顏色與「總覽」「統計」一致，切換頁面時標題不可以跳動。
                Text("步驟解說")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color.black)

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(Array(sortedExercises.enumerated()), id: \.offset) { index, exercise in
                        // 底色依序藍粉交錯（第 1 張藍、第 2 張粉…）。
                        // ⚠️ 一列 2 張時實際效果是「左欄藍、右欄粉」；一列 1 張時是逐列交錯。
                        StepGuideCard(
                            title: exercise.name,
                            imageName: exercise.id.flatMap { Self.imageExerciseIds.contains($0) ? "Exercise\($0)" : nil },
                            tint: index.isMultiple(of: 2) ? StepGuidePalette.cardBlue : StepGuidePalette.cardPink
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 14))
                        .onTapGesture {
                            guard let id = exercise.id, Self.stepGuideDestinations[id] != nil else { return }
                            destinationId = id
                            showStepGuide = true
                        }
                    }
                }
            }
        }
        .onAppear {
            exerciseVM.fetchAll()
        }
        // 比照總覽頁「訓練菜單」跳 PreWorking 的方式（`fullScreenCover`）。
        // 解說頁用 `dismiss()` 關閉自己，這裡不需要傳 closure 進去。
        .fullScreenCover(isPresented: $showStepGuide) {
            if let destinationId, let build = Self.stepGuideDestinations[destinationId] {
                build()
            }
        }
    }
}

// MARK: - 卡片（比照 `StatsSummaryCard`，只留標題）

private struct StepGuideCard: View {
    /// 卡片固定大小，預留給總覽頁「訓練菜單」的動作圖片框（348 × 120，
    /// `dashboard.swift` 的 `DashboardTrainingMenuRow`）：
    ///
    /// | | 算法 | 值 |
    /// |---|---|---|
    /// | 寬 | 圖片 348 ＋ 左右留白 12×2 | 372 |
    /// | 高 | 留白 12 ＋ 圖片 120 ＋ 間距 12 ＋ 名稱一行約 20 ＋ 留白 12 | 176 |
    ///
    /// 🔴 這兩個數字是從總覽頁的圖片框**推算**出來的，兩邊沒有任何連結——
    /// 總覽頁的圖片框改了大小，這裡不會跟著變。
    static let size = CGSize(width: 372, height: 176)

    let title: String
    /// `nil` = 這個動作的卡片不放圖片，只顯示名稱（原本的樣子）。
    let imageName: String?
    let tint: Color

    var body: some View {
        // 名稱一律在卡片左上角；有圖片時圖片接在名稱下面。
        // 圖片框比照 `DashboardTrainingMenuRow`（348 × 120、`scaledToFill` 裁切、圓角 10、圖文間距 12）。
        // ⚠️ 與總覽頁「圖在上、名在下」的順序**相反**，是刻意的。
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 16))
                .foregroundStyle(Color.black)

            if let imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 348, height: 120)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(12)
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
        .background(tint)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
