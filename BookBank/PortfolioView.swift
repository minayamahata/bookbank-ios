import SwiftUI
import Charts

private let rakutenAppId = "1011909627413951348"  // ★ TODO: 置き換え


struct PortfolioView: View {

    @EnvironmentObject var model: BookBankModel

    // 表示中の年（初期値は今年）
    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())

    // 現在選択中の年のサマリー（冊数 & 金額）
    private var currentYearSummary: (count: Int, amount: Int) {
        model.yearlySummary(for: selectedYear)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {

                // MARK: Section 1：年別 12ヶ月インフロー
                VStack(alignment: .leading, spacing: 24) {

                    // 年切替ヘッダー（← 2025年 →）
                    HStack {
                        Button {
                            selectedYear -= 1
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Text("\(selectedYear)年")
                            .font(.headline)

                        Spacer()

                        Button {
                            selectedYear += 1
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .buttonStyle(.plain)
                    }

                    // 年別サマリー
                    VStack(alignment: .leading, spacing: 4) {
                        Text("月別インフロー")
                            .font(.headline)

                        HStack(spacing: 12) {
                            Text("\(currentYearSummary.count) 冊")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            Text("合計：¥\(currentYearSummary.amount)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }

                    YearlyInflowChartView(
                        data: model.monthlyInflow(forYear: selectedYear)
                    )
                    .frame(height: 220)
                    .background(Color(.systemBackground))
                }

                // MARK: Section 2：残高の推移（選択年の12ヶ月）
                VStack(alignment: .leading, spacing: 12) {
                    Text("残高の推移")
                        .font(.headline)

                    YearlyBalanceChartView(
                        data: model.yearlyBalance(forYear: selectedYear)
                    )
                    .frame(height: 200)
                    .background(Color(.systemBackground))
                }

                // MARK: Section 3：資産配分（ジャンル）
                VStack(alignment: .leading, spacing: 12) {
                    Text("資産配分（ジャンル）")
                        .font(.headline)

                    AllocationPieChartView(data: model.allocationByGenre)
                        .frame(minHeight: 220)
                        .background(Color(.systemBackground))
                }

                // MARK: Section 4：今月のパフォーマンス
                VStack(alignment: .leading, spacing: 12) {
                    Text("今月のパフォーマンス")
                        .font(.headline)

                    MonthlyPerformanceView(performance: model.thisMonthPerformance)
                }

            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
        .navigationTitle("ポートフォリオ")
        .task {
            // 初回だけジャンル名を解決
            await model.refreshGenreNames(applicationId: rakutenAppId)
        }
    }
}

// MARK: - 年別 12ヶ月インフロー（棒＋線グラフ）

struct YearlyInflowChartView: View {
    let data: [MonthlyInflowPoint]   // ← BookBankModel. は付けない

    var body: some View {
        if data.isEmpty {
            Text("まだデータがありません")
                .font(.footnote)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        } else {

            // 金額と冊数の最大値を取得してスケールを合わせる
            let maxAmount = data.map { $0.amount }.max() ?? 1
            let maxCount  = data.map { $0.count  }.max() ?? 1
            let scale     = maxCount == 0 ? 1.0 : Double(maxAmount) / Double(maxCount)

            Chart(data) { point in
                // 金額：バー
                BarMark(
                    x: .value("月", point.label),
                    y: .value("金額", point.amount)
                )
                .foregroundStyle(Color.blue)

                // 冊数：ライン（金額スケールに合わせて拡大）
                LineMark(
                    x: .value("月", point.label),
                    y: .value("冊数(スケール)", Double(point.count) * scale)
                )
                .interpolationMethod(.monotone)
                .symbol(Circle().strokeBorder(lineWidth: 1.5))
                .foregroundStyle(Color.gray)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }
            // X軸（フォント 7pt）
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 12)) { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel()
                        .font(.system(size: 7))
                }
            }
            // Y軸（フォント 7pt）
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel()
                        .font(.system(size: 7))
                }
            }
        }
    }
}

// MARK: - 年別 12ヶ月「残高の推移」（棒＋線グラフ）

