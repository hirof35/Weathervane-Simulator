import SwiftUI

struct WeathervaneSimulatorView: View {
    @State private var currentAngle: Double = 0.0
    @State private var velocity: Double = 0.0
    @State private var windAngle: Double = 45.0
    @State private var windSpeed: Double = 6.0
    
    // 60FPSのシミュレーションタイマー
    let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 30) {
            Text("🐓 風見鶏シミュレーター")
                .font(.title2.bold())
            
            // コンパスと風見鶏の描画エリア
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 4)
                    .frame(width: 240, height: 240)
                
                // 方位表記
                VStack {
                    Text("N").bold().foregroundColor(.red)
                    Spacer()
                    Text("S").bold()
                }.frame(height: 220)
                
                HStack {
                    Text("W").bold()
                    Spacer()
                    Text("E").bold()
                }.frame(width: 220)
                
                // 風向きを示す矢印（背景）
                Image(systemName: "arrow.down")
                    .font(.system(size: 30))
                    .foregroundColor(.blue.opacity(0.4))
                    .offset(y: -90)
                    .rotationEffect(.degrees(windAngle))
                
                // 風見鶏本体
                VStack(spacing: 0) {
                    Image(systemName: "bird.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.orange)
                    Rectangle()
                        .fill(Color.primary)
                        .frame(width: 4, height: 80)
                }
                .rotationEffect(.degrees(currentAngle))
            }
            
            // ステータス表示
            Text(String(format: "鶏の向き: %.1f° / 風向き: %.1f°", currentAngle, windAngle))
                .monospacedDigit()
            
            // コントロールパネル
            VStack(alignment: .leading) {
                Text("風向き: \(Int(windAngle))°")
                Slider(value: $windAngle, in: 0...360)
                
                Text(String(format: "風速: %.1f m/s", windSpeed))
                Slider(value: $windSpeed, in: 0...20)
            }
            .padding(.horizontal, 40)
        }
        .onReceive(timer) { _ in
            updatePhysics()
        }
    }
    
    private func updatePhysics() {
        // 風がほぼ無風なら動かない
        guard windSpeed > 0.2 else { return }
        
        let gust = Double.random(in: -1.0...1.0) * windSpeed * 0.8
        var diff = (windAngle + gust - currentAngle).truncatingRemainder(dividingBy: 360)
        if diff > 180 { diff -= 360 }
        if diff < -180 { diff += 360 }
        
        let springForce = diff * (0.005 * windSpeed)
        velocity = (velocity + springForce) * 0.92
        currentAngle = (currentAngle + velocity + 360).truncatingRemainder(dividingBy: 360)
    }
}
