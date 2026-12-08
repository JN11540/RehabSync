import SwiftUI

// MARK: - 步驟解說：動作 12（登階運動）
//
// 從「步驟解說」頁點動作卡片進來（`DashboardStepGuide.swift` 的 `stepGuideDestinations`），
// 以 `fullScreenCover` 呈現。
//
// 流程：確認裝備齊全 → 準備踏板或凳子 → 放置平板 → 動作逐步指南（1. 準備姿勢 → 2. 向上登階 → 3. 下降回到起始位置）
//
// ⚠️ 與 StepGuide_2 的差異（都比照 PreWorking_12）：第 2 步是「準備踏板或凳子」（`StoolIcon`）；
// 逐步指南只有側面示範圖，沒有側面／正面切換縮圖。
//
// 🔴 這些畫面原本複製自 `PreWorking_12.swift`（`PreWorking12Step` 的前三步 ＋ `PreWorking12GuidePage`），
// 之後 PreWorking_12 已**移除**這四個步驟、改成直接從校正開始（preworking12-knee-plan.md §10）。
// **現在這裡是這些說明唯一的一份**——要改動作 12 的準備步驟或逐步指南文案，只改這裡。
//
// 刻意**沒有**放進來的部分：校正、動作測試、進遊戲、藍牙、`btVM` 相關的一切——
// 步驟解說只是看說明，不碰裝置。所以這一頁不需要 `BluetoothViewModel` 環境物件。
//
// ⚠️ 左上角的叉叉是隨時離開的方式（全螢幕呈現沒有系統返回鈕），內容再怎麼改都要保留。

/// 步驟解說的流程。比 `PreWorking12Step` 少了校正與動作測試。
private enum StepGuide12Step: Equatable {
    case equipment
    case stool
    case tablet
    case guide

    var title: String {
        switch self {
        case .equipment: "確認裝備齊全"
        case .stool: "準備踏板或凳子"
        case .tablet: "放置平板"
        case .guide: ""
        }
    }

    var subtitle: String {
        switch self {
        case .equipment: "請確認是否都已準備就緒"
        case .stool: "請先準備一階穩固的踏板或凳子"
        case .tablet: "請將平板放置於桌面上"
        case .guide: ""
        }
    }

    var next: StepGuide12Step? {
        switch self {
        case .equipment: .stool
        case .stool: .tablet
        case .tablet: .guide
        case .guide: nil
        }
    }

    var previous: StepGuide12Step? {
        switch self {
        case .equipment: nil
        case .stool: .equipment
        case .tablet: .stool
        case .guide: .tablet
        }
    }
}

struct StepGuide_12: View {
    @Environment(\.dismiss) private var dismiss
    @State private var step: StepGuide12Step = .equipment

    fileprivate static let darkPurple = Color(red: 0.30, green: 0.16, blue: 0.65)
    fileprivate static let midPurple = Color(red: 0.45, green: 0.35, blue: 0.85)

