import SwiftUI

// MARK: - 步驟解說：動作 9（部分蹲）
//
// 從「步驟解說」頁點動作卡片進來（`DashboardStepGuide.swift` 的 `stepGuideDestinations`），
// 以 `fullScreenCover` 呈現。
//
// 流程：確認裝備齊全 → 準備椅子 → 放置平板 → 動作逐步指南（1. 準備姿勢 → 2. 下蹲 → 3. 起身並收緊臀肌）
//
// ⚠️ 與 StepGuide_2 的差異（都比照 PreWorking_9）：逐步指南的文案不同；
// 第 2、3 頁**沒有正面示範圖**，正面縮圖不顯示（`hasFrontViewImage`）。
//
// 🔴 這些畫面原本複製自 `PreWorking_9.swift`（`PreWorkingStep` 的前三步 ＋ `PreWorking9ImpactPage`），
// 之後 PreWorking_9 已**移除**這四個步驟、改成直接從校正開始（preworking9-knee-plan.md §10）。
// **現在這裡是這些說明唯一的一份**——要改動作 9 的準備步驟或逐步指南文案，只改這裡。
//
// 刻意**沒有**放進來的部分：校正、動作測試、進遊戲、藍牙、`btVM` 相關的一切——
// 步驟解說只是看說明，不碰裝置。所以這一頁不需要 `BluetoothViewModel` 環境物件。
//
// ⚠️ 左上角的叉叉是隨時離開的方式（全螢幕呈現沒有系統返回鈕），內容再怎麼改都要保留。

/// 步驟解說的流程。比 `PreWorkingStep` 少了校正與動作測試。
private enum StepGuide9Step: Equatable {
    case equipment
    case chair
    case tablet
    case guide

    var title: String {
        switch self {
        case .equipment: "確認裝備齊全"
        case .chair: "準備椅子"
        case .tablet: "放置平板"
        case .guide: ""
        }
    }

    var subtitle: String {
        switch self {
        case .equipment: "請確認是否都已準備就緒"
        case .chair: "請先找一張高度剛好到您膝蓋的椅子"
        case .tablet: "請將平板放置於桌面上"
        case .guide: ""
        }
    }

    var next: StepGuide9Step? {
        switch self {
        case .equipment: .chair
        case .chair: .tablet
        case .tablet: .guide
        case .guide: nil
        }
    }

    var previous: StepGuide9Step? {
        switch self {
        case .equipment: nil
        case .chair: .equipment
        case .tablet: .chair
        case .guide: .tablet
        }
    }
}

struct StepGuide_9: View {
    @Environment(\.dismiss) private var dismiss
    @State private var step: StepGuide9Step = .equipment

    fileprivate static let darkPurple = Color(red: 0.30, green: 0.16, blue: 0.65)
    fileprivate static let midPurple = Color(red: 0.45, green: 0.35, blue: 0.85)

    var body: some View {
        ZStack(alignment: .topLeading) {
            Group {
                if step == .guide {
                    StepGuide9GuidePage(
                        onExitToPreviousStep: {
                            if let previous = step.previous { step = previous }
                        }
                    )
                } else {
                    HStack(spacing: 24) {
                        StepGuide9EquipmentPanel(step: step)
                            .frame(maxWidth: .infinity)

                        StepGuide9AboutPanel(
                            title: step.title,
                            subtitle: step.subtitle,
                            // 第一步再按「上一步」＝離開這一頁（比照 PreWorking_9）。
                            onPrevious: step.previous.map { previous in { step = previous } } ?? { dismiss() },
                            onNext: { if let next = step.next { step = next } }
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Self.midPurple)
                    .frame(width: 50, height: 50)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
            }
            .buttonStyle(.plain)
            .padding(20)
            .offset(x: 20, y: 20)
        }
        .ignoresSafeArea()
    }
}

// MARK: - 左側圖片面板（複製自 `PreWorking9EquipmentPanel`，只留前三步）

private struct StepGuide9EquipmentPanel: View {
    let step: StepGuide9Step

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 32)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.85, green: 0.80, blue: 0.98), Color(red: 0.97, green: 0.96, blue: 1.0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            switch step {
            case .equipment:
                VStack(spacing: 40) {
                    StepGuide9EquipmentItem(label: "裝置連線了嗎？") {
                        StepGuide9BluetoothIcon()
                            .stroke(StepGuide_9.midPurple, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                            .frame(width: 60, height: 88)
                    }
                    StepGuide9EquipmentItem(label: "護膝穿戴了嗎？") {
                        Image("WearPadAndGearsIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: 180)
                    }
                }
                .padding(40)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .chair:
                Image("ChairIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 500, maxHeight: 500)
                    .padding(40)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .tablet:
                Image("TabletDeskIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 500, maxHeight: 500)
                    .padding(40)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .guide:
                EmptyView()
            }
        }
    }
}

private struct StepGuide9EquipmentItem<Icon: View>: View {
    let label: String
    @ViewBuilder var icon: () -> Icon

    var body: some View {
        VStack(spacing: 16) {
            Circle()
                .fill(Color.white)
                .frame(width: 200, height: 200)
                .overlay { icon() }
                .clipShape(Circle())
                .overlay(Circle().stroke(Color(red: 0.75, green: 0.68, blue: 0.95), lineWidth: 3))
                .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
            Text(label)
                .font(.system(size: 25, weight: .bold))
                .foregroundStyle(StepGuide_9.darkPurple)
        }
    }
}

/// 藍牙標誌（SF Symbols 沒有官方藍牙圖示，改用路徑手繪經典的藍牙符文外形）。複製自 `PreWorking_9.swift` 的 `BluetoothIcon`。
private struct StepGuide9BluetoothIcon: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.5, y: 0))
        path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.26))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.5))
        path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.74))
        path.addLine(to: CGPoint(x: w * 0.5, y: h))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.62))
        path.addLine(to: CGPoint(x: w * 0.22, y: h * 0.76))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.5))
        path.addLine(to: CGPoint(x: w * 0.22, y: h * 0.24))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.38))
        path.closeSubpath()
        return path
    }
}

