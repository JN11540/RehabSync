import SwiftUI

// MARK: - 步驟解說：動作 22（前跨步弓步蹲）
//
// 從「步驟解說」頁點動作卡片進來（`DashboardStepGuide.swift` 的 `stepGuideDestinations`），
// 以 `fullScreenCover` 呈現。
//
// 流程：確認裝備齊全 → 放置平板 → 動作逐步指南（1. 起始姿勢 → 2. 向前跨步 → 3. 推起回到起始位置）
//
// ⚠️ 與 StepGuide_2／9／12 的差異（都比照 PreWorking_22）：**沒有**準備椅子／凳子那一步
// （弓步蹲不需要器材）；逐步指南只有側面示範圖，沒有側面／正面切換縮圖（同 StepGuide_12）。
//
// 🔴 這些畫面原本複製自 `PreWorking_22.swift`（`PreWorking22Step` 的前兩步 ＋ `PreWorking22GuidePage`），
// 之後 PreWorking_22 已**移除**這些步驟、改成直接從校正開始（preworking22-knee-plan.md §10）。
// **現在這裡是這些說明唯一的一份**——要改動作 22 的準備步驟或逐步指南文案，只改這裡。
//
// 刻意**沒有**放進來的部分：校正、動作測試、進遊戲、藍牙、`btVM` 相關的一切——
// 步驟解說只是看說明，不碰裝置。所以這一頁不需要 `BluetoothViewModel` 環境物件。
//
// ⚠️ 左上角的叉叉是隨時離開的方式（全螢幕呈現沒有系統返回鈕），內容再怎麼改都要保留。

/// 步驟解說的流程。比 `PreWorking22Step` 少了校正與動作測試。
private enum StepGuide22Step: Equatable {
    case equipment
    case tablet
    case guide

    var title: String {
        switch self {
        case .equipment: "確認裝備齊全"
        case .tablet: "放置平板"
        case .guide: ""
        }
    }

    var subtitle: String {
        switch self {
        case .equipment: "請確認是否都已準備就緒"
        case .tablet: "請將平板放置於桌面上"
        case .guide: ""
        }
    }

    var next: StepGuide22Step? {
        switch self {
        case .equipment: .tablet
        case .tablet: .guide
        case .guide: nil
        }
    }

    var previous: StepGuide22Step? {
        switch self {
        case .equipment: nil
        case .tablet: .equipment
        case .guide: .tablet
        }
    }
}

struct StepGuide_22: View {
    @Environment(\.dismiss) private var dismiss
    @State private var step: StepGuide22Step = .equipment

    fileprivate static let darkPurple = Color(red: 0.30, green: 0.16, blue: 0.65)
    fileprivate static let midPurple = Color(red: 0.45, green: 0.35, blue: 0.85)