    var body: some View {
        ZStack(alignment: .topLeading) {
            Group {
                if step == .guide {
                    StepGuide12GuidePage(
                        onExitToPreviousStep: {
                            if let previous = step.previous { step = previous }
                        }
                    )
                } else {
                    HStack(spacing: 24) {
                        StepGuide12EquipmentPanel(step: step)
                            .frame(maxWidth: .infinity)

                        StepGuide12AboutPanel(
                            title: step.title,
                            subtitle: step.subtitle,
                            // 第一步再按「上一步」＝離開這一頁（比照 PreWorking_12）。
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

// MARK: - 左側圖片面板（複製自 `PreWorking12EquipmentPanel`，只留前三步）

private struct StepGuide12EquipmentPanel: View {
    let step: StepGuide12Step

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
                    StepGuide12EquipmentItem(label: "裝置連線了嗎？") {
                        StepGuide12BluetoothIcon()
                            .stroke(StepGuide_12.midPurple, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                            .frame(width: 60, height: 88)
                    }
                    StepGuide12EquipmentItem(label: "護膝穿戴了嗎？") {
                        Image("WearPadAndGearsIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: 180)
                    }
                }
                .padding(40)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .stool:
                Image("StoolIcon")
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

private struct StepGuide12EquipmentItem<Icon: View>: View {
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
                .foregroundStyle(StepGuide_12.darkPurple)
        }
    }
}

/// 藍牙標誌（SF Symbols 沒有官方藍牙圖示，改用路徑手繪經典的藍牙符文外形）。複製自 `PreWorking_12.swift` 的 `BluetoothIcon12`。
private struct StepGuide12BluetoothIcon: Shape {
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

// MARK: - 右側說明面板（複製自 `PreWorking12AboutPanel`）

private struct StepGuide12AboutPanel: View {
    let title: String
    let subtitle: String
    var onPrevious: (() -> Void)? = nil
    var onNext: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Spacer()

            Text(title)
                .font(.system(size: 40, weight: .heavy))
                .foregroundStyle(StepGuide_12.darkPurple)

            Text(subtitle)
                .font(.system(size: 25))
                .foregroundStyle(Color.black.opacity(0.75))
                .lineSpacing(8)
                .padding(.leading, 16)
                .background(alignment: .leading) {
                    Rectangle()
                        .fill(StepGuide_12.midPurple)
                        .frame(width: 4)
                }

            HStack(spacing: 16) {
                if let onPrevious {
                    StepGuide12CapsuleButton(text: "上一步", icon: "arrow.left", iconLeading: true, action: onPrevious)
                }
                StepGuide12CapsuleButton(text: "下一步", icon: "arrow.right", iconLeading: false, action: onNext)
            }

            Spacer()
        }
        .padding(40)
    }
}

// MARK: - 上一步／下一步膠囊按鈕（複製自 `PreWorking12StepCapsuleButton`）

private struct StepGuide12CapsuleButton: View {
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
            .foregroundStyle(StepGuide_12.darkPurple)
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .background(Color(red: 0.90, green: 0.87, blue: 0.98))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 動作逐步指南（複製自 `PreWorking12GuideStep`／`PreWorking12GuidePage`）

/// 「動作逐步指南」內部的分頁。
private enum StepGuide12GuideStep {
    case ready
    case ing
    case stair

    var title: String {
        switch self {
        case .ready: "動作逐步指南\n1. 準備姿勢"
        case .ing: "動作逐步指南\n2. 向上登階"
        case .stair: "動作逐步指南\n3. 下降回到起始位置"
        }
    }

    var bodyText: String {
        switch self {
        case .ready:
            "雙腳站立於台階前，約與髖部同寬，腳尖朝向正前方，與台階保持數吋距離。抬起一腳，將整隻腳掌完全踏上台階，確保腳跟沒有懸空。從正面觀察，髖、膝、腳踝應呈一直線對齊。"
        case .ing:
            "利用前腳（踏在台階上的那隻腳）發力，將身體驅動向上，同時保持軀幹直立、姿勢良好，避免身體前傾。"
        case .stair:
            "登上台階後，將剛抬起的那隻腳放下，並以受控的方式緩慢下降，全程維持良好姿勢。重複此動作，換腿進行，完成所需的組數與次數。"
        }
    }

    /// 對應示範圖 asset 名稱中間那段字樣（Exercise12SideView{stage}Left 之類）。
    var poseImageStage: String {
        switch self {
        case .ready: "Ready"
        case .ing: "Ing"
        case .stair: "Stair"
        }
    }

    var next: StepGuide12GuideStep? {
        switch self {
        case .ready: .ing
        case .ing: .stair
        case .stair: nil
        }
    }

    var previous: StepGuide12GuideStep? {
        switch self {
        case .ready: nil
        case .ing: .ready
        case .stair: .ing
        }
    }
}

private struct StepGuide12GuidePage: View {
    @State private var side: Int = 0
    @State private var guideStep: StepGuide12GuideStep = .ready
    /// 從第一頁「準備姿勢」再按上一步時，回到外層的「放置平板」頁。
    var onExitToPreviousStep: () -> Void = {}

    /// side = 0（左，含資料庫查無資料時的預設值）或 1（右），對應到示範圖 asset 名稱。
    private var sideViewImageName: String {
        let stage = guideStep.poseImageStage
        return side == 1 ? "Exercise12SideView\(stage)Right" : "Exercise12SideView\(stage)Left"
    }

    private var sideLabelText: String {
        "\(side == 1 ? "右" : "左")腳版本"
    }

    var body: some View {
        HStack(alignment: .center, spacing: 40) {
            VStack(alignment: .leading, spacing: 20) {
                Text(guideStep.title)
                    .font(.system(size: 40, weight: .heavy))
                    .foregroundStyle(StepGuide_12.darkPurple)
                    .lineSpacing(6)

                Text(guideStep.bodyText)
                    .font(.system(size: 20))
                    .foregroundStyle(Color.black.opacity(0.6))
                    .lineSpacing(6)
                    .frame(maxWidth: 320, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 180, alignment: .topLeading)

                HStack(spacing: 16) {
                    StepGuide12CapsuleButton(text: "上一步", icon: "arrow.left", iconLeading: true) {
                        if let previous = guideStep.previous {
                            guideStep = previous
                        } else {
                            onExitToPreviousStep()
                        }
                    }

                    // ⚠️ 與 PreWorking_12 的差異：最後一頁「下降回到起始位置」**沒有**下一步。
                    // PreWorking_12 在這裡會進「校正」，步驟解說沒有校正，所以按鈕直接不顯示；
                    // 要離開就按左上角叉叉。
                    if let next = guideStep.next {
                        StepGuide12CapsuleButton(text: "下一步", icon: "arrow.right", iconLeading: false) {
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
                    .background(StepGuide_12.midPurple)

                // 只有側面圖，沒有側面／正面切換縮圖（比照 PreWorking_12）。
                StepGuide12PoseImageCard(imageName: sideViewImageName)
                    .frame(width: 500, height: 500)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            // 左／右腳版本跟著綁定裝置的 side 走，比照 PreWorking_12（只讀資料庫，不連藍牙）。
            side = DeviceViewModel().fetchAnySide() ?? 0
        }
    }
}

private struct StepGuide12PoseImageCard: View {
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
                .stroke(StepGuide_12.midPurple, lineWidth: 3)
        )
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }
}

#Preview {
    StepGuide_12()
}