// MARK: - 右側說明面板（複製自 `PreWorking9AboutPanel`）

private struct StepGuide9AboutPanel: View {
    let title: String
    let subtitle: String
    var onPrevious: (() -> Void)? = nil
    var onNext: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Spacer()

            Text(title)
                .font(.system(size: 40, weight: .heavy))
                .foregroundStyle(StepGuide_9.darkPurple)

            Text(subtitle)
                .font(.system(size: 25))
                .foregroundStyle(Color.black.opacity(0.75))
                .lineSpacing(8)
                .padding(.leading, 16)
                .background(alignment: .leading) {
                    Rectangle()
                        .fill(StepGuide_9.midPurple)
                        .frame(width: 4)
                }

            HStack(spacing: 16) {
                if let onPrevious {
                    StepGuide9CapsuleButton(text: "上一步", icon: "arrow.left", iconLeading: true, action: onPrevious)
                }
                StepGuide9CapsuleButton(text: "下一步", icon: "arrow.right", iconLeading: false, action: onNext)
            }

            Spacer()
        }
        .padding(40)
    }
}

// MARK: - 上一步／下一步膠囊按鈕（複製自 `PreWorkingStepCapsuleButton`）

private struct StepGuide9CapsuleButton: View {
    let text: String
    var icon: String? = nil
    var iconLeading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if iconLeading, let icon { Image(systemName: icon) }
                Text(text)
                if !iconLeading, let icon { Image(systemName: icon) }
            }
            .font(.system(size: 25, weight: .semibold))
            .foregroundStyle(StepGuide_9.darkPurple)
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .background(Color(red: 0.90, green: 0.87, blue: 0.98))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 動作逐步指南（複製自 `PreWorkingGuideStep`／`PreWorking9ImpactPage`）

/// 「動作逐步指南」內部的分頁。
private enum StepGuide9GuideStep {
    case prepare
    case main
    case holdAndLower

    var title: String {
        switch self {
        case .prepare: "動作逐步指南\n1. 準備姿勢"
        case .main: "動作逐步指南\n2. 下蹲"
        case .holdAndLower: "動作逐步指南\n3. 起身並收緊臀肌"
        }
    }

    var bodyText: String {
        switch self {
        case .prepare:
            "雙腳站立，略寬於髖部，腳尖指向正前方，並略微向外側偏開。面前放置一張椅子，雙手扶椅背以保持穩定與平衡。"
        case .main:
            "雙手扶椅背後，臀部向後移動，同時緩慢下蹲。下蹲過程中，注意膝蓋保持筆直，避免內扣或外展過度。若需要，可利用手臂支撐身體以維持穩定，尤其在動作幅度較大時，牆壁能提供額外的輔助與平衡。"
        case .holdAndLower:
            "從下蹲位置緩慢起身，回到站立姿勢，並在最高點收緊臀部肌肉。重複此動作，完成所需的組數與次數。"
        }
    }

    /// 對應示範圖 asset 名稱中間那段角度字樣（Exercise9SideView{stage}Left 之類）。
    /// 目前只有 Ready 這個階段有對應的正面示範圖，45／90 只有側面圖。
    var poseImageStage: String {
        switch self {
        case .prepare: "Ready"
        case .main: "45"
        case .holdAndLower: "90"
        }
    }