    var body: some View {
        ZStack(alignment: .topLeading) {
            Group {
                if step == .guide {
                    StepGuide22GuidePage(
                        onExitToPreviousStep: {
                            if let previous = step.previous { step = previous }
                        }
                    )
                } else {
                    HStack(spacing: 24) {
                        StepGuide22EquipmentPanel(step: step)
                            .frame(maxWidth: .infinity)

                        StepGuide22AboutPanel(
                            title: step.title,
                            subtitle: step.subtitle,
                            // 第一步再按「上一步」＝離開這一頁（比照 PreWorking_22）。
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

// MARK: - 左側圖片面板（複製自 `PreWorking22EquipmentPanel`，只留前三步）

private struct StepGuide22EquipmentPanel: View {
    let step: StepGuide22Step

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
                    StepGuide22EquipmentItem(label: "裝置連線了嗎？") {
                        StepGuide22BluetoothIcon()
                            .stroke(StepGuide_22.midPurple, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                            .frame(width: 60, height: 88)
                    }
                    StepGuide22EquipmentItem(label: "護膝穿戴了嗎？") {
                        Image("WearPadAndGearsIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: 180)
                    }
                }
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

private struct StepGuide22EquipmentItem<Icon: View>: View {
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
                .foregroundStyle(StepGuide_22.darkPurple)
        }
    }
}

/// 藍牙標誌（SF Symbols 沒有官方藍牙圖示，改用路徑手繪經典的藍牙符文外形）。複製自 `PreWorking_22.swift` 的 `BluetoothIcon22`。
private struct StepGuide22BluetoothIcon: Shape {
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

// MARK: - 右側說明面板（複製自 `PreWorking22AboutPanel`）

private struct StepGuide22AboutPanel: View {
    let title: String
    let subtitle: String
    var onPrevious: (() -> Void)? = nil
    var onNext: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Spacer()

            Text(title)
                .font(.system(size: 40, weight: .heavy))
                .foregroundStyle(StepGuide_22.darkPurple)

            Text(subtitle)
                .font(.system(size: 25))
                .foregroundStyle(Color.black.opacity(0.75))
                .lineSpacing(8)
                .padding(.leading, 16)
                .background(alignment: .leading) {
                    Rectangle()
                        .fill(StepGuide_22.midPurple)
                        .frame(width: 4)
                }

            HStack(spacing: 16) {
                if let onPrevious {
                    StepGuide22CapsuleButton(text: "上一步", icon: "arrow.left", iconLeading: true, action: onPrevious)
                }
                StepGuide22CapsuleButton(text: "下一步", icon: "arrow.right", iconLeading: false, action: onNext)
            }

            Spacer()
        }
        .padding(40)
    }
}

// MARK: - 上一步／下一步膠囊按鈕（複製自 `PreWorking22StepCapsuleButton`）

private struct StepGuide22CapsuleButton: View {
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
            .foregroundStyle(StepGuide_22.darkPurple)
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .background(Color(red: 0.90, green: 0.87, blue: 0.98))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 動作逐步指南（複製自 `PreWorking22GuideStep`／`PreWorking22GuidePage`）

/// 「動作逐步指南」內部的分頁。
private enum StepGuide22GuideStep {
    case ready
    case landing
    case ing

    var title: String {
        switch self {
        case .ready: "動作逐步指南\n1. 起始姿勢"
        case .landing: "動作逐步指南\n2. 向前跨步"
        case .ing: "動作逐步指南\n3. 推起回到起始位置"
        }
    }

    var bodyText: String {
        switch self {
        case .ready:
            "雙腳與肩同寬站立，保持挺胸抬頭的良好姿勢，並在整個動作過程中維持這個姿勢。"
        case .landing:
            "向前跨出一大步。從側面觀察，膝蓋與腳踝應呈一直線對齊，膝蓋不會過於前傾或後退。從正面觀察，腳踝與膝蓋也應呈一直線，膝蓋不會向內偏移。雙手可放在髖部，確認雙側髖部都朝向正前方，沒有偏向一側。"
        case .ing:
            "維持良好姿勢，利用前腳（跨出的那隻腿）發力，將身體推回起始站立姿勢。接著換左腿重複相同動作。"
        }
    }

    /// 對應示範圖 asset 名稱中間那段字樣（Exercise22SideView{stage}Left 之類）。
    /// 「起始姿勢」對應 Ready、「向前跨步」對應 Ing、「推起回到起始位置」對應 90。
    /// ⚠️ case 名稱與 asset 字樣錯開（`.landing` → "Ing"、`.ing` → "90"），是照抄 PreWorking_22，不是筆誤。
    var poseImageStage: String {
        switch self {
        case .ready: "Ready"
        case .landing: "Ing"
        case .ing: "90"
        }
    }

    var next: StepGuide22GuideStep? {
        switch self {
        case .ready: .landing
        case .landing: .ing
        case .ing: nil
        }
    }

    var previous: StepGuide22GuideStep? {
        switch self {
        case .ready: nil
        case .landing: .ready
        case .ing: .landing
        }
    }
}

private struct StepGuide22GuidePage: View {
    @State private var side: Int = 0
    @State private var guideStep: StepGuide22GuideStep = .ready
    /// 從第一頁「準備姿勢」再按上一步時，回到外層的「放置平板」頁。
    var onExitToPreviousStep: () -> Void = {}

    /// side = 0（左，含資料庫查無資料時的預設值）或 1（右），對應到示範圖 asset 名稱。
    private var sideViewImageName: String {
        let stage = guideStep.poseImageStage
        return side == 1 ? "Exercise22SideView\(stage)Right" : "Exercise22SideView\(stage)Left"
    }

    private var sideLabelText: String {
        "\(side == 1 ? "右" : "左")腳版本"
    }

    var body: some View {
        HStack(alignment: .center, spacing: 40) {
            VStack(alignment: .leading, spacing: 20) {
                Text(guideStep.title)
                    .font(.system(size: 40, weight: .heavy))
                    .foregroundStyle(StepGuide_22.darkPurple)
                    .lineSpacing(6)

                Text(guideStep.bodyText)
                    .font(.system(size: 20))
                    .foregroundStyle(Color.black.opacity(0.6))
                    .lineSpacing(6)
                    .frame(maxWidth: 320, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 180, alignment: .topLeading)

                HStack(spacing: 16) {
                    StepGuide22CapsuleButton(text: "上一步", icon: "arrow.left", iconLeading: true) {
                        if let previous = guideStep.previous {
                            guideStep = previous
                        } else {
                            onExitToPreviousStep()
                        }
                    }

                    // ⚠️ 與 PreWorking_22 的差異：最後一頁「推起回到起始位置」**沒有**下一步。
                    // PreWorking_22 在這裡會進「校正」，步驟解說沒有校正，所以按鈕直接不顯示；
                    // 要離開就按左上角叉叉。
                    if let next = guideStep.next {
                        StepGuide22CapsuleButton(text: "下一步", icon: "arrow.right", iconLeading: false) {
                            guideStep = next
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
                    .background(StepGuide_22.midPurple)

                // 只有側面圖，沒有側面／正面切換縮圖（比照 PreWorking_22）。
                StepGuide22PoseImageCard(imageName: sideViewImageName)
                    .frame(width: 500, height: 500)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            // 左／右腳版本跟著綁定裝置的 side 走，比照 PreWorking_22（只讀資料庫，不連藍牙）。
            side = DeviceViewModel().fetchAnySide() ?? 0
        }
    }
}

private struct StepGuide22PoseImageCard: View {
    let imageName: String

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
                .stroke(StepGuide_22.midPurple, lineWidth: 3)
        )
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }
}

#Preview {
    StepGuide_22()
}
