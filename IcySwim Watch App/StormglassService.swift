//
//  StormglassService.swift
//  IcySwim Watch App
//
//  Service to fetch water temperature and weather data from Stormglass API
//

import Foundation
import CoreLocation

struct WaterData {
    let waterTemp: Double
    let airTemp: Double?
    let windSpeed: Double?
    let windDirection: Double?
    
    var windDirectionString: String? {
        guard let direction = windDirection else { return nil }
        let directions = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((direction + 22.5) / 45.0) % 8
        return directions[index]
    }
}

class StormglassService {
    static let shared = StormglassService()
    
    // IMPORTANT: Replace with your actual API key
    private let apiKey = "30cf4e44-a463-11f0-bfe4-0242ac130006-30cf4f16-a463-11f0-bfe4-0242ac130006"
    private let baseURL = "https://api.stormglass.io/v2/weather/point"
    
    private init() {}
    
    func fetchWaterData(latitude: Double, longitude: Double) async throws -> WaterData {
        // Build URL with parameters
        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "lat", value: String(latitude)),
            URLQueryItem(name: "lng", value: String(longitude)),
            URLQueryItem(name: "params", value: "waterTemperature,airTemperature,windSpeed,windDirection")
        ]
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        // Create request with API key in header
        var request = URLRequest(url: url)
        request.addValue(apiKey, forHTTPHeaderField: "Authorization")
        
        // Fetch data
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // Check response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        // Handle different status codes
        switch httpResponse.statusCode {
        case 200:
            break
        case 401:
            throw NSError(domain: "StormglassAPI", code: 401, userInfo: [NSLocalizedDescriptionKey: "Invalid API key"])
        case 429:
            throw NSError(domain: "StormglassAPI", code: 429, userInfo: [NSLocalizedDescriptionKey: "API rate limit exceeded"])
        default:
            throw URLError(.badServerResponse)
        }
        
        // Parse JSON
        let decoder = JSONDecoder()
        let weatherResponse = try decoder.decode(StormglassResponse.self, from: data)
        
        // Get first hour data (current conditions)
        guard let firstHour = weatherResponse.hours.first else {
            throw NSError(domain: "StormglassAPI", code: 0, userInfo: [NSLocalizedDescriptionKey: "No data available"])
        }
        
        // Extract water temperature (required)
        guard let waterTemp = firstHour.waterTemperature?.sg else {
            throw NSError(domain: "StormglassAPI", code: 0, userInfo: [NSLocalizedDescriptionKey: "No water temperature data available"])
        }
        
        return WaterData(
            waterTemp: waterTemp,
            airTemp: firstHour.airTemperature?.sg,
            windSpeed: firstHour.windSpeed?.sg,
            windDirection: firstHour.windDirection?.sg
        )
    }
}

// MARK: - Response Models

struct StormglassResponse: Codable {
    let hours: [HourData]
}

struct HourData: Codable {
    let waterTemperature: ValueSource?
    let airTemperature: ValueSource?
    let windSpeed: ValueSource?
    let windDirection: ValueSource?
}

struct ValueSource: Codable {
    let sg: Double? // Stormglass source value
}