    /// 正面示範圖是否存在（見 poseImageStage 註解，目前只有 Ready 有）。
    var hasFrontViewImage: Bool {
        self == .prepare
    }

    var next: StepGuide9GuideStep? {
        switch self {
        case .prepare: .main
        case .main: .holdAndLower
        case .holdAndLower: nil
        }
    }

    var previous: StepGuide9GuideStep? {
        switch self {
        case .prepare: nil
        case .main: .prepare
        case .holdAndLower: .main
        }
    }
}

private struct StepGuide9GuidePage: View {
    private enum PoseAngle {
        case side
        case front
    }

    @State private var side: Int = 0
    @State private var selectedAngle: PoseAngle = .side
    @State private var guideStep: StepGuide9GuideStep = .prepare
    /// 從第一頁「準備姿勢」再按上一步時，回到外層的「放置平板」頁。
    var onExitToPreviousStep: () -> Void = {}

    /// side = 0（左，含資料庫查無資料時的預設值）或 1（右），對應到示範圖 asset 名稱。
    private var sideViewImageName: String {
        let stage = guideStep.poseImageStage
        return side == 1 ? "Exercise9SideView\(stage)Right" : "Exercise9SideView\(stage)Left"
    }

    /// 只有 `guideStep.hasFrontViewImage == true`（目前只有 Ready 階段）才有對應的正面示範圖。
    private var frontViewImageName: String? {
        guard guideStep.hasFrontViewImage else { return nil }
        let stage = guideStep.poseImageStage
        return side == 1 ? "Exercise9FrontView\(stage)Right" : "Exercise9FrontView\(stage)Left"
    }

    private var sideLabelText: String {
        "\(side == 1 ? "右" : "左")腳版本"
    }

    /// 正面圖不存在時退回側面圖（`selectedAngle` 換頁時會重設成 `.side`，正常走不到這裡）。
    private var mainImageName: String {
        switch selectedAngle {
        case .side: sideViewImageName
        case .front: frontViewImageName ?? sideViewImageName
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: 40) {
            VStack(alignment: .leading, spacing: 20) {
                Text(guideStep.title)
                    .font(.system(size: 40, weight: .heavy))
                    .foregroundStyle(StepGuide_9.darkPurple)
                    .lineSpacing(6)

                Text(guideStep.bodyText)
                    .font(.system(size: 20))
                    .foregroundStyle(Color.black.opacity(0.6))
                    .lineSpacing(6)
                    .frame(maxWidth: 320, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 180, alignment: .topLeading)

                HStack(spacing: 16) {
                    StepGuide9CapsuleButton(text: "上一步", icon: "arrow.left", iconLeading: true) {
                        if let previous = guideStep.previous {
                            guideStep = previous
                            selectedAngle = .side
                        } else {
                            onExitToPreviousStep()
                        }
                    }

                    // ⚠️ 與 PreWorking_9 的差異：最後一頁「保持並放下」**沒有**下一步。
                    // PreWorking_9 在這裡會進「校正」，步驟解說沒有校正，所以按鈕直接不顯示；
                    // 要離開就按左上角叉叉。
                    if let next = guideStep.next {
                        StepGuide9CapsuleButton(text: "下一步", icon: "arrow.right", iconLeading: false) {
                            guideStep = next
                            selectedAngle = .side
                        }
                    }
                }
            }
            .frame(maxWidth: 380, alignment: .leading)

            VStack(alignment: .leading, spacing: 16) {
                Text(sideLabelText)
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(StepGuide_9.midPurple)

                StepGuide9PoseImageCard(imageName: mainImageName)
                    .frame(width: 500, height: 500)

                HStack(spacing: 16) {
                    StepGuide9PoseImageCard(imageName: sideViewImageName, isSelected: selectedAngle == .side)
                        .frame(width: 100, height: 100)
                        .onTapGesture { selectedAngle = .side }

                    // 沒有正面示範圖的階段（目前 45／90 度）就不顯示這個縮圖按鈕。
                    if let frontViewImageName {
                        StepGuide9PoseImageCard(imageName: frontViewImageName, isSelected: selectedAngle == .front)
                            .frame(width: 100, height: 100)
                            .onTapGesture { selectedAngle = .front }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            // 左／右腳版本跟著綁定裝置的 side 走，比照 PreWorking_9（只讀資料庫，不連藍牙）。
            side = DeviceViewModel().fetchAnySide() ?? 0
        }
    }
}

private struct StepGuide9PoseImageCard: View {
    let imageName: String
    var isSelected: Bool = true

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
            Image(imageName)
                .resizable()
                .scaledToFit()
                .padding(8)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(StepGuide_9.midPurple, lineWidth: isSelected ? 3 : 0)
        )
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }
}

#Preview {
    StepGuide_9()
}
