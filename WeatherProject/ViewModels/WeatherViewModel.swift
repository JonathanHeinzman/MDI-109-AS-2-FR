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
    @Published var windText: String = ""
    @Published var timeText: String = ""
    
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    
    
    private let apiService: WeatherService = WeatherService()
    
    func searchWeather() async {
        
        self.errorMessage = ""
        self.isLoading = true
        
        let trimmedText: String = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedText.isEmpty {
            errorMessage = "Please enter a city name"
            isLoading = false
            
        }
        
        do {
            let result = try await apiService.fetchCurrentWeather(forCity: trimmedText)
            self.cityName = result.cityName
            self.temperatureText = "Temp: \(result.weather.temperature) C°"
            self.windText = "Wind Speed: \(result.weather.windspeed) KH/H"
            self.timeText = "Time: \(result.weather.time)"
            
            
            isLoading = false
            
            
            
            
        }catch {
            self.errorMessage = "Something went wrong"
            self.isLoading = false
        }
        
    }
    
    
    
    
}
