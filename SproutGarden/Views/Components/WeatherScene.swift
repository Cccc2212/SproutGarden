import SwiftUI

// MARK: - Garden sky
// Sun, drifting clouds, rain and thunder, based on today's check-in.
// Stressed = heavy rain with thunder, Down = light drizzle and mist, Tired = heavy clouds.
// Usage: WeatherLayer(weather: appState.todaysWeather)   // inside the garden scene

struct WeatherLayer: View {
    var weather: Weather
    /// Where the rain hits the ground, as a share of the height.
    var ground: CGFloat = 0.8

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                let size = geo.size
                ZStack {
                    if weather == .rain {
                        // Storm light: darker at the top
                        LinearGradient(colors: [Color.black.opacity(0.18), .clear], startPoint: .top, endPoint: .center)
                    }

                    if weather.showsSun {
                        sun(t)
                            .position(x: size.width - 58, y: 62)
                    }

                    ForEach(Array(clouds.enumerated()), id: \.offset) { index, cloud in
                        cloudShape(width: cloud.width)
                            .position(
                                x: drift(start: cloud.x, speed: cloud.speed, width: cloud.width, in: size.width, t: t),
                                y: cloud.y + CGFloat(sin(t * 0.6 + Double(index))) * 2
                            )
                    }

                    if weather == .rain || weather == .quiet {
                        Canvas { ctx, canvasSize in
                            drawRain(in: &ctx, size: canvasSize, t: t)
                        }
                    }

                    if weather == .quiet {
                        LinearGradient(colors: [.clear, Color.white.opacity(0.35)], startPoint: .center, endPoint: .bottom)
                    }

                    if weather == .rain {
                        let flash = thunderFlash(t)
                        Color.white.opacity(flash * 0.4)
                        Bolt()
                            .fill(Color(sproutHex: 0xFFF3B0))
                            .frame(width: 24, height: 54)
                            .position(x: size.width * boltX(t), y: 124)
                            .opacity(flash)
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Sun

    private func sun(_ t: Double) -> some View {
        let strength = weather == .partly ? 0.6 : 0.95
        return ZStack {
            ForEach(0..<8, id: \.self) { ray in
                Capsule()
                    .fill(Color(sproutHex: 0xF7D774).opacity(strength * 0.6))
                    .frame(width: 4, height: 14)
                    .offset(y: -44)
                    .rotationEffect(.degrees(Double(ray) * 45 + t * 8))
            }
            Circle()
                .fill(Color(sproutHex: 0xF7D774).opacity(0.25))
                .frame(width: 86, height: 86)
                .scaleEffect(1 + 0.04 * sin(t * 1.4))
            Circle()
                .fill(Color(sproutHex: 0xF7D774).opacity(strength))
                .frame(width: 54, height: 54)
        }
    }

    // MARK: Clouds

    private struct CloudSpec { var x: Double; var y: CGFloat; var width: CGFloat; var speed: Double }

    private var clouds: [CloudSpec] {
        switch weather {
        case .sunny: return []
        case .neutral, .soft: return [CloudSpec(x: 0.25, y: 70, width: 96, speed: 6)]
        case .partly: return [CloudSpec(x: 0.2, y: 76, width: 116, speed: 7), CloudSpec(x: 0.7, y: 104, width: 88, speed: 10)]
        case .overcast, .quiet:
            return [CloudSpec(x: 0.1, y: 62, width: 140, speed: 5),
                    CloudSpec(x: 0.55, y: 88, width: 124, speed: 8),
                    CloudSpec(x: 0.9, y: 58, width: 110, speed: 6)]
        case .rain:
            return [CloudSpec(x: 0.05, y: 56, width: 160, speed: 9),
                    CloudSpec(x: 0.45, y: 80, width: 150, speed: 12),
                    CloudSpec(x: 0.85, y: 60, width: 140, speed: 10)]
        }
    }

    private var cloudColor: Color {
        switch weather {
        case .rain: return Color(sproutHex: 0x7D8896)
        case .overcast, .quiet: return Color(sproutHex: 0xC4CCD4)
        default: return .white
        }
    }

    /// Slides a cloud slowly to the right, wrapping around.
    private func drift(start: Double, speed: Double, width: CGFloat, in total: CGFloat, t: Double) -> CGFloat {
        let span = Double(total + width)
        let x = (start * Double(total) + t * speed).truncatingRemainder(dividingBy: span)
        return CGFloat(x) - width / 2
    }

    private func cloudShape(width: CGFloat) -> some View {
        ZStack {
            Capsule()
                .frame(width: width, height: width * 0.32)
                .offset(y: width * 0.08)
            Circle()
                .frame(width: width * 0.46, height: width * 0.46)
                .offset(x: -width * 0.12, y: -width * 0.05)
            Circle()
                .frame(width: width * 0.36, height: width * 0.36)
                .offset(x: width * 0.16, y: -width * 0.01)
        }
        .foregroundStyle(cloudColor.opacity(0.92))
    }

    // MARK: Rain
    // Two layers: thin, slow drops far away and bigger, faster drops close up
    // that splash when they reach the ground.

    private struct RainLayer {
        var count: Int
        var length: CGFloat
        var width: CGFloat
        var speed: Double
        var opacity: Double
        var splashes: Bool
    }

    private var rainLayers: [RainLayer] {
        if weather == .rain {
            return [RainLayer(count: 50, length: 10, width: 1.2, speed: 300, opacity: 0.35, splashes: false),
                    RainLayer(count: 34, length: 20, width: 2.2, speed: 560, opacity: 0.6, splashes: true)]
        }
        return [RainLayer(count: 26, length: 7, width: 1.2, speed: 120, opacity: 0.35, splashes: false),
                RainLayer(count: 10, length: 10, width: 1.6, speed: 170, opacity: 0.45, splashes: true)]
    }

    private func drawRain(in ctx: inout GraphicsContext, size: CGSize, t: Double) {
        let top: CGFloat = 92
        let groundY = size.height * ground
        let fall = Double(groundY - top)
        let wind: CGFloat = weather == .rain ? 0.22 : 0.08
        let color = Color(sproutHex: weather == .rain ? 0x4F6684 : 0x8FA3BA)

        for (layerIndex, layer) in rainLayers.enumerated() {
            for index in 0..<layer.count {
                let seed = index + layerIndex * 100
                let speed = layer.speed * (0.85 + random(seed, 2) * 0.3)
                // How far through its fall this drop is (0 to 1)
                let progress = (random(seed, 3) + t * speed / fall).truncatingRemainder(dividingBy: 1)
                let y = top + CGFloat(progress * fall)
                let x = CGFloat(random(seed, 1)) * (size.width + 40) - (y - top) * wind

                var drop = Path()
                drop.move(to: CGPoint(x: x, y: y))
                drop.addLine(to: CGPoint(x: x - layer.length * wind, y: y + layer.length))
                ctx.stroke(drop, with: .color(color.opacity(layer.opacity)),
                           style: StrokeStyle(lineWidth: layer.width, lineCap: .round))

                // Little splash ring when it lands
                if layer.splashes && progress > 0.9 {
                    let grow = (progress - 0.9) / 0.1
                    let ringWidth = CGFloat(4 + grow * 12)
                    let ring = Path(ellipseIn: CGRect(x: x - ringWidth / 2, y: groundY + layer.length - 2,
                                                      width: ringWidth, height: ringWidth * 0.3))
                    ctx.stroke(ring, with: .color(color.opacity((1 - grow) * 0.55)), lineWidth: 1.2)
                }
            }
        }
    }

    /// The same "random" number every frame for a given drop.
    private func random(_ index: Int, _ salt: Double) -> Double {
        let value = sin(Double(index) * 12.9898 + salt * 78.233) * 43758.5453
        return value - value.rounded(.down)
    }

    // MARK: Thunder

    /// Two quick flashes every 8 seconds.
    private func thunderFlash(_ t: Double) -> Double {
        guard !reduceMotion else { return 0 }
        let phase = t.truncatingRemainder(dividingBy: 8)
        if phase < 0.1 { return 1 }
        if phase > 0.2 && phase < 0.3 { return 0.6 }
        return 0
    }

    /// The bolt strikes somewhere new each time.
    private func boltX(_ t: Double) -> CGFloat {
        let strike = Int(t / 8)
        return CGFloat(0.25 + random(strike, 7) * 0.5)
    }
}

/// A simple lightning bolt.
struct Bolt: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width, h = rect.height
        path.move(to: CGPoint(x: w * 0.6, y: 0))
        path.addLine(to: CGPoint(x: 0, y: h * 0.55))
        path.addLine(to: CGPoint(x: w * 0.45, y: h * 0.55))
        path.addLine(to: CGPoint(x: w * 0.3, y: h))
        path.addLine(to: CGPoint(x: w, y: h * 0.4))
        path.addLine(to: CGPoint(x: w * 0.55, y: h * 0.4))
        path.closeSubpath()
        return path.offsetBy(dx: rect.minX, dy: rect.minY)
    }
}

