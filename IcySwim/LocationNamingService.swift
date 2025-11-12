import Foundation
import CoreLocation

class LocationNamingService {
    static let shared = LocationNamingService()
    private let geocoder = CLGeocoder()
    
    private init() {}
    
    func getLocationName(latitude: Double, longitude: Double) async -> String? {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        
        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            guard let placemark = placemarks.first else { return nil }
            
            // Try different naming strategies based on available data
            
            // Strategy 1: Body of water (best for open water swimming)
            if let areaOfInterest = placemark.areasOfInterest?.first {
                return areaOfInterest
            }
            
            // Strategy 2: Natural feature
            if let ocean = placemark.ocean {
                return ocean
            }
            
            // Strategy 3: City + Country
            var components: [String] = []
            
            if let locality = placemark.locality {
                components.append("Near \(locality)")
            } else if let subLocality = placemark.subLocality {
                components.append("Near \(subLocality)")
            }
            
            if let country = placemark.country {
                components.append(country)
            }
            
            if !components.isEmpty {
                return components.joined(separator: ", ")
            }
            
            // Strategy 4: Just coordinates if nothing else available
            return "Location: \(String(format: "%.4f", latitude)), \(String(format: "%.4f", longitude))"
            
        } catch {
            print("❌ Reverse geocoding failed: \(error.localizedDescription)")
            return nil
        }
    }
    
    func enrichSessionWithLocation(_ session: ColdSession) async -> ColdSession {
        guard let lat = session.latitude,
              let lon = session.longitude,
              session.locationName == nil else {
            return session
        }
        
        if let name = await getLocationName(latitude: lat, longitude: lon) {
            var enrichedSession = session
            enrichedSession.locationName = name
            return enrichedSession
        }
        
        return session
    }
}
