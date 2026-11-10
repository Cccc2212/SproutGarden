import SwiftUI

/// The garden sky. Each check-in mood maps to one, the same as the prototype.
enum Weather: String, CaseIterable, Codable {
    case sunny, soft, partly, rain, overcast, quiet, neutral

    var label: String {
        switch self {
        case .sunny: return "Bright sunshine"
        case .soft: return "Soft sunshine"
        case .partly: return "Sun and clouds"
        case .rain: return "Heavy rain"
        case .overcast: return "Heavy clouds"
        case .quiet: return "Light drizzle"
        case .neutral: return "Clear sky"
        }
    }

    /// Icon in Assets.xcassets/Weather. The neutral sky has no icon.
    var assetName: String? {
        self == .neutral ? nil : "weather-\(rawValue)"
    }

    var skyColor: Color {
        switch self {
        case .sunny: return Color(sproutHex: 0xBCDBEF)
        case .soft: return Color(sproutHex: 0xCBE0EA)
        case .partly: return Color(sproutHex: 0xC6D4DE)
        case .rain: return Color(sproutHex: 0xA2B4C8)
        case .overcast: return Color(sproutHex: 0xB6C0CA)
        case .quiet: return Color(sproutHex: 0xB3BBC8)
        case .neutral: return Color(sproutHex: 0xD3E3EC)
        }
    }

    var showsSun: Bool { self == .sunny || self == .soft || self == .partly }
    var showsRain: Bool { self == .rain }
}

enum WeatherLogic {
    static func weather(for mood: Mood) -> Weather {
        switch mood {
        case .happy: return .sunny
        case .calm: return .soft
        case .okay: return .partly
        case .stressed: return .rain
        case .tired: return .overcast
        case .down: return .quiet
        }
    }

    /// Today's sky: neutral if there's no check-in yet or mood weather is turned off.
    static func todaysWeather(in data: AppData, today: Date = Date()) -> Weather {
        guard data.moodWeatherOn,
              let checkIn = CheckInLogic.checkIn(on: today, in: data) else {
            return .neutral
        }
        return weather(for: checkIn.mood)
    }
}