// MARK: - Weather badge
// A round sky with the weather icon, deep enough that white clouds stand out.
// Usage: WeatherBadge(weather: .rain, size: 220)   // check-in response

struct WeatherBadge: View {
    var weather: Weather
    var size: CGFloat = 220

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var deepSky: Color {
        switch weather {
        case .sunny: return Color(sproutHex: 0x7FB8E2)
        case .soft: return Color(sproutHex: 0x96C1DA)
        case .partly: return Color(sproutHex: 0x8BAECB)
        case .rain: return Color(sproutHex: 0x566C88)
        case .overcast: return Color(sproutHex: 0x8392A3)
        case .quiet: return Color(sproutHex: 0x74849A)
        case .neutral: return Color(sproutHex: 0xA3C8DD)
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [deepSky, weather.skyColor], startPoint: .top, endPoint: .bottom))

            if weather == .rain || weather == .quiet {
                TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { context in
                    let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
                    Canvas { ctx, canvas in
                        let heavy = weather == .rain
                        let count = heavy ? 26 : 12
                        let top = canvas.height * 0.5
                        let fall = Double(canvas.height - top)
                        for index in 0..<count {
                            let a = seeded(index, 1), b = seeded(index, 2)
                            let progress = (b + t * (heavy ? 1.4 : 0.6)).truncatingRemainder(dividingBy: 1)
                            let y = top + CGFloat(progress * fall)
                            let x = canvas.width * (0.22 + CGFloat(a) * 0.56) - CGFloat(progress) * 6
                            var drop = Path()
                            drop.move(to: CGPoint(x: x, y: y))
                            drop.addLine(to: CGPoint(x: x - 3, y: y + (heavy ? 14 : 8)))
                            ctx.stroke(drop, with: .color(Color.white.opacity(0.75 * (1 - progress))),
                                       style: StrokeStyle(lineWidth: heavy ? 2.4 : 1.6, lineCap: .round))
                        }
                    }
                }
                .clipShape(Circle())
            }

            if let icon = weather.assetName {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.56, height: size * 0.56)
                    .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
                    .offset(y: weather == .rain || weather == .quiet ? -size * 0.08 : 0)
            }
        }
        .frame(width: size, height: size)
        .overlay(Circle().stroke(Color.white.opacity(0.8), lineWidth: 6).padding(-8))
        .accessibilityHidden(true)
    }

    private func seeded(_ index: Int, _ salt: Double) -> Double {
        let value = sin(Double(index) * 12.9898 + salt * 78.233) * 43758.5453
        return value - value.rounded(.down)
    }
}

#Preview("Garden sky") {
    VStack(spacing: 0) {
        ForEach([Weather.rain, .quiet, .sunny], id: \.self) { weather in
            WeatherLayer(weather: weather)
                .frame(height: 260)
                .background(weather.skyColor)
        }
    }
}

#Preview("Badge") {
    HStack {
        WeatherBadge(weather: .rain, size: 150)
        WeatherBadge(weather: .quiet, size: 150)
    }
    .padding()
}
