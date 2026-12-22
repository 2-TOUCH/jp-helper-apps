import SwiftUI

struct PaywallView: View {
    @EnvironmentObject private var pro: ProStore
    @Environment(\.dismiss) private var dismiss
    let title: String
    let features: [String]

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(Color.accentColor)
                Text(title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(features, id: \.self) { f in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark").foregroundStyle(Color.accentColor)
                            Text(f)
                        }
                    }
                }
                .frame(maxWidth: 340, alignment: .leading)
                Text("App 内課金 ・ 買い切り")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button {
                    Task {
                        await pro.purchase()
                        if pro.isPro { dismiss() }
                    }
                } label: {
                    Text(pro.isPro ? "購入済み" : "購入する（\(pro.priceText)）")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .disabled(pro.busy || pro.isPro)
                Button("購入を復元") {
                    Task {
                        await pro.restore()
                        if pro.isPro { dismiss() }
                    }
                }
                .disabled(pro.busy)
                if let m = pro.message {
                    Text(m)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }
                #if DEBUG
                Button("DEBUG アンロック") {
                    pro.unlock()
                    dismiss()
                }
                .font(.footnote)
                #endif
                Spacer()
                Button("あとで") { dismiss() }
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .task { await pro.load() }
        }
    }
}
