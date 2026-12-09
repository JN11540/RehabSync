import GRDB

struct ExerciseDTO: Decodable {
    let id: Int
    let name: String
    let info: String
    let device: String?
    let target: String
    let joint: String
    let rep_stage1: Int?
    let act_stage1: String?
    let rep_stage2: Int?
    let act_stage2: String?
    let rep_stage3: Int?
    let act_stage3: String?
    let rep_stage4: Int?
    let act_stage4: String?
    /// 目標角度（度）。JSON 目前只有 2／9／22 有值（35／35／40），其餘 null → seed 填保底值 45
    /// （settings-plan.md 附錄 C.7）。JSON 是整數，解成 `Double` 沒有問題。
    let target_angle: Double?
    // v16：組數／每組次數／組間休息（秒）的下限、預設值、上限（database-schema.md）。
    // Optional：JSON 少一個欄位不該讓整個 seed 解碼失敗，缺值時 seed 填 0（＝未設定）。
    let sets_min: Int?
    let sets_default: Int?
    let sets_max: Int?
    let reps_min: Int?
    let reps_default: Int?
    let reps_max: Int?
    let set_rest_time_min: Int?
    let set_rest_time_default: Int?
    let set_rest_time_max: Int?
}

struct Exercise: Codable, FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "exercise"

    var id: Int64?
    var name: String
    var info: String
    var device: String?
    var target: String
    var joint: String
    var rep_stage1: Int?
    var act_stage1: String?
    var rep_stage2: Int?
    var act_stage2: String?
    var rep_stage3: Int?
    var act_stage3: String?
    var rep_stage4: Int?
    var act_stage4: String?
    /// 目標角度（度），v12 新增。遊戲判定用的門檻，`Working2／9／22` 直接讀它。
    ///
    /// 🔴 **型別是 `Double`，但資料庫欄位是 INTEGER** —— 刻意的，
    /// 為了讓程式碼裡一個 `Int(...)`／`Double(...)` 都不出現
    /// （working2-database-port-plan.md §22.3.1）。GRDB 自動處理讀寫。
    /// ⚠️ 代價：SQLite 的 INTEGER 親和性只在**無損**時才把 REAL 轉成整數，
    /// 所以 `45.0` 存成整數 45，但若哪天寫入 `45.5`，它會原封存成 REAL、
    /// 放在一個宣告為 INTEGER 的欄位裡。要支援半度門檻的話欄位型別要一起改。
    ///
    /// 🔴 **兩條填值路徑刻意不一致**（settings-plan.md 附錄 C.7，已確認接受）：
    /// - 全新安裝：seed 讀 `exercise.json` 的 `target_angle`（目前 2=35、9=35、22=40），null 填 45。
    /// - 既有安裝：維持 migration v12＋v15 的結果（2=45、9=20、22=30），**不跟著 JSON 改**。
    /// 所以不同平板的同一個動作，預設目標角度可能不同。
    var target_angle: Double

    // MARK: v16 處方上下限
    //
    // 組數（對應 `treatment_content.sets`）、每組次數（`treatment_content.reps`）、
    // 組間休息秒數（`treatment_content.set_rest_time`）的下限／預設值／上限。
    // 來源是 `exercise.json`：全新安裝由 seed 寫入、升版由 migration v16 回填。
    // 🔴 `0` 代表「未設定／回填失敗」，不是合法的上下限 —— 讀的人要先排除 0。
    // ⚠️ 目前沒有任何畫面讀它們，匯入菜單也不檢查。
    var sets_min: Int
    var sets_default: Int
    var sets_max: Int
    var reps_min: Int
    var reps_default: Int
    var reps_max: Int
    var set_rest_time_min: Int
    var set_rest_time_default: Int
    var set_rest_time_max: Int

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

extension Exercise {
    /// 查不到 exercise 時的保底目標角度（度）。
    ///
    /// 🔴 只有 `2／9／12／22_Working.swift` 這四個檔案會用到它 ——
    /// 判定時（各自的 `targetAngle` 計算屬性）與寫入
    /// `treatment_result.target_angle` 時。全部讀這一個常數，不要各自寫 45。
    ///
    /// ✅ 顯示端（`PostWorking_*`）與匯出**不需要保底值**：它們讀的是
    /// `treatment_result.target_angle`，遊戲當時已經把值（含保底值）存進去了。
    ///
    /// ⚠️ 這不是任何動作的門檻定義 —— 判定的權威是 `exercise.target_angle`
    /// （`treatment_result.target_angle` 是快照，不是權威）。
    /// 走到保底值代表 `exercise` 查不到，屬於資料異常。
    ///
    /// 🔴 **45 不是 2／9／22 任何一個動作的預設值**（settings-plan.md 附錄 C、C.7）：
    /// 既有安裝是 2=45、9=20、22=30，全新安裝是 2=35、9=35、22=40。走到 fallback 時
    /// 門檻會和應有標準不同，而且畫面上看不出異常（快照也會存 45，卡片跟著顯示 45）。
    /// 唯一的痕跡是 `Working*` 印的 log。
    /// ✅ 另一個用途：seed 時 `exercise.json` 的 `target_angle` 為 null 的動作填這個值。
    static let fallbackTargetAngle: Double = 45
}