struct YearlyBalanceChartView: View {
    let data: [MonthlyBalancePoint]   // ← これも素の名前

    var body: some View {
        if data.isEmpty {
            Text("まだデータがありません")
                .font(.footnote)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {

            // 金額と冊数の最大値を取得してスケールを合わせる
            let maxAmount = data.map { $0.amount }.max() ?? 1
            let maxCount  = data.map { $0.count  }.max() ?? 1
            let scale     = maxCount == 0 ? 1.0 : Double(maxAmount) / Double(maxCount)

            Chart(data) { point in
                // 残高（金額）：バー
                BarMark(
                    x: .value("月", point.label),
                    y: .value("残高", point.amount)
                )
                .foregroundStyle(Color.blue)

                // 残高（冊数）：ライン（金額スケールに合わせて拡大）
                LineMark(
                    x: .value("月", point.label),
                    y: .value("冊数(スケール)", Double(point.count) * scale)
                )
                .interpolationMethod(.monotone)
                .symbol(Circle().strokeBorder(lineWidth: 1.5))
                .foregroundStyle(Color.gray)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }
            // X軸：12ヶ月（フォント 7pt）
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 12)) { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel()
                        .font(.system(size: 7))
                }
            }
            // Y軸：残高（フォント 7pt）
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel()
                        .font(.system(size: 7))
                }
            }
        }
    }
}

// MARK: - 資産配分（円グラフ）

struct AllocationPieChartView: View {
    let data: [AllocationSlice]   // label / value / color を持っている前提

    var body: some View {
        if data.isEmpty {
            Text("まだデータがありません")
                .font(.footnote)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            let total = data.reduce(0) { $0 + $1.value }

            // ラベルごとにユニークリストを作っておく
            let uniqueSlices: [AllocationSlice] = {
                var seen = Set<String>()
                var result: [AllocationSlice] = []
                for slice in data {
                    if !seen.contains(slice.label) {
                        seen.insert(slice.label)
                        result.append(slice)
                    }
                }
                return result
            }()

            VStack(spacing: 12) {

                // 🍩 ドーナツ部分
                ZStack {
                    Chart(data) { slice in
                        SectorMark(
                            angle: .value("金額", slice.value),
                            innerRadius: .ratio(0.6),
                            angularInset: 1.5
                        )
                        .foregroundStyle(slice.color)   // ← ジャンル固定カラー
                    }
                    .chartLegend(.hidden)
                    .chartXAxis(.hidden)
                    .chartYAxis(.hidden)

                    // 中央サマリ
                    VStack(spacing: 4) {
                        Text("\(data.count) ジャンル")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)

                        Text("¥\(total)")
                            .font(.system(size: 12, weight: .semibold))
                    }
                }
                .frame(height: 220)   // ここでチャート部分の高さを決める

                // 🎨 自前レジェンド（2列グリッド＋スクロール）
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), alignment: .leading),
                            GridItem(.flexible(), alignment: .leading)
                        ],
                        alignment: .leading,
                        spacing: 8
                    ) {
                        ForEach(uniqueSlices) { slice in
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(slice.color)
                                    .frame(width: 8, height: 8)

                                Text(slice.label)
                                    .font(.caption2)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                .frame(maxHeight: 80) // ここで凡例の高さを制限（多くてもスクロール）
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}

// MARK: - 今月のパフォーマンス

struct MonthlyPerformanceView: View {
    let performance: (count: Int, amount: Int)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text("\(performance.count)")
                    .font(.system(size: 32, weight: .bold))

                Text("冊登録")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Text("今月のインフロー：¥\(performance.amount)")
                .font(.subheadline)

            GeometryReader { geo in
                let maxWidth = geo.size.width
                let ratio = min(1.0, CGFloat(max(performance.count, 0)) / 10.0)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 6)

                    Capsule()
                        .fill(Color.accentColor.opacity(0.8))
                        .frame(width: maxWidth * ratio, height: 6)
                }
            }
            .frame(height: 10)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

#Preview {
    NavigationStack {
        PortfolioView()
            .environmentObject(BookBankModel())
    }
}
