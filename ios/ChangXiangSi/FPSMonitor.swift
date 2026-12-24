import SwiftUI
import QuartzCore

/// 临时帧率监测：用 CADisplayLink 统计真实回调帧率（确认 ProMotion 120Hz / 掉帧）。
/// 验收完成后可整体删除本文件及 RootView 中的引用。
final class FPSMonitor: ObservableObject {
    @Published var fps: Double = 0

    private var link: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0
    private var frames = 0
    private var elapsed: CFTimeInterval = 0

    func start() {
        guard link == nil else { return }
        let displayLink = CADisplayLink(target: self, selector: #selector(tick(_:)))
        // 仅作为高刷提示；实际上限由设备与 Info.plist 的 CADisableMinimumFrameDurationOnPhone 决定
        displayLink.preferredFrameRateRange = CAFrameRateRange(
            minimum: 60, maximum: 120, preferred: 120)
        displayLink.add(to: .main, forMode: .common)
        link = displayLink
    }

    @objc private func tick(_ displayLink: CADisplayLink) {
        if lastTimestamp == 0 {
            lastTimestamp = displayLink.timestamp
            return
        }
        let delta = displayLink.timestamp - lastTimestamp
        lastTimestamp = displayLink.timestamp
        elapsed += delta
        frames += 1
        if elapsed >= 0.5 {
            fps = Double(frames) / elapsed
            elapsed = 0
            frames = 0
        }
    }
}

struct FPSBadge: View {
    let fps: Double

    private var color: Color {
        if fps >= 100 { return Color(hex: 0x12965C) }
        if fps >= 55 { return Color(hex: 0xD9931F) }
        return Color(hex: 0xE05A52)
    }

    var body: some View {
        Text("\(Int(fps.rounded())) Hz")
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.ultraThinMaterial, in: Capsule())
            .allowsHitTesting(false)
    }
}
