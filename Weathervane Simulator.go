package main

import (
	"fmt"
	"math"
	"math/rand"
	"strings"
	"time"
)

// 角度を -180 ~ 180 の範囲に正規化（最短回転方向を求めるため）
func normalizeAngle(angle float64) float64 {
	for angle > 180 {
		angle -= 360
	}
	for angle < -180 {
		angle += 360
	}
	return angle
}

func getCompassDirection(deg float64) string {
	dirs := []string{"N", "NE", "E", "SE", "S", "SW", "W", "NW"}
	idx := int(math.Round(math.Mod(deg+360, 360)/45.0)) % 8
	return dirs[idx]
}

func main() {
	currentAngle := 0.0 // 風見鶏の現在の角度
	velocity := 0.0     // 角速度
	windAngle := 90.0   // 風向き（吹いてくる方向）
	windSpeed := 5.0    // 風速 (m/s)

	ticker := time.NewTicker(100 * time.Millisecond)
	defer ticker.Stop()

	fmt.Println("🐓 風見鶏シミュレーター (Ctrl+C で終了)")

	for i := 0; i < 150; i++ {
		<-ticker.C

		// 10ステップごとに風向きと風速をランダムに変化
		if i%25 == 0 {
			windAngle = rand.Float64() * 360
			windSpeed = 2.0 + rand.Float64()*10.0
		}

		// 微風による細かな揺らぎ
		gust := (rand.Float64() - 0.5) * windSpeed * 1.5
		target := windAngle + gust

		// バネ・ダンパーモデルによる回転計算
		diff := normalizeAngle(target - currentAngle)
		springForce := diff * (0.02 * windSpeed) // 風速が強いほど素早く向く
		velocity = (velocity + springForce) * 0.82 // 減衰（空気抵抗・摩擦）
		currentAngle = math.Mod(currentAngle+velocity+360, 360)

		// 視覚化バーの描画
		pos := int((currentAngle / 360.0) * 40)
		bar := strings.Repeat("-", pos) + "🐓" + strings.Repeat("-", 40-pos)

		fmt.Printf("\r風向き: %5.1f°(%2s) 風速:%4.1fm/s | 鶏の向き: %5.1f°(%2s) [%s]",
			windAngle, getCompassDirection(windAngle), windSpeed,
			currentAngle, getCompassDirection(currentAngle), bar)
	}
	fmt.Println("\nシミュレーション終了")
}
