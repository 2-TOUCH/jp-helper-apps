import SwiftUI
import UIKit

struct TempoEntry: Codable, Identifiable {
    var id: UUID = UUID()
    var bpm: Double
    var at: Date = Date()
}

@main
struct TempoMeasureApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.tempomeasure.pro")

    var body: some Scene {
        WindowGroup {
            TempoView().environmentObject(pro)
        }
    }
}

struct TempoView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeSavesUsed") private var freeSavesUsed = 0
    @AppStorage("tempoHistoryJSON") private var historyJSON = ""

    @State private var tapTimes: [Date] = []
    @State private var bpm: Double?
    @State private var showPaywall = false
    @State private var statusMessage: String?
    @State private var pulse = false

    private var history: [TempoEntry] {
        guard let data = historyJSON.data(using: .utf8),
              let items = try? JSONDecoder().decode([TempoEntry].self, from: data) else {
            return []
        }
        return items
    }

    private var bpmText: String {
        guard let bpm else { return "—" }
        return String(format: "%.1f", bpm)
    }

    private var intervalText: String {
        guard let bpm, bpm > 0 else { return "曲に合わせてタップ" }
        return String(format: "平均 %.2f 秒間隔", 60.0 / bpm)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 8) {
                        Image(systemName: "metronome")
                            .font(.system(size: 44))
                            .foregroundStyle(Color.accentColor)
                        Text("曲 テンポ 測定")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text("曲に合わせて一定の間隔でタップすると、テンポ（BPM）を測定できます。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 6) {
                        Text(bpmText)
                            .font(.system(size: 86, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        Text("BPM")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        Text("\(tapTimes.count) 回タップ ・ \(intervalText)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color(.secondarySystemBackground)))

                    Button {
                        registerTap()
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 34))
                            Text("タップ")
                                .font(.title2.bold())
                        }
                        .frame(maxWidth: .infinity, minHeight: 150)
                    }
                    .buttonStyle(.borderedProminent)
                    .scaleEffect(pulse ? 0.97 : 1.0)
                    .animation(.easeOut(duration: 0.08), value: pulse)

                    HStack(spacing: 12) {
                        Button {
                            resetTaps()
                        } label: {
                            Label("リセット", systemImage: "arrow.counterclockwise")
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.bordered)
                        .disabled(tapTimes.isEmpty && bpm == nil)

                        Button {
                            saveResult()
                        } label: {
                            Label("記録を保存", systemImage: "square.and.arrow.down")
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.bordered)
                        .disabled(bpm == nil)
                    }

                    if let statusMessage {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.green)
                            .multilineTextAlignment(.center)
                    }

                    if !history.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("保存した記録")
                                    .font(.headline)
                                Spacer()
                                Button("すべて消去") {
                                    historyJSON = ""
                                }
                                .font(.caption)
                            }
                            ForEach(history) { entry in
                                HStack {
                                    Text(String(format: "%.1f BPM", entry.bpm))
                                        .font(.subheadline.monospacedDigit().bold())
                                    Spacer()
                                    Text(entry.at.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Color(.secondarySystemBackground)))
                            }
                        }
                    }

                    Text("3秒以上間隔が空くと自動で最初から数え直します。保存できる記録は最新20件まで。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(22)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showPaywall = true
                    } label: {
                        Image(systemName: "crown")
                    }
                    .accessibilityLabel("Pro")
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(
                    title: "曲 テンポ 測定 Pro",
                    features: [
                        "測定結果の保存回数無制限",
                        "広告なし・端末内だけで処理",
                        "今後の機能も追加費用なし",
                    ]
                )
                .environmentObject(pro)
            }
        }
    }

    private func registerTap() {
        let now = Date()
        if let last = tapTimes.last {
            let gap = now.timeIntervalSince(last)
            if gap > 2.5 || gap < 0.12 {
                tapTimes = [now]
                bpm = nil
                tapTimes = [now]
            } else {
                tapTimes.append(now)
                if tapTimes.count > 12 {
                    tapTimes.removeFirst(tapTimes.count - 12)
                }
            }
        } else {
            tapTimes = [now]
        }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        pulse = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            pulse = false
        }
        recompute()
    }

    private func recompute() {
        guard tapTimes.count >= 2 else {
            bpm = nil
            return
        }
        var intervals: [Double] = []
        for i in 1..<tapTimes.count {
            let d = tapTimes[i].timeIntervalSince(tapTimes[i - 1])
            if d >= 0.12 && d <= 2.5 {
                intervals.append(d)
            }
        }
        guard !intervals.isEmpty else {
            bpm = nil
            return
        }
        intervals.sort()
        let trimmed: [Double]
        if intervals.count >= 4 {
            trimmed = Array(intervals.dropFirst().dropLast())
        } else {
            trimmed = intervals
        }
        let avg = trimmed.reduce(0, +) / Double(trimmed.count)
        guard avg > 0 else {
            bpm = nil
            return
        }
        bpm = 60.0 / avg
    }

    private func resetTaps() {
        tapTimes = []
        bpm = nil
        statusMessage = nil
    }

    private func saveResult() {
        guard let bpm else { return }
        if !pro.isPro && freeSavesUsed >= 1 {
            showPaywall = true
            return
        }
        var items = history
        items.insert(TempoEntry(bpm: bpm), at: 0)
        if items.count > 20 {
            items = Array(items.prefix(20))
        }
        if let data = try? JSONEncoder().encode(items), let json = String(data: data, encoding: .utf8) {
            historyJSON = json
        }
        if !pro.isPro { freeSavesUsed += 1 }
        statusMessage = "記録を保存しました。"
    }
}
