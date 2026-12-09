import GRDB
import Observation

@Observable
class TreatmentContentViewModel {
    private let db = DatabaseManager.shared.dbQueue
    var contents: [TreatmentContent] = []

    /// 載入**所有**菜單的內容，不分 `treatment_id`（settings-plan.md A.9.1）。
    ///
    /// 🔴 總覽頁的三個過濾點（今天／週曆選取日／鈴鐺）**只看 `date`、從不看 `treatment_id`**，
    /// 所以合併多份菜單之後不需要改它們，只要把資料池從一份換成全部。
    /// A.5 的重疊檢查保證任兩份菜單的時間區間不重疊，任一天最多落在一份菜單裡。
    ///
    /// ⚠️ 這是**不分日期**的全撈。A.9.1.2 原本建議改成日期範圍版，
    /// 但週曆的 `weekOffset` 可以往前後瀏覽任意週、而鈴鐺永遠要看「真正的今天」，
    /// 單一個日期範圍同時滿足不了這兩者。資料量可接受（一份菜單 368 筆），
    /// 若日後菜單累積到有感，正確的方向是拆成「瀏覽週」與「今天」兩份查詢，
    /// 不是把這裡改窄。
    func fetchAll() {
        contents = (try? db.read { db in
            try TreatmentContent.fetchAll(db)
        }) ?? []
    }

    func fetchAll(for treatmentId: Int) {
        contents = (try? db.read { db in
            try TreatmentContent
                .filter(Column("treatment_id") == treatmentId)
                .fetchAll(db)
        }) ?? []
    }

    func insert(_ content: inout TreatmentContent) {
        try? db.write { db in
            try content.insert(db)
        }
        fetchAll(for: content.treatment_id)
    }

    func update(_ content: TreatmentContent) {
        try? db.write { db in
            try content.update(db)
        }
        fetchAll(for: content.treatment_id)
    }

    func delete(_ content: TreatmentContent) {
        try? db.write { db in
            try content.delete(db)
        }
        fetchAll(for: content.treatment_id)
    }

    func deleteAll() {
        try? db.write { db in
            try TreatmentContent.deleteAll(db)
        }
        contents = []
    }

    // MARK: - 參數設定批次改寫（settings-plan.md 附錄 D.7）

    /// 「這個動作、`date` 落在 `[fromSeconds, toSecondsExclusive)`、而且**還沒打過**」的處方條件。
    ///
    /// 🔴 區間是**半開**、單位是**秒**（`treatment_content.date` 是秒，`treatment_result.date` 才是毫秒）。
    /// 呼叫端傳入的是台北午夜；處方的 `date` 依匯入慣例是 UTC 午夜（＝台北 08:00），
    /// 用「台北某日 00:00 ≤ date < 台北隔日 00:00」比對剛好落在同一天，與總覽頁的日期判定一致。
    ///
    /// 🔴 排除已有 `treatment_result` 的處方：UI 已限制只能選明天以後，正常不會命中；
    /// 這是防裝置時間被調過等異常情況 —— 改到打過的處方會讓舊場次「排定組數」與實際紀錄對不起來。
    /// `count` 與 `update` 共用同一段條件，畫面顯示的筆數才會等於實際改到的筆數。
    private static let prescriptionFilterSQL = """
        exercise_id = ? AND date >= ? AND date < ?
        AND id NOT IN (SELECT treatment_content_id FROM treatment_result)
        """

    func countPrescriptions(exerciseId: Int, fromSeconds: Int, toSecondsExclusive: Int) -> Int {
        // `try?` 會把 `Int??` 攤平成 `Int?`，查詢失敗或沒有結果都當 0 筆。
        (try? db.read { db in
            try Int.fetchOne(db,
                             sql: "SELECT COUNT(*) FROM treatment_content WHERE \(Self.prescriptionFilterSQL)",
                             arguments: [exerciseId, fromSeconds, toSecondsExclusive])
        }) ?? 0
    }

    /// 批次改寫組數／每組次數／組間休息，回傳實際改到的筆數（寫入失敗回 0）。
    @discardableResult
    func updatePrescriptions(exerciseId: Int, fromSeconds: Int, toSecondsExclusive: Int,
                             sets: Int, reps: Int, setRestTime: Int) -> Int {
        (try? db.write { db in
            try db.execute(sql: """
                UPDATE treatment_content SET sets = ?, reps = ?, set_rest_time = ?
                WHERE \(Self.prescriptionFilterSQL)
                """, arguments: [sets, reps, setRestTime, exerciseId, fromSeconds, toSecondsExclusive])
            return db.changesCount
        }) ?? 0
    }

    static func totalSeconds(content: TreatmentContent, exercise: Exercise?) -> Int {
        let repTotal = [exercise?.rep_stage1, exercise?.rep_stage2,
                        exercise?.rep_stage3, exercise?.rep_stage4]
            .compactMap { $0 }.reduce(0, +)
        return 10 + content.sets * content.reps * repTotal
            + content.set_rest_time * (content.sets - 1)
    }
}
