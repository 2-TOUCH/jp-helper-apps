import SwiftUI
import UIKit

@main
struct PixelRulerApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.pixelruler.pro")

    var body: some Scene {
        WindowGroup {
            PixelRulerView().environmentObject(pro)
        }
    }
}

struct PixelRulerView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0
    @Environment(\.displayScale) private var displayScale

    @State private var pointA = CGPoint(x: 110, y: 230)
    @State private var pointB = CGPoint(x: 290, y: 420)
    @State private var showPaywall = false
    @State private var errorMessage: String?
    @State private var statusMessage: String?

    private var pointDistance: CGFloat {
        let dx = pointB.x - pointA.x
        let dy = pointB.y - pointA.y
        return sqrt(dx * dx + dy * dy)
    }

    private var distanceText: String {
        let pts = pointDistance
        let px = pts * displayScale
        return String(format: "%.1f px  (%.1f pt)", px, pts)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                    ZStack(alignment: .topLeading) {
                        rulerCanvas(width: w, height: h)
                            .contentShape(Rectangle())
                        handle(at: pointA)
                        handle(at: pointB)
                    }
                    .coordinateSpace(name: "ruler")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
            }
            .navigationTitle("ピクセル 定規")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showPaywall = true
                    } label: {
                        Image(systemName: "crown")
                    }
                    .accessibilityLabel("Pro")
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("コピー") { copyResult() }
                    Button("リセット") {
                        pointA = CGPoint(x: 110, y: 230)
                        pointB = CGPoint(x: 290, y: 420)
                    }
                    .font(.footnote)
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(
                    title: "ピクセル 定規 Pro",
                    features: [
                        "測定値のコピー回数が無制限",
                        "広告なし・端末内だけで処理",
                        "今後の機能も追加費用なし",
                    ]
                )
                .environmentObject(pro)
            }
            .overlay(alignment: .bottom) {
                VStack(spacing: 4) {
                    Text(distanceText)
                        .font(.title3.monospacedDigit().bold())
                    Text("2つのハンドルをドラッグして長さを測定　画面倍率: \(String(format: "%.1fx", displayScale))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let errorMessage {
                        Text(errorMessage).font(.caption).foregroundStyle(.red)
                    }
                    if let statusMessage {
                        Text(statusMessage).font(.caption).foregroundStyle(.green)
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                .padding(.bottom, 10)
            }
        }
    }

    private func rulerCanvas(width: CGFloat, height: CGFloat) -> some View {
        Canvas { context, size in
            // Rulers along the top and left edges, with ticks in screen points.
            // Labels show pixels (points x display scale) so measurements read in px.
            let topBand: CGFloat = 26
            let leftBand: CGFloat = 26
            let tickColor = Color.primary.opacity(0.7)

            // Top ruler
            var topPath = Path()
            topPath.move(to: CGPoint(x: leftBand, y: 0))
            topPath.addLine(to: CGPoint(x: leftBand, y: topBand))
            topPath.move(to: CGPoint(x: leftBand, y: topBand))
            topPath.addLine(to: CGPoint(x: size.width, y: topBand))
            var x = leftBand
            while x <= size.width {
                let i = Int((x - leftBand).rounded())
                let len: CGFloat = i % 50 == 0 ? 16 : (i % 10 == 0 ? 11 : 6)
                topPath.move(to: CGPoint(x: x, y: topBand))
                topPath.addLine(to: CGPoint(x: x, y: topBand - len))
                x += 5
            }
            context.stroke(topPath, with: .color(tickColor), lineWidth: 1)

            // Vertical ruler
            var leftPath = Path()
            leftPath.move(to: CGPoint(x: 0, y: leftBand))
            leftPath.addLine(to: CGPoint(x: leftBand, y: leftBand))
            leftPath.move(to: CGPoint(x: leftBand, y: leftBand))
            leftPath.addLine(to: CGPoint(x: leftBand, y: size.height))
            var y = leftBand
            while y <= size.height {
                let i = Int((y - leftBand).rounded())
                let len: CGFloat = i % 50 == 0 ? 16 : (i % 10 == 0 ? 11 : 6)
                leftPath.move(to: CGPoint(x: leftBand, y: y))
                leftPath.addLine(to: CGPoint(x: leftBand - len, y: y))
                y += 5
            }
            context.stroke(leftPath, with: .color(tickColor), lineWidth: 1)

            // Labels every 50 pt in pixels.
            var lx: CGFloat = leftBand
            while lx <= size.width {
                let px = Int(((lx - leftBand) * displayScale).rounded())
                let text = Text("\(px)").font(.system(size: 9)).foregroundColor(.secondary)
                context.draw(text, at: CGPoint(x: lx, y: topBand + 11))
                lx += 50
            }
            var ly: CGFloat = leftBand
            while ly <= size.height {
                let px = Int(((ly - leftBand) * displayScale).rounded())
                let text = Text("\(px)").font(.system(size: 9)).foregroundColor(.secondary)
                context.draw(text, at: CGPoint(x: leftBand + 14, y: ly))
                ly += 50
            }

            // Measurement line
            var line = Path()
            line.move(to: pointA)
            line.addLine(to: pointB)
            context.stroke(line, with: .color(.accentColor), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))

            // Midpoint label
            let mid = CGPoint(x: (pointA.x + pointB.x) / 2, y: (pointA.y + pointB.y) / 2)
            let label = Text(String(format: "%.1f px", pointDistance * displayScale))
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.accentColor)
            context.draw(label, at: CGPoint(x: mid.x, y: mid.y - 14))
        }
        .frame(width: width, height: height)
    }

    private func handle(at point: CGPoint) -> some View {
        Circle()
            .fill(Color.accentColor)
            .frame(width: 28, height: 28)
            .overlay(Circle().stroke(Color.white, lineWidth: 2))
            .position(point)
            .gesture(
                DragGesture(coordinateSpace: .named("ruler"))
                    .onChanged { value in
                        if point == pointA {
                            pointA = value.location
                        } else {
                            pointB = value.location
                        }
                        statusMessage = nil
                    }
            )
    }

    private func copyResult() {
        if !pro.isPro && freeExportsUsed >= 1 {
            showPaywall = true
            return
        }
        UIPasteboard.general.string = distanceText
        if !pro.isPro { freeExportsUsed += 1 }
        errorMessage = nil
        statusMessage = "測定値をコピーしました。"
    }
}
