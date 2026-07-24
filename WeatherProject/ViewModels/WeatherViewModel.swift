//
//  WeatherViewModel.swift
//  WeatherProject
//
//  Created by Jonathan Heinzman on 7/18/26.
//

import Foundation
import Combine

@MainActor
final class WeatherViewModel: ObservableObject {

    @Published var searchText: String = ""
    @Published var cityName: String = ""
    @Published var temperatureText: String = ""
    @Published var humidityText: String = ""
    @Published var windText: String = ""
    @Published var conditionText: String = ""
    @Published var timeText: String = ""
    
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    
    
    private let apiService: WeatherService = WeatherService()
    
    func searchWeather() async {
        
        self.errorMessage = ""
        self.isLoading = true
        
        let trimmedText: String = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        if trimmedText.isEmpty {
            errorMessage = "Please enter a city name"
            isLoading = false
            return
        }
        
        do {
            let result = try await apiService.fetchCurrentWeather(
                forCity: trimmedText
            )
            
            self.cityName = result.cityName
            
            self.temperatureText =
                "Temperature: \(result.weather.temperature.formatted(.number.precision(.fractionLength(0))))°F"
            
            self.humidityText =
                "Humidity: \(result.weather.humidity)%"
            
            self.windText =
                "Wind Speed: \(result.weather.windspeed.formatted(.number.precision(.fractionLength(1)))) MPH"
            
            self.conditionText =
                "Condition: \(weatherCondition(for: result.weather.weathercode))"
            
            self.timeText =
                "Time: \(result.weather.time.replacingOccurrences(of: "T", with: " "))"
            
            isLoading = false
            
        } catch let error as NetworkError {
            
            switch error {
                
            case .invalidURL:
                self.errorMessage = "The request URL was invalid"
                
            case .invalidResponse:
                self.errorMessage = "The server returned an invalid response"
                
            case .badStatusCode(let statusCode):
                self.errorMessage =
                    "The API request failed with status code \(statusCode)"
                
            case .noResults:
                self.errorMessage =
                    "No location was found. Check the city name and try again"
                
            case .decodingError:
                self.errorMessage =
                    "The weather data could not be decoded"
            }
            
            self.isLoading = false
            
        } catch let error as URLError {
            
            switch error.code {
                
            case .notConnectedToInternet:
                self.errorMessage = "You are not connected to the internet"
                
            case .timedOut:
                self.errorMessage = "The request timed out. Please try again"
                
            default:
                self.errorMessage = "Network failure: \(error.localizedDescription)"
            }
            
            self.isLoading = false
            
        } catch {
            self.errorMessage = "Something went wrong"
            self.isLoading = false
        }
    }
    
    
    private func weatherCondition(for code: Int) -> String {
        
        switch code {
            
        case 0:
            return "Clear Sky"
            
        case 1:
            return "Mostly Clear"
            
        case 2:
            return "Partly Cloudy"
            
        case 3:
            return "Overcast"
            
        case 45, 48:
            return "Foggy"
            
        case 51, 53, 55:
            return "Drizzle"
            
        case 56, 57:
            return "Freezing Drizzle"
            
        case 61, 63, 65:
            return "Rain"
            
        case 66, 67:
            return "Freezing Rain"
            
        case 71, 73, 75, 77:
            return "Snow"
            
        case 80, 81, 82:
            return "Rain Showers"
            
        case 85, 86:
            return "Snow Showers"
            
        case 95, 96, 99:
            return "Thunderstorm"
            
        default:
            return "Unknown"
        }
    }
}
